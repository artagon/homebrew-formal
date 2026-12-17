# `tree-sitter-tlaplus-cfg` (`artagon/formal/tree-sitter-tlaplus-cfg`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tree-sitter-tlaplus-cfg.rb`)
- **Upstream:** `https://github.com/Akanoa/tree-sitter-tlaplus-cfg` (`BSD-3-Clause`)
- **Libraries & Assets:** `lib/libtree-sitter-tlaplus-cfg.{dylib,so}`, `pkgshare/src`

`tree-sitter-tlaplus-cfg` compiles the TLA+ TLC configuration (`.cfg`) Tree-sitter grammar into a shared library for `tree-sitter parse` and `ast-grep --custom-languages allow`.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Upstream release pin | Upstream has no tagged releases yet | Pinned to verified commit `afc588ce622a` (`0.1.0-20260215`) with SHA-256 verification |
| `ast-grep` integration | Manual C compilation required | Ships `lib/libtree-sitter-tlaplus-cfg.{dylib,so}` exporting `tree_sitter_tlaplus_cfg` (`expandoChar: _`); scope `.cfg` paths in polyglot repositories via rule `files:` filters |
| Runtime side effects | Pure shared library | Zero network calls, zero telemetry, zero dotfile writes |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tree-sitter-tlaplus-cfg
```

Reference `$(brew --prefix artagon/formal/tree-sitter-tlaplus-cfg)/lib/libtree-sitter-tlaplus-cfg.{dylib,so}` in `sgconfig.yml` under `customLanguages.tlapluscfg` and invoke `ast-grep --custom-languages allow`.
Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tree-sitter-tlaplus-cfg`.
