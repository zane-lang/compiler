"""What a tier-0 build keeps for the next one (docs/design/lowering.md §7;
docs/design/tiers.md tier-T13 to tier-T16): the parts of
its object code, the C it read, and the list of files it was made from.

Each test builds programs in a directory of its own, with a cache directory of
its own. `just test-compiler` runs these.
"""

from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time
import unittest

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ZANEC = ROOT / "_build" / "default" / "bin" / "zanec" / "zanec.exe"

MAIN = """package app;

alias I32 = @primitives$I32;
alias Unit = @primitives$Unit;

I32 show(extra I32) foreign "show";

Unit main() {
	shown I32 = show(I32(0));
	return Unit();
}
"""
SOURCE = """#include "api.h"
#include <stdio.h>
int32_t show(int32_t extra) { printf("%d\\n", NUMBER + extra); return 0; }
"""


def header(number):
    return f"#include <stdint.h>\n#define NUMBER {number}\nint32_t show(int32_t extra);\n"


class Kept(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp(prefix="zane-kept-"))
        self.env = dict(os.environ, ZANE_CACHE_DIR=str(self.dir / "cache"))
        self.env.pop("ZANE_TIER_UP", None)

    def tearDown(self):
        shutil.rmtree(self.dir, ignore_errors=True)

    def package(self, where, files):
        """Writes *files* of the package `app` in *where*, old enough that a
        build keeps its results."""
        app = self.dir / where / "app"
        for name, text in files.items():
            (app / name).parent.mkdir(parents=True, exist_ok=True)
            (app / name).write_text(text)
        time.sleep(0.1)
        return app

    def zanec(self, *args, cwd=None, **options):
        return subprocess.run([str(ZANEC), *map(str, args)], env=self.env, cwd=cwd,
                              capture_output=True, text=True, encoding="utf-8", **options)

    def printed(self, app, package=None, cwd=None):
        """What the tier-0 build of *app* prints, checked for errors."""
        exe = self.dir / ("out.exe" if sys.platform == "win32" else "out")
        built = self.zanec("--build", exe, "--tiered", "--package", package or app, cwd=cwd)
        self.assertEqual(built.returncode, 0, built.stderr)
        return subprocess.run([str(exe)], env=self.env, capture_output=True, text=True, encoding="utf-8",
                              check=True).stdout

    def test_each_package_reads_its_own_headers(self):
        """The same sources by the same relative path, beside other headers."""
        apps = [self.package(str(n), {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(n)}) for n in (3, 4)]
        for _ in range(2):
            for number, app in zip((3, 4), apps):
                self.assertEqual(self.printed(app, "app", app.parent), f"{number}\n")

    def test_an_edited_header_is_read_again(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        self.assertEqual(self.printed(app), "3\n")
        self.package("p", {"api.h": header(4)})
        self.assertEqual(self.printed(app), "4\n")

    @unittest.skipIf(sys.platform == "win32", "Windows records no change time")
    def test_an_edit_that_keeps_the_size_and_time_is_seen(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        self.assertEqual(self.printed(app), "3\n")
        was = (app / "api.h").stat()
        self.package("p", {"api.h": header(4)})
        os.utime(app / "api.h", ns=(was.st_atime_ns, was.st_mtime_ns))
        self.assertEqual(self.printed(app), "4\n")

    def test_a_header_added_earlier_on_the_search_path_is_read(self):
        coda = "c [\n\tsetting  value   target\n\tinclude  first   *\n\tinclude  second  *\n]\n"
        source = SOURCE.replace('"api.h"', "<api.h>")
        app = self.package("p", {"main.zn": MAIN, "api.c": source, "package.coda": coda, "show.h": "int show(int extra);\n", "second/api.h": header(3),
                                 "first/other.h": ""})
        self.assertEqual(self.printed(app), "3\n")
        self.package("p", {"first/api.h": header(4)})
        self.assertEqual(self.printed(app), "4\n")

    def test_a_header_a_source_tests_for_is_found_once_added(self):
        for number, test in enumerate(('("extra.h")', '/* a */ /**/ ("extra.h")', '( /* a */ "extra.h")', '\\\n("extra.h")')):
            source = f'#if __has_include{test}\n#include "extra.h"\n#endif\n' + SOURCE.replace("NUMBER", "NUMBER + EXTRA") \
                .replace("#include <stdio.h>", "#include <stdio.h>\n#ifndef EXTRA\n#define EXTRA 0\n#endif")
            app = self.package(str(number), {"main.zn": MAIN, "api.c": source, "api.h": header(3)})
            self.assertEqual(self.printed(app), "3\n", test)
            self.package(str(number), {"extra.h": "#define EXTRA 4\n"})
            self.assertEqual(self.printed(app), "7\n", test)

    def test_a_header_named_by_a_macro_in_a_test_is_found_once_added(self):
        """No path can be read from such a test, so the C is read each time."""
        source = '#define WANTED "extra.h"\n#if __has_include(WANTED)\n#include WANTED\n#else\n#define EXTRA 0\n#endif\n' \
            + SOURCE.replace("NUMBER", "NUMBER + EXTRA")
        app = self.package("p", {"main.zn": MAIN, "api.c": source, "api.h": header(3)})
        self.assertEqual(self.printed(app), "3\n")
        self.package("p", {"extra.h": "#define EXTRA 4\n"})
        self.assertEqual(self.printed(app), "7\n")

    def test_a_test_by_another_name_finds_a_header_once_added(self):
        source = '#define HAS __has_include\n#ifdef __has_include\n#if HAS("extra.h")\n#include "extra.h"\n#endif\n#endif\n' \
            "#ifndef EXTRA\n#define EXTRA 0\n#endif\n" + SOURCE.replace("NUMBER", "NUMBER + EXTRA")
        app = self.package("p", {"main.zn": MAIN, "api.c": source, "api.h": header(3)})
        self.assertEqual(self.printed(app), "3\n")
        self.package("p", {"extra.h": "#define EXTRA 4\n"})
        self.assertEqual(self.printed(app), "7\n")

    def test_a_source_that_holds_the_time_is_compiled_each_time(self):
        source = SOURCE.replace("NUMBER + extra", "NUMBER + extra); puts(__TIME__")
        app = self.package("p", {"main.zn": MAIN, "api.c": source, "api.h": header(3)})
        was = self.printed(app)
        time.sleep(1.1)
        self.assertNotEqual(self.printed(app), was)

    @unittest.skipIf(sys.platform == "win32", "Windows lets few users make a symbolic link")
    def test_a_link_to_another_header_is_followed(self):
        coda = "c [\n\tsetting  value  target\n\tinclude  inc    *\n]\n"
        source = SOURCE.replace('"api.h"', "<api.h>")
        app = self.package("p", {"main.zn": MAIN, "api.c": source, "package.coda": coda, "show.h": "int show(int extra);\n",
                                 "one/api.h": header(3), "two/api.h": header(4), "three/api.h": header(5), "inc/other.h": ""})
        (app / "inc" / "api.h").symlink_to("../one/api.h")
        time.sleep(0.1)
        self.assertEqual(self.printed(app), "3\n")
        (app / "inc" / "api.h").unlink()
        (app / "inc" / "api.h").symlink_to("../two/api.h")
        time.sleep(0.1)
        self.assertEqual(self.printed(app), "4\n")
        shutil.rmtree(app / "inc")
        (app / "inc").symlink_to("three")
        time.sleep(0.1)
        self.assertEqual(self.printed(app), "5\n")

    def test_a_damaged_value_is_made_again(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        self.assertEqual(self.printed(app), "3\n")
        values = [f for f in (self.dir / "cache" / "values").rglob("*") if f.is_file()]
        self.assertEqual({f.parent.name for f in values}, {"parsed", "source", "package", "glue"})
        for f in values:
            f.write_bytes(f.read_bytes()[:-20] + b"\0" * 20)
        self.assertEqual(self.printed(app), "3\n")

    @unittest.skipUnless(sys.platform == "linux", "only an ELF object is emitted in parts")
    def test_an_edit_emits_only_the_parts_it_changed(self):
        verbs = "".join(f"I32 v{n}(a I32) {{\n\treturn show(I32({n}));\n}}\n\n" for n in range(40))
        calls = "".join(f"\tr{n} I32 = v{n}(I32(0));\n" for n in range(40))
        main = MAIN.replace("Unit main() {\n", f"{verbs}Unit main() {{\n{calls}")
        app = self.package("p", {"main.zn": main, "api.c": SOURCE, "api.h": header(0)})
        expected = [str(n) for n in range(40)] + ["0"]
        self.assertEqual(self.printed(app).split(), expected)
        parts = self.dir / "cache" / "parts"
        before = set(os.listdir(parts))
        self.package("p", {"main.zn": main.replace("I32(7))", "I32(70))")})
        self.assertEqual(self.printed(app).split(), ["70" if n == "7" else n for n in expected])
        added = len(set(os.listdir(parts)) - before)
        self.assertTrue(0 < added < len(before) / 2, f"{added} parts were added to {len(before)}")

    def test_a_build_lists_its_files_and_reads_its_objects_late(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        after, inputs, exe = self.dir / "after", self.dir / "inputs", self.dir / "out.exe"
        built = self.zanec("--build", exe, "--tiered", "--package", app, "--link-after", after, "--inputs", inputs, input="")
        self.assertEqual(built.returncode, 0, built.stderr)
        self.assertEqual(after.read_text(), "zanec write-backs 1\n")
        self.assertEqual(Path(f"{after}.reached").read_text(), "app\n")
        listed = {Path(line).name for line in inputs.read_text().splitlines()}
        self.assertLessEqual({"main.zn", "api.c", "api.h"}, listed)

    def test_a_list_of_files_is_removed_when_a_later_build_has_none(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        after, inputs, exe = self.dir / "after", self.dir / "inputs", self.dir / "out.exe"
        build = ("--build", exe, "--tiered", "--package", app, "--link-after", after, "--inputs", inputs)
        self.assertEqual(self.zanec(*build, input="").returncode, 0)
        self.assertTrue(inputs.exists())
        self.package("p", {"api.c": '#define WANTED "x.h"\n#if __has_include(WANTED)\n#endif\n' + SOURCE})
        self.assertEqual(self.zanec(*build, input="").returncode, 0)
        self.assertFalse(inputs.exists())

    @unittest.skipIf(sys.platform == "win32", "Windows allows no such name")
    def test_a_path_that_holds_a_quote_stops_no_build(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        self.env["ZANE_CACHE_DIR"] = str(self.dir / 'a "quoted" cache')
        self.assertEqual(self.printed(app), "3\n")

    def test_a_cache_that_cannot_be_written_stops_no_build(self):
        """The runtime comes from another cache, since only a release bundles it."""
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        self.assertEqual(self.printed(app), "3\n")
        for name in ("parts", "values"):
            # Only a build for Linux emits parts.
            shutil.rmtree(self.dir / "cache" / name, ignore_errors=True)
            (self.dir / "cache" / name).write_text("a file, not a directory")
        self.assertEqual(self.printed(app), "3\n")

    def test_the_flags_of_a_late_link_belong_to_tier_0(self):
        app = self.package("p", {"main.zn": MAIN, "api.c": SOURCE, "api.h": header(3)})
        for args in (["--build", "x", "--link-after", "f"], ["--build", "x", "--tiered", "--inputs", "f"],
                     ["--build", "x", "--tiered", "--link-after", "f", "--link", "a.o"]):
            self.assertEqual(self.zanec(*args, "--package", app).returncode, 2, args)

    def test_a_problem_found_beside_lowering_is_reported_as_check_reports_it(self):
        """Each package of the semantics fixtures that `--check` refuses."""
        fixtures = ROOT / "tests" / "semantics" / "fixtures"

        def reports(package):
            check = self.zanec("--check", "--package", package)
            if check.returncode != 1:
                return None
            build = self.zanec("--build", self.dir / f"refused-{abs(hash(package))}", "--tiered", "--package", package)
            return package, (1, check.stderr), (build.returncode, build.stderr)

        with ThreadPoolExecutor(os.cpu_count()) as pool:
            compared = [r for r in pool.map(reports, sorted({f.parent for f in fixtures.rglob("*.zn")})) if r]
        for package, expected, reported in compared:
            self.assertEqual(reported, expected, package)
        self.assertGreater(len(compared), 10)

    def test_a_problem_found_after_the_split_is_reported_with_the_rest(self):
        """The `comptime` local is found by this process while the literal out
        of range is found by another."""
        body = "I32 same(n I32) => n;\n\nI32 both(n I32) {\n\tlarge I32 = I32(3000000000);\n\treturn comptime same(n);\n}\n\n"
        app = self.package("p", {"main.zn": MAIN.replace("Unit main", body + "Unit main"), "api.c": SOURCE, "api.h": header(3)})
        checked = self.zanec("--check", "--package", app)
        self.assertEqual((checked.returncode, checked.stderr.count("Error:")), (1, 2), checked.stderr)
        built = self.zanec("--build", self.dir / "refused", "--tiered", "--package", app)
        self.assertEqual((built.returncode, built.stderr), (1, checked.stderr))


if __name__ == "__main__":
    unittest.main()
