"""The facts codegen gives LLVM about a program, and the code LLVM makes from them
(docs/design/lowering.md §9, "What LLVM is told")."""

from pathlib import Path
import itertools
import os
import platform
import re
import subprocess
import sys
import tempfile
import unittest

ZANEC = str(Path(sys.argv.pop(1)).resolve())
FACTS = Path(__file__).resolve().parent / "fixtures/facts"
PERF = Path(__file__).resolve().parent.parent / "perf"
CODEGEN = Path(__file__).resolve().parent.parent / "codegen/fixtures"
STAMP = "v1.0%0123456789abcdef%"
SNAPSHOT = re.compile(r"load atomic|@zane_snapshot\(")
# A call that may read a frame: any but an LLVM intrinsic other than the
# memory intrinsics, as `Frame_shadow.inert` sorts them.
OBSERVING = re.compile(r" call [^@]*@(?!llvm\.(?!memcpy|memmove|memset))")
# A list handle's room and size: with frame references (experimental,
# lib/cgt/ref32.ml), on by default on every target, the room counts elements
# in 32 bits and the handle is 16 bytes; without, the room counts bytes and
# it is 24.
FRAME_REFS = os.environ.get("ZANE_FRAME_REFS") != "0"
FIRST_ROOM = r"store i32 4, " if FRAME_REFS else r"store i64 32, "
TWO_HANDLES = 32 if FRAME_REFS else 48


# A first build in a fresh environment compiles its runtime, and on Windows
# Zig's C library, before it links: 45 seconds a build on a GitHub Windows
# runner, and longer while other tests wait on the same files. The limit
# stops a build that hangs, not a slow one.
BUILD_TIMEOUT = 300


def run(*args):
    try:
        result = subprocess.run([str(a) for a in args], capture_output=True, text=True, timeout=BUILD_TIMEOUT)
    except subprocess.TimeoutExpired as stopped:
        raise AssertionError(f"{args} ran past {BUILD_TIMEOUT} seconds\n{stopped.stdout or ''}{stopped.stderr or ''}") from stopped
    if result.returncode:
        raise AssertionError(f"{args}\n{result.stdout}{result.stderr}")
    return result.stdout


def run_program(exe, *args, env=None):
    """What a program wrote, run with its drains checked and unchecked
    (`ZANE_CHECK` 1 and 0), as every program in this directory is run. The
    two runs must print the same output, and a failure names the mode it came from."""
    outputs = {}
    for check in ("1", "0"):
        command = [str(exe), *map(str, args)]
        result = subprocess.run(command, capture_output=True, text=True, timeout=60,
                                env={**os.environ, **(env or {}), "ZANE_CHECK": check})
        if result.returncode:
            raise AssertionError(f"ZANE_CHECK={check} {command}\n{result.stdout}{result.stderr}")
        outputs[check] = result.stdout
    if outputs["1"] != outputs["0"]:
        raise AssertionError(f"{exe}: checked and unchecked runs differ\n"
                             f"ZANE_CHECK=1:\n{outputs['1']}ZANE_CHECK=0:\n{outputs['0']}")
    return outputs["1"]


def run_tiered(exe, *args):
    """What a tiered build wrote once it moved to the tier 1 built beside it
    (`ZANE_TIER_WAIT` makes it wait for the swap), run in both drain-check
    modes as `run_program` runs any other build."""
    return run_program(exe, *args, env={"ZANE_TIER_UP": f"{exe}.tier1", "ZANE_TIER_WAIT": "1"})


def packages(*names, stamped=()):
    flags = []
    for name in names:
        flags += ["--package", f"{STAMP if name in stamped else ''}{name}={FACTS / name}"]
    return flags


class FactsTests(unittest.TestCase):
    def test_reads_need_no_snapshot_where_nothing_spawns(self):
        for optimize in [[], ["--optimize"]]:
            ir = run(ZANEC, "--ll", *optimize, *packages("quiet", "cells"))
            self.assertNotRegex(ir, SNAPSHOT)

    def test_reads_need_no_snapshot_where_nothing_is_written_back(self):
        # A spawned call that writes no subject back races no read.
        for optimize in [[], ["--optimize"]]:
            ir = run(ZANEC, "--ll", *optimize, *packages("idle", "cells"))
            self.assertNotRegex(ir, SNAPSHOT)

    def test_only_reads_of_a_place_written_back_take_snapshots(self):
        # `busy` writes back a `Tally`'s Int: reading it back is a snapshot,
        # and the cells' Int hits and Float heat, in owners of another type,
        # are read plainly though they are values of the same types.
        ir = run(ZANEC, "--ll", *packages("busy", "cells"))
        self.assertRegex(ir, r"load atomic i64")
        sweep = ir[ir.index('define internal i64 @"cells$sweep('):]
        sweep = sweep[: sweep.index("\n}\n")]
        self.assertNotRegex(sweep, SNAPSHOT)

    def test_reads_keep_snapshots_where_something_may_write_back(self):
        # A spawn in the program, in a stamped dependency it calls, or a
        # library's object, which may be linked into a program that spawns.
        for flags in [
            packages("busy", "cells"),
            packages("relay", "cells", "pool", stamped=["pool"]),
            ["--no-root", *packages("cells")],
        ]:
            self.assertRegex(run(ZANEC, "--ll", *flags), SNAPSHOT, flags)

    def write_backs(self, temp, program, *deps, stamped=("cells",)):
        """The file `--write-backs` writes for *program* over *deps*."""
        path = Path(temp) / f"{program}.write-backs"
        run(ZANEC, "--write-backs", path, *packages(program, *deps, stamped=stamped))
        return path

    def test_a_library_built_for_a_program_reads_plainly_what_it_writes_nothing_into(self):
        # Built for a program that spawns nothing, or writes back into
        # another package's type, a library's object reads every place
        # plainly; built for none, it keeps every snapshot.
        with tempfile.TemporaryDirectory() as temp:
            library = packages("cells", stamped=["cells"])
            self.assertRegex(run(ZANEC, "--ll", "--no-root", *library), SNAPSHOT)
            for program in ["quiet", "idle", "busy"]:
                file = self.write_backs(temp, program, "cells")
                for optimize in [[], ["--optimize"]]:
                    ir = run(ZANEC, "--ll", "--no-root", *optimize, "--program-write-backs", file, *library)
                    self.assertNotRegex(ir, SNAPSHOT, (program, optimize))

    def test_a_library_built_for_a_program_snapshots_what_it_writes_back_into(self):
        # `warmer` writes back into a cell's hits: `sweep`'s reads of them
        # are snapshots, and `drop`'s read of a cell's heat is not.
        with tempfile.TemporaryDirectory() as temp:
            file = self.write_backs(temp, "warmer", "cells")
            ir = run(ZANEC, "--ll", "--no-root", "--program-write-backs", file,
                     *packages("cells", stamped=["cells"]))

            def body(name):
                start = ir.index(f'@"{STAMP}cells${name}(')
                return ir[start: ir.index("\n}\n", start)]

            self.assertRegex(body("sweep"), SNAPSHOT)
            self.assertNotRegex(body("drop"), SNAPSHOT)
            # A library's own spawns are the program's too: `pool` writes
            # back into its Tally, whose read stays a snapshot.
            file = self.write_backs(temp, "relay", "cells", "pool", stamped=["pool"])
            ir = run(ZANEC, "--ll", "--no-root", "--program-write-backs", file,
                     *packages("pool", stamped=["pool"]))
            self.assertRegex(ir, SNAPSHOT)

    def test_write_backs_name_the_places_the_same_way_every_time(self):
        # Programs that write back into the same places write the same
        # bytes, which `zane` keys a dependency's object on.
        with tempfile.TemporaryDirectory() as temp:
            files = {p: self.write_backs(temp, p, "cells").read_text() for p in ["quiet", "idle", "busy", "warmer"]}
            self.assertEqual(files["quiet"], "zanec write-backs 1\n")
            self.assertEqual(files["idle"], files["quiet"])
            self.assertEqual(files["busy"], "zanec write-backs 1\nbusy$Tally\t.n\t@primitives$I64\n")
            self.assertEqual(files["warmer"],
                             f"zanec write-backs 1\n{STAMP}cells$Cell\t.hits\t@primitives$I64\n")
            self.assertEqual(self.write_backs(temp, "warmer", "cells").read_text(), files["warmer"])

    def test_programs_run_with_libraries_built_for_them(self):
        with tempfile.TemporaryDirectory() as temp:
            for program, deps, library, expected in [
                ("quiet", ["cells"], "cells", "14 1\n"),
                ("warmer", ["cells"], "cells", "15 1\n"),
                ("relay", ["cells", "pool"], "pool", "44\n"),
            ]:
                file = self.write_backs(temp, program, *deps, stamped=[library])
                obj = Path(temp) / f"{library}-for-{program}.o"
                run(ZANEC, "--no-root", "--object", obj, "--program-write-backs", file,
                    *packages(library, stamped=[library]))
                for optimize in [[], ["--optimize"]]:
                    exe = Path(temp) / program
                    run(ZANEC, "--build", exe, *optimize, "--link", obj, *packages(program, *deps, stamped=[library]))
                    self.assertEqual(run_program(exe, "4"), expected, (program, optimize))

    def test_write_backs_flags_take_their_builds(self):
        # A program's places are its root's, and only a library's code
        # reads another program's.
        with tempfile.TemporaryDirectory() as temp:
            file = self.write_backs(temp, "quiet", "cells")
            for flags in [
                ["--write-backs", Path(temp) / "x", "--no-root", *packages("cells")],
                ["--ll", "--program-write-backs", file, *packages("quiet", "cells")],
                ["--build", Path(temp) / "x", "--program-write-backs", file, *packages("quiet", "cells")],
                ["--check", "--no-root", "--program-write-backs", file, *packages("cells")],
                ["--ll", "--no-root", "--program-write-backs", file, "--program-write-backs", file,
                 *packages("cells")],
            ]:
                result = subprocess.run([ZANEC, *map(str, flags)], capture_output=True, text=True, timeout=60)
                self.assertEqual(result.returncode, 2, flags)
                self.assertIn("usage: zanec", result.stderr, flags)
            bad = Path(temp) / "bad"
            for text in ["zanec write-backs 1\nnot a place\n",
                         "zanec write-backs 1\n-\t\t\n",
                         f"zanec write-backs 1\n{STAMP}cells$Cell\t.hits\t@primitives$I64\t\n"]:
                bad.write_text(text)
                result = subprocess.run([ZANEC, "--ll", "--no-root", "--program-write-backs", str(bad), *packages("cells")],
                                        capture_output=True, text=True, timeout=60)
                self.assertEqual(result.returncode, 1, text)
                self.assertIn("is not a file of a program's write-backs", result.stderr)
            # A place written whole, with no steps down from its owner,
            # overlaps every read through an owner of that type.
            whole = Path(temp) / "whole"
            # Each line may end in `\r\n`, as a file written on Windows does.
            for end in ["\n", "\r\n"]:
                whole.write_bytes(f"zanec write-backs 1{end}{STAMP}cells$Cell\t\t{STAMP}cells$Cell{end}".encode())
                ir = run(ZANEC, "--ll", "--no-root", "--program-write-backs", whole, *packages("cells", stamped=["cells"]))
                self.assertRegex(ir, SNAPSHOT, repr(end))

    def test_a_snapshot_inside_a_packed_value_stays_aligned(self):
        # The member read is 8 bytes at an offset of 8 in a packed value
        # whose address is aligned to 8: its snapshot is one load aligned to
        # 8, which LLVM makes no call to libatomic for, a program without
        # libatomic links (lib/codegen/emit_types.ml, `unaligned`).
        for optimize in [[], ["--optimize"]]:
            ir = run(ZANEC, "--ll", "--no-root", *optimize, *packages("packs", stamped=["packs"]))
            if not optimize:
                self.assertRegex(ir, r"load atomic i64, ptr %packed[0-9]* unordered, align 8")
            self.assertNotRegex(ir, r"load atomic [^\n]*, align [124]\b")
            self.assertNotIn("__atomic_load", ir)

    def test_runtime_helpers_made_in_line(self):
        ir = run(ZANEC, "--ll", *packages("quiet", "cells"))
        self.assertNotIn("@zane_list_new(", ir)
        self.assertNotIn("@zane_list_swap_remove(", ir)
        self.assertIn("@llvm.fptosi.sat.i64.f64(", ir)
        self.assertRegex(ir, r'!\{!"zane handle", ![0-9]+, i64 0\}')
        self.assertRegex(ir, r'!\{!"zane scalar", ![0-9]+, i64 0\}')

    def test_accesses_take_the_target_alignment(self):
        # The module has its target's data layout as it is emitted, so an
        # Int is read and written at the 8 bytes it is aligned to there,
        # wherever its address is known to be aligned: a local, a list's
        # element of a whole number of words. A walk's helper is given the
        # address of a value that may be a member of a packed one, at any
        # byte, so it reads and writes at 1.
        for target in [[], ["--target", "aarch64-apple-macos"]]:
            ir = run(ZANEC, "--ll", *target, *packages("quiet", "cells"))
            helper = None
            seen = {True: 0, False: 0}
            for line in ir.splitlines():
                if line.startswith("define"):
                    helper = '@"%primitives$' in line
                elif re.search(r"(?:load|store) i64", line):
                    seen[helper] += 1
                    self.assertRegex(line, r"align 1(?!\d)" if helper else r"align 8(?!\d)", target)
            self.assertTrue(seen[True] and seen[False], target)

    def test_discarded_removal_holds_nothing(self):
        # The cell `drop` takes out owns no block, so no scope holds it.
        cgt = run(ZANEC, "--cgt", "--no-root", *packages("cells"))
        drop = cgt.split("symbol: !cells$drop(", 1)[1].split("symbol:", 1)[0]
        self.assertIn("zane_list_swap_remove", drop)
        self.assertNotRegex(drop, r"scope|hold")

    def test_llvm_proves_the_sweep_in_bounds(self):
        # Each cell is written and read again through the list, and LLVM,
        # told the header is not an element, checks no index in the loop.
        # The labels of `main`'s inlined callees end in `.exit`, and in
        # `.exit.i` once `main` is inlined into the start function too.
        ir = run(ZANEC, "--ll", "--optimize", *packages("quiet", "cells"))
        start = re.search(r'\n"cells\$fill\(this cells\$Grid, %primitives\$I64\)\.exit(\.i)*":', ir).start()
        end = re.compile(r'\n"cells\$sweep\(this cells\$Grid\)\.exit(\.i)*":').search(ir, start).start()
        loop = ir[start:end]
        self.assertNotIn("@zane_out_of_range", loop)
        self.assertRegex(loop, r"store i64 .*!tbaa")

    def test_removals_of_scalars_leave_the_count(self):
        # A move of elements that hold no handle is a scalar access, which
        # cannot write a list's header, so the loop that removes foes from
        # its list through one path keeps the count it read in a register
        # through the other, and each bounds check compares against that
        # register. A move of strings, each a handle, carries no tag. LLVM
        # alone picks how many copies of each move it keeps.
        ir = run(ZANEC, "--ll", "--optimize", *packages("culls"))
        moves = re.findall(r"call void @llvm\.memmove\.p0\.p0\.i64\([^\n]*", ir)
        self.assertEqual(sorted({"!tbaa" in move for move in moves}), [False, True], moves)
        start = re.search(r"(?ms)^define [^\n]*@zane_main\(.*?^}", ir).group(0)
        defined = dict(re.findall(r"(?m)^\s*(%[\w.]+) = (\w+)", start))
        counts = re.findall(r"icmp ult i64 %[\w.]+, (%[\w.]+)", start)
        self.assertTrue(counts)
        self.assertNotIn("load", [defined.get(count) for count in counts])
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "culls"
                run(ZANEC, "--build", exe, *optimize, *packages("culls"))
                self.assertEqual(run_program(exe, 9), "64 7\n", optimize)

    def test_pushes_of_scalars_leave_the_count(self):
        # The element a push moves in is a scalar access, tagged so LLVM
        # sees it cannot write the list's header, which is what lets the
        # optimizer keep the count and room of pushes in a row in registers.
        # Each element store carries that tag.
        ir = run(ZANEC, "--ll", *packages("pushes"))
        gather = re.search(r"(?ms)^define [^\n]*@\"pushes\$gather\(.*?^}", ir).group(0)
        stores = re.findall(r"store double [^\n]*", gather)
        self.assertEqual(len(stores), 4, gather)
        for store in stores:
            self.assertIn("!tbaa", store)
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "pushes"
                run(ZANEC, "--build", exe, *optimize, *packages("pushes"))
                self.assertEqual(run_program(exe, 1), "11\n", optimize)

    def test_first_blocks_are_made_inline_in_a_scope(self):
        # An empty list's first block, of at most ZANE_LIST_FIRST bytes, is
        # made by the push itself, which stores its room for four of its
        # 8-byte elements, in a function with a scope of its own open, when
        # the region has no returned block of that size and room at its
        # frontier or in the frame; otherwise, and in a function with no
        # scope, the push calls the runtime for it (Emit.push).
        ir = run(ZANEC, "--ll", *packages("pushes"))
        body = lambda name: re.search(r"(?ms)^define [^\n]*@\"pushes\$" + name + r"\(.*?^}", ir).group(0)
        self.assertRegex(body("gather"), FIRST_ROOM)
        self.assertNotRegex(body("fill"), FIRST_ROOM)
        self.assertIn("@zane_list_push", body("fill"))

    @unittest.skipIf(os.environ.get("ZANE_LOOP_PUSHES") == "0", "Loop_pushes is switched off")
    def test_counted_push_loops_make_room_once(self):
        # A counted loop that pushes once each time round through a verb
        # whose body is that push, as `core`'s `push` is, makes room for
        # every time round before the loop, so no push in it calls the
        # runtime. The verb is written out with a leave of its own
        # expansion, which leaves nothing around the loop
        # (Cgt.Traverse.leaves). A loop that may return keeps its pushes.
        ir = run(ZANEC, "--ll", "--optimize", *packages("fills"))
        start = re.search(r"(?ms)^define [^\n]*@zane_main\(.*?^}", ir).group(0)
        self.assertEqual(start.count("@zane_list_room("), 1, start)
        self.assertEqual(start.count("@zane_list_push("), 1, start)
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "fills"
                run(ZANEC, "--build", exe, *optimize, *packages("fills"))
                self.assertEqual(run_program(exe, 10), "13\n", optimize)
                self.assertEqual(run_program(exe, 1), "2\n", optimize)
            # A count whose bytes wrap stops the program before any push:
            # room too small for it would leave the unchecked pushes
            # writing past the block (zane_list_needed).
            exe = Path(temp) / "fills"
            run(ZANEC, "--build", exe, "--optimize", *packages("fills"))
            result = subprocess.run([str(exe), str(2**61)], capture_output=True, text=True, timeout=60)
            self.assertNotEqual(result.returncode, 0, result.stdout)
            self.assertIn("out of memory for a list's elements", result.stderr)

    def test_lists_read_before_a_loop_that_pushes_to_another(self):
        # A loop that reads a list's elements and pushes onto a list of its
        # function's own inside an `if`, as LangArena's Graph::BFS does,
        # reads the first list's items and count once before it
        # (Loop_shapes.invariant_lists): the push, and the runtime call its
        # slow path makes, reach no other list. Here the list read is an
        # element of another (`this.adj[v]`) at an index the loop does not
        # change. So the only handle the loop may load is the pushed list's
        # own, in `main`, where `below` is inlined, and frame shadowing
        # keeps that in registers too; its pushes alone move 24 bytes.
        ir = run(ZANEC, "--ll", "--optimize", *packages("pending"))
        start = re.search(r"(?ms)^define [^\n]*@zane_main\(.*?^}", ir).group(0)
        handle = re.search(r'(?m)^(![0-9]+) = !\{!"zane handle"', ir).group(1)
        tag = re.search(rf"(?m)^(![0-9]+) = !\{{{handle}, {handle}, i64 0\}}", ir).group(1)
        blocks, label = {}, "entry"
        for line in start.split("\n")[1:]:
            found = re.match(r'^("[^"]+"|[\w.$-]+):', line)
            if found:
                label = found.group(1).strip('"')
            blocks.setdefault(label, []).append(line)
        def successors(name):
            return {t.strip('"') for line in blocks[name] for t in re.findall(r'label %("[^"]+"|[\w.$-]+)', line)}
        def reach(name):
            seen, todo = set(), [name]
            while todo:
                for s in successors(todo.pop()) - seen:
                    seen.add(s)
                    todo.append(s)
            return seen
        pushes = [(name, re.search(r"@zane_list_push\(ptr [^%]*(%[\w.]+), i64 24\)", line).group(1))
                  for name, lines in blocks.items() for line in lines if re.search(r"@zane_list_push\(.*i64 24\)", line)]
        # An optimized build emits the loop twice (Emit.versioned); each
        # copy is checked.
        self.assertTrue(pushes)
        for pushed, slot in pushes:
            loop = {name for name in reach(pushed) if pushed in reach(name)}
            # The pushed list's handle: its slot, at an offset into its
            # frame, and each of its fields, which LLVM may address from
            # the frame.
            frame, at = re.search(
                rf"(?m)^\s*{re.escape(slot)} = getelementptr [^\n]*ptr (%[\w.]+), i64 (\d+)$", start).groups()
            fields = range(int(at), int(at) + TWO_HANDLES // 2)
            own = {slot} | {name for name, offset in re.findall(
                rf"(?m)^\s*(%[\w.]+) = getelementptr [^\n]*ptr {re.escape(frame)}, i64 (\d+)$", start)
                if int(offset) in fields}
            loads = [line for name in loop for line in blocks[name] if " = load " in line and f"!tbaa {tag}" in line]
            for line in loads:
                self.assertIn(re.search(r"load [^,]+, ptr (%[\w.]+)", line).group(1), own, line)
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "pending"
                run(ZANEC, "--build", exe, *optimize, *packages("pending"))
                self.assertEqual(run_program(exe, 1000), "2570\n", optimize)
                self.assertEqual(run_program(exe, 0), "0\n", optimize)
                # A size read through an out-of-range element still stops.
                stopped = subprocess.run([str(exe), "3", "size"], capture_output=True, text=True, timeout=60)
                self.assertNotEqual(stopped.returncode, 0, optimize)
                self.assertIn("out of range", stopped.stderr, optimize)

    def test_struct_fields_stay_in_registers_across_a_loop(self):
        # A struct local's counter and total, written on every pass of a
        # loop whose rare push is a call given an address in the frame, are
        # written to the frame only before a call (Frame_shadow): each store
        # into a frame inside the loop is followed, in its block, by a call.
        ir = run(ZANEC, "--ll", "--optimize", *packages("subjects"))
        body = re.search(r"(?ms)^define [^\n]*@zane_main\(.*?^}", ir).group(0)
        frames = set(re.findall(r'"dereferenceable"\(ptr (%[\w.]+), i64', body))
        self.assertTrue(frames)
        slots = {name for name, base in re.findall(
            r"(?m)^\s*(%[\w.]+) = getelementptr [^\n]*ptr (%[\w.]+), i64 \d+$", body) if base in frames} | frames
        blocks, label = {}, "entry"
        for line in body.split("\n")[1:]:
            found = re.match(r'^("[^"]+"|[\w.$-]+):', line)
            if found:
                label = found.group(1).strip('"')
            blocks.setdefault(label, []).append(line)
        def successors(name):
            return {t.strip('"') for line in blocks[name] for t in re.findall(r'label %("[^"]+"|[\w.$-]+)', line)}
        def reach(name):
            seen, todo = set(), [name]
            while todo:
                for s in successors(todo.pop()) - seen:
                    seen.add(s)
                    todo.append(s)
            return seen
        looped = [name for name in blocks if name in reach(name)]
        self.assertTrue(looped)
        for name in looped:
            lines = blocks[name]
            for k, line in enumerate(lines):
                stored = re.search(r"store [^,]+, ptr (%[\w.]+)", line)
                if stored and stored.group(1) in slots:
                    self.assertTrue(any(OBSERVING.search(later) for later in lines[k + 1:]), f"{name}: {line}")
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "subjects"
                run(ZANEC, "--build", exe, *optimize, *packages("subjects"))
                self.assertEqual(run_program(exe, 100), "682\n", optimize)
                self.assertEqual(run_program(exe, 1000), "6876\n", optimize)
                self.assertEqual(run_program(exe, 0), "1\n", optimize)
                # A frame placed on two paths, whose struct the worker's step
                # writes through an address merged apart from the frame.
                exe = Path(temp) / "worked"
                run(ZANEC, "--build", exe, *optimize, *packages("worked"))
                self.assertEqual(run_program(exe, 1000), "455494\n", optimize)
                self.assertEqual(run_program(exe, 7), "10247\n", optimize)
                self.assertEqual(run_program(exe, 1), "15\n", optimize)
            # Tier 1 keeps calls in the loops that the optimized build
            # inlines, so their copies are written back and filled again
            # around each.
            for name, size, printed in [("subjects", 1000, "6876\n"), ("worked", 1000, "455494\n")]:
                exe = Path(temp) / f"{name}.tiered"
                run(ZANEC, "--build", exe, "--tiered", *packages(name))
                run(ZANEC, "--tier-up", f"{exe}.tier1", *packages(name))
                self.assertEqual(run_tiered(exe, size), printed)

    def test_a_returned_lists_handle_stays_in_registers(self):
        # A function that fills a list in a loop and returns it opens no
        # scope, so the list's handle is an alloca, and each call that grows
        # the list is given its address. Frame_shadow keeps the count in a
        # register: no push stores the count into the alloca. A push's own
        # store carries the handle's alias tag, and a store that writes a
        # copy back before a call carries none.
        ir = run(ZANEC, "--ll", "--optimize", *packages("handed"))
        body = re.search(r"(?ms)^define [^\n]*@zane_main\(.*?^}", ir).group(0)
        count = "i32" if FRAME_REFS else "i64"
        handles = set(re.findall(rf"(?m)^\s*(%[\w.]+) = alloca \{{ ptr, {count}, {count} \}}", body))
        slots = {name for name, base in re.findall(
            r"(?m)^\s*(%[\w.]+) = getelementptr [^\n]*ptr (%[\w.]+), i64 \d+$", body) if base in handles}
        self.assertTrue(slots)
        self.assertIn("@zane_list_push(", body)
        pushed = [line for line, slot in re.findall(rf"(?m)^(\s*store {count} [^,]+, ptr (%[\w.]+),.*!tbaa.*)$", body)
                  if slot in slots]
        self.assertEqual(pushed, [])
        with tempfile.TemporaryDirectory() as temp:
            printed = {0: "0 0", 2: "681143 270823", 1000: "530034 636778"}
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "handed"
                run(ZANEC, "--build", exe, *optimize, *packages("handed"))
                for size, out in printed.items():
                    self.assertEqual(run_program(exe, size), out, optimize)
            exe = Path(temp) / "handed.tiered"
            run(ZANEC, "--build", exe, "--tiered", *packages("handed"))
            run(ZANEC, "--tier-up", f"{exe}.tier1", *packages("handed"))
            self.assertEqual(run_tiered(exe, 1000), printed[1000])

    def test_runs_of_pushes_make_room_once(self):
        # A new list pushed to four times in a row makes room for all four
        # at its first push, so the room is compared once, and the other
        # three pushes are stores with no look at it; past a first block,
        # the runtime makes the room for all four (Loop_shapes.runs).
        ir = run(ZANEC, "--ll", *packages("pushes"))
        gather = re.search(r"(?ms)^define [^\n]*@\"pushes\$gather\(.*?^}", ir).group(0)
        self.assertEqual(gather.count("icmp sgt"), 1, gather)
        self.assertIn("@zane_list_reserve(", gather)
        self.assertNotIn("@zane_list_push(", gather)

    def test_optimized_builds_inline_the_runtimes_bodies(self):
        # A plain build calls the runtime; an optimized one takes the bodies
        # of the functions it calls from the runtime's bitcode for LLVM to
        # inline, all but a cold one's, which stays a call
        # (lib/codegen/runtime_bodies.ml).
        call = lambda name: re.compile(r"call [^\n]*@" + name + r"\(")
        plain = run(ZANEC, "--ll", *packages("pushes"))
        optimized = run(ZANEC, "--ll", "--optimize", *packages("pushes"))
        for name in ["zane_defer", "zane_leaves"]:
            self.assertRegex(plain, call(name))
            self.assertNotRegex(optimized, call(name))
        self.assertRegex(optimized, call("zane_hold"))
        self.assertNotIn("available_externally", optimized)

    def test_runtime_functions_keep_their_facts(self):
        # The known effects of the runtime's C bodies are on their
        # declarations (lib/codegen/runtime_facts.ml), in a plain build and
        # in an optimized one, where a body linked from the runtime's
        # bitcode replaces the declaration and its attributes are put back
        # (lib/codegen/runtime_bodies.ml).
        declared = {
            "zane_list_push": r"declare ptr @zane_list_push\(ptr captures\(address\), i64\)",
            "zane_list_reserve": r"declare ptr @zane_list_reserve\(ptr captures\(address\), i64, i64\)",
            "zane_out_of_range": r"declare void @zane_out_of_range\(\)[^\n]*#(\d+)",
        }
        for optimize in [[], ["--optimize"]]:
            ir = run(ZANEC, "--ll", *optimize, *packages("pushes"))
            for name, pattern in declared.items():
                self.assertRegex(ir, pattern, (name, optimize))
            group = re.search(declared["zane_out_of_range"], ir).group(1)
            self.assertRegex(ir, r"attributes #" + group + r" = \{[^}]*\bnoreturn\b", optimize)

    @unittest.skipIf(sys.platform == "win32", "the wrapper is a shell script")
    def test_runtime_bodies_inline_whatever_processor_the_c_compiler_targets(self):
        # The runtime's bitcode is stamped with the C compiler's own
        # processor, which on macOS is newer than the baseline the program
        # is compiled for; the bodies kept lose it, so they inline all the
        # same (lib/codegen/runtime_bodies.ml). Here the C compiler is made
        # to target a newer processor than the baseline on any host.
        newer = "-mcpu=apple-m1" if platform.machine() in ("arm64", "aarch64") else "-march=penryn"
        cc = os.environ.get("ZANE_BITCODE_CC") or os.environ.get("ZANE_CC") or "clang"
        with tempfile.TemporaryDirectory() as tmp:
            wrapper = Path(tmp) / "cc"
            wrapper.write_text(f'#!/bin/sh\nexec "{cc}" {newer} "$@"\n')
            wrapper.chmod(0o755)
            result = subprocess.run([ZANEC, "--ll", "--optimize", *packages("pushes")], capture_output=True,
                                    text=True, encoding="utf-8", timeout=60,
                                    env={**os.environ, "ZANE_BITCODE_CC": str(wrapper)})
        self.assertEqual(result.returncode, 0, result.stderr)
        for name in ["zane_defer", "zane_leaves"]:
            self.assertNotRegex(result.stdout, r"call [^\n]*@" + name + r"\(")

    def test_elif_joins_the_if_before_it(self):
        # Each way into an `elif` already determines its `~this` half, so the
        # pair is one chain, as C's `else if` is, and neither body's work is
        # made a select that every pass round the loop pays for
        # (Passes.optimized).
        for optimize in [[], ["--optimize"]]:
            ir = run(ZANEC, "--ll", *optimize, *packages("bounce"))
            self.assertNotRegex(ir, r"select i1 [^,]*, double", optimize)

    def test_an_elif_after_a_negated_test_joins_the_if(self):
        # `atMost(k, 2)` reaches LLVM as the negation of `2 < k`, and the
        # `if`'s body runs a loop; the branch on the negation is made a
        # branch on the compare before jump threading reads it
        # (Negated_branches), so the `elif` and the `else` after it do not
        # test the compare again, and neither is made a select of it.
        ir = run(ZANEC, "--ll", "--optimize", "--package", str(PERF / "stacks"))
        main = re.search(r"^define [^\n]*@zane_main\(.*?^}$", ir, re.S | re.M).group()
        tests = re.findall(r"^\s*(%[\w.]+) = icmp (?:sgt i64 %[\w.]+, 2|slt i64 %[\w.]+, 3)$", main, re.M)
        self.assertTrue(tests)
        for test in tests:
            self.assertNotRegex(main, r"= (?:and|or|select) i1 [^\n]*" + re.escape(test) + r"\b")

    def popped_heights(self, package):
        # Each pop in `zane_main` of [package]'s optimized build, at `t - 1`
        # for a height `t` that a loop carries round, as whether the block
        # that computes `t - 1` branches on its check.
        ir = run(ZANEC, "--ll", "--optimize", "--package", str(package))
        main = re.search(r"^define [^\n]*@zane_main\(.*?^}$", ir, re.S | re.M).group()
        phis = set(re.findall(r"^\s*(%[\w.]+) = phi i64 ", main, re.M))
        found = []
        for block in main.split("\n\n"):
            for minus in re.findall(r"^\s*(%[\w.]+) = add (?:nsw )?i64 (%[\w.]+), -1$", block, re.M):
                if minus[1] in phis:
                    checks = re.findall(r"^\s*(%[\w.]+) = icmp ult i64 " + re.escape(minus[0]) + r",", block, re.M)
                    branch = re.search(r"^\s*br i1 (%[\w.]+),", block, re.M)
                    found.append(bool(branch and branch.group(1) in checks))
        return found

    def test_a_popped_height_is_checked_on_the_way_into_the_loop(self):
        # The worker in `walk` pops its stack at the top of each step, at
        # `t - 1` for the height `t` that the loop carries round, and each
        # push that raises `t` is itself checked against the same count. So
        # each back edge brings `t` back within [1, count], and the loop's
        # header branches on no check of `t - 1`; the check is made once on
        # the way in (Carried_checks). tests/codegen's stackPush and
        # stackPop fixtures stop out of range in this shape.
        found = self.popped_heights(PERF / "stacks")
        self.assertTrue(found)
        self.assertNotIn(True, found)

    def test_a_pop_from_a_list_the_loop_shrinks_is_checked_in_the_loop(self):
        # stackShrink's worker removes a cell from its first list before
        # each pop, so the pop's check compares `t - 1` with a size computed
        # inside the loop, which Carried_checks takes as no bound, and the
        # check stays in the loop; the program stops out of range at a pop
        # (tests/codegen's stackShrink).
        self.assertIn(True, self.popped_heights(CODEGEN / "stackShrink"))

    def test_a_packed_sums_case_is_picked_without_a_branch(self):
        # Each health is packed as a one-byte tag and eight bytes. Its
        # payload is read beside its tag, so testing the case and the
        # payload is a select, with no branch on the tag around a load of
        # the payload (`-instcombine-code-sinking=false` in Passes.llvm_options). Tier 1 runs the optimized
        # build's passes with the same options (tiers.md tier-T2).
        ir = run(ZANEC, "--ll", "--optimize", *packages("cases"))
        # The counting loop is inlined into `zane_main`.
        main = re.search(r"^define [^\n]*@zane_main\(.*?^}$", ir, re.S | re.M).group()
        self.assertRegex(main, r"select i1 %[\w.]+, i1 %[\w.]+, i1 false")
        # No branch may test a tag, whatever sits between its load and the
        # branch: follow the comparisons and bit operations computed from a
        # tag's load (the count the cases add up is rightly tested later).
        defs = re.findall(r"^\s*(%[\w.$]+) = (.*)$", main, re.M)
        tags = {name for name, rest in defs if rest.startswith("load i8,")}
        while grown := {name for name, rest in defs
                        if name not in tags and re.match(r"(icmp|zext|trunc|and|or|xor|freeze) ", rest)
                        and tags.intersection(re.findall(r"%[\w.$]+", rest))}:
            tags |= grown
        branches = set(re.findall(r"^\s*br i1 (%[\w.$]+),", main, re.M))
        self.assertEqual(branches & tags, set())
        with tempfile.TemporaryDirectory() as work:
            exe = Path(work) / "cases"
            run(ZANEC, "--build", exe, "--optimize", *packages("cases"))
            self.assertEqual(run_program(exe, 1000), "234\n234\n")

    def test_places_and_frames_may_be_read_ahead(self):
        # The method's subject is the whole of the caller's slot, two list
        # handles, and `main`'s frame is all there once its scope is open,
        # so the loops in both read each list's count and block once. The
        # slot may be a member at any byte of a packed value, so its access
        # declares no alignment (Emit.declare_places).
        ir = run(ZANEC, "--ll", *packages("bounce"))
        self.assertRegex(ir, rf'@"bounce\$step\([^"]*\)"\(ptr nonnull dereferenceable\({TWO_HANDLES}\) %0')
        self.assertRegex(ir, r'call void @llvm\.assume\(i1 true\) \[ "dereferenceable"\(ptr %[^,]+, i64 [0-9]+\), "align"')

    def test_references_may_be_read_ahead(self):
        # An `&T` parameter names a settled owner, which stays where it is
        # for as long as the reference lives (memory.md §4.2), so the whole
        # of its slot, two list handles, is there for the call.
        ir = run(ZANEC, "--ll", *packages("borrowed"))
        self.assertRegex(
            ir, rf'(?m)^define [^@\n]*@"borrowed\$total\(&borrowed\$Field, [^"]*\)"\(ptr nonnull dereferenceable\({TWO_HANDLES}\) %0')

    def test_long_loops_lose_their_index_checks(self):
        # An optimized build emits a loop over elements twice, weighted to
        # go round 1,000 and 4 times (Emit.versioned), and IRCE splits the
        # long copy into a main loop with no checks and the iterations after
        # it, whose block names it gives (Passes.optimized): both of
        # bounce's loops, the loop in `step`, inlined into `main`, and the
        # loop in `main` itself. A plain build, whose passes have no use for
        # the copies, emits each loop once.
        ir = run(ZANEC, "--ll", *packages("bounce"))
        self.assertNotIn('!{!"branch_weights", i32 1000, i32 1}', ir)
        ir = run(ZANEC, "--ll", "--optimize", *packages("bounce"))
        selectors = set(re.findall(r"\n(main\.exit\.selector[.\w]*):", ir))
        self.assertGreaterEqual(len(selectors), 2, selectors)
        self.assertRegex(ir, r"\npostloop[.\w]*:")

    def test_short_loops_that_leave_early_are_unrolled_twice(self):
        # A counted loop that can return early and holds only arithmetic is
        # asked to be unrolled twice (Emit.unrolled): its back edge names a
        # loop node that holds `llvm.loop.unroll.count` 2, in each of
        # `escapes`' copies, the memo pass's and the plain copy. `first`'s
        # loop, which calls `sevenfold`, carries none. Optimized, LLVM
        # unrolls each copy of `escapes`' loop, so its escape test is there
        # twice as often.
        ir = run(ZANEC, "--ll", *packages("escapes"))
        bodies = {}
        for m in re.finditer(r'(?ms)^define [^\n]*@"escapes\$(\w+)\([^"]*\)([.\w]*)"[^\n]*\n(.*?)^\}', ir):
            bodies[m.group(1) + m.group(2)] = m.group(3)
        hint = re.search(r'(?m)^(![0-9]+) = !\{!"llvm\.loop\.unroll\.count", i32 2\}$', ir)
        self.assertIsNotNone(hint, "no unroll count in the plain build")
        loops = {m.group(1) for m in re.finditer(rf'(?m)^(![0-9]+) = distinct !\{{\1, {hint.group(1)}\}}$', ir)}
        for name in ("escapes.memo", "escapes.plain"):
            self.assertRegex(bodies[name], r"br label %\w+, !llvm\.loop !\d+", name)
            named = set(re.findall(r"!llvm\.loop (![0-9]+)", bodies[name]))
            self.assertTrue(named and named <= loops, (name, named, loops))
        self.assertNotIn("!llvm.loop", bodies["first"])
        tests = lambda ir: len(re.findall(r"fcmp \w+ double [^\n]*4\.000000e\+00", ir))
        # Counted in the one function that stays a call, the memo pass's
        # lookup: where `escapes` is inlined into a loop of its own, that
        # loop is itself partly unrolled (-unroll-partial-threshold,
        # Passes.llvm_options), which repeats the tests again.
        optimized = run(ZANEC, "--ll", "--optimize", *packages("escapes"))
        lookup = re.search(r'(?ms)^define [^\n]*@"escapes\$escapes\([^"]*\)\.lookup"[^\n]*\n(.*?)^\}', optimized).group(1)
        self.assertEqual(tests(lookup), 2 * tests(bodies["escapes.memo"]))

    def test_loops_that_leave_early_are_not_split(self):
        # A counted loop that can return early is weighted as going round a
        # few times (Loop_shapes.searches), so IRCE leaves it whole: `scans`'
        # partition scans, which usually stop after an element or two, get
        # none of the clones IRCE makes when it splits a loop. Unweighted,
        # IRCE split `scanUp`, and its setup cost Sort::Quick 27% more
        # instructions. bounce's loops, which never leave early, are still
        # split (test_long_loops_lose_their_index_checks).
        # A plain build weights no loop.
        self.assertNotIn('!{!"branch_weights", i32 4, i32 1}', run(ZANEC, "--ll", *packages("scans")))
        ir = run(ZANEC, "--ll", "--optimize", *packages("scans"))
        self.assertRegex(ir, r"define [^\n]*@\"scans\$quick\(")
        self.assertNotIn("loop_constrainer", ir)
        self.assertNotRegex(ir, r"\npostloop[.\w]*:")

    def test_scans_runs(self):
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "scans"
                run(ZANEC, "--build", exe, *optimize, *packages("scans"))
                self.assertEqual(run_program(exe, 1000, 3), "489875 999084\n", optimize)
                self.assertEqual(run_program(exe, 37, 1), "504434 995559\n", optimize)
                self.assertEqual(run_program(exe, 2, 1), "302264 496027\n", optimize)

    def test_escapes_runs(self):
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "escapes"
                run(ZANEC, "--build", exe, *optimize, *packages("escapes"))
                self.assertEqual(run_program(exe, 40, 20), "29 14\n", optimize)
                self.assertEqual(run_program(exe, 100, 10), "71 0\n", optimize)

    def test_bounce_runs_and_stops_out_of_range(self):
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "bounce"
                run(ZANEC, "--build", exe, *optimize, *packages("bounce"))
                self.assertEqual(run_program(exe, 20, 20, 3), "2727 963\n", optimize)
                self.assertEqual(run_program(exe, 20, 15, 3), "2268 806\n", optimize)
                result = subprocess.run([str(exe), "20", "21", "3"], capture_output=True, text=True, timeout=60)
                self.assertEqual((result.returncode, result.stdout, result.stderr),
                                 (1, "", "index out of range\n"), optimize)

    def test_a_library_constructor_takes_a_fresh_argument(self):
        # `taking$Text` copies its parameter once into the value it makes, so
        # it takes its argument (lib/cgt/regions.ml, taken_params). Its body
        # is another package's, so the program gives it a local copy that
        # takes the parameter, and calls that where it passes a fresh
        # string; a place it reads again is copied. The library object keeps
        # `Text` as it was compiled for every other caller, and `named`
        # returns its local by moving it out.
        text = STAMP + "taking$Text(%primitives$String)"
        cgt = run(ZANEC, "--cgt", *packages("takes", "taking", stamped=["taking"]))
        # Split on the field names alone: the tree's box-drawing characters
        # decode differently under Windows' code page.
        funcs = {chunk.split("\n", 1)[0].strip(): chunk for chunk in cgt.split("symbol: ")[1:]}
        self.assertIn("linkage: available", funcs[text])
        self.assertIn("> copy:", funcs[text])
        self.assertNotIn("linkage:", funcs[text + ".taken"])
        self.assertNotIn("> copy:", funcs[text + ".taken"])
        self.assertEqual(funcs["takes$main()"].count("fn: " + text + ".taken"), 1)
        # A generic constructor's instance is shared, not imported, and its
        # calls keep their signature too.
        held = STAMP + "taking$Held[%primitives$String](%primitives$String)"
        self.assertIn("linkage: shared", funcs[held])
        self.assertNotIn("> copy:", funcs[held + ".taken"])
        self.assertIn("fn: " + held + ".taken", funcs["takes$main()"])
        named = funcs[STAMP + "taking$named(%primitives$I64)"]
        self.assertIn("fn: " + text + ".taken", named)
        self.assertNotIn("> copy:", named)
        self.assertIn("> take:", named)
        with tempfile.TemporaryDirectory() as temp:
            library = Path(temp) / "taking.o"
            run(ZANEC, "--no-root", "--object", library, *packages("taking", stamped=["taking"]))
            defined = run("llvm-nm", "--defined-only", library)
            # A host object's names may carry Mach-O's `_`.
            self.assertRegex(defined, r"(?m) T _?" + re.escape(text) + "$")
            self.assertNotRegex(defined, r"(?m) [A-Z] .*\.taken$")
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "takes"
                run(ZANEC, "--build", exe, *optimize, "--link", library,
                    *packages("takes", "taking", stamped=["taking"]))
                self.assertEqual(run_program(exe, 42), "42! 42 42 n42 h42\n", optimize)
            # A tiered build's tier 1 defines its own local copy and calls it.
            exe = Path(temp) / "takes.tiered"
            flags = packages("takes", "taking", stamped=["taking"])
            run(ZANEC, "--build", exe, "--tiered", "--link", library, *flags)
            run(ZANEC, "--tier-up", f"{exe}.tier1", *flags)
            self.assertEqual(run_tiered(exe, 42), "42! 42 42 n42 h42\n")

    def test_loops_that_read_through_an_index_prefetch_ahead(self):
        # An optimized build prefetches the record `lookahead`'s loop will
        # read 32 iterations on (lib/codegen/lookahead.ml); a plain build,
        # ZANE_PREFETCH=0, and `gathers`' loop, whose body does not branch,
        # fetch nothing.
        fetch = "call void @llvm.prefetch"
        self.assertIn(fetch, run(ZANEC, "--ll", "--optimize", *packages("lookahead")))
        self.assertNotIn(fetch, run(ZANEC, "--ll", *packages("lookahead")))
        self.assertNotIn(fetch, run(ZANEC, "--ll", "--optimize", *packages("gathers")))
        off = subprocess.run([ZANEC, "--ll", "--optimize", *packages("lookahead")], capture_output=True,
                             text=True, timeout=60, env={**os.environ, "ZANE_PREFETCH": "0"})
        self.assertEqual(off.returncode, 0, off.stderr)
        self.assertNotIn(fetch, off.stdout)

    def test_prefetches_read_early_without_stopping(self):
        # The early reads of `idx` reach the 40 entries past the records'
        # end, and its own end, and stop nothing; the loop's own read of one
        # still stops the program, as the plain build's does.
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "lookahead"
                run(ZANEC, "--build", exe, *optimize, *packages("lookahead"))
                self.assertEqual(run_program(exe, 64, 64), "41280\n", optimize)
                self.assertEqual(run_program(exe, 64, 10), "7530\n", optimize)
                result = subprocess.run([str(exe), "64", "65"], capture_output=True, text=True, timeout=60)
                self.assertEqual((result.returncode, result.stdout, result.stderr),
                                 (1, "", "index out of range\n"), optimize)

    def test_prefetch_addresses_stay_small(self):
        # An index made through 30 `let`s that each double the one before
        # is small as resolved and 2^30 nodes as emitted; the prefetch is
        # given up, and the build takes no longer than any other.
        source = (FACTS / "lookahead" / "main.zn").read_text().replace("package lookahead;", "package doubled;")
        lets = "".join(f"\t\tj{k} Int = @math$bitAnd(@operators$add(j{k - 1}, j{k - 1}), Int(63));\n" for k in range(1, 31))
        source = source.replace("\t\tj Int = idx[i];\n", "\t\tj0 Int = idx[i];\n" + lets + "\t\tj Int = @operators$add(j30, Int(1));\n", 1)
        self.assertIn("j30", source)
        with tempfile.TemporaryDirectory() as temp:
            (Path(temp) / "main.zn").write_text(source)
            ir = run(ZANEC, "--ll", "--optimize", "--package", f"doubled={temp}")
        self.assertNotIn("call void @llvm.prefetch", ir)

    def test_prefetches_read_no_list_in_a_variant_case(self):
        # `payloads` reads a list held in one case of a variant only in that
        # case's arm; holding the other case, the list's handle is that
        # case's bytes, which a prefetch at the top of the loop would read.
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "payloads"
                run(ZANEC, "--build", exe, *optimize, *packages("payloads"))
                self.assertEqual(run_program(exe, 1), "17800\n", optimize)
                self.assertEqual(run_program(exe, 9), "10200\n", optimize)

    def test_loops_over_independent_walks_interleave(self):
        # Each loop of `interleaves` that looks a key up in a tree, one search
        # an iteration, is interleaved in an optimized build when nothing
        # ties its iterations together, retired in any order for a sum and in
        # iteration order for a push, a float sum, a store to `out[i]` and a
        # walk's result written over a local
        # (lib/codegen/interleave.ml); the loops whose iterations depend on
        # each other are left alone. A walk that reads its nodes through a
        # container's `[]` verb is found as one that reads a primitive list
        # is. ZANE_INTERLEAVE=0 interleaves nothing.
        def report(env):
            result = subprocess.run([ZANEC, "--ll", "--optimize", *packages("interleaves")], capture_output=True,
                                    text=True, timeout=60, env={**os.environ, "ZANE_INTERLEAVE": "1", "ZANE_INTERLEAVE_REPORT": "1", **env})
            self.assertEqual(result.returncode, 0, result.stderr)
            found = {}
            for line in result.stderr.splitlines():
                m = re.match(r"(interleaved|left alone) ([^(\s]+)", line)
                if m:
                    found[m[2]] = m[1] + (" in order" if line.endswith("retired in order") else "")
            return found
        self.assertEqual(report({}), {
            "interleaves$count": "interleaved",
            "interleaves$pushed": "interleaved in order",
            "interleaves$weighed": "interleaved in order",
            "interleaves$stored": "interleaved in order",
            "interleaves$chains": "interleaved",
            "interleaves$chained": "left alone",
            "interleaves$early": "left alone",
            "interleaves$grows": "left alone",
            "interleaves$latest": "interleaved in order",
            "interleaves$skips": "interleaved",
            "interleaves$capped": "interleaved in order",
            "interleaves$wrapped": "interleaved",
            "interleaves$lagged": "interleaved",
        })
        self.assertEqual(report({"ZANE_INTERLEAVE": "0"}), {})

    def test_interleaved_loops_compute_what_plain_ones_do(self):
        # Below 64 iterations a loop runs plain, at and above interleaved
        # (with enough data for the loops that retire in order);
        # each build prints the same, the float sum's bits included. A chain
        # with a link out of range stops the program with the plain loop's
        # message and status, after the same output.
        with tempfile.TemporaryDirectory() as temp:
            outputs = {}
            failed = {}
            for name, optimize, env in [("plain", [], {}), ("optimized", ["--optimize"], {"ZANE_INTERLEAVE": "1"}),
                                        ("off", ["--optimize"], {"ZANE_INTERLEAVE": "0"})]:
                exe = Path(temp) / name
                built = subprocess.run([ZANEC, "--build", exe, *optimize, *packages("interleaves")], capture_output=True,
                                       text=True, timeout=120, env={**os.environ, **env})
                self.assertEqual(built.returncode, 0, built.stderr)
                # 33,000 nodes are past the 512 KiB the loops that retire in
                # order need before they interleave.
                outputs[name] = [run_program(exe, 300, m, 0) for m in (10, 63, 64, 200, 1000)]
                outputs[name] += [run_program(exe, 33000, m, 0) for m in (63, 64, 3000)]
                # No nodes: every walk has no trips; one or two: a trip or two.
                outputs[name] += [run_program(exe, n, 1000, 0) for n in (0, 1, 2)]
                # The bad link is in the primitive list, which the seventh
                # loop walks first, or in the container, the twelfth.
                for broken, lines in ((1, 6), (2, 11)):
                    for m in (30, 200):
                        result = subprocess.run([str(exe), "300", str(m), str(broken)], capture_output=True, text=True, timeout=60)
                        self.assertEqual((result.returncode, len(result.stdout.splitlines()), result.stderr),
                                         (1, lines, "index out of range\n"), (name, broken, m))
                        failed[name, broken, m] = result.stdout
            for broken, m in itertools.product((1, 2), (30, 200)):
                self.assertEqual(failed["optimized", broken, m], failed["plain", broken, m])
                self.assertEqual(failed["off", broken, m], failed["plain", broken, m])
            self.assertEqual(outputs["optimized"], outputs["plain"])
            self.assertEqual(outputs["off"], outputs["plain"])
            self.assertEqual(outputs["plain"][3], "8321\n848507\n33.2463888889926\n848507\n2\n0\n20922\n8321\n200\n678\n8321\n20922\n90988\n")

    def test_programs_run(self):
        with tempfile.TemporaryDirectory() as temp:
            pool = Path(temp) / "pool.o"
            run(ZANEC, "--no-root", "--object", pool, *packages("pool", stamped=["pool"]))
            for optimize in [[], ["--optimize"]]:
                for program, link, expected in [
                    ("quiet", [], "14 1\n"),
                    ("busy", [], "44 1\n"),
                    ("idle", [], "44 1\n"),
                    ("relay", ["--link", pool], "44\n"),
                ]:
                    exe = Path(temp) / program
                    deps = ["cells"] + (["pool"] if program == "relay" else [])
                    run(ZANEC, "--build", exe, *optimize, *link,
                        *packages(program, *deps, stamped=["pool"]))
                    self.assertEqual(run_program(exe, "4"), expected, (program, optimize))

    def test_a_loop_writes_out_a_small_search_it_calls(self):
        # `find` reads a table it is given and returns from inside its own
        # loop: the loop in `main` writes it out (lib/cgt/verbs.ml, walks),
        # so `main` calls it once, outside the loop, and its function stays
        # for that call. `depth` calls itself, `spin` is given only a number,
        # which memoization may give a table, and `weighed` leaves out a
        # field whose default is long, which counts towards its size, so all
        # three stay calls.
        cgt = run(ZANEC, "--cgt", *packages("walks"))
        funcs = {chunk.split("\n", 1)[0].strip(): chunk for chunk in cgt.split("symbol: ")[1:]}
        main = funcs["walks$main()"]
        self.assertIn("walks$find(%primitives$ListRef[%primitives$I64], %primitives$I64)", funcs)
        self.assertEqual(main.count("fn: walks$find("), 1)
        self.assertEqual(main.count("fn: walks$depth("), 1)
        self.assertEqual(main.count("fn: walks$spin("), 1)
        self.assertEqual(main.count("fn: walks$weighed("), 1)
        with tempfile.TemporaryDirectory() as temp:
            for optimize in [[], ["--optimize"]]:
                exe = Path(temp) / "walks"
                run(ZANEC, "--build", exe, *optimize, *packages("walks"))
                self.assertEqual(run_program(exe, 16), "44 4 3435 120 936\n", optimize)
                self.assertEqual(run_program(exe, 64), "560 4 55251 2016 4308\n", optimize)


if __name__ == "__main__":
    unittest.main()
