"""CoreDSL2 recursive-descent parser.

Role:
Parse CoreDSL2 source into the typed AST from `coredsl.parser.ast`.

Goal:
Provide a complete parser surface for OpenHLS-owned CoreDSL tooling without
recovering behavior semantics from strings.  Expressions, statements,
declarations, types, encodings, functions, instructions, and always blocks are
all parsed into typed nodes that can be lowered structurally.
"""

from __future__ import annotations

import ast as py_ast
from dataclasses import dataclass
from pathlib import Path
import re

from .ast import (
    AlwaysBlock,
    AssignmentExpr,
    Attribute,
    BinaryExpr,
    BlockStatement,
    BoolLiteralExpr,
    BreakStatement,
    CallExpr,
    CastExpr,
    CharLiteralExpr,
    ConditionalExpr,
    ContinueStatement,
    Declaration,
    Declarator,
    DesignatedInitializer,
    Designator,
    DoWhileStatement,
    EncodingEntry,
    EncodingField,
    EncodingValue,
    Expr,
    ExprInitializer,
    ExprStatement,
    FloatLiteralExpr,
    ForStatement,
    FunctionDef,
    IfStatement,
    ImportDecl,
    IndexExpr,
    Initializer,
    InstructionDef,
    IntLiteralExpr,
    IsaDef,
    ListInitializer,
    MemberExpr,
    ParameterDecl,
    ReferenceExpr,
    ReturnStatement,
    Section,
    SourceFile,
    SourceSpan,
    SliceExpr,
    SpawnStatement,
    Statement,
    StringLiteralExpr,
    SwitchGroup,
    SwitchLabel,
    SwitchStatement,
    TypeSpec,
    UnaryExpr,
    WhileStatement,
)


class CoreDSLParseError(ValueError):
    """Raised when the CoreDSL parser encounters invalid syntax.

    Role:
    Keep the human-readable parser error message while also exposing structured
    source coordinates to tools such as the CoreDSL language server.

    Goal:
    Let editor integrations publish precise diagnostics without reparsing the
    exception text or depending on string formatting conventions.
    """

    def __init__(self, message: str, *, line: int, column: int) -> None:
        """Create a parse diagnostic with one-based CoreDSL source coordinates."""

        super().__init__(f"{message} at {line}:{column}")
        self.message = message
        self.line = line
        self.column = column


@dataclass(frozen=True)
class Token:
    """One lexical token with enough location data for diagnostics."""

    kind: str
    text: str
    start: int
    end: int
    line: int
    column: int


_TOKEN_RE = re.compile(
    r"""
    (?P<WS>[ \t\r\n]+)
  | (?P<MLCOMMENT>/\*.*?\*/)
  | (?P<SLCOMMENT>//[^\n\r]*)
  | (?P<STRING>(?:u8|u|U|L)?(?:"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'))
  | (?P<FLOAT>(?:\d+\.\d*|\.\d+)(?:[eE][+-]?\d+)?[fFlL]?)
  | (?P<INT>(?:\d+'s?[bBoOdDhH][0-9a-fA-F_]+|0[bB][01](?:_?[01])*|0[xX][0-9a-fA-F](?:_?[0-9a-fA-F])*|0[0-7](?:_?[0-7])*|\d(?:_?\d)*)(?:[uU])?(?:[lL](?:[lL])?)?)
  | (?P<OP>>>>=|>>=|<<=|::|->|\+\+|--|&&|\|\||<=|>=|==|!=|\+=|-=|\*=|/=|&=|\|=|\^=|%=|<<|>>|\[\[|\]\]|\{|\}|\(|\)|\[|\]|,|;|:|\.|\?|~|!|\+|-|\*|/|%|<|>|&|\^|\||=)
  | (?P<ID>\^?[A-Za-z_][A-Za-z_0-9]*)
  | (?P<MISMATCH>.)
    """,
    re.VERBOSE | re.DOTALL,
)


_KEYWORDS = {
    "import",
    "InstructionSet",
    "extends",
    "Core",
    "provides",
    "architectural_state",
    "functions",
    "instructions",
    "always",
    "encoding",
    "assembly",
    "behavior",
    "extern",
    "if",
    "else",
    "for",
    "while",
    "do",
    "switch",
    "return",
    "break",
    "continue",
    "spawn",
    "case",
    "default",
    "alias",
    "const",
    "volatile",
    "static",
    "register",
    "struct",
    "union",
    "enum",
    "unsigned",
    "signed",
    "char",
    "short",
    "int",
    "long",
    "float",
    "double",
    "bool",
    "void",
    "true",
    "false",
}

_STORAGE = {"extern", "static", "register"}
_QUALIFIERS = {"const", "volatile"}
_SHORTHAND_WIDTHS = {"char": 8, "short": 16, "int": 32, "long": 64}
_TYPE_STARTS = {
    "unsigned",
    "signed",
    "char",
    "short",
    "int",
    "long",
    "float",
    "double",
    "bool",
    "void",
    "struct",
    "union",
    "enum",
    "alias",
}

_BINARY_PRECEDENCE: dict[str, tuple[int, str]] = {
    "=": (1, "right"),
    "+=": (1, "right"),
    "-=": (1, "right"),
    "*=": (1, "right"),
    "/=": (1, "right"),
    "&=": (1, "right"),
    "|=": (1, "right"),
    "^=": (1, "right"),
    ">>=": (1, "right"),
    ">>>=": (1, "right"),
    "<<=": (1, "right"),
    "%=": (1, "right"),
    "||": (3, "left"),
    "&&": (4, "left"),
    "|": (5, "left"),
    "^": (6, "left"),
    "&": (7, "left"),
    "==": (8, "left"),
    "!=": (8, "left"),
    "<": (9, "left"),
    "<=": (9, "left"),
    ">": (9, "left"),
    ">=": (9, "left"),
    "<<": (10, "left"),
    ">>": (10, "left"),
    "+": (11, "left"),
    "-": (11, "left"),
    "*": (12, "left"),
    "/": (12, "left"),
    "%": (12, "left"),
    "::": (13, "left"),
}

_ASSIGNMENT_OPS = {op for op, (prec, _) in _BINARY_PRECEDENCE.items() if prec == 1}


def parse_file(path: str | Path) -> SourceFile:
    """Parse a CoreDSL file from disk."""

    file_path = Path(path)
    return parse_text(file_path.read_text(), path=file_path)


def parse_text(text: str, *, path: str | Path | None = None) -> SourceFile:
    """Parse CoreDSL source text into a typed AST."""

    return _Parser(text, Path(path) if path is not None else None).parse_source()


class _Parser:
    """Recursive-descent CoreDSL parser with Pratt expression parsing."""

    def __init__(self, text: str, path: Path | None) -> None:
        self.text = text
        self.path = path
        self.line_starts = self._line_starts(text)
        self.tokens = self._lex(text)
        self.index = 0

    @staticmethod
    def _line_starts(text: str) -> list[int]:
        starts = [0]
        for idx, char in enumerate(text):
            if char == "\n":
                starts.append(idx + 1)
        return starts

    def _line_col(self, offset: int) -> tuple[int, int]:
        line = 1
        for idx, start in enumerate(self.line_starts, start=1):
            if start > offset:
                break
            line = idx
        return line, offset - self.line_starts[line - 1] + 1

    def _lex(self, text: str) -> list[Token]:
        tokens: list[Token] = []
        for match in _TOKEN_RE.finditer(text):
            kind = match.lastgroup or "MISMATCH"
            if kind in {"WS", "MLCOMMENT", "SLCOMMENT"}:
                continue
            raw = match.group(0)
            if kind == "MISMATCH":
                line, col = self._line_col(match.start())
                raise CoreDSLParseError(f"unexpected character {raw!r}", line=line, column=col)
            if kind == "ID" and raw in _KEYWORDS:
                kind = raw
            line, col = self._line_col(match.start())
            tokens.append(Token(kind, raw, match.start(), match.end(), line, col))
        line, col = self._line_col(len(text))
        tokens.append(Token("EOF", "", len(text), len(text), line, col))
        return tokens

    def _current(self) -> Token:
        return self.tokens[self.index]

    def _peek(self, offset: int = 1) -> Token:
        return self.tokens[min(self.index + offset, len(self.tokens) - 1)]

    def _previous(self) -> Token:
        return self.tokens[max(0, self.index - 1)]

    def _advance(self) -> Token:
        token = self._current()
        if token.kind != "EOF":
            self.index += 1
        return token

    def _expect_text(self, text: str) -> Token:
        token = self._current()
        if token.text != text:
            raise self._error(token, f"expected {text!r}, found {token.text!r}")
        return self._advance()

    def _expect_kind(self, kind: str) -> Token:
        token = self._current()
        if token.kind != kind:
            raise self._error(token, f"expected {kind}, found {token.text!r}")
        return self._advance()

    def _match_text(self, text: str) -> Token | None:
        if self._current().text == text:
            return self._advance()
        return None

    def _error(self, token: Token, message: str) -> CoreDSLParseError:
        return CoreDSLParseError(message, line=token.line, column=token.column)

    def _span(self, start: Token, end: Token) -> SourceSpan:
        return SourceSpan(self.path, start.start, end.end, start.line, start.column)

    def parse_source(self) -> SourceFile:
        """Parse the whole CoreDSL file."""

        imports: list[ImportDecl] = []
        definitions: list[IsaDef] = []
        while self._current().text == "import":
            imports.append(self._parse_import())
        while self._current().text in {"InstructionSet", "Core"}:
            definitions.append(self._parse_isa())
        self._expect_kind("EOF")
        return SourceFile(self.path, imports, definitions, self.text)

    def _parse_import(self) -> ImportDecl:
        start = self._expect_text("import")
        uri = self._parse_string_token(self._expect_kind("STRING"))
        return ImportDecl(span=self._span(start, self._previous()), uri=uri)

    def _parse_isa(self) -> IsaDef:
        start = self._current()
        kind = self._advance().text
        name = self._expect_kind("ID").text
        related: list[str] = []
        if kind == "InstructionSet" and self._match_text("extends") is not None:
            related = self._parse_identifier_list()
        elif kind == "Core" and self._match_text("provides") is not None:
            related = self._parse_identifier_list()
        self._expect_text("{")
        sections: list[Section] = []
        while self._current().text != "}":
            sections.append(self._parse_section())
        end = self._expect_text("}")
        return IsaDef(span=self._span(start, end), kind=kind, name=name, related=related, sections=sections)

    def _parse_identifier_list(self) -> list[str]:
        names = [self._expect_kind("ID").text]
        while self._match_text(",") is not None:
            names.append(self._expect_kind("ID").text)
        return names

    def _parse_section(self) -> Section:
        start = self._current()
        kind = self._advance().text
        if kind not in {"architectural_state", "functions", "instructions", "always"}:
            raise self._error(start, "expected CoreDSL section")
        attributes = self._parse_attributes()
        self._expect_text("{")
        items: list = []
        while self._current().text != "}":
            if kind == "architectural_state":
                if self._is_declaration_start():
                    items.append(self._parse_declaration())
                else:
                    expr_start = self._current()
                    expr = self._parse_expression()
                    end = self._expect_text(";")
                    items.append(ExprStatement(span=self._span(expr_start, end), expr=expr))
            elif kind == "functions":
                items.append(self._parse_function_def())
            elif kind == "instructions":
                items.append(self._parse_instruction_def())
            else:
                items.append(self._parse_always_block())
        end = self._expect_text("}")
        return Section(span=self._span(start, end), kind=kind, attributes=attributes, items=items)

    def _parse_attributes(self) -> list[Attribute]:
        attrs: list[Attribute] = []
        while self._current().text == "[[":
            attrs.append(self._parse_attribute())
        return attrs

    def _parse_attribute(self) -> Attribute:
        start = self._expect_text("[[")
        name = self._expect_kind("ID").text
        params: list[Expr] = []
        if self._match_text("=") is not None:
            params.append(self._parse_expression())
        elif self._match_text("(") is not None:
            if self._current().text != ")":
                params = self._parse_expression_list(")")
            self._expect_text(")")
        end = self._expect_text("]]")
        return Attribute(span=self._span(start, end), name=name, params=params)

    def _parse_function_def(self) -> FunctionDef:
        start = self._current()
        extern = self._match_text("extern") is not None
        return_type = self._parse_type_specifier()
        name = self._expect_kind("ID").text
        self._expect_text("(")
        params: list[ParameterDecl] = []
        if self._current().text != ")":
            params = self._parse_parameter_list()
        self._expect_text(")")
        attributes = self._parse_attributes()
        if self._match_text(";") is not None:
            return FunctionDef(
                span=self._span(start, self._previous()),
                extern=extern,
                return_type=return_type,
                name=name,
                parameters=params,
                attributes=attributes,
                body=None,
            )
        body = self._parse_block()
        return FunctionDef(
            span=self._span(start, self._previous()),
            extern=extern,
            return_type=return_type,
            name=name,
            parameters=params,
            attributes=attributes,
            body=body,
        )

    def _parse_parameter_list(self) -> list[ParameterDecl]:
        params = [self._parse_parameter_decl()]
        while self._match_text(",") is not None:
            params.append(self._parse_parameter_decl())
        return params

    def _parse_parameter_decl(self) -> ParameterDecl:
        start = self._current()
        type_spec = self._parse_type_specifier()
        declarator: Declarator | None = None
        if self._current().kind == "ID":
            declarator = self._parse_declarator()
        return ParameterDecl(span=self._span(start, self._previous()), type_spec=type_spec, declarator=declarator)

    def _parse_instruction_def(self) -> InstructionDef:
        start = self._current()
        name = self._expect_kind("ID").text
        attributes = self._parse_attributes()
        self._expect_text("{")
        self._expect_text("encoding")
        self._expect_text(":")
        encoding = self._parse_encoding_entries()
        self._expect_text(";")
        mnemonic: str | None = None
        assembly: str | None = None
        if self._current().text == "assembly":
            self._advance()
            self._expect_text(":")
            if self._match_text("{") is not None:
                mnemonic = self._parse_string_token(self._expect_kind("STRING"))
                self._expect_text(",")
                assembly = self._parse_string_token(self._expect_kind("STRING"))
                self._expect_text("}")
            else:
                assembly = self._parse_string_token(self._expect_kind("STRING"))
            self._expect_text(";")
        self._expect_text("behavior")
        self._expect_text(":")
        behavior = self._parse_statement()
        end = self._expect_text("}")
        return InstructionDef(
            span=self._span(start, end),
            name=name,
            attributes=attributes,
            encoding=encoding,
            mnemonic=mnemonic,
            assembly=assembly,
            behavior=behavior,
        )

    def _parse_encoding_entries(self) -> list[EncodingEntry]:
        entries = [self._parse_encoding_entry()]
        while self._match_text("::") is not None:
            entries.append(self._parse_encoding_entry())
        return entries

    def _parse_encoding_entry(self) -> EncodingEntry:
        start = self._current()
        if self._current().kind == "INT":
            token = self._advance()
            value, width = self._decode_integer_literal(token.text)
            return EncodingValue(span=self._span(start, token), value=value, width=width, raw=token.text)
        name = self._expect_kind("ID").text
        self._expect_text("[")
        left_tok = self._expect_kind("INT")
        self._expect_text(":")
        right_tok = self._expect_kind("INT")
        end = self._expect_text("]")
        left, _ = self._decode_integer_literal(left_tok.text)
        right, _ = self._decode_integer_literal(right_tok.text)
        return EncodingField(span=self._span(start, end), name=name, left=left, right=right)

    def _parse_always_block(self) -> AlwaysBlock:
        start = self._current()
        name = self._expect_kind("ID").text
        attrs = self._parse_attributes()
        body = self._parse_block()
        return AlwaysBlock(span=self._span(start, self._previous()), name=name, attributes=attrs, body=body)

    def _parse_statement(self) -> Statement:
        token = self._current()
        if token.text == "{":
            return self._parse_block()
        if token.text == "if":
            return self._parse_if()
        if token.text == "while":
            return self._parse_while()
        if token.text == "do":
            return self._parse_do_while()
        if token.text == "for":
            return self._parse_for()
        if token.text == "switch":
            return self._parse_switch()
        if token.text == "return":
            return self._parse_return()
        if token.text == "break":
            start = self._advance()
            end = self._expect_text(";")
            return BreakStatement(span=self._span(start, end))
        if token.text == "continue":
            start = self._advance()
            end = self._expect_text(";")
            return ContinueStatement(span=self._span(start, end))
        if token.text == "spawn":
            start = self._advance()
            stmt = self._parse_statement()
            return SpawnStatement(span=self._span(start, self._previous()), stmt=stmt)
        expr = self._parse_expression()
        end = self._expect_text(";")
        return ExprStatement(span=self._span(token, end), expr=expr)

    def _parse_block(self) -> BlockStatement:
        start = self._expect_text("{")
        items: list = []
        while self._current().text != "}":
            if self._is_declaration_start():
                items.append(self._parse_declaration())
            else:
                items.append(self._parse_statement())
        end = self._expect_text("}")
        return BlockStatement(span=self._span(start, end), items=items)

    def _parse_if(self) -> IfStatement:
        start = self._expect_text("if")
        branches: list[tuple[Expr, Statement]] = []
        self._expect_text("(")
        cond = self._parse_expression()
        self._expect_text(")")
        branches.append((cond, self._parse_statement()))
        else_stmt: Statement | None = None
        while self._match_text("else") is not None:
            if self._match_text("if") is None:
                else_stmt = self._parse_statement()
                break
            self._expect_text("(")
            cond = self._parse_expression()
            self._expect_text(")")
            branches.append((cond, self._parse_statement()))
        return IfStatement(span=self._span(start, self._previous()), branches=branches, else_stmt=else_stmt)

    def _parse_while(self) -> WhileStatement:
        start = self._expect_text("while")
        self._expect_text("(")
        cond = self._parse_expression()
        self._expect_text(")")
        body = self._parse_statement()
        return WhileStatement(span=self._span(start, self._previous()), cond=cond, body=body)

    def _parse_do_while(self) -> DoWhileStatement:
        start = self._expect_text("do")
        body = self._parse_statement()
        self._expect_text("while")
        self._expect_text("(")
        cond = self._parse_expression()
        self._expect_text(")")
        end = self._expect_text(";")
        return DoWhileStatement(span=self._span(start, end), body=body, cond=cond)

    def _parse_for(self) -> ForStatement:
        start = self._expect_text("for")
        self._expect_text("(")
        init_decl: Declaration | None = None
        init_expr: Expr | None = None
        if self._current().text == ";":
            self._advance()
        elif self._is_declaration_start():
            init_decl = self._parse_declaration()
        else:
            init_expr = self._parse_expression()
            self._expect_text(";")
        cond: Expr | None = None
        if self._current().text != ";":
            cond = self._parse_expression()
        self._expect_text(";")
        step: list[Expr] = []
        if self._current().text != ")":
            step = self._parse_expression_list(")")
        self._expect_text(")")
        body = self._parse_statement()
        return ForStatement(span=self._span(start, self._previous()), init_decl=init_decl, init_expr=init_expr, cond=cond, step=step, body=body)

    def _parse_switch(self) -> SwitchStatement:
        start = self._expect_text("switch")
        self._expect_text("(")
        cond = self._parse_expression()
        self._expect_text(")")
        self._expect_text("{")
        groups: list[SwitchGroup] = []
        while self._current().text != "}":
            label_start = self._current()
            labels: list[SwitchLabel] = []
            while self._current().text in {"case", "default"}:
                labels.append(self._parse_switch_label())
            statements: list[Statement] = []
            while self._current().text not in {"case", "default", "}"}:
                statements.append(self._parse_statement())
            groups.append(SwitchGroup(span=self._span(label_start, self._previous()), labels=labels, statements=statements))
        end = self._expect_text("}")
        return SwitchStatement(span=self._span(start, end), cond=cond, groups=groups)

    def _parse_switch_label(self) -> SwitchLabel:
        start = self._current()
        if self._match_text("case") is not None:
            value = self._parse_expression()
            end = self._expect_text(":")
            return SwitchLabel(span=self._span(start, end), kind="case", value=value)
        self._expect_text("default")
        end = self._expect_text(":")
        return SwitchLabel(span=self._span(start, end), kind="default", value=None)

    def _parse_return(self) -> ReturnStatement:
        start = self._expect_text("return")
        expr: Expr | None = None
        if self._current().text != ";":
            expr = self._parse_expression()
        end = self._expect_text(";")
        return ReturnStatement(span=self._span(start, end), expr=expr)

    def _parse_declaration(self) -> Declaration:
        start = self._current()
        storage: list[str] = []
        qualifiers: list[str] = []
        attrs: list[Attribute] = []
        while True:
            if self._current().text in _STORAGE:
                storage.append(self._advance().text)
            elif self._current().text in _QUALIFIERS:
                qualifiers.append(self._advance().text)
            elif self._current().text == "[[":
                attrs.append(self._parse_attribute())
            else:
                break
        type_spec = self._parse_type_specifier()
        declarators: list[Declarator] = []
        if self._current().text != ";":
            declarators.append(self._parse_declarator())
            while self._match_text(",") is not None:
                declarators.append(self._parse_declarator())
        end = self._expect_text(";")
        return Declaration(
            span=self._span(start, end),
            storage=storage,
            qualifiers=qualifiers,
            attributes=attrs,
            type_spec=type_spec,
            declarators=declarators,
        )

    def _parse_declarator(self) -> Declarator:
        start = self._current()
        name = self._expect_kind("ID").text
        dims: list[Expr] = []
        while self._match_text("[") is not None:
            dims.append(self._parse_expression())
            self._expect_text("]")
        attrs = self._parse_attributes()
        initializer: Initializer | None = None
        if self._match_text("=") is not None:
            initializer = self._parse_initializer()
        return Declarator(span=self._span(start, self._previous()), name=name, dimensions=dims, attributes=attrs, initializer=initializer)

    def _parse_initializer(self) -> Initializer:
        start = self._current()
        if self._match_text("{") is not None:
            items: list[Initializer] = []
            while self._current().text != "}":
                items.append(self._parse_initializer_item())
                if self._match_text(",") is None:
                    break
                if self._current().text == "}":
                    break
            end = self._expect_text("}")
            return ListInitializer(span=self._span(start, end), items=items)
        expr = self._parse_expression()
        return ExprInitializer(span=self._span(start, self._previous()), expr=expr)

    def _parse_initializer_item(self) -> Initializer:
        if self._current().text in {"[", "."}:
            start = self._current()
            designators: list[Designator] = []
            while self._current().text in {"[", "."}:
                if self._match_text("[") is not None:
                    expr = self._parse_expression()
                    end = self._expect_text("]")
                    designators.append(Designator(span=self._span(start, end), kind="index", index=expr))
                else:
                    dot = self._expect_text(".")
                    name = self._expect_kind("ID").text
                    designators.append(Designator(span=self._span(dot, self._previous()), kind="field", field_name=name))
            self._expect_text("=")
            value = self._parse_initializer()
            return DesignatedInitializer(span=self._span(start, self._previous()), designators=designators, value=value)
        return self._parse_initializer()

    def _parse_type_specifier(self) -> TypeSpec:
        start = self._current()
        token = self._advance()
        kind: str
        signed: bool | None = None
        width: int | Expr | None = None
        name: str | None = None
        if token.text in {"signed", "unsigned"}:
            kind = "int"
            signed = token.text == "signed"
            if self._current().text in _SHORTHAND_WIDTHS:
                width = _SHORTHAND_WIDTHS[self._advance().text]
            elif self._match_text("<") is not None:
                width = self._parse_expression(10)
                self._expect_text(">")
        elif token.text in _SHORTHAND_WIDTHS:
            kind = "int"
            signed = True
            width = _SHORTHAND_WIDTHS[token.text]
        elif token.text in {"float", "double"}:
            kind = "float"
            signed = None
            width = 32 if token.text == "float" else 64
        elif token.text == "bool":
            kind = "bool"
            signed = False
            width = 1
        elif token.text == "void":
            kind = "void"
        elif token.text in {"struct", "union", "enum"}:
            kind = token.text
            if self._current().kind == "ID":
                name = self._advance().text
            if self._current().text == "{":
                self._skip_balanced("{", "}")
        elif token.kind == "ID":
            kind = "named"
            name = token.text
        else:
            raise self._error(token, "expected type specifier")
        ptr = None
        if self._current().text in {"*", "&"}:
            ptr = self._advance().text
        return TypeSpec(span=self._span(start, self._previous()), kind=kind, signed=signed, width=width, name=name, ptr=ptr)

    def _skip_balanced(self, open_text: str, close_text: str) -> None:
        depth = 0
        while True:
            token = self._current()
            if token.kind == "EOF":
                raise self._error(token, f"unterminated {open_text} block")
            if token.text == open_text:
                depth += 1
            elif token.text == close_text:
                depth -= 1
                self._advance()
                if depth == 0:
                    return
                continue
            self._advance()

    def _parse_expression_list(self, terminator: str) -> list[Expr]:
        exprs = [self._parse_expression()]
        while self._current().text != terminator and self._match_text(",") is not None:
            exprs.append(self._parse_expression())
        return exprs

    def _parse_expression(self, min_prec: int = 1) -> Expr:
        lhs = self._parse_prefix_expr()
        while True:
            token = self._current()
            if token.text == "?" and 2 >= min_prec:
                start = lhs.span
                self._advance()
                then_expr = self._parse_expression()
                self._expect_text(":")
                else_expr = self._parse_expression(2)
                lhs = ConditionalExpr(span=SourceSpan(self.path, start.start, else_expr.span.end, start.line, start.column), cond=lhs, then_expr=then_expr, else_expr=else_expr)
                continue
            if token.text not in _BINARY_PRECEDENCE:
                break
            prec, assoc = _BINARY_PRECEDENCE[token.text]
            if prec < min_prec:
                break
            op = self._advance().text
            rhs = self._parse_expression(prec if assoc == "right" else prec + 1)
            span = SourceSpan(self.path, lhs.span.start, rhs.span.end, lhs.span.line, lhs.span.column)
            if op in _ASSIGNMENT_OPS:
                lhs = AssignmentExpr(span=span, op=op, lhs=lhs, rhs=rhs)
            else:
                lhs = BinaryExpr(span=span, op=op, lhs=lhs, rhs=rhs)
        return lhs

    def _parse_prefix_expr(self) -> Expr:
        token = self._current()
        if token.text in {"++", "--", "&", "*", "+", "-", "~", "!"}:
            op = self._advance().text
            operand = self._parse_prefix_expr()
            return UnaryExpr(span=self._span(token, self._previous()), op=op, operand=operand, prefix=True)
        if token.text == "(" and self._looks_like_cast():
            start = self._expect_text("(")
            signed: bool | None = None
            target_type: TypeSpec | None = None
            if self._current().text in {"signed", "unsigned"} and self._peek().text == ")":
                signed = self._advance().text == "signed"
            else:
                target_type = self._parse_type_specifier()
            self._expect_text(")")
            operand = self._parse_prefix_expr()
            return CastExpr(span=self._span(start, self._previous()), target_type=target_type, signed=signed, operand=operand)
        return self._parse_postfix_expr()

    def _parse_postfix_expr(self) -> Expr:
        expr = self._parse_primary_expr()
        while True:
            if self._match_text("[") is not None:
                left = self._parse_expression()
                right: Expr | None = None
                if self._match_text(":") is not None:
                    right = self._parse_expression()
                    end = self._expect_text("]")
                    expr = SliceExpr(span=SourceSpan(self.path, expr.span.start, end.end, expr.span.line, expr.span.column), base=expr, left=left, right=right)
                else:
                    end = self._expect_text("]")
                    expr = IndexExpr(span=SourceSpan(self.path, expr.span.start, end.end, expr.span.line, expr.span.column), base=expr, index=left)
                continue
            if self._current().text in {".", "->"}:
                op = self._advance().text
                member = self._expect_kind("ID").text
                expr = MemberExpr(span=SourceSpan(self.path, expr.span.start, self._previous().end, expr.span.line, expr.span.column), base=expr, op=op, member=member)
                continue
            if self._current().text in {"++", "--"}:
                op_tok = self._advance()
                expr = UnaryExpr(span=SourceSpan(self.path, expr.span.start, op_tok.end, expr.span.line, expr.span.column), op=op_tok.text, operand=expr, prefix=False)
                continue
            break
        return expr

    def _parse_primary_expr(self) -> Expr:
        token = self._current()
        if token.kind == "ID":
            name = self._advance().text
            if self._match_text("(") is not None:
                args: list[Expr] = []
                if self._current().text != ")":
                    args = self._parse_expression_list(")")
                end = self._expect_text(")")
                return CallExpr(span=self._span(token, end), callee=name, args=args)
            return ReferenceExpr(span=self._span(token, token), name=name)
        if token.text in {"true", "false"}:
            self._advance()
            return BoolLiteralExpr(span=self._span(token, token), value=token.text == "true")
        if token.kind == "INT":
            self._advance()
            value, width = self._decode_integer_literal(token.text)
            return IntLiteralExpr(span=self._span(token, token), value=value, width=width, raw=token.text)
        if token.kind == "FLOAT":
            self._advance()
            return FloatLiteralExpr(span=self._span(token, token), value=token.text)
        if token.kind == "STRING":
            self._advance()
            if token.text.startswith("'") or token.text.startswith("L'") or token.text.startswith("u'") or token.text.startswith("U'"):
                value = self._decode_char_literal(token.text)
                return CharLiteralExpr(span=self._span(token, token), value=value, raw=token.text)
            return StringLiteralExpr(span=self._span(token, token), value=self._parse_string_token(token))
        if self._match_text("(") is not None:
            start = token
            expr = self._parse_expression()
            end = self._expect_text(")")
            return expr.__class__(**{**expr.__dict__, "span": self._span(start, end)})
        raise self._error(token, "expected expression")

    def _looks_like_cast(self) -> bool:
        if self._current().text != "(":
            return False
        nxt = self._peek()
        if nxt.text in _TYPE_STARTS:
            return True
        if nxt.kind != "ID":
            return False
        depth = 0
        close_idx = None
        for idx in range(self.index, len(self.tokens)):
            tok = self.tokens[idx]
            if tok.text == "(":
                depth += 1
            elif tok.text == ")":
                depth -= 1
                if depth == 0:
                    close_idx = idx
                    break
        if close_idx is None:
            return False
        after = self.tokens[min(close_idx + 1, len(self.tokens) - 1)]
        return after.kind in {"ID", "INT", "FLOAT", "STRING", "true", "false"} or after.text in {
            "(",
            "++",
            "--",
            "~",
            "!",
        }

    def _is_declaration_start(self) -> bool:
        token = self._current()
        if token.text == "[[" or token.text in _STORAGE or token.text in _QUALIFIERS or token.text in _TYPE_STARTS:
            return True
        # Named user types are ambiguous with expressions.  Treat `T x;` and
        # `T *x;`/`T &x;` as declarations, but leave `foo(...)` as expression.
        return token.kind == "ID" and self._peek().kind == "ID"

    def _parse_string_token(self, token: Token) -> str:
        text = token.text
        if text.startswith(("u8", "u", "U", "L")):
            text = re.sub(r"^(u8|u|U|L)", "", text)
        try:
            value = py_ast.literal_eval(text)
        except Exception as exc:  # pragma: no cover - defensive diagnostics path.
            raise self._error(token, f"invalid string literal {token.text!r}") from exc
        return str(value)

    def _decode_char_literal(self, text: str) -> int:
        text = re.sub(r"^(u|U|L)", "", text)
        try:
            value = py_ast.literal_eval(text)
        except Exception:
            value = text.strip("'")
        return ord(str(value)[0]) if value else 0

    def _decode_integer_literal(self, text: str) -> tuple[int, int]:
        raw = text.lower().replace("_", "")
        raw = re.sub(r"[ul]+$", "", raw)
        if "'" in raw:
            width_text, value_text = raw.split("'", 1)
            width = int(width_text)
            if value_text.startswith("s"):
                value_text = value_text[1:]
            radix_char, digits = value_text[0], value_text[1:]
            radix = {"b": 2, "o": 8, "d": 10, "h": 16}[radix_char]
            return int(digits, radix), width
        value = int(raw, 0)
        if raw.startswith("0b"):
            width = max(1, len(raw) - 2)
        elif raw.startswith("0x"):
            width = max(1, (len(raw) - 2) * 4)
        elif raw.startswith("0") and len(raw) > 1:
            width = max(1, (len(raw) - 1) * 3)
        else:
            width = max(1, value.bit_length())
        return value, width


__all__ = ["CoreDSLParseError", "parse_file", "parse_text"]
