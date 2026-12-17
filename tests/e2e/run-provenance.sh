#!/usr/bin/env bash
# run-provenance.sh — Verify SLSA v1, bottle-lineage/v1, Sigstore cosign v3,
# SBOM, Homebrew attestation, and air-gapped offline verification across all
# published `artagon/formal` formulae with zero skipped cosign checks.
#
# Compatible with macOS /bin/bash 3.2 and Bash 5+ under `set -euo pipefail`.
# shellcheck disable=SC2310,SC2312

set -euo pipefail
export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd -P)"
VERIFY_SCRIPT="${REPO_ROOT}/scripts/verify-provenance.sh"

BOTTLE_TAG="${BOTTLE_TAG:-arm64_tahoe}"
VERIFY_ALL_TAGS="${VERIFY_ALL_TAGS:-false}"

work_dir="$(mktemp -d "${TMPDIR:-/tmp}/formal-e2e-prov.XXXXXXXXXX")"
# Invoked indirectly via `trap cleanup EXIT`.
# shellcheck disable=SC2329
cleanup()
{
  local rc=$?
  if [[ -n "${work_dir}" && -d "${work_dir}" ]]
  then
    rm -rf -- "${work_dir}" || true
  fi
  return "${rc}"
}
trap cleanup EXIT

sha256_file()
{
  local file="$1"
  if command -v sha256sum >/dev/null 2>&1
  then
    sha256sum "${file}" | awk '{ print $1 }'
  else
    shasum -a 256 "${file}" | awk '{ print $1 }'
  fi
}

formula_files=("${REPO_ROOT}"/Formula/*.rb)
formula_count="${#formula_files[@]}"
if [[ "${formula_count}" -eq 0 ]]
then
  printf 'e2e-provenance: no Formula/*.rb files found under %s\n' "${REPO_ROOT}" >&2
  exit 1
fi

printf '==> Verifying %d formulae for bottle tag %s (--require-cosign --homebrew)\n' \
  "${formula_count}" "${BOTTLE_TAG}"

native_json="${work_dir}/native.json"
"${VERIFY_SCRIPT}" \
  --all \
  --bottle-tag "${BOTTLE_TAG}" \
  --require-cosign \
  --homebrew \
  --json >"${native_json}"

jq -e --argjson expected "${formula_count}" '
  .schema == "artagon-verify-provenance/v1"
  and .ok == true
  and .mode == "online"
  and .failed == 0
  and .checked == $expected
  and .passed == $expected
  and (
    [.results[] | select(
      .checks.bottle_sha256 != "passed"
      or .checks.slsa_attestation != "passed"
      or .checks.lineage_attestation != "passed"
      or .checks.cosign_blob != "passed"
      or .checks.cosign_spdx != "passed"
      or .checks.spdx_sbom != "passed"
      or .checks.cyclonedx_sbom != "passed"
      or .checks.homebrew_verify != "passed"
    )] | length
  ) == 0
' "${native_json}" >/dev/null

printf '  [OK] %d/%d native %s bottles passed all checks (0 skipped cosign, 0 failed)\n' \
  "${formula_count}" "${formula_count}" "${BOTTLE_TAG}"

if [[ "${VERIFY_ALL_TAGS}" == "true" ]]
then
  expected_all=$((formula_count * 3))
  printf '==> Verifying all %d cross-platform bottle tags (--all --all-tags --require-cosign)\n' \
    "${expected_all}"
  all_json="${work_dir}/all-tags.json"
  "${VERIFY_SCRIPT}" \
    --all \
    --all-tags \
    --require-cosign \
    --json >"${all_json}"

  jq -e --argjson expected "${expected_all}" '
    .schema == "artagon-verify-provenance/v1"
    and .ok == true
    and .mode == "online"
    and .failed == 0
    and .checked == $expected
    and .passed == $expected
    and (
      [.results[] | select(
        .checks.bottle_sha256 != "passed"
        or .checks.slsa_attestation != "passed"
        or .checks.lineage_attestation != "passed"
        or .checks.cosign_blob != "passed"
        or .checks.cosign_spdx != "passed"
        or .checks.spdx_sbom != "passed"
        or .checks.cyclonedx_sbom != "passed"
      )] | length
    ) == 0
  ' "${all_json}" >/dev/null

  printf '  [OK] %d/%d cross-platform bottles passed (0 skipped cosign, 0 failed)\n' \
    "${expected_all}" "${expected_all}"

  printf '==> Verifying air-gapped offline provenance round-trip (manyan)\n'
  bundle_dir="${work_dir}/bundles"
  root_dir="${work_dir}/trusted-root"
  mkdir -p "${bundle_dir}" "${root_dir}"

  "${VERIFY_SCRIPT}" \
    --save-bundles "${bundle_dir}" \
    --bottle-tag "${BOTTLE_TAG}" \
    --require-cosign \
    manyan >/dev/null

  trusted_root_file="${root_dir}/trusted_root.jsonl"
  mv "${bundle_dir}/trusted_root.jsonl" "${trusted_root_file}"
  trusted_root_sha="$(
    set -e
    sha256_file "${trusted_root_file}"
  )"

  offline_json="${work_dir}/offline.json"
  "${VERIFY_SCRIPT}" \
    --offline \
    --bundle-dir "${bundle_dir}" \
    --trusted-root "${trusted_root_file}" \
    --trusted-root-sha256 "${trusted_root_sha}" \
    --bottle-tag "${BOTTLE_TAG}" \
    --require-cosign \
    --json \
    manyan >"${offline_json}"

  jq -e '
    .schema == "artagon-verify-provenance/v1"
    and .ok == true
    and .mode == "offline"
    and .checked == 1
    and .passed == 1
    and .failed == 0
    and .results[0].checks.slsa_attestation == "passed"
    and .results[0].checks.lineage_attestation == "passed"
    and .results[0].checks.cosign_blob == "passed"
    and .results[0].checks.cosign_spdx == "passed"
  ' "${offline_json}" >/dev/null

  printf '  [OK] Offline provenance verification passed with pinned trusted root %s\n' \
    "${trusted_root_sha}"
fi
