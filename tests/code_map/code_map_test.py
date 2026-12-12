#!/usr/bin/env python3
"""Runs tools/code_map over the compiler itself.

tests/code_map/dune holds the tool's output on small fixtures to golden
files, among them its match-site list and default-arm report; `just
check-match-sites` runs those two on the real tree. This suite checks the properties that only the real tree shows: the
stage libraries depend on each other in stage order, every OCaml `external`
reaches the stub that defines its symbol, codegen's calls into the runtime
show as `emits` edges, a name brought in by `include` keeps its references,
`--include-tests` maps tests/ without its fixtures, and the page the tool
writes holds the graph. It builds the `.cmt` files first with `dune build
@check`, as `just code-map` does.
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


@unittest.skipUnless(sys.platform.startswith("linux"), "the code map runs on Linux only")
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

    def test_include_follows_the_included_module(self) -> None:
        # Diagnostic's `include Report` brings `position` in under a fresh
        # identifier; the reference still reaches Report.
        self.assertIn(
            ["lib/diagnostic/Diagnostic#v:render_in", "lib/diagnostic/Report#v:position", "uses"],
            self.edges,
        )

    def test_include_tests_maps_tests_but_not_fixtures(self) -> None:
        output = subprocess.run(
            [TOOL, "--include-tests", "--json"], check=True, capture_output=True, text=True
        ).stdout
        libraries = {node["id"] for node in json.loads(output)["nodes"] if node["parent"] is None}
        self.assertIn("tests/runtime", libraries)
        self.assertEqual([lib for lib in libraries if "/fixtures" in lib], [])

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
