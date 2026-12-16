# `tla-rs` (`artagon/formal/tla-rs`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tla-rs.rb`)
- **Upstream:** `https://github.com/fabracht/tla-rs` (`MIT OR Apache-2.0`, locked `tla-checker` crate from `crates.io`)
- **Binaries & Assets:** `tla`, `tla-mcp`

`tla-rs` provides a native Rust TLA+ explicit-state checker, interactive TUI (`tla -i`), and zero-network stdio MCP server (`tla-mcp`).

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Source & Cargo lockfile | GitHub source tarballs omit `Cargo.lock` | Builds offline (`deny_network_access!`) from the SHA-256-pinned `crates.io` `.crate` with `--locked` |
| MCP transport & bounds | Stdio JSON-RPC; `check_spec` requires explicit `max_states`, `max_depth`, and `max_seconds` | Preserved zero-network stdio MCP (`$(brew --prefix artagon/formal/tla-rs)/bin/tla-mcp`); zero auto-registration into live agent configs |
| Network, telemetry & dotfiles | None | Zero network calls, zero telemetry, zero dotfile mutations |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tla-rs
tla Spec.tla --config Spec.cfg
tla-mcp
```

Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tla-rs`.
