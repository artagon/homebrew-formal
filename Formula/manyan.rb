class Manyan < Formula
  desc "Fast C11 TLC-compatible TLA+ model checker, symbolic checker, and linter"
  homepage "https://github.com/soasme/manyan"
  url "https://github.com/soasme/manyan/archive/refs/tags/v0.29.3.tar.gz"
  sha256 "c0ea8a27c2f7c20810b28e7f1de5bf8b243db171baab75a0150573c5b3e2fbcc"
  license "MIT"
  head "https://github.com/soasme/manyan.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/manyan-0.29.2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "88341e045755c10b043289d25ea71561b6627c72fba1070c57508daab4a59010"
    sha256 cellar: :any,                 arm64_linux:  "323fb1f0e08c1b54a035bffe2d93a1457c5f3729a5a5a18efba3eced3598c672"
    sha256 cellar: :any,                 x86_64_linux: "d9bd212c568b95a644806682b8b059c8c4cfa2fdbc1a0b0ebaef65c866e8e59c"
  end

  def install
    # Disable PGO training so bottles remain deterministic across platforms.
    system "make", "CC=#{ENV.cc}", "PYTHON=", "PREFIX=#{prefix}", "install"
    pkgshare.install "examples"
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/manyan

      Sample TLA+ specifications (including DieHard) are installed under:
        #{opt_pkgshare}/examples

      `manyan` runs entirely offline with zero network calls, telemetry, or
      JVM runtime dependencies. This formula does not modify any user dotfiles.
    EOS
  end

  test do
    ENV["HOME"] = testpath.to_s
    (testpath/"Counter.tla").write <<~TLA
      ---- MODULE Counter ----
      EXTENDS Naturals
      VARIABLE
        \\* @type: Int;
        x
      Init == x = 0
      Next == x < 3 /\\ x' = x + 1
      Spec == Init /\\ [][Next]_x
      TypeOK == x \\in 0..3
      ====
    TLA
    (testpath/"Counter.cfg").write <<~CFG
      SPECIFICATION Spec
      INVARIANT TypeOK
    CFG

    lint_out = shell_output("#{bin}/manyan -lint #{testpath}/Counter.tla")
    refute_match "error", lint_out.downcase

    check_out = shell_output("#{bin}/manyan -deadlock -config #{testpath}/Counter.cfg #{testpath}/Counter.tla")
    assert_match "4 distinct states found", check_out

    sym_cmd = "#{bin}/manyan -symbolic -length 3 -config #{testpath}/Counter.cfg #{testpath}/Counter.tla"
    sym_out = shell_output(sym_cmd)
    refute_match "violation", sym_out.downcase

    assert_path_exists include/"manyan.h"
    assert_path_exists pkgshare/"examples/DieHard.tla"
  end
end
