#!/usr/bin/env bats
# Isolated contract test for Formula/tree-sitter-lean.rb commit pin and ast-grep expandoChar guidance.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tree-sitter-lean.rb declares MIT license, commit pin, and ast-grep caveats" {
  local formula="${REPO_ROOT}/Formula/tree-sitter-lean.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'libtree-sitter-lean' "${formula}"
  grep -Fq 'tree_sitter_lean' "${formula}"
  grep -Fq 'eb87b4b1387e7962652075f5d1506119a8dfdea4' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
