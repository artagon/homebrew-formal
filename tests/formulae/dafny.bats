#!/usr/bin/env bats
# Isolated contract test for Formula/dafny.rb .NET 10, telemetry opt-out, and Z3 4.16.0 pinning.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/dafny.rb declares MIT license, dotnet@10, z3@4.16 pin, telemetry opt-out, and drift guard" {
  local formula="${REPO_ROOT}/Formula/dafny.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'depends_on "dotnet@10"' "${formula}"
  grep -Fq 'depends_on "artagon/formal/z3@4.16"' "${formula}"
  grep -Fq 'DOTNET_CLI_TELEMETRY_OPTOUT' "${formula}"
  grep -Fq 'DefaultZ3Version = "4.16.0";' "${formula}"
  grep -Fq 'DAFNY_PINNED_Z3' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
