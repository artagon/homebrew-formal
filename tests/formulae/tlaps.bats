#!/usr/bin/env bats
# Isolated contract test for Formula/tlaps.rb mirror pin, telemetry patch, and SANY guard.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tlaps.rb declares composite license, mirror pin, telemetry patch, SANY guard, and license inventory" {
  local formula="${REPO_ROOT}/Formula/tlaps.rb"
  [ -f "${formula}" ]
  grep -Fq 'license all_of: ["BSD-2-Clause", "MIT", "BSD-3-Clause", "LGPL-2.1-or-later"]' "${formula}"
  grep -Fq 'mirror-tlapm-2026.12.16' "${formula}"
  grep -Fq 'tlaplus-disable-telemetry.patch' "${formula}"
  grep -Fq 'refusing --parser SANY with unsafe path or shell metacharacters' "${formula}"
  grep -Fq 'LICENSES_SUMMARY.txt' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
