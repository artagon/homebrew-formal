# Maintenance context

Live formula definitions, upstream versions, and bottle digests live in
[`Formula/*.rb`](../Formula) and [`README.md`](../README.md). Keep maintenance
documentation focused on tap-wide invariants rather than per-formula counts or
version numbers so parallel formula pull requests do not conflict.

## Formula architecture & hardening

- **Source builds vs. pinned archives**: Prefer reproducible source builds
  (`cargo install --locked`, `std_go_args`, `make`, `cmake`, Ant/Maven/Gradle,
  `.NET` SDK). When packaging prebuilt upstream release archives or bare
  binaries, pin exact per-platform SHA-256 checksums and run `chmod 0755` on
  bare binaries staged into `libexec/` (Homebrew's `Cleaner` fixes executable
  permissions only in `bin/`, `sbin/`, and `lib/`, never `libexec/`). CI builds
  and publishes `arm64_tahoe`, `arm64_linux`, and `x86_64_linux` bottles.
- **Zero live dotfile mutation**: `brew install`, `brew upgrade`, and
  `brew uninstall` must never edit user dotfiles (`~/.claude*`, `~/.codex*`,
  `~/.gemini*`, `~/.config/*`, `~/.tlaplus/*`, shell profiles,
  `~/.homebrew/trust.json`, or `~/.sigstore`).
- **Build & runtime wrapper defaults**: Where upstream tools perform execution
  telemetry (such as TLA+ `ExecutionStatisticsCollector` DNS beacons), startup
  version checks, or unsolicited remote network calls, disable them at build
  time and in `/bin/bash` 3.2+ wrappers (`set -euo pipefail`, terminating flag
  scans at `--`). Default local servers to loopback (`127.0.0.1`), fail closed
  (`exit 2`) if a server subcommand cannot restrict wildcard binding unless
  explicitly opted in, block in-place self-updaters (`exit 2`), and document
  `brew upgrade artagon/formal/<formula>` in `caveats`.
- **Immutable upstream pinning & frozen solver versions**: Pin immutable release
  tags (never mutable or force-moved tags). Keg-only pinned solver dependencies
  (such as `z3@4.16` frozen for Dafny) use `livecheck { skip ... }` to prevent
  silent drift, and dependent wrappers verify the pinned solver binary exists
  before invoking it.
- **Licenses**: Declare standard SPDX identifiers where valid. When an upstream
  license adds a custom non-SPDX rider, declare `license :cannot_represent` and
  install the full upstream `LICENSE` (plus any required notice files) into
  `prefix`.
- **Qualification & `conflicts_with`**: Always qualify installation examples
  with `artagon/formal/<formula>` so Homebrew selects this tap over same-named
  core formulae. Declare `conflicts_with` only when a differently named formula
  installs overlapping executables, never on same-named formulae across taps.
- **Bash 3.2 compatibility**: Keep invocation arrays nonempty before expansion
  (empty `"${arr[@]}"` aborts stock macOS `/bin/bash` 3.2 under `set -u`), and
  avoid Bash 4+ builtins (`mapfile`, `readarray`, `declare -A`, `local -n`).

## Version bumps

- `autobump.yml` runs `scripts/autobump.sh pr` daily. The Bash script reads
  `brew livecheck --formula --json --quiet --newer-only`, rewrites each `url`
  that names the current version, recomputes the `sha256` after it (updating an
  intervening `version` line when present), drops any `revision`, and opens one
  pull request per formula on `bump/<formula>-<version>`.
- Pull requests opened with `GITHUB_TOKEN` sit in `action_required` without
  executing `pull_request` jobs, so `scripts/autobump.sh` dispatches `tests.yml`
  on the bump branch (ignoring inert `action_required` runs) with a `formulae`
  input naming the bumped formula and any compile-time dependents.
- Every formula needs a `livecheck` block and a literal-versioned `url` with an
  immediately following 64-hex `sha256`. Test a rewrite offline with
  `scripts/autobump.sh rewrite FILE OLD NEW`.

## Bottles

- `tests.yml` gates `test-bot` on `lint` (`ubuntu-24.04`, which also runs
  `tests/verify_provenance.bats`, `tests/ci_workflow_plan.bats`,
  `tests/update_tap_docs.bats`, and — on docs/workflow PRs and `push` to `main`
  — `tests/tap_docs.bats` with zero macOS runners) and defaults pull requests
  and `autobump.yml` dispatches to Linux bottle builders (`ubuntu-24.04` for
  `x86_64_linux`, `ubuntu-24.04-arm` for `arm64_linux`), failing immediately if
  `skipped_or_failed_formulae` is non-empty. Opt into `macos-26` (`arm64_tahoe`)
  bottle builds once on the reviewed head via
  `gh workflow run tests.yml --ref <branch> -f include_macos=true` or by
  applying the `build-macos-bottles` PR label before running `publish.yml`.
  Ubuntu 24.04 LTS supplies `glibc 2.39` directly on hosted runners without
  `--privileged` containers. `attest.yml`'s `verify-homebrew` job likewise runs
  on `ubuntu-24.04`.
- `tests.yml` sets each bottle's `root_url` to
  `https://github.com/artagon/homebrew-formal/releases/download/<formula>-<pkg_version>`
  (`<pkg_version>` is `<version>` or `<version>_<revision>`). Do not pass
  `--root-url` or enable GitHub Packages. Alongside `bottles_<os>`, `tests.yml`
  scans each built bottle tarball via `syft` (`file:<tarball>`,
  `+javascript-package-cataloger`) and uploads `provenance_<os>` containing
  `.spdx.json`, `.cdx.json`, and `build-manifest.json` pinned to `PR_HEAD_SHA`.
- `publish.yml` splits bottle publishing into three privilege-separated jobs
  under concurrency group `bottle-releases`:
  1. `stage-bottles` (`contents: read`, no OIDC): selects the newest non-inert
     `tests.yml` run for `head_sha`, fetches `bottles_<os>` and `provenance_<os>`
     by immutable artifact ID and GitHub-verified SHA-256 digest, runs
     `brew pr-pull --no-upload` (`--workflows=publish.yml --ignore-missing-artifacts=publish.yml`)
     and `brew bottle --merge --write --no-all-checks` in `FormulaAudit::BottleOrder`
     (`arm64_tahoe`, `arm64_linux`, `x86_64_linux`), enforces that every changed
     `Formula/<name>.rb` produced all three bottle tags, and uploads `publish-stage`
     (`commits.mbox`, `release-map.json`, bottles, SBOMs).
  2. `sign-bottles` (`.github/workflows/sign-bottles.yml`): runs with zero
     Homebrew, zero `syft`, and checks out only trusted `refs/heads/main`, verifies
     each builder `provenance_<os>` digest against the GitHub Actions API, attests
     SLSA v1 and `bottle-lineage/v1`, signs blobs and SPDX SBOMs with `cosign` v3,
     self-verifies online and air-gapped bundles (`--digest` for `>128 MiB` blobs),
     and uploads assets to **draft** GitHub Releases.
  3. `push-main`: verifies `commits.mbox` SHA-256 and enforces that diffs relative
     to `head_sha` touch only `bottle do ... end` DSL lines matching `release-map.json`
     (and the fenced `README.md`/`ABOUT.md` auto-generated markers), fast-forwards
     `main` (`tries: 1`), flips draft releases to published (or deletes run-created
     drafts if pushing fails), runs `brew verify --quiet --bottle-tag=<tag> --force --json`
     for every published `(formula, tag)` pair, and closes the pull request only if
     its `headRefOid` still equals `head_sha`.
- Publish with `gh workflow run publish.yml -f pull_request=<number> -f head_sha=<sha>`;
  GitHub dispatches only workflows that exist on `main`. Merging a formula pull
  request directly skips bottle publishing and leaves `Formula/*.rb` unbottled.
- Isolated verification jobs export `USER="${USER:-$(id -un)}"`
  (`trust/store.rb` requires `ENV.fetch("USER")`) and a temporary
  `XDG_CONFIG_HOME` while preserving `GH_CONFIG_DIR`.

## Build provenance

- Every signed bottle binds **both** filenames to the same bottle SHA-256 inside
  a single attestation statement:
  - `<formula>--<pkg_version>.<tag>.bottle[.<rebuild>].tar.gz` (`Bottle::Filename#to_s`),
    matched by `HOMEBREW_VERIFY_ATTESTATIONS=1` and `brew verify`;
  - `<formula>-<pkg_version>.<tag>.bottle[.<rebuild>].tar.gz` (`Bottle::Filename#url_encode`,
    encoding `@` as `%40` and `+` as `%2B`), matched by users verifying downloaded
    GitHub Release assets directly.
- Both `publish.yml` and `attest.yml` invoke `.github/workflows/sign-bottles.yml`
  from `refs/heads/main`, so every bottle carries one canonical Fulcio X.509 SAN:
  `https://github.com/artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`.
- `attest.yml` backfills or refreshes provenance sidecars (`mode: backfill`,
  `lineage_status: backfill-unverified`) for bottles already pinned in `Formula/*.rb`
  on `main` without rebuilding or overwriting existing bottle tarballs.
- Detached `.spdx.json` and `.cdx.json` sidecars are authenticated by `spdx_sha256`
  and `cdx_sha256` inside the signed `bottle-lineage/v1` attestation, and `.spdx.json`
  is additionally checked against the base64-decoded DSSE `.predicate` inside
  `.spdx.sigstore.json` (`jq -S` canonical comparison).
- Air-gapped verification (`scripts/verify-provenance.sh --offline`) requires an
  explicit `--trusted-root` outside `--bundle-dir`, passes `trusted_root.jsonl` to
  `gh attestation verify --custom-trusted-root`, and extracts the Sigstore Public
  Good Instance `TrustedRoot` entry for `cosign --trusted-root` (never passing
  deprecated `--offline` to `cosign` v3, and isolating `TUF_ROOT` so `$HOME/.sigstore`
  is never created).

## Workflow security

- Pin every external action to a full 40-hex commit SHA with its tag in a comment,
  and verify that the tag resolves to that commit before changing a pin.
- Keep `permissions: {}` at the workflow level and grant each job only what it
  uses. `tests.yml` and `publish.yml`'s `stage-bottles` job run with read-only
  tokens and no `id-token` or `attestations` permissions.
- Before staging or signing, `publish.yml` snapshots `scripts/` from `main` into
  `${RUNNER_TEMP}/trusted-scripts` before applying any PR commits, and enforces:
  execution from `main`; an open same-repository pull request targeting `main`;
  `headRefOid == head_sha` with `behind_by == 0`; no `.github/` or `scripts/`
  changes unless `allow_workflow_changes=true` is explicitly supplied after review;
  every modified `Formula/*.rb` covered across all three target platforms; and
  verified `bottles_<os>` + `provenance_<os>` ZIP digests (`allow_missing_manifest=true`
  is an audited break-glass flag only for pre-provenance PRs).
- `publish.yml` runs `scripts/update-readme-bottles.sh` and `scripts/update-tap-docs.sh`
  after merging `bottle do` blocks so `README.md`'s fenced `TAP_BADGES`,
  `TAP_INVENTORY`, and `BOTTLE_PROVENANCE_TABLE` blocks and `ABOUT.md`'s fenced
  `ABOUT_INVENTORY` block stay synchronized with `Formula/*.rb` without merge
  conflicts. Land hand-written documentation updates (`README.md` Domain Taxonomy
  and Formula Catalog, `ABOUT.md` Capability Domains, `docs/packages/README.md`,
  and `docs/packages/<name>/AGENTS.md`) in an immediate companion non-formula PR
  paired with each published formula so `tests/tap_docs.bats` remains green on `main`.
- Multi-step CI logic lives in `scripts/ci/` (`common.sh` non-executable sourced
  `ci::*` library, `build-provenance-manifest.sh`, `merge-provenance-shards.sh`,
  `plan-ci.sh`, `stage-backfill.sh`, `sign-and-attest.sh`, `publish-bottles.sh`,
  and `verify-patch-policy.sh`) with environment-only workflow inputs and regex
  allowlists.
- `tests.yml` uploads bottles and provenance manifests only from a passing run
  and restores no dependency cache, because its artifacts become release assets.
- Do not pass `token:` to `setup-homebrew` (it writes the token into global Git
  config readable by build steps). Jobs holding write tokens set `stable: true`.
- Never use `pull_request_target` or `workflow_run`, and never expand `${{ }}`
  inside `run:`; pass values through `env:` and validate them in Bash.
- `autobump.yml` uses no `actions/checkout` and authenticates pushes via
  `gh auth setup-git`, keeping tokens out of `.git/config`.
- Lint with `actionlint` and audit with `zizmor --persona=auditor` after every
  workflow change (`publish.yml` and `attest.yml` use `./.github/workflows/sign-bottles.yml`
  with `# zizmor: ignore[self-repository]` for `actionlint` compatibility).
- Residual risks:
  1. Homebrew's built-in `HOMEBREW_VERIFY_ATTESTATIONS=1` / `brew verify` checks
     repository identity (`--repo artagon/homebrew-formal`) rather than pinning a
     specific workflow SAN; `scripts/verify-provenance.sh` enforces the exact
     `artagon/homebrew-formal/.github/workflows/sign-bottles.yml@refs/heads/main`
     SAN, `--source-ref refs/heads/main`, `--deny-self-hosted-runners`, and
     atomic dual-subject binding.
  2. Formulae packaging prebuilt upstream release archives attest that this tap's
     CI fetched the SHA-256-pinned upstream artifact and built the bottle, not
     that upstream compiled the binary reproducibly from source.

Use [the test suite](../tests/README.md), [structural ast-grep rules](ast-grep.md),
and [repository tool boundaries](../TOOLS.md) to validate formula and workflow
changes with real payloads.
