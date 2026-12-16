#!/usr/bin/env bats
# Isolated contract test for Formula/tlaplus-tlx.rb metadata and offline Cargo build.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tlaplus-tlx.rb declares MIT license, github_latest livecheck, deny_network_access, and literal URL" {
  local formula="${REPO_ROOT}/Formula/tlaplus-tlx.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'strategy :github_latest' "${formula}"
  grep -Fq 'deny_network_access!' "${formula}"
  ! grep -Fq '#{version}' "${formula}"
}
