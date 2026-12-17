class TreeSitterTlaplus < Formula
  desc "Tree-sitter grammar for TLA+ and PlusCal with scanner UB fixes"
  homepage "https://github.com/tlaplus-community/tree-sitter-tlaplus"
  url "https://github.com/tlaplus-community/tree-sitter-tlaplus/archive/refs/tags/1.5.0.tar.gz"
  sha256 "6472553f18a4031bb1f5dc925984b9971311313d3956ebf7d60e00f420656622"
  license "MIT"
  head "https://github.com/tlaplus-community/tree-sitter-tlaplus.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tree-sitter-tlaplus-1.5.0"
    sha256 cellar: :any, arm64_tahoe:  "968fd40f50cb9a2345a96ae8cb3a4cbdc3335523fb0daaaaf63bea785d743dcc"
    sha256 cellar: :any, arm64_linux:  "c18b740ec26b04733bbfaa015371f0da6707ffec660eecb201857979b450a98f"
    sha256 cellar: :any, x86_64_linux: "9988cbcd078e4eebb9c8ddde147357ab0fee67468c350949b001cd92336c5742"
  end

  depends_on "tree-sitter-cli" => :test

  # Upstream post-1.5.0 fixes: tree-sitter.json metadata and two scanner.c UB fixes.
  patch do
    url "https://github.com/tlaplus-community/tree-sitter-tlaplus/commit/2d831940c782850f64dabf5b7b17e9e51f7f0ebb.patch?full_index=1"
    sha256 "337cb474b040148e307a43c97ea94ba3066f9c63657946d014b5fc0708e3c515"
  end

  patch do
    url "https://github.com/tlaplus-community/tree-sitter-tlaplus/commit/8d749f9a598b47b7110c7340006c8eb8a9552566.patch?full_index=1"
    sha256 "8359c29602e530817ca87dfc4a515160bdbb80aad0d05a88b66f5ef002f934b2"
  end

  patch do
    url "https://github.com/tlaplus-community/tree-sitter-tlaplus/commit/add40814fda369f6efd989977b2c498aaddde984.patch?full_index=1"
    sha256 "9f94eb80707b931508ea8afc985190784bdf52279f03e7bdf7cdb06795662369"
  end

  def install
    lib.mkpath
    system ENV.cc, "-std=c11", "-O2", "-fPIC", "-shared", "-Isrc",
           "src/parser.c", "src/scanner.c",
           "-o", lib/shared_library("libtree-sitter-tlaplus")

    pkgshare.install "LICENSE", "README.md", "grammar.js", "queries", "src"
    pkgshare.install "tree-sitter.json" if File.exist?("tree-sitter.json")
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tree-sitter-tlaplus

      Load dynamically in `ast-grep` (`sgconfig.yml`) with `--custom-languages allow`:
        customLanguages:
          tlaplus:
            libraryPath: #{opt_lib}/#{shared_library("libtree-sitter-tlaplus")}
            languageSymbol: tree_sitter_tlaplus
            extensions: [tla]
            expandoChar: _

      Note: TLA+ identifiers require at least one ASCII letter, so ast-grep
      rules must write `$_X` / `$$$_X` rather than bare `$_` / `$$$`.
    EOS
  end

  test do
    (testpath/"Counter.tla").write <<~TLA
      ---- MODULE Counter ----
      EXTENDS Naturals
      VARIABLE x
      Init == x = 0
      Next == x' = x + 1
      ====
    TLA
    library = lib/shared_library("libtree-sitter-tlaplus")
    tree = shell_output("tree-sitter parse --lib-path #{library} --lang-name tlaplus #{testpath}/Counter.tla")
    assert_match "module", tree
    refute_match "ERROR", tree
  end
end
