# Artagon Formal Verification Homebrew Tap (`artagon/formal`)

[![brew test-bot](https://github.com/artagon/homebrew-formal/actions/workflows/tests.yml/badge.svg)](https://github.com/artagon/homebrew-formal/actions/workflows/tests.yml)
[![Provenance: SLSA v1 + Sigstore](https://img.shields.io/badge/provenance-SLSA%20v1%20%2B%20Sigstore-2ea44f)](https://github.com/artagon/homebrew-formal/attestations)
[![Platforms: macOS arm64 & Linux arm64/x86_64](https://img.shields.io/badge/platforms-arm64__tahoe%20%7C%20arm64__linux%20%7C%20x86__64__linux-0969da)](https://github.com/artagon/homebrew-formal/releases)
<!-- BEGIN TAP_BADGES -->
<!-- Auto-generated from Formula/*.rb and Casks/*.rb by scripts/update-tap-docs.sh (and refreshed automatically by publish.yml). Do not edit manually. -->
[![Formulae: 6](https://img.shields.io/badge/formulae-6-8250df)](#complete-formula--cask-inventory)
[![Casks: 0](https://img.shields.io/badge/casks-0-bf3989)](#complete-formula--cask-inventory)
<!-- END TAP_BADGES -->
[![License: MIT](https://img.shields.io/badge/tap%20license-MIT-57606a)](ABOUT.md#authors--license)

Curated formal-verification compilers, model checkers, theorem provers, pinned SMT solvers, and toolchain-coupled TLA+ MCP servers for macOS (`arm64_tahoe`) and Linux (`arm64_linux`, `x86_64_linux`).

> [!IMPORTANT]
> **Tap Security & Non-Invasiveness Contract**
> - **Zero live config mutation**: `brew install`, `upgrade`, and `uninstall` never modify `~/.claude*`, `~/.codex*`, `~/.gemini*`, `~/.config/*`, `~/.tlaplus/*`, or shell profiles.
> - **Hardened local-first & telemetry-off defaults**: Builds and wrappers disable upstream execution telemetry, startup update checks, and unsolicited network calls, bind local services to `127.0.0.1` (or fail closed when wildcard binding cannot be restricted), and keep upgrades owned by `brew`.
> - **Cryptographic provenance**: Published bottles carry ref-bound SLSA v1 attestations, signed build lineage, keyless Sigstore `cosign` v3 bundles, and SPDX 2.3 + CycloneDX 1.6 SBOMs signed exclusively by `artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`.

[Quick Start](#quick-start) · [Domain Taxonomy](#domain-taxonomy) · [Formula Catalog](#formula-catalog-by-domain) · [Complete Inventory](#complete-formula--cask-inventory) · [Package `AGENTS.md` Guides](docs/packages/README.md) · [Provenance & Verification](#build-provenance--verification) · [Publishing & Autobump](#publishing--automatic-updates)

---

## Quick Start

```sh
# Add the tap once.
brew tap artagon/formal

# Install a formula with Homebrew attestation verification enabled.
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/<formula>
```

Homebrew [trusts the named package](https://docs.brew.sh/Tap-Trust) when
you install it by its fully qualified name. For a `brew info` lookup
before installation, grant trust to an individual formula:

```sh
brew trust --formula artagon/formal/<formula>
```

Use `brew trust --tap artagon/formal` only if you want to trust all
current and future formulae in this tap.

> [!NOTE]
> Always qualify `artagon/formal/<formula>` so Homebrew selects this tap over same-named `homebrew/core` formulae. Companion multi-harness coding-agent skill plugins live in the unified Artagon OpenAPM marketplace repository and discover `artagon/formal` binaries passively on `PATH`.

---

## Domain Taxonomy

The tap organizes all **6** tools (**6** formulae + **0** macOS casks) into three capability layers:

| Layer | Domain | Kind & Count | Primary Role |
| :--- | :--- | :--- | :--- |
| **1** | Native Non-JVM TLA+ Tooling | 4 formulae | Fast C11/Rust TLA+ parsers, checkers, linters, ASCII/Unicode converters, and stdio MCP servers |
| **2** | JVM & Proof TLA+ Tooling | 1 formula | Telemetry-hardened CalVer TLA+ tools (TLC/SANY/PlusCal), Apalache symbolic checker, and TLAPS proof tooling |
| **3** | Dafny & Pinned SMT Solvers | 1 formula | Keg-only frozen Z3 solver pins and `.NET 10` Dafny verification toolchains |

---

## Formula Catalog by Domain

Formulae are published one-by-one through `.github/workflows/publish.yml` starting with the `manyan` pipeline canary. Each published formula ships with its own companion documentation update in this catalog, `ABOUT.md`, and `docs/packages/<name>/AGENTS.md`.

### 1. Native Non-JVM TLA+ Tooling

| Formula | Upstream & License | Binaries & Assets | Tap Build & Runtime Hardening |
| :--- | :--- | :--- | :--- |
| [`manyan`](Formula/manyan.rb) | [soasme/manyan](https://github.com/soasme/manyan) (`MIT`) | `manyan`, `include/manyan*.h`, `pkgshare/examples` | Deterministic C11 build (`PYTHON=` disables nondeterministic PGO); offline TLC-compatible explicit checking, `-symbolic` BMC, `-lint`, `-fmt`; zero network, zero JVM, zero dotfile writes; see [agent guide](docs/packages/manyan/AGENTS.md) |
| [`tla-rs`](Formula/tla-rs.rb) | [fabracht/tla-rs](https://github.com/fabracht/tla-rs) (`MIT OR Apache-2.0`) | `tla`, `tla-mcp` | Locked crates.io Rust build (`--locked`); offline TLA+ checker, interactive TUI (`-i`), and zero-network stdio MCP server (`tla-mcp` with explicit `max_states`/`max_depth`/`max_seconds` bounds); zero dotfile writes; see [agent guide](docs/packages/tla-rs/AGENTS.md) |
| [`tlaplus-tlx`](Formula/tlaplus-tlx.rb) | [tlaplus-x/tlx](https://github.com/tlaplus-x/tlx) (`MIT`) | `tlx` | Disambiguated formula name avoiding `homebrew/core/tlx` (zero link collision); offline locked Rust + Cranelift JIT TLA+ model checker (`deny_network_access!`); zero JVM, zero telemetry, zero dotfile writes; see [agent guide](docs/packages/tlaplus-tlx/AGENTS.md) |
| [`tlauc`](Formula/tlauc.rb) | [tlaplus-community/tlauc](https://github.com/tlaplus-community/tlauc) (`MIT`) | `tlauc` | Locked crates.io Rust build (`--locked`); removes stray prebuilt Linux archive bundled in upstream crate; offline ASCII ↔ Unicode TLA+ conversion; zero network, zero telemetry, zero dotfile writes; see [agent guide](docs/packages/tlauc/AGENTS.md) |

### 2. JVM & Proof TLA+ Tooling

| Formula | Upstream & License | Binaries & Assets | Tap Build & Runtime Hardening |
| :--- | :--- | :--- | :--- |
| [`tlaplus`](Formula/tlaplus.rb) | [tlaplus/tlaplus](https://github.com/tlaplus/tlaplus) (`MIT`) | `tlc`, `tlasany`, `pcal`, `tlatex`, `tlarepl`, `tlafmt-java`, `libexec/tla2tools.jar`, `libexec/CommunityModules-deps.jar` | Built from immutable CalVer tag with canonical 3-method `ExecutionStatisticsCollector` telemetry patch (`TLAPLUS_ENABLE_STATS=1` explicit opt-in); bundles `CommunityModules-deps.jar`; verified offline with JEP 418 DNS spy (0 lookups, zero `$HOME/.tlaplus` writes); see [agent guide](docs/packages/tlaplus/AGENTS.md) |

### 3. Dafny & Pinned SMT Solvers

| Formula | Upstream & License | Binaries & Assets | Tap Build & Runtime Hardening |
| :--- | :--- | :--- | :--- |
| [`z3@4.16`](Formula/z3@4.16.rb) | [Z3Prover/z3](https://github.com/Z3Prover/z3) (`MIT`) | `z3` (keg-only under `opt_bin`), `libz3`, C/C++ headers | Keg-only versioned pin frozen to `4.16.x` for Dafny `DefaultZ3Version`; avoids shadowing `homebrew/core` `z3`; offline CMake build; zero network, zero telemetry, zero dotfile writes; see [agent guide](docs/packages/z3@4.16/AGENTS.md) |

---

## Complete Formula & Cask Inventory

<!-- BEGIN TAP_INVENTORY -->
<!-- Auto-generated from Formula/*.rb and Casks/*.rb by scripts/update-tap-docs.sh (and refreshed automatically by publish.yml). Do not edit manually. -->

Total packaged tools: **6** (**6** formulae: **6** bottled, **0** source-only; **0** macOS casks).

### Formulae (6)

| Formula | Version | License | Bottles | Description |
| :--- | :--- | :--- | :--- | :--- |
| [`manyan`](Formula/manyan.rb) | `0.29.2` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [soasme/manyan](https://github.com/soasme/manyan) — Fast C11 TLC-compatible TLA+ model checker, symbolic checker, and linter |
| [`tla-rs`](Formula/tla-rs.rb) | `0.24.12` | `MIT OR Apache-2.0` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [fabracht/tla-rs](https://github.com/fabracht/tla-rs) — Native Rust TLA+ model checker, interactive TUI, and stdio MCP server |
| [`tlaplus-tlx`](Formula/tlaplus-tlx.rb) | `0.3.1` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [tlaplus-x/tlx](https://github.com/tlaplus-x/tlx) — Compiled Rust TLA+ model checker with Cranelift JIT and certified reductions |
| [`tlaplus`](Formula/tlaplus.rb) | `2026.12.16.022133` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [lamport.azurewebsites.net/tla/tla.html](https://lamport.azurewebsites.net/tla/tla.html) — TLA+ tools (TLC, SANY, PlusCal, TLATeX, REPL, formatter) with CommunityModules |
| [`tlauc`](Formula/tlauc.rb) | `1.1.0` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [tlaplus-community/tlauc](https://github.com/tlaplus-community/tlauc) — Convert TLA+ specifications between ASCII and Unicode mathematical notation |
| [`z3@4.16`](Formula/z3@4.16.rb) | `4.16.0` | `MIT` | `arm64_tahoe` · `arm64_linux` · `x86_64_linux` | [Z3Prover/z3](https://github.com/Z3Prover/z3) — High-performance SMT solver frozen at 4.16.0 for Dafny DefaultZ3Version |
<!-- END TAP_INVENTORY -->

---

## Build Provenance & Verification

```mermaid
flowchart LR
  PR["PR or autobump.yml"] --> TB["tests.yml (read-only): brew test-bot + syft SBOMs"]
  TB --> ST["publish.yml stage-bottles (read-only): verify ZIP + brew pr-pull"]
  ST --> SG["sign-bottles.yml@refs/heads/main (OIDC): SLSA v1 + lineage v1 + cosign v3"]
  SG --> PM["publish.yml push-main: verify-patch-policy + fast-forward + brew verify"]
```

Each GitHub Release (`<formula>-<pkg_version>`) ships the bottle tarball and **8** cryptographic provenance sidecars attested on `refs/heads/main`:

| Asset Suffix | Format | Purpose |
| :--- | :--- | :--- |
| `.sha256` | `shasum -a 256` | Bottle SHA-256 checksum matching `Formula/<name>.rb` |
| `.intoto.jsonl` | Sigstore bundle (JSONL) | SLSA v1 provenance binding both `--` (`Bottle::Filename#to_s`) and `-` (`Bottle::Filename#url_encode`) filenames |
| `.lineage.intoto.jsonl` | Sigstore bundle (JSONL) | Signed `bottle-lineage/v1` predicate binding builder run and SBOM SHA-256 digests |
| `.sigstore.json` | Sigstore v0.3 bundle | Keyless `cosign` v3 blob signature (`Fulcio` + `Rekor`) |
| `.spdx.json` | SPDX 2.3 JSON | Bottle archive SBOM generated by Anchore `syft` |
| `.spdx.sigstore.json` | Sigstore v0.3 DSSE bundle | Keyless `cosign` v3 SPDX attestation embedding `.spdx.json` |
| `.cdx.json` | CycloneDX 1.6 JSON | Bottle archive SBOM in CycloneDX format |
| `.provenance.json` | JSON | Human-readable summary of builder run, commit SHAs, and asset digests |

### 1. Native Homebrew verification

Requires `gh` authenticated to `github.com` or `HOMEBREW_GITHUB_API_TOKEN`:

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/<formula>
brew verify --bottle-tag=arm64_tahoe artagon/formal/<formula>
brew verify --bottle-tag=x86_64_linux artagon/formal/<formula>
brew verify --bottle-tag=arm64_linux artagon/formal/<formula>
```

### 2. Multi-layer & air-gapped offline verification (`scripts/verify-provenance.sh`)

[`scripts/verify-provenance.sh`](scripts/verify-provenance.sh) enforces the exact signer SAN (`https://github.com/artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`), `--source-ref refs/heads/main`, `--deny-self-hosted-runners`, atomic `--` + `-` dual-subject binding, signed `bottle-lineage/v1` SBOM digests, and Sigstore `cosign` v3 bundles:

```sh
# Online check for one formula or all bottled formulae across all bottle tags:
./scripts/verify-provenance.sh --all-tags <formula>
./scripts/verify-provenance.sh --all --all-tags --require-cosign --homebrew

# Download the bottle and verify the signed files attached to the release.
./scripts/verify-provenance.sh --save-bundles ./bundles --require-cosign <formula>

# Verify offline with a separately verified trusted root outside the bundle directory.
./scripts/verify-provenance.sh --offline \
  --bundle-dir ./bundles \
  --trusted-root /path/to/verified/trusted_root.jsonl \
  --trusted-root-sha256 <64-hex> \
  --require-cosign \
  --all-tags \
  --json \
  <formula>
```

### 3. Direct CLI verification (`gh` and `cosign`)

```sh
filename="$(./scripts/verify-provenance.sh --parse-only --json <formula> | jq -er '.results[0].release_filename')"
bottle="./bundles/${filename}"
gh attestation verify "${bottle}" \
  --bundle "${bottle}.intoto.jsonl" \
  --repo artagon/homebrew-formal \
  --cert-identity "https://github.com/artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main" \
  --source-ref "refs/heads/main" \
  --deny-self-hosted-runners

cosign verify-blob \
  --bundle "${bottle}.sigstore.json" \
  --certificate-identity "https://github.com/artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  "${bottle}"
```

### Published bottle versions, certificates, and provenance proofs

<details>
<summary><strong>Expand published bottle SHA-256 digests, SLSA/Sigstore certificates, and signed SBOM links</strong></summary>

<!-- BEGIN BOTTLE_PROVENANCE_TABLE -->
<!-- Auto-generated from Formula/*.rb by scripts/update-readme-bottles.sh (and refreshed automatically by publish.yml). Do not edit manually. -->

All published bottles are attested on `refs/heads/main` and indexed in the [GitHub Attestations transparency log](https://github.com/artagon/homebrew-formal/attestations).

| Formula | Platform & Version | Bottle & SHA-256 | Provenance Certificates & Proofs | Signed SBOMs |
| :--- | :--- | :--- | :--- | :--- |
| [`manyan`](Formula/manyan.rb) | `arm64_tahoe` · `0.29.2` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/manyan-0.29.2) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz) · [`88341e045755…`](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:88341e045755c10b043289d25ea71561b6627c72fba1070c57508daab4a59010) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_tahoe.bottle.tar.gz.cdx.json) |
| [`manyan`](Formula/manyan.rb) | `arm64_linux` · `0.29.2` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/manyan-0.29.2) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz) · [`323fb1f0e08c…`](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:323fb1f0e08c1b54a035bffe2d93a1457c5f3729a5a5a18efba3eced3598c672) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.arm64_linux.bottle.tar.gz.cdx.json) |
| [`manyan`](Formula/manyan.rb) | `x86_64_linux` · `0.29.2` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/manyan-0.29.2) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz) · [`d9bd212c568b…`](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:d9bd212c568b95a644806682b8b059c8c4cfa2fdbc1a0b0ebaef65c866e8e59c) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2/manyan-0.29.2.x86_64_linux.bottle.tar.gz.cdx.json) |
| [`tla-rs`](Formula/tla-rs.rb) | `arm64_tahoe` · `0.24.12` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tla-rs-0.24.12) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz) · [`fafe2f3b9547…`](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:fafe2f3b954752cd48e43a030f877e34854e6045110d8921c63d9770728f8800) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_tahoe.bottle.tar.gz.cdx.json) |
| [`tla-rs`](Formula/tla-rs.rb) | `arm64_linux` · `0.24.12` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tla-rs-0.24.12) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz) · [`b7663db42d40…`](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:b7663db42d40ef98cb90d17c1c6b0afa4a9b51436395dcb22dd78edd9dc3ca73) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.arm64_linux.bottle.tar.gz.cdx.json) |
| [`tla-rs`](Formula/tla-rs.rb) | `x86_64_linux` · `0.24.12` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tla-rs-0.24.12) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz) · [`326d38098388…`](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:326d380983884111de511d49efef03b0695aceef9f9249058a3d16ad057f56ef) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12/tla-rs-0.24.12.x86_64_linux.bottle.tar.gz.cdx.json) |
| [`tlaplus`](Formula/tlaplus.rb) | `arm64_tahoe` · `2026.12.16.022133` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlaplus-2026.12.16.022133) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz) · [`4bfcd9020e92…`](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:4bfcd9020e92b8ea525d8693feeadc05c254ec0da05385e2c8a8bb5e86390508) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_tahoe.bottle.tar.gz.cdx.json) |
| [`tlaplus`](Formula/tlaplus.rb) | `arm64_linux` · `2026.12.16.022133` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlaplus-2026.12.16.022133) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz) · [`b99d746088b0…`](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:b99d746088b08659cdbc745fb1b17f1443520e392ef24eb969ee035c363acaf0) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.arm64_linux.bottle.tar.gz.cdx.json) |
| [`tlaplus`](Formula/tlaplus.rb) | `x86_64_linux` · `2026.12.16.022133` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlaplus-2026.12.16.022133) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz) · [`583f0c161059…`](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:583f0c1610595a0227abcba94ed43b9b4e773772730336d0a1faa20d9f49b463) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133/tlaplus-2026.12.16.022133.x86_64_linux.bottle.tar.gz.cdx.json) |
| [`tlaplus-tlx`](Formula/tlaplus-tlx.rb) | `arm64_tahoe` · `0.3.1` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlaplus-tlx-0.3.1) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz) · [`281d3592c01e…`](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:281d3592c01ec2086c1beeee97002e35b9f7aeda9189c4d492e2a246d98cda15) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_tahoe.bottle.tar.gz.cdx.json) |
| [`tlaplus-tlx`](Formula/tlaplus-tlx.rb) | `arm64_linux` · `0.3.1` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlaplus-tlx-0.3.1) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz) · [`f0e1915c62b8…`](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:f0e1915c62b82b84583ab248f475e0241d6eb86cc95b1b321daded679418d98c) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.arm64_linux.bottle.tar.gz.cdx.json) |
| [`tlaplus-tlx`](Formula/tlaplus-tlx.rb) | `x86_64_linux` · `0.3.1` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlaplus-tlx-0.3.1) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz) · [`0291e078ce9e…`](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:0291e078ce9e67915f90c70d52e4a5d2f8167514f7365e940c15e31fa6c4fae9) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1/tlaplus-tlx-0.3.1.x86_64_linux.bottle.tar.gz.cdx.json) |
| [`tlauc`](Formula/tlauc.rb) | `arm64_tahoe` · `1.1.0` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlauc-1.1.0) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz) · [`86a9f81f7fe7…`](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:86a9f81f7fe7db9b2f9c5eddb9b6ca03624db6fe7fbd84494efef65b9ccbf891) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_tahoe.bottle.tar.gz.cdx.json) |
| [`tlauc`](Formula/tlauc.rb) | `arm64_linux` · `1.1.0` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlauc-1.1.0) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz) · [`17a4359e1ac4…`](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:17a4359e1ac49fd415c27bce1586126405953a61516a45b3c4677126237545e9) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.arm64_linux.bottle.tar.gz.cdx.json) |
| [`tlauc`](Formula/tlauc.rb) | `x86_64_linux` · `1.1.0` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/tlauc-1.1.0) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz) · [`186d1565786d…`](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:186d1565786ded0a46b9cd48b4dfae57b2246dc1bb7b6470eb4707cedbcc6fc8) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/tlauc-1.1.0/tlauc-1.1.0.x86_64_linux.bottle.tar.gz.cdx.json) |
| [`z3@4.16`](Formula/z3@4.16.rb) | `arm64_tahoe` · `4.16.0` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/z3@4.16-4.16.0) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz) · [`90014ab9b260…`](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:90014ab9b2602d61d174dfba42e4a6671313b44aff3dfa87a96190bcc6281695) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_tahoe.bottle.tar.gz.cdx.json) |
| [`z3@4.16`](Formula/z3@4.16.rb) | `arm64_linux` · `4.16.0` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/z3@4.16-4.16.0) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz) · [`e8ed8ea195e5…`](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:e8ed8ea195e5045668a66af1de20da8872b971bbdd909547d2b1c83fe49c0080) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.arm64_linux.bottle.tar.gz.cdx.json) |
| [`z3@4.16`](Formula/z3@4.16.rb) | `x86_64_linux` · `4.16.0` | [Release](https://github.com/artagon/homebrew-formal/releases/tag/z3@4.16-4.16.0) · [Bottle](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz) · [`0b168cb975bc…`](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.sha256) | [SLSA v1](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.intoto.jsonl) · [Lineage v1](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.lineage.intoto.jsonl) · [Sigstore](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.sigstore.json) · [Summary](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.provenance.json) · [API Proof](https://api.github.com/repos/artagon/homebrew-formal/attestations/sha256:0b168cb975bc31b2884be181615bed01a08ace9f02fd44c57d65e8214826847d) | [SPDX 2.3](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.spdx.json) · [SPDX Sig](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.spdx.sigstore.json) · [CycloneDX 1.6](https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0/z3%404.16-4.16.0.x86_64_linux.bottle.tar.gz.cdx.json) |
<!-- END BOTTLE_PROVENANCE_TABLE -->

</details>

---

## Publishing & Automatic Updates

- **Publishing bottles (`publish.yml`)**: Pull requests and `autobump.yml` dispatches run [`tests.yml`](.github/workflows/tests.yml) on Linux only (`ubuntu-24.04` and `ubuntu-24.04-arm`, gated on `lint`) by default. Before publishing, opt into `macos-26` (`arm64_tahoe`) bottles once on the reviewed commit via the `build-macos-bottles` PR label or `gh workflow run tests.yml --ref <branch> -f include_macos=true`, then publish from `main` (do **not** merge formula pull requests directly):
  ```sh
  gh workflow run publish.yml -f pull_request=<number> \
    -f head_sha="$(gh pr view <number> --json headRefOid --jq .headRefOid)"
  ```
- **Companion documentation PRs**: Keep formula PRs `Formula/*.rb`-only for `publish.yml`'s `check_protected_paths` and atomic bottle publishing, and land companion non-formula updates (`README.md`, `ABOUT.md`, `docs/packages/README.md`, `docs/packages/<name>/AGENTS.md`, `tests/formulae/<name>.bats`) right alongside each published formula so `tests/tap_docs.bats` stays green on `main`.
- **Daily version checks (`autobump.yml`)**: Runs [`scripts/autobump.sh`](scripts/autobump.sh) daily using `brew livecheck --formula --json --quiet --newer-only` and opens one pull request per outdated formula.
- **Provenance backfill (`attest.yml`)**: Refreshes cryptographic sidecars and attestations for already-published bottles on `main` without rebuilding or overwriting release tarballs.
