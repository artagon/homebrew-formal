class TreeSitterQuint < Formula
  desc "Tree-sitter ABI 15 grammar for the Quint specification language"
  homepage "https://github.com/LegacyCodeHQ/tree-sitter-quint"
  url "https://github.com/LegacyCodeHQ/tree-sitter-quint/archive/refs/tags/v0.34.0.tar.gz"
  sha256 "6a5e909640b0b9219382d68431556e07b702002e00e5b484157b5a23599efeb3"
  license "Apache-2.0"
  head "https://github.com/LegacyCodeHQ/tree-sitter-quint.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "tree-sitter-cli" => :test

  def install
    lib.mkpath
    system ENV.cc, "-std=c11", "-O2", "-fPIC", "-shared", "-Isrc",
           "src/parser.c", "src/scanner.c",
           "-o", lib/shared_library("libtree-sitter-quint")

    pkgshare.install "src"
    %w[LICENSE README.md grammar.js queries tree-sitter.json].each do |path|
      pkgshare.install path if File.exist?(path)
    end
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tree-sitter-quint

      Load dynamically in `ast-grep` (`sgconfig.yml`) with `--custom-languages allow`:
        customLanguages:
          quint:
            libraryPath: #{opt_lib}/#{shared_library("libtree-sitter-quint")}
            languageSymbol: tree_sitter_quint
            extensions: [qnt, quint]
            expandoChar: _
    EOS
  end

  test do
    (testpath/"counter.qnt").write <<~QUINT
      module counter {
        var x: int
        action init = x' = 0
        action step = x' = x + 1
        val inv = x >= 0
      }
    QUINT
    library = lib/shared_library("libtree-sitter-quint")
    tree = shell_output("tree-sitter parse --lib-path #{library} --lang-name quint #{testpath}/counter.qnt")
    assert_match "module", tree
    refute_match "ERROR", tree
  end
end
