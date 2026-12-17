# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic
Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.7.0] - 2026-12-17

Needs Agentica 0.46.0 or later.

### Changed

- **Breaking:** the server needs Agentica 0.46.0 or later (`agentica.toml` names it), for `comptime` and `@Derive` that its compiler reads and the derived methods that its outline lists. An older Agentica stops with `PKG-AGENTICA-TOO-OLD`. The VS Code extension checks the same version, and CI runs on Agentica 0.46.0.

### Added

- Completion offers the methods that a struct derives with `@Derive(...)`: those of a value after `user.`, and those of the type after `User.`, `Orm.User.` and `Box[Int].` (#54).
- Completion follows qualified paths through imported files and their module blocks, including the fields of an `Orm.Outer.Member` value and the variants after `Lib.Shape.`. Only the public names of a module are offered after its name.
- Completion after the name of a `module` or `host module` block (`Gpu.`) offers what it declares, and document symbols list the declarations of the block below it.
- The name of a `comptime for` is offered in its body, `std/derive` is offered in the path of an import, and `comptime` is a keyword that a rename refuses as a new name.
- The Neovim setup (`editors/nvim/agentica.lua`) turns on native completion, shows the nvim-cmp alternative and how to pin the `agentica` binary.

## [0.6.0] - 2026-11-30

Needs Agentica 0.40.0 or later.

### Changed

- **Breaking:** the server needs Agentica 0.40.0 or later (`agentica.toml` names it), for the lines that start with `|>` that its compiler reads and `agentica fmt` writes. An older Agentica stops with `PKG-AGENTICA-TOO-OLD`. The VS Code extension checks the same version, and CI runs on Agentica 0.40.0.

### Fixed

- Completion on a pipe step that is still being typed (`|> dou`, `x |> dou`, a bare `|>`) offers the names of the program: the step is repaired as a call, or dropped, before the compiler reads the line.
- `std/utc`, removed in Agentica 0.40.0, is no longer offered in the path of an import.

## [0.5.0] - 2026-11-25

Needs Agentica 0.38.0 or later.

### Changed

- **Breaking:** the server needs Agentica 0.38.0 or later (`agentica.toml` names it), for the safe navigation `o&.name` that its compiler reads. An older Agentica stops with `PKG-AGENTICA-TOO-OLD`. The VS Code extension checks the same version.

### Added

- Completion and signature help after `o&.` (safe navigation, Agentica 0.38.0): the members and methods of the type inside the Optional, also on a line that does not parse yet. Hover works after `o&.`.
- The VS Code extension bundles the language server and installs Agentica Language for syntax highlighting. It
  finds Agentica on `PATH` and in `~/.local/bin` on macOS, or uses the absolute path in
  `agentica.server.agenticaPath`. The `agentica.server.path` setting still selects a custom server.

## [0.4.0] - 2026-11-16

Needs Agentica 0.33.0 or later.

### Changed

- **Breaking:** the server needs Agentica 0.33.0 or later (`agentica.toml` names it), for `agentica lint`, the method forms of the builtin catalog and the questions that completion, signature help and rename ask. An older Agentica stops with `PKG-AGENTICA-TOO-OLD`.

### Added

- `textDocument/signatureHelp`: the signature of the function being called (of the program, an imported module or a builtin) and the active parameter, by commas or by the name of an argument.
- `textDocument/codeAction`: quick fixes for `LINT-BOOL-COMPARE` and `LINT-TO-S-CONCAT`, from `agentica lint` on the text of the buffer.
- Completion of the names of the program (declarations, imports, parameters and variables), of the methods of a value (`xs.`), the fields of a struct, the variants of an enum, the exports of a module, and of the `std/` modules and project files in the path of an import. A line that does not parse yet is cut at the cursor for the question to the compiler. An import path completes only inside the workspace.
- A name inside the `#{}` of a string has hover, definition and references, like any name in code.
- Formatting sends a buffer of more than 1 MiB to `agentica fmt` in pieces and reads its output as it comes.
- `textDocument/rename` and `textDocument/prepareRename`, from the declaration and uses that `agentica refs` finds. A rename also edits the name in `import {…}` lists. It is refused, with a reason that prepareRename also gives, for a builtin, a program with an error in a function, with a new name that does not suit the kind of name, or of a public name that another file of the workspace writes, is refused with a reason.
- A file with errors in several functions publishes the diagnostic of each function that does not check, the first problem of the check first, not only the first problem.
- `textDocument/formatting` runs `agentica fmt` on the text of the buffer, in the folder of the file, and answers one edit for the whole document; no edits for text that is formatted already or does not parse. The server advertises `documentFormattingProvider`.
- `true`, `false`, `nil` and `extern` are keywords: no hover, definition or references query for them.
- Scenarios for the symbols and hover of the functions of an `extern module`.
- Completion and hover of builtin types, such as `File.Info`, `JSON.Value` and `Error`, from Agentica 0.32.0 on:
  completion offers them as types and hover shows their declaration with fields or variants. Older releases work as
  before.

### Fixed

- Rename leaves a name or a `}` in a comment of a multi-line import list alone, and matches the module of an import by its path, not its last name (`geo/lib` is not `lib`).
- prepareRename answers null for a word that names nothing, not an error.
- The time given to `agentica fmt` grows with the size of the buffer up to two minutes.

## [0.3.0] - 2026-11-13

Needs Agentica 0.31.0 or later.

### Changed

- **Breaking:** the server needs Agentica 0.31.0 or later: its sources use `private` instead of `export`, `JSON.Value`
  and `File.Handle`, and the `Error` record of a failed Result, which older releases do not have. `agentica.toml` names
  the version (`agentica = "0.31.0"`), so an older Agentica stops with `PKG-AGENTICA-TOO-OLD`.
- CI runs on Agentica 0.31.0.

### Added

- The scenarios that save, close or type in an imported file wait for the publish of the file they assert on, not for
  a count of publishes of any file, so a loaded machine no longer ends the session before the importer is checked
  again (#22).
- Scenarios for one-line defs, guards, named arguments, `private` and private fields (symbols, definition and
  diagnostics), the nested builtin name `JSON.Value` in the signature of a hover, and the `Error` methods (#26).

## [0.2.0] - 2026-11-12

Needs Agentica 0.30.1 or later.

### Changed

- **Breaking:** the server needs Agentica 0.30.1 or later: it uses `Process.Options` (0.29.0) and `Logger.Level` and
  `Logger.Event` (0.30.0), which older releases do not have. It also compiles with the current development version of
  Agentica, which names builtins only by their Ruby form (`start_with?`, `include?`, `strip`) and refuses a method call
  after the `end` of a `do` block.
- CI runs on Agentica 0.30.1 and installs it with `agentica-lang/setup-agentica`.

### Fixed

- Completion after a family name such as `OpenSSL.Digest.` offers its members.

### Added

- Scenarios for the completion and hover of `OpenSSL.Digest` (a family since Agentica 0.27.0).
- Scenarios for the completion and hover of `Math` (a module since Agentica 0.23.0) and of the methods `n.abs` and
  `x.round`.

## [0.1.0] - 2026-10-30

Needs Agentica 0.18.0 or later (`Analysis.entry` and `Analysis.adopt` came in 0.14.0, agentica-lang/agentica#764).

### Changed

- The cache of `std/analysis` is shared between the tasks in an `ATS` table of entries by file, instead of being passed
  along with one session: checks of different files run at once (at most 4), and a definition, references or hover
  request starts from the entry that the checks left for its file. The entries of closed files are dropped.
- CI and the docs need Agentica 0.18.0. **Breaking:** the sources use `Optional` (`Map.get` and `String.index_of` give
  one), which Agentica 0.17.x does not have, and `Bytes` (`s.bytes`, `IO.read_bytes`, `String.from_bytes`,
  `Digest.sha256_hexdigest`), which Agentica 0.14.0 to 0.16.x do not have.
- The launchers no longer pass `--allow-run`, which Agentica removed in 0.9.0 (programs may start processes by
  default). **Breaking:** the launchers need Agentica 0.11.0 (they fail on versions before 0.9.0).
- An `agentica.toml` with `[style]` (`blank_line_after_end`, `max_line_width = 119`) sets the layout of the sources.

## [0.0.2] - 2026-10-22

Needs Agentica 0.8.1 or later.

### Added

- Windows: `bin\agc-lsp.bat` starts the server with `cmd.exe`, and the VS Code extension runs the command through
  `cmd.exe` there. CI runs a whole session (initialize, shutdown, exit) through the `.bat` on `windows-latest` with the
  `windows-x86_64` release of agentica.
- File URIs and root paths with a drive letter (`file:///c%3A/dir/a.agc`, `C:\dir`) are read as the path
  `c:/dir/a.agc` (lower case drive letter, `/` for `\`) and written back that way, so imports and `agentica.toml`
  resolve on Windows.
- `AGC_LSP_CACHE` names the cache folder of the launcher on every system.
- `bin/prepare.agc`, an Agentica program that holds the launch logic of both launchers: the cache key, the cache
  folder of each system (`%LOCALAPPDATA%\agc-lsp` on Windows) and the pruning.
- Find references (`textDocument/references`): the uses of a name in the buffer and the files it imports, with the
  declaration unless `context.includeDeclaration` is false.
- Workspace symbols (`workspace/symbol`): where a name is declared in the `.agc` files below the workspace folder and
  in the open documents. The name must be written in full (no prefix or fuzzy match); an empty query or a client
  without a workspace folder gets an empty list.
- Hover on a function, struct, enum, variant, field or constant shows its signature and its `##` doc, then the type of
  the expression.
- Hover and go to definition on a type name in a signature, a field or a type argument, also through an import
  (`Models.User`), with the declaration and its doc (sonic182/agentica#531).
- Hover on a method call shows the one builtin it is, instead of every builtin with that name; the catalog still
  answers when the function has an error. A builtin is also shown from the program when the catalog cannot be loaded.
- Go to definition on a local, a parameter, a loop name and a pattern name.
- Definition and hover answer in the functions that check while another function has an error, and on the names that
  resolve in a function with an error.
- Typing in a file, and closing it with unsaved text, checks again the open files whose error points into it.

### Changed

- The checks and the queries run in-process with `std/analysis`, over one session that holds the text of every open
  document, instead of starting `agentica` for each. An unsaved change in an imported file is seen by the files that
  import it. Checks run one at a time and a check refreshes the session for its file; the refreshed session is kept
  only when no document changed meanwhile.
- Workspace symbols search the open documents as the editor shows them, besides the files on disk.
- `bin/agc-lsp` compiles the server once into `${XDG_CACHE_HOME:-$HOME/.cache}/agc-lsp` (`%LOCALAPPDATA%\agc-lsp` on
  Windows), named by the version of agentica and the text of `src/*.agc`, and runs the compiled program, which starts
  in a few tens of milliseconds instead of about 3 s. A server that does not compile prints the error of agentica and
  exits with status 1. Starts at the same time may both compile; the program is moved into place with `Path.rename`,
  which is atomic and never replaces a file, so one wins, the other uses it, and a program that exists is complete. A
  file system that cannot do that rename (some network homes) makes the launcher fail with an error that suggests
  `AGC_LSP_CACHE` on a local disk.
- `--agentica PATH` names only the binary that prints the catalog of builtins.
- CI and the docs need Agentica 0.8.1.
- A module without `main` is checked in one run (sonic182/agentica#516, #525).

### Removed

- The second check with a stub `main` appended to a module.
- The deadline of 10 s for a check or a query, the limit of 4 checks at once (checks run one at a time) and the
  processes that ran `agentica check`, `type-at`, `refs`, `outline` and `symbol`.

## [0.0.1] - 2026-10-21

First release. Needs Agentica 0.7.0 or later.

### Added

- JSON-RPC over stdio with `Content-Length` framing: `initialize`, `shutdown`,
  `exit`; positions in UTF-16, or code points when the client offers `utf-32`.
- Diagnostics of the editor's buffer (full sync) from `agentica check --stdin`,
  200 ms after the last change; at most 4 checks at once, stale ones cancelled.
- Errors in an imported file or in `agentica.toml` shown at the start of the
  file, with `relatedInformation` pointing into that file; saving a file checks
  again the open files whose error points into it.
- Modules without `main` are checked with a stub `main` appended, until
  `agentica check` stops requiring it (sonic182/agentica#516).
- Hover and completion of the builtins from `agentica --json help`.
- Hover with the type of the expression, go to definition (`type-at`) and
  document symbols (`outline`); at most 4 queries at once, a newer request
  supersedes the older one, `$/cancelRequest` is honoured.
- Logs to stderr, the editor (`window/logMessage`) and an optional file, each
  with its own level.
- The `bin/agc-lsp` launcher, a Neovim 0.11+ config and a minimal VS Code
  extension (same version as the server).

[unreleased]: https://github.com/agentica-lang/agc-lsp/compare/0.7.0...HEAD
[0.7.0]: https://github.com/agentica-lang/agc-lsp/compare/0.6.0...0.7.0
[0.6.0]: https://github.com/agentica-lang/agc-lsp/compare/0.5.0...0.6.0
[0.5.0]: https://github.com/agentica-lang/agc-lsp/compare/0.4.0...0.5.0
[0.4.0]: https://github.com/agentica-lang/agc-lsp/compare/0.3.0...0.4.0
[0.3.0]: https://github.com/agentica-lang/agc-lsp/compare/0.2.0...0.3.0
[0.2.0]: https://github.com/agentica-lang/agc-lsp/compare/0.1.0...0.2.0
[0.1.0]: https://github.com/agentica-lang/agc-lsp/compare/0.0.2...0.1.0
[0.0.2]: https://github.com/agentica-lang/agc-lsp/compare/0.0.1...0.0.2
[0.0.1]: https://github.com/agentica-lang/agc-lsp/releases/tag/0.0.1
