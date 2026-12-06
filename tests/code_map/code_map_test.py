#!/usr/bin/env python3
"""Runs tools/code_map over the compiler itself.

tests/code_map/dune holds the tool's output on small fixtures to a golden
file. This suite checks four properties that only the real tree shows: the stage libraries
depend on each other in stage order, every OCaml `external` reaches the stub
that defines its symbol, codegen's calls into the runtime show as `emits`
edges, and the page the tool writes holds the graph. It builds the `.cmt`
files first with `dune build @check`, as `just code-map` does.
"""

import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

TOOL = "_build/default/tools/code_map/code_map.exe"


def build() -> None:
    subprocess.run(["dune", "build", "@check", "./tools/code_map/code_map.exe"], check=True)


def library(nodes: dict[str, dict], node_id: str) -> str:
    while nodes[node_id]["parent"] is not None:
        node_id = nodes[node_id]["parent"]
    return node_id


@unittest.skipIf(sys.platform == "win32", "the code map reads the runtime with clang for the host, which on Windows is not a target the runtime builds for")
class CodeMapTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        build()
        output = subprocess.run([TOOL, "--json"], check=True, capture_output=True, text=True).stdout
        graph = json.loads(output)
        cls.nodes = {node["id"]: node for node in graph["nodes"]}
        cls.edges = graph["edges"]

    def library_edges(self) -> set[tuple[str, str]]:
        return {(library(self.nodes, a), library(self.nodes, b)) for a, b, _ in self.edges}

    def test_stages_depend_in_order(self) -> None:
        pairs = self.library_edges()
        for user, used in [
            ("lib/sst", "lib/cst"),
            ("lib/tst", "lib/sst"),
            ("lib/cgt", "lib/tst"),
            ("lib/codegen", "lib/cgt"),
            ("lib/driver", "lib/codegen"),
            ("bin/zanec", "lib/driver"),
        ]:
            self.assertIn((user, used), pairs)
        for user, used in [("lib/cst", "lib/sst"), ("lib/tst", "lib/cgt")]:
            self.assertNotIn((user, used), pairs, "a stage uses a later one")

    def test_every_external_reaches_its_stub(self) -> None:
        bound = {a for a, _, kind in self.edges if kind == "external"}
        externals = [i for i, node in self.nodes.items() if node["kind"] == "external"]
        self.assertTrue(externals)
        self.assertEqual([i for i in externals if i not in bound], [])

    def test_codegen_emits_runtime_calls(self) -> None:
        emitted = {
            library(self.nodes, b)
            for a, b, kind in self.edges
            if kind == "emits" and library(self.nodes, a) in ("lib/cgt", "lib/codegen")
        }
        self.assertEqual(emitted, {"runtime"})

    def test_runtime_parts_call_each_other(self) -> None:
        calls = [(a, b) for a, b, kind in self.edges if kind == "calls"]
        self.assertTrue(any(a.split("#")[0] != b.split("#")[0] for a, b in calls))

    def test_page_holds_the_graph(self) -> None:
        with TemporaryDirectory() as directory:
            page = Path(directory) / "map" / "index.html"
            subprocess.run([TOOL, "--rev", "0123abc", "-o", str(page)], check=True)
            text = page.read_text(encoding="utf-8")
        self.assertTrue(text.startswith("<!DOCTYPE html>"))
        self.assertIn('"lib/driver"', text)
        self.assertIn('"rev":"0123abc"', text)
        self.assertNotIn("/*DATA*/", text)


if __name__ == "__main__":
    unittest.main()
