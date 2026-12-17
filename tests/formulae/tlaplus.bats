#!/usr/bin/env bats
# Isolated contract test for Formula/tlaplus.rb metadata and telemetry patch.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tlaplus.rb declares MIT license, CalVer livecheck, telemetry patch, and CommunityModules resource" {
  local formula="${REPO_ROOT}/Formula/tlaplus.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'tlaplus-disable-telemetry.patch' "${formula}"
  grep -Fq 'resource "community-modules"' "${formula}"
  grep -Fq 'deny_network_access!' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
