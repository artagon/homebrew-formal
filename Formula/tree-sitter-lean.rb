class TreeSitterLean < Formula
  desc "Tree-sitter ABI 15 grammar for the Lean 4 theorem prover"
  homepage "https://github.com/Julian/tree-sitter-lean"
  url "https://github.com/Julian/tree-sitter-lean/archive/eb87b4b1387e7962652075f5d1506119a8dfdea4.tar.gz"
  version "0.2.0-20261201"
  sha256 "31214e2673014a982d8c1227fa64fe41324f5f2378d5d6198a84b38c01cbe966"
  license "MIT"
  head "https://github.com/Julian/tree-sitter-lean.git", branch: "main"

  livecheck do
    skip "Upstream has no tagged releases yet; pinned to commit eb87b4b1387e"
  end

  depends_on "tree-sitter-cli" => :test

  def install
    lib.mkpath
    system ENV.cc, "-std=c11", "-O2", "-fPIC", "-shared", "-Isrc",
           "src/parser.c", "src/scanner.c",
           "-o", lib/shared_library("libtree-sitter-lean")

    pkgshare.install "src"
    %w[LICENSE README.md grammar.js queries tree-sitter.json].each do |path|
      pkgshare.install path if File.exist?(path)
    end
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tree-sitter-lean

      Load dynamically in `ast-grep` (`sgconfig.yml`) with `--custom-languages allow`:
        customLanguages:
          lean:
            libraryPath: #{opt_lib}/#{shared_library("libtree-sitter-lean")}
            languageSymbol: tree_sitter_lean
            extensions: [lean]
            expandoChar: _

      Note: Use `expandoChar: _` (never `µ`, which `scanner.c` rejects, and never
      `μ`, which collides with Mathlib measures).
    EOS
  end

  test do
    (testpath/"Demo.lean").write <<~LEAN
      theorem add_zero_right (n : Nat) : n + 0 = n := by
        simp
    LEAN
    library = lib/shared_library("libtree-sitter-lean")
    tree = shell_output("tree-sitter parse --lib-path #{library} --lang-name lean #{testpath}/Demo.lean")
    assert_match "theorem", tree
    refute_match "ERROR", tree
  end
end
