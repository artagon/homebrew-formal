# `tlaps` (`artagon/formal/tlaps`) — Agent Guide

- **Kind:** Homebrew Formula (`Formula/tlaps.rb`)
- **Upstream:** `https://proofs.tlapl.us/` (`https://github.com/tlaplus/tlapm`, `BSD-2-Clause AND MIT AND BSD-3-Clause AND LGPL-2.1-or-later`)
- **Binaries & Assets:** `tlapm`, `tlapm_lsp`, `translate`, `pkgshare/LICENSES_SUMMARY.txt`

`tlaps` packages the TLA+ Proof System (`tlapm`), its stdio LSP server (`tlapm_lsp`), and `translate`, together with bundled Isabelle2025, Poly/ML, Z3, Zenon, LS4, and patched SANY backends.

## Defaults: Upstream vs. Tap-Hardened

| Behavior | Upstream Default | Tap (`artagon/formal`) Default |
| :--- | :--- | :--- |
| Upstream tarball mutability | Upstream pre-release `v1.6.0-pre` assets can move in place | Pinned to immutable `artagon/homebrew-formal` release mirror `mirror-tlapm-2026.12.16` with per-arch SHA-256 checksums |
| Bundled SANY `tla2tools.jar` telemetry | `util.ExecutionStatisticsCollector` can trigger DNS/HTTPS statistics beacons | Recompiled with canonical 3-method `patches/tlaplus-disable-telemetry.patch` and updated in `libexec/lib/tlapm/backends/bin/tla2tools.jar`; set `TLAPLUS_ENABLE_STATS=1` to opt in |
| `tlapm --parser SANY` path handling | Upstream passes file paths through unquoted shell commands | Bash 3.2 wrapper fails closed (`exit 2`) if `--parser SANY` receives whitespace, leading `-`, or shell metacharacters |
| Shared library linkage | Ships flat-namespace `libgmp.10.dylib` on macOS and host-relative Linux `libgmp`/`libz` | Uses Homebrew `gmp` on macOS (two-level namespace) and patches Linux ELF `RUNPATH` to `HOMEBREW_PREFIX/lib` |

## Opt-In Usage

```sh
HOMEBREW_VERIFY_ATTESTATIONS=1 brew install artagon/formal/tlaps
tlapm --config
tlapm SimpleProof.tla
tlapm_lsp --stdio
```

License inventory is installed at `$(brew --prefix artagon/formal/tlaps)/share/tlaps/LICENSES_SUMMARY.txt`.
Upgrade strictly through Homebrew: `brew upgrade artagon/formal/tlaps`.
