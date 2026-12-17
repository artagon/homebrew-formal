# `tlapm-mcp` (`artagon/formal/tlapm-mcp`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tlapm-mcp.rb`)
- **Upstream:** `https://github.com/marco6/tlapm-mcp` (`MIT`)
- **Binaries & Assets:** `tlapm-mcp` (Bash 3.2 wrapper invoking `libexec/tlapm-mcp`)

`tlapm-mcp` is a local stdio JSON-RPC Model Context Protocol (MCP) server exposing `check` and `prove` tools backed by `artagon/formal/tlaps` (`tlapm`).

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| `tlapm` discovery in MCP hosts | Relies on caller `PATH` containing `tlapm` | Bash 3.2 wrapper prepends `$(brew --prefix artagon/formal/tlaps)/bin` to `PATH` so minimal-environment MCP clients always invoke the tap's hardened `tlapm` |
| Network & transport | Stdio JSON-RPC only | Offline Go build (`def fetch` + `deny_network_access!`), zero outbound network calls, zero dotfile writes |
| Upgrades | Manual `go install` | Managed strictly by Homebrew (`brew upgrade artagon/formal/tlapm-mcp`) |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tlapm-mcp
```

Register `$(brew --prefix artagon/formal/tlapm-mcp)/bin/tlapm-mcp` as a local stdio MCP server in your agent client (this formula never modifies agent configuration files).
