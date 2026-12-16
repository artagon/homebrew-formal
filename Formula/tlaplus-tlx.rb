class TlaplusTlx < Formula
  desc "Compiled Rust TLA+ model checker with Cranelift JIT and certified reductions"
  homepage "https://github.com/tlaplus-x/tlx"
  url "https://github.com/tlaplus-x/tlx/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "ae6f0dffa3708a330841ba1b05626a1ab91e299b8dc72e47cf4dd043aaa67b67"
  license "MIT"
  head "https://github.com/tlaplus-x/tlx.git", branch: "main"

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
