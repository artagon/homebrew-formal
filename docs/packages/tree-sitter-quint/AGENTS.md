# `tree-sitter-quint` (`artagon/formal/tree-sitter-quint`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tree-sitter-quint.rb`)
- **Upstream:** `https://github.com/LegacyCodeHQ/tree-sitter-quint` (`Apache-2.0`)
- **Libraries & Assets:** `lib/libtree-sitter-quint.{dylib,so}`, `pkgshare/src`

`tree-sitter-quint` compiles the Quint specification language Tree-sitter ABI 15 grammar into a shared library for `tree-sitter parse` and `ast-grep --custom-languages allow`.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Upstream tag & livecheck | Tagged releases (`v0.34.0`) | Tracks stable semver releases via Homebrew `livecheck` with pinned SHA-256 verification |
| `ast-grep` integration | Manual C compilation required | Ships `lib/libtree-sitter-quint.{dylib,so}` exporting `tree_sitter_quint` for `[qnt, quint]` files (`expandoChar: _`) |
| Runtime side effects | Pure shared library | Zero network calls, zero telemetry, zero dotfile writes |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tree-sitter-quint
```

Reference `$(brew --prefix artagon/formal/tree-sitter-quint)/lib/libtree-sitter-quint.{dylib,so}` in `sgconfig.yml` under `customLanguages.quint` and invoke `ast-grep --custom-languages allow`.
Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tree-sitter-quint`.
