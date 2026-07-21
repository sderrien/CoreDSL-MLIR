"""Generate a C ELF runner for the generated RV32I ISS ABI.

Role:
Provide a small host-side wrapper that loads an ELF32/RISC-V executable into the
byte-addressed ISS memory and invokes the generated `rv32i_run` entrypoint.

Goal:
Let users compile the generated C or LLVM ISS with one C runner and execute ELF
programs without hand-writing harness code for every program image.
"""

from __future__ import annotations

import re
from string import Template

from coredsl.lowering.semantic import CoreDSLLoweringError


_SYMBOL_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def generate_rv32i_c_elf_runner(
    *,
    prefix: str = "rv32i",
    simd128: bool = False,
    default_memory_size: int = 16 * 1024 * 1024,
    default_max_steps: int = 1_000_000,
) -> str:
    """Return a C `main` wrapper for a generated RV32I ISS.

    The generated program accepts:

    `<elf> [max_steps] [memory_size] [memory_base]`

    ELF load addresses are translated by `memory_base`; when `memory_base` is not
    provided, the lowest PT_LOAD address rounded down to 4 KiB is used.  This keeps
    normal low-address test ELFs working directly and lets higher-address bare-metal
    images fit in a finite host allocation when they are position-independent.
    """

    if not _SYMBOL_RE.match(prefix):
        raise CoreDSLLoweringError(f"ELF runner prefix must be a valid identifier, got {prefix!r}")
    if default_memory_size <= 0 or default_memory_size > 0xFFFFFFFF:
        raise CoreDSLLoweringError(f"default_memory_size must be a positive uint32, got {default_memory_size}")
    if default_max_steps <= 0 or default_max_steps > 0xFFFFFFFF:
        raise CoreDSLLoweringError(f"default_max_steps must be a positive uint32, got {default_max_steps}")
    return _RUNNER_TEMPLATE.substitute(
        prefix=prefix,
        macro=_macro_part(prefix),
        default_memory_size=int(default_memory_size),
        default_max_steps=int(default_max_steps),
        simd_state="    uint8_t V[32][16];\n" if simd128 else "",
    )


def _macro_part(value: str) -> str:
    """Return a conservative uppercase C macro component."""

    return "_".join("".join(char.upper() if char.isalnum() else "_" for char in value).split("_")) or "RV32I"


_RUNNER_TEMPLATE = Template(
    r'''#include <errno.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifndef ${macro}_ISS_STATE_DEFINED
#define ${macro}_ISS_STATE_DEFINED
typedef struct ${prefix}_state {
    uint32_t X[32];
${simd_state}    uint32_t PC;
    uint8_t *MEM;
    uint32_t MEM_SIZE;
    uint32_t FENCE[8];
    uint32_t DPC;
    uint8_t PRIV;
    uint8_t trap;
    uint32_t trap_cause;
    uint32_t illegal_instruction;
} ${prefix}_state;
#endif

void ${prefix}_init(${prefix}_state *state, uint8_t *memory, uint32_t memory_size);
int ${prefix}_run(${prefix}_state *state, uint32_t max_steps);

#define ${macro}_ELF_DEFAULT_MEMORY_SIZE ${default_memory_size}u
#define ${macro}_ELF_DEFAULT_MAX_STEPS ${default_max_steps}u
#define ${macro}_ELF_EM_RISCV 243u
#define ${macro}_ELF_PT_LOAD 1u

typedef struct ${prefix}_elf_image {
    uint32_t entry;
    uint32_t entry_pc;
    uint32_t load_base;
    uint64_t min_addr;
    uint64_t max_addr;
} ${prefix}_elf_image;

static uint16_t ${prefix}_read_u16le(const uint8_t *p) {
    return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static uint32_t ${prefix}_read_u32le(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static int ${prefix}_parse_u32(const char *text, uint32_t *out) {
    char *end = NULL;
    unsigned long long value;
    errno = 0;
    value = strtoull(text, &end, 0);
    if (errno != 0 || end == text || *end != '\0' || value > UINT32_MAX) {
        return -1;
    }
    *out = (uint32_t)value;
    return 0;
}

static int ${prefix}_read_file(const char *path, uint8_t **data_out, size_t *size_out) {
    FILE *file = fopen(path, "rb");
    long length;
    uint8_t *data;
    size_t got;
    if (file == NULL) {
        fprintf(stderr, "${prefix}-elf-runner: cannot open '%s': %s\n", path, strerror(errno));
        return -1;
    }
    if (fseek(file, 0, SEEK_END) != 0) {
        fprintf(stderr, "${prefix}-elf-runner: cannot seek '%s'\n", path);
        fclose(file);
        return -1;
    }
    length = ftell(file);
    if (length <= 0) {
        fprintf(stderr, "${prefix}-elf-runner: '%s' is empty or too large\n", path);
        fclose(file);
        return -1;
    }
    if (fseek(file, 0, SEEK_SET) != 0) {
        fprintf(stderr, "${prefix}-elf-runner: cannot rewind '%s'\n", path);
        fclose(file);
        return -1;
    }
    data = (uint8_t *)malloc((size_t)length);
    if (data == NULL) {
        fprintf(stderr, "${prefix}-elf-runner: out of memory reading '%s'\n", path);
        fclose(file);
        return -1;
    }
    got = fread(data, 1, (size_t)length, file);
    fclose(file);
    if (got != (size_t)length) {
        fprintf(stderr, "${prefix}-elf-runner: short read for '%s'\n", path);
        free(data);
        return -1;
    }
    *data_out = data;
    *size_out = (size_t)length;
    return 0;
}

static int ${prefix}_scan_elf32(const uint8_t *elf, size_t elf_size, int has_base, uint32_t requested_base, ${prefix}_elf_image *image) {
    uint32_t entry;
    uint32_t phoff;
    uint16_t phentsize;
    uint16_t phnum;
    uint64_t min_addr = UINT64_MAX;
    uint64_t max_addr = 0;
    uint16_t i;

    if (elf_size < 52 || elf[0] != 0x7f || elf[1] != 'E' || elf[2] != 'L' || elf[3] != 'F') {
        fprintf(stderr, "${prefix}-elf-runner: input is not an ELF file\n");
        return -1;
    }
    if (elf[4] != 1 || elf[5] != 1 || elf[6] != 1) {
        fprintf(stderr, "${prefix}-elf-runner: expected ELF32 little-endian version 1\n");
        return -1;
    }
    if (${prefix}_read_u16le(elf + 18) != ${macro}_ELF_EM_RISCV) {
        fprintf(stderr, "${prefix}-elf-runner: expected RISC-V ELF machine type\n");
        return -1;
    }

    entry = ${prefix}_read_u32le(elf + 24);
    phoff = ${prefix}_read_u32le(elf + 28);
    phentsize = ${prefix}_read_u16le(elf + 42);
    phnum = ${prefix}_read_u16le(elf + 44);
    if (phnum == 0 || phentsize < 32 || (uint64_t)phoff + (uint64_t)phentsize * phnum > elf_size) {
        fprintf(stderr, "${prefix}-elf-runner: invalid ELF program header table\n");
        return -1;
    }

    for (i = 0; i < phnum; ++i) {
        const uint8_t *ph = elf + phoff + (size_t)i * phentsize;
        uint32_t type = ${prefix}_read_u32le(ph + 0);
        uint32_t offset = ${prefix}_read_u32le(ph + 4);
        uint32_t vaddr = ${prefix}_read_u32le(ph + 8);
        uint32_t paddr = ${prefix}_read_u32le(ph + 12);
        uint32_t filesz = ${prefix}_read_u32le(ph + 16);
        uint32_t memsz = ${prefix}_read_u32le(ph + 20);
        uint32_t addr = paddr != 0 ? paddr : vaddr;
        uint64_t end;
        if (type != ${macro}_ELF_PT_LOAD || memsz == 0) {
            continue;
        }
        if (filesz > memsz || (uint64_t)offset + filesz > elf_size) {
            fprintf(stderr, "${prefix}-elf-runner: invalid PT_LOAD segment %u\n", (unsigned)i);
            return -1;
        }
        end = (uint64_t)addr + memsz;
        if (end > 0x100000000ULL) {
            fprintf(stderr, "${prefix}-elf-runner: PT_LOAD segment %u exceeds 32-bit address space\n", (unsigned)i);
            return -1;
        }
        if ((uint64_t)addr < min_addr) {
            min_addr = addr;
        }
        if (end > max_addr) {
            max_addr = end;
        }
    }

    if (min_addr == UINT64_MAX) {
        fprintf(stderr, "${prefix}-elf-runner: ELF has no loadable segments\n");
        return -1;
    }

    image->entry = entry;
    image->load_base = has_base ? requested_base : (uint32_t)(min_addr & ~0xfffULL);
    image->min_addr = min_addr;
    image->max_addr = max_addr;
    if ((uint64_t)entry < image->load_base || (uint64_t)entry >= max_addr) {
        fprintf(stderr, "${prefix}-elf-runner: entry 0x%08" PRIx32 " is outside loaded image [0x%08" PRIx32 ", 0x%08" PRIx32 ")\n",
                entry, image->load_base, (uint32_t)max_addr);
        return -1;
    }
    image->entry_pc = (uint32_t)((uint64_t)entry - image->load_base);
    return 0;
}

static int ${prefix}_load_elf32(const uint8_t *elf, size_t elf_size, uint8_t *memory, uint32_t memory_size, const ${prefix}_elf_image *image) {
    uint32_t phoff = ${prefix}_read_u32le(elf + 28);
    uint16_t phentsize = ${prefix}_read_u16le(elf + 42);
    uint16_t phnum = ${prefix}_read_u16le(elf + 44);
    uint16_t i;
    (void)elf_size;
    for (i = 0; i < phnum; ++i) {
        const uint8_t *ph = elf + phoff + (size_t)i * phentsize;
        uint32_t type = ${prefix}_read_u32le(ph + 0);
        uint32_t offset = ${prefix}_read_u32le(ph + 4);
        uint32_t vaddr = ${prefix}_read_u32le(ph + 8);
        uint32_t paddr = ${prefix}_read_u32le(ph + 12);
        uint32_t filesz = ${prefix}_read_u32le(ph + 16);
        uint32_t memsz = ${prefix}_read_u32le(ph + 20);
        uint32_t addr = paddr != 0 ? paddr : vaddr;
        uint64_t dst;
        if (type != ${macro}_ELF_PT_LOAD || memsz == 0) {
            continue;
        }
        if ((uint64_t)addr < image->load_base) {
            fprintf(stderr, "${prefix}-elf-runner: PT_LOAD segment %u starts before memory base\n", (unsigned)i);
            return -1;
        }
        dst = (uint64_t)addr - image->load_base;
        if (dst + memsz > memory_size) {
            fprintf(stderr, "${prefix}-elf-runner: PT_LOAD segment %u does not fit in memory\n", (unsigned)i);
            return -1;
        }
        memcpy(memory + dst, elf + offset, filesz);
        if (memsz > filesz) {
            memset(memory + dst + filesz, 0, memsz - filesz);
        }
    }
    return 0;
}

static void ${prefix}_usage(const char *argv0) {
    fprintf(stderr, "usage: %s <program.elf> [max_steps] [memory_size] [memory_base]\n", argv0);
    fprintf(stderr, "  numbers accept decimal or 0x-prefixed forms\n");
    fprintf(stderr, "  default max_steps=%u memory_size=%u bytes\n", ${macro}_ELF_DEFAULT_MAX_STEPS, ${macro}_ELF_DEFAULT_MEMORY_SIZE);
}

int main(int argc, char **argv) {
    uint32_t max_steps = ${macro}_ELF_DEFAULT_MAX_STEPS;
    uint32_t memory_size = ${macro}_ELF_DEFAULT_MEMORY_SIZE;
    uint32_t requested_base = 0;
    int has_size = 0;
    int has_base = 0;
    uint8_t *elf = NULL;
    size_t elf_size = 0;
    ${prefix}_elf_image image;
    uint64_t needed;
    uint8_t *memory;
    ${prefix}_state state;
    int run_rc;
    int exit_rc;

    if (argc < 2 || argc > 5) {
        ${prefix}_usage(argv[0]);
        return 2;
    }
    if (argc >= 3 && ${prefix}_parse_u32(argv[2], &max_steps) != 0) {
        fprintf(stderr, "${prefix}-elf-runner: invalid max_steps '%s'\n", argv[2]);
        return 2;
    }
    if (argc >= 4) {
        if (${prefix}_parse_u32(argv[3], &memory_size) != 0 || memory_size == 0) {
            fprintf(stderr, "${prefix}-elf-runner: invalid memory_size '%s'\n", argv[3]);
            return 2;
        }
        has_size = 1;
    }
    if (argc >= 5) {
        if (${prefix}_parse_u32(argv[4], &requested_base) != 0) {
            fprintf(stderr, "${prefix}-elf-runner: invalid memory_base '%s'\n", argv[4]);
            return 2;
        }
        has_base = 1;
    }

    if (${prefix}_read_file(argv[1], &elf, &elf_size) != 0) {
        return 2;
    }
    if (${prefix}_scan_elf32(elf, elf_size, has_base, requested_base, &image) != 0) {
        free(elf);
        return 2;
    }
    needed = image.max_addr - image.load_base;
    if (needed > UINT32_MAX) {
        fprintf(stderr, "${prefix}-elf-runner: image requires more than 4 GiB of ISS memory\n");
        free(elf);
        return 2;
    }
    if (needed > memory_size) {
        if (has_size) {
            fprintf(stderr, "${prefix}-elf-runner: image requires at least %" PRIu64 " bytes, got %" PRIu32 "\n", needed, memory_size);
            free(elf);
            return 2;
        }
        memory_size = (uint32_t)needed;
    }

    memory = (uint8_t *)calloc(memory_size, 1);
    if (memory == NULL) {
        fprintf(stderr, "${prefix}-elf-runner: cannot allocate %" PRIu32 " bytes of ISS memory\n", memory_size);
        free(elf);
        return 2;
    }
    if (${prefix}_load_elf32(elf, elf_size, memory, memory_size, &image) != 0) {
        free(memory);
        free(elf);
        return 2;
    }
    free(elf);

    ${prefix}_init(&state, memory, memory_size);
    state.PC = image.entry_pc;
    fprintf(stderr,
            "${prefix}-elf-runner: loaded '%s' entry=0x%08" PRIx32 " pc=0x%08" PRIx32 " base=0x%08" PRIx32 " memory=%" PRIu32 " max_steps=%" PRIu32 "\n",
            argv[1], image.entry, state.PC, image.load_base, memory_size, max_steps);
    run_rc = ${prefix}_run(&state, max_steps);
    fprintf(stderr,
            "${prefix}-elf-runner: run_rc=%d trap=%u trap_cause=%" PRIu32 " pc=0x%08" PRIx32 " x10=%" PRIu32 "\n",
            run_rc, (unsigned)state.trap, state.trap_cause, state.PC, state.X[10]);

    if (run_rc != 0 && state.trap && state.trap_cause == 11u) {
        exit_rc = (int)(state.X[10] & 0xffu);
    } else {
        exit_rc = run_rc == 0 ? 0 : 1;
    }
    free(memory);
    return exit_rc;
}
'''
)


__all__ = ["generate_rv32i_c_elf_runner"]
