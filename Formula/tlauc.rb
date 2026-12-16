class Tlauc < Formula
  desc "Convert TLA+ specifications between ASCII and Unicode mathematical notation"
  homepage "https://github.com/tlaplus-community/tlauc"
  url "https://static.crates.io/crates/tlauc/tlauc-1.1.0.crate"
  sha256 "5945e68248fe3d12b33984fbb8d540af894f43bdacaed3145c0c5ec21c59b480"
  license "MIT"
  head "https://github.com/tlaplus-community/tlauc.git", branch: "main"

  livecheck do
    url :stable
    strategy :crate
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Upstream crate tarball accidentally embeds an unused prebuilt Linux tarball.
    rm("tlauc-linux.tar.gz") if File.exist?("tlauc-linux.tar.gz")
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
    src = testpath/"Roundtrip.tla"
    uni = testpath/"Roundtrip.unicode.tla"
    rt = testpath/"Roundtrip.ascii.tla"
    spec = <<~TLA
      ---- MODULE Roundtrip ----
      EXTENDS Naturals
      Prop == \\A x \\in Nat : x >= 0 /\\ x = x
      ====
    TLA
    src.write(spec)

    system bin/"tlauc", src, "-o", uni
    unicode = uni.read
    assert_match "∀", unicode
    assert_match "∈", unicode
    assert_match "∧", unicode

    system bin/"tlauc", "--ascii", uni, "-o", rt
    assert_equal spec, rt.read
  end
end
