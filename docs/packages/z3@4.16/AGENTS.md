# `z3@4.16` (`artagon/formal/z3@4.16`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/z3@4.16.rb`, `keg_only :versioned_formula`)
- **Upstream:** `https://github.com/Z3Prover/z3` (`MIT`)
- **Binaries & Assets:** `$(brew --prefix artagon/formal/z3@4.16)/bin/z3`, `lib/libz3.*`, `include/z3*.h`

`z3@4.16` provides the frozen Z3 `4.16.x` SMT solver pinned for Dafny's `DefaultZ3Version` without colliding with newer `homebrew/core` `z3` installations.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Installation scope | Links `z3` directly into `HOMEBREW_PREFIX/bin` | Installed `keg_only :versioned_formula` so `artagon/formal/dafny` binds it explicitly without shadowing `homebrew/core` `z3` |
| Livecheck & version pin | Tracks latest Z3 major/minor release | Frozen at `4.16.0` (`livecheck { skip ... }`) and bumped in lockstep with `artagon/formal/dafny` |
| Network, telemetry & dotfiles | None | Offline CMake build; zero network calls, zero telemetry, zero dotfile mutations |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/z3@4.16
"$(brew --prefix artagon/formal/z3@4.16)/bin/z3" --version
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/z3@4.16`.
