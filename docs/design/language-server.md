# The language server

`zanec --lsp` is the compiler's language server: an editor starts it and
talks to it in the Language Server Protocol over the server's standard input
and output. The server answers from the compiler's own front end, parsing,
desugaring and semantics, so an editor shows the same problems a build
reports and resolves each name the way semantics resolves it.

An editor normally starts `zane lsp`, which runs the project's compiler as
`zanec --lsp --zane ZANE` (zane's
[`cli.md`](https://github.com/zane-lang/zane/blob/main/docs/design/cli.md)
§2.8). The Neovim client is the
[`zane-nvim`](https://github.com/zane-lang/zane-nvim) plugin.

The server offers:

| Request | What the server answers |
|---|---|
| Diagnostics | Every problem semantics reports, published as the user types |
| Hover | An identifier's declaration: a verb's signature, a type's definition, a local's type, with the `///` documentation before the declaration; for an intrinsic, its signatures and its description (lsp-D17) |
| Go to definition | Where the identifier's target is declared, for the overload a call resolved to |
| Go to type definition | The declaration of a value's type |
| Find references | Every use of the target, across the files and builds of the project |
| Rename | An edit of each use's identifier |
| Document symbols | The declarations of a file, with a type's fields and cases under it |
| Completion | The fields, cases, enum maps and methods after `.` and `:`, the members of a type after `Type.` (lsp-D22), the intrinsic namespaces after `@` and their names after `@namespace$`, the members of a package after `pkg$`, the packages and members an import may name (lsp-D20), and the names in scope elsewhere; the overloads of an identifier share one item (lsp-D23) |
| Semantic tokens | The kind of each identifier, which Tree-sitter cannot tell from syntax alone; intrinsics get none (lsp-D13) |

The code lives in `lib/language_server/`; semantics records what the server
reads in `lib/tst/model/uses.ml` and `lib/tst/index.ml`.

---

## 1. Decisions

**lsp-D1. The server is part of `zanec`.** A program runs it as `zanec --lsp`.
A server in its own binary would carry a second copy of the front end, and
a project pinned to one compiler release would need the server of that same
release; inside `zanec`, the pin that picks the compiler picks the server
too.

**lsp-D2. Editors start `zane lsp`.** `zane lsp` finds the compiler of the
project the editor starts it in, as `zane check` does, and runs
`zanec --lsp --zane ZANE` with its standard input and output, `ZANE` being
the path of that `zane`. Outside any project it runs the newest installed
compiler. `zanec --lsp` with no `--zane` also works, for an editor that names
the builds itself (lsp-D3).

**lsp-D3. A project's builds come from `zane builds`.** For each project the
editor opens, the server runs `zane builds` in the project's root. It prints
the builds `zane check` checks, each with the label `zane check` shows and
the compiler flags it passes. So the server sees a project's packages,
imports and dependencies exactly as a check does, and it interprets no
manifest itself. An editor without `zane` can name the builds instead, in the
`initialize` request:

```json
{"initializationOptions": {"builds": [{"label": "bin/app/", "flags": ["--root", "--package", "app=/p/bin/app"]}]}}
```

The server lists a project's builds again when what `zane builds` read
changes on disk: the project's `zane.coda` or `zane-lock.coda`, a `package.coda`, or
the directories in `lib/`, `bin/` and `test/`. So a new package can be
imported once its first source file is saved. The same holds for the projects it
depends on, whose packages may lie in a directory the user edits. The server
compares these files and directories with its last reading of them when the
editor opens or saves a document or reports a change on disk, and before a
rename when the editor does not report such changes. When `zane builds` fails,
the server keeps the previous builds, and runs it again after the next such
change. A new list starts every build of the project afresh, its C code
included (lsp-D12), and clears the problems of files that no build holds any
more.

**lsp-D4. A file is checked in the first build that holds it.** A build holds a
file when one of its `--package` directories is the file's directory. A
library file appears in the library build and in every program's build, and
the library build comes first, so a library's problems show once. A file
that no build holds, such as a file outside every project, gets its syntax
errors and its document symbols, and nothing that needs semantics.
The server compares directories by their real paths, without symbolic
links, but each URI it sends names a file under the editor's spelling of its
directory. So the editor matches a diagnostic or a location to its document
even when it opened the project through a link, as macOS's `/var` links to
`/private/var`.

**lsp-D5. Semantics records each name it resolves.** When the server asks, a
check records every use of an identifier: its span, its target (a declaration, a
field or case, an enum member, a local, a type parameter, a package or an
intrinsic) and whether the use declares the target. Semantics already
resolves each identifier, and the record is taken where semantics resolves
it, so the server never runs a second resolver. A build records nothing, and
pays nothing for the record. A speculative check (semantics.md §3), such as
pass 4 looking identifiers up ahead of pass 5, records nothing, since pass 5
records those uses when it resolves them. The same record holds what a check found where
a completion wrote its placeholder (lsp-D8). `Index` turns the record into what
the server reads: a description of each declaration, the type of each field, and the
members and names a completion offers.

An identifier before the `.` of a declaration, `Box` in `Box.label
String("box");` or `Shape` in `Shape.label String;`, is a use of the type or
kind it names. The requirement `Int area(this Shape);` also writes `Shape`,
where a type stands. There the checker makes a parameter that stands for the
type satisfying `Shape`, and `Uses.stands_for_kind` makes each use of that
parameter a use of `Shape`'s declaration.

**lsp-D6. A generic body that nothing instantiates is still answered.**
Semantics types every generic verb's body once where it is declared, with
each type parameter as a veiled type, and once per instance (semantics.md
sem-D12). For a body that nothing instantiates, the declaration-site check
records the uses, which are the server's for that body. For an instantiated
body, the instances record the uses, and the declaration-site check records
none, so no use is counted twice. The same holds for a parameterized
package (sem-D15). Passes 1 to 4 record the uses in its declarations for the
package itself and for each instance. In pass 5 its own check records the uses
in its bodies and constants when the build holds no instance of it, and the
instances record them otherwise. A
completion in such a file reads the names of the copy whose check met the
placeholder (`Index.build`).

A use of the package's own parameter, `App` in `package clap[App AppKind];`,
names one target whichever check records it. In an instance's check, `App`
stands for the instance's argument, which is concrete or, in `plugingui[App]`,
another package's parameter. So each file also keeps the parameters of its
package's header by name (`Env.file.header`), an instance's file those of the
package it is an instance of, and `Uses.parameter` records the parameter that
the header declares. Every file of the package repeats the header, so the
parameter is declared once per file: go to definition lists each header, and a
rename edits them all. Pass 1 records those declarations for the package
itself and not for its instances. Several instances record the same use at the
same span, and the server answers it once (`Features.uses_of_key`).

`AppKind` in each file's header is a use of the kind `AppKind` too. The
scope of the first file determines what `AppKind` names, and
`Assembly.package_params` compares the other files' headers with the first by
text, so a file may repeat `AppKind` without importing it. Pass 3 therefore
resolves each repeated `AppKind` in the first file's scope
(`Type_decls.resolve_headers`), which records the use and reports nothing: a
rename of `AppKind` edits every header, and the headers stay equal.

**lsp-D7. A document that does not parse keeps its last parse.** While the user
types, a file is often not valid Zane. Its build then reads the file's last
text that parsed, so every other file keeps its answers, and the document
shows its parse diagnostics alone: the first syntax error in each declaration
that does not parse, and how each that does misplaces a `;`. Each answer about the
document moves the spans of the last parse onto the current text, by the edit
between the two texts: a span before the edit stays, a span after it moves by
the edit's length, and a span inside it has no place in the current text and
is dropped. The outline is the exception: it needs no build, so it reads the
current text past its syntax errors and lists every declaration that parses,
up to a `{` that is never closed, after which everything reads as its body.

**lsp-D8. Completion writes a placeholder at the cursor.** To learn what may
stand at the cursor, the server writes a placeholder identifier there and
checks the build. When the check reaches the placeholder it records what it
found: after `.`, `:` or `!`, the type of the value before it, which a
method name after `subject:@namespace$` records too; after `Type.`, that
type; in a type, the type parameters in scope; after a package's qualifier, as
in `math$`, the package; elsewhere, the locals in scope and the file's package.
The server offers that type's members, the type parameters with the file's
types, the package's members, or the locals with the file's declarations and
imports. After `!` it offers the `mut` methods and after `:` the others, as
the checker requires, and a method of any subject only where the file's
package declares it or an import brings it (functions.md §6.1). lsp-D17 says how
the intrinsic namespaces use what the check records. When the
text with the placeholder does not parse, the server tries again with the
placeholder closed into a statement, and offers nothing when no attempt
parses. This check stops after pass 5, since the analyses after it only
report problems, which a completion does not read.

**lsp-D9. Positions count UTF-8 bytes when the editor allows.** The protocol
counts a position's character in UTF-16 code units unless the client offers
another encoding. The server chooses UTF-8, which the compiler's spans count,
when the client offers it, and converts each position otherwise.

**lsp-D10. One thread reads, and the main thread answers in order.** A reader
thread takes each message off standard input and queues it. The main thread
handles the queued messages in the order they came; before a request it
brings every build the request reads up to date, so an answer always reflects
the edits before it. A burst of edits costs one check, after the last of them.
A completion is the exception: it checks the build itself, with its placeholder
in the text (lsp-D8), so the server answers it before the check of the edit.
Where no text with the placeholder parses, a completion of an identifier reads
the names of the build's last check, and the server first checks a build that
the edit changed.

**lsp-D11. The protocol is handled in the server itself.** The server reads and
writes JSON with `yojson` and frames the messages itself; it needs a small
part of the protocol, and a library of the protocol's types would add more
code than the server has.

**lsp-D12. C code compiles once per build.** A package's C changes the meaning
of its foreign declarations, and compiling it takes much longer than a check.
The server compiles a build's C the first time it checks the build, again
when the build reaches other packages (lsp-D19), and again after a `.c`
file, a `.h` file or the `package.coda` of one of the build's
packages changes on disk, never on an edit to a Zane file.

**lsp-D13. Semantic tokens mark identifiers only.** Tree-sitter highlights
keywords, literals, comments and punctuation from syntax alone. What syntax
cannot show is what an identifier names: a type, a function, a method, a
field, a parameter, a local, an enum member or a package. The server's tokens
mark only those, with `readonly` on a constant. An intrinsic gets no token:
its leading `@` shows in the syntax, so the Tree-sitter query colors its
namespace as a builtin module and its name as a builtin type, function or
constant. A server token would cover the query's color only while the
server's analysis matches the text, and an edit inside an intrinsic drops
that token until the source checks again, which made the color flicker.

**lsp-D14. Rename edits identifiers the project declares.** A rename edits each
use whose text is the old name, so an import that names the target under
another spelling keeps that spelling. The server refuses to rename:

- an intrinsic, and a declaration of a dependency outside the project;
- a package, which its manifest names;
- `this`, an operator, a subscript, a flip or a constructor without a
  name, which have no identifier of their own (a named constructor, such as
  `Point.zero`, renames like a function);
- to a name of the other case, since an identifier's case marks a type or a
  value (spec `lexical.md` §3);
- while a build's last check failed, or while a use in a file that does not
  parse has no place in the current text, since the edits could miss a use;
- a parameter of a parameterized package while a file of the package does not
  parse, or while every build that holds the package reports a problem in its
  files. Every file of the package may use the parameter, and where the
  checker reports a construct, it may record none of the identifiers inside.

For an editor that does not report changes on disk, the server checks every
build again before a rename, so that the edits cover a file created or changed
outside the editor.

A new name that clashes with another declaration is the next check's to
report.

**lsp-D15. A problem without a span goes where an editor shows it.** A problem
about a file, such as a file that names the wrong package, goes on the
file's first line. A problem about a directory or about the build's flags
has no file, and goes to the editor as a message.

**lsp-D16. The Neovim client is `zane-nvim`.** The plugin configures
`vim.lsp.config("zane")` to run `zane lsp` in the nearest directory above the
file that holds `zane.coda`, and enables it once `zane` is on `PATH`.

**lsp-D17. Intrinsics are answered from a table, as declarations are from
source.** An intrinsic has no source, so no `///` comment precedes it.
`Intrinsics` lists the names a program writes in each namespace, with their
signatures, and `Intrinsic_docs` holds a description of each, keyed by its
spelling, as `@math$sqrt`. A hover on an intrinsic shows its signatures, each
with its parameters' names, and that description. A signature shows only the
parameters a call writes: the checker supplies the last parameters of a
worker, of `start`, and of a `fill` or `map` that passes positions, and no program writes
them. A completion item carries the same signatures (lsp-D23) and description.

Completion reads an intrinsic's place from the text before the cursor: `@`
offers the namespaces, `@namespace$` the namespace's names, and
`@namespace$Type.` the type's named constructors. A name after `:` or `!`
before the `@` is a method's, and the server offers the methods whose subject
takes the value before it: after `!` the `mut` methods, after `:` the others, as
the checker requires. Where the check finds a type at the cursor, the
server offers only types.
A unit test checks that each intrinsic has a description, and that the table
describes nothing else.

**lsp-D18. An editor shows package names without stamps.** Semantics names a
dependency's package with its stamp, as `v1.0.1%3f9a1c02b7e4d6a8%math`
(separate-compilation.md sep-C6). A hover, a completion item's detail and documentation, a
diagnostic and a problem sent as a message (lsp-D15) name the package `math`,
as a build's messages do. When one text
names two versions of a package, both stamps stay, so the reader can tell the
versions apart. The text of an internal compiler error keeps its stamps, since
users paste it into bug reports.

**lsp-D19. An edit costs only what it changes.** The user waits for the server
after each edit, so the server leaves out work whose result it already has:

- **Syntax errors come first.** The server parses the edited document and
  publishes its syntax errors, or their removal, before it checks the build. A
  document that parses again shows the problems of the last check, moved onto
  the current text (lsp-D7), until the next check ends.
- **An unchanged build is not checked.** A build reads a document's last text
  that parsed (lsp-D7). When an edit leaves that text as it was, as an edit
  that breaks the syntax does, and then the edit that undoes it, the last
  check still holds and the server runs none. For an editor that does not
  report changes on disk, opening or saving a document always checks its
  build again, which reads the other files as they are then.
- **A build holds the packages it reaches.** `zane builds` lists every package
  that a build may import, so that an import the user adds finds its package.
  The server checks the packages the build reaches through imports, as `zane
  check` does ([`separate-compilation.md`](separate-compilation.md) sep-C13),
  and also each listed package with a file open in the editor. When an edit
  makes a build reach other packages, the server compiles the build's C again
  (lsp-D12).
- **A file is parsed once.** The server keeps the tree of each file it has read,
  and parses a file again only when its text changes.

**lsp-D20. An import is completed from the build's flags.** An unfinished
import seldom parses, and the packages a file may import do not depend on its
text, so the server reads the import from the characters before the cursor.
After `import` or `export` it offers the import paths of the file's package:
the keys that `--import` gives it, or the names of the build's other packages,
without its root, when the build gives no keys. It offers a dependency's package by its whole path,
`std.math`, which an editor also finds by typing `math`; after `std.` it offers
`math`. After `std.math$`, and in the list of members that may follow, the
server offers the public members of the package that an import may name; an
export line names no member. A check
reads only the packages that imports reach (lsp-D19), so the server checks the
file with an import of the whole package in place of the unfinished import. An
import with arguments, `import box[Int]$`, offers the signatures of that instance.
A name that two packages share imports neither, so the server offers neither.

**lsp-D21. A method of any subject sorts last.** A method such as
`Unit register(this T Type)` is offered on every value, and sorted by name alone it
would stand between the methods of the value's own type. Each member's
`sortText` places the methods whose subject is a type parameter after the
fields, cases, enum maps and methods of the value's type, and orders each of the
two groups by name.

**lsp-D22. `Type.` offers every member written after a type.** After `Synth.` the
server offers an enum's members, a variant's cases, and the type's associated
members (types.md §3.4): its constants, its associated functions, its named
constructors and its aliases. It leaves out a member whose name starts with `_`
outside the package that declares the member. Where the grammar takes only a
type, as in `Int f(a Synth.|)`, it offers the aliases alone. After a type parameter,
the `T` of `T Named`, it offers the members that `Named` requires, since a generic
body reaches no others (generics.md §3.8). An instance's check binds `T` to the
instance's argument, so the probe records the parameter in place of that argument.

**lsp-D23. The overloads of an identifier share one completion item.** Every overload
of `add` inserts the text `add`, and the checker chooses the overload from the
arguments the program writes afterwards, so one item per overload would offer
the same edit several times. The server merges the functions, methods or
constructors that have one name into one item. The item's detail is the first
signature and the number of the others, `(+2 more)`, and its documentation lists
every signature. The signatures stand in the order of their text, after those of
the value's own type where some overloads take any subject (lsp-D21). Only the
overloads that may stand at the cursor count: after `!`, the item for `add`
leaves out an `add` that is not `mut`. The merged item sorts where the first of
its overloads does, so a method with an overload for the value's own type stands
among that type's methods. An intrinsic type's item lists the type's constructors
in the same way.

---

## 2. Testing

`tests/lsp/lsp_test.py` starts `zanec --lsp` and drives it with the client in
`tests/lsp/client.py`, against the project in `tests/lsp/fixtures/project/`:
a library package and a program that imports it. The tests give the builds in
the `initialize` request (lsp-D3), or list them with a stand-in for `zane`, so
they need no `zane`. `just test-compiler` runs them.
