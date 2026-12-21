class TlaplusTlx < Formula
  desc "Compiled Rust TLA+ model checker with Cranelift JIT and certified reductions"
  homepage "https://github.com/tlaplus-x/tlx"
  url "https://github.com/tlaplus-x/tlx/archive/refs/tags/v0.3.3.tar.gz"
  sha256 "00f721c7583dcf10f553f3c117033041aeb1a23b90433bc4d4e2ed8109be220f"
  license "MIT"
  head "https://github.com/tlaplus-x/tlx.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tlaplus-tlx-0.3.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "281d3592c01ec2086c1beeee97002e35b9f7aeda9189c4d492e2a246d98cda15"
    sha256 cellar: :any,                 arm64_linux:  "f0e1915c62b82b84583ab248f475e0241d6eb86cc95b1b321daded679418d98c"
    sha256 cellar: :any,                 x86_64_linux: "0291e078ce9e67915f90c70d52e4a5d2f8167514f7365e940c15e31fa6c4fae9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/tlx-cli")
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tlaplus-tlx

      This formula is named `tlaplus-tlx` to avoid confusion with `homebrew/core/tlx`
      (an unrelated C++ data-structures library with headers/libs only); it installs
      the `tlx` executable with zero link collision.

      `tlx` runs entirely offline without a JVM (Cranelift JIT by default, optional
      C compiler backend when `cc` is on `PATH`). This formula never edits dotfiles.
    EOS
  end

  test do
    ENV["HOME"] = testpath.to_s
    (testpath/"Counter.tla").write <<~TLA
      ---- MODULE Counter ----
      EXTENDS Naturals
      VARIABLE x
      Init == x = 0
      Next == IF x < 3 THEN x' = x + 1 ELSE x' = 0
      TypeOK == x \\in {0, 1, 2, 3}
      ====
    TLA
    (testpath/"Counter.cfg").write <<~CFG
      INIT Init
      NEXT Next
      INVARIANT TypeOK
    CFG

    assert_match "usage: tlx check", shell_output("#{bin}/tlx check -h")
    check_out = shell_output("#{bin}/tlx check #{testpath}/Counter.tla -config #{testpath}/Counter.cfg")
    refute_match "violation", check_out.downcase
  end
end
