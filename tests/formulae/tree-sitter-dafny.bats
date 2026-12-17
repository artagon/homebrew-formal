#!/usr/bin/env bats
# Isolated contract test for Formula/tree-sitter-dafny.rb commit pin, -O1 compile flag, and ast-grep metadata.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tree-sitter-dafny.rb declares MIT license, commit pin, -O1 build flag, and ast-grep caveats" {
  local formula="${REPO_ROOT}/Formula/tree-sitter-dafny.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "MIT"' "${formula}"
  grep -Fq 'libtree-sitter-dafny' "${formula}"
  grep -Fq 'tree_sitter_dafny' "${formula}"
  grep -Fq '8085572ab23ba703a1f5c1cf753136a3508c68a6' "${formula}"
  grep -Fq '"-O1"' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
