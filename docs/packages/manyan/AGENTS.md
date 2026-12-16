# `manyan` (`artagon/formal/manyan`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/manyan.rb`)
- **Upstream:** `https://github.com/soasme/manyan` (`MIT`)
- **Binaries & Assets:** `manyan`, `include/manyan.h`, `include/manyan-std.h`, `pkgshare/examples/`

`manyan` is a single-binary pure-C11 TLC-compatible TLA+ model checker with experimental Apalache-compatible `-symbolic` BMC, `-typecheck`, `-lint`, and `-fmt` modes and zero JVM runtime dependencies.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Build determinism | Uses Python PGO training when `python3` + `llvm-profdata` exist | Builds deterministically with `PYTHON=` so bottles are reproducible across `arm64_tahoe`, `arm64_linux`, and `x86_64_linux` |
| Network, telemetry & dotfiles | None | Zero network calls, zero telemetry, zero dotfile mutations |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/manyan
manyan -lint Spec.tla
manyan -workers auto -config Spec.cfg Spec.tla
manyan -symbolic -length 10 -config Spec.cfg Spec.tla
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/manyan`.
