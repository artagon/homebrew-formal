# `tree-sitter-tlaplus` (`artagon/formal/tree-sitter-tlaplus`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tree-sitter-tlaplus.rb`)
- **Upstream:** `https://github.com/tlaplus-community/tree-sitter-tlaplus` (`MIT`)
- **Libraries & Assets:** `lib/libtree-sitter-tlaplus.{dylib,so}`, `pkgshare/{grammar.js,queries,src,tree-sitter.json}`

`tree-sitter-tlaplus` compiles the TLA+ and PlusCal Tree-sitter grammar into a shared library ready for `tree-sitter parse` and `ast-grep --custom-languages allow`.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Post-1.5.0 scanner UB fixes | Upstream `1.5.0` predates `tree-sitter.json` and two `scanner.c` UB fixes | Applies all three upstream post-1.5.0 commits (`2d83194`, `8d749f9`, `add4081`) with pinned SHA-256 checksums |
| `ast-grep` integration | Manual C compilation required | Ships `lib/libtree-sitter-tlaplus.{dylib,so}` exporting `tree_sitter_tlaplus` (`expandoChar: _`; use `$_X` / `$$$_X` metavariables because TLA+ identifiers require an ASCII letter) |
| Runtime side effects | Pure shared library | Zero network calls, zero telemetry, zero dotfile writes |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tree-sitter-tlaplus
```

Reference `$(brew --prefix artagon/formal/tree-sitter-tlaplus)/lib/libtree-sitter-tlaplus.{dylib,so}` in `sgconfig.yml` under `customLanguages.tlaplus` and invoke `ast-grep --custom-languages allow`.
Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tree-sitter-tlaplus`.
