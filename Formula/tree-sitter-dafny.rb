class TreeSitterDafny < Formula
  desc "Tree-sitter grammar for the Dafny verification-aware language"
  homepage "https://github.com/hath995/tree-sitter-dafny"
  url "https://github.com/hath995/tree-sitter-dafny/archive/8085572ab23ba703a1f5c1cf753136a3508c68a6.tar.gz"
  version "0.1.0-20260630"
  sha256 "ecb74709f13bac4a34ee33992490cea8bd3844d4983c5ae7a4f99deb94466fc4"
  license "MIT"
  head "https://github.com/hath995/tree-sitter-dafny.git", branch: "main"

  livecheck do
    skip "Upstream has no tagged releases yet; pinned to commit 8085572ab23b"
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tree-sitter-dafny-0.1.0-20260630"
    sha256 cellar: :any, arm64_tahoe:  "233c9b5c62d5585a1b16e3c93e598253a1387e2b846dda1ad36ddb60740e5db7"
    sha256 cellar: :any, arm64_linux:  "26e5ed3ec3323c2c778ef8a045312cb466c81f56d26cb4b161019f11c6614003"
    sha256 cellar: :any, x86_64_linux: "d113e58442524df1a2c51d07acba726020db2929e93143baebc2226e4a535873"
  end

  depends_on "tree-sitter-cli" => :test

  def install
    lib.mkpath
    # src/parser.c is ~55.6 MB and already sets `#pragma optimize off`; compile
    # at -O1 to keep peak compiler RSS modest across macOS and Linux runners.
    system ENV.cc, "-std=c11", "-O1", "-fPIC", "-shared", "-Isrc",
           "src/parser.c", "src/scanner.c",
           "-o", lib/shared_library("libtree-sitter-dafny")

    pkgshare.install "src"
    %w[LICENSE README.md grammar.js queries tree-sitter.json].each do |path|
      pkgshare.install path if File.exist?(path)
    end
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tree-sitter-dafny

      Load dynamically in `ast-grep` (`sgconfig.yml`) with `--custom-languages allow`:
        customLanguages:
          dafny:
            libraryPath: #{opt_lib}/#{shared_library("libtree-sitter-dafny")}
            languageSymbol: tree_sitter_dafny
            extensions: [dfy]
            expandoChar: _
    EOS
  end

  test do
    (testpath/"Demo.dfy").write <<~DAFNY
      method Inc(x: int) returns (y: int)
        ensures y == x + 1
      {
        y := x + 1;
      }
    DAFNY
    library = lib/shared_library("libtree-sitter-dafny")
    tree = shell_output("tree-sitter parse --lib-path #{library} --lang-name dafny #{testpath}/Demo.dfy")
    assert_match "method", tree
    refute_match "ERROR", tree
  end
end
