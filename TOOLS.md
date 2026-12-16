# Repository Tooling & Static-Analysis Boundaries

Repository override for `~/.agents/TOOLS.md` covering Homebrew Ruby formulae, Bash 3.2+ scripts, `bats-core` suites, `ast-grep` rules, and GitHub Actions YAML workflows in `artagon/homebrew-formal`.

## 1. Tool Selection for This Tap

| Task | Primary Tool | Invocation & Repo Rule |
| :--- | :--- | :--- |
| Live text, formula DSL, env vars, prose | `rtk rg` | `rtk rg -n '<pattern>' Formula scripts .github tests docs` |
| Structural lint gates & AST search | `ast-grep` | `ast-grep test --config sgconfig.yml` and `ast-grep scan --config sgconfig.yml . .github/workflows` (explicit `.github/workflows` scans hidden workflow YAML) |
| Formula & tap shell style / RuboCop | `brew style` | `rtk brew style Formula/<name>.rb scripts/*.sh scripts/ci/*.sh` (uses `Homebrew/utils/shfmt.sh` and `shellcheck --enable=all`; **never** run `shellharden --replace` or `shfmt -bn` on `scripts/**/*.sh`) |
| Bats & helper static analysis | `shellcheck` + `shfmt` | `rtk shellcheck --shell=bash --severity=info -x tests/helpers/*.bash`, `rtk shellcheck --shell=bats --severity=info -x tests/*.bats`, `rtk shfmt -ln bats -i 2 -d tests/*.bats` |
| Workflow static & security audit | `actionlint` + `zizmor` | `rtk actionlint` and `rtk zizmor --persona=auditor .github/workflows` |
| Bash 3.2 & Bash 5+ behavioral proof | `bats` | `BATS_BASH32=/bin/bash BATS_MODERN_BASH=/opt/homebrew/bin/bash rtk proxy bats --tap tests/*.bats` |
| Formula audit & upstream version check | `brew` | `rtk brew audit --strict --online artagon/formal/<name>` and `rtk brew livecheck artagon/formal/<name>` (in isolated `XDG_CONFIG_HOME` / `HOMEBREW_USER_CONFIG_HOME`) |

## 2. Named Static-Analysis Boundaries

Static rules stop at five repository boundaries — always cross-check with `rtk rg` and targeted tests:

1. **Embedded Bash wrappers inside Ruby heredocs** (`Formula/*.rb` `(bin/...).write <<~SH` / `<<~SHELL`): Not parsed as Bash by `ast-grep` or `shellcheck` unless extracted; verify wrappers via `/bin/bash -n`, `tests/formulae/<name>.bats`, and `brew test`.
2. **`scripts/autobump.sh` line-layout contract**: Expects literal version strings in `url "..."`, `sha256 "<64-hex>"` immediately following `url` (or `version "..."` then `sha256 "<64-hex>"`) with no trailing comment, and `  license ...` indentation when inserting `revision 1`. Verify changes with `scripts/autobump.sh rewrite`.
3. **`scripts/ci/verify-patch-policy.sh` diff state machine**: Enforces that `publish.yml` commits modify only `bottle do ... end` statements in `Formula/*.rb` and lines strictly between standalone `TAP_BADGES`, `TAP_INVENTORY`, `BOTTLE_PROVENANCE_TABLE`, and `ABOUT_INVENTORY` HTML comment markers in `README.md` and `ABOUT.md`.
4. **Workflow -> `scripts/ci/` environment & `trusted-scripts` boundary**: `.github/workflows/*.yml` passes inputs exclusively via `env:` into `scripts/ci/*.sh`, and `publish.yml` snapshots `scripts/` from `refs/heads/main` into `${RUNNER_TEMP}/trusted-scripts` before checking out PR commits.
5. **Shared patch & solver-pin boundary**: Formulae that embed a shared telemetry patch (`patches/`) or depend on a frozen solver pin (`z3@4.16`) do not rebuild automatically unless `revision` is bumped across all affected consumers together.

## 3. `SUPPORTED` Evidence Gates

Require direct source inspection plus matching test/audit execution before modifying `.github/workflows/sign-bottles.yml`, `.github/workflows/publish.yml`, `scripts/ci/verify-patch-policy.sh`, `scripts/verify-provenance.sh`, or shared telemetry patches.
