#!/usr/bin/env bats
# Isolated Bash 3.2 and Bash 5+ tests for scripts/ci/mirror-upstream.sh (E1.7).

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd -P)"
  export REPO_ROOT
  export MIRROR_SCRIPT="${REPO_ROOT}/scripts/ci/mirror-upstream.sh"

  BASH32_BIN="${BATS_BASH32:-/bin/bash}"
  HAS_BASH32=0
  if [[ -x "${BASH32_BIN}" ]] && "${BASH32_BIN}" -c '(( BASH_VERSINFO[0] == 3 ))' 2>/dev/null; then
    HAS_BASH32=1
  fi
  export BASH32_BIN HAS_BASH32

  MODERN_BASH_BIN=""
  local candidate=""
  for candidate in /opt/homebrew/bin/bash /usr/local/bin/bash "$(command -v bash)"; do
    if [[ -x "${candidate}" ]] && "${candidate}" -c '(( BASH_VERSINFO[0] >= 5 ))' 2>/dev/null; then
      MODERN_BASH_BIN="${candidate}"
      break
    fi
  done
  if [[ -z "${MODERN_BASH_BIN}" ]]; then
    echo "Modern Bash 5+ interpreter not found" >&2
    return 1
  fi
  export MODERN_BASH_BIN
}

setup() {
  if [[ "${BATS_TEST_DESCRIPTION}" == *"(bash 3.2)"* ]] && [[ "${HAS_BASH32:-0}" -ne 1 ]]; then
    skip "macOS Bash 3.2 not available on $(uname -s)"
  fi
  TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/mirror-upstream-test.XXXXXX")"
  export TEST_ROOT
}

teardown() {
  if [[ -n "${TEST_ROOT:-}" && -d "${TEST_ROOT}" ]]; then
    rm -rf -- "${TEST_ROOT}" || true
  fi
}

make_fixture() {
  local dir="$1"
  local bad_digest="${2:-0}"
  mkdir -p "${dir}"
  printf 'arm64-darwin-payload\n' >"${dir}/tlapm-1.6.0-pre-arm64-darwin.tar.gz"
  printf 'aarch64-linux-payload\n' >"${dir}/tlapm-1.6.0-pre-aarch64-linux-gnu.tar.gz"
  printf 'x86_64-linux-payload\n' >"${dir}/tlapm-1.6.0-pre-x86_64-linux-gnu.tar.gz"

  local s1 s2 s3
  s1="$(shasum -a 256 "${dir}/tlapm-1.6.0-pre-arm64-darwin.tar.gz" | cut -d ' ' -f 1)"
  s2="$(shasum -a 256 "${dir}/tlapm-1.6.0-pre-aarch64-linux-gnu.tar.gz" | cut -d ' ' -f 1)"
  s3="$(shasum -a 256 "${dir}/tlapm-1.6.0-pre-x86_64-linux-gnu.tar.gz" | cut -d ' ' -f 1)"
  if [[ "${bad_digest}" -eq 1 ]]; then
    s1="0000000000000000000000000000000000000000000000000000000000000000"
  fi

  cat >"${dir}/release.json" <<JSON
{
  "published_at": "2026-12-16T09:48:45Z",
  "target_commitish": "main",
  "assets": [
    {
      "name": "tlapm-1.6.0-pre-arm64-darwin.tar.gz",
      "digest": "sha256:${s1}",
      "updated_at": "2026-12-16T09:48:45Z",
      "browser_download_url": "https://example.invalid/arm64-darwin"
    },
    {
      "name": "tlapm-1.6.0-pre-aarch64-linux-gnu.tar.gz",
      "digest": "sha256:${s2}",
      "updated_at": "2026-12-16T09:48:45Z",
      "browser_download_url": "https://example.invalid/aarch64-linux"
    },
    {
      "name": "tlapm-1.6.0-pre-x86_64-linux-gnu.tar.gz",
      "digest": "sha256:${s3}",
      "updated_at": "2026-12-16T09:48:45Z",
      "browser_download_url": "https://example.invalid/x86_64-linux"
    }
  ]
}
JSON
}

exercise_mirror_script() {
  local shell_bin="$1"
  "${shell_bin}" -n "${MIRROR_SCRIPT}"

  local good="${TEST_ROOT}/good"
  local out_dir="${TEST_ROOT}/out"
  make_fixture "${good}" 0

  run env MIRROR_UPSTREAM_FIXTURE_DIR="${good}" \
    "${shell_bin}" "${MIRROR_SCRIPT}" --dry-run --snapshot-tag mirror-tlapm-2026.12.16 --out-dir "${out_dir}"
  [ "${status}" -eq 0 ]
  [[ "${output}" == *"Dry-run verified 3 assets"* ]]
  [ -f "${out_dir}/SHA256SUMS" ]
  [ -f "${out_dir}/RELEASE_NOTES.md" ]

  local bad="${TEST_ROOT}/bad"
  make_fixture "${bad}" 1
  run env MIRROR_UPSTREAM_FIXTURE_DIR="${bad}" \
    "${shell_bin}" "${MIRROR_SCRIPT}" --dry-run --snapshot-tag mirror-tlapm-2026.12.16
  [ "${status}" -ne 0 ]
  [[ "${output}" == *"digest mismatch"* ]]
}

@test "mirror-upstream.sh (bash 3.2): verifies 3-platform digest parity and rejects mismatch" {
  exercise_mirror_script "${BASH32_BIN}"
}

@test "mirror-upstream.sh (bash 5+): verifies 3-platform digest parity and rejects mismatch" {
  exercise_mirror_script "${MODERN_BASH_BIN}"
}
