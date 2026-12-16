# `tlauc` (`artagon/formal/tlauc`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tlauc.rb`)
- **Upstream:** `https://github.com/tlaplus-community/tlauc` (`MIT`, locked crate from `crates.io`)
- **Binaries & Assets:** `tlauc`

`tlauc` converts TLA+ specifications losslessly between ASCII and Unicode mathematical notation using a native Rust `tree-sitter-tlaplus` parser.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Source & Cargo lockfile | GitHub tags omit `Cargo.lock` and upstream `.crate` bundles a stray `tlauc-linux.tar.gz` | Builds from the SHA-256-pinned crates.io `.crate` with `Cargo.lock`, strips the stray Linux tarball before compiling, and builds offline with `--locked` |
| Network, telemetry & dotfiles | None | Zero network calls, zero telemetry, zero dotfile mutations |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tlauc
tlauc Spec.tla -o Spec.unicode.tla
tlauc --ascii Spec.unicode.tla -o Spec.ascii.tla
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tlauc`.
