#!/usr/bin/env python3
"""Run the CoreDSL workspace CLI from a source checkout."""

from pathlib import Path
import sys

repository_root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(repository_root.parent))
sys.path.insert(0, str(repository_root))
openhls_root = repository_root.parent / "OpenHLS"
if openhls_root.is_dir():
    sys.path.insert(0, str(openhls_root))
spechls_xdsl_root = repository_root.parent / "LOTR" / "spechls-circt" / "xdsl"
if spechls_xdsl_root.is_dir():
    sys.path.insert(0, str(spechls_xdsl_root))

from tools.coredsl_cli import main


if __name__ == "__main__":
    raise SystemExit(main())
