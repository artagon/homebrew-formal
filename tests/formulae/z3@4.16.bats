#!/usr/bin/env bats
# Isolated contract test for Formula/z3@4.16.rb metadata and keg-only pin.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/z3@4.16.rb declares MIT license, keg_only versioned pin, 4.16.x livecheck, and literal URL" {
  local formula="${REPO_ROOT}/Formula/z3@4.16.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'keg_only :versioned_formula' "${formula}"
  grep -Fq 'livecheck do' "${formula}"
  grep -Fq '4.16.0' "${formula}"
  ! grep -Fq '#{version}' "${formula}"
}
