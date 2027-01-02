"""Cross-package folding, inlining and separate-object ABI regressions."""

from pathlib import Path
import hashlib
import os
import re
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())
FIXTURES = Path(__file__).resolve().parent / "fixtures"
STAMP = "v1.0%0123456789abcdef%"


# A first build in a fresh environment compiles its runtime, and on Windows
# Zig's C library, before it links: 45 seconds a build on a GitHub Windows
# runner, and longer while other tests wait on the same files. The limit
# stops a build that hangs, not a slow one.
BUILD_TIMEOUT = 300

# Calls the function of one I64 that a dynamic library offers, in a process
# of its own, since Windows cannot delete a library that is loaded.
LOAD = """import ctypes, sys
f = getattr(ctypes.CDLL(sys.argv[1]), sys.argv[2])
f.argtypes, f.restype = [ctypes.c_int64], ctypes.c_int64
print(f(int(sys.argv[3])))
"""


def run(*args):
    try:
        result = subprocess.run([str(a) for a in args], capture_output=True, text=True, timeout=BUILD_TIMEOUT)
    except subprocess.TimeoutExpired as stopped:
        raise AssertionError(f"{args} ran past {BUILD_TIMEOUT} seconds\n{stopped.stdout or ''}{stopped.stderr or ''}") from stopped
    if result.returncode:
        raise AssertionError(f"{args}\n{result.stdout}{result.stderr}")
    return result.stdout


def run_program(exe, *args):
    """What a program wrote, run with its drains checked and unchecked
    (`ZANE_CHECK` 1 and 0), as every program in this directory is run. The
    two runs must print the same output, and a failure names the mode it came from."""
    outputs = {}
    for check in ("1", "0"):
        command = [str(exe), *map(str, args)]
        result = subprocess.run(command, capture_output=True, text=True, timeout=60,
                                env={**os.environ, "ZANE_CHECK": check})
        if result.returncode:
            raise AssertionError(f"ZANE_CHECK={check} {command}\n{result.stdout}{result.stderr}")
        outputs[check] = result.stdout
    if outputs["1"] != outputs["0"]:
        raise AssertionError(f"{exe}: checked and unchecked runs differ\n"
                             f"ZANE_CHECK=1:\n{outputs['1']}ZANE_CHECK=0:\n{outputs['0']}")
    return outputs["1"]


class OptimizationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        cls.out = Path(cls.temp.name)
        cls.math = FIXTURES / "optimization/math"
        cls.app = FIXTURES / "optimization/app"
        # Deliberately link an unoptimized dependency into optimized callers.
        cls.obj = cls.out / "math.o"
        run(ZANEC, "--no-root", "--object", cls.obj,
            "--package", f"{STAMP}math={cls.math}")

    @classmethod
    def tearDownClass(cls):
        cls.temp.cleanup()

    def flags(self):
        return ["--package", f"app={self.app}", "--package", f"{STAMP}math={self.math}"]

    def test_folding_and_inlining(self):
        plain = run(ZANEC, "--cgt", *self.flags())
        folded = run(ZANEC, "--cgt", "--optimize", *self.flags())
        # Both builds take in the bodies; only the optimized build folds them.
        self.assertIn("linkage: available", plain)
        self.assertIn("linkage: available", folded)
        # Lowering writes a dependency's expression verbs out where they are
        # called, a generic one's instance included (lowering.md low-L11), and
        # calls the rest.
        calls = plain.split("symbol: app$main()", 1)[1].split("symbol:", 1)[0]
        self.assertNotRegex(calls, r'fn: .*math\$(?:add|_add|shifted|squared|kept)')
        self.assertRegex(calls, r'fn: .*math\$fib\(')
        # Only main is inspected: dependency bodies retain their runtime loop.
        main = folded.split("symbol: app$main()", 1)[1].split("symbol:", 1)[0]
        self.assertNotIn("repeat", main)
        self.assertIn("100", main)
        before = run(ZANEC, "--ll", *self.flags())
        after = run(ZANEC, "--ll", "--optimize", *self.flags())
        # An unoptimized build inlines the wrappers too (optimization.md opt-O12),
        # and never a function that calls itself.
        self.assertNotRegex(before, r'call .*math\$(?:add|_add|squared|kept<)')
        self.assertRegex(before, r'call .*math\$fib\(')
        self.assertNotRegex(after, r'call .*math\$(?:add|_add|squared)\(')
        # Recursive calls that LLVM leaves behind still target the library.
        self.assertRegex(after, r'(?:call|declare).*math\$fib\(')
        obj = self.out / "caller.o"
        run(ZANEC, "--object", obj, "--optimize", *self.flags())
        definitions = run("llvm-nm", "--defined-only", obj)
        # LLVM can inline app$main into the externally visible entry point.
        # A host object's names may carry Mach-O's `_`.
        self.assertRegex(definitions, r'(?m) [TW] _?zane_main$')
        self.assertNotRegex(definitions, r' [TW] _?.*math\$(?:add|_add|down|fib|bump|divide)\(')
        self.assertRegex(run("llvm-nm", obj),
                         rf' U _?.*{re.escape(STAMP)}math\$fib\(')

    def test_a_folded_list_of_one_element_is_made_by_a_loop(self):
        # `flags(Int(256))` folds to 256 falses: they are pushed by a loop,
        # one push inside it, while the 4 of `flags(Int(4))`, the 32
        # mixed elements of `counting(Int(32))` and `zeros()` are pushed one by one
        # (lib/optimize/materialize.ml, `looped_from`). Written out push by
        # push, a function making six such lists, as core's regex `finish`
        # does, was 259,000 lines of IR that LLVM took 48 s to optimize.
        fixture = ["--package", f"filled={FIXTURES / 'optimization/filled'}"]
        folded = run(ZANEC, "--cgt", "--optimize", *fixture)
        main = folded.split("symbol: filled$main()", 1)[1].split("symbol:", 1)[0]
        # 16 zeros, the last `-0.0`, compare equal but are two values, so
        # they are pushed one by one too, each with its sign.
        self.assertEqual(main.count("> push:"), 1 + 4 + 32 + 16)
        self.assertRegex(main, r"repeat:\n.*count: 256 : i64")
        exe = self.out / "filled"
        for optimize in [[], ["--optimize"]]:
            run(ZANEC, "--build", exe, *optimize, *fixture)
            self.assertEqual(run_program(exe, 7), "256\n1\n1\n6\n-inf\n", optimize)

    def test_worker_step_inlines_into_a_plain_loop(self):
        # A step lambda written where a worker runs, through a method for
        # every type in another package (control-flow.md §3.7): an
        # optimized build makes one loop of it, with no call through the
        # function value and no call to the lifted lambda.
        workers = FIXTURES / "workers"
        flags = ["--package", f"app={workers / 'app'}", "--package", f"engine={workers / 'engine'}"]
        ir = run(ZANEC, "--ll", "--optimize", *flags)
        main = ir.split("define void @zane_main()", 1)[1].split("\ndefine ", 1)[0]
        self.assertNotRegex(ir, r'call [^\n]*lambda')
        self.assertNotRegex(main, r'call [^\n@]*%[\w.]+\(')
        self.assertRegex(main, r'mul i64 (%\w+), \1')
        for optimize in ([], ["--optimize"]):
            exe = self.out / f"workers{len(optimize)}"
            run(ZANEC, "--build", exe, *optimize, *flags)
            # The sum of the squares of 1 to 10.
            self.assertEqual(run_program(exe, 10), "385")

    def test_unoptimized_inlining_stays_bounded(self):
        # Each level calls the level below twice: writing out or inlining every
        # level would make 2^24 copies, so the upper levels stay calls.
        flags = ["--package", FIXTURES / "doubling"]
        self.assertRegex(run(ZANEC, "--ll", *flags), r'call .*doubling\$level23\(')
        exe = self.out / "doubling"
        run(ZANEC, "--build", exe, *flags)
        self.assertEqual(run_program(exe), "16777216\n")

    def test_cross_target_objects(self):
        for target in ["x86_64-pc-windows-msvc", "aarch64-apple-macosx11.0.0"]:
            obj = self.out / f"{target}.o"
            run(ZANEC, "--object", obj, "--optimize", "--target", target, *self.flags())
            definitions = run("llvm-nm", "--defined-only", obj)
            self.assertRegex(definitions, r'(?m) [TW] _?zane_main$')
            self.assertNotRegex(definitions, r' [TW] _?.*math\$(?:add|_add|fib|bump)\(')
            self.assertRegex(run("llvm-nm", obj),
                             rf' U _?.*{re.escape(STAMP)}math\$fib\(')

    def test_runtime_results(self):
        expected = "library\n42\n100\n9\n10\n49\n7\n8\n99\n4\n36\n16\n21\n"
        for optimize in [False, True]:
            exe = self.out / f"app-{optimize}"
            run(ZANEC, "--build", exe, "--link", self.obj,
                *(["--optimize"] if optimize else []), *self.flags())
            self.assertEqual(run_program(exe, "7"), expected)

    def test_existing_library_features(self):
        obj = self.out / "geometry.o"
        run(ZANEC, "--no-root", "--object", obj,
            "--stamp", f"geometry={STAMP}", "--package", FIXTURES / "geometry")
        exe = self.out / "survey"
        run(ZANEC, "--build", exe, "--optimize", "--link", obj,
            "--stamp", f"geometry={STAMP}", "--package", FIXTURES / "survey",
            "--package", FIXTURES / "geometry")
        self.assertEqual(run_program(exe), (FIXTURES.parent / "golden/survey.out").read_text())

    def test_an_instance_of_a_library_built_before_it(self):
        # The library's object holds its C but no glue for an instance that
        # only the program makes; the program's build writes that glue.
        scaled = "v1.0%0123456789abcdef%scaled"
        obj = self.out / "scaled.o"
        run(ZANEC, "--no-root", "--object", obj, "--package", f"{scaled}={FIXTURES / 'scaled'}")
        for optimize in [False, True]:
            exe = self.out / f"scaleduser-{optimize}"
            run(ZANEC, "--build", exe, "--link", obj, *(["--optimize"] if optimize else []),
                "--package", f"scaleduser={FIXTURES / 'scaleduser'}",
                "--package", f"{scaled}={FIXTURES / 'scaled'}", "--import", f"scaleduser:scaled={scaled}")
            self.assertEqual(run_program(exe), "scaled by 2\n")

    def test_two_objects_making_one_instance_share_its_glue(self):
        # A library and the program linking it each write the glue of
        # `scaled[2]`; the linker keeps one copy.
        scaled = "v1.0%0123456789abcdef%scaled"
        mid = "v1.0%fedcba9876543210%scaledmid"
        scaled_obj, mid_obj = self.out / "scaled-shared.o", self.out / "scaledmid.o"
        run(ZANEC, "--no-root", "--object", scaled_obj, "--package", f"{scaled}={FIXTURES / 'scaled'}")
        run(ZANEC, "--no-root", "--object", mid_obj, "--package", f"{mid}={FIXTURES / 'scaledmid'}",
            "--package", f"{scaled}={FIXTURES / 'scaled'}", "--import", f"{mid}:scaled={scaled}")
        # `scaledmid` has no C of its own, and the glue is of `scaled`'s verb.
        self.assertFalse(mid_obj.with_suffix(".c.hashes").exists())
        for optimize in [False, True]:
            exe = self.out / f"scaledboth-{optimize}"
            run(ZANEC, "--build", exe, "--link", scaled_obj, "--link", mid_obj, *(["--optimize"] if optimize else []),
                "--package", f"scaledboth={FIXTURES / 'scaledboth'}", "--package", f"{mid}={FIXTURES / 'scaledmid'}",
                "--package", f"{scaled}={FIXTURES / 'scaled'}", "--import", f"scaledboth:scaled={scaled}",
                "--import", f"scaledboth:scaledmid={mid}", "--import", f"{mid}:scaled={scaled}")
            self.assertEqual(run_program(exe), "one glue\n")

    def test_a_program_links_only_the_packages_it_reaches(self):
        # `native`'s C calls a function that nothing defines, and its
        # `package.coda` names an archive that a build without `--archives` has
        # not got, so a build that takes in any of `native` fails.
        stamp = "v1.0%0123456789abcdef%"
        plain, native = f"{stamp}plain", f"{stamp}native"
        fixtures = FIXTURES / "reached"
        library = ["--package", f"{plain}={fixtures / 'plain'}", "--package", f"{native}={fixtures / 'native'}",
                   "--import", f"{native}:plain={plain}"]
        archives = self.out / "archives"
        archives.mkdir()
        downloaded = b"!<arch>\n"
        (archives / hashlib.sha256(downloaded).hexdigest()).write_bytes(downloaded)
        run(ZANEC, "--no-root", "--object", self.out / "reached.o", "--archives", archives, *library)
        objects = sorted(self.out.glob("reached*.o"))
        self.assertEqual([o.name for o in objects], 
                         ["reached.native.c.0.o", "reached.native.c.1.o", "reached.native.o", "reached.o"])
        links = [f for o in objects for f in ("--link", o)]
        listed = self.out / "listed"

        def reached(*flags):
            run(ZANEC, "--reached", listed, *flags)
            return listed.read_text().splitlines()

        self.assertEqual(reached("--no-root", *library), [plain, native])
        light = ["--root", "--package", f"light={fixtures / 'light'}", *library,
                 "--import", f"light:parts.plain={plain}", "--import", f"light:parts.native={native}"]
        heavy = ["--root", "--package", f"heavy={fixtures / 'heavy'}", *library,
                 "--import", f"heavy:parts.native={native}"]
        self.assertEqual(reached(*light), ["light", plain])
        self.assertEqual(reached(*heavy), ["heavy", plain, native])
        # `zane` gives the build only the listed packages, though it links
        # every object of a release.
        filtered = [*light[:3], *library[:2], *light[-4:-2]]
        for build in (light, filtered):
            for optimize in ([], ["--optimize"]):
                exe = self.out / "light"
                run(ZANEC, "--build", exe, *optimize, *links, *build)
                self.assertEqual(run_program(exe), "7\n")
        refused = subprocess.run([str(a) for a in [ZANEC, "--build", self.out / "heavy", *links, "--archives", archives, *heavy]],
                                 capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
        self.assertNotEqual(refused.returncode, 0)
        self.assertIn("defined_nowhere", refused.stderr)

    def test_the_reached_packages_are_listed(self):
        fixtures, listed = FIXTURES / "reached", self.out / "listed"
        broken = self.out / "broken"
        broken.mkdir()
        (broken / "broken.zn").write_text("package broken;\n\nimport ;\n")

        def reached(root, keys):
            names = [root, "plain", "native", "cell", "broken"]
            dirs = {"broken": broken}
            command = [ZANEC, "--reached", listed, "--root"]
            for name in names:
                command += ["--package", f"{name}={dirs.get(name, fixtures / name)}"]
            for source, key, target in keys:
                command += ["--import", f"{source}:{key}={target}"]
            return subprocess.run([str(a) for a in command], capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)

        keys = [("native", "plain", "plain")] + [
            (root, f"parts.{name}", name) for root in ("argued", "plugin", "light") for name in ("plain", "native", "cell")]
        for root, expected in [("argued", ["argued", "plain", "cell"]), ("plugin", ["plugin", "plain"])]:
            result = reached(root, [k for k in keys if k[0] in (root, "native")])
            self.assertEqual((result.returncode, result.stderr), (0, ""))
            self.assertEqual(listed.read_text().splitlines(), expected)
        # The file is not written when an import or an export line names no
        # package, or when a reached package cannot be read.
        listed.unlink()
        for root, key in [("light", "parts.plain"), ("plugin", "parts.plain"), ("argued", "parts.cell")]:
            result = reached(root, [k for k in keys if k[0] == root and k[1] != key] + keys[:1])
            self.assertEqual(result.returncode, 1)
            self.assertIn(f"the package `{root}` imports `{key}`, which names no package of the build", result.stderr)
            self.assertFalse(listed.exists())
        result = reached("light", [("light", "parts.plain", "broken")])
        self.assertEqual(result.returncode, 1)
        self.assertIn("broken.zn", result.stderr)
        self.assertFalse(listed.exists())

    def test_the_target_and_the_extension_of_each_build_are_written(self):
        # The program-like plugin `app` exports `page`, which runs on `wasm32`
        # alone, and the plugin `synth` exports `format`, whose Linux library
        # has an extension of its own.
        sources = {
            "page": ("package page;\n", "targets [\n    wasm32\n]\n"),
            "window": ("package window;\n", "targets [\n    *-linux-*\n    *-apple-*\n]\n"),
            "format": ("package format;\n", "package [\n    setting value target\n    extension fmt *-linux-*\n]\n"),
            "app": ("package app;\nimport window;\nexport page;\n", None),
            "web": ("package web;\nexport page;\n", None),
            "synth": ("package synth;\nexport format;\n", None),
        }
        flags = {}
        for name, (zane, coda) in sources.items():
            directory = self.out / name
            directory.mkdir()
            (directory / f"{name}.zn").write_text(zane, encoding="utf-8")
            if coda:
                (directory / "package.coda").write_text(coda, encoding="utf-8")
            flags[name] = ["--package", directory]
        listed = self.out / "targets"

        def targets(*arguments):
            command = [ZANEC, "--targets", listed, *arguments]
            result = subprocess.run([str(a) for a in command], capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
            return listed.read_text() if result.returncode == 0 else result.stderr

        linux, windows = ["--target", "x86_64-linux-gnu"], ["--target", "x86_64-windows-gnu"]
        web = ["--root", *flags["web"], *flags["page"]]
        synth = ["--root", *flags["synth"], *flags["format"]]
        self.assertEqual(targets(*web), "wasm32 .wasm web page\n")
        self.assertEqual(targets("--target", "wasm32", *web), "wasm32 .wasm web page\n")
        self.assertEqual(targets(*linux, *synth), "x86_64-linux-gnu .fmt synth format\n")
        self.assertEqual(targets(*windows, *synth), "x86_64-windows-gnu .dll synth format\n")
        # `wasm32` is the one name of its target, in a command and in a list, and
        # a pattern is matched against that name.
        for name in ("wasm", "wasm64", "wasm64-unknown-emscripten", "wasm32-unknown-emscripten"):
            self.assertEqual(targets("--target", name, *web), f"`{name}` is not a target; the target of a WebAssembly app is `wasm32`\n")
        page = self.out / "page/package.coda"
        page.write_text("targets [\n    wasm64\n]\n", encoding="utf-8")
        self.assertIn("`wasm64` is not a target; the target of a WebAssembly app is `wasm32`", targets(*web))
        for pattern, runs in (("wasm*", True), ("wasm32*", True), ("wasm64*", False), ("*-emscripten", False)):
            page.write_text(f"targets [\n    {pattern}\n]\n", encoding="utf-8")
            answer = targets("--target", "wasm32", *web)
            if runs:
                self.assertEqual(answer, "wasm32 .wasm web page\n")
            else:
                self.assertIn(f"runs only on `{pattern}`, and this build is for `wasm32`", answer)
        page.write_text(sources["page"][1], encoding="utf-8")
        refused = "the package `page` runs only on `wasm32`, and this build is for `x86_64-unknown-linux-gnu`; build for it with `--target wasm32`"
        self.assertIn(refused, targets(*linux, *web))
        # Every build refuses such a target, before it reads any C.
        check = subprocess.run([str(a) for a in [ZANEC, "--check", *linux, *web]], capture_output=True, text=True,
                               encoding="utf-8", timeout=BUILD_TIMEOUT)
        self.assertEqual(check.returncode, 1)
        self.assertIn(refused, check.stderr)
        # No target suits both packages that `app` reaches.
        self.assertIn("the package `page` runs only on `wasm32`", targets(*linux, "--root", *flags["app"], *flags["page"], *flags["window"]))
        self.assertEqual(targets(*linux, "--no-root", *flags["page"], *flags["window"]), "- - page\nx86_64-linux-gnu - window\n")
        self.assertEqual(targets(*windows, "--no-root", *flags["format"], *flags["window"]), "x86_64-windows-gnu - format\n- - window\n")
        self.assertIn("the package `web` imports `page`, which names no package of the build", targets("--root", *flags["web"]))
        (self.out / "synth/package.coda").write_text("package [\n    setting value target\n    extension other.v1 *\n]\n", encoding="utf-8")
        self.assertIn("the packages it is built from give `fmt`, `other.v1`", targets(*linux, *synth))
        for broken, problem in [("targets wasm\n", "`targets` is a list of targets"),
                                ("package [\n    setting value target\n    extension .fmt *\n]\n", "`.fmt` is not a file extension")]:
            (self.out / "format/package.coda").write_text(broken, encoding="utf-8")
            self.assertIn(problem, targets(*linux, *synth))

    def test_the_kind_of_the_root_is_written(self):
        kind = self.out / "kind"
        for root, expected in [("light", "program\n"), ("plugin", "plugin\n")]:
            run(ZANEC, "--root-kind", kind, "--root", "--package", FIXTURES / "reached" / root)
            self.assertEqual(kind.read_text(), expected)
        kind.unlink()
        plain, plain_object = f"{STAMP}plain", self.out / "plugin.plain.o"
        run(ZANEC, "--no-root", "--object", plain_object, "--for-library", "--package", f"{plain}={FIXTURES / 'reached/plain'}")
        library = self.out / "reached.plugin"
        run(ZANEC, "--library", library, "--root", "--package", FIXTURES / "reached/plugin",
            "--package", f"{plain}={FIXTURES / 'reached/plain'}", "--import", f"plugin:parts.plain={plain}",
            "--link", plain_object)
        self.assertTrue(library.exists())
        result = subprocess.run([ZANEC, "--root-kind", str(kind), "--no-root", "--package", str(FIXTURES / "reached/plain")],
                                capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
        self.assertEqual(result.returncode, 2)
        self.assertTrue(result.stderr.startswith("usage: zanec"), result.stderr)
        self.assertFalse(kind.exists())

    def test_a_c_name_defined_by_the_plugin_and_an_exported_library_built_before_it_is_refused(self):
        # The library's C is in its object, so the compiler reads the C names
        # it defines there (packages.md §8.2).
        sources = {
            "clip": ('gain @primitives$I64(x @primitives$I64) => x export "clip_gain";\n', "enter", 2),
            "amp": ("import clip;\nexport clip;\n", "enter", 1),
        }
        for name, (zane, verb, value) in sources.items():
            directory = self.out / "twice" / name
            directory.mkdir(parents=True)
            (directory / f"{name}.zn").write_text(
                f'package {name};\n{zane}@primitives$I64 {verb}() foreign "clip_entry";\n', encoding="utf-8")
            (directory / "api.h").write_text("#include <zane_ffi.h>\nint64_t clip_entry(void);\n", encoding="utf-8")
            (directory / "api.c").write_text(
                f'#include "api.h"\nint64_t clip_entry(void) {{ return {value}; }}\n', encoding="utf-8")
        clip, clip_object = f"{STAMP}clip", self.out / "twice/clip.o"
        run(ZANEC, "--no-root", "--object", clip_object, "--for-library", "--package", f"{clip}={self.out / 'twice/clip'}")
        result = subprocess.run(
            [str(a) for a in (ZANEC, "--library", self.out / "twice/amp.plugin", "--root", "--package", self.out / "twice/amp",
                              "--package", f"{clip}={self.out / 'twice/clip'}", "--import", f"amp:clip={clip}",
                              "--link", clip_object)],
            capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
        self.assertEqual(result.returncode, 1)
        self.assertIn("`clip_entry` is the C name of a C definition of the package `amp` and of a C definition of the "
                      "package `clip`", result.stderr)

    def test_a_plugin_links_an_object_that_builds_an_intrinsic_type(self):
        # A linker reads `@` in a name that a dynamic library could offer as
        # the start of a symbol version, so `levels` writes `%` for the `@` of
        # the type its constructor builds.
        levels, stamped = self.out / "levels.o", f"{STAMP}levels"
        run(ZANEC, "--no-root", "--object", levels, "--for-library", "--package", f"{stamped}={FIXTURES / 'levels'}")
        code = levels.read_bytes()
        self.assertIn(b"levels$%primitives$I64(", code)
        self.assertNotIn(b"levels$@", code)
        for optimize in ([], ["--optimize"]):
            library = self.out / "leveler.dll"
            run(ZANEC, "--library", library, *optimize, "--root", "--package", f"leveler={FIXTURES / 'leveler'}",
                "--package", f"{stamped}={FIXTURES / 'levels'}", "--import", f"leveler:levels={stamped}", "--link", levels)
            self.assertEqual(run(sys.executable, "-c", LOAD, library, "leveler_raise", "41"), "42\n")

    def test_a_plugin_links_only_an_object_laid_out_for_a_library(self):
        # A list's handle is 16 bytes in a program and 24 in a dynamic
        # library, so `rower` reads the list `rows` made only when the object
        # of `rows` was laid out for a library, and the compiler refuses
        # the other object for each kind of build.
        stamped = f"{STAMP}rows"
        rows = ["--package", f"{stamped}={FIXTURES / 'rows'}"]
        rower = ["--root", "--package", f"rower={FIXTURES / 'rower'}", *rows, "--import", f"rower:rows={stamped}"]
        reader = ["--root", "--package", f"rowreader={FIXTURES / 'rowreader'}", *rows, "--import", f"rowreader:rows={stamped}"]
        for optimize in ([], ["--optimize"]):
            with self.subTest(optimize=optimize):
                plain, laid_out = self.out / "rows.o", self.out / "rows.library.o"
                run(ZANEC, "--no-root", "--object", plain, *optimize, *rows)
                run(ZANEC, "--no-root", "--object", laid_out, "--for-library", *optimize, *rows)
                library, exe = self.out / f"rower{len(optimize)}.dll", self.out / f"rowreader{len(optimize)}"
                run(ZANEC, "--library", library, *optimize, *rower, "--link", laid_out)
                self.assertEqual(run(sys.executable, "-c", LOAD, library, "rower_last", "7"), "42\n")
                run(ZANEC, "--build", exe, *optimize, *reader, "--link", plain)
                self.assertEqual(run_program(exe), "28\n")
                for build, other, why in [
                    (["--library", library, *rower], plain, "was compiled for a program"),
                    (["--build", exe, *reader], laid_out, "was compiled with `--for-library`"),
                ]:
                    result = subprocess.run([str(a) for a in (ZANEC, *build, *optimize, "--link", other)],
                                            capture_output=True, text=True, encoding="utf-8", timeout=BUILD_TIMEOUT)
                    self.assertEqual(result.returncode, 1, result.stderr)
                    self.assertIn(why, result.stderr)

    def test_only_a_library_s_object_is_laid_out_for_a_library(self):
        rows = ["--package", f"{STAMP}rows={FIXTURES / 'rows'}"]
        for flags in (["--root", "--object", self.out / "x.o"], ["--object", self.out / "x.o"], ["--no-root", "--check"],
                      ["--library", self.out / "x.dll"]):
            with self.subTest(flags=flags):
                result = subprocess.run([str(a) for a in (ZANEC, *flags, "--for-library", *rows)], capture_output=True, text=True,
                                        timeout=BUILD_TIMEOUT)
                self.assertEqual(result.returncode, 2, result.stderr)
        run(ZANEC, "--no-root", "--ll", "--for-library", *rows)

    def test_a_package_folds_the_c_of_another_whose_instance_it_makes(self):
        # `weigher`'s object holds the glue of the instance it makes, and its
        # `comptime` call runs C of `weighed`, which stays in that package's
        # object, so a program links both.
        weigher, weighed = f"{STAMP}weigher", f"{STAMP}weighed"
        library = ["--package", f"{weigher}={FIXTURES / 'weigher'}", "--package", f"{weighed}={FIXTURES / 'weighed'}",
                   "--import", f"{weigher}:weighed={weighed}"]
        for optimize in ([], ["--optimize"]):
            tree = run(ZANEC, "--no-root", "--cgt", *optimize, *library)
            folded = tree.split(f"symbol: {weigher}$folded(", 1)[1].split("symbol:", 1)[0]
            self.assertIn("36", folded)
            self.assertNotIn("weighTwice", folded)
            objects = [self.out / "weigher.o", self.out / "weigher.weighed.o"]
            run(ZANEC, "--no-root", "--object", objects[0], *optimize, *library)
            exe = self.out / "weigheruser"
            run(ZANEC, "--build", exe, *optimize, *(f for o in objects for f in ("--link", o)),
                "--package", f"weigheruser={FIXTURES / 'weigheruser'}", *library,
                "--import", f"weigheruser:weigher={weigher}")
            self.assertEqual(run_program(exe), "15\n")

    def test_a_generic_foreign_verb_of_a_library_built_before_its_instance(self):
        # The library's object holds the glue of the one instance the library
        # uses; the program's build writes the glue of both it uses.
        looped = "v1.0%0123456789abcdef%looped"
        obj = self.out / "looped.o"
        run(ZANEC, "--no-root", "--object", obj, "--package", f"{looped}={FIXTURES / 'looped'}")
        for optimize in [False, True]:
            exe = self.out / f"looper-{optimize}"
            run(ZANEC, "--build", exe, "--link", obj, *(["--optimize"] if optimize else []),
                "--package", f"looper={FIXTURES / 'looper'}",
                "--package", f"{looped}={FIXTURES / 'looped'}", "--import", f"looper:looped={looped}")
            self.assertEqual(run_program(exe), "xyy\n30\n16\n")

    def test_an_instance_whose_glue_needs_the_librarys_private_state_is_refused(self):
        # The header's counter is in the library's object, which the glue
        # written for the program's instance could not share.
        counted = "v1.0%0123456789abcdef%counted"
        obj = self.out / "counted.o"
        run(ZANEC, "--no-root", "--object", obj, "--package", f"{counted}={FIXTURES / 'counted'}")
        for optimize in [False, True]:
            result = subprocess.run(
                [ZANEC, "--build", str(self.out / f"counteduser-{optimize}"), "--link", str(obj),
                 *(["--optimize"] if optimize else []),
                 "--package", f"counteduser={FIXTURES / 'counteduser'}",
                 "--package", f"{counted}={FIXTURES / 'counted'}", "--import", f"counteduser:counted={counted}"],
                capture_output=True, text=True, timeout=BUILD_TIMEOUT)
            self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn("counted.h", result.stderr)
            self.assertIn("cannot share it (docs/design/ffi.md ffi-F9)", result.stderr)

    def test_an_instance_whose_glue_would_rerun_an_assembled_sources_constructor_is_refused(self):
        # The library's source holds assembly, so it is assembled apart into
        # the library's object, which already runs the header's constructor.
        started = "v1.0%0123456789abcdef%started"
        obj = self.out / "started.o"
        run(ZANEC, "--no-root", "--object", obj, "--package", f"{started}={FIXTURES / 'started'}")
        side = self.out / "started.c.0.o"
        self.assertTrue(side.exists())
        for optimize in [False, True]:
            result = subprocess.run(
                [ZANEC, "--build", str(self.out / f"starteduser-{optimize}"), "--link", str(obj), "--link", str(side),
                 *(["--optimize"] if optimize else []),
                 "--package", f"starteduser={FIXTURES / 'starteduser'}",
                 "--package", f"{started}={FIXTURES / 'started'}", "--import", f"starteduser:started={started}"],
                capture_output=True, text=True, timeout=BUILD_TIMEOUT)
            self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn("started.h", result.stderr)
            self.assertIn("cannot share it (docs/design/ffi.md ffi-F9)", result.stderr)

    def test_versions_and_transitive_imports(self):
        versions = FIXTURES / "versions"
        geo1 = "v1.0%0123456789abcdef%geometry"
        geo2 = "v2.0%0123456789abcdef%geometry"
        atlas = "v1.0%fedcba9876543210%atlas"
        objects = []
        for name, fixture, deps in [
            (geo1, "geometry1", []), (geo2, "geometry2", []),
            (atlas, "atlas", ["--package", f"{geo1}={versions / 'geometry1'}"]),
        ]:
            obj = self.out / f"{fixture}.o"
            run(ZANEC, "--no-root", "--object", obj, "--optimize",
                "--package", f"{name}={versions / fixture}", *deps)
            objects += ["--link", obj]
        exe = self.out / "versions"
        run(ZANEC, "--build", exe, "--optimize", *objects,
            "--package", f"app={versions / 'app'}",
            "--package", f"{geo2}={versions / 'geometry2'}",
            "--package", f"{atlas}={versions / 'atlas'}",
            "--package", f"{geo1}={versions / 'geometry1'}",
            "--import", f"app:geo={geo2}", "--import", f"app:atlas={atlas}",
            "--import", f"{atlas}:geometry={geo1}")
        self.assertEqual(run_program(exe), (FIXTURES.parent / "golden/versions.out").read_text())


if __name__ == "__main__":
    unittest.main()
