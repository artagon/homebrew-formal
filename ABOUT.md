# About — Artagon Formal Verification Homebrew Tap (`artagon/formal`)

## Overview

`artagon/formal` is a dedicated Homebrew tap shipping formal-verification compilers, model checkers, theorem provers, pinned SMT solvers, and toolchain-coupled TLA+ MCP servers. Published bottles target macOS (`arm64_tahoe`) and Linux (`arm64_linux`, `x86_64_linux`; see [`README.md`](README.md) for per-formula platform coverage) with ref-bound SLSA v1 provenance, signed build lineage, keyless Sigstore `cosign` v3 bundles, and SPDX 2.3 + CycloneDX 1.6 SBOMs.

Live formula definitions, upstream versions, SHA-256 checksums, and bottle provenance links live in [`Formula/*.rb`](Formula) and [`README.md`](README.md).

## Design Guarantees

- **Zero live dotfile or agent-config mutation**: `brew install`, `brew upgrade`, and `brew uninstall` never edit `~/.claude*`, `~/.codex*`, `~/.gemini*`, `~/.config/*`, `~/.tlaplus/*`, or shell profiles.
- **Hardened local-first & telemetry-off defaults**: Source patches and `/bin/bash` 3.2+ wrappers suppress upstream execution telemetry, DNS beacons, startup version checks, and unsolicited remote calls, default local servers to `127.0.0.1` (or fail closed when wildcard binding cannot be restricted), and keep upgrades owned by `brew`.
- **Immutable upstream pinning & exact solver locks**: Formulae pin immutable upstream tags (never mutable or force-moved tags) and bind exact solver versions (such as keg-only frozen Z3 versions) with fail-closed wrapper checks.
- **Isolated cryptographic supply-chain provenance**: Staging, OIDC signing (`artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`), and fast-forward publishing are privilege-separated across workflows and verifiable online (`brew verify`, `HOMEBREW_VERIFY_ATTESTATIONS=1`) or air-gapped offline (`scripts/verify-provenance.sh --offline`).

## Capability Domains

1. **Native Non-JVM TLA+ Tooling** (`4` formulae) — fast C11 and Rust TLA+ parsers, model checkers, linters, converters, and stdio MCP servers
2. **JVM & Proof TLA+ Tooling** (`4` formulae) — telemetry-hardened CalVer TLA+ tools, Apalache symbolic checker, and TLAPS proof tooling
3. **Dafny & Pinned SMT Solvers** (`2` formulae) — keg-only frozen Z3 solver pins and `.NET 10` Dafny verification toolchains
4. **Tree-sitter Grammars for Formal Languages** (`4` formulae) — C11 shared Tree-sitter parser libraries and queries for `ast-grep` `customLanguages` integration across TLA+, TLC `.cfg`, Quint, Lean 4, and Dafny

## Packaged Tools

<!-- BEGIN ABOUT_INVENTORY -->
<!-- Auto-generated from Formula/*.rb and Casks/*.rb by scripts/update-tap-docs.sh (and refreshed automatically by publish.yml). Do not edit manually. -->

This tap currently packages **15** tools: **15** formulae (**15** bottled, **0** source-only) and **0** macOS casks.

| Tool | Kind | Version | License | Bottles | Summary |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [`apalache`](Formula/apalache.rb) | Formula | `0.63.0` | `Apache-2.0` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [apalache-mc.org](https://apalache-mc.org/) — Symbolic model checker for TLA+ using Z3 and cvc5 SMT solvers |
| [`dafny`](Formula/dafny.rb) | Formula | `4.11.1-20261216` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [dafny.org](https://dafny.org/) — Verification-aware programming language (.NET 10, pinned Z3 4.16.0) |
| [`manyan`](Formula/manyan.rb) | Formula | `0.29.2` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [soasme/manyan](https://github.com/soasme/manyan) — Fast C11 TLC-compatible TLA+ model checker, symbolic checker, and linter |
| [`tla-rs`](Formula/tla-rs.rb) | Formula | `0.24.12` | `MIT OR Apache-2.0` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [fabracht/tla-rs](https://github.com/fabracht/tla-rs) — Native Rust TLA+ model checker, interactive TUI, and stdio MCP server |
| [`tlaplus-tlx`](Formula/tlaplus-tlx.rb) | Formula | `0.3.1` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [tlaplus-x/tlx](https://github.com/tlaplus-x/tlx) — Compiled Rust TLA+ model checker with Cranelift JIT and certified reductions |
| [`tlaplus`](Formula/tlaplus.rb) | Formula | `2026.12.16.022133` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [lamport.azurewebsites.net/tla/tla.html](https://lamport.azurewebsites.net/tla/tla.html) — TLA+ tools (TLC, SANY, PlusCal, TLATeX, REPL, formatter) with CommunityModules |
| [`tlapm-mcp`](Formula/tlapm-mcp.rb) | Formula | `0.0.2` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [marco6/tlapm-mcp](https://github.com/marco6/tlapm-mcp) — Local stdio MCP server for TLAPS TLA+ proof checking and strict proving |
| [`tlaps`](Formula/tlaps.rb) | Formula | `1.6.0-pre.20261216` | `BSD-2-Clause AND MIT AND BSD-3-Clause AND LGPL-2.1-or-later` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [proofs.tlapl.us](https://proofs.tlapl.us/) — TLA+ Proof System (tlapm, tlapm_lsp, translate) with bundled backends |
| [`tlauc`](Formula/tlauc.rb) | Formula | `1.1.0` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [tlaplus-community/tlauc](https://github.com/tlaplus-community/tlauc) — Convert TLA+ specifications between ASCII and Unicode mathematical notation |
| [`tree-sitter-dafny`](Formula/tree-sitter-dafny.rb) | Formula | `0.1.0-20260630` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [hath995/tree-sitter-dafny](https://github.com/hath995/tree-sitter-dafny) — Tree-sitter grammar for the Dafny verification-aware language |
| [`tree-sitter-lean`](Formula/tree-sitter-lean.rb) | Formula | `0.2.0-20261201` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [Julian/tree-sitter-lean](https://github.com/Julian/tree-sitter-lean) — Tree-sitter ABI 15 grammar for the Lean 4 theorem prover |
| [`tree-sitter-quint`](Formula/tree-sitter-quint.rb) | Formula | `0.34.0` | `Apache-2.0` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [LegacyCodeHQ/tree-sitter-quint](https://github.com/LegacyCodeHQ/tree-sitter-quint) — Tree-sitter ABI 15 grammar for the Quint specification language |
| [`tree-sitter-tlaplus-cfg`](Formula/tree-sitter-tlaplus-cfg.rb) | Formula | `0.1.0-20260215` | `BSD-3-Clause` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [Akanoa/tree-sitter-tlaplus-cfg](https://github.com/Akanoa/tree-sitter-tlaplus-cfg) — Tree-sitter grammar for TLA+ TLC configuration (.cfg) files |
| [`tree-sitter-tlaplus`](Formula/tree-sitter-tlaplus.rb) | Formula | `1.5.0` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [tlaplus-community/tree-sitter-tlaplus](https://github.com/tlaplus-community/tree-sitter-tlaplus) — Tree-sitter grammar for TLA+ and PlusCal with scanner UB fixes |
| [`z3@4.16`](Formula/z3@4.16.rb) | Formula | `4.16.0` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [Z3Prover/z3](https://github.com/Z3Prover/z3) — High-performance SMT solver frozen at 4.16.0 for Dafny DefaultZ3Version |
<!-- END ABOUT_INVENTORY -->

## Pipeline & Verification

- **Continuous verification**: Pull requests run `lint` (`ubuntu-24.04`), structural `ast-grep` rules ([`sgconfig.yml`](sgconfig.yml)), isolated `bats-core` suites ([`tests/verify_provenance.bats`](tests/verify_provenance.bats), [`tests/ci_workflow_plan.bats`](tests/ci_workflow_plan.bats), [`tests/update_tap_docs.bats`](tests/update_tap_docs.bats), and — on docs/workflow PRs and `push` to `main` — [`tests/tap_docs.bats`](tests/tap_docs.bats)), and Linux `brew test-bot` builds (`ubuntu-24.04`, `ubuntu-24.04-arm`) via [`.github/workflows/tests.yml`](.github/workflows/tests.yml), opting into `macos-26` (`arm64_tahoe`) bottle builds via `include_macos=true` or the `build-macos-bottles` PR label before publishing.
- **Automated publishing & daily livecheck**: Bottles are attested via [`.github/workflows/sign-bottles.yml`](.github/workflows/sign-bottles.yml), published atomically through [`.github/workflows/publish.yml`](.github/workflows/publish.yml) (with backfill via [`.github/workflows/attest.yml`](.github/workflows/attest.yml)), and checked daily for upstream releases via [`.github/workflows/autobump.yml`](.github/workflows/autobump.yml).

## Quick Links

- [`README.md`](README.md) — quickstart, 4-domain taxonomy, formula catalog, complete inventory, and bottle provenance table
- [`docs/packages/README.md`](docs/packages/README.md) — per-package `AGENTS.md` guides with configuration paths, upstream vs. tap-hardened defaults, and verification notes
- [`AGENTS.md`](AGENTS.md) & [`CLAUDE.md`](CLAUDE.md) — tap maintenance contract for contributors and coding agents
- [`TOOLS.md`](TOOLS.md) & [`docs/ast-grep.md`](docs/ast-grep.md) — static-analysis boundaries and structural `ast-grep` rules
- [`docs/agent-context.md`](docs/agent-context.md) — formula hardening, telemetry patching, autobump mechanics, bottle publishing, and workflow security
- [`tests/README.md`](tests/README.md) — isolated `/bin/bash` 3.2 and Bash 5+ provenance, planner, and tap-docs `bats-core` test suites
- [`scripts/verify-provenance.sh`](scripts/verify-provenance.sh), [`scripts/update-tap-docs.sh`](scripts/update-tap-docs.sh), & [`scripts/autobump.sh`](scripts/autobump.sh) — online/air-gapped provenance verifier, deterministic `README.md`/`ABOUT.md` inventory generator, and `brew livecheck` rewriter

## Topics

`homebrew` `homebrew-tap` `formal-verification` `tlaplus` `apalache` `dafny` `z3` `smt` `model-checking` `theorem-proving` `tree-sitter` `ast-grep` `mcp` `slsa` `sigstore` `cosign` `sbom` `build-provenance`

## Authors & License

Maintained by Artagon & Giedrius Trumpickas. Tap scripts, rules, and formula definitions are licensed under [`MIT`](LICENSE). Packaged tools ship under their respective upstream licenses (standard SPDX licenses or custom-rider licenses installed at `$(brew --prefix <formula>)/LICENSE`); run `brew info artagon/formal/<formula>` for per-formula license details.
