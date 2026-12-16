# `tlaplus-tlx` (`artagon/formal/tlaplus-tlx`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tlaplus-tlx.rb`)
- **Upstream:** `https://github.com/tlaplus-x/tlx` (`MIT`)
- **Binaries & Assets:** `tlx`

`tlaplus-tlx` packages `tlx`, a native Rust TLA+ model checker using Cranelift JIT compilation (and optional C codegen when `cc` is on `PATH`) with Lean 4-certified symmetry/state-space reductions and zero JVM runtime dependencies.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Formula naming | Upstream project is `tlx`, which shares a name with `homebrew/core/tlx` (C++ library) | Packaged as `artagon/formal/tlaplus-tlx` installing the `tlx` binary with zero file link collision against `homebrew/core/tlx` |
| Build isolation | Online Cargo build | Offline locked Cargo build (`deny_network_access!`, `cargo fetch --locked`, `cargo install --locked`) from literal tag tarball |
| Network, telemetry & dotfiles | None | Zero network calls, zero telemetry, zero dotfile mutations |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tlaplus-tlx
tlx check Spec.tla -config Spec.cfg
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tlaplus-tlx`.
