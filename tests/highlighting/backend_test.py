"""Exercise actual generated parsers and consumers, not just output strings."""
import ctypes
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

from tools.grammar import conflicts
from tools.grammar.__main__ import ROOT
from tests.parser import syntax_test

try:
    from tree_sitter import Language, Parser, Query, QueryCursor
except ImportError:
    Language = None

SPAN_DUMP = ROOT / '_build/default/tools/inspect/span_dump.exe'
# The zane-nvim plugin, whose zane-bound? predicate Neovim's query uses.
NEOVIM_PLUGIN = Path(os.environ.get('ZANE_NVIM_PLUGIN') or ROOT / '.zane-nvim')

try:
    # The pinned CLI, found on PATH or where npm ci installs it.
    TREE_SITTER = conflicts.executable(os.environ.get('TREE_SITTER'))
except ValueError:
    TREE_SITTER = None


def needs(condition, reason):
    # CI sets this, so a missing tool fails the run instead of skipping its tests.
    if not condition and os.environ.get('ZANE_REQUIRE_HIGHLIGHTING_TOOLS'):
        raise RuntimeError(reason + ' (ZANE_REQUIRE_HIGHLIGHTING_TOOLS is set)')
    return unittest.skipUnless(condition, reason)


def cases(suite):
    for case in suite:
        if isinstance(case, unittest.TestSuite):
            yield from cases(case)
        else:
            yield case


def accepted_sources():
    """Every source that the compiler's syntax suite requires to parse."""
    suite = unittest.defaultTestLoader.loadTestsFromModule(syntax_test)
    accepted = []
    for case in cases(suite):
        case.setUp = lambda: None
        case.assert_parses = lambda source: accepted.append(source.encode())
        case.assert_rejects = lambda source: None
    result = unittest.TestResult()
    suite.run(result)
    if result.errors or result.failures:
        raise AssertionError(result.errors + result.failures)
    return accepted


def check(command, **kwargs):
    result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True, timeout=120, **kwargs)
    if result.returncode:
        raise AssertionError(result.stdout + result.stderr)
    return result


@needs(Language and TREE_SITTER and shutil.which('cc'), 'requires the pinned tree-sitter-cli, Python tree-sitter and a C compiler')
class BackendTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(dir=ROOT)
        cls.addClassCleanup(cls.temp.cleanup)
        cls.runtime = Path(cls.temp.name)
        source = ROOT / 'editors/tree-sitter-zane'
        result = subprocess.run([TREE_SITTER, 'generate'], cwd=source, capture_output=True, text=True, timeout=120)
        if result.returncode:
            raise AssertionError(result.stderr)
        (cls.runtime / 'parser').mkdir()
        library = cls.runtime / 'parser/zane.so'
        check(['cc', '-shared', '-fPIC', '-I', str(source / 'src'), str(source / 'src/parser.c'), '-o', str(library)])
        cls.lib = ctypes.CDLL(str(library))
        cls.lib.tree_sitter_zane.restype = ctypes.c_void_p
        # Use the capsule interface rather than deprecated integer pointers.
        capsule = ctypes.pythonapi.PyCapsule_New
        capsule.restype = ctypes.py_object
        capsule.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_void_p]
        cls.language = Language(capsule(cls.lib.tree_sitter_zane(), b'tree_sitter.Language', None))
        cls.parser = Parser(cls.language)
        cls.query = Query(cls.language, (source / 'queries/highlights.scm').read_text())
        # Neovim reads the query nvim-treesitter installs from editors/neovim/queries.
        shutil.copytree(ROOT / 'editors/neovim/queries', cls.runtime / 'queries/zane')

    def test_existing_accepted_syntax_examples(self):
        # Reuse all accepted examples from the compiler's syntax suite. The
        # editor parser intentionally omits OCaml actions and Statement_check;
        # compiler rejection expectations are tested separately below.
        accepted = accepted_sources()
        for source in accepted:
            self.assertFalse(self.parser.parse(source).root_node.has_error, source)
        self.assertGreater(len(accepted), 50)

    def test_existing_parser_fixtures(self):
        for path in (ROOT / 'tests/parser/fixtures').glob('*.zn'):
            with self.subTest(path=path.name):
                self.assertFalse(self.parser.parse(path.read_bytes()).root_node.has_error)

    def test_reserved_words_and_invalid_identifier_spellings(self):
        for source in ('type Int = struct {}', 'type Intx = struct {}', 'type Résultat = struct {}', 'type _Type = struct {}', 'type Typex = struct {}', '_private Int = 1;', '_return Int = 1;', 'returning Int = 1;'):
            self.assertFalse(self.parser.parse(source.encode()).root_node.has_error, source)
        for source in ('return Int = 1;', 'type Type = struct {}', 'type type = struct {}', 'a_b Int = 1;', 'x Int = 1.5.2;', 'x Int = @@@;'):
            self.assertTrue(self.parser.parse(source.encode()).root_node.has_error, source)

    def test_highlight_queries_capture_context_and_lexical_tokens(self):
        source = b'/// docs\nUnit main() { x Float = 3.14; f("return // type"); return Unit(); }'
        tree = self.parser.parse(source)
        self.assertFalse(tree.root_node.has_error)
        captures = QueryCursor(self.query).captures(tree.root_node)
        for capture in ('comment.documentation', 'type', 'function', 'function.call', 'number.float', 'string', 'keyword.return'):
            self.assertIn(capture, captures)
        self.assertEqual([source[n.start_byte:n.end_byte] for n in captures['number.float']], [b'3.14'])
        self.assertEqual([source[n.start_byte:n.end_byte] for n in captures['keyword.return']], [b'return'])

    def test_only_declared_verb_names_are_functions(self):
        # Anchors skip anonymous tokens, so an operator's or a lambda's first
        # parameter sits where a named verb's name does; neither is a function.
        cases = {
            b'Int +(a Int, b Int) => a;': [],
            b'Int ~(a Int, b Int) => a;': [],
            b'f Int(x Int) => x;': [],
            b'Int f(x Int) => x;': [b'f'],
            b'Int f(this T, y Int) mut { return y; }': [b'f'],
            b'Unit main() { Int g() => 1; h Int(y Int) => y; Unit k() => f() {} }': [b'main', b'g', b'k'],
        }
        for source, names in cases.items():
            with self.subTest(source=source):
                tree = self.parser.parse(source)
                self.assertFalse(tree.root_node.has_error)
                captures = QueryCursor(self.query).captures(tree.root_node)
                found = sorted((n.start_byte, source[n.start_byte:n.end_byte]) for n in captures.get('function', []))
                self.assertEqual([name for _, name in found], names)

    def assert_roles(self, source, **expected):
        tree = self.parser.parse(source)
        self.assertFalse(tree.root_node.has_error, source)
        captures = QueryCursor(self.query).captures(tree.root_node)
        for role in ('module', 'function.call', 'function.method.call', 'variable.member', 'module.builtin', 'type.builtin', 'function.builtin', 'constant.builtin'):
            nodes = sorted(captures.get(role, []), key=lambda n: n.start_byte)
            self.assertEqual([source[n.start_byte:n.end_byte] for n in nodes], expected.get(role, []), (source, role))

    def test_namespaces_are_distinct_from_calls_and_imported_members(self):
        self.assert_roles(
            b'package core; import lib; import lib as other; import lib$value as local; import lib$Thing as Alias; import lib$[value, Thing]; import lib$;',
            module=[b'core', b'lib', b'lib', b'other', b'lib', b'lib', b'lib', b'lib'])
        # An instance's arguments are no namespace, even a bare number
        # parameter written among them.
        self.assert_roles(
            b'import store[n] as s; import lib.store[n, Item] as t; import store[n]$make; '
            b'Int f() => store[n]$make(); alias A = store[n, lib$Item]$Thing;',
            module=[b'store', b's', b'lib', b'store', b't', b'store', b'store', b'store', b'lib'],
            **{'function.call': [b'make']})
        # Nor is a header's number parameter, written bare.
        self.assert_roles(b'package clap[App AppKind, n @concepts$Int];', module=[b'clap'], **{'module.builtin': [b'concepts'], 'type.builtin': [b'Int']})
        self.assert_roles(
            b'type Wrapper = struct { value @primitives$I64; } alias Ref = &pkg$Thing;',
            module=[b'pkg'], **{'variable.member': [b'value'], 'module.builtin': [b'primitives'], 'type.builtin': [b'I64']})
        # An intrinsic callee is also a builtin constant; the call pattern
        # comes later in the query, so Neovim draws the function.
        self.assert_roles(
            b'Int add(a Int, b Int) => @operators$add(a, b);',
            **{'module.builtin': [b'operators'], 'function.builtin': [b'add'], 'constant.builtin': [b'add']})

    def test_intrinsic_values_and_types_are_builtins(self):
        self.assert_roles(
            b'Unit main() { root Root(@math$sqrt); return @primitives$Unit(); }',
            **{'module.builtin': [b'math', b'primitives'], 'constant.builtin': [b'sqrt'], 'type.builtin': [b'Unit']})

    def test_function_and_method_calls_with_and_without_trailing_blocks(self):
        for tail in (b';', b' {}'):
            source = b'Unit main() { f()' + tail + b' pkg$run()' + tail + b' @controlflow$repeat()' + tail + b' }'
            self.assert_roles(source, module=[b'pkg'], **{'function.call': [b'f', b'run'], 'module.builtin': [b'controlflow'], 'function.builtin': [b'repeat'], 'constant.builtin': [b'repeat']})
            source = b'Unit main() { obj:pkg$method()' + tail + b' obj!@verbs$mutate()' + tail + b' obj.field()' + tail + b' }'
            self.assert_roles(source, module=[b'pkg'], **{'function.method.call': [b'method', b'field'], 'variable.member': [b'field'], 'module.builtin': [b'verbs'], 'function.builtin': [b'mutate'], 'constant.builtin': [b'mutate']})

    def test_namespace_markers_are_delimiters(self):
        source = b'alias Int = @primitives$I64;'
        tree = self.parser.parse(source)
        self.assertFalse(tree.root_node.has_error)
        captures = QueryCursor(self.query).captures(tree.root_node)
        text = lambda role: [source[n.start_byte:n.end_byte] for n in sorted(captures.get(role, []), key=lambda n: n.start_byte)]
        self.assertEqual(text('punctuation.delimiter'), [b'@', b'$', b';'])
        self.assertEqual(text('operator'), [b'='])

    def test_members_in_declarations_initializers_and_accesses(self):
        self.assert_roles(
            b'type Vec = struct { x Int; y Int; } Vec(x Int, y Int) => init{x = x; y = y;}',
            **{'variable.member': [b'x', b'y', b'x', b'y']})
        self.assert_roles(
            b'Vec zero() => Vec{x = 0; y = 0;} Int get(v Vec) => v.x;',
            **{'variable.member': [b'x', b'y', b'x']})
        self.assert_roles(
            b'Int get() => pkg$Enum.value;',
            module=[b'pkg'], **{'variable.member': [b'value']})

    @needs(SPAN_DUMP.exists(), 'requires span_dump.exe')
    def test_parameter_captures_are_the_compilers_parameters(self):
        # The compiler's CST marks which identifiers are parameters and block
        # binders; the shared query captures each where it is declared, and
        # nothing else.
        # Uses are Neovim's own captures, checked by tests/highlighting/neovim.lua.
        sources = accepted_sources() + [p.read_bytes() for p in sorted((ROOT / 'tests/parser/fixtures').glob('*.zn'))]
        # A closed file in the class's own runtime directory, which is removed
        # with it: Windows cannot let span_dump open a file Python holds open.
        path = self.runtime / 'parameters.zn'
        for source in sources:
            with self.subTest(source=source[:80]):
                path.write_bytes(source)
                spans = check([str(SPAN_DUMP), '--cst', str(path)]).stdout
                # Concept parameters are named in type case; those are types. A
                # block's binder is declared as a parameter is.
                expected = re.findall(r'^\s*(?:param|constructor_field|block_binder \S+) \| ([^\W\dA-Z]\w*)', spans, re.M)
                captures = QueryCursor(self.query).captures(self.parser.parse(source).root_node)
                nodes = sorted(captures.get('variable.parameter', []), key=lambda n: n.start_byte)
                self.assertEqual([source[n.start_byte:n.end_byte].decode() for n in nodes], expected)

    def test_comments_may_contain_backslashes(self):
        source = b'x Int = 1; // a \\ b\nUnit main() {}'
        tree = self.parser.parse(source)
        self.assertFalse(tree.root_node.has_error)
        captures = QueryCursor(self.query).captures(tree.root_node)
        self.assertEqual([source[n.start_byte:n.end_byte] for n in captures['comment']], [b'// a \\ b'])

    def test_incomplete_edits_recover_after_a_completed_declaration(self):
        source = b'type Int = struct {}\nUnit main() { f('
        tree = self.parser.parse(source)
        self.assertTrue(tree.root_node.has_error)
        captures = QueryCursor(self.query).captures(tree.root_node)
        self.assertIn(b'Int', [source[n.start_byte:n.end_byte] for n in captures['type']])

    @needs(shutil.which('nvim') and NEOVIM_PLUGIN.joinpath('lua/zane/init.lua').exists(), 'requires Neovim and a zane-nvim checkout in .zane-nvim or ZANE_NVIM_PLUGIN')
    def test_neovim_loads_parser_and_queries(self):
        check(['nvim', '--headless', '-u', 'NONE', '-l', str(ROOT / 'tests/highlighting/neovim.lua')], env={**os.environ, 'ZANE_TEST_ROOT': str(ROOT), 'ZANE_TEST_RUNTIME': str(self.runtime), 'ZANE_NVIM_PLUGIN': str(NEOVIM_PLUGIN)})


@needs(shutil.which('typst'), 'requires Typst')
class TypstTests(unittest.TestCase):
    def test_generated_sublime_syntax_compiles_and_colours_code(self):
        import xml.etree.ElementTree as ET
        with tempfile.TemporaryDirectory(dir=ROOT) as temp:
            output = Path(temp) / 'example.svg'
            check(['typst', 'compile', '--root', str(ROOT), 'tests/highlighting/example.typ', str(output)])
            svg = ET.parse(output)
            colours = {e.attrib['fill'] for e in svg.iter() if 'fill' in e.attrib and e.attrib['fill'].startswith('#')}
            self.assertGreater(len(colours), 3, colours)


@needs((ROOT / '_build/default/tests/highlighting/parser_check.exe').exists(), 'requires parser_check.exe')
class CompilerTests(unittest.TestCase):
    def test_existing_acceptance_and_rejection_suite(self):
        previous = syntax_test.COMPILER
        try:
            syntax_test.COMPILER = ROOT / '_build/default/tests/highlighting/parser_check.exe'
            suite = unittest.defaultTestLoader.loadTestsFromModule(syntax_test)
            result = unittest.TestResult()
            suite.run(result)
            self.assertFalse(result.errors or result.failures, result.errors + result.failures)
            self.assertGreater(result.testsRun, 30)
        finally:
            syntax_test.COMPILER = previous
