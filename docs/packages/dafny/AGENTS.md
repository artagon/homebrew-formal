# `dafny` (`artagon/formal/dafny`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/dafny.rb`)
- **Upstream:** `https://dafny.org/` (`https://github.com/dafny-lang/dafny`, `MIT`)
- **Binaries & Assets:** `dafny` (Bash 3.2 wrapper invoking `libexec/dafny/Dafny`)

`dafny` is the Dafny verification-aware programming language compiler, verifier, auditor, and language server built on `.NET 10` (`dotnet@10`) and pinned to keg-only `artagon/formal/z3@4.16` (`4.16.0`).

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| `.NET` CLI telemetry | Opt-out via `DOTNET_CLI_TELEMETRY_OPTOUT` | Wrapper exports `DOTNET_CLI_TELEMETRY_OPTOUT=1` and `DOTNET_NOLOGO=1` |
| Z3 solver version & isolation | Expects bundled `z3-4.16.0` or searches `PATH` | Compile-time assertion guards `DefaultZ3Version = "4.16.0"`; wrapper injects `--solver-path` pointing at `artagon/formal/z3@4.16` (immune to hostile `PATH` `z3`), fails closed (`exit 2`) if missing, and honors explicit `--solver-path` or `DAFNY_PINNED_Z3` overrides |
| Release pin | Interim `.NET 10` support pending first tagged `.NET 10` upstream release | Pinned to verified upstream commit `3d72786e` (`4.11.1-20261216`) until upstream tags its `.NET 10` release |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/dafny
dafny verify Program.dfy
dafny audit Program.dfy
dafny run --target:java Program.dfy
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/dafny`.
