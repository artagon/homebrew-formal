#!/usr/bin/env bats
# Isolated contract test for Formula/tree-sitter-tlaplus.rb UB patches and ast-grep symbol metadata.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tree-sitter-tlaplus.rb declares MIT license, scanner UB patches, and ast-grep caveats" {
  local formula="${REPO_ROOT}/Formula/tree-sitter-tlaplus.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'libtree-sitter-tlaplus' "${formula}"
  grep -Fq 'tree_sitter_tlaplus' "${formula}"
  grep -Fq 'add40814fda369f6efd989977b2c498aaddde984' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
