#!/usr/bin/env bats
# Bats documentation completeness guard (`artagon-shell/shell-testing/v1`).
#
# Gated in CI by `run_tap_docs_check` (runs on README.md, ABOUT.md, AGENTS.md,
# docs/*, Casks/*, doc scripts, workflows, and push to main; skipped on
# Formula/*-only PRs so publish.yml bottle PRs never deadlock).
#
# Executes every contract explicitly under both stock macOS Bash 3.2
# (`BATS_BASH32`) and modern Bash 5+ (`BATS_MODERN_BASH`).

setup_file() {
  export GIT_CONFIG_GLOBAL=/dev/null
  export GIT_CONFIG_NOSYSTEM=1
  export TAP_DOCS_BASH32="${BATS_BASH32:-/bin/bash}"
  export TAP_DOCS_MODERN_BASH="${BATS_MODERN_BASH:-}"
  if [[ -z "${TAP_DOCS_MODERN_BASH}" ]]; then
    local candidate=""
    for candidate in /opt/homebrew/bin/bash /usr/local/bin/bash "$(command -v bash)"; do
      if [[ -x "${candidate}" ]] && "${candidate}" -c '(( BASH_VERSINFO[0] >= 5 ))' 2>/dev/null; then
        TAP_DOCS_MODERN_BASH="${candidate}"
        break
      fi
    done
  fi
  export TAP_DOCS_REPO_ROOT_LIVE="${BATS_REPO_ROOT:-$(cd "${BATS_TEST_DIRNAME}/.." && pwd -P)}"
  export TAP_DOCS_HELPER="${TAP_DOCS_REPO_ROOT_LIVE}/tests/helpers/tap_docs_helper.bash"
  export TAP_DOCS_UPDATE_SCRIPT="${TAP_DOCS_REPO_ROOT_LIVE}/scripts/update-tap-docs.sh"
  export TAP_DOCS_BOTTLES_SCRIPT="${TAP_DOCS_REPO_ROOT_LIVE}/scripts/update-readme-bottles.sh"
  export TAP_DOCS_HAS_BASH32=0

  [[ -f "${TAP_DOCS_HELPER}" ]] || {
    printf 'Missing tap docs helper: %s\n' "${TAP_DOCS_HELPER}" >&2
    return 1
  }
  [[ -x "${TAP_DOCS_UPDATE_SCRIPT}" ]] || {
    printf 'Missing executable update-tap-docs.sh: %s\n' "${TAP_DOCS_UPDATE_SCRIPT}" >&2
    return 1
  }
  [[ -x "${TAP_DOCS_BOTTLES_SCRIPT}" ]] || {
    printf 'Missing executable update-readme-bottles.sh: %s\n' "${TAP_DOCS_BOTTLES_SCRIPT}" >&2
    return 1
  }
  [[ -n "${TAP_DOCS_MODERN_BASH}" && -x "${TAP_DOCS_MODERN_BASH}" ]] || {
    printf 'Missing Bash 5+ interpreter: %s\n' "${TAP_DOCS_MODERN_BASH:-unset}" >&2
    return 1
  }

  local mod_ver=""
  mod_ver="$("${TAP_DOCS_MODERN_BASH}" --version | awk 'NR == 1 { print; exit }')"
  [[ "${mod_ver}" =~ version\ [5-9]\. ]] || {
    printf 'BATS_MODERN_BASH must identify Bash 5+ (got: %s)\n' "${mod_ver}" >&2
    return 1
  }

  local b32_ver=""
  if [[ -x "${TAP_DOCS_BASH32}" ]]; then
    b32_ver="$("${TAP_DOCS_BASH32}" --version | awk 'NR == 1 { print; exit }')"
  fi
  if [[ "${b32_ver}" =~ version\ 3\.2\. ]]; then
    TAP_DOCS_HAS_BASH32=1
  elif [[ "$(uname -s)" = "Darwin" ]]; then
    printf 'BATS_BASH32 must identify Bash 3.2 on Darwin (got: %s)\n' "${b32_ver:-missing}" >&2
    return 1
  fi
}

setup() {
  if [[ "${BATS_TEST_DESCRIPTION}" == "bash 3.2:"* ]] && [[ "${TAP_DOCS_HAS_BASH32:-0}" -ne 1 ]]; then
    skip "macOS Bash 3.2 interpreter is not installed on $(uname -s)"
  fi
  export GIT_CONFIG_GLOBAL=/dev/null
  export GIT_CONFIG_NOSYSTEM=1
  export HOME="${BATS_TEST_TMPDIR}/home"
  export TMPDIR="${BATS_TEST_TMPDIR}/tmp"
  mkdir -p "${HOME}" "${TMPDIR}"
}

run_helper_in_shell() {
  local shell_bin="$1"
  local fn_name="$2"
  local target_root="$3"
  # shellcheck disable=SC2016
  "${shell_bin}" -euo pipefail -c '
    source "$1"
    "$2" "$3"
  ' _ "${TAP_DOCS_HELPER}" "${fn_name}" "${target_root}"
}

create_valid_fixture_repo() {
  local repo="$1"
  mkdir -p "${repo}/Formula" "${repo}/docs/packages/manyan"

  cat >"${repo}/Formula/manyan.rb" <<'EOF'
class Manyan < Formula
  desc "Fast C11 TLA+ parser"
  homepage "https://example.invalid/manyan"
  url "https://example.invalid/manyan-1.0.0.tar.gz"
  sha256 "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  license "MIT"
end
EOF

  cat >"${repo}/docs/packages/manyan/AGENTS.md" <<'EOF'
# Manyan Package Guide
EOF

  cat >"${repo}/docs/packages/README.md" <<'EOF'
# Package Guides

| Package | Guide |
| :--- | :--- |
| `manyan` | [`docs/packages/manyan/AGENTS.md`](manyan/AGENTS.md) |
EOF

  cat >"${repo}/README.md" <<'EOF'
# Demo Formal Tap

## Domain Taxonomy

The tap organizes all **1** tool (**1** formula + **0** macOS casks) into three capability layers:

| Layer | Domain | Kind & Count | Primary Role |
| :--- | :--- | :--- | :--- |
| **1** | Native Non-JVM TLA+ Tooling | 1 formula | Native TLA+ tools |
| **2** | JVM & Proof TLA+ Tooling | 0 formulae | JVM TLA+ tools |
| **3** | Dafny & Pinned SMT Solvers | 0 formulae | Solvers and Dafny |

## Formula Catalog by Domain

### 1. Native Non-JVM TLA+ Tooling

| Formula | Upstream | Role |
| :--- | :--- | :--- |
| [`manyan`](Formula/manyan.rb) | `manyan` | Fast C11 TLA+ parser |

## Complete Formula & Cask Inventory
EOF

  cat >"${repo}/ABOUT.md" <<'EOF'
# About Demo Formal Tap

## Capability Domains

1. **Native Non-JVM TLA+ Tooling** (`1` formula) — native TLA+ tools
2. **JVM & Proof TLA+ Tooling** (`0` formulae) — JVM TLA+ tools
3. **Dafny & Pinned SMT Solvers** (`0` formulae) — solvers and Dafny

## Quick Links
EOF
}

verify_negative_fixtures() {
  local shell_bin="$1"
  local repo="${BATS_TEST_TMPDIR}/fixture-repo"
  create_valid_fixture_repo "${repo}"

  # Baseline fixture passes all checks.
  run_helper_in_shell "${shell_bin}" tap_docs_check_all "${repo}"

  # 1. Missing formula row in Formula Catalog by Domain must fail.
  local repo_missing_catalog="${BATS_TEST_TMPDIR}/fixture-missing-catalog"
  cp -R "${repo}" "${repo_missing_catalog}"
  cat >"${repo_missing_catalog}/Formula/tla-rs.rb" <<'EOF'
class TlaRs < Formula
  desc "Rust TLA+ checker"
  url "https://example.invalid/tla-rs-0.1.0.tar.gz"
  sha256 "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  license "Apache-2.0"
end
EOF
  local err="" rc=0
  err="$(run_helper_in_shell "${shell_bin}" tap_docs_check_formula_catalog "${repo_missing_catalog}" 2>&1)" || rc=$?
  [[ "${rc}" -ne 0 ]]
  grep -Fq "Formula/tla-rs.rb" <<<"${err}"

  # 2. Stale Domain Taxonomy / Capability Domains count must fail.
  local repo_stale_counts="${BATS_TEST_TMPDIR}/fixture-stale-counts"
  cp -R "${repo}" "${repo_stale_counts}"
  cp "${repo_stale_counts}/Formula/manyan.rb" "${repo_stale_counts}/Formula/second.rb"
  rc=0
  err="$(run_helper_in_shell "${shell_bin}" tap_docs_check_domain_taxonomy_counts "${repo_stale_counts}" 2>&1)" || rc=$?
  [[ "${rc}" -ne 0 ]]
  grep -Fq "Domain Taxonomy" <<<"${err}"
  grep -Fq "Capability Domains" <<<"${err}"

  # 3. Unlinked docs/packages/<pkg>/AGENTS.md must fail.
  local repo_unlinked_guide="${BATS_TEST_TMPDIR}/fixture-unlinked-guide"
  cp -R "${repo}" "${repo_unlinked_guide}"
  mkdir -p "${repo_unlinked_guide}/docs/packages/orphan"
  printf '# Orphan\n' >"${repo_unlinked_guide}/docs/packages/orphan/AGENTS.md"
  rc=0
  err="$(run_helper_in_shell "${shell_bin}" tap_docs_check_package_guides "${repo_unlinked_guide}" 2>&1)" || rc=$?
  [[ "${rc}" -ne 0 ]]
  grep -Fq "docs/packages/orphan/AGENTS.md" <<<"${err}"
}

verify_version_extraction_fixtures() {
  local shell_bin="$1"
  local repo="${BATS_TEST_TMPDIR}/fixture-version-extraction"
  mkdir -p "${repo}/Formula" "${repo}/Casks"

  cat >"${repo}/Formula/z3@4.16.rb" <<'EOF'
class Z3AT416 < Formula
  desc "Versioned Z3 fixture"
  homepage "https://github.com/Z3Prover/z3"
  url "https://github.com/Z3Prover/z3/archive/refs/tags/z3-4.16.0.tar.gz"
  sha256 "1111111111111111111111111111111111111111111111111111111111111111"
  license "MIT"

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0"
    sha256 cellar: :any, arm64_tahoe: "2222222222222222222222222222222222222222222222222222222222222222"
  end
end
EOF

  cat >"${repo}/Formula/tla-rs.rb" <<'EOF'
class TlaRs < Formula
  desc "Crates.io fixture"
  homepage "https://github.com/fabracht/tla-rs"
  url "https://static.crates.io/crates/tla-checker/tla-checker-0.24.12.crate"
  sha256 "3333333333333333333333333333333333333333333333333333333333333333"
  license "MIT"

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12"
    sha256 cellar: :any, arm64_tahoe: "4444444444444444444444444444444444444444444444444444444444444444"
  end
end
EOF

  local prov_json=""
  prov_json="$(PROVENANCE_REPO_ROOT="${repo}" "${shell_bin}" "${TAP_DOCS_REPO_ROOT_LIVE}/scripts/verify-provenance.sh" --parse-only --all-tags --json)"
  jq -e '.ok == true and (.results | length == 2)' <<<"${prov_json}" >/dev/null
  jq -e '.results[] | select(.formula == "z3@4.16" and .version == "4.16.0" and .release_tag == "z3@4.16-4.16.0")' <<<"${prov_json}" >/dev/null
  jq -e '.results[] | select(.formula == "tla-rs" and .version == "0.24.12" and .release_tag == "tla-rs-0.24.12")' <<<"${prov_json}" >/dev/null

  local docs_out=""
  docs_out="$(TAP_DOCS_REPO_ROOT="${repo}" "${shell_bin}" "${TAP_DOCS_UPDATE_SCRIPT}" --stdout)"
  # shellcheck disable=SC2016
  grep -Fq '| [`z3@4.16`](Formula/z3@4.16.rb) | `4.16.0` |' <<<"${docs_out}"
  # shellcheck disable=SC2016
  grep -Fq '| [`tla-rs`](Formula/tla-rs.rb) | `0.24.12` |' <<<"${docs_out}"
}

@test "bash 3.2: live README.md and ABOUT.md pass update-tap-docs.sh and update-readme-bottles.sh --check" {
  TAP_DOCS_REPO_ROOT="${TAP_DOCS_REPO_ROOT_LIVE}" "${TAP_DOCS_BASH32}" "${TAP_DOCS_UPDATE_SCRIPT}" --check
  PROVENANCE_REPO_ROOT="${TAP_DOCS_REPO_ROOT_LIVE}" README_BOTTLES_FILE="${TAP_DOCS_REPO_ROOT_LIVE}/README.md" \
    "${TAP_DOCS_BASH32}" "${TAP_DOCS_BOTTLES_SCRIPT}" --check
}

@test "bash 3.2: live README.md Domain Taxonomy, Formula Catalog, ABOUT.md Capability Domains, and docs/packages/README.md stay synchronized" {
  run_helper_in_shell "${TAP_DOCS_BASH32}" tap_docs_check_all "${TAP_DOCS_REPO_ROOT_LIVE}"
}

@test "bash 3.2: negative fixtures reject missing catalog entries, stale counts, and unlinked package guides" {
  verify_negative_fixtures "${TAP_DOCS_BASH32}"
}

@test "bash 3.2: version extraction handles versioned @ formulae and crates.io .crate URLs" {
  verify_version_extraction_fixtures "${TAP_DOCS_BASH32}"
}

@test "bash 5+: live README.md and ABOUT.md pass update-tap-docs.sh and update-readme-bottles.sh --check" {
  TAP_DOCS_REPO_ROOT="${TAP_DOCS_REPO_ROOT_LIVE}" "${TAP_DOCS_MODERN_BASH}" "${TAP_DOCS_UPDATE_SCRIPT}" --check
  PROVENANCE_REPO_ROOT="${TAP_DOCS_REPO_ROOT_LIVE}" README_BOTTLES_FILE="${TAP_DOCS_REPO_ROOT_LIVE}/README.md" \
    "${TAP_DOCS_MODERN_BASH}" "${TAP_DOCS_BOTTLES_SCRIPT}" --check
}

@test "bash 5+: live README.md Domain Taxonomy, Formula Catalog, ABOUT.md Capability Domains, and docs/packages/README.md stay synchronized" {
  run_helper_in_shell "${TAP_DOCS_MODERN_BASH}" tap_docs_check_all "${TAP_DOCS_REPO_ROOT_LIVE}"
}

@test "bash 5+: negative fixtures reject missing catalog entries, stale counts, and unlinked package guides" {
  verify_negative_fixtures "${TAP_DOCS_MODERN_BASH}"
}

@test "bash 5+: version extraction handles versioned @ formulae and crates.io .crate URLs" {
  verify_version_extraction_fixtures "${TAP_DOCS_MODERN_BASH}"
}
