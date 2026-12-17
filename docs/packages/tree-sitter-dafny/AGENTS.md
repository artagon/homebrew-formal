# `tree-sitter-dafny` (`artagon/formal/tree-sitter-dafny`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tree-sitter-dafny.rb`)
- **Upstream:** `https://github.com/hath995/tree-sitter-dafny` (`MIT`)
- **Libraries & Assets:** `lib/libtree-sitter-dafny.{dylib,so}`, `pkgshare/src`

`tree-sitter-dafny` compiles the Dafny Tree-sitter grammar into a shared library for `tree-sitter parse` and `ast-grep --custom-languages allow`.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Upstream release pin | Upstream has no tagged releases yet | Pinned to verified commit `8085572ab23b` (`0.1.0-20260630`) with SHA-256 verification |
| Large parser compilation | `src/parser.c` is ~55.6 MB | Compiles at `-O1` (upstream sets `#pragma optimize off`) for reproducible, modest-RSS builds across macOS and Linux |
| `ast-grep` integration | Manual C compilation required | Ships `lib/libtree-sitter-dafny.{dylib,so}` exporting `tree_sitter_dafny` for `[dfy]` files (`expandoChar: _`) |
| Runtime side effects | Pure shared library | Zero network calls, zero telemetry, zero dotfile writes |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tree-sitter-dafny
```

Reference `$(brew --prefix artagon/formal/tree-sitter-dafny)/lib/libtree-sitter-dafny.{dylib,so}` in `sgconfig.yml` under `customLanguages.dafny` and invoke `ast-grep --custom-languages allow`.
Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tree-sitter-dafny`.
