#!/usr/bin/env bats
# Isolated contract test for Formula/apalache.rb metadata, telemetry patch, and server guard.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/apalache.rb declares Apache-2.0 license, telemetry patch, fail-closed server guard, and solver inventory" {
  local formula="${REPO_ROOT}/Formula/apalache.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "Apache-2.0"' "${formula}"
  grep -Fq 'tlaplus-disable-telemetry.patch' "${formula}"
  grep -Fq 'APALACHE_ALLOW_WILDCARD_BIND' "${formula}"
  grep -Fq 'SOLVER_NOTICES.txt' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
