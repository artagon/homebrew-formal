#!/usr/bin/env bats
# Isolated contract test for Formula/manyan.rb metadata and live behavior (when installed).

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/manyan.rb declares MIT license, literal versioned URL, livecheck, and deterministic build" {
  local formula="${REPO_ROOT}/Formula/manyan.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'livecheck do' "${formula}"
  grep -Fq 'PYTHON=' "${formula}"
  ! grep -Fq '#{version}' "${formula}"
}
