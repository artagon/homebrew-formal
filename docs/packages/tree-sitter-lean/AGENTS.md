# `tree-sitter-lean` (`artagon/formal/tree-sitter-lean`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tree-sitter-lean.rb`)
- **Upstream:** `https://github.com/Julian/tree-sitter-lean` (`MIT`)
- **Libraries & Assets:** `lib/libtree-sitter-lean.{dylib,so}`, `pkgshare/src`

`tree-sitter-lean` compiles the Lean 4 Tree-sitter ABI 15 grammar into a shared library for `tree-sitter parse` and `ast-grep --custom-languages allow`.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Upstream release pin | Upstream has no tagged releases yet | Pinned to verified commit `eb87b4b1387e` (`0.2.0-20261201`) with SHA-256 verification |
| `ast-grep` integration | Manual C compilation required | Ships `lib/libtree-sitter-lean.{dylib,so}` exporting `tree_sitter_lean` (`expandoChar: _` — never `µ`, which `scanner.c` rejects, and never `μ`, which collides with Mathlib measures) |
| Runtime side effects | Pure shared library | Zero network calls, zero telemetry, zero dotfile writes |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tree-sitter-lean
```

Reference `$(brew --prefix artagon/formal/tree-sitter-lean)/lib/libtree-sitter-lean.{dylib,so}` in `sgconfig.yml` under `customLanguages.lean` and invoke `ast-grep --custom-languages allow`.
Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tree-sitter-lean`.
