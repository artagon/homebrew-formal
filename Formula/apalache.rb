class Apalache < Formula
  desc "Symbolic model checker for TLA+ using Z3 and cvc5 SMT solvers"
  homepage "https://apalache-mc.org/"
  url "https://github.com/apalache-mc/apalache/releases/download/v0.63.0/apalache-0.63.0.tgz"
  sha256 "a756e96af249bf33cd7629667a49472cb26ac8227c48583da139b414834d59df"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/apalache-0.63.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "4d7253657d103f3dfb5812712a9ff1ec911fb5c52014609dc116c49896b57e53"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "c963ce4b4d657479459420a3fce64a8ba417a05cd3aab138ac08aec1fec8eea2"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "cf62b49ed054238af4ee8c98c8c2164db2e75826e9de0a6b13d85d5fd2131907"
  end

  depends_on "openjdk"

  resource "execution-statistics-collector" do
    url "https://raw.githubusercontent.com/tlaplus/tlaplus/2026.12.16.022133/tlatools/org.lamport.tlatools/src/util/ExecutionStatisticsCollector.java"
    sha256 "9c30dadbc569fa65068afa8cf58db78191807a9f96911dfe9ee69d90efdb44dd"
  end

  resource "telemetry-patch" do
    url "https://raw.githubusercontent.com/artagon/homebrew-formal/7a6014e2df4d121e972dd5ade55120e205a819ff/patches/tlaplus-disable-telemetry.patch"
    sha256 "d8f613bf8eee8efde022f3f48ba6bd1996212d568c6b072705bf0435bb8e45ba"
  end

  deny_network_access!

  def install
    java_home = Language::Java.java_home
    ENV["JAVA_HOME"] = java_home

    (libexec/"lib").install "lib/apalache.jar"
    jar_path = libexec/"lib/apalache.jar"

    # Patch embedded tla2tools ExecutionStatisticsCollector.class to disable
    # upstream DNS/HTTPS telemetry by default (TLAPLUS_ENABLE_STATS=1 opts in).
    patch_stage = buildpath/"esc-patch"
    (patch_stage/"util").mkpath
    resource("execution-statistics-collector").stage do
      cp "ExecutionStatisticsCollector.java", patch_stage/"util/ExecutionStatisticsCollector.java"
    end
    resource("telemetry-patch").stage do
      cp "tlaplus-disable-telemetry.patch", patch_stage/"tlaplus-disable-telemetry.patch"
    end
    cd patch_stage do
      system "patch", "-p4", "-i", "tlaplus-disable-telemetry.patch"
      classes_dir = patch_stage/"classes"
      classes_dir.mkpath
      system "#{java_home}/bin/javac", "--release", "11", "-d", classes_dir,
             "util/ExecutionStatisticsCollector.java"
      system "#{java_home}/bin/jar", "uf", jar_path,
             "-C", classes_dir, "util/ExecutionStatisticsCollector.class",
             "-C", classes_dir, "util/ExecutionStatisticsCollector$Selection.class"
    end

    # Inventory bundled per-arch solver native libraries and license notices.
    jar_entries = Utils.safe_popen_read("#{java_home}/bin/jar", "tf", jar_path).lines.map(&:chomp)
    z3_libs = jar_entries.select { |e| e.start_with?("com/microsoft/z3/") && e.match?(/\.(so|dylib)\z/) }.sort
    cvc5_libs = jar_entries.select { |e| e.start_with?("cvc5-libs/") && e.match?(/\.(so|dylib)\z/) }.sort
    notices = jar_entries.select { |e| e.match?(/(?:LICENSE|NOTICE|License)/) && !e.end_with?(".class") }.sort

    expected_z3 = if OS.mac?
      "com/microsoft/z3/osx/aarch64/libz3.dylib"
    elsif Hardware::CPU.arm?
      "com/microsoft/z3/linux/aarch64/libz3.so"
    else
      "com/microsoft/z3/linux/amd64/libz3.so"
    end
    expected_cvc5 = if OS.mac?
      "cvc5-libs/osx/aarch_64/libcvc5jni.dylib"
    elsif Hardware::CPU.arm?
      "cvc5-libs/linux/aarch_64/libcvc5jni.so"
    else
      "cvc5-libs/linux/x86_64/libcvc5jni.so"
    end
    odie "Missing expected bundled Z3 native library: #{expected_z3}" unless z3_libs.include?(expected_z3)
    odie "Missing expected bundled cvc5 native library: #{expected_cvc5}" unless cvc5_libs.include?(expected_cvc5)

    z3_lines = z3_libs.map { |p| "  #{p}" }.join("\n")
    cvc5_lines = cvc5_libs.map { |p| "  #{p}" }.join("\n")
    notice_lines = notices.map { |p| "  #{p}" }.join("\n")
    (pkgshare/"SOLVER_NOTICES.txt").write <<~TXT
      Apalache #{version} bundled native solver inventory (verified at install time)
      Host expected Z3: #{expected_z3}
      Host expected cvc5: #{expected_cvc5}

      Bundled Z3 (z3-turnkey 4.14.1, MIT) native libraries:
      #{z3_lines}

      Bundled cvc5 (1.3.4, BSD-3-Clause) native libraries:
      #{cvc5_lines}

      Embedded third-party license/notice entries inside libexec/lib/apalache.jar:
      #{notice_lines}
    TXT

    overridable_java_home = Language::Java.overridable_java_home_env[:JAVA_HOME]
    (bin/"apalache-mc").write <<~SH
      #!/bin/bash
      set -euo pipefail

      export JAVA_HOME="${JAVA_HOME:-#{overridable_java_home}}"
      java_bin="${JAVA_HOME}/bin/java"
      apalache_jar="${APALACHE_JAR:-#{libexec}/lib/apalache.jar}"

      args=()
      if (($# > 0))
      then
        args=("$@")
      fi
      argc="${#args[@]}"

      subcommand=""
      has_help=0
      i=0
      while ((i < argc))
      do
        arg="${args[i]}"
        if [[ "${arg}" == "--" ]]
        then
          break
        fi
        case "${arg}" in
          -h|--help)
            has_help=1
            i=$((i + 1))
            continue
            ;;
          --config-file|--out-dir|--run-dir|--features|--smt-encoding|--smt-solver|--tuning-options-file|--tuning-options|--write-intermediate)
            i=$((i + 2))
            continue
            ;;
          --*)
            i=$((i + 1))
            continue
            ;;
          -*)
            i=$((i + 1))
            continue
            ;;
        esac
        if [[ -z "${subcommand}" ]]
        then
          subcommand="${arg}"
        fi
        i=$((i + 1))
      done

      if [[ "${subcommand}" == "server" && ${has_help} -eq 0 ]]
      then
        allow="${APALACHE_ALLOW_WILDCARD_BIND:-0}"
        if [[ "${allow}" != "1" && "${allow}" != "true" ]]
        then
          printf 'apalache-mc: refusing to start gRPC server because upstream binds 0.0.0.0 (all interfaces).\n' >&2
          printf 'apalache-mc: set APALACHE_ALLOW_WILDCARD_BIND=1 only on a trusted network.\n' >&2
          exit 2
        fi
      fi

      jvm_args="${JVM_ARGS:-}"
      jvm_gc_args="${JVM_GC_ARGS:-}"
      jvm_compat_args=""
      if "${java_bin}" --sun-misc-unsafe-memory-access=allow -version >/dev/null 2>&1
      then
        jvm_compat_args="--sun-misc-unsafe-memory-access=allow"
      fi

      if [[ ! "${jvm_args}" =~ -Xmx && ! "${jvm_args}" =~ -XX:MaxRAMPercentage ]]
      then
        jvm_args="${jvm_args:+${jvm_args} }-Xmx4096m"
      fi

      if [[ -z "${jvm_gc_args}" ]]
      then
        jvm_gc_args="-XX:+UseG1GC -XX:G1PeriodicGCInterval=600000 -XX:+G1PeriodicGCInvokesConcurrent"
      fi

      tmp_base="${TMPDIR:-/tmp}"
      mkdir -p "${tmp_base}"
      java_io_tmpdir="$(mktemp -d "${tmp_base%/}/SANY.XXXXXXXXXX")"

      # shellcheck disable=SC2086
      exec "${java_bin}" ${jvm_compat_args} ${jvm_args} ${jvm_gc_args} \
        "-Djava.io.tmpdir=${java_io_tmpdir}" \
        -jar "${apalache_jar}" ${@+"$@"}
    SH
    chmod 0755, bin/"apalache-mc"
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/apalache

      Security defaults:
        - Embedded TLA+ ExecutionStatisticsCollector telemetry is patched off by
          default (set `TLAPLUS_ENABLE_STATS=1` to opt in).
        - `apalache-mc server` fails closed (exit 2) because upstream binds
          `0.0.0.0` (wildcard). Set `APALACHE_ALLOW_WILDCARD_BIND=1` only on a
          trusted host/network.

      Bundled solver native library & license inventory:
        #{opt_pkgshare}/SOLVER_NOTICES.txt
    EOS
  end

  test do
    ENV["HOME"] = testpath.to_s
    java_home = Language::Java.java_home

    assert_match version.to_s, shell_output("#{bin}/apalache-mc version")
    assert_path_exists pkgshare/"SOLVER_NOTICES.txt"
    assert_match "libz3", (pkgshare/"SOLVER_NOTICES.txt").read
    assert_match "libcvc5jni", (pkgshare/"SOLVER_NOTICES.txt").read

    # Verify fail-closed server refusal (exit 2) while global --help remains accessible.
    refusal = shell_output("#{bin}/apalache-mc server 2>&1", 2)
    assert_match "APALACHE_ALLOW_WILDCARD_BIND=1", refusal
    assert_match "server", shell_output("#{bin}/apalache-mc --help", 1)

    # Compile offline JEP 418 DNS-spy InetAddressResolverProvider.
    spy_src = testpath/"spy-src/artagon/netspy/NetSpyResolverProvider.java"
    spy_src.dirname.mkpath
    spy_src.write <<~JAVA
      package artagon.netspy;
      import java.io.IOException;
      import java.net.InetAddress;
      import java.net.UnknownHostException;
      import java.net.spi.InetAddressResolver;
      import java.net.spi.InetAddressResolverProvider;
      import java.nio.charset.StandardCharsets;
      import java.nio.file.Files;
      import java.nio.file.Path;
      import java.nio.file.StandardOpenOption;
      import java.util.stream.Stream;
      public final class NetSpyResolverProvider extends InetAddressResolverProvider {
        private static void record(String entry) {
          String p = System.getenv("ARTAGON_NET_SPY_LOG");
          if (p == null || p.isEmpty()) return;
          try {
            Files.writeString(Path.of(p), entry + "\\n", StandardCharsets.UTF_8,
              StandardOpenOption.CREATE, StandardOpenOption.APPEND);
          } catch (IOException ignored) {}
        }
        @Override public InetAddressResolver get(Configuration c) {
          return new InetAddressResolver() {
            @Override public Stream<InetAddress> lookupByName(String h, LookupPolicy p) throws UnknownHostException {
              record("LOOKUP_NAME " + h);
              throw new UnknownHostException("Blocked: " + h);
            }
            @Override public String lookupByAddress(byte[] a) throws UnknownHostException {
              record("LOOKUP_ADDR");
              throw new UnknownHostException("Blocked");
            }
          };
        }
        @Override public String name() { return "TestNetSpy"; }
      }
    JAVA
    spy_classes = testpath/"spy-classes"
    (spy_classes/"META-INF/services").mkpath
    (spy_classes/"META-INF/services/java.net.spi.InetAddressResolverProvider").write(
      "artagon.netspy.NetSpyResolverProvider\n",
    )
    system "#{java_home}/bin/javac", "--release", "18", "-d", spy_classes, spy_src

    (testpath/"Counter.tla").write <<~TLA
      ---- MODULE Counter ----
      EXTENDS Integers
      VARIABLE
        \\* @type: Int;
        x
      Init == x = 0
      Next == IF x < 3 THEN x' = x + 1 ELSE x' = 0
      TypeOK == x >= 0 /\\ x <= 3
      ====
    TLA

    dns_log = testpath/"dns-spy.log"
    ENV["ARTAGON_NET_SPY_LOG"] = dns_log.to_s
    out_dir = testpath/"apalache-out"

    # Run Apalache symbolic check via the wrapper (exercising bundled Z3).
    check_out = shell_output("#{bin}/apalache-mc check --out-dir=#{out_dir} --length=3 " \
                             "--inv=TypeOK #{testpath}/Counter.tla")
    assert_match "The outcome is: NoError", check_out

    # Also exercise Apalache directly with NetSpy on classpath to prove 0 DNS lookups.
    spy_out_dir = testpath/"apalache-spy-out"
    spy_check = shell_output(
      "#{java_home}/bin/java --enable-native-access=ALL-UNNAMED " \
      "-cp #{spy_classes}:#{libexec}/lib/apalache.jar " \
      "at.forsyte.apalache.tla.Tool check --out-dir=#{spy_out_dir} --length=2 " \
      "--inv=TypeOK #{testpath}/Counter.tla",
    )
    assert_match "The outcome is: NoError", spy_check
    refute_path_exists dns_log
    refute_path_exists testpath/".tlaplus"
  end
end
