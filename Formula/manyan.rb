class Manyan < Formula
  desc "Fast C11 TLC-compatible TLA+ model checker, symbolic checker, and linter"
  homepage "https://github.com/soasme/manyan"
  url "https://github.com/soasme/manyan/archive/refs/tags/v0.29.2.tar.gz"
  sha256 "9a940c77bd8ebcdcdf65258eb492f1921ff71761e3365cf2132cf3d6c734f915"
  license "MIT"
  head "https://github.com/soasme/manyan.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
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
