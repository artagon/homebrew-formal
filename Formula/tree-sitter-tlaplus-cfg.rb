class TreeSitterTlaplusCfg < Formula
  desc "Tree-sitter grammar for TLA+ TLC configuration (.cfg) files"
  homepage "https://github.com/Akanoa/tree-sitter-tlaplus-cfg"
  url "https://github.com/Akanoa/tree-sitter-tlaplus-cfg/archive/afc588ce622ad71ab0bd08f6dd4e0b80bc8beb9c.tar.gz"
  version "0.1.0-20260215"
  sha256 "6bee090e6836f384fc254d2fd69de48f9dc0da1b2cb2f48cc9fa1b0fe9fabd89"
  license "BSD-3-Clause"
  head "https://github.com/Akanoa/tree-sitter-tlaplus-cfg.git", branch: "main"

  livecheck do
    skip "Upstream has no tagged releases yet; pinned to commit afc588ce622a"
  end

  depends_on "tree-sitter-cli" => :test

  def install
    lib.mkpath
    system ENV.cc, "-std=c11", "-O2", "-fPIC", "-shared", "-Isrc",
           "src/parser.c",
           "-o", lib/shared_library("libtree-sitter-tlaplus-cfg")

    pkgshare.install "src"
    %w[LICENSE README.md grammar.js queries tree-sitter.json].each do |path|
      pkgshare.install path if File.exist?(path)
    end
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tree-sitter-tlaplus-cfg

      Load dynamically in `ast-grep` (`sgconfig.yml`) with `--custom-languages allow`
      (scope `.cfg` paths in polyglot repositories using rule `files:` filters):
        customLanguages:
          tlaplus_cfg:
            libraryPath: #{opt_lib}/#{shared_library("libtree-sitter-tlaplus-cfg")}
            languageSymbol: tree_sitter_tlaplus_cfg
            extensions: [cfg]
            expandoChar: _
    EOS
  end

  test do
    (testpath/"Counter.cfg").write <<~CFG
      SPECIFICATION Spec
      INVARIANT TypeOK
      CHECK_DEADLOCK FALSE
    CFG
    library = lib/shared_library("libtree-sitter-tlaplus-cfg")
    tree = shell_output(
      "tree-sitter parse --lib-path #{library} --lang-name tlaplus_cfg #{testpath}/Counter.cfg",
    )
    assert_match "specification", tree
    assert_match "invariants", tree
    assert_match "check_deadlock", tree
    refute_match "ERROR", tree
  end
end
