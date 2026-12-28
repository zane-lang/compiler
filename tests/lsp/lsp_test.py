"""`zanec --lsp` driven over JSON-RPC, one test per rule of
docs/design/language-server.md.

The fixture project has a library package (`lib/geo`) and a program
(`bin/app`) that imports it. The builds are given in the initialization
options, as an editor without `zane` gives them, so the tests need no `zane`;
`ListingTest` runs a stand-in for it.
"""

import contextlib
import pathlib
import re
import shutil
import sys
import tempfile
import unittest
import urllib.parse
import urllib.request

from tests.lsp.client import ROOT, ZANEC, Client, ResponseError, position_of, uri

FIXTURE = pathlib.Path(__file__).resolve().parent / "fixtures" / "project"

# The reserved words, as the generated lexer lists them.
KEYWORDS = set(
    re.findall(r'"([^"]+)"', re.search(r"let words = \[(.*?)\]", (ROOT / "lib" / "cst" / "lexer.ml").read_text()).group(1))
)


def builds(root):
    lib, app = root / "lib" / "geo", root / "bin" / "app"
    return [
        {"label": "the library packages", "flags": ["--no-root", "--package", f"geo={lib}"]},
        {"label": "bin/app/", "flags": ["--root", "--package", f"app={app}", "--package", f"geo={lib}"]},
    ]


def labels(items):
    return {i["label"] for i in items}


def apply_edits(text, edits):
    """`text`, which is ASCII, with a rename's one-line `edits`, last first."""
    lines = text.split("\n")
    for e in edits:
        start, end = e["range"]["start"], e["range"]["end"]
        line = lines[start["line"]]
        lines[start["line"]] = line[: start["character"]] + e["newText"] + line[end["character"] :]
    return "\n".join(lines)


@unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
class ServerTest(unittest.TestCase):
    encodings = ("utf-16",)

    def setUp(self):
        # A copy, so a test may change files on disk.
        self.dir = pathlib.Path(tempfile.mkdtemp())
        self.root = (self.dir / "project").resolve()
        shutil.copytree(FIXTURE, self.root)
        self.main = self.root / "bin" / "app" / "main.zn"
        self.geo = self.root / "lib" / "geo" / "geo.zn"
        self.shapes = self.root / "lib" / "geo" / "shapes.zn"
        self.client = Client()
        self.init = self.client.initialize(self.root, builds(self.root), self.encodings)
        self.text = self.client.open(self.main)

    def tearDown(self):
        self.client.close()
        shutil.rmtree(self.dir)

    def at(self, method, path, text, needle, occurrence=0, offset=0, **extra):
        line, character = position_of(text, needle, occurrence, offset)
        return self.client.at(method, path, line, character, **extra)

    def span_text(self, location, text=None):
        parsed = urllib.parse.urlparse(location["uri"])
        path = pathlib.Path(urllib.request.url2pathname(parsed.path))
        text = text if text is not None else path.read_text()
        r = location["range"]
        lines = text.split("\n")
        assert r["start"]["line"] == r["end"]["line"]
        line = lines[r["start"]["line"]].encode("utf-16-le")
        return line[r["start"]["character"] * 2 : r["end"]["character"] * 2].decode("utf-16-le")


class DiagnosticsTest(ServerTest):
    def test_a_type_error_is_published_and_clears_when_fixed_unsaved(self):
        broken = self.text.replace("dist(origin, far)", "dist(origin, far, far)")
        self.client.change(self.main, broken)
        diagnostics = self.client.diagnostics(self.main)
        self.assertEqual(len(diagnostics), 1)
        self.assertIn("no `dist` accepts", diagnostics[0]["message"])
        self.assertEqual(diagnostics[0]["range"]["start"]["line"], position_of(broken, "dist(origin")[0])
        self.client.change(self.main, self.text, version=3)
        self.assertEqual(self.client.diagnostics(self.main), [])

    def test_every_syntax_error_is_published(self):
        # The parse restarts at the declaration after a syntax error, so a
        # second one, inside the body of `main`, is found too.
        broken = self.text.replace("alias Float = @primitives$F64;", "alias Float = ;").replace(
            "first Float = pair.left;", "first Float = ;"
        )
        self.client.change(self.main, broken)
        diagnostics = self.client.diagnostics(self.main)
        self.assertEqual(
            [(d["range"]["start"]["line"], d["range"]["start"]["character"]) for d in diagnostics],
            [position_of(broken, "= ;", offset=2), position_of(broken, "= ;", occurrence=1, offset=2)],
        )

    def test_a_parse_error_shows_alone_and_keeps_the_other_files_results(self):
        self.client.change(self.main, self.text.replace("d Float = dist(origin, far);", "d Float = dist(origin,"))
        diagnostics = self.client.diagnostics(self.main)
        self.assertEqual(len(diagnostics), 1)
        # The library's files still answer, checked against main.zn's last
        # text that parsed.
        geo = self.geo.read_text()
        found = self.at("textDocument/definition", self.geo, geo, "dist(this")
        self.assertEqual(self.span_text(found[0]), "dist")

    def published_since(self, start, path):
        """The number of diagnostics in each notification for `path` after
        the first `start` notifications."""
        return [
            len(n["params"]["diagnostics"])
            for n in self.client.notifications[start:]
            if n["method"] == "textDocument/publishDiagnostics" and n["params"]["uri"] == uri(path)
        ]

    def test_a_corrected_syntax_error_clears_before_the_check(self):
        broken = self.text.replace("dist(origin, far)", "dist(origin,")
        self.client.change(self.main, broken)
        self.assertEqual(len(self.client.diagnostics(self.main)), 1)
        start = len(self.client.notifications)
        # The syntax error goes at once, and the check then finds a type error.
        self.client.change(self.main, self.text.replace("dist(origin, far)", "dist(origin, far, far)"), version=3)
        self.client.diagnostics(self.main)
        self.assertEqual(self.published_since(start, self.main), [0, 1])

    def test_an_edit_that_leaves_the_builds_text_runs_no_check(self):
        self.client.diagnostics(self.main)
        # The client watches no files, so only a check finds this change.
        self.geo.write_text(self.geo.read_text().replace("dist(", "distance("))
        self.client.change(self.main, self.text.replace("dist(origin, far)", "dist(origin,"))
        self.assertEqual(len(self.client.diagnostics(self.main)), 1)
        self.client.change(self.main, self.text, version=3)
        self.assertEqual(self.client.diagnostics(self.main), [])
        self.client.change(self.main, self.text + "\n", version=4)
        self.assertTrue(self.client.diagnostics(self.main))

    def test_a_save_reads_the_other_files_again(self):
        self.assertFalse(self.client.diagnostics(self.main))
        self.geo.write_text(self.geo.read_text().replace("dist(", "distance("))
        self.client.notify("textDocument/didSave", {"textDocument": {"uri": uri(self.main)}})
        self.assertTrue(self.client.diagnostics(self.main))

    def test_a_file_opened_with_a_syntax_error_recovers(self):
        broken = self.text.replace("dist(origin, far)", "dist(origin,")
        self.client.notify("textDocument/didClose", {"textDocument": {"uri": uri(self.main)}})
        self.main.write_text(broken)
        self.client.open(self.main)
        self.assertEqual(len(self.client.diagnostics(self.main)), 1)
        self.client.change(self.main, self.text)
        self.assertEqual(self.client.diagnostics(self.main), [])
        found = self.at("textDocument/definition", self.main, self.text, "dist(origin")
        self.assertTrue(found[0]["uri"].endswith("geo.zn"))

    def test_a_problem_in_a_library_file_is_published_for_that_file(self):
        geo = self.client.open(self.geo)
        self.client.change(self.geo, geo.replace("return @operators$add(", "return @operators$plus("))
        diagnostics = self.client.diagnostics(self.geo)
        self.assertTrue(any("@operators$plus" in d["message"] for d in diagnostics))

    def test_an_unsaved_new_file_is_part_of_its_package(self):
        extra = self.root / "lib" / "geo" / "extra.zn"
        text = "package geo;\n\nFloat twice(p Point) => @operators$add(p.x, p.x);\n"
        self.client.open(extra, text)
        # A file with no problems gets no notification at all.
        self.assertFalse(self.client.diagnostics(extra))
        found = self.at("textDocument/definition", extra, text, "Point)")
        self.assertTrue(found[0]["uri"].endswith("geo.zn"))

    def test_a_linked_file_keeps_its_unsaved_text(self):
        # main.zn is a link to main.src; the package reads main.zn, so the
        # editor's text for main.zn is what the build checks.
        source = self.main.with_suffix(".src")
        self.main.rename(source)
        self.main.symlink_to(source.name)
        self.client.open(self.main, self.text)
        self.client.change(self.main, self.text.replace("dist(origin, far)", "dist(origin, far, far)"))
        diagnostics = self.client.diagnostics(self.main)
        self.assertEqual(len(diagnostics), 1)

    def test_lines_may_end_in_a_bare_carriage_return(self):
        self.client.change(self.main, self.text.replace("\n", "\r"))
        self.assertFalse(self.client.diagnostics(self.main))
        found = self.at("textDocument/definition", self.main, self.text, "dist(origin")
        self.assertEqual(self.span_text(found[0]), "dist")

    def test_a_file_on_another_machine_is_ignored(self):
        remote = "file://elsewhere" + uri(self.main)[len("file://") :]
        params = {"textDocument": {"uri": remote}, "position": {"line": 0, "character": 0}}
        self.client.notify(
            "textDocument/didOpen",
            {"textDocument": {"uri": remote, "languageId": "zane", "version": 1, "text": self.text}},
        )
        self.assertIsNone(self.client.request("textDocument/hover", params))


class CFileTest(unittest.TestCase):
    def test_saving_an_open_c_file_compiles_it_again(self):
        root = pathlib.Path(tempfile.mkdtemp()).resolve()
        self.addCleanup(shutil.rmtree, root)
        app = root / "app"
        app.mkdir()
        main, api = app / "main.zn", app / "api.h"
        main.write_text('package app;\n\n@primitives$I64 twice(x @primitives$I64) foreign "twice";\n')
        source = "#include <stdint.h>\nint64_t twice(int64_t x);\n"
        api.write_text(source)
        (app / "api.c").write_text('#include "api.h"\nint64_t twice(int64_t x) { return 2 * x; }\n')
        client = Client()
        self.addCleanup(client.close)
        client.initialize(root, [{"label": "app", "flags": ["--no-root", "--package", f"app={app}"]}])
        client.open(main)
        client.open(api)
        self.assertFalse(client.diagnostics(main))
        api.write_text(source.replace("twice", "thrice"))
        client.notify("textDocument/didSave", {"textDocument": {"uri": uri(api)}})
        self.assertTrue(any("twice" in d["message"] for d in client.diagnostics(main) or []))


class ReachedTest(unittest.TestCase):
    """A build lists every package it may import, and the server checks those
    it reaches and those with an open file (lsp-D19)."""

    def setUp(self):
        self.root = pathlib.Path(tempfile.mkdtemp()).resolve()
        self.addCleanup(shutil.rmtree, self.root)
        self.app = self.write("app", "package app;\n\nUnit main() {\n}\n")
        # `broken` names a function that nothing declares.
        self.broken = self.write("broken", "package broken;\n\nUnit run() {\n\tmissing();\n}\n")
        packages = []
        for name in ("app", "broken"):
            packages += ["--package", f"{name}={self.root / name}"]
        self.client = Client()
        self.addCleanup(self.client.close)
        flags = ["--root", *packages, "--import", "app:broken=broken"]
        self.client.initialize(self.root, [{"label": "app", "flags": flags}])

    def write(self, name, text):
        path = self.root / name / f"{name}.zn"
        path.parent.mkdir()
        path.write_text(text.replace("Unit", "@primitives$Unit"))
        return path

    def problems(self, path):
        return [d["message"] for d in self.client.diagnostics(path) or []]

    def test_a_package_is_checked_once_an_import_reaches_it(self):
        text = self.client.open(self.app)
        self.assertEqual(self.problems(self.broken), [])
        self.client.change(self.app, text.replace("app;\n", "app;\n\nimport broken;\n"))
        self.assertTrue(any("missing" in m for m in self.problems(self.broken)))

    def test_an_open_file_of_an_unreached_package_is_checked(self):
        self.client.open(self.app)
        text = self.client.open(self.broken)
        self.assertTrue(any("missing" in m for m in self.problems(self.broken)))
        line, character = position_of(text, "run()")
        self.assertIn("run", str(self.client.at("textDocument/hover", self.broken, line, character)))


# A `zane` whose `builds` lists the packages in `lib/`, each of which may
# import the others, and counts its runs. Each line of `zane.coda` is the root
# of another project, whose packages it lists too. It fails for an empty package, as
# `zane` does.
FAKE_ZANE = """#!{python}
import json, pathlib, sys
root = pathlib.Path.cwd()
with open(root / "runs", "a") as runs:
    runs.write("run\\n")
roots = [root, *map(pathlib.Path, (root / "zane.coda").read_text().splitlines())]
libs = sorted(p for r in roots for p in (r / "lib").iterdir() if p.is_dir())
if not all(list(p.glob("*.zn")) for p in libs):
    sys.exit("a package has no sources")
flags = ["--no-root"]
for p in libs:
    flags += ["--package", f"{{p.name}}={{p}}"]
# Once a build gives any `--import`, its packages import through them alone,
# so `zane` always gives one.
flags += ["--import", f"{{libs[0].name}}:{{libs[0].name}}={{libs[0].name}}"]
for p in libs:
    for q in libs:
        if p != q:
            flags += ["--import", f"{{p.name}}:{{q.name}}={{q.name}}"]
print(json.dumps({{"builds": [{{"label": "the library packages", "flags": flags}}]}}))
"""


@unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
@unittest.skipIf(sys.platform == "win32", "the stand-in for `zane` is a script")
class ListingTest(unittest.TestCase):
    """The server lists a project's builds again when its manifests or package
    directories change (lsp-D3). The client offers no file watching."""

    USE = "package widget;\n\nimport constants;\n\n@primitives$Unit run() {\n\tconstants$go();\n\treturn @primitives$Unit();\n}\n"
    GO = "package constants;\n\n@primitives$Unit go() {\n\treturn @primitives$Unit();\n}\n"

    def setUp(self):
        self.root = pathlib.Path(tempfile.mkdtemp()).resolve()
        self.addCleanup(shutil.rmtree, self.root)
        zane = self.root / "zane"
        zane.write_text(FAKE_ZANE.format(python=sys.executable))
        zane.chmod(0o755)
        (self.root / "zane.coda").write_text("")
        self.widget = self.root / "lib" / "widget" / "widget.zn"
        self.constants = self.root / "lib" / "constants" / "constants.zn"
        self.write(self.widget, self.USE)
        self.client = Client(["--zane", str(zane)])
        self.addCleanup(self.client.close)
        self.client.initialize(self.root)
        self.client.open(self.widget)
        # An answer shows that the server has made its first list.
        self.assertTrue(self.problems(self.widget))

    def write(self, path, text):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def save(self, path):
        self.client.notify("textDocument/didSave", {"textDocument": {"uri": uri(path)}})

    def problems(self, path):
        return [d["message"] for d in self.client.diagnostics(path) or []]

    def runs(self):
        return len((self.root / "runs").read_text().splitlines())

    def test_a_new_package_can_be_imported_once_it_is_saved(self):
        self.assertTrue(any("may not import `constants`" in m for m in self.problems(self.widget)))
        self.client.open(self.constants, self.GO)
        self.write(self.constants, self.GO)
        self.save(self.constants)
        self.assertEqual(self.problems(self.widget), [])

    def test_a_package_made_outside_the_editor_is_found_on_a_save(self):
        self.write(self.constants, self.GO)
        self.save(self.widget)
        self.assertEqual(self.problems(self.widget), [])

    def test_a_directory_without_sources_keeps_the_builds(self):
        self.write(self.constants, self.GO)
        self.save(self.widget)
        self.assertEqual(self.problems(self.widget), [])
        (self.root / "lib" / "empty").mkdir()
        self.save(self.widget)
        self.assertEqual(self.problems(self.widget), [])
        self.assertEqual(self.runs(), 3)
        (self.root / "lib" / "empty").rmdir()
        self.save(self.widget)
        self.assertEqual(self.problems(self.widget), [])
        self.assertEqual(self.runs(), 4)

    def test_opening_a_document_finds_a_new_package(self):
        self.write(self.constants, self.GO)
        self.client.open(self.constants)
        self.assertEqual(self.problems(self.widget), [])

    def test_a_reported_change_on_disk_finds_a_new_package(self):
        self.write(self.constants, self.GO)
        change = {"uri": uri(self.constants), "type": 1}
        self.client.notify("workspace/didChangeWatchedFiles", {"changes": [change]})
        self.assertEqual(self.problems(self.widget), [])

    def test_a_new_package_of_a_dependency_is_found(self):
        other = self.root / "other"
        self.write(other / "zane.coda", "")
        self.write(other / "lib" / "first" / "first.zn", self.GO.replace("constants", "first"))
        (self.root / "zane.coda").write_text(str(other))
        self.save(self.widget)
        self.assertTrue(self.problems(self.widget))
        self.write(other / "lib" / "constants" / "constants.zn", self.GO)
        self.save(self.widget)
        self.assertEqual(self.problems(self.widget), [])

    def test_a_deleted_package_keeps_no_diagnostics(self):
        self.write(self.constants, self.GO.replace("\treturn", "\tmissing();\n\treturn"))
        self.save(self.widget)
        self.assertTrue(self.problems(self.constants))
        shutil.rmtree(self.constants.parent)
        self.save(self.widget)
        self.assertTrue(any("may not import `constants`" in m for m in self.problems(self.widget)))
        self.assertEqual(self.problems(self.constants), [])

    def test_only_a_change_lists_the_builds_again(self):
        self.save(self.widget)
        self.problems(self.widget)
        self.assertEqual(self.runs(), 1)
        (self.root / "other" / "lib").mkdir(parents=True)
        (self.root / "zane.coda").write_text(str(self.root / "other"))
        self.save(self.widget)
        self.problems(self.widget)
        self.assertEqual(self.runs(), 2)


class TransportTest(unittest.TestCase):
    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_frame_the_server_cannot_read_ends_it_rather_than_hanging_it(self):
        client = Client()
        try:
            client.process.stdin.write(b"Content-Length: -5\r\n\r\n")
            client.process.stdin.flush()
            client.process.wait(timeout=10)
        finally:
            client.process.kill()
            for stream in (client.process.stdin, client.process.stdout, client.process.stderr):
                stream.close()


class ShownOnceTest(unittest.TestCase):
    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_problem_without_a_file_is_shown_once_while_it_lasts(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            shutil.copytree(FIXTURE, root / "project")
            lib = root / "project" / "lib" / "geo"
            missing = root / "project" / "lib" / "missing"
            client = Client()
            try:
                flags = ["--no-root", "--package", f"geo={lib}", "--package", f"missing={missing}"]
                client.initialize(root / "project", [{"label": "the library packages", "flags": flags}])
                geo = client.open(lib / "geo.zn")
                for version in (2, 3):
                    client.change(lib / "geo.zn", geo + "\n" * version, version=version)
                    client.diagnostics(lib / "geo.zn")
                shown = [n for n in client.notifications if n["method"] == "window/showMessage"]
                logged = [n for n in client.notifications if n["method"] == "window/logMessage" and "missing" in n["params"]["message"]]
                self.assertEqual(len(shown), 1, shown)
                self.assertIn("missing", shown[0]["params"]["message"])
                self.assertGreaterEqual(len(logged), 2)
            finally:
                client.close()


class HoverTest(ServerTest):
    def hover(self, needle, occurrence=0, offset=0, path=None, text=None):
        result = self.at("textDocument/hover", path or self.main, text or self.text, needle, occurrence, offset)
        return result["contents"]["value"] if result else None

    def test_a_call_shows_the_signature_and_the_documentation(self):
        value = self.hover("dist(origin")
        self.assertIn("dist(geo$Point, geo$Point)", value)
        self.assertIn("The squared distance between two points.", value)

    def test_a_local_shows_its_type(self):
        self.assertIn("far geo$Point", self.hover("far, Float(2.0)"))

    def test_a_field_read_shows_the_field(self):
        self.assertIn("x @primitives$F64", self.hover("far.x", offset=4))

    def test_a_type_name_shows_its_definition(self):
        self.assertIn("type Point = struct{ x @primitives$F64; y @primitives$F64 }", self.hover("Point = Point(Float(3.0)"))

    def test_a_foreign_capability_shows_its_global_and_start_up_function(self):
        text = self.text.replace(
            "Unit main(", 'type Port = #extern{ cType = "port_t"; global = "port"; init = "port_start"; }\n\nUnit main(', 1
        )
        self.client.change(self.main, text, version=5)
        value = self.hover("Port = #extern", text=text)
        self.assertIn('#extern{ cType = port_t; global = port; init = port_start; }', value)

    def test_an_intrinsic_type_shows_its_constructors_and_description(self):
        value = self.hover("@primitives$F64;", offset=13)
        self.assertIn("type @primitives$F64", value)
        self.assertIn("@primitives$F64(value @concepts$Float)", value)
        self.assertIn("A 64-bit IEEE 754 float", value)

    def test_an_intrinsic_call_shows_its_overloads_and_description(self):
        text = self.text.replace("return Unit();", "z Float = @math$fma(d, d, d);\n\treturn Unit();")
        self.client.change(self.main, text, version=5)
        value = self.hover("@math$fma", offset=7, text=text)
        self.assertIn("@primitives$F64 @math$fma(left @primitives$F64, right @primitives$F64, addend @primitives$F64)", value)
        self.assertIn("rounded once", value)

    def test_an_intrinsic_method_and_value(self):
        text = self.text.replace("return Unit();", "console!print(label);\n\treturn Unit();")
        self.client.change(self.main, text, version=5)
        value = self.hover("print(label", text=text)
        self.assertIn("print(this @capabilities$Console, text @primitives$String) mut", value)
        self.assertIn("Writes `text` to the console", value)
        self.assertIn("@capabilities$Console", self.hover("console!print", offset=2, text=text))

    def test_an_enum_member_and_an_enum_map(self):
        self.assertIn("Color.red", self.hover("red;"))
        self.assertIn("warm", self.hover("warm;"))

    def test_inside_a_generic_body_nothing_instantiates(self):
        geo = self.geo.read_text()
        self.assertIn("value", self.hover("value;", path=self.geo, text=geo))
        self.assertIn("T Type", self.hover("T = value", path=self.geo, text=geo))


class StampTest(ServerTest):
    """The library is a dependency with a stamp, which no answer shows (lsp-D18)."""

    def setUp(self):
        super().setUp()
        self.client.close()
        self.client = Client()
        app = builds(self.root)[1]
        app["flags"] += ["--stamp", "geo=v0.12%7cdc3f13b6116964%"]
        self.client.initialize(self.root, [app], self.encodings)
        self.client.open(self.main)

    def test_a_hover(self):
        value = self.at("textDocument/hover", self.main, self.text, "dist(origin")["contents"]["value"]
        self.assertIn("dist(geo$Point, geo$Point)", value)
        self.assertIn("Declared in `geo`.", value)
        self.assertNotIn("%", value)

    def test_a_diagnostic(self):
        self.client.change(self.main, self.text.replace("dist(origin, far)", "dist(origin, far, far)"))
        (found,) = self.client.diagnostics(self.main)
        self.assertIn("geo$Point", found["message"])
        self.assertNotIn("%", found["message"])

    def test_a_completion_detail(self):
        text = self.text.replace("return Unit();", "k = far:|\n\treturn Unit();")
        line, character = position_of(text, "|")
        self.client.change(self.main, text.replace("|", ""))
        items = self.client.at("textDocument/completion", self.main, line, character)["items"]
        norm = next(i for i in items if i["label"] == "norm")
        self.assertIn("geo$Point", norm["detail"])
        self.assertNotIn("%", norm["detail"])

    def test_the_signatures_of_a_merged_completion(self):
        text = self.text.replace("return Unit();", "k = scal|\n\treturn Unit();")
        line, character = position_of(text, "|")
        self.client.change(self.main, text.replace("|", ""))
        (scaled,) = self.client.at("textDocument/completion", self.main, line, character)["items"]
        for shown in (scaled["detail"], scaled["documentation"]["value"]):
            self.assertIn("geo$Point", shown)
            self.assertNotIn("%", shown)


class DefinitionTest(ServerTest):
    def test_into_another_package(self):
        found = self.at("textDocument/definition", self.main, self.text, "dist(origin")
        self.assertTrue(found[0]["uri"].endswith("lib/geo/geo.zn"))
        self.assertEqual(self.span_text(found[0]), "dist")

    def test_an_overloaded_call_finds_the_overload_it_chose(self):
        geo = self.geo.read_text()
        one = self.at("textDocument/definition", self.main, self.text, "scaled(far)")[0]
        two = self.at("textDocument/definition", self.main, self.text, "scaled(far, ")[0]
        self.assertEqual(one["range"]["start"]["line"], position_of(geo, "scaled(p Point)")[0])
        self.assertEqual(two["range"]["start"]["line"], position_of(geo, "scaled(p Point, by")[0])

    def test_a_method_call_across_files(self):
        shapes = self.shapes.read_text()
        found = self.at("textDocument/definition", self.shapes, shapes, "norm()")
        self.assertTrue(found[0]["uri"].endswith("geo.zn"))

    def test_type_definition_of_a_local(self):
        found = self.at("textDocument/typeDefinition", self.main, self.text, "far:norm")
        self.assertEqual(self.span_text(found[0]), "Point")

    def test_a_named_constructor(self):
        found = self.at("textDocument/definition", self.main, self.text, "zero()")
        self.assertEqual(self.span_text(found[0]), "zero")

    def test_constructors_of_an_enum_and_a_variant(self):
        named = self.at("textDocument/definition", self.main, self.text, "background()")
        self.assertEqual(self.span_text(named[0]), "background")
        # An anonymous constructor's call finds the type it builds.
        geo_text = self.geo.read_text()
        anonymous = self.at("textDocument/definition", self.main, self.text, "Step();")
        self.assertTrue(anonymous[0]["uri"].endswith("lib/geo/geo.zn"))
        self.assertEqual(anonymous[0]["range"]["start"]["line"], position_of(geo_text, "type Step")[0])
        self.assertEqual(self.span_text(anonymous[0]), "Step")
        geo = self.client.request("textDocument/documentSymbol", {"textDocument": {"uri": uri(self.geo)}})
        names = [s["name"] for s in geo]
        self.assertIn("Color.background", names)
        self.assertIn("Step", names)

    def test_a_label_of_a_constructor_with_its_own_fields(self):
        geo = self.geo.read_text()
        found = self.at("textDocument/definition", self.main, self.text, "both =")
        self.assertEqual(found[0]["range"]["start"]["line"], position_of(geo, "Pair{ both")[0])
        self.assertEqual(self.span_text(found[0]), "both")

    def test_an_import_alias(self):
        found = self.at("textDocument/definition", self.main, self.text, "Twin{")
        self.assertEqual(self.span_text(found[0]), "Pair")

    def test_a_package_alias(self):
        extra = self.root / "bin" / "app" / "extra.zn"
        text = extra.read_text()
        found = self.at("textDocument/references", extra, text, "g$pick", context={"includeDeclaration": True})
        lines = sorted(r["range"]["start"]["line"] for r in found if r["uri"] == uri(extra))
        # The package key and its alias in the import, and the qualifier.
        import_line = position_of(text, "as g")[0]
        self.assertEqual(lines, [import_line, import_line, position_of(text, "g$pick")[0]])


class ReferencesTest(ServerTest):
    def refs(self, path, text, needle, include=True):
        found = self.at("textDocument/references", path, text, needle, context={"includeDeclaration": include})
        return sorted((r["uri"].rsplit("/", 1)[1], r["range"]["start"]["line"]) for r in found)

    def test_a_library_function_from_a_program(self):
        found = self.refs(self.main, self.text, "dist(origin")
        files = [f for f, _ in found]
        # The declaration, the call in `norm`, the import and the call in main.
        self.assertEqual(files.count("geo.zn"), 2)
        self.assertEqual(files.count("main.zn"), 2)

    def test_without_the_declaration(self):
        found = self.refs(self.main, self.text, "dist(origin", include=False)
        self.assertEqual(len(found), 3)

    def test_a_field_across_files(self):
        shapes = self.shapes.read_text()
        found = self.refs(self.shapes, shapes, "center:")
        self.assertEqual(len(found), 2)

    def test_a_local(self):
        found = self.refs(self.main, self.text, "origin, far")
        self.assertEqual(len(found), 2)

    def test_a_type_parameter_marked_twice(self):
        geo = self.geo.read_text()
        # The return type, and the marker of each parameter.
        self.assertEqual(len(self.refs(self.geo, geo, "T Type) => first")), 3)

    def test_a_number_parameter_in_a_type_argument(self):
        geo = self.geo.read_text()
        # The parameter's declaration, and its use as the array's length.
        self.assertEqual(len(self.refs(self.geo, geo, "size];")), 2)


class RenameTest(ServerTest):
    def rename(self, path, text, needle, new_name):
        return self.at("textDocument/rename", path, text, needle, newName=new_name)

    def test_a_function_across_files_keeps_other_spellings(self):
        edit = self.rename(self.main, self.text, "dist(origin", "distance")
        changes = edit["changes"]
        self.assertEqual(len(changes[uri(self.main)]), 2)
        self.assertEqual(len(changes[uri(self.geo)]), 2)
        for edits in changes.values():
            for e in edits:
                self.assertEqual(e["newText"], "distance")

    def test_edits_come_last_first(self):
        edit = self.rename(self.main, self.text, "far)", "target")
        starts = [(e["range"]["start"]["line"], e["range"]["start"]["character"]) for e in edit["changes"][uri(self.main)]]
        self.assertEqual(starts, sorted(starts, reverse=True))

    def test_a_local(self):
        edit = self.rename(self.main, self.text, "far)", "target")
        self.assertEqual(len(edit["changes"][uri(self.main)]), self.text.count("far"))

    def test_prepare_names_the_identifier(self):
        result = self.at("textDocument/prepareRename", self.main, self.text, "origin, far")
        self.assertEqual(result["placeholder"], "origin")

    def test_an_intrinsic_is_refused(self):
        with self.assertRaises(ResponseError):
            self.rename(self.main, self.text, "Unit;", "Nothing")

    def test_a_name_of_the_wrong_case_is_refused(self):
        with self.assertRaises(ResponseError):
            self.rename(self.main, self.text, "Point = Point(Float(3", "point")

    def test_an_import_alias_keeps_its_spelling(self):
        edit = self.rename(self.main, self.text, "Twin{", "Couple")
        main = edit["changes"][uri(self.main)]
        self.assertEqual(len(main), 1)
        self.assertEqual(main[0]["range"]["start"]["line"], position_of(self.text, "Pair as")[0])

    def test_a_named_constructor(self):
        edit = self.rename(self.main, self.text, "zero()", "start")
        self.assertEqual(len(edit["changes"][uri(self.main)]), 1)
        self.assertEqual(len(edit["changes"][uri(self.geo)]), 1)

    def test_a_label(self):
        edit = self.rename(self.main, self.text, "both =", "each")
        # The caller's label, and the field and its two reads in geo.zn.
        self.assertEqual(len(edit["changes"][uri(self.main)]), 1)
        self.assertEqual(len(edit["changes"][uri(self.geo)]), 4)


class SymbolsAndTokensTest(ServerTest):
    def test_document_symbols_cover_every_declaration(self):
        geo = self.client.request("textDocument/documentSymbol", {"textDocument": {"uri": uri(self.geo)}})
        names = [s["name"] for s in geo]
        for name in ["geo", "Point", "Color", "warm", "dist", "Point:norm", "same", "scaled"]:
            self.assertIn(name, names)
        point = next(s for s in geo if s["name"] == "Point" and "children" in s)
        self.assertEqual([c["name"] for c in point["children"]], ["x", "y"])

    def test_semantic_tokens_tell_names_apart(self):
        legend = self.init["capabilities"]["semanticTokensProvider"]["legend"]["tokenTypes"]
        data = self.client.request("textDocument/semanticTokens/full", {"textDocument": {"uri": uri(self.main)}})["data"]
        lines = self.text.split("\n")
        line = character = 0
        found = {}
        for i in range(0, len(data), 5):
            dl, dc, length, kind, _ = data[i : i + 5]
            line += dl
            character = character + dc if dl == 0 else dc
            found[lines[line][character : character + length]] = legend[kind]
        self.assertEqual(found["geo"], "namespace")
        self.assertEqual(found["Point"], "type")
        self.assertEqual(found["Color"], "enum")
        self.assertEqual(found["red"], "enumMember")
        self.assertEqual(found["dist"], "function")
        self.assertEqual(found["norm"], "method")
        self.assertEqual(found["origin"], "variable")
        # A block's binder receives its value as a parameter does.
        self.assertEqual(found["spot"], "parameter")
        self.assertEqual(found["warm"], "property")

    def test_intrinsics_get_no_semantic_token(self):
        # The Tree-sitter query colors an intrinsic such as `@primitives$Unit`,
        # so no token may start inside one.
        data = self.client.request("textDocument/semanticTokens/full", {"textDocument": {"uri": uri(self.main)}})["data"]
        starts, line, character = set(), 0, 0
        for i in range(0, len(data), 5):
            dl, dc = data[i : i + 2]
            line += dl
            character = character + dc if dl == 0 else dc
            starts.add((line, character))
        checked = 0
        for number, written in enumerate(self.text.split("\n")):
            for m in re.finditer(r"@[a-z]+\$[A-Za-z_][A-Za-z0-9_]*", written):
                # The suite negotiates UTF-16, so positions count UTF-16 code units.
                start = len(written[: m.start()].encode("utf-16-le")) // 2
                end = len(written[: m.end()].encode("utf-16-le")) // 2
                inside = {(number, c) for c in range(start, end)}
                self.assertFalse(inside & starts, f"main.zn:{number + 1}: `{m.group()}` has a token")
                checked += 1
        self.assertGreater(checked, 0)


    def test_every_identifier_of_the_fixture_is_recorded(self):
        # Semantic tokens come from the uses semantics recorded, so an
        # identifier with no token is a name the recorder missed.
        for path in sorted(self.root.rglob("*.zn")):
            text = self.client.open(path)
            data = self.client.request("textDocument/semanticTokens/full", {"textDocument": {"uri": uri(path)}})["data"]
            covered, line, character = set(), 0, 0
            for i in range(0, len(data), 5):
                dl, dc = data[i : i + 2]
                line += dl
                character = character + dc if dl == 0 else dc
                covered.add((line, character))
            for number, written in enumerate(text.split("\n")):
                code = re.sub(r'"[^"]*"', lambda m: " " * len(m.group()), written.split("//")[0])
                for m in re.finditer(r"[@$]?[A-Za-z_][A-Za-z0-9_]*", code):
                    word = m.group()
                    if word[0] in "@$" or word in KEYWORDS:
                        continue
                    character = len(written[: m.start()].encode("utf-16-le")) // 2
                    self.assertIn((number, character), covered, f"{path.name}:{number + 1}: `{word}` has no token")


class CompletionTest(ServerTest):
    def complete(self, path, text):
        line, character = position_of(text, "|")
        text = text.replace("|", "")
        self.client.change(path, text, version=5)
        return labels(self.client.at("textDocument/completion", path, line, character)["items"])

    def test_fields_after_a_dot(self):
        found = self.complete(self.main, self.text.replace("x Float = far.x;", "x Float = far.|"))
        self.assertTrue({"x", "y"} <= found)
        self.assertNotIn("norm", found)

    def test_methods_after_a_colon(self):
        found = self.complete(self.main, self.text.replace("far:norm()", "far:n|"))
        self.assertEqual(found, {"norm"})

    def test_names_in_scope(self):
        found = self.complete(self.main, self.text.replace("return Unit();", "o|\n\treturn Unit();"))
        self.assertIn("origin", found)
        self.assertIn("one", found)

    def test_types(self):
        found = self.complete(self.main, self.text.replace("c Color", "c Co|"))
        self.assertIn("Color", found)

    def test_a_kinds_alias_requirement_is_not_a_bare_name(self):
        found = self.complete(self.main, self.text.replace("c Color", "c Ho|"))
        self.assertIn("Holder", found)
        self.assertNotIn("Holder.Held", found)

    def test_a_private_field_is_hidden_outside_its_package(self):
        found = self.complete(self.main, self.text.replace("first Float = pair.left;", "first Float = pair.|"))
        self.assertTrue({"left", "right"} <= found)
        self.assertNotIn("_spare", found)

    def test_the_members_of_an_enum_type(self):
        found = self.items(self.main, self.text.replace("Color.red", "Color.|"))
        # `Color.background()` is a named constructor (types.md §3.4).
        self.assertEqual(set(found), {"red", "green", "blue", "background"})
        self.assertEqual(found["background"]["kind"], 4)

    # Every sort of associated member (types.md §3.4), on a type, a generic
    # type and a kind.
    ASSOCIATED = """

type Synth = struct { voices Float; }
Synth.name Float(1.0);
Synth._secret Float(2.0);
Float Synth.maxVoices() => Float(16.0);
Synth.mono() => init{ voices = Float(1.0); }
Synth._hidden() => init{ voices = Float(1.0); }
alias Synth.Dsp = Point;

type Box[T Type] = struct { value T; }
Box[T].of(value T Type) => init{ value; }
alias Box.Item = Float;

kind Named = Type;
Named.title Float;
Named.make();
alias Named.Part = Type;
"""

    def associated(self, typed, declarations=""):
        """The completion at `|` in `typed`, written in the body of `main`
        or, with `declarations`, after them."""
        geo = self.geo.read_text()
        self.client.open(self.geo)
        self.client.change(self.geo, geo + self.ASSOCIATED)
        if declarations:
            return self.items(self.main, self.text + declarations)
        return self.items(self.main, self.text.replace("return Unit();", f"{typed}\n\treturn Unit();"))

    def test_the_associated_members_of_a_type(self):
        found = self.associated("v = geo$Synth.|".replace("geo$", "g$").replace("g$", ""), "")
        self.assertEqual(found, {})  # `Synth` is not imported yet.
        self.text = self.text.replace("[Point, dist,", "[Synth, Box, Named, Point, dist,")
        public = {"name", "maxVoices", "mono", "Dsp"}
        for typed in ("v = Synth.|", "v = Synth.|;", "v Synth.|", "v Synth.|();"):
            self.assertEqual(set(self.associated(typed)), public, typed)
        found = self.associated("v = Synth.|")
        self.assertEqual({label: i["kind"] for label, i in found.items()}, {"name": 21, "maxVoices": 3, "mono": 4, "Dsp": 22})
        self.assertIn("F64", found["maxVoices"]["detail"].split("Synth")[0])
        self.assertEqual(set(self.associated("v = Synth.m|")), {"maxVoices", "mono"})
        # Through an alias, and to a member of the type it names.
        self.assertIn("zero", self.associated("v = Synth.Dsp.|"))
        # A generic type is written bare.
        self.assertEqual(set(self.associated("v = Box.|")), {"of", "Item"})

    def test_a_private_associated_member_is_offered_in_its_package(self):
        found = self.complete(self.client.open(self.geo) and self.geo, self.geo.read_text() + self.ASSOCIATED + "\nFloat f() => Synth._|;\n")
        self.assertEqual(found, {"_secret", "_hidden"})

    def test_a_type_position_offers_only_associated_aliases(self):
        self.text = self.text.replace("[Point, dist,", "[Synth, Box, Named, Point, dist,")
        for typed in ("Float f(a Synth.|) => Float(1.0);", "Float f(a Synth.D|) => Float(1.0);"):
            self.assertEqual(set(self.associated("", "\n" + typed + "\n")), {"Dsp"}, typed)
        # A generic type written bare, and a parameter of a type's header.
        self.assertEqual(set(self.associated("", "\nFloat f(a Box.|) => Float(1.0);\n")), {"Item"})
        self.assertEqual(set(self.associated("", "\ntype Held[T Named] = struct { part T.|; }\n")), {"Part"})

    def test_a_type_parameter_offers_the_members_its_kind_requires(self):
        self.text = self.text.replace("[Point, dist,", "[Synth, Box, Named, Point, dist,")
        # An instance's check binds `T` to `Mine`, which has a member that
        # `Named` does not require, so the body cannot name it.
        instance = """
type Mine = struct { x Float; }
Mine.title Float(1.0);
Mine.make() => init{ x = Float(1.0); }
alias Mine.Part = Float;
Mine.extra() => init{ x = Float(1.0); }
Mine g() => f(Mine);
"""
        for call in ("", instance):
            found = self.associated("", "\nT f(T Named) => T.|;\n" + call)
            self.assertEqual(set(found), {"title", "make", "Part"})

    def test_the_members_of_a_type_named_through_its_package(self):
        extra = self.root / "bin" / "app" / "extra.zn"
        text = self.client.open(extra)
        self.assertEqual(self.complete(extra, text.replace("g$pick(a, b)", "g$Point.|")), {"zero"})

    def test_an_imported_method_of_any_subject(self):
        found = self.complete(self.main, self.text.replace("far:norm()", "far:i|"))
        self.assertIn("itself", found)
        # extra.zn imports the package, but not the method.
        extra = self.root / "bin" / "app" / "extra.zn"
        text = self.client.open(extra)
        found = self.complete(extra, text.replace("g$pick(a, b)", "a:i|"))
        self.assertNotIn("itself", found)

    def test_an_enum_value_offers_its_maps(self):
        found = self.complete(self.main, self.text.replace("c.warm", "c.|"))
        self.assertEqual(found, {"warm"})

    def items(self, path, text):
        line, character = position_of(text, "|")
        self.client.change(path, text.replace("|", ""), version=5)
        return {i["label"]: i for i in self.client.at("textDocument/completion", path, line, character)["items"]}

    def only(self, path, text):
        """The one item of the completion at `|` in `text`."""
        line, character = position_of(text, "|")
        self.client.change(path, text.replace("|", ""), version=5)
        (found,) = self.client.at("textDocument/completion", path, line, character)["items"]
        return found

    def assert_merges(self, item, *signatures):
        self.assertEqual(item["detail"], f"{signatures[0]} (+{len(signatures) - 1} more)")
        self.assertEqual(item["documentation"]["value"], "```zane\n" + "\n".join(signatures) + "\n```")

    def test_the_overloads_of_a_name_share_one_item(self):
        f64 = "@primitives$F64"
        scaled = (f"{f64} scaled(geo$Point)", f"{f64} scaled(geo$Point, {f64})")
        self.assert_merges(self.only(self.main, self.text.replace("return Unit();", "k = scal|\n\treturn Unit();")), *scaled)
        single = "import geo$Pair as Twin;"
        self.assert_merges(self.only(self.main, self.text.replace(single, "import geo$sca|;")), *scaled)
        extra = self.root / "bin" / "app" / "extra.zn"
        text = self.client.open(extra)
        self.assert_merges(self.only(extra, text.replace("g$pick(a, b)", "g$sca|")), *scaled)

    def test_the_overloads_of_a_method_share_one_item(self):
        geo = self.client.open(self.geo)
        # The method of any subject comes last, though its text comes first,
        # and the `mut` overload is offered only after `!`.
        geo += "\nFloat grow(this Point, by Float) => by;\nBool grow(this T Type) => true;\n"
        geo += "Unit grow(this Point) mut { return Unit(); }\nFloat f(p Point) => p"
        item = self.only(self.geo, geo + ":gro|;\n")
        f64 = "@primitives$F64"
        self.assert_merges(item, f"{f64} grow(this geo$Point, {f64})", "@primitives$Bool grow(this T)")
        self.assertEqual(item["sortText"], "0grow")
        self.assertNotIn("more", self.only(self.geo, geo + "!gro|;\n")["detail"])

    def test_the_overloads_of_an_associated_member_share_one_item(self):
        geo = self.client.open(self.geo)
        item = self.only(self.geo, geo + "\nPoint.zero(x Float) => init{ x; y = x; }\nPoint f() => Point.ze|;\n")
        self.assertIn("(+1 more)", item["detail"])
        self.assertEqual(item["documentation"]["value"].count("zero("), 2)

    def test_the_overloads_of_an_intrinsic_are_listed_before_its_description(self):
        shown = self.only(self.main, self.text.replace("return Unit();", "x = @math$sq|\n\treturn Unit();"))["documentation"]["value"]
        self.assertLess(shown.index("@math$sqrt(value @primitives$F64)"), shown.index("The square root"))
        integer = self.only(self.main, self.text.replace("c Color", "c @primitives$I32|"))
        self.assertTrue(integer["detail"].startswith("type @primitives$I32 (+"), integer)
        self.assertIn("```zane\ntype @primitives$I32\n", integer["documentation"]["value"])

    def test_the_intrinsic_namespaces_after_an_at(self):
        found = self.items(self.main, self.text.replace("return Unit();", "@|\n\treturn Unit();"))
        self.assertEqual(set(found), {"primitives", "concepts", "operators", "math", "controlflow", "capabilities", "kinds"})
        self.assertEqual(found["math"]["insertText"], "math$")
        self.assertIn("math functions", found["math"]["documentation"]["value"])

    def test_the_names_of_a_namespace_with_their_signatures_and_descriptions(self):
        found = self.items(self.main, self.text.replace("return Unit();", "x = @math$sq|\n\treturn Unit();"))
        self.assertEqual(set(found), {"sqrt"})
        self.assertIn("@math$sqrt(value @primitives$F32)", found["sqrt"]["detail"])
        self.assertIn("The square root", found["sqrt"]["documentation"]["value"])

    def test_a_type_position_offers_only_types(self):
        found = self.complete(self.main, self.text.replace("c Color", "c @primitives$I|"))
        self.assertEqual(found, {"I32", "I64"})
        found = self.complete(self.main, self.text.replace("c Color", "c @concepts$|"))
        self.assertTrue({"Int", "Block"} <= found)
        # With no name typed yet, a type position still offers only types.
        found = self.complete(self.main, self.text.replace("c Color", "c @math$|"))
        self.assertEqual(found, set())
        # An expression with no name typed yet offers the functions.
        found = self.complete(self.main, self.text.replace("return Unit();", "x = @math$|\n\treturn Unit();"))
        self.assertIn("sqrt", found)

    def test_the_kinds_of_the_kinds_namespace(self):
        # syntax.md §2.7: `@kinds$` holds `Either` and `Equal`, which the compiler
        # provides beside `Type` and `#Type`, offered where a type is.
        found = self.items(self.main, self.text.replace("c Color", "c @kinds$|"))
        self.assertEqual(set(found), {"Either", "Equal"})
        self.assertIn("kind @kinds$Equal", found["Equal"]["detail"])
        self.assertIn("requires `==`", self.items(self.main, self.text.replace("return Unit();", "@|\n\treturn Unit();"))["kinds"]["documentation"]["value"])

    def test_the_methods_of_a_namespace_after_a_colon(self):
        found = self.complete(self.main, self.text.replace("return Unit();", "k = label:@primitives$byte|\n\treturn Unit();"))
        self.assertEqual(found, {"byteAt", "byteCount"})
        found = self.complete(self.main, self.text.replace("return Unit();", "console!@capabilities$pr|\n\treturn Unit();"))
        self.assertEqual(found, {"print"})
        # `print` is `mut`, so it is called with `!`, never with `:`.
        found = self.complete(self.main, self.text.replace("return Unit();", "console:@capabilities$pr|\n\treturn Unit();"))
        self.assertEqual(found, set())
        found = self.complete(self.main, self.text.replace("return Unit();", "console!@controlflow$|\n\treturn Unit();"))
        self.assertEqual(found, {"work", "register"})
        found = self.complete(self.main, self.text.replace("return Unit();", "x = @primitives$byte|\n\treturn Unit();"))
        self.assertEqual(found, set())

    def test_the_named_constructors_of_an_intrinsic_type(self):
        found = self.items(self.main, self.text.replace("return Unit();", "q = @primitives$ArrayRef.|\n\treturn Unit();"))
        self.assertEqual(set(found), {"fill", "map", "refs", "roaming"})
        # The checker supplies the position's conversion, so no call writes it.
        self.assertNotIn("index", found["fill"]["detail"])
        self.assertNotIn("index", found["map"]["detail"])
        found = self.items(self.main, self.text.replace("return Unit();", "q = @primitives$Array.|\n\treturn Unit();"))
        self.assertEqual(set(found), {"fill", "map"})

    def test_the_methods_of_an_intrinsic_type(self):
        found = self.complete(self.main, self.text.replace("return Unit();", "k = label:by|\n\treturn Unit();"))
        self.assertEqual(found, {"byteAt", "byteCount"})

    def test_an_import_offers_the_packages_it_may_name(self):
        for typed in ("import |", "import g|", "import g|;"):
            found = self.complete(self.main, self.text.replace("alias Unit", f"{typed}\n\nalias Unit", 1))
            self.assertEqual(found, {"geo"}, typed)
        # A build without import keys gives no library to name.
        self.assertEqual(self.complete(self.main, self.text.replace("alias Unit", "import geo.|\n\nalias Unit", 1)), set())

    def test_an_import_offers_the_members_of_its_package(self):
        single = "import geo$Pair as Twin;"
        found = self.items(self.main, self.text.replace(single, "import geo$|"))
        self.assertTrue({"Point", "Color", "dist", "pick", "itself"} <= set(found), found)
        # A method of `Point` is no member an import may name.
        self.assertNotIn("norm", found)
        self.assertIn("dist(geo$Point, geo$Point)", found["dist"]["detail"])
        self.assertEqual(self.complete(self.main, self.text.replace(single, "import geo$Po|;")), {"Point"})
        self.assertIn("Point", self.complete(self.main, self.text.replace(single, "import geo $|")))
        listed = self.text.replace("import geo$[Point, dist,", "import geo$[Point, di|,")
        self.assertEqual(self.complete(self.main, listed), {"dist"})
        self.assertEqual(self.complete(self.main, self.text.replace(single, "import geo$[\n\tPoint,\n\tdi|\n];")), {"dist"})
        self.assertEqual(self.complete(self.main, self.text.replace(single, "import geo$ hide [di|];")), {"dist"})
        self.assertEqual(self.complete(self.main, self.text.replace(single, "import geo a|")), {"as"})
        self.assertEqual(self.complete(self.main, self.text.replace(single, "import geo as g|")), set())

    def test_a_comment_that_mentions_an_import_is_no_import(self):
        found = self.complete(self.main, self.text.replace("return Unit();", "// import geo\n\to|\n\treturn Unit();"))
        self.assertIn("origin", found)

    def test_a_qualifier_offers_the_members_of_its_package(self):
        extra = self.root / "bin" / "app" / "extra.zn"
        text = self.client.open(extra)
        found = self.complete(extra, text.replace("g$pick(a, b)", "g$|"))
        self.assertTrue({"Point", "Color", "dist", "pick"} <= found, found)
        # `itself` is a method, `either` a function of the file's own package.
        self.assertFalse({"itself", "either", "a"} & found, found)
        self.assertEqual(self.complete(extra, text.replace("g$pick(a, b)", "g$pi|(a, b)")), {"pick"})
        # A type position offers only types.
        found = self.complete(extra, text.replace("either(a Float", "either(a g$|"))
        self.assertIn("Point", found)
        self.assertNotIn("dist", found)
        # A method named with its package has a subject that takes the value.
        self.assertEqual(self.complete(extra, text.replace("g$pick(a, b)", "a:g$|")), {"itself"})
        self.assertEqual(self.complete(extra, text.replace("g$pick(a, b)", "a!g$|")), set())
        self.assertEqual(self.complete(extra, text.replace("g$pick(a, b)", "a! g$|")), set())
        self.assertEqual(self.complete(extra, text.replace("g$pick(a, b)", "a: g$|")), {"itself"})

    def test_a_method_of_any_subject_sorts_last(self):
        found = self.items(self.main, self.text.replace("far:norm()", "far:|"))
        ordered = sorted(found, key=lambda label: found[label]["sortText"])
        self.assertEqual(ordered, ["norm", "itself"])

    def test_a_method_is_offered_after_the_marker_that_calls_it(self):
        geo = self.client.open(self.geo)
        self.client.change(self.geo, geo + "\nUnit reset(this Point) mut { return Unit(); }\n")
        self.assertEqual(self.complete(self.main, self.text.replace("far:norm()", "far!|")), {"reset"})
        self.assertNotIn("reset", self.complete(self.main, self.text.replace("far:norm()", "far:|")))

    def test_an_unimported_method_of_any_subject_is_not_offered(self):
        # `itself` is declared in the home package of `Point`, which does not
        # bring it into scope (functions.md §6.1).
        text = self.text.replace("scaled, itself,", "scaled,")
        self.assertEqual(self.complete(self.main, text.replace("far:norm()", "far:|")), {"norm"})


class ImportKeysTest(unittest.TestCase):
    """A build that gives each package its import keys: a completion offers
    the packages the keys name, also those that no import reaches yet."""

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_an_import_offers_the_packages_of_the_projects_keys(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            stamp = "v1.0.1%3f9a1c02b7e4d6a8%"
            files = {
                "app": "package app;\n\n@primitives$Unit main() { return @primitives$Unit(); }\n",
                "constants": "package constants;\n\ngravity @primitives$F64 = @primitives$F64(1.0);\n",
                "math": "package math;\n\n@primitives$I64 cosine() => @primitives$I64(1);\n@primitives$I64 _hidden() => cosine();\n",
                "secret": "package secret;\n",
            }
            flags = ["--root"]
            for name, text in files.items():
                (root / name).mkdir()
                (root / name / f"{name}.zn").write_text(text)
                flags += ["--package", f"{stamp if name in ('math', 'secret') else ''}{name}={root / name}"]
            flags += ["--import", "app:constants=constants", "--import", f"app:std.math={stamp}math"]
            flags += ["--import", f"{stamp}math:secret={stamp}secret"]
            app = root / "app" / "app.zn"
            client = Client()
            try:
                client.initialize(root, [{"label": "app", "flags": flags}])
                text = client.open(app)

                def complete(typed):
                    changed = text.replace("app;\n", f"app;\n\n{typed}\n", 1)
                    line, character = position_of(changed, "|")
                    client.change(app, changed.replace("|", ""), version=5)
                    return client.at("textDocument/completion", app, line, character)["items"]

                self.assertEqual(labels(complete("import |")), {"constants", "std.math"})
                self.assertEqual(labels(complete("import co|")), {"constants"})
                self.assertEqual(labels(complete("import std.|")), {"math"})
                # A dependency's package is found by its own name too.
                (found,) = complete("import ma|")
                self.assertEqual((found["label"], found["filterText"]), ("std.math", "math"))
                self.assertEqual(labels(complete("import std.math$|")), {"cosine"})
                self.assertEqual(labels(complete("import constants$gr|;")), {"gravity"})
            finally:
                client.close()


class SharedNameTest(unittest.TestCase):
    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_name_that_two_packages_share_is_not_offered(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            flags = ["--root"]
            for path, identity in (("app", "app"), ("one", "v1.0.1%3f9a1c02b7e4d6a8%math"), ("two", "v2.0.0%3f9a1c02b7e4d6a8%math")):
                (root / path).mkdir()
                (root / path / "main.zn").write_text(f"package {identity.split('%')[-1]};\n\n@primitives$Unit main() {{ return @primitives$Unit(); }}\n")
                flags += ["--package", f"{identity}={root / path}"]
            app = root / "app" / "main.zn"
            client = Client()
            try:
                client.initialize(root, [{"label": "app", "flags": flags}])
                text = client.open(app)
                for typed in ("import |", "import math$|"):
                    changed = text.replace("app;\n", f"app;\n\n{typed}\n", 1)
                    line, character = position_of(changed, "|")
                    client.change(app, changed.replace("|", ""), version=5)
                    self.assertEqual(client.at("textDocument/completion", app, line, character)["items"], [], typed)
            finally:
                client.close()


class Utf8Test(ServerTest):
    encodings = ("utf-8", "utf-16")

    def test_the_server_picks_utf8_and_counts_bytes(self):
        self.assertEqual(self.init["capabilities"]["positionEncoding"], "utf-8")
        line_text = self.text.split("\n")[position_of(self.text, "x Float = far.x")[0]]
        character = len(line_text[: line_text.index("far.x")].encode())
        line = position_of(self.text, "x Float = far.x")[0]
        result = self.client.at("textDocument/hover", self.main, line, character)
        self.assertIn("far geo$Point", result["contents"]["value"])


class Utf16Test(ServerTest):
    def test_a_position_after_a_non_ascii_character(self):
        self.assertIn("far geo$Point", HoverTest.hover(self, "far.x"))


class LooseFileTest(unittest.TestCase):
    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_file_in_no_build_gets_its_parse_error_and_symbols(self):
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "loose.zn"
            client = Client()
            try:
                client.initialize(pathlib.Path(d))
                client.open(path, "package loose;\n\nalias Unit = @primitives$Unit;\n\nUnit f( {\n")
                diagnostics = client.diagnostics(path)
                self.assertEqual(len(diagnostics), 1)
                client.change(path, "package loose;\n\nalias Unit = @primitives$Unit;\n")
                symbols = client.request("textDocument/documentSymbol", {"textDocument": {"uri": uri(path)}})
                self.assertEqual([s["name"] for s in symbols], ["loose", "Unit"])
                self.assertFalse(client.diagnostics(path))
            finally:
                client.close()

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_the_outline_reads_past_a_syntax_error(self):
        # The file has never parsed, so there is no earlier text to fall back
        # on: the outline is the declarations of the current text that parse.
        with tempfile.TemporaryDirectory() as d:
            path = pathlib.Path(d) / "loose.zn"
            client = Client()
            try:
                client.initialize(pathlib.Path(d))
                client.open(path, "package loose;\n\nalias Unit = ;\n\nalias Bool = @primitives$Bool;\n")
                self.assertEqual(len(client.diagnostics(path)), 1)
                symbols = client.request("textDocument/documentSymbol", {"textDocument": {"uri": uri(path)}})
                self.assertEqual([s["name"] for s in symbols], ["loose", "Bool"])
                # A `(` left open in a signature does not end recovery: the
                # declaration after its body is listed, and the error after
                # that is found.
                client.change(
                    path,
                    "package loose;\n\nalias Unit = @primitives$Unit;\n\nUnit broken( {}\n\n"
                    "Unit fine() { return Unit(); }\n\nUnit another() { x Unit = ; }\n",
                )
                self.assertEqual(len(client.diagnostics(path)), 2)
                symbols = client.request("textDocument/documentSymbol", {"textDocument": {"uri": uri(path)}})
                self.assertEqual([s["name"] for s in symbols], ["loose", "Unit", "fine"])
            finally:
                client.close()


class ParameterizedPackageTest(unittest.TestCase):
    """A parameterized package, whose files its instances share: navigation
    from an import reaches its package line, and a completion in its file
    reads the scope of the instance whose check reached it."""

    BOX = "package box[T Type];\n\nimport seed$sprout;\n\nalias Item = T;\n\nItem keep(x Item) => x;\n"
    SEED = "package seed;\n\n@primitives$I64 sprout() => @primitives$I64(1);\n"
    APP = (
        "package app;\n\nimport box[@primitives$I64] as b;\n\n"
        "alias Unit = @primitives$Unit;\n\nUnit main() { return Unit(); }\n"
    )

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_an_import_reaches_the_package_line_and_completion_reads_an_instance(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            files = {"lib/box/box.zn": self.BOX, "lib/seed/seed.zn": self.SEED, "bin/app/main.zn": self.APP}
            for name, text in files.items():
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_text(text)
            box, app = root / "lib" / "box" / "box.zn", root / "bin" / "app" / "main.zn"
            flags = ["--root", "--package", f"app={app.parent}", "--package", f"box={box.parent}"]
            flags += ["--package", f"seed={root / 'lib' / 'seed'}"]
            client = Client()
            try:
                client.initialize(root, [{"label": "bin/app/", "flags": flags}])
                client.open(app)
                self.assertFalse(client.diagnostics(app))
                line, character = position_of(self.APP, "box[")
                found = client.at("textDocument/definition", app, line, character)
                self.assertTrue(found and found[0]["uri"] == uri(box))
                self.assertEqual(found[0]["range"]["start"]["line"], 0)
                client.open(box)
                text = self.BOX.replace("=> x;", "=> |")
                line, character = position_of(text, "|")
                client.change(box, text.replace("|", ""), version=5)
                items = labels(client.at("textDocument/completion", box, line, character)["items"])
                self.assertTrue({"keep", "sprout"} <= items, items)
            finally:
                client.close()

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_package_that_no_import_instantiates_answers_too(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            box, seed = root / "lib" / "box" / "box.zn", root / "lib" / "seed" / "seed.zn"
            calling = self.BOX + "@primitives$I64 grown() => sprout();\n"
            for path, text in ((box, calling), (seed, self.SEED)):
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text)
            flags = ["--no-root", "--package", f"box={box.parent}", "--package", f"seed={seed.parent}"]
            client = Client()
            try:
                client.initialize(root, [{"label": "lib/box/", "flags": flags}])
                client.open(box)
                self.assertFalse(client.diagnostics(box))
                line, character = position_of(calling, "sprout()")
                found = client.at("textDocument/definition", box, line, character)
                self.assertTrue(found and found[0]["uri"] == uri(seed))
                text = calling.replace("=> x;", "=> |")
                line, character = position_of(text, "|")
                client.change(box, text.replace("|", ""), version=5)
                items = labels(client.at("textDocument/completion", box, line, character)["items"])
                self.assertTrue({"keep", "sprout", "grown", "x"} <= items, items)
            finally:
                client.close()

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_an_import_with_arguments_offers_the_members_of_its_instance(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            files = {"box": self.BOX, "seed": self.SEED + "type Grain = struct { n @primitives$I64; }\n", "app": self.APP}
            flags = ["--root"]
            for name in ("app", "box", "seed"):
                (root / name).mkdir()
                (root / name / f"{name}.zn").write_text(files[name])
                flags += ["--package", f"{name}={root / name}"]
            app = root / "app" / "app.zn"
            client = Client()
            try:
                client.initialize(root, [{"label": "app", "flags": flags}])
                client.open(app)

                def items(imports):
                    text = self.APP.replace("import box[@primitives$I64] as b;", imports)
                    line, character = position_of(text, "|")
                    client.change(app, text.replace("|", ""), version=5)
                    return {i["label"]: i for i in client.at("textDocument/completion", app, line, character)["items"]}

                found = items("import box[@primitives$F32]$|")
                self.assertIn("@primitives$F32 keep(@primitives$F32)", found["keep"]["detail"])
                # A qualifier inside the argument list names a member too.
                self.assertIn("Grain", items("import seed;\nimport box[seed$|] as b;"))
            finally:
                client.close()

    HELPERS = "package helpers[P Type];\n\nP tag(this T Type, p P) => p;\n"
    PAIRED = "package paired[U Type];\n\nimport helpers[U]$tag;\n\nU keep(x U) => x;\n"
    TWO = (
        "package app;\n\nimport paired[@primitives$I64] as a;\nimport paired[@primitives$F32] as b;\n\n"
        "alias Unit = @primitives$Unit;\n\nUnit main() { return Unit(); }\n"
    )

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_completion_in_a_shared_file_reads_the_probing_instance(self):
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            files = {"lib/paired/paired.zn": self.PAIRED, "lib/helpers/helpers.zn": self.HELPERS, "bin/app/main.zn": self.TWO}
            for name, text in files.items():
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_text(text)
            paired, app = root / "lib" / "paired" / "paired.zn", root / "bin" / "app" / "main.zn"
            flags = ["--root", "--package", f"app={app.parent}", "--package", f"paired={paired.parent}"]
            flags += ["--package", f"helpers={root / 'lib' / 'helpers'}"]
            client = Client()
            try:
                client.initialize(root, [{"label": "bin/app/", "flags": flags}])
                client.open(app)
                self.assertFalse(client.diagnostics(app))
                client.open(paired)
                text = self.PAIRED.replace("=> x;", "=> x:t|;")
                line, character = position_of(text, "|")
                client.change(paired, text.replace("|", ""), version=5)
                # The last instance checked probes, so its value is an F32;
                # the method comes from the copy of the file that holds that
                # instance's import, not the first instance's.
                items = client.at("textDocument/completion", paired, line, character)["items"]
                details = [i["detail"] for i in items if i["label"] == "tag"]
                self.assertEqual(details, ["@primitives$F32 tag(this T, @primitives$F32)"], items)
                text = self.PAIRED.replace("=> x;", "=> ke|;")
                line, character = position_of(text, "|")
                client.change(paired, text.replace("|", ""), version=6)
                items = client.at("textDocument/completion", paired, line, character)["items"]
                details = [i["detail"] for i in items if i["label"] == "keep"]
                self.assertEqual(details, ["@primitives$F32 keep(@primitives$F32)"], items)
            finally:
                client.close()

    # `rack` is a package of two files that names its parameters in every
    # position a parameter may stand in. Neither file writes `App` or `slots`
    # for anything else, so a rename has to change each occurrence.
    RACK = """package rack[App AppKind, slots @concepts$Int];

import shelf[App.Params, slots] as params;

alias Int = @primitives$I64;
alias String = @primitives$String;
alias Unit = @primitives$Unit;

kind AppKind = Type;
AppKind.name String;
alias AppKind.Params = Type;

alias Same = App;
alias Row = @primitives$Array[App, slots];
type Held = struct { app App; }
Held(app App) => init{ app; }

title String = App.name;
Int room() => Int(slots);
"""
    RACK_VERBS = """package rack[App AppKind, slots @concepts$Int];

import shelf[App, slots];

String name() => App.name;
App keep(app App) => app;
App.Params keepParams(value App.Params) => value;
App unwrap(this Held) => this.app;
Held both(x T Type, app App) => Held(app);
Unit unused(x T Type) { kept String = App.name; return Unit(); }
shelf[App, slots]$Shelf shelved(app App) => shelf[App, slots]$Shelf(app);
Int width(shelf shelf[App, slots]$Shelf) => shelf:shelf[App, slots]$width();
Unit work(app App) {
	again App(x App) => x;
	copy App = again(app);
	held Held = both(Int(slots), copy);
	return Unit();
}
"""
    SHELF = """package shelf[Item Type, count @concepts$Int];

type Shelf = struct { item Item; }
Shelf(item Item) => init{ item; }
@primitives$I64 width(this Shelf) => @primitives$I64(count);
kind Sized = Type;
"""
    SYNTHS = """package synths;

type Synth = struct { gain @primitives$I64; }
alias Synth.Params = @primitives$F32;
Synth.name @primitives$String("synth");

type Drum = struct { hits @primitives$I64; }
alias Drum.Params = @primitives$I64;
Drum.name @primitives$String("drum");
"""
    USES_ONE = """package app;

import synths$;
import rack[Synth, 4] as r;

alias Unit = @primitives$Unit;

Unit main() { r$name(); return Unit(); }
"""
    USES_TWO = USES_ONE.replace("as r;", "as r;\nimport rack[Drum, 8] as d;").replace("r$name();", "r$name(); d$name();")

    @contextlib.contextmanager
    def rack(self, app=None, library=True, **replaced):
        """A client over `rack`, checked as a library, in the program `app`,
        or in both, with the paths of its files and their texts."""
        with tempfile.TemporaryDirectory() as d:
            root = pathlib.Path(d).resolve()
            texts = {"rack/rack.zn": self.RACK, "rack/verbs.zn": self.RACK_VERBS, "shelf/shelf.zn": self.SHELF, "synths/synths.zn": self.SYNTHS}
            texts.update({"app/main.zn": app} if app else {})
            texts.update({f"rack/{name}.zn": text for name, text in replaced.items()})
            for name, text in texts.items():
                (root / name).parent.mkdir(parents=True, exist_ok=True)
                (root / name).write_text(text)
            given = lambda *names: [a for n in names for a in ("--package", f"{n}={root / n}")]
            builds = [{"label": "library", "flags": ["--no-root", *given("rack", "shelf")]}] if library else []
            if app:
                builds.append({"label": "app", "flags": ["--root", *given("app", "rack", "shelf", "synths")]})
            client = Client()
            try:
                client.initialize(root, builds)
                yield client, {root / n: t for n, t in texts.items()}, root / "rack" / "rack.zn", root / "rack" / "verbs.zn"
            finally:
                client.close()

    def check_parameters(self, client, texts, one, two):
        """Definition, references and rename of both parameters of `rack`,
        from a header and from a use in each file."""
        for path in texts:
            client.open(path)
        for path in texts:
            self.assertFalse(client.diagnostics(path), path)
        for name, new_name in (("App", "Program"), ("slots", "places")):
            word = re.compile(rf"\b{name}\b")
            written = {p: [position_of(texts[p], texts[p][m.start() :], 0) for m in word.finditer(texts[p])] for p in (one, two)}
            every = {(uri(p), *at) for p in (one, two) for at in written[p]}
            headers = {(uri(p), *written[p][0]) for p in (one, two)}
            places = lambda found: sorted((f["uri"], f["range"]["start"]["line"], f["range"]["start"]["character"]) for f in found)
            for path in (one, two):
                for at in written[path]:
                    with self.subTest(name=name, path=path.name, at=at):
                        self.assertEqual(places(client.at("textDocument/definition", path, *at)), sorted(headers))
                at = written[path][1]
                found = client.at("textDocument/references", path, *at, context={"includeDeclaration": True})
                self.assertEqual(places(found), sorted(every))
                found = client.at("textDocument/references", path, *at, context={"includeDeclaration": False})
                self.assertEqual(places(found), sorted(every - headers))
                changes = client.at("textDocument/rename", path, *at, newName=new_name)["changes"]
                self.assertEqual({k: apply_edits(texts[p], changes[k]) for p in (one, two) for k in [uri(p)]},
                                 {uri(p): word.sub(new_name, texts[p]) for p in (one, two)})
                self.assertEqual(set(changes), {uri(one), uri(two)})

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_the_parameters_of_a_package_without_an_instance(self):
        with self.rack() as rack:
            self.check_parameters(*rack)

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_the_parameters_of_a_package_with_one_instance(self):
        # Without a library build, only the instance's build records the uses.
        for library in (False, True):
            with self.subTest(library=library), self.rack(self.USES_ONE, library) as rack:
                self.check_parameters(*rack)

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_the_parameters_of_a_package_with_two_instances(self):
        for library in (False, True):
            with self.subTest(library=library), self.rack(self.USES_TWO, library) as rack:
                self.check_parameters(*rack)

    def check_type_name(self, client, texts, name, new_name, keyword="kind"):
        """Diagnostics, definition, references and rename of the kind or type
        `name`, from each place that writes it."""
        for path in texts:
            client.open(path)
        for path in texts:
            self.assertFalse(client.diagnostics(path), path)
        word = re.compile(rf"\b{name}\b")
        written = {p: [position_of(t, t[m.start() :], 0) for m in word.finditer(t)] for p, t in texts.items()}
        every = sorted((uri(p), *at) for p in texts for at in written[p])
        [declared] = [(uri(p), *position_of(t, f"{keyword} {name}", offset=len(keyword) + 1)) for p, t in texts.items() if f"{keyword} {name}" in t]
        places = lambda found: sorted((f["uri"], f["range"]["start"]["line"], f["range"]["start"]["character"]) for f in found)
        for path in texts:
            for at in written[path]:
                with self.subTest(path=path.name, at=at):
                    self.assertEqual(places(client.at("textDocument/definition", path, *at)), [declared])
                    found = client.at("textDocument/references", path, *at, context={"includeDeclaration": True})
                    self.assertEqual(places(found), every)
                    changes = client.at("textDocument/rename", path, *at, newName=new_name)["changes"]
                    edited = {p: apply_edits(t, changes.get(uri(p), [])) for p, t in texts.items()}
                    self.assertEqual(edited, {p: word.sub(new_name, t) for p, t in texts.items()})

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_the_kind_of_a_parameter_is_used_in_every_header(self):
        for app in (None, self.USES_ONE, self.USES_TWO):
            for library in (True, False) if app else (True,):
                with self.subTest(app=app, library=library), self.rack(app, library) as (client, texts, _, _):
                    self.check_type_name(client, texts, "AppKind", "ProgramKind")

    # Every declaration form that writes a kind of its package, or a type,
    # before a `.` or where a type stands.
    MEMBERS = """package rack[App Shape, slots @concepts$Int];

alias Int = @primitives$I64;

kind Shape = Type;
Shape.label @primitives$String;
Shape.twin Shape;
alias Shape.Unit = Type;
Int area(this Shape);
Shape(n Int);
Shape Shape.make(n Int);
Shape +(a Shape, b Shape);
T same(x T Shape) => x;

type Box = struct { n Int; }
Box(n Int) => init{ n; }
Box.label @primitives$String("box");
Box.twin Box(@primitives$I64(1));
alias Box.Unit = Int;
Int area(this Box) => this.n;
Box Box.make(n Int) => Box(n);
Box +(a Box, b Box) => a;
Box again(b Box) => same(b);
"""

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_member_or_requirement_uses_its_type_or_kind(self):
        plain = self.MEMBERS.replace("[App Shape, slots @concepts$Int]", "")
        verbs = "package rack;\n\nBox made() => Box.make(Box.twin.n);\n"
        header = self.MEMBERS.split("\n")[0]
        for one, two in ((plain, verbs), (self.MEMBERS, verbs.replace("package rack;", header))):
            for name, keyword in (("Shape", "kind"), ("Box", "type")):
                with self.subTest(header=two.split("\n")[0], name=name), self.rack(rack=one, verbs=two) as (client, texts, _, _):
                    self.check_type_name(client, texts, name, "Renamed", keyword)

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_member_in_an_instance_uses_its_type(self):
        header = self.MEMBERS.split("\n")[0]
        verbs = header + "\n\nBox made() => Box.make(Box.twin.n);\n"
        app = (
            "package app;\n\nimport rack[Dot, 4] as r;\n\nalias Int = @primitives$I64;\n\n"
            "type Dot = struct { n Int; }\nDot(n Int) => init{ n; }\nDot.label @primitives$String(\"dot\");\n"
            "Dot.twin Dot(@primitives$I64(1));\nalias Dot.Unit = Int;\nInt area(this Dot) => this.n;\n"
            "Dot Dot.make(n Int) => Dot(n);\nDot +(a Dot, b Dot) => a;\n\n"
            "@primitives$Unit main() { r$made(); return @primitives$Unit(); }\n"
        )
        for library in (True, False):
            for name, keyword in (("Shape", "kind"), ("Box", "type"), ("Dot", "type")):
                with self.subTest(library=library, name=name), self.rack(app, library, rack=self.MEMBERS, verbs=verbs) as (client, texts, _, _):
                    self.check_type_name(client, texts, name, "Renamed", keyword)

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_header_repeats_a_kind_that_its_file_does_not_import(self):
        # Headers are compared by text, so the second file needs
        # no import of `Sized`, and a rename still has to keep them equal.
        header = "package rack[App Sized, slots @concepts$Int];\n\n"
        one = header + "import shelf[App, slots]$Sized;\n\nApp keep(app App) => app;\n"
        two = header + "App again(app App) => app;\n"
        with self.rack(rack=one, verbs=two) as (client, texts, _, _):
            self.check_type_name(client, texts, "Sized", "Measured")

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_an_unknown_kind_is_reported_in_the_first_header_alone(self):
        one, two = (t.replace("[App AppKind,", "[App Missing,") for t in (self.RACK, self.RACK_VERBS))
        with self.rack(rack=one, verbs=two) as (client, _, first, second):
            client.open(first)
            client.open(second)
            unknown = lambda path: [d for d in client.diagnostics(path) or [] if "Missing" in d["message"]]
            self.assertEqual(len(unknown(first)), 1)
            self.assertEqual(unknown(second), [])

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_rename_of_a_type_that_a_header_misuses_edits_every_header(self):
        # `Box` is a type, not a kind, so the checker reports the first
        # header. Each header still names `Box`, and a rename keeps them equal.
        header = "package rack[App Box, slots @concepts$Int];\n\n"
        one = header + "type Box = struct { n @primitives$I64; }\n"
        two = header + "Box same(b Box) => b;\n"
        with self.rack(rack=one, verbs=two) as (client, texts, first, second):
            client.open(first)
            client.open(second)
            self.assertEqual(len(client.diagnostics(first)), 1)
            self.assertFalse(client.diagnostics(second))
            changes = client.at("textDocument/rename", second, *position_of(two, "Box"), newName="Crate")["changes"]
            for path in (first, second):
                self.assertEqual(apply_edits(texts[path], changes[uri(path)]), re.sub(r"\bBox\b", "Crate", texts[path]))

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_parameter_of_a_package_with_a_problem_is_not_renamed(self):
        # The checker reports the unknown package `nope`, and may record no
        # use of `App` in that call.
        broken = self.RACK_VERBS + "Int wrong() => nope[App]$gone(App.name);\n"
        for app in (None, self.USES_ONE):
            with self.subTest(app=app), self.rack(app, app is None, verbs=broken) as (client, texts, one, _):
                client.open(one)
                with self.assertRaisesRegex(ResponseError, "have problems"):
                    client.at("textDocument/rename", one, *position_of(texts[one], "App"), newName="Program")

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_problem_in_a_generic_verb_that_its_caller_shows_counts(self):
        # The instance of `wrong` reports the unknown package at the call in
        # `app`, and the package's own files show no problem.
        broken = self.RACK_VERBS + "Unit wrong(x T Type) { nope[App]$gone(App.name); return Unit(); }\n"
        app = self.USES_ONE.replace("r$name()", "r$wrong(@primitives$I64(1))")
        with self.rack(app, library=False, verbs=broken) as (client, texts, one, two):
            client.open(one)
            client.open(two)
            self.assertFalse(client.diagnostics(one) or client.diagnostics(two))
            with self.assertRaisesRegex(ResponseError, "have problems"):
                client.at("textDocument/rename", one, *position_of(texts[one], "App"), newName="Program")

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_parameter_is_not_renamed_while_a_file_of_its_package_does_not_parse(self):
        # The build reads the file's last text that parsed, which lacks the
        # `App` just typed.
        with self.rack(self.USES_ONE) as (client, texts, one, two):
            client.open(one)
            client.open(two)
            client.change(two, texts[two] + "App typed(app App) => \n")
            with self.assertRaisesRegex(ResponseError, "does not parse"):
                client.at("textDocument/rename", one, *position_of(texts[one], "App"), newName="Program")
            client.change(two, texts[two], version=3)
            client.at("textDocument/rename", one, *position_of(texts[one], "App"), newName="Program")

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_a_rename_edits_a_file_created_since_the_last_check(self):
        # The client offers no file watching, so nothing reports the file. The
        # one build is checked before the file exists.
        with self.rack() as (client, texts, one, _):
            client.open(one)
            self.assertFalse(client.diagnostics(one))
            added = one.parent / "added.zn"
            text = "package rack[App AppKind, slots @concepts$Int];\n\nApp added(app App) => app;\n"
            added.write_text(text)
            changes = client.at("textDocument/rename", one, *position_of(texts[one], "App"), newName="Program")["changes"]
            self.assertEqual(apply_edits(text, changes[uri(added)]), re.sub(r"\bApp\b", "Program", text))

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_an_alias_that_reuses_a_parameters_name_keeps_its_own(self):
        # The checker reports the reuse. The alias's body still names the
        # alias's own parameter, also where an import reads through the alias.
        verbs = self.RACK_VERBS.replace("import shelf[App, slots];\n", "import shelf[App, slots];\nimport shelf[Same2[App], 3] as odd;\n")
        verbs += "alias Same2[App Type] = App;\n"
        with self.rack(verbs=verbs) as (client, texts, one, two):
            client.open(two)
            context = {"includeDeclaration": True}
            found = client.at("textDocument/references", two, *position_of(verbs, "App"), context=context)
            alias = verbs[: verbs.index("alias Same2")].count("\n")
            self.assertNotIn((uri(two), alias), [(f["uri"], f["range"]["start"]["line"]) for f in found])

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_an_argument_of_an_instances_full_name_is_a_use(self):
        app = self.USES_ONE.replace("as r;", ";").replace("[Synth, 4] ;", "[Synth, 4];").replace("r$name()", "rack[Synth, 4]$name()")
        with self.rack(app) as (client, texts, one, _):
            synths = one.parent.parent / "synths" / "synths.zn"
            main = one.parent.parent / "app" / "main.zn"
            client.open(main)
            self.assertFalse(client.diagnostics(main))
            at = position_of(app, "Synth", 1)
            found = client.at("textDocument/definition", main, *at)
            self.assertEqual([f["uri"] for f in found], [uri(synths)])
            changes = client.at("textDocument/rename", main, *at, newName="Organ")["changes"]
            self.assertEqual(apply_edits(app, changes[uri(main)]), re.sub(r"\bSynth\b", "Organ", app))


class SymlinkTest(unittest.TestCase):
    """A project the editor opens through a symbolic link, as on macOS, where
    the temporary directory `/var` links to `/private/var`."""

    @unittest.skipUnless(ZANEC.exists(), "zanec is not built; run dune build")
    def test_the_server_names_files_as_the_editor_named_them(self):
        with tempfile.TemporaryDirectory() as d:
            real = pathlib.Path(d) / "real"
            shutil.copytree(FIXTURE, real)
            root = pathlib.Path(d) / "link"
            root.symlink_to(real, target_is_directory=True)
            main = root / "bin" / "app" / "main.zn"
            client = Client()
            try:
                client.initialize(root, builds(root))
                text = client.open(main)
                line, character = position_of(text, "Point =")
                found = client.at("textDocument/definition", main, line, character)
                self.assertTrue(found)
                self.assertTrue(all(l["uri"].startswith(uri(root) + "/") for l in found), found)
                client.change(main, text + "\nbroken\n")
                self.assertTrue(client.diagnostics(main))
            finally:
                client.close()


if __name__ == "__main__":
    unittest.main()
