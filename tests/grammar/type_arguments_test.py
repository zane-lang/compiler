"""A type is an expression: an argument or an operator's operand (operators.md
§2.8), never a postfix base, and a `[ ]` after it is its argument list."""

import subprocess
import unittest

from tests.ambiguity.engine_support import ENGINE, ROOT, engine_environment


class TypeValueTests(unittest.TestCase):
    def test_a_type_is_an_expression_with_one_reading(self) -> None:
        environment = engine_environment()
        if environment is None:
            self.skipTest("requires the ambiguity engine and Menhir")
        cases = (
            # Any call takes a whole type as an argument.
            ("x Result = Ctor(Int);", "UIDENT LPAREN UIDENT RPAREN SEMICOLON", 1),
            ("x Result = Ctor(pkg$Int);", "UIDENT LPAREN LIDENT DOLLAR UIDENT RPAREN SEMICOLON", 1),
            ("x Result = Ctor(Int) {}",
             "UIDENT LPAREN UIDENT RPAREN LCURLY RCURLY", 1),
            ("x Result = Ctor(Array[Pair[T], n]);",
             "UIDENT LPAREN UIDENT LBRACKET UIDENT LBRACKET UIDENT RBRACKET COMMA LIDENT RBRACKET RPAREN SEMICOLON", 1),
            ("x Result = Ctor(&Foo[Int], 2);",
             "UIDENT LPAREN AMPERSAND UIDENT LBRACKET UIDENT RBRACKET COMMA INT RPAREN SEMICOLON", 1),
            ("x Result = func(Foo[1], 2);",
             "LIDENT LPAREN UIDENT LBRACKET INT RBRACKET COMMA INT RPAREN SEMICOLON", 1),
            ("x Result = obj!add(Foo[Int]);",
             "LIDENT EXCL LIDENT LPAREN UIDENT LBRACKET UIDENT RBRACKET RPAREN SEMICOLON", 1),
            # A function type is a type like any other: the `|` inside its
            # `[ ]` sets it apart from an array literal.
            ("x Result = func([Int|Int]);",
             "LIDENT LPAREN LBRACKET UIDENT PIPE UIDENT RBRACKET RPAREN SEMICOLON", 1),
            ("x Result = func([Unit|]);",
             "LIDENT LPAREN LBRACKET UIDENT PIPE RBRACKET RPAREN SEMICOLON", 1),
            ("x Result = func([Int|this Foo, Int] mut);",
             "LIDENT LPAREN LBRACKET UIDENT PIPE THIS UIDENT COMMA UIDENT RBRACKET MUT RPAREN SEMICOLON", 1),
            ("x Result = func([Int?Err|Int]);",
             "LIDENT LPAREN LBRACKET UIDENT QSTNMARK UIDENT PIPE UIDENT RBRACKET RPAREN SEMICOLON", 1),
            ("x Result = func([Int]);",
             "LIDENT LPAREN LBRACKET UIDENT RBRACKET RPAREN SEMICOLON", 1),
            # A type is an operand of any operator.
            ("x Result = Count(3) * Int;",
             "UIDENT LPAREN INT RPAREN STAR UIDENT SEMICOLON", 1),
            ("x Result = Int * count;", "UIDENT STAR LIDENT SEMICOLON", 1),
            ("x Result = 1 + Int;", "INT PLUS UIDENT SEMICOLON", 1),
            ("x Result = Ctor(Int + 1);", "UIDENT LPAREN UIDENT PLUS INT RPAREN SEMICOLON", 1),
            ("x Result = a < Int;", "LIDENT LESS UIDENT SEMICOLON", 1),
            ("x Result = Int < b;", "UIDENT LESS LIDENT SEMICOLON", 1),
            ("x Result = Foo[Int] == [Int|Int];",
             "UIDENT LBRACKET UIDENT RBRACKET EQEQ LBRACKET UIDENT PIPE UIDENT RBRACKET SEMICOLON", 1),
            ("x Result = ~Int;", "TILDE UIDENT SEMICOLON", 1),
            ("x Result = Int;", "UIDENT SEMICOLON", 1),
            ("x Result = (Int);", "LPAREN UIDENT RPAREN SEMICOLON", 1),
            ("x Result = [Int];", "LBRACKET UIDENT RBRACKET SEMICOLON", 1),
            # `<` and `>` are comparisons only, so the old argument list is
            # two comparisons that cannot close.
            ("x Result = Foo<Int>;", "UIDENT LESS UIDENT MORE SEMICOLON", 0),
            ("x Result = Ctor(Array<Int, 4>);",
             "UIDENT LPAREN UIDENT LESS UIDENT COMMA INT MORE RPAREN SEMICOLON", 0),
            # A type is never a postfix base: no call, subscript or member
            # follows one, and a call takes no type-argument list.
            ("x Result = Vector[Int](Int(2));",
             "UIDENT LBRACKET UIDENT RBRACKET LPAREN UIDENT LPAREN INT RPAREN RPAREN SEMICOLON", 0),
            ("x Result = f[Int](x);",
             "LIDENT LBRACKET UIDENT RBRACKET LPAREN LIDENT RPAREN SEMICOLON", 1),
            ("x Result = Foo[Int].zero;",
             "UIDENT LBRACKET UIDENT RBRACKET DOT LIDENT SEMICOLON", 0),
            ("x Result = [Int|Int](n Int) => n;",
             "LBRACKET UIDENT PIPE UIDENT RBRACKET LPAREN LIDENT UIDENT RPAREN THICK_ARROW LIDENT SEMICOLON", 1),
            # A lambda's return type is still read up to its `(`.
            ("x Result = Ctor(Int[Int]() {});",
             "UIDENT LPAREN UIDENT LBRACKET UIDENT RBRACKET LPAREN RPAREN LCURLY RCURLY RPAREN SEMICOLON", 1),
            ("x Result = Ctor(&Foo() {});",
             "UIDENT LPAREN AMPERSAND UIDENT LPAREN RPAREN LCURLY RCURLY RPAREN SEMICOLON", 1),
            ("x Result = Ctor(&&Foo);", "UIDENT LPAREN AMPERSAND AMPERSAND UIDENT RPAREN SEMICOLON", 0),
            # A field constructor's entry takes any expression, so a type
            # parses there; the checker rejects storing it.
            ("x Result = Ctor{kind = Int;}",
             "UIDENT LCURLY LIDENT EQUAL UIDENT SEMICOLON RCURLY", 1),
        )
        for source, value, expected in cases:
            with self.subTest(source=source):
                result = subprocess.run(
                    [str(ENGINE), "--check-tokens",
                     f"LIDENT UIDENT EQUAL {value} EOF",
                     str(ROOT / "lib/cst/parser.mly")],
                    env=environment, text=True, capture_output=True, timeout=120,
                )
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual(result.stdout.strip(), f"Accepting derivations: {expected}")

    def test_a_bracket_after_a_binder_is_settled_by_its_pipe(self) -> None:
        # lexical.md §5: `step [Int|Int] = ...` declares a lambda variable,
        # `step[i] = ...` assigns through a subscript; both open with an identifier
        # and a `[`, and the `|` decides.
        environment = engine_environment()
        if environment is None:
            self.skipTest("requires the ambiguity engine and Menhir")
        prefix = "UIDENT LIDENT LPAREN RPAREN LCURLY "
        suffix = " RCURLY EOF"
        cases = (
            ("step [Int|Int] = f;",
             "LIDENT LBRACKET UIDENT PIPE UIDENT RBRACKET EQUAL LIDENT SEMICOLON", 1),
            ("step[i] = f;", "LIDENT LBRACKET LIDENT RBRACKET EQUAL LIDENT SEMICOLON", 1),
            ("step[Int] = f;", "LIDENT LBRACKET UIDENT RBRACKET EQUAL LIDENT SEMICOLON", 1),
            ("step [Unit|] = f;",
             "LIDENT LBRACKET UIDENT PIPE RBRACKET EQUAL LIDENT SEMICOLON", 1),
            ("step [Int|Int](n Int) => n;",
             "LIDENT LBRACKET UIDENT PIPE UIDENT RBRACKET LPAREN LIDENT UIDENT RPAREN THICK_ARROW LIDENT SEMICOLON", 1),
            ("step[i](n);", "LIDENT LBRACKET LIDENT RBRACKET LPAREN LIDENT RPAREN SEMICOLON", 1),
            ("Colors.hex [Int|Int] { red = f; }",
             "UIDENT DOT LIDENT LBRACKET UIDENT PIPE UIDENT RBRACKET LCURLY LIDENT EQUAL LIDENT SEMICOLON RCURLY", 1),
            ("Colors.hex[i] = f;",
             "UIDENT DOT LIDENT LBRACKET LIDENT RBRACKET EQUAL LIDENT SEMICOLON", 1),
            # The old function type is a type argument list now, and the old
            # type argument list two comparisons.
            ("p Int[Int] = q;", "LIDENT UIDENT LBRACKET UIDENT RBRACKET EQUAL LIDENT SEMICOLON", 1),
            ("p Array<Int, 3> = q;",
             "LIDENT UIDENT LESS UIDENT COMMA INT MORE EQUAL LIDENT SEMICOLON", 0),
        )
        for source, tokens, expected in cases:
            with self.subTest(source=source):
                result = subprocess.run(
                    [str(ENGINE), "--check-tokens", prefix + tokens + suffix,
                     str(ROOT / "lib/cst/parser.mly")],
                    env=environment, text=True, capture_output=True, timeout=120,
                )
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual(result.stdout.strip(), f"Accepting derivations: {expected}")

    def test_headers_and_introductions_take_square_brackets(self) -> None:
        environment = engine_environment()
        if environment is None:
            self.skipTest("requires the ambiguity engine and Menhir")
        cases = (
            ("type Buffer[T Type, n @concepts$Int] = Array[T, n];",
             "LTYPE UIDENT LBRACKET UIDENT UTYPE COMMA LIDENT AT LIDENT DOLLAR UIDENT RBRACKET "
             "EQUAL UIDENT LBRACKET UIDENT COMMA LIDENT RBRACKET SEMICOLON", 1),
            ("type Buffer<T Type> = Array[T, 3];",
             "LTYPE UIDENT LESS UIDENT UTYPE MORE EQUAL UIDENT LBRACKET UIDENT COMMA INT RBRACKET SEMICOLON", 0),
            ("Vector[T](x T Type) => init{x;};",
             "UIDENT LBRACKET UIDENT RBRACKET LPAREN LIDENT UIDENT UTYPE RPAREN THICK_ARROW "
             "INIT LCURLY LIDENT SEMICOLON RCURLY", 1),
            ("Unit run(make [^T Either|Int]) => u;",
             "UIDENT LIDENT LPAREN LIDENT LBRACKET CARET UIDENT UIDENT PIPE UIDENT RBRACKET RPAREN "
             "THICK_ARROW LIDENT SEMICOLON", 1),
            ("Unit run(make [[^T Either|Int]|Int]) => u;",
             "UIDENT LIDENT LPAREN LIDENT LBRACKET LBRACKET CARET UIDENT UIDENT PIPE UIDENT RBRACKET "
             "PIPE UIDENT RBRACKET RPAREN THICK_ARROW LIDENT SEMICOLON", 1),
            ("Unit run(step [R Type|this S] mut) => u;",
             "UIDENT LIDENT LPAREN LIDENT LBRACKET UIDENT UTYPE PIPE THIS UIDENT RBRACKET MUT RPAREN "
             "THICK_ARROW LIDENT SEMICOLON", 1),
            # An introduction belongs to a parameter's own type only.
            ("x [^T Either|Int] = f;",
             "LIDENT LBRACKET CARET UIDENT UIDENT PIPE UIDENT RBRACKET EQUAL LIDENT SEMICOLON", 0),
            # syntax.md §2.13: a `?` outside the brackets belongs to the
            # enclosing return type, one inside to the function type's own.
            ("Unit?[Unit|] retry() => q;",
             "UIDENT QSTNMARK LBRACKET UIDENT PIPE RBRACKET LIDENT LPAREN RPAREN THICK_ARROW LIDENT SEMICOLON", 1),
            ("[Unit?Unit|] retry() => q;",
             "LBRACKET UIDENT QSTNMARK UIDENT PIPE RBRACKET LIDENT LPAREN RPAREN THICK_ARROW LIDENT SEMICOLON", 1),
            ("Size *(count Count, T Type) => s;",
             "UIDENT STAR LPAREN LIDENT UIDENT COMMA UIDENT UTYPE RPAREN THICK_ARROW LIDENT SEMICOLON", 1),
            ("(this Larder)[n Int, T Type] => n;",
             "LPAREN THIS UIDENT RPAREN LBRACKET LIDENT UIDENT COMMA UIDENT UTYPE RBRACKET THICK_ARROW LIDENT SEMICOLON", 1),
        )
        for source, tokens, expected in cases:
            with self.subTest(source=source):
                result = subprocess.run(
                    [str(ENGINE), "--check-tokens", tokens + " EOF",
                     str(ROOT / "lib/cst/parser.mly")],
                    env=environment, text=True, capture_output=True, timeout=120,
                )
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual(result.stdout.strip(), f"Accepting derivations: {expected}")
