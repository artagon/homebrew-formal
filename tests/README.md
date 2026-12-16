# Integration and provenance tests (`bats-core`)

Repository structural checks use `ast-grep test --config sgconfig.yml` and
`ast-grep scan --config sgconfig.yml . .github/workflows`. See
[ast-grep checks](../docs/ast-grep.md) for rule coverage, fixtures, and parser limits.

Run the `bats-core` 1.14+ suites (`artagon-shell/shell-testing/v1`) from the repository root:

```sh
bats --tap tests/verify_provenance.bats
bats --tap tests/update_tap_docs.bats
bats --tap tests/tap_docs.bats
bats --tap tests/ci_workflow_plan.bats
```

Override target interpreters with environment variables, or test the Bats harness itself under stock macOS `/bin/bash` 3.2:

```sh
BATS_BASH32=/bin/bash \
BATS_MODERN_BASH=/opt/homebrew/bin/bash \
  bats --tap tests/*.bats

BATS_TEST_SHELL=/bin/bash \
  bats --tap tests/*.bats
```

## 1. Provenance verifier suite (`tests/verify_provenance.bats` + `tests/helpers/provenance_helper.bash`)

Requires `bats-core`, `jq`, `curl`, `git`, `shasum` or `sha256sum`, a modern Bash 5+ (`BATS_MODERN_BASH`), and stock macOS `/bin/bash` 3.2 (`BATS_BASH32`) on Darwin (explicitly skipped on Linux where `/bin/bash` is 5.x). Every `@test` runs in an isolated `$BATS_TEST_TMPDIR` `HOME`, `TMPDIR`, and allowlisted `PATH` with deterministic `gh`, `cosign`, and `brew` shims, so no network calls, `~/.sigstore` caches, or `~/.homebrew/trust.json` writes occur.

Coverage across both target shells (`/bin/bash` 3.2 and Bash 5+) includes:

- deterministic metadata parsing across live bottled `Formula/*.rb` files (or synthetic formal-verification formulae pre-canary), plus full `file:///` fixture verification;
- multi-platform (`arm64_tahoe`, `arm64_linux`, `x86_64_linux`) column-aligned `bottle do` blocks, `--all-tags` / `--bottle-tag all` / `--bottle-tag x86_64_linux` verification, multi-tag `README.md` rendering, and `ci::bottle_tag_sort_rank` ordering;
- `revision`, `rebuild`, `@` (`%40`), `+` (`%2B`), nested Git tags, and explicit `version` stanzas;
- fail-closed rejection of stale `bottle do` blocks after `autobump.sh` version bumps;
- `--save-bundles` export followed by air-gapped `--offline --bundle-dir ... --trusted-root ...` verification (without `curl` on `PATH`, without passing deprecated `--offline` to `cosign` v3, and without mutating `--bundle-dir`);
- corrupted bottle digests, `.sha256` sidecar mismatches, missing `--` Homebrew subjects, two-bundle split-subject substitution attacks, wrong X.509 SANs, explicit cross-tap bundle rejection (bundles signed by another tap's OIDC workflow), and detached `.spdx.json` tampering against both `bottle-lineage/v1` and `cosign` DSSE predicates;
- `cosign` optional skip vs `--require-cosign`, isolated `--homebrew` (`USER` fallback, `XDG_CONFIG_HOME`, `HOMEBREW_USER_CONFIG_HOME`, `GH_CONFIG_DIR` preservation, tap drift, and empty `brew verify` results), `scripts/update-readme-bottles.sh` (`--check` / atomic write), `scripts/ci/common.sh` caller-state preservation, `scripts/ci/publish-bottles.sh` block-aware `bottle do ... end` + `README.md` marker validation, and `set -u` early-exit `TMPDIR` cleanup.

## 2. Tap docs inventory, completeness, & CI planner suites (`tests/update_tap_docs.bats`, `tests/tap_docs.bats`, `tests/ci_workflow_plan.bats`)

Require `bats-core`, `jq`, `git`, a modern Bash 5+ (`BATS_MODERN_BASH`), and stock macOS `/bin/bash` 3.2 (`BATS_BASH32`) on Darwin (skipped on Linux).

- `tests/update_tap_docs.bats` verifies `scripts/update-tap-docs.sh`, `scripts/ci/verify-patch-policy.sh`, and `scripts/ci/publish-bottles.sh` (`README.md` + `ABOUT.md` marker sync, empty-tap rendering, multi-platform bottle sorting, license normalization, cask counts, and tamper rejection outside fenced blocks).
- `tests/tap_docs.bats` (`tests/helpers/tap_docs_helper.bash`, gated by `run_tap_docs_check` so `Formula/*.rb`-only PRs stay unblocked) verifies hand-maintained documentation completeness across `README.md` (`## Domain Taxonomy` counts and `## Formula Catalog by Domain`), `ABOUT.md` (`## Capability Domains` counts), and `docs/packages/README.md` package-guide links.
- `tests/ci_workflow_plan.bats` verifies `scripts/ci/plan-ci.sh` (PR scoping, `Formula/.gitkeep` handling, dependency-aware sharding, runtime-dependency detection, `workflow_dispatch` validation, `push` to `main`) and `scripts/ci/merge-provenance-shards.sh`.

## 3. Per-formula hardening suites (`tests/formulae/*.bats`)

As formulae land in `Formula/*.rb`, companion non-formula PRs add formula-specific smoke and hardening suites under `tests/formulae/<name>.bats` (e.g., verifying telemetry suppression, loopback bind defaults, and exact solver pin enforcement in isolated temp directories). `.github/workflows/tests.yml` discovers and runs `tests/formulae/*.bats` automatically when present.
