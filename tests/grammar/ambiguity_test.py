#!/usr/bin/env python3
import os
import shutil
import subprocess
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[2]
ENGINE = ROOT / "_build" / "default" / "tools" / "ambiguity" / "engine" / "ambiguity_search.exe"
PARSER_SHAPE = ROOT / "_build" / "default" / "tools" / "inspect" / "parser_shape.exe"
GRAMMAR = ROOT / "lib" / "cst" / "parser.mly"


def engine_environment() -> dict[str, str] | None:
    menhir = os.environ.get("AMBIGUITY_MENHIR") or shutil.which("menhir")
    if not ENGINE.exists() or not PARSER_SHAPE.exists() or menhir is None:
        return None
    return {
        **os.environ,
        "AMBIGUITY_MENHIR": menhir,
        "AMBIGUITY_MEMORY_MB": "64",
        "AMBIGUITY_MAX_FRONTIER_RATIO": "1.0",
        "AMBIGUITY_JOBS": "1",
    }


class ParserGrammarAmbiguityTests(unittest.TestCase):
    def setUp(self) -> None:
        self.environment = engine_environment()
        if self.environment is None:
            self.skipTest(
                "requires built ambiguity_search/parser_shape executables and menhir"
            )

    def check(self, tokens: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [str(ENGINE), "--check-tokens", tokens, str(GRAMMAR)],
            env=self.environment,
            text=True,
            capture_output=True,
            timeout=120,
        )

    def assert_derivations(self, tokens: str, source: str, expected: int) -> None:
        # How many complete parses the grammar gives this token sequence: 0 is
        # rejected, 1 is accepted and unambiguous, 2 or more is an ambiguity.
        # No tree shape is asserted, so this reaches sequences that are meant
        # to have no tree at all.
        result = self.check(tokens)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        # The whole line, so that a count of 10 cannot satisfy an expected 1.
        reported = [
            line.strip()
            for line in result.stdout.splitlines()
            if line.startswith("Accepting derivations:")
        ]
        self.assertEqual(
            reported,
            [f"Accepting derivations: {expected}"],
            f"{source}\n{result.stdout}",
        )

    def assert_grouping(self, tokens: str, source: str, expected: str) -> None:
        result = self.check(tokens)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Accepting derivations: 1", result.stdout)

        parsed = subprocess.run(
            [str(PARSER_SHAPE), source],
            text=True,
            capture_output=True,
            timeout=30,
        )
        self.assertEqual(parsed.returncode, 0, parsed.stdout + parsed.stderr)
        self.assertEqual(parsed.stdout.strip(), expected)

    def test_shorthand_body_keeps_the_nearest_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT QSTNMARK UIDENT LPAREN RPAREN THICK_ARROW "
            "FALSE LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort Int ? Int() => false(); }",
            "lambda(call(bool))",
        )

    def test_parentheses_allow_calling_the_lambda(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LPAREN "
            "UIDENT QSTNMARK UIDENT LPAREN RPAREN THICK_ARROW FALSE "
            "RPAREN LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort (Int ? Int() => false)(); }",
            "call(paren(lambda(bool)))",
        )

    def test_shorthand_body_keeps_the_nearest_field_access(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT QSTNMARK UIDENT LPAREN RPAREN THICK_ARROW "
            "FALSE DOT LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort Int ? Int() => false.length; }",
            "lambda(dot(bool))",
        )

    def test_parentheses_allow_field_access_on_the_lambda(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LPAREN "
            "UIDENT QSTNMARK UIDENT LPAREN RPAREN THICK_ARROW FALSE "
            "RPAREN DOT LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort (Int ? Int() => false).length; }",
            "dot(paren(lambda(bool)))",
        )

    def test_mixed_postfix_chain_stays_in_the_lambda_body(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT QSTNMARK UIDENT LPAREN RPAREN THICK_ARROW "
            "LIDENT LPAREN RPAREN DOT LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort Int ? Int() => value().field; }",
            "lambda(dot(call(name)))",
        )

    def test_prefix_wraps_the_mixed_postfix_chain(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT QSTNMARK UIDENT LPAREN RPAREN THICK_ARROW "
            "TILDE LIDENT LPAREN RPAREN DOT LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort Int ? Int() => ~value().field; }",
            "lambda(flip(dot(call(name))))",
        )

    def test_dot_constructor_has_one_constructor_reading(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT DOT LIDENT LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort Vector2.zeros(); }",
            "named_ctor()",
        )

    def test_spawn_takes_the_outer_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "SPAWN FALSE LPAREN RPAREN LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort spawn false()(); }",
            "spawn(call(call(bool)))",
        )

    def test_parentheses_allow_calling_what_a_spawn_produces(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LPAREN "
            "SPAWN FALSE LPAREN RPAREN RPAREN LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort (spawn false())(); }",
            "call(paren(spawn(call(bool))))",
        )

    def test_comptime_takes_the_outer_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "COMPTIME FALSE LPAREN RPAREN LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort comptime false()(); }",
            "comptime(call(call(bool)))",
        )

    def test_parentheses_allow_calling_what_a_comptime_call_produces(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LPAREN "
            "COMPTIME FALSE LPAREN RPAREN RPAREN LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort (comptime false())(); }",
            "call(paren(comptime(call(bool))))",
        )

    def test_a_handler_after_a_comptime_call_has_one_reading(self) -> None:
        # The fork of the `?` `??` census row: the handler goes on the marked
        # call, or on a call the marked call is the callee of, which no `(`
        # follows, so one reading survives.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "COMPTIME LIDENT LPAREN RPAREN QSTNQSTN FALSE SEMICOLON RCURLY EOF",
            "Int length() { abort comptime f() ?? false; }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY "
            "COMPTIME LIDENT LPAREN RPAREN QSTNQSTN FALSE SEMICOLON RCURLY EOF",
            "Int length() { comptime f() ?? false; }",
            1,
        )

    def test_leading_reference_binds_the_lambda_return_type(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "AMPERSAND UIDENT LPAREN RPAREN THICK_ARROW FALSE SEMICOLON RCURLY EOF",
            "Int length() { abort &Int () => false; }",
            "lambda(bool)",
        )

    def test_an_expression_takes_no_leading_reference(self) -> None:
        # `&` marks a type; storing a place into an `&` slot mints the
        # reference, so no expression is prefixed with one.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT AMPERSAND LPAREN "
            "UIDENT LPAREN RPAREN THICK_ARROW FALSE RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort &(Int () => false); }",
            0,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LPAREN AMPERSAND "
            "LIDENT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { register(&node); }",
            0,
        )

    def test_a_trailing_block_joins_the_outer_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN FALSE LPAREN RPAREN RPAREN LCURLY RCURLY "
            "RCURLY EOF",
            "Int length() { abort value(false()) { } }",
            "call(name, call(bool), block)",
        )

    def test_both_spellings_of_a_block_argument_are_arguments(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN LCURLY ABORT FALSE SEMICOLON RCURLY RPAREN "
            "LCURLY RCURLY RCURLY EOF",
            "Int length() { abort value({ abort false; }) { } }",
            "call(name, block, block)",
        )

    def test_a_binder_and_a_parenthesized_name_each_parse_once(self) -> None:
        # After `( name` the parser forks at `)`: a binder `(name);`
        # (control-flow.md §2.5), or a parenthesized name a statement goes on
        # with. The `;` settles it, so each has one parse.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LPAREN INT RPAREN LCURLY "
            "LPAREN LIDENT RPAREN SEMICOLON RCURLY RCURLY EOF",
            "Unit f() { loop(3) { (i); } }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LPAREN LIDENT RPAREN EXCL LIDENT "
            "LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { (gauge)!step(); }",
            1,
        )

    def test_a_trailing_block_reaches_a_method_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN RPAREN COLON LIDENT LPAREN RPAREN LCURLY RCURLY "
            "RCURLY EOF",
            "Int length() { abort value():length() { } }",
            "meth(call(name), name, block)",
        )

    def test_a_match_keeps_the_brace_that_holds_its_arms(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "MATCH LPAREN LIDENT LPAREN RPAREN RPAREN LCURLY RCURLY "
            "RCURLY EOF",
            "Int length() { abort match (value()) { } }",
            "match(call(name))",
        )

    def test_a_scrutinee_closes_its_own_block_inside_the_parentheses(
        self,
    ) -> None:
        # The scrutinee's `)` is written after its trailing block, so the block
        # is the call's and the brace that follows holds the arms.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "MATCH LPAREN LIDENT LPAREN RPAREN LCURLY RCURLY RPAREN "
            "LCURLY RCURLY RCURLY EOF",
            "Int length() { abort match (value() { }) { } }",
            "match(call(name, block))",
        )

    def test_the_scrutinee_parentheses_end_it_before_the_arms_brace(
        self,
    ) -> None:
        # An expression may end in a brace of its own -- a constructor's field
        # body, a map literal, a call's trailing argument -- so a bare scrutinee
        # would leave the following `{` with two owners, and an operator gives
        # each owner enough to finish on. The `)` names the owner before the
        # brace is read, so the bare spelling is not a sentence and each
        # grouping has to be written out.
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH UIDENT LCURLY RCURLY LESSEQ UIDENT "
            "LCURLY RCURLY EOF",
            "x Foo = match A { } <= B { }",
            0,
        )
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH LPAREN LIDENT RPAREN LCURLY RCURLY "
            "LESSEQ UIDENT LCURLY RCURLY EOF",
            "x Foo = match (a) { } <= B { }",
            1,
        )
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH LPAREN UIDENT LCURLY RCURLY LESSEQ "
            "LIDENT RPAREN LCURLY RCURLY EOF",
            "x Foo = match (A { } <= b) { }",
            1,
        )

    def test_a_postfix_call_reaches_the_arms_brace_the_same_way(self) -> None:
        # An operator is not what supplies the second owner: a postfix call on
        # the match itself does as well, since a call may trail a block. The
        # search finds this shape and the operator shape as two families of the
        # bare spelling; the parentheses settle both.
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH UIDENT LCURLY RCURLY LPAREN RPAREN "
            "LCURLY RCURLY EOF",
            "x Foo = match A { } ( ) { }",
            0,
        )
        # A value that closes on a `}` takes no call, so the call is written
        # on the parenthesized match, and on the parenthesized constructor
        # inside the scrutinee list.
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH LPAREN LIDENT RPAREN LCURLY RCURLY "
            "LPAREN RPAREN LCURLY RCURLY EOF",
            "x Foo = match (a) { } ( ) { }",
            0,
        )
        self.assert_derivations(
            "LIDENT UIDENT EQUAL LPAREN MATCH LPAREN LIDENT RPAREN LCURLY "
            "RCURLY RPAREN LPAREN RPAREN LCURLY RCURLY EOF",
            "x Foo = (match (a) { }) ( ) { }",
            1,
        )
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH LPAREN UIDENT LCURLY RCURLY LPAREN "
            "RPAREN RPAREN LCURLY RCURLY EOF",
            "x Foo = match (A { } ( )) { }",
            0,
        )
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH LPAREN LPAREN UIDENT LCURLY RCURLY "
            "RPAREN LPAREN RPAREN RPAREN LCURLY RCURLY EOF",
            "x Foo = match ((A { }) ( )) { }",
            1,
        )

    def test_a_value_closed_by_a_brace_takes_no_call_or_subscript(self) -> None:
        # After the `}` of a match, a map literal, an `init` or a constructor
        # call by fields, a `(` or `[` opens the next statement: it is not a
        # call or subscript on that value (lexical.md §6.3). Were it both, a
        # statement like this one would have two complete parses.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT MATCH LPAREN LIDENT "
            "RPAREN LCURLY RCURLY LPAREN LIDENT RPAREN LPAREN RPAREN SEMICOLON "
            "RCURLY EOF",
            "Unit f() { abort match (x) { } (y)(); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LCURLY LIDENT COMMA "
            "LIDENT SEMICOLON RCURLY LBRACKET LIDENT RBRACKET LPAREN RPAREN "
            "SEMICOLON RCURLY EOF",
            "Unit f() { abort { k, v; } [y](); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT UIDENT LCURLY LIDENT "
            "SEMICOLON RCURLY LPAREN LIDENT RPAREN LPAREN RPAREN SEMICOLON "
            "RCURLY EOF",
            "Unit f() { abort Foo { a; } (y)(); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT INIT LCURLY LIDENT "
            "SEMICOLON RCURLY LPAREN LIDENT RPAREN LPAREN RPAREN SEMICOLON "
            "RCURLY EOF",
            "Unit f() { abort init { a; } (y)(); }",
            1,
        )
        # With nothing to open a call, the `(y);` reads only as a block's
        # binder, which the statement check rejects outside a block argument.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT MATCH LPAREN LIDENT "
            "RPAREN LCURLY RCURLY LPAREN LIDENT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { abort match (x) { } (y); }",
            1,
        )

    def test_a_value_closed_by_a_brace_takes_a_member_postfix(self) -> None:
        # `.`, `:` and `!` open no statement, so after a match, an `init` or a
        # constructor call by fields the next token alone determines whether the
        # value goes on (syntax.md §4.9).
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT MATCH LPAREN LIDENT "
            "RPAREN LCURLY RCURLY DOT LIDENT SEMICOLON RCURLY EOF",
            "Unit f() { abort match (x) { }.y; }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT MATCH LPAREN LIDENT "
            "RPAREN LCURLY RCURLY COLON LIDENT LPAREN RPAREN SEMICOLON "
            "RCURLY EOF",
            "Unit f() { abort match (x) { }:m(); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT UIDENT LCURLY LIDENT "
            "SEMICOLON RCURLY EXCL LIDENT LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { abort Foo { a; }!m(); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT INIT LCURLY LIDENT "
            "SEMICOLON RCURLY COLON LIDENT LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { abort init { a; }:m(); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT UIDENT LCURLY LIDENT "
            "SEMICOLON RCURLY DOT LIDENT PLUS INT SEMICOLON RCURLY EOF",
            "Unit f() { abort Foo { a; }.y + 1; }",
            1,
        )
        self.assert_derivations(
            "LIDENT UIDENT EQUAL UIDENT LCURLY LIDENT SEMICOLON RCURLY DOT "
            "LIDENT SEMICOLON EOF",
            "x Foo = Foo { a; }.y;",
            1,
        )
        # A statement may open with one, as an assignment target or a call.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY UIDENT LCURLY LIDENT "
            "SEMICOLON RCURLY DOT LIDENT EQUAL INT SEMICOLON RCURLY EOF",
            "Unit f() { Foo { a; }.y = 1; }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY UIDENT LCURLY LIDENT "
            "SEMICOLON RCURLY COLON LIDENT LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { Foo { a; }:m(); }",
            1,
        )
        # The statement now ends after the field, so it owes its `;`.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT MATCH LPAREN LIDENT "
            "RPAREN LCURLY RCURLY DOT LIDENT RCURLY EOF",
            "Unit f() { abort match (x) { }.y }",
            0,
        )
        # A trailing argument's `}` ends its statement (syntax.md §4.8).
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LIDENT LPAREN RPAREN "
            "LCURLY RCURLY DOT LIDENT SEMICOLON RCURLY EOF",
            "Unit f() { abort run() { }.y; }",
            0,
        )
        # A map literal is continued through parentheses: written first in a
        # statement it would open it with a `{` (lexical.md §6.3.1).
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LCURLY LIDENT COMMA "
            "LIDENT SEMICOLON RCURLY DOT LIDENT SEMICOLON RCURLY EOF",
            "Unit f() { abort { k, v; }.y; }",
            0,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LPAREN LCURLY LIDENT "
            "COMMA LIDENT SEMICOLON RCURLY RPAREN DOT LIDENT SEMICOLON "
            "RCURLY EOF",
            "Unit f() { abort ({ k, v; }).y; }",
            1,
        )

    def test_several_scrutinees_share_one_pair_of_parentheses(self) -> None:
        # The parentheses delimit the list; they do not build a value out of it.
        self.assert_derivations(
            "LIDENT UIDENT EQUAL MATCH LPAREN LIDENT COMMA LIDENT RPAREN "
            "LCURLY RCURLY EOF",
            "x Foo = match (left, right) { }",
            1,
        )

    def test_a_brace_argument_is_told_from_a_block_by_its_first_mark(
        self,
    ) -> None:
        # `,` after the first expression opens a map entry's value; `;` ends a
        # statement. The two never compete for the same text.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN LCURLY LIDENT COMMA FALSE SEMICOLON RCURLY RPAREN "
            "SEMICOLON RCURLY EOF",
            "Int length() { abort value({ first, false; }); }",
            "call(name, map(name, bool))",
        )
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN LCURLY ABORT FALSE SEMICOLON RCURLY RPAREN "
            "SEMICOLON RCURLY EOF",
            "Int length() { abort value({ abort false; }); }",
            "call(name, block)",
        )

    def test_a_map_literal_may_trail_a_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN RPAREN LCURLY LIDENT COMMA FALSE SEMICOLON RCURLY "
            "RCURLY EOF",
            "Int length() { abort value() { first, false; } }",
            "call(name, map(name, bool))",
        )

    def test_a_terminator_separates_two_adjacent_import_readings(self) -> None:
        # The one obligation in docs/ambiguity/README.md that turned out to be a bug
        # rather than a fork: `import core$ main Unit() { }` had two complete
        # derivations, since both readings are a run of declarations. Each is
        # reachable on its own once the `;` marks where the import stops, and
        # the unterminated spelling is no longer a program at all.
        self.assert_derivations(
            "IMPORT LIDENT DOLLAR LIDENT UIDENT LPAREN RPAREN LCURLY RCURLY EOF",
            "import core$ main Unit() { }",
            0,
        )
        self.assert_derivations(
            "IMPORT LIDENT DOLLAR SEMICOLON LIDENT UIDENT LPAREN RPAREN "
            "LCURLY RCURLY EOF",
            "import core$; main Unit() { }",
            1,
        )
        self.assert_derivations(
            "IMPORT LIDENT DOLLAR LIDENT SEMICOLON UIDENT LPAREN RPAREN "
            "LCURLY RCURLY EOF",
            "import core$main; Unit() { }",
            1,
        )
        # The shorthand body reaches the same fork, and a body holds the same
        # two forms as package scope does.
        self.assert_derivations(
            "IMPORT LIDENT DOLLAR LIDENT UIDENT LPAREN RPAREN THICK_ARROW "
            "INT SEMICOLON EOF",
            "import core$ main Int() => 1;",
            0,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY IMPORT LIDENT DOLLAR LIDENT "
            "UIDENT LPAREN RPAREN LCURLY RCURLY RCURLY EOF",
            "Unit f() { import core$ main Unit() { } }",
            0,
        )

    def test_a_trailing_block_joins_a_constructor_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT LPAREN LIDENT RPAREN LCURLY RCURLY RCURLY EOF",
            "Int length() { abort Vector2(first) { } }",
            "ctor(name, block)",
        )

    def test_a_trailing_block_reaches_a_named_constructor(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT DOT LIDENT LPAREN LIDENT RPAREN LCURLY RCURLY RCURLY EOF",
            "Int length() { abort Vector2.fromPair(first) { } }",
            "named_ctor(name, block)",
        )

    def test_a_map_literal_may_trail_a_constructor_call(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT LPAREN LIDENT RPAREN LCURLY LIDENT COMMA FALSE SEMICOLON "
            "RCURLY RCURLY EOF",
            "Int length() { abort Vector2(first) { second, false; } }",
            "ctor(name, map(name, bool))",
        )

    def test_an_empty_argument_list_keeps_the_lambda_reading(self) -> None:
        # `Foo() { ... }` is a lambda literal whose return type is `Foo`
        # (syntax.md §3.8), and in statement position a constructor
        # declaration as well. A nullary constructor call may not trail,
        # because it would be spelled exactly that way; the block goes inside
        # the argument list instead (syntax.md §4.8).
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT LPAREN RPAREN LCURLY RCURLY RCURLY EOF",
            "Int length() { abort Vector2() { } }",
            "lambda(block)",
        )
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT LPAREN LCURLY RCURLY RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort Vector2({ }); }",
            "ctor(block)",
        )

    def test_a_constructor_scrutinee_closes_itself_the_same_way(
        self,
    ) -> None:
        # A constructor call reaches the trailing form through its own
        # production, and the scrutinee parentheses close it just as they close
        # a function call's.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "MATCH LPAREN UIDENT LPAREN LIDENT RPAREN LCURLY RCURLY RPAREN "
            "LCURLY RCURLY RCURLY EOF",
            "Int length() { abort match (Vector2(first) { }) { } }",
            "match(ctor(name, block))",
        )
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "MATCH LPAREN UIDENT LPAREN LIDENT RPAREN RPAREN LCURLY RCURLY "
            "RCURLY EOF",
            "Int length() { abort match (Vector2(first)) { } }",
            "match(ctor(name))",
        )

    def test_nothing_continues_a_constructor_call_past_its_trailing_block(
        self,
    ) -> None:
        # The `}` ends the statement, so neither a `;` nor a further call may
        # follow it, and a field-constructor call has no `)` to elide and so
        # never trails at all.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY UIDENT LPAREN LIDENT RPAREN "
            "LCURLY RCURLY SEMICOLON RCURLY EOF",
            "Unit f() { Vector2(first) { }; }",
            0,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY UIDENT LPAREN LIDENT RPAREN "
            "LCURLY RCURLY LPAREN RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { Vector2(first) { } (); }",
            0,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY UIDENT LCURLY LIDENT EQUAL "
            "LIDENT SEMICOLON RCURLY LCURLY RCURLY RCURLY EOF",
            "Unit f() { Vector2{ x = first; } { } }",
            0,
        )

    def test_the_instantiation_shorthand_takes_a_trailing_block(self) -> None:
        # `name VarType(args, ...)` is a constructor call with an identifier in front
        # of it, so it trails on the same terms. The empty list is the lambda
        # variable's, for the same reason the bare call's is the lambda
        # literal's.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT LPAREN LIDENT "
            "RPAREN LCURLY RCURLY RCURLY EOF",
            "Unit f() { v Vector2(first) { } }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT LPAREN RPAREN "
            "LCURLY RCURLY RCURLY EOF",
            "Unit f() { v Vector2() { } }",
            1,
        )

    def test_the_roaming_instantiation_shorthand_has_one_reading(self) -> None:
        # `name ^VarType(args, ...)` is the same shorthand behind a `^`, so it
        # meets the same forks: against `name ^VarType = expr`, and against a
        # lambda variable returning `^VarType`, which still owns the empty
        # list before a trailing block.
        cases = [
            (
                "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT CARET UIDENT LPAREN "
                "LIDENT RPAREN SEMICOLON RCURLY EOF",
                "Unit f() { v ^Car(first); }",
            ),
            (
                "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT CARET UIDENT DOT "
                "LIDENT LPAREN LIDENT RPAREN SEMICOLON RCURLY EOF",
                "Unit f() { v ^Car.compact(first); }",
            ),
            (
                "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT CARET UIDENT LCURLY "
                "LIDENT EQUAL LIDENT SEMICOLON RCURLY RCURLY EOF",
                "Unit f() { v ^Car{ id = first; } }",
            ),
            (
                "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT CARET UIDENT LCURLY "
                "LIDENT SEMICOLON RCURLY RCURLY EOF",
                "Unit f() { v ^Car{ id; } }",
            ),
            (
                "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT CARET UIDENT LPAREN "
                "LIDENT RPAREN LCURLY RCURLY RCURLY EOF",
                "Unit f() { v ^Car(first) { } }",
            ),
            (
                "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT CARET UIDENT LPAREN "
                "RPAREN LCURLY RCURLY RCURLY EOF",
                "Unit f() { v ^Car() { } }",
            ),
        ]
        for tokens, source in cases:
            with self.subTest(source=source):
                self.assert_derivations(tokens, source, 1)

    def test_bare_type_member_has_one_value_reading(self) -> None:
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT DOT LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort Colors.red; }",
            "type_member",
        )

    def test_a_type_passed_as_a_value_is_not_a_postfix_base(self) -> None:
        # A type is an expression but never a postfix base. An ordinary
        # call takes one as an argument, while constructors and type members
        # retain their existing readings.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "LIDENT LPAREN UIDENT RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort register(Int); }",
            1,
        )
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT LPAREN LIDENT RPAREN SEMICOLON RCURLY EOF",
            "Int length() { abort Int(seed); }",
            "ctor(name)",
        )
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT "
            "UIDENT DOT LIDENT DOT LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort Operator.add.identity; }",
            "dot(type_member)",
        )

    def test_any_type_may_be_passed_to_any_call(self) -> None:
        # Every call takes any type as a positional argument, and a `[` after
        # a type can only open its argument list (lexical.md §5).
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT LPAREN UIDENT "
            "COMMA INT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { arr Array(Int, 10000); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT LPAREN UIDENT LBRACKET "
            "UIDENT COMMA INT RBRACKET COMMA INT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { room Slots(Array[Int, 4], 2); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT LPAREN AMPERSAND "
            "UIDENT COMMA INT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { room Slots(&Int, 2); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT LPAREN LBRACKET UIDENT "
            "PIPE UIDENT RBRACKET COMMA INT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { room Slots([Int|Int], 2); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LPAREN UIDENT LBRACKET "
            "UIDENT COMMA INT RBRACKET RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { register(Array[Int, 4]); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LPAREN AMPERSAND "
            "UIDENT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { register(&Int); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LPAREN UIDENT "
            "LESS UIDENT COMMA INT MORE RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { register(Array<Int, 4>); }",
            0,
        )

    def test_and_groups_below_every_comparison(self) -> None:
        # operators.md §3: `and` is level 5 and every comparison level 4, so
        # both comparisons close before it joins them.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LIDENT MORE LIDENT "
            "AND LIDENT MORE LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort a > b and c > d; }",
            "and(more(name, name), more(name, name))",
        )
        # `*`, for contrast, is level 2: it binds inside the comparison and
        # `>` groups left.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LIDENT MORE LIDENT "
            "STAR LIDENT MORE LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort a > b * c > d; }",
            "more(more(name, mul(name, name)), name)",
        )

    def test_and_binds_tighter_than_or(self) -> None:
        # §3's own example: `and` at level 5 closes before `or` at level 6.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LIDENT EQEQ LIDENT "
            "AND LIDENT EQEQ LIDENT OR LIDENT EQEQ LIDENT "
            "SEMICOLON RCURLY EOF",
            "Int length() { abort a == b and c == d or e == f; }",
            "or(and(eq(name, name), eq(name, name)), eq(name, name))",
        )
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LIDENT OR LIDENT AND "
            "LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort a or b and c; }",
            "or(name, and(name, name))",
        )
        # Each groups left with itself.
        self.assert_grouping(
            "UIDENT LIDENT LPAREN RPAREN LCURLY ABORT LIDENT AND LIDENT AND "
            "LIDENT SEMICOLON RCURLY EOF",
            "Int length() { abort a and b and c; }",
            "and(and(name, name), name)",
        )

    def test_a_type_is_never_parenthesised(self) -> None:
        # syntax.md §2.4 has no parenthesised type. With one, `p (Int) = ...`
        # was both a declaration of `p` and an assignment to the call
        # `p(Int)`, and the parser stopped on the ambiguity. Without one, the
        # call is the only reading -- a call takes a type as its argument --
        # and the checker rejects assigning to it, as to `p(x)`.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LPAREN UIDENT RPAREN "
            "EQUAL UIDENT LPAREN INT RPAREN SEMICOLON RCURLY EOF",
            "Unit f() { p (Int) = Int(1); }",
            1,
        )
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LBRACKET LPAREN UIDENT "
            "QSTNMARK UIDENT RPAREN PIPE UIDENT RBRACKET EQUAL LIDENT SEMICOLON "
            "RCURLY EOF",
            "Unit f() { p [(Int?Unit)|Int] = q; }",
            0,
        )

    def test_an_abort_type_stays_with_the_return_type_it_follows(
        self,
    ) -> None:
        # syntax.md §2.13: `[Int?Unit|Int]` is a function type returning
        # `Int?Unit`, in a declaration and in a verb's return position alike.
        # A `?` outside the brackets belongs to the enclosing return type, so
        # `Int?[Unit|Int] make()` returns `Int` and aborts with the function
        # type.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT LBRACKET UIDENT QSTNMARK "
            "UIDENT PIPE UIDENT RBRACKET EQUAL LIDENT SEMICOLON RCURLY EOF",
            "Unit f() { p [Int?Unit|Int] = q; }",
            1,
        )
        self.assert_derivations(
            "LBRACKET UIDENT QSTNMARK UIDENT PIPE UIDENT RBRACKET LIDENT LPAREN "
            "RPAREN THICK_ARROW LIDENT SEMICOLON EOF",
            "[Int?Unit|Int] make() => q;",
            1,
        )
        self.assert_derivations(
            "UIDENT QSTNMARK LBRACKET UIDENT PIPE UIDENT RBRACKET LIDENT LPAREN "
            "RPAREN THICK_ARROW LIDENT SEMICOLON EOF",
            "Int?[Unit|Int] make() => q;",
            1,
        )
        # A local's type takes no abort type, inside a function type or not.
        self.assert_derivations(
            "UIDENT LIDENT LPAREN RPAREN LCURLY LIDENT UIDENT QSTNMARK LBRACKET "
            "UIDENT PIPE UIDENT RBRACKET EQUAL LIDENT SEMICOLON RCURLY EOF",
            "Unit f() { p Int?[Unit|Int] = q; }",
            0,
        )


if __name__ == "__main__":
    unittest.main()
