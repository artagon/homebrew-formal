#!/usr/bin/env bats
# Isolated contract test for Formula/tla-rs.rb metadata and crates.io locked build.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tla-rs.rb declares dual MIT/Apache-2.0 license, crate livecheck, deny_network_access, and literal URL" {
  local formula="${REPO_ROOT}/Formula/tla-rs.rb"
  [ -f "${formula}" ]
  grep -Fq 'license any_of: ["MIT", "Apache-2.0"]' "${formula}"
  grep -Fq 'strategy :crate' "${formula}"
  grep -Fq 'deny_network_access!' "${formula}"
  ! grep -Fq '#{version}' "${formula}"
}
