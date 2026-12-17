#!/usr/bin/env bats
# Isolated contract test for Formula/tree-sitter-tlaplus-cfg.rb commit pin and ast-grep symbol metadata.

setup_file() {
  bats_require_minimum_version 1.5.0
  REPO_ROOT="$(cd "${BATS_TEST_DIRNAME}/../.." && pwd -P)"
  export REPO_ROOT
}

@test "Formula/tree-sitter-tlaplus-cfg.rb declares BSD-3-Clause license, commit pin, and ast-grep caveats" {
  local formula="${REPO_ROOT}/Formula/tree-sitter-tlaplus-cfg.rb"
  [ -f "${formula}" ]
  grep -Fq 'license "BSD-3-Clause"' "${formula}"
  grep -Fq 'libtree-sitter-tlaplus-cfg' "${formula}"
  grep -Fq 'tree_sitter_tlaplus_cfg' "${formula}"
  grep -Fq 'afc588ce622ad71ab0bd08f6dd4e0b80bc8beb9c' "${formula}"
  ! grep -Eq '^[[:space:]]*url[[:space:]].*#\{version\}' "${formula}"
}
