#!/usr/bin/env bats
# Isolated contract test for Formula/tlapm-mcp.rb wrapper, tlaps binding, and stdio MCP test.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tlapm-mcp.rb declares MIT license, deny_network_access, tlaps dependency, and wrapper" {
  local formula="${REPO_ROOT}/Formula/tlapm-mcp.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'depends_on "artagon/formal/tlaps"' "${formula}"
  grep -Fq 'deny_network_access!' "${formula}"
  grep -Fq 'formula_opt_bin("artagon/formal/tlaps")' "${formula}"
  grep -Fq 'chmod 0755, libexec/"tlapm-mcp"' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
