#!/usr/bin/env bats
# Isolated contract test for Formula/tree-sitter-quint.rb Apache-2.0 license and ast-grep metadata.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tree-sitter-quint.rb declares Apache-2.0 license, livecheck, and ast-grep caveats" {
  local formula="${REPO_ROOT}/Formula/tree-sitter-quint.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "Apache-2.0"' "${formula}"
  grep -Fq 'libtree-sitter-quint' "${formula}"
  grep -Fq 'tree_sitter_quint' "${formula}"
  grep -Fq 'extensions: [qnt, quint]' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
