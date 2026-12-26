#!/usr/bin/env python3
import subprocess
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[2]
# The compiler itself, reading the source on stdin: `--cst` stops after the
# parse, so the exit status shows whether the source was accepted.
COMPILER = ROOT / "_build" / "default" / "bin" / "zanec" / "zanec.exe"

class ParserSyntaxTestCase(unittest.TestCase):
    """Parses a source through the compiler and asserts on the exit status."""

    def setUp(self) -> None:
        if not COMPILER.exists():
            self.skipTest("requires a built zanec executable")

    def run_parser(self, source: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [str(COMPILER), "--cst", "-"],
            input=source,
            text=True,
            capture_output=True,
            timeout=30,
        )

    def assert_parses(self, source: str) -> None:
        parsed = self.run_parser(source)
        self.assertEqual(parsed.returncode, 0, parsed.stdout + parsed.stderr)

    def assert_rejects(self, source: str) -> None:
        # Exit 1 is the compiler refusing the program, with a diagnostic
        # saying why (bin/zanec/zanec.ml). Any other failing status is a
        # crash: 3 an internal error, a negative one a signal.
        parsed = self.run_parser(source)
        output = f"exit {parsed.returncode}\n{parsed.stdout}{parsed.stderr}"
        self.assertEqual(parsed.returncode, 1, output)
        self.assertNotEqual(parsed.stderr.strip(), "", output)


class DeclarationTests(ParserSyntaxTestCase):
    """Declarations, constructors, generic parameters and types as values."""

    def test_named_field_and_implicit_constructors(self) -> None:
        self.assert_parses(
            '''
            type Vector2 = struct { x Float; y Float; }

            Vector2.zeros() => init{x = Float(0); y = Float(0);}
            Vector2.fromPair{x Float; y Float = Float(0);} => init{x; y;}
            Vector2[T]{x T Type; y T;} => init{x; y;}
            implicit Vector2(v Float) => init{x = v; y = v;}

            Unit use() {
                a Vector2.zeros();
                b Vector2{x = Float(1); y = Float(2);}
                c Vector2.fromPair{x = Float(3);}
                return Unit();
            }
            '''
        )

    def test_the_instantiation_shorthand_declares_a_roaming_owner(self) -> None:
        self.assert_parses(
            '''
            Unit use() {
                a ^Car(Int(1));
                b ^Vehicle.truck(Int(4));
                c ^Expr.intLit("5");
                d ^Car{id = Int(1); seats = Int(4);}
                e ^Car{id; seats;}
                f ^Car(Int(1)) { tune(); }
                return Unit();
            }
            '''
        )
        self.assert_rejects("Unit use() { a &Car(Int(1)); return Unit(); }")

    def test_a_body_entry_keeps_its_terminator(self) -> None:
        # An entry of a `{ }` body carries its `;` unconditionally, including
        # one whose value ends in a `}`. Only statements take the brace
        # exception.
        self.assert_parses(
            '''
            type Handler = struct { fire [Unit|]; }

            Handler.idle() => init{ fire = Unit() { return Unit(); }; }
            '''
        )
        self.assert_rejects(
            "Handler.idle() => init{ fire = Unit() { return Unit(); } }"
        )

    def test_guest_types_subscripts_assignment_and_spawn(self) -> None:
        self.assert_parses(
            '''
            type Node = #struct { next &Node; }

            (this Node)[index Int] => this;

            Unit work(this Node) mut {
                this.next = this;
                guard(true);
                spawn run();
                return Unit();
            }
            '''
        )
        # A reference is minted by storing a place into an `&` slot; `&`
        # marks a type and never prefixes an expression.
        self.assert_rejects("Unit work(this Node) { this.next = &this; }")
        self.assert_rejects("Unit work(n Node) { m &Node = &n; }")

    def test_comptime_marks_a_call(self) -> None:
        # syntax.md §4.10: each form, the handled forms included, as a value
        # and as a statement.
        self.assert_parses(
            '''
            notes String = comptime readNotes(files, "notes.txt");

            Unit work() {
                a Int = comptime fib(Int(20));
                b Int = comptime table:size();
                c Int = comptime parse(text) ? e {
                    resolve Int(0);
                }
                d Int = comptime parse(text) ?? Int(0);
                e Point(comptime origin(), Int(1));
                f Point = comptime Point{ x = Int(1); y = Int(2); }
                comptime check(Int(1));
                comptime list!sort();
                return Unit();
            }
            '''
        )
        # `comptime` takes a whole call, never a call closed by a trailing
        # block, nor any other expression.
        self.assert_rejects("Unit work() { a Int = comptime each(Int(2)) { }; }")
        self.assert_rejects("Unit work() { a Int = comptime x; }")
        self.assert_rejects("Unit work() { b Int = comptime (f()); }")

    def test_generic_parameter_introduction_and_collection_literals(self) -> None:
        self.assert_parses(
            '''
            type Buffer[T Type, n @concepts$Int] = struct {
                data Array[T, n];
            }

            T first(values Array[T Type, n @concepts$Int]) => values[0];

            Unit literals() {
                values Array[Int, 3] = Array([Int(1), Int(2), Int(3)]);
                return Unit();
            }
            '''
        )
        # A nested introduction may carry a passing mode. The parser takes it
        # in any type argument; the checker keeps it to the element of a
        # parameter's `@concepts$Array` (generics.md §8.4).
        self.assert_parses(
            "Crew[T, n](xs @concepts$Array[^T Either, n @concepts$Int]) => init{ }"
        )
        self.assert_parses(
            "Pins[T, n](xs @concepts$Array[&T #Type, n @concepts$Int]) => init{ }"
        )
        self.assert_rejects(
            "Crew[T, n](xs @concepts$Array[^&T Type, n @concepts$Int]) => init{ }"
        )

    def test_a_type_is_passed_as_a_call_argument(self) -> None:
        # A type is a whole positional argument of any call: a constructor,
        # a function or a method (generics.md §5.3).
        self.assert_parses(
            '''
            type Vector[T Type] = struct {
                x T;
                y T;
            }

            Vector[T](T Type) => init{ x = T(0); y = T(0); }

            Array[T, n](T Type, n @concepts$Int) => init{ }

            Unit use() {
                vec Vector(Int);
                arr Array(Int, 10000);
                machine Slot(@primitives$I64);
                return Unit();
            }
            '''
        )
        self.assert_parses("Unit use() { register(Float); }")
        self.assert_parses("Unit use() { registry!add(math$Vector); }")
        self.assert_parses("Unit use() { n Int = registry:count(Int); }")
        # A type is an expression, so a local's initial value may be one; the
        # type checker rejects it unless the local's type takes it.
        self.assert_parses("Unit use() { machine Slot = @primitives$I64; }")
        # A named constructor takes one on the same terms, declared on a
        # generic type as its positional constructor is.
        self.assert_parses(
            '''
            Vector2[T].zeros(T Type) => init{ x = T(0); y = T(0); }

            Unit use() { v Vector2.zeros(Int); }
            '''
        )
        # So does any other type: applied, a reference or a verb type,
        # including one over a generic's own parameter.
        self.assert_parses(
            """
            Unit use() {
                v Vector2.zeros(Array[Int, 4]);
                vec Vector(Array[Int, 4]);
                room Slots(Array[Int, 4], 2);
                pairs @primitives$ListRef(Pair[Int]);
                deep Slots(math$Grid[@primitives$I64, 3], 2);
                row ArrayRef([p, q], &Port);
                bound Slots(&Pair[Int], 2);
                calls Slots([Int|Int], 2);
                methods Slots([Int|this Port, Int] mut, 2);
                failing Slots([Int?Error|String], 2);
                return Unit();
            }
            """
        )
        self.assert_parses(
            "Bag[T](T Type) => init{ items = @primitives$ListRef(Pair[T]); }"
        )
        self.assert_parses(
            "Hooks[T](T Type) => init{ items = @primitives$ListRef([Unit|T]); }"
        )
        # A function and a method take every spelling a constructor does.
        self.assert_parses(
            '''
            ^ListRef[T] emptyOf(T Type) => ListRef(T);

            Unit use() {
                pairs ^ListRef[Pair[Int]] = emptyOf(Pair[Int]);
                ports ^ListRef[&Port] = emptyOf(&Port);
                calls ^ListRef[[Int|Int]] = emptyOf([Int|Int]);
                registry!add(Array[Int, 4]);
                n Int = registry:count([Int?Error|String]);
                return Unit();
            }
            '''
        )
        self.assert_parses(
            "^ListRef[Pair[T]] pairsOf(T Type) => emptyOf(Pair[T]);"
        )
        # The inferred half is unchanged and still the half a literal drives.
        self.assert_parses(
            "Unit use() { vec Vector(Int(2), Int(3)); }"
        )

    def test_a_type_is_an_expression(self) -> None:
        # A type is an expression (lexical.md §5, operators.md §2.8): it may
        # be an operand of any operator, a field constructor's entry or a
        # local's initial value, and the type checker decides whether a verb
        # takes it. `[` after a type opens its argument list, and `&` before
        # one makes it a reference.
        self.assert_parses("Unit use() { register(Int[3]); }")
        self.assert_parses("Unit use() { register(Array[Int, 4] + 1); }")
        self.assert_parses("Unit use() { registry!add(&Int + 1); }")
        self.assert_parses("Unit use() { item Slot{shape = Array[Int, 4];} }")
        self.assert_parses("Unit use() { room Slots([Int|Int] + 1, 2); }")
        self.assert_parses("Unit use() { held Pair[Int] = Pair[Int]; }")
        # `Type` is a concept: legal in a parameter position, never as storage.
        self.assert_rejects("Unit use() { held Type = Int; }")
        self.assert_rejects("Type pick() { return Int; }")

    def test_a_kind_joins_kinds_with_and_and_or(self) -> None:
        # generics.md §3.3, syntax.md §1.6: a `kind` declaration names a kind
        # expression, `and` binds tighter than `or`, and parentheses group an
        # operand. Only that right-hand side combines kinds: an introduction
        # names one kind where it writes `Type`, on a parameter, in a header,
        # on a subject and in a function type's slot.
        self.assert_parses("kind Both = Type or #Type;")
        self.assert_parses("kind Owned = #Type and (Type or #Type);")
        self.assert_parses("kind Named = Either and Weapon or Type;")
        self.assert_parses("kind Grouped = (Type or #Type) and Weapon;")
        self.assert_parses("type Box[T Either] = #struct { value T; }")
        self.assert_parses("Unit keep(value ^T #Type) => Unit();")
        self.assert_parses("Unit look(at &T Armed) => Unit();")
        self.assert_parses("Unit work(this S Either) => Unit();")
        self.assert_parses("Unit fill(make [^T Either|Int]) => Unit();")
        self.assert_rejects("type Box[T Type or #Type] = #struct { value T; }")
        self.assert_rejects("Unit look(at &T Either and Weapon) => Unit();")
        self.assert_rejects("Unit work(this S (Type or #Type)) => Unit();")
        self.assert_rejects("Unit fill(make [^T Type or #Type|Int]) => Unit();")
        # lexical.md §4.4: `kind`, `type` and `alias` are reserved, so they
        # name nothing else.
        self.assert_rejects("Unit use() { kind Int(1); }")
        self.assert_rejects("kind Int = Int(2);")
        self.assert_rejects("Unit use() { type Int(1); }")
        self.assert_rejects("Unit use() { alias Int(1); }")
        self.assert_rejects("Unit use() { x Int = p$kind; }")
        self.assert_rejects("kind Bare;")
        # lexical.md §4.4: `Type` is a reserved word, a keyword token, so
        # each of these is a parse error.
        self.assert_rejects("kind Type = #Type;")
        self.assert_rejects("type Type = struct { n Int; }")
        self.assert_rejects("alias Type = Int;")
        # types.md §2.1, generics.md §3.3: no declared name carries `#`;
        # a kind's side follows from its right-hand side alone.
        self.assert_rejects("kind #Shield = #Type;")
        self.assert_parses("kind Shield = #Type;")
        # syntax.md §2.7: `@kinds$Either` and `@kinds$Equal` are written
        # where a kind is.
        self.assert_parses("kind Either = @kinds$Either;")
        self.assert_parses("Unit same(a T @kinds$Equal, b T) => Unit();")

    def test_an_explicit_type_parameter_may_write_a_mark(self) -> None:
        # generics.md §3.10: an explicit type parameter is written `T Kind`,
        # `^T Kind` or `&T Kind`, and a nested type in a verb's parameter
        # writes `[&T #Type]` or `[^T #Type]`.
        self.assert_parses("ListRef[&T](&T #Type) => init{ items = @primitives$ListRef(&T); }")
        self.assert_parses("Int named(^T #Type) => Int(2);")
        self.assert_parses("Int counted(values &ListRef[&T #Type]) => Int(1);")
        self.assert_parses("Unit use() { squad ListRef(^Enemy); refs ListRef(&Enemy); }")

    def test_a_number_parameter_is_declared_with_the_integer_concept(self) -> None:
        # generics.md §3.3: a number parameter is declared `n
        # @concepts$Int`, the concept type an integer literal carries, in
        # a type's header, inline in a verb, and as an explicit parameter.
        self.assert_parses(
            "type Buffer[T Type, n @concepts$Int] = struct { data Array[T, n]; }"
        )
        self.assert_parses(
            "Int size(this Buffer[T Type, n @concepts$Int]) => Int(n);"
        )
        self.assert_parses("Array[T, n](T Type, n @concepts$Int) => init{ }")
        self.assert_parses("implicit Float(value @concepts$Float) => init{ }")
        # There is no `Number` keyword, so the word is an ordinary type name.
        self.assert_parses("type Number = struct { raw Int; }")
        self.assert_parses("Unit f(value core$Number) => Unit();")


class BlockArgumentTests(ParserSyntaxTestCase):
    """Control flow written as calls that carry block arguments."""

    def test_control_flow_is_calls_carrying_block_arguments(self) -> None:
        self.assert_parses(
            '''
            Unit walk(values IntList) {
                loop(values:size()) {
                    (index);
                    guard(values[index] < Int(0));
                    std$print(values[index]);
                }

                ran Bool = if(values:size() == Int(0)) {
                    std$print("empty");
                }
                ran!elif({ resolve values:size() < Int(4); }) {
                    std$print("short");
                }
                ran:else() {
                    std$print("long");
                }

                twice({ std$print("a"); }, { std$print("b"); });
                return Unit();
            }
            '''
        )

    def test_a_binder_opens_a_block_argument(self) -> None:
        # `(name);` as the first statement names the value the callee passes
        # (control-flow.md §2.5), in a trailing block and in the argument list.
        self.assert_parses("Unit use() { loop(3) { (i); show(i); } }")
        self.assert_parses("Unit use() { in(prices, { (price); add(price); }); }")
        self.assert_parses("Unit use() { loop(3) { (row); loop(4) { (column); show(column); } } }")
        # A statement that opens with a parenthesized name is still one.
        self.assert_parses("Unit use(gauge Gauge) { (gauge)!step(); }")

    def test_a_binder_is_only_first_in_a_block_argument(self) -> None:
        self.assert_rejects("Unit use() { loop(3) { show(Int(1)); (i); } }")
        self.assert_rejects("Unit use() { (i); }")
        self.assert_rejects("Unit use() { done Bool = tried() ? e { (x); resolve true; }; }")
        self.assert_rejects("Unit use() { m Int = match (v) { a one { (x); return Int(1); } }; }")

    def test_a_trailing_block_closes_a_call_statement(self) -> None:
        self.assert_rejects("Unit use() { run() { std$print(\"once\"); }; }")
        self.assert_rejects("Unit use() { run() { } { } }")
        # Nothing may continue the call past the brace that closed it.
        self.assert_rejects("Unit use() { run() { } () }")
        self.assert_rejects("Unit use() { run() { } [index] }")
        # A handler is one of the constructs that cannot follow it; the same call
        # with its block inside the argument list takes one.
        self.assert_rejects("Unit use() { run() { } ? e { resolve Unit(); } }")
        # An operand continues the statement past the brace just as a postfix
        # would, so the binary forms are closed off too.
        self.assert_rejects("Unit use() { total Int = run() { g(); } + Int(1); }")
        self.assert_rejects("Unit use() { ok Bool = run() { g(); } and other; }")
        self.assert_rejects("Unit use() { ok Bool = run() { g(); } == other; }")
        # Parentheses close the call before the operator sees it, which is how
        # such a value is continued.
        self.assert_parses(
            "Unit use() { total Int = (run() { g(); }) + Int(1); }"
        )
        # The binary form can sit anywhere inside the statement, so the whole
        # of its expression is searched -- not just the outermost operand.
        self.assert_rejects(
            "Unit use() { f Int() => run() { g(); } + Int(1); }"
        )
        self.assert_rejects(
            "Unit use() { f Int(this Node) mut => run() { g(); } + Int(1); }"
        )
        self.assert_rejects(
            "Unit use() { total Int = match (c) { red => run() { g(); } + Int(1); } }"
        )
        self.assert_rejects(
            "Unit use() { wrap(run() { g(); } + Int(1)); }"
        )
        self.assert_rejects(
            "Unit use() { total Int = parse(s) ?? run() { g(); } + Int(1); }"
        )
        # Including inside the parentheses that are otherwise the escape.
        self.assert_rejects(
            "Unit use() { total Int = (run() { g(); } + Int(1)); }"
        )
        self.assert_parses(
            'Unit use() { done Unit = run({ work(); }) ? e { resolve Unit(); } }'
        )
        # A statement closed by its own brace takes no terminator, which
        # leaves the rules for what is written inside it unchanged: a
        # continuation in the closing call's own argument, or in a
        # constructor field's default, is the same mistake and is rejected
        # the same way.
        self.assert_rejects(
            "Unit use() { run(wrap() { g(); } + Int(1)) { h(); } }"
        )
        self.assert_rejects(
            "Unit use() { Foo{ a Int = wrap() { g(); } + Int(1); } { h(); } }"
        )


class TerminatorTests(ParserSyntaxTestCase):
    """Where a statement ends: its terminator, or the brace that closes it."""

    def test_a_statement_ends_where_its_terminator_says(self) -> None:
        # A statement is closed by a `;` or by a `}`, and the grammar determines
        # which (lexical.md §6.3). The terminator used to be optional there,
        # with the mismatch checked after the parse -- and then after
        # `abort false` a `[` could either continue the expression or open the
        # next statement, since `[` and `(` are the two tokens a statement can
        # begin with. Both readings reached the end of the input, and with two
        # finished parses the parser stopped before `Statement_check` had a tree
        # to read. The 2026-09-21 proof run found it.
        self.assert_rejects("Int {} { abort false[]() }")
        self.assert_parses("Int {} { abort false[](); }")
        # Not special to `abort`: any statement whose expression ends `[](...)`.
        self.assert_parses("Unit f() { return false[](); }")
        self.assert_parses("Unit f() { x Int = false[](); }")
        self.assert_parses("Unit f() { a = false[](); }")

    def test_a_statement_closed_by_a_brace_is_closed_by_the_grammar(self) -> None:
        # Every form that can end on a `}` has to reach it without a `;`: the
        # grammar no longer takes the terminator as optional, so a form it did
        # not list as brace-closing would now be a parse error.
        self.assert_parses("Unit f() { abort a + match (x) { } }")
        self.assert_parses("Unit f() { x Foo = Foo{a = b;} }")
        self.assert_parses("Unit f() { x Foo{a = b;} }")
        self.assert_parses("Unit f() { Foo{a = b;} }")
        self.assert_parses("Unit f() { f Int() => match (x) { } }")
        self.assert_parses("Unit f() { f() ? e { } }")
        self.assert_parses("Unit f() { f() ?? match (x) { } }")
        # And a statement that does not end in one is refused by the grammar
        # itself, rather than parsed and checked afterwards.
        self.assert_rejects("Unit f() { abort false }")
        self.assert_rejects("Unit f() { x Int = y }")

    def test_a_value_closed_by_a_brace_takes_no_call_or_subscript(self) -> None:
        # The `}` of a match, a map literal, an `init` or a constructor call by
        # fields may end its statement (lexical.md §6.3), and a `(` or `[` can
        # open the next statement, so what follows it is that statement rather than
        # a call or subscript on the value (syntax.md §4.9).
        self.assert_parses("Unit f() { abort match (x) { } (y)(); }")
        self.assert_parses("Unit f() { abort { k, v; } [y](); }")
        self.assert_parses("Unit f() { abort Foo{a = b;} (y)(); }")
        self.assert_rejects("Unit f() { abort match (x) { } (y); }")
        self.assert_rejects("Unit f() { x Int = { k, v; }[k]; }")
        self.assert_rejects("Unit f() { use(match (x) { } (y)); }")
        # Parentheses close the value first, which is how it is continued.
        self.assert_parses("Unit f() { abort (match (x) { })(y); }")
        self.assert_parses("Unit f() { x Int = ({ k, v; })[k]; }")
        self.assert_parses("Unit f() { use((match (x) { })(y)); }")
        # As an argument or an operand the value itself is unchanged.
        self.assert_parses("Unit f() { use(match (x) { }, { k, v; }); }")
        self.assert_parses("Unit f() { x Int = Foo{a = b;} ?? y; }")

    def test_a_value_closed_by_a_brace_takes_a_member_postfix(self) -> None:
        # `.`, `:` and `!` open no statement, so they continue the value
        # written directly after its brace (syntax.md §4.9).
        self.assert_parses("Unit f() { x Int = Foo{a = b;}.a; }")
        self.assert_parses("Unit f() { x Int = Foo{a = b;}:size(); }")
        self.assert_parses("Unit f() { Foo{a = b;}!grow(); }")
        self.assert_parses("Unit f() { Foo{a = b;}.a = c; }")
        self.assert_parses("Unit f() { x Int = init{a = b;}:size(); }")
        self.assert_parses("Unit f() { x Int = match (m) { a => b; }.c + 1; }")
        self.assert_parses("Int(v Int) => init{ _v = v; }:check();")
        self.assert_parses("x Int = Foo{a = b;}.a;")
        # The longer expression ends with the `.a`, so it owes its `;`.
        self.assert_rejects("Unit f() { x Int = Foo{a = b;}.a }")
        # A trailing argument's `}` ends its call statement (syntax.md §4.8).
        self.assert_rejects("Unit f() { run() { }.a; }")
        # A map literal written first would open its statement with a `{`
        # (lexical.md §6.3.1), so it is continued through parentheses.
        self.assert_rejects("Unit f() { x Int = { k, v; }:size(); }")
        self.assert_parses("Unit f() { x Int = ({ k, v; }):size(); }")
        self.assert_parses("Unit f() { x Int = (Foo{a = b;}).a; }")

    def test_a_constructor_call_trails_its_last_argument(self) -> None:
        # Spec syntax.md §4.8 says this of calls in general, and a constructor
        # call is one. The empty argument list is the exception; it has its own
        # test below.
        self.assert_parses(
            '''
            Unit use(name String) {
                worker Thread(name) {
                    poll();
                }
                pool Pool.sized(4) {
                    poll();
                }
                queued Queue(name, { warm(); }) {
                    drain();
                }
                labels Table(name) {
                    "x", Float(3);
                }
                started Thread = Thread(name) {
                    poll();
                }
                Thread(name) {
                    poll();
                }
                return Unit();
            }
            '''
        )
        # The same call written in full, which ends on the `)` and so carries
        # the terminator.
        self.assert_parses("Unit use(n String) { worker Thread(n, { poll(); }); }")
        # The brace ends the statement, so nothing may follow it -- the same
        # rule a function call's trailing block is under.
        self.assert_rejects("Unit use(n String) { worker Thread(n) { poll(); }; }")
        self.assert_rejects("Unit use(n String) { Thread(n) { poll(); }; }")
        self.assert_rejects("Unit use(n String) { Thread(n) { poll(); } () }")
        self.assert_rejects(
            "Unit use(n String) { Thread(n) { poll(); } ? e { resolve Unit(); } }"
        )
        self.assert_rejects(
            "Unit use(n String) { total Int = Thread(n) { poll(); } + Int(1); }"
        )
        # A field-constructor call closes on the `}` of its own field body, so
        # it has no `)` to elide and never trails.
        self.assert_rejects("Unit use(n String) { Thread{ name = n; } { poll(); } }")

    def test_an_empty_argument_list_stays_with_the_lambda_literal(self) -> None:
        # `Foo() { ... }` is a lambda literal whose return type is `Foo`
        # (syntax.md §3.8), and in statement position a constructor
        # declaration with a block body (§3.3). A nullary constructor call may
        # not trail, because it would be spelled exactly that way; the block
        # goes inside the argument list (syntax.md §4.8).
        self.assert_parses(
            '''
            Unit use() {
                make Thread() {
                    return Thread("worker");
                }
                started Thread = Thread({ poll(); });
                Thread({ poll(); });
                return Unit();
            }
            '''
        )
        # Read as a lambda literal, it is a declaration, so the brace ends it
        # and a `;` after it marks nothing.
        self.assert_rejects("Unit use() { make Thread() { return t; }; }")

    def test_a_statement_ending_in_a_brace_takes_no_terminator(self) -> None:
        self.assert_parses(
            '''
            Unit use(c Color) {
                picked String = match (c) {
                    red => "Red";
                    green => "Green";
                }
                ran Bool = if(true) {
                    std$print(picked);
                }
                handled Int = parse("4") ? e {
                    resolve Int(0);
                }
                plain Int = Int(3);
                return Unit();
            }
            '''
        )
        self.assert_rejects("Unit use() { ran Bool = if(true) { g(); }; }")
        self.assert_rejects("Unit use() { plain Int = Int(3) }")
        self.assert_rejects("Unit use() { return Unit() }")

    def test_the_brace_rule_reaches_every_statement_form(self) -> None:
        # Not just declarations and calls: an assignment and a lambda
        # declaration end on their own brace too, and the `=> expr` spelling of
        # the same declaration does not.
        self.assert_parses(
            '''
            Unit use(loudest Severity) {
                total = match (loudest) {
                    note => total;
                }
                clamp Float(value Float) {
                    return value;
                }
                double Float(value Float) => value * Float(2);
                total = other;
                return Unit();
            }
            '''
        )
        self.assert_rejects(
            "Unit use() { total = match (loudest) { note => total; }; }"
        )
        self.assert_rejects(
            "Unit use() { clamp Float(value Float) { return value; }; }"
        )
        self.assert_rejects("Unit use() { double Float(v Float) => v }")
        self.assert_rejects("Unit use() { total = other }")

    def test_a_brace_may_not_open_a_statement(self) -> None:
        self.assert_rejects("Unit use() { { std$print(\"scoped\"); } }")
        # The same work is a call taking a block argument.
        self.assert_parses("Unit use() { do() { std$print(\"scoped\"); } }")

    def test_package_scope_declarations_end_like_statements(self) -> None:
        # A `;` unless the declaration ends in a `}`, as a statement in a body.
        self.assert_parses(
            '''
            package demo;
            import std;

            type Meters = Int;
            alias Metres = Meters;
            type Point = struct { x Int; y Int; }

            Int double(value Int) => value * Int(2);
            Int triple(value Int) { return value * Int(3); }
            Int pick(c Choice) => match (c) { a => Int(1); }
            answer Int = Int(42);
            '''
        )
        self.assert_rejects("Int double(value Int) => value * Int(2)")
        self.assert_rejects("answer Int = Int(42)")
        self.assert_rejects("type Meters = Int")
        self.assert_rejects("alias Metres = Meters")
        # The brace already ended these, so a `;` after it marks nothing.
        self.assert_rejects("type Point = struct { x Int; y Int; };")
        self.assert_rejects("Int triple(value Int) { return value * Int(3); };")
        self.assert_rejects("Int pick(c Choice) => match (c) { a => Int(1); };")

    def test_package_and_import_are_terminated(self) -> None:
        # They end on a bare name -- `import pkg$` ends just before one -- so
        # their `;` also marks where they stop, which nothing in their own
        # shape marks.
        self.assert_parses("package demo;")
        self.assert_rejects("package demo")
        self.assert_parses("import std;")
        self.assert_rejects("import std")

    def test_a_terminator_tells_a_whole_package_import_from_a_member_one(
        self,
    ) -> None:
        # Without the `;` this is two programs at once: a whole-package import
        # followed by a lambda-valued declaration, and a member import of
        # `main` followed by a constructor declaration for `Unit`. Both halves
        # are complete declarations, so nothing downstream can pick.
        self.assert_rejects(
            '''
            import core$
            main Unit() { }
            '''
        )
        self.assert_parses(
            '''
            import core$;
            main Unit() { }
            '''
        )
        self.assert_parses(
            '''
            import core$main;
            Unit() { }
            '''
        )

    def test_the_header_terminator_is_required_in_a_body_too(self) -> None:
        # A body holds the same two forms on the same terms, so the rule has to
        # hold at both levels to close the ambiguity at either. Both
        # alternatives of `header_decl` reach the body, so both are checked at
        # that boundary.
        self.assert_parses("Unit use() { import core$; return Unit(); }")
        self.assert_rejects("Unit use() { import core$ return Unit(); }")
        self.assert_parses("Unit use() { package demo; return Unit(); }")
        self.assert_rejects("Unit use() { package demo return Unit(); }")


class ImportTests(ParserSyntaxTestCase):
    """Imports and their aliases."""

    def test_every_import_form(self) -> None:
        self.assert_parses(
            '''
            import math;
            import math as m;
            import math$sqrt;
            import math$Vector;
            import math$sqrt as root;
            import math$Vector as Vec;
            import math$[sqrt, pow];
            import math$[sqrt, Vector];
            import math$;
            '''
        )

    def test_an_import_ends_where_its_terminator_ends_it(self) -> None:
        # `import pkg$` takes everything past the separator, and the `;` is
        # what leaves the following name nowhere to go but the next
        # declaration.
        self.assert_parses(
            '''
            import math$;
            answer Int = Int(4);

            import text$;
            Int double(v Int) => v * Int(2);

            import shapes$;
            type Meters = Int;
            '''
        )

    def test_an_alias_names_one_thing_and_keeps_its_casing(self) -> None:
        # A list has no single name to rename, and `pkg$` qualifies nothing.
        self.assert_rejects("import math$[sqrt, pow] as m;")
        self.assert_rejects("import math$ as m;")
        # A whole-package alias is a package name, so it is lowercase-initial.
        self.assert_rejects("import math as M;")
        # A member alias may not cross the casing classes.
        self.assert_rejects("import math$sqrt as Root;")
        self.assert_rejects("import math$Vector as vec;")

    def test_an_import_list_is_an_ordinary_flat_list(self) -> None:
        self.assert_rejects("import math$[];")
        self.assert_rejects("import math$[sqrt, pow,];")
        # Operators resolve by operand home package and are not importable.
        self.assert_rejects("import math$+;")


class LiteralTests(ParserSyntaxTestCase):
    """Map and numeric literals."""

    def test_map_literals(self) -> None:
        self.assert_parses(
            '''
            Unit use() {
                scores Map[String, Int] = {
                    String("first"), Int(1);
                    String("second"), Int(2);
                }
                register({ String("a"), Int(1); });
                register() {
                    String("b"), Int(2);
                }
                return Unit();
            }
            '''
        )
        # A literal is never empty, so a bare `{}` is a block argument.
        self.assert_parses("Unit use() { register({}); }")
        # An entry is exactly a key and a value.
        self.assert_rejects("Unit use() { m Map = { String(\"a\"); }; }")

    def test_the_spelling_picks_the_numeric_literal(self) -> None:
        # lexical.md §7: digits are an integer literal, and digits, a `.` and
        # digits a decimal one, with a digit on each side of the `.`.
        self.assert_parses("Unit f() { a Int = 3; b Float = 3.0; return Unit(); }")
        self.assert_rejects("Unit f() { b Float = 3.; return Unit(); }")
        self.assert_rejects("Unit f() { b Float = .5; return Unit(); }")
        # A `'` separator groups digits before the `.` only (lexical.md §7).
        self.assert_parses("Unit f() { b Float = 1'000.25; return Unit(); }")
        self.assert_rejects("Unit f() { b Float = 1.000'001; return Unit(); }")

    def test_a_quote_belongs_only_between_digits(self) -> None:
        # The separator needs digits on both sides, and `'` has no other use.
        self.assert_parses("Unit use() { n Int = 1'000'000 * Int(2); }")
        self.assert_rejects("Unit use() { n Int = 2'*3; }")
        self.assert_rejects("Unit use() { n Int = a '* b; }")


class MatchAndEnumMapTests(ParserSyntaxTestCase):
    """`match`, enum maps and their arms."""

    def test_match_enum_map_type_members_and_inequality(self) -> None:
        self.assert_parses(
            '''
            package demo;
            import std;

            type Color = enum [ red, green ];
            Color.label String {
                red = "Red";
                green = "Green";
            }

            String show(c Color) => match (c) {
                red => Color.red.label;
                green => "Green";
            }

            Unit use() {
                different Bool = true ~= false;
                label String = show(Color.red);
                first String = label[0];
                return Unit();
            }
            '''
        )

    def test_an_enum_map_keeps_a_verb_typed_property(self) -> None:
        self.assert_parses(
            '''
            type Color = enum [ red, green ];

            Color.render [String|Int] {
                red = renderRed;
                green = renderGreen;
            }
            '''
        )

    def test_match_arm_terminator_follows_the_body_shape(self) -> None:
        self.assert_parses(
            '''
            type Color = enum [ red, green ];

            String show(c Color) {
                label String = match (c) {
                    red {
                        return "Red";
                    }
                    green => "Green";
                }
                return label;
            }
            '''
        )


class MouldTests(ParserSyntaxTestCase):
    """Moulds, and when one closes a declaration."""

    def test_a_mould_closes_its_declaration_and_a_raw_type_does_not(self) -> None:
        self.assert_parses(
            '''
            type Shaped = struct { x Int; }
            type Marked = #struct { next &Marked; }
            type Cased = variant { some Int; }
            type Listed = enum [ red, green ];

            type Meters = Int;
            type Mapper[T Type] = T;
            alias Metres = Meters;
            '''
        )

    def test_only_a_brace_mould_closes_a_declaration_in_a_body(self) -> None:
        # Which delimiter a mould uses is decided by its contents, and only a
        # brace ends a declaration: the peer mould is a `[ ]` list, so it is
        # terminated like any other declaration that does not end in a brace,
        # inside a body and at package scope alike.
        self.assert_parses(
            '''
            Unit use() {
                type Braced = struct { x Int; }
                type Cased = variant { some Int; }
                type Marked = #struct { next &Marked; }
                type Listed = enum [ red, green ];
                alias Aliased = enum [ up, down ];
                type Meters = Int;
                return Unit();
            }
            '''
        )
        self.assert_rejects("Unit use() { type Listed = enum [ red, green ] }")
        self.assert_rejects("Unit use() { alias Aliased = enum [ up, down ] }")
        self.assert_rejects("Unit use() { type Braced = struct { x Int; }; }")
        self.assert_parses("type Listed = enum [ red, green ];")
        self.assert_rejects("type Listed = enum [ red, green ]")
        self.assert_rejects("type Braced = struct { x Int; };")

    def test_alias_moulds_and_line_comments(self) -> None:
        self.assert_parses(
            '''
            // aliases may use the same mould RHS as type declarations
            alias Pair = struct { left Int; right Int; }
            /// documentation comments are accepted lexically
            type Wrapped = struct { pair Pair; }
            '''
        )


class OperatorTests(ParserSyntaxTestCase):
    """Operators, `and` and `or`, and member reads."""

    def test_comparison_chains_and_the_operators_that_join_them(self) -> None:
        # Comparisons group left (operators.md §3), and `and` and `or` join
        # them from the two levels below (§2.4).
        self.assert_parses(
            '''
            Unit use() {
                chained Bool = a < b < c;
                equality Bool = a == b == c;
                both Bool = a < b and c < d;
                either Bool = a and b or c;
                associative Bool = a and b and c;
                return Unit();
            }
            '''
        )

    def test_and_and_or_are_operators(self) -> None:
        # operators.md §3. The two examples the spec itself writes.
        self.assert_parses("Unit use() { ready Bool = age > 18 and hasId; }")
        self.assert_parses(
            "Unit use() { band Bool = a == b and c == d or e == f; }"
        )
        # An operator is written between its operands, never called.
        self.assert_rejects("Unit use() { x Bool = and(a, b); }")
        self.assert_rejects("Unit use() { x Bool = a and; }")

    def test_there_is_no_loose_form(self) -> None:
        # `'` prefixes no operator, so none of these reaches the grammar.
        for loose in ["'*", "'/", "'+", "'-", "'<", "'>", "'<=", "'>=",
                      "'==", "'~="]:
            self.assert_rejects(f"Unit use() {{ x Bool = a + b {loose} c + d; }}")
        self.assert_rejects("Unit use() { x Bool = '~a; }")

    def test_there_is_no_pipe(self) -> None:
        # `|` is not a token, so a pipe stops at the lexer whatever its
        # operands; the callable is called instead.
        self.assert_rejects("Unit use() { label String = show|Color.red; }")
        self.assert_rejects("Unit use() { r String = Color.red:render|label; }")
        self.assert_parses("Unit use() { label String = show(Color.red); }")

    def test_a_member_read_takes_a_handler(self) -> None:
        # adt.md §3: a variant member read "is therefore an **abortable**
        # access (`?` / `??`)". Whether a read is of a variant is a question
        # of types, so the parser takes a handler on any member read.
        self.assert_parses("Unit f() { x Int = e.a ?? Int(0); }")
        self.assert_parses("Unit f() { x Int = e.a ? err { resolve Int(0); } }")
        self.assert_parses("Unit f() { x Int = (e.a) ?? Int(0); }")
        self.assert_parses("Unit f() { x Int = f().a.b ?? Int(0); }")
        # A handler's `}` ends the statement, as it does after a call.
        self.assert_rejects(
            "Unit f() { x Int = e.a ? err { resolve Int(0); }; }"
        )

    def test_and_and_or_are_reserved(self) -> None:
        # lexical.md §4.4: the two words are operator tokens, never names,
        # including a member name after `$`.
        self.assert_rejects("Unit use() { and Bool = true; }")
        self.assert_rejects("Unit use() { or Bool = false; }")
        self.assert_rejects("Unit use() { x Bool = @operators$and(a, b); }")
        # Words that merely start with one are ordinary names.
        self.assert_parses("Unit use() { order Bool = android or andes; }")

    def test_only_a_primitive_operator_may_be_declared(self) -> None:
        # operators.md 2.1 lists the implementable operators; 2.3 gives the
        # other five as fixed desugarings into that set and says they are
        # "not independently implementable".
        for source in (
            "Int +(a Int, b Int) => a;",
            "Int *(a Int, b Int) => a;",
            "Int /(a Int, b Int) => a;",
            "Bool ==(a Int, b Int) => Bool(true);",
            "Bool <(a Int, b Int) => Bool(true);",
            "Bool and(a Bool, b Bool) => a;",
            "Bool or(a Bool, b Bool) => a;",
            # The one unary operator, with a production of its own.
            "Int ~(a Int) => a;",
        ):
            with self.subTest(source=source):
                self.assert_parses(source)

        # A derived operator is rejected at its declaration. Accepting one
        # would be worse than it looks: every use of `>` is rewritten into a
        # `<` before any call is resolved (docs/design/desugaring.md 2.3), so the
        # declaration would parse, check, and never be called.
        for source in (
            "Int -(a Int, b Int) => a",
            "Bool ~=(a Int, b Int) => Bool(true)",
            "Bool >(a Int, b Int) => Bool(true)",
            "Bool <=(a Int, b Int) => Bool(true)",
            "Bool >=(a Int, b Int) => Bool(true)",
        ):
            with self.subTest(source=source):
                self.assert_rejects(source)

        # Only the declaration is restricted. Every one of them is still an
        # ordinary operator at a use site.
        self.assert_parses(
            """
            Unit use() {
                a Int = x - y;
                b Bool = x ~= y;
                c Bool = x > y;
                d Bool = x <= y;
                e Bool = x >= y;
                return Unit();
            }
            """
        )


class ForeignTests(ParserSyntaxTestCase):
    """The C interface's forms: foreign verbs, handles and capabilities."""

    def test_foreign_forms(self) -> None:
        self.assert_parses(
            """
            type Fs = #extern{ cType = "zane_fs_t"; global = "zane_fs"; init = "zane_fs_start"; }
            type File = #handle{ cType = "zane_file_t"; free = "zane_fclose"; }
            ^File?Unit open(this Fs, path String) mut foreign "zane_fopen";
            I64 crc(data String) foreign "zane_crc";

            Unit main(files Fs) {
                return Unit();
            }
            """
        )

    def test_foreign_is_no_body_or_value(self) -> None:
        for source in (
            # A foreign verb has no body, and `foreign` is not an expression.
            'I64 now(this Clock) foreign "zane_now" { return I64(0); }',
            'I64 now(this Clock) => foreign "zane_now";',
            # Only a function or a method is foreign.
            'Clock(n I64) foreign "zane_clock";',
            'Int +(a Int, b Int) foreign "zane_add";',
            # The symbol is a string literal, and no variable is foreign.
            "I64 crc(data String) foreign zane_crc;",
            'files Fs = foreign "zane_fs";',
            'files Fs foreign "zane_fs";',
            'Unit main() { local Fs foreign "zane_fs"; return Unit(); }',
            # A handle's and a capability's entries are `name = "string";`.
            "type Fs = #handle{ cType = zane_fs_t; }",
            'type Fs = #handle{ cType = "zane_fs_t" }',
            'type Fs = #extern{ cType = "zane_fs_t"; global = zane_fs; }',
        ):
            with self.subTest(source=source):
                self.assert_rejects(source)


class ExportTests(ParserSyntaxTestCase):
    """Plugin packages' forms: export lines and exported lambdas."""

    def test_export_forms(self) -> None:
        self.assert_parses(
            """
            package synthclap;
            import synth;
            export synth;

            create ^Synth(rate F64) {
                return Synth(rate);
            } export "synth_create";

            setVolume Unit(this Synth, volume F64) mut {
                return Unit();
            } export "synth_set_volume";

            rate F64() => F64(48000.0) export "synth_rate";
            """
        )
        # `export` is a keyword wherever an identifier could stand.
        self.assert_rejects("Unit use() { export Int = Int(1); }")

    def test_export_takes_its_terminator_and_names_a_string(self) -> None:
        for source in (
            # The declaration ends in the string, so it takes a `;`.
            'f Int() { return Int(1); } export "f" g Int() => Int(2);',
            # The C name is a string literal, after the lambda.
            "f Int() => Int(1) export f;",
            'f Int() export "f" => Int(1);',
            # Only a lambda-variable is exported, never a verb or a symbol.
            'Int f() { return Int(1); } export "f";',
            'n Int = Int(1) export "n";',
            # An export line names a package, never a string or a member.
            'export "synth";',
            "export synth$Synth;",
            "export synth",
            # zanec has no parameterized packages, so no line names an instance.
            "export clap<synth$Synth>;",
        ):
            with self.subTest(source=source):
                self.assert_rejects(source)


if __name__ == "__main__":
    unittest.main()
