# Cross-Platform E2E Verification Suite (`tests/e2e`)

Executed across `macos-26` (`arm64_tahoe`), `ubuntu-24.04` (`x86_64_linux`), and
`ubuntu-24.04-arm` (`arm64_linux`) by [`.github/workflows/e2e.yml`](../../.github/workflows/e2e.yml).

## Scripts

- [`run-provenance.sh`](run-provenance.sh): Verifies all 15 published formulae
  for the runner's native bottle tag with `--require-cosign --homebrew --json`
  (zero skipped `cosign` checks), and on `ubuntu-24.04` additionally verifies
  all 45/45 cross-platform bottle tags plus an air-gapped `--offline`
  verification round-trip using a SHA-256-pinned `trusted_root.jsonl`.
- [`run-e2e.sh`](run-e2e.sh): Exercises all 15 freshly installed bottles in an
  isolated `HOME`:
  - Layer 1: `manyan`, `tlauc`, `tla-rs` (`tla` + `tla-mcp`), `tlaplus-tlx` (`tlx`)
  - Layer 2: `tlaplus` and `apalache` under a JEP 418 DNS spy (0 lookups, fail-closed `apalache-mc server`), `tlaps` (`tlapm` + fail-closed `--parser SANY`), `tlapm-mcp` under minimal `PATH=/usr/bin:/bin`
  - Layer 3: keg-only `z3@4.16` (`4.16.0`), `dafny` (`verify` + `audit` with hostile `PATH` `z3` ignored and fail-closed `DAFNY_PINNED_Z3`)
  - Layer 4: all 5 `tree-sitter-*` libraries via `tree-sitter parse` and `ast-grep scan --custom-languages allow`
  - Dotfile mutation audit confirming zero writes to `~/.tlaplus`, `~/.claude*`, `~/.codex*`, `~/.gemini*`, `~/.config`, `~/.homebrew`, or `~/.sigstore`.

## Manual Dispatch

```sh
gh workflow run e2e.yml --repo artagon/homebrew-formal --ref main
```
