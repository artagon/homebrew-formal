class Tlauc < Formula
  desc "Convert TLA+ specifications between ASCII and Unicode mathematical notation"
  homepage "https://github.com/tlaplus-community/tlauc"
  url "https://github.com/tlaplus-community/tlauc/archive/refs/tags/1.1.0.tar.gz"
  sha256 "5c7cfcb3a8a45f9fa5b4e14cf710f0d57470fbd89103ce42031bef05ae250be9"
  license "MIT"
  head "https://github.com/tlaplus-community/tlauc.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tlauc

      `tlauc` converts TLA+ specifications offline between ASCII and Unicode
      notation. This formula does not modify any user or agent dotfiles.
    EOS
  end

  test do
    ENV["HOME"] = testpath.to_s
    spec = <<~TLA
      ---- MODULE Roundtrip ----
      EXTENDS Naturals
      Prop == \\A x \\in Nat : x >= 0 /\\ x = x
      ====
    TLA
    unicode = pipe_output("#{bin}/tlauc --unicode", spec)
    assert_match "∀", unicode
    assert_match "∈", unicode
    assert_match "∧", unicode

    ascii = pipe_output("#{bin}/tlauc --ascii", unicode)
    assert_match '\\A', ascii
    assert_match '\\in', ascii
    assert_match "/\\", ascii
  end
end
