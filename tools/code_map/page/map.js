// The code map's views, drawn from the graph tools/code_map writes into the
// page. Four views, each a zoom level: the libraries, one library's modules
// and C files, one module's items, and one item with what uses it and what it
// uses. The location's hash holds the node in view, so the browser's Back
// button and a copied link both work.
{
  const graph = JSON.parse(document.getElementById("graph").textContent);
  const nodes = new Map(graph.nodes.map((n) => [n.id, n]));
  const children = new Map();
  const outgoing = new Map();
  const incoming = new Map();
  const push = (map, key, value) => {
    if (!map.has(key)) map.set(key, []);
    map.get(key).push(value);
  };
  for (const n of graph.nodes) if (n.parent) push(children, n.parent, n.id);
  for (const [from, into, kind] of graph.edges) {
    push(outgoing, from, { id: into, kind });
    push(incoming, into, { id: from, kind });
  }

  const KIND_LABEL = {
    library: "library", vendored: "vendored library", module: "module",
    generated: "generated module", "c-file": "C file", stubs: "C stubs",
    function: "function", value: "value", type: "type", exception: "exception",
    external: "external", "c-function": "C function", stub: "C stub", struct: "struct",
  };
  const EDGE_LABEL = {
    uses: "uses", data: "builds or matches", type: "names type", calls: "calls",
    struct: "uses struct", external: "binds C symbol", emits: "emits a call to",
  };
  const ITEM_ORDER = ["type", "exception", "function", "value", "external", "c-function", "stub", "struct"];

  // The level of a node: libraries have no parent, modules and C files have a
  // library as parent, and items have a module or file as parent.
  const levelOf = (id) => {
    const n = nodes.get(id);
    if (!n.parent) return 0;
    return nodes.get(n.parent).parent ? 2 : 1;
  };
  const ancestorAt = (id, level) => {
    let n = nodes.get(id);
    while (levelOf(n.id) > level) n = nodes.get(n.parent);
    return n.id;
  };

  // Item edges rolled up to a level: one entry per pair of distinct nodes at
  // that level, counting the item edges between them.
  const rollUp = (level) => {
    const pairs = new Map();
    for (const [from, into, kind] of graph.edges) {
      const a = ancestorAt(from, level);
      const b = ancestorAt(into, level);
      if (a === b) continue;
      const key = a + "\n" + b;
      if (!pairs.has(key)) pairs.set(key, { a, b, count: 0, kinds: new Set() });
      const p = pairs.get(key);
      p.count += 1;
      p.kinds.add(kind);
    }
    return [...pairs.values()];
  };
  const libraryEdges = rollUp(0);
  const moduleEdges = rollUp(1);
  const edgesAt = (level) => (level === 0 ? libraryEdges : moduleEdges);

  // --- Small DOM helpers. Values from the graph only ever reach the page as
  // text, never as markup.
  const el = (tag, attrs = {}, ...kids) => {
    const e = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs)) {
      if (k === "onclick") e.addEventListener("click", v);
      else if (k === "text") e.textContent = v;
      else e.setAttribute(k, v);
    }
    for (const kid of kids) if (kid != null) e.append(kid);
    return e;
  };
  // replaceChildren would show a null as the text "null".
  const put = (parent, ...kids) => parent.replaceChildren(...kids.filter((k) => k != null));
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
  const go = (id) => { location.hash = encodeURIComponent(id); };
  const shortName = (id) => {
    const n = nodes.get(id);
    if (levelOf(id) < 2) return n.name;
    return `${nodes.get(n.parent).name}.${n.name}`;
  };
  const sourceLink = (n) => {
    if (!n.file) return null;
    const where = n.line > 0 ? `${n.file}:${n.line}` : n.file;
    if (!SOURCE.repo) return el("span", { class: "where", text: where });
    const anchor = n.line > 0 ? `#L${n.line}` : "";
    const kind = levelOf(n.id) === 0 ? "tree" : "blob";
    const href = `${SOURCE.repo}/${kind}/${SOURCE.rev || "main"}/${n.file}${anchor}`;
    return el("a", { class: "where", href, target: "_blank", rel: "noopener", text: where });
  };
  // A module named in another library's context carries its library, since
  // several libraries have a `Nodes`.
  const labelFrom = (id, here) => {
    const level = levelOf(id);
    const name = shortName(id);
    if (level === 0 || ancestorAt(id, 0) === ancestorAt(here, 0)) return name;
    return `${nodes.get(ancestorAt(id, 0)).name} · ${name}`;
  };
  const nodeButton = (id, label = shortName(id), extra = null) =>
    el("button", { class: "chip node", type: "button", title: id, onclick: () => go(id) },
      el("span", { class: "name", text: label }), extra);

  // --- The layered drawing of a graph whose edges point from user to used:
  // users sit above what they use, so the libraries read top to bottom in
  // stage order. Cycles (C files can call each other) are broken by leaving
  // out the edges a depth-first walk finds going back.
  const measure = document.createElement("canvas").getContext("2d");
  measure.font = "13px system-ui, -apple-system, 'Segoe UI', sans-serif";

  const acyclic = (ids, edges) => {
    const next = new Map(ids.map((id) => [id, []]));
    for (const e of edges) next.get(e.a).push(e.b);
    const state = new Map();
    const back = new Set();
    const visit = (id) => {
      state.set(id, 1);
      for (const b of next.get(id)) {
        if (state.get(b) === 1) back.add(id + "\n" + b);
        else if (!state.has(b)) visit(b);
      }
      state.set(id, 2);
    };
    for (const id of ids) if (!state.has(id)) visit(id);
    return edges.filter((e) => !back.has(e.a + "\n" + e.b));
  };

  const layers = (ids, edges) => {
    const forward = acyclic(ids, edges);
    const layer = new Map(ids.map((id) => [id, 0]));
    for (let changed = true, round = 0; changed && round <= ids.length; round++) {
      changed = false;
      for (const e of forward) {
        if (layer.get(e.b) < layer.get(e.a) + 1) {
          layer.set(e.b, layer.get(e.a) + 1);
          changed = true;
        }
      }
    }
    const rows = [];
    for (const id of [...ids].sort()) {
      const l = layer.get(id);
      (rows[l] = rows[l] || []).push(id);
    }
    return rows.filter(Boolean);
  };

  // Orders each row by the mean position of its neighbours in the row above,
  // then below, a few times over, which untangles most crossings.
  const order = (rows, edges) => {
    const near = new Map();
    for (const e of edges) { push(near, e.a, e.b); push(near, e.b, e.a); }
    const place = new Map();
    const index = () => rows.forEach((row) => row.forEach((id, i) => place.set(id, i / Math.max(1, row.length - 1))));
    index();
    const sweep = (row) => {
      const score = (id) => {
        const ns = (near.get(id) || []).filter((n) => place.has(n) && !row.includes(n));
        return ns.length ? ns.reduce((s, n) => s + place.get(n), 0) / ns.length : place.get(id);
      };
      const scored = row.map((id) => [score(id), id]);
      scored.sort((x, y) => x[0] - y[0]);
      return scored.map((x) => x[1]);
    };
    for (let round = 0; round < 6; round++) {
      const indices = round % 2 ? [...rows.keys()].reverse() : [...rows.keys()];
      for (const r of indices) { rows[r] = sweep(rows[r]); index(); }
    }
    return rows;
  };

  const dag = (ids, edges, onPick) => {
    const rows = order(layers(ids, edges), edges);
    const gap = 18, rowHeight = 96, boxHeight = 36, pad = 16;
    const width = (id) => Math.ceil(measure.measureText(nodes.get(id).name).width) + 28;
    const rowWidth = (row) => row.reduce((s, id) => s + width(id), 0) + gap * (row.length - 1);
    const total = Math.max(...rows.map(rowWidth)) + pad * 2;
    const pos = new Map();
    rows.forEach((row, r) => {
      let x = (total - rowWidth(row)) / 2;
      for (const id of row) {
        pos.set(id, { x, y: pad + r * rowHeight, w: width(id) });
        x += width(id) + gap;
      }
    });
    const height = pad * 2 + (rows.length - 1) * rowHeight + boxHeight;
    const most = Math.max(1, ...edges.map((e) => e.count));
    let svg = "";
    edges.forEach((e, i) => {
      const a = pos.get(e.a), b = pos.get(e.b);
      const x1 = a.x + a.w / 2, y1 = a.y + boxHeight, x2 = b.x + b.w / 2, y2 = b.y;
      const bend = Math.max(40, Math.abs(y2 - y1) / 2);
      const stroke = 1 + 3 * Math.log1p(e.count) / Math.log1p(most);
      const title = `${nodes.get(e.a).name} → ${nodes.get(e.b).name}: ${e.count} reference${e.count === 1 ? "" : "s"}`;
      svg += `<path class="e" data-i="${i}" stroke-width="${stroke.toFixed(2)}" d="M${x1} ${y1} C${x1} ${y1 + bend} ${x2} ${y2 - bend} ${x2} ${y2}"><title>${esc(title)}</title></path>`;
    });
    for (const [id, p] of pos) {
      const n = nodes.get(id);
      const style = n.kind === "vendored" || n.kind === "generated" ? n.kind : n.kind === "c-file" || n.kind === "stubs" ? "c" : "";
      svg += `<g class="n" tabindex="0" role="button" data-id="${esc(id)}"><title>${esc(KIND_LABEL[n.kind] || n.kind)}: ${esc(n.name)}</title>` +
        `<rect class="box ${style}" x="${p.x}" y="${p.y}" width="${p.w}" height="${boxHeight}" rx="6"/>` +
        `<text x="${p.x + p.w / 2}" y="${p.y + 23}" text-anchor="middle">${esc(n.name)}</text></g>`;
    }
    const holder = el("div");
    holder.innerHTML = `<svg class="dag" width="${total}" height="${height}" viewBox="0 0 ${total} ${height}">${svg}</svg>`;
    const paths = [...holder.querySelectorAll("path.e")];
    const light = (id) => paths.forEach((p) => {
      const e = edges[+p.dataset.i];
      const on = id && (e.a === id || e.b === id);
      p.classList.toggle("lit", !!on);
      p.classList.toggle("dim", !!id && !on);
    });
    for (const g of holder.querySelectorAll("g.n")) {
      const id = g.dataset.id;
      g.addEventListener("mouseenter", () => light(id));
      g.addEventListener("mouseleave", () => light(null));
      g.addEventListener("focus", () => light(id));
      g.addEventListener("blur", () => light(null));
      g.addEventListener("click", () => onPick(id));
      g.addEventListener("keydown", (ev) => { if (ev.key === "Enter" || ev.key === " ") { ev.preventDefault(); onPick(id); } });
    }
    return holder;
  };

  const legend = (kinds) => el("p", { class: "legend" }, ...kinds.map((k) =>
    el("span", {}, el("span", { class: "swatch", style: `background: var(--${k})` }), EDGE_LABEL[k])));

  // --- The views.
  const view = document.getElementById("view");
  const detail = document.getElementById("detail");
  const trail = document.getElementById("trail");

  const showTrail = (id) => {
    trail.replaceChildren(el("a", { href: "#", text: "Libraries" }));
    if (!id) return;
    for (let level = 0; level <= levelOf(id); level++) {
      const at = ancestorAt(id, level);
      trail.append(" › ", el("a", { href: "#" + encodeURIComponent(at), text: nodes.get(at).name }));
    }
  };

  const overview = () => {
    const ids = graph.nodes.filter((n) => !n.parent).map((n) => n.id);
    put(view, 
      el("h2", { text: "Libraries" }),
      el("p", { class: "note", text: "Each box is a library: an OCaml library under lib/ or bin/, or a directory of C. An arrow points from a library to one it uses, and its width grows with the number of references. Select a library to see its modules, or search for any name." }),
      dag(ids, libraryEdges, go));
    summary();
  };

  const library = (id) => {
    const ids = children.get(id) || [];
    const edges = moduleEdges.filter((e) => ids.includes(e.a) && ids.includes(e.b));
    put(view, 
      el("h2", { text: nodes.get(id).name }),
      el("p", { class: "note", text: "Modules and C files of this library. An arrow points from a file to one it uses inside the library; the panel lists the other libraries it uses and is used by." }),
      ids.length ? dag(ids, edges, go) : el("p", { class: "empty", text: "This library's code is vendored, so the map shows it as one node." }));
    describe(id);
  };

  const counts = (id) => `${(incoming.get(id) || []).length} in · ${(outgoing.get(id) || []).length} out`;

  const moduleView = (id) => {
    const items = children.get(id) || [];
    const byKind = new Map();
    for (const item of items) push(byKind, nodes.get(item).kind, item);
    const groups = ITEM_ORDER.filter((k) => byKind.has(k)).map((k) =>
      el("div", {},
        el("h3", { text: `${KIND_LABEL[k]}s (${byKind.get(k).length})` }),
        el("div", { class: "chips" }, ...byKind.get(k)
          .sort((a, b) => nodes.get(a).name.localeCompare(nodes.get(b).name))
          .map((item) => nodeButton(item, nodes.get(item).name, el("span", { class: "n", text: counts(item) }))))));
    const n = nodes.get(id);
    const empty = n.kind === "generated"
      ? "This module is generated, so the map shows it as one node. Its source is linked in the panel."
      : "This file defines nothing the map tracks.";
    put(view, el("h2", { text: n.name }), sourceLink(n),
      items.length ? el("div", { class: "groups" }, ...groups) : el("p", { class: "empty", text: empty }));
    describe(id);
  };

  const edgeList = (entries, here) => {
    if (!entries.length) return el("p", { class: "empty", text: "Nothing." });
    const sorted = [...entries].sort((x, y) => shortName(x.id).localeCompare(shortName(y.id)) || x.kind.localeCompare(y.kind));
    return el("ul", { class: "edge-list" }, ...sorted.map((e) =>
      el("li", { style: `border-left-color: var(--${e.kind})` },
        nodeButton(e.id, labelFrom(e.id, here), el("span", { class: "n", text: EDGE_LABEL[e.kind] })))));
  };

  const item = (id) => {
    const n = nodes.get(id);
    const into = incoming.get(id) || [];
    const from = outgoing.get(id) || [];
    const kinds = [...new Set([...into, ...from].map((e) => e.kind))];
    put(view, 
      legend(kinds),
      el("div", { class: "focus" },
        el("div", {}, el("h3", { text: `Used by (${into.length})` }), edgeList(into, id)),
        el("div", { class: "centre" },
          el("div", { class: "kind", text: KIND_LABEL[n.kind] || n.kind }),
          el("h2", { text: n.name }),
          el("a", { href: "#" + encodeURIComponent(n.parent), text: nodes.get(n.parent).name }),
          el("div", {}, sourceLink(n))),
        el("div", {}, el("h3", { text: `Uses (${from.length})` }), edgeList(from, id))));
    describe(id);
  };

  // The panel: the node, its source, and what it uses and is used by at its
  // own level (libraries for a library, modules for a module).
  const describe = (id) => {
    const n = nodes.get(id);
    const level = levelOf(id);
    const rolled = (pick, other) => level === 2
      ? []
      : edgesAt(level).filter((e) => pick(e) === id).sort((x, y) => y.count - x.count).map((e) =>
        nodeButton(other(e), labelFrom(other(e), id), el("span", { class: "n", text: String(e.count) })));
    const uses = rolled((e) => e.a, (e) => e.b);
    const usedBy = rolled((e) => e.b, (e) => e.a);
    put(detail, 
      el("div", { class: "kind", text: KIND_LABEL[n.kind] || n.kind }),
      el("h2", { text: n.name }),
      sourceLink(n),
      level < 2 ? el("h3", { text: `Uses (${uses.length})` }) : null,
      level < 2 ? el("div", { class: "chips" }, ...uses) : null,
      level < 2 ? el("h3", { text: `Used by (${usedBy.length})` }) : null,
      level < 2 ? el("div", { class: "chips" }, ...usedBy) : null,
      level === 2 ? el("p", { class: "note", text: counts(id) }) : null);
  };

  const summary = () => {
    const count = (kinds) => graph.nodes.filter((n) => kinds.includes(n.kind)).length;
    put(detail, 
      el("h2", { text: "The compiler's code" }),
      el("p", { class: "note", text: `${count(["library", "vendored"])} libraries, ${count(["module", "generated", "c-file", "stubs"])} modules and C files, ${count(ITEM_ORDER)} functions, types and other items, ${graph.edges.length} references between them.` }),
      el("p", { class: "note", text: "Every edge comes from the compiler's own record of what a name refers to: OCaml's typed trees, and LLVM IR and symbol tables for C, so a reference the map shows is one the code makes." }),
      legend(Object.keys(EDGE_LABEL)));
  };

  const route = () => {
    const id = decodeURIComponent(location.hash.slice(1));
    const known = id && nodes.has(id);
    showTrail(known ? id : null);
    if (!known) overview();
    else [library, moduleView, item][levelOf(id)](id);
    view.scrollTop = 0;
  };

  // --- Search: every node by name, and an item also by `Module.name`.
  const search = document.getElementById("search");
  const results = document.getElementById("results");
  const index = graph.nodes.map((n) => ({ id: n.id, label: shortName(n.id), lower: shortName(n.id).toLowerCase(), name: n.name.toLowerCase() }));
  let picked = 0;
  let shown = [];
  const rank = (q) => {
    const scored = [];
    for (const e of index) {
      let s = -1;
      if (e.name === q || e.lower === q) s = 0;
      else if (e.name.startsWith(q)) s = 1;
      else if (e.lower.startsWith(q)) s = 2;
      else if (e.lower.includes(q)) s = 3;
      if (s >= 0) scored.push([s, e.label.length, e]);
    }
    scored.sort((x, y) => x[0] - y[0] || x[1] - y[1] || x[2].label.localeCompare(y[2].label));
    return scored.slice(0, 40).map((x) => x[2]);
  };
  const highlight = () => [...results.children].forEach((li, i) => li.setAttribute("aria-selected", String(i === picked)));
  const choose = (entry) => { results.hidden = true; search.value = ""; go(entry.id); };
  search.addEventListener("input", () => {
    const q = search.value.trim().toLowerCase();
    shown = q ? rank(q) : [];
    picked = 0;
    results.replaceChildren(...shown.map((e) => el("li", { role: "option", onclick: () => choose(e) },
      el("span", { text: e.label }), el("span", { class: "kind", text: KIND_LABEL[nodes.get(e.id).kind] || "" }))));
    results.hidden = shown.length === 0;
    highlight();
  });
  search.addEventListener("keydown", (ev) => {
    if (ev.key === "Escape") results.hidden = true;
    else if (results.hidden) return;
    else if (ev.key === "ArrowDown" || ev.key === "ArrowUp") {
      ev.preventDefault();
      picked = Math.max(0, Math.min(shown.length - 1, picked + (ev.key === "ArrowDown" ? 1 : -1)));
      highlight();
    } else if (ev.key === "Enter" && shown[picked]) choose(shown[picked]);
  });
  document.addEventListener("click", (ev) => { if (!ev.target.closest(".search")) results.hidden = true; });
  document.addEventListener("keydown", (ev) => {
    if (ev.key === "/" && document.activeElement !== search) { ev.preventDefault(); search.focus(); }
  });

  if (SOURCE.rev) document.getElementById("rev").textContent = `at ${SOURCE.rev.slice(0, 12)}`;
  window.addEventListener("hashchange", route);
  route();
}
