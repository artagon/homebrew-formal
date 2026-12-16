#!/usr/bin/env bats
# Isolated contract test for Formula/tlauc.rb metadata and crates.io locked build.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tlauc.rb declares MIT license, crate livecheck, deny_network_access, and literal URL" {
  local formula="${REPO_ROOT}/Formula/tlauc.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'strategy :crate' "${formula}"
  grep -Fq 'deny_network_access!' "${formula}"
  ! grep -Fq '#{version}' "${formula}"
}
