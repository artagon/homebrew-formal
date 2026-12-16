class Z3AT416 < Formula
  desc "High-performance SMT solver frozen at 4.16.0 for Dafny DefaultZ3Version"
  homepage "https://github.com/Z3Prover/z3"
  url "https://github.com/Z3Prover/z3/archive/refs/tags/z3-4.16.0.tar.gz"
  sha256 "c68c3e5e4810b16126b8cb4c47eee85c1ac3e24a81914c8e371b40de9dd33ac7"
  license "MIT"

  livecheck do
    skip "Pinned to Dafny DefaultZ3Version 4.16.0; bump in lockstep with dafny"
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/z3@4.16-4.16.0"
    sha256 cellar: :any, arm64_tahoe:  "90014ab9b2602d61d174dfba42e4a6671313b44aff3dfa87a96190bcc6281695"
    sha256 cellar: :any, arm64_linux:  "e8ed8ea195e5045668a66af1de20da8872b971bbdd909547d2b1c83fe49c0080"
    sha256 cellar: :any, x86_64_linux: "0b168cb975bc31b2884be181615bed01a08ace9f02fd44c57d65e8214826847d"
  end

  keg_only :versioned_formula

  depends_on "cmake" => :build
  depends_on "python@3.13" => :build

  deny_network_access!

  def install
    python3 = formula_opt_bin("python@3.13")/"python3.13"
    args = %W[
      -DZ3_LINK_TIME_OPTIMIZATION=ON
      -DZ3_INCLUDE_GIT_DESCRIBE=OFF
      -DZ3_INCLUDE_GIT_HASH=OFF
      -DZ3_BUILD_EXECUTABLE=ON
      -DZ3_BUILD_TEST_EXECUTABLES=OFF
      -DZ3_BUILD_PYTHON_BINDINGS=OFF
      -DZ3_INSTALL_PYTHON_BINDINGS=OFF
      -DZ3_BUILD_DOTNET_BINDINGS=OFF
      -DZ3_BUILD_JAVA_BINDINGS=OFF
      -DZ3_USE_LIB_GMP=OFF
      -DPYTHON_EXECUTABLE=#{python3}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    <<~EOS
      `artagon/formal/z3@4.16` is keg-only and frozen at Z3 4.16.0 to match
      Dafny's `DefaultZ3Version` without colliding with `homebrew/core/z3`.

      Invoke directly via:
        #{opt_bin}/z3 --version
    EOS
  end

  test do
    assert_match "Z3 version 4.16.0", shell_output("#{bin}/z3 --version")
    (testpath/"check.smt2").write <<~SMT
      (declare-const x Int)
      (assert (= (+ x 2) 5))
      (check-sat)
      (get-value (x))
    SMT
    out = shell_output("#{bin}/z3 #{testpath}/check.smt2")
    assert_match "sat", out
    assert_match "((x 3))", out
  end
end
