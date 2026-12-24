class Tlaplus < Formula
  desc "TLA+ tools (TLC, SANY, PlusCal, TLATeX, REPL, formatter) with CommunityModules"
  homepage "https://lamport.azurewebsites.net/tla/tla.html"
  url "https://github.com/tlaplus/tlaplus/archive/refs/tags/2026.12.24.010009.tar.gz"
  sha256 "65e4ad4e976af001f6ae5ea8a5c11d676ae687622ca23c972b93fee99e905bb9"
  license "MIT"
  head "https://github.com/tlaplus/tlaplus.git", branch: "master"

  livecheck do
    url :head
    regex(/^(\d{4}\.\d{2}\.\d{2}\.\d{6})$/i)
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tlaplus-2026.12.16.022133"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "4bfcd9020e92b8ea525d8693feeadc05c254ec0da05385e2c8a8bb5e86390508"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "b99d746088b08659cdbc745fb1b17f1443520e392ef24eb969ee035c363acaf0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "583f0c1610595a0227abcba94ed43b9b4e773772730336d0a1faa20d9f49b463"
  end

  depends_on "ant" => :build
  depends_on "openjdk"

  resource "community-modules" do
    url "https://github.com/tlaplus/CommunityModules/releases/download/202612160103/CommunityModules-deps.jar",
        using: :nounzip
    sha256 "60d010f11a2711cd9848d52add7cee0493e235e6b67f00b078c594626cf48eb8"
  end

  # Disable upstream ExecutionStatisticsCollector DNS/HTTPS telemetry by default
  # unless TLAPLUS_ENABLE_STATS=1|true is explicitly set (and esc.txt permits it).
  patch do
    url "https://raw.githubusercontent.com/artagon/homebrew-formal/7a6014e2df4d121e972dd5ade55120e205a819ff/patches/tlaplus-disable-telemetry.patch"
    sha256 "d8f613bf8eee8efde022f3f48ba6bd1996212d568c6b072705bf0435bb8e45ba"
  end

  deny_network_access!

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home

    cd "tlatools/org.lamport.tlatools" do
      ant_props = [
        "-f", "customBuild.xml",
        "-Dgit.shortRevision=7c00e6c4f31e",
        "-Dgit.tag=#{version}",
        "-Dgit.branch=main",
        "-DBuild-Rev=#{version}"
      ]
      system "ant", *ant_props, "compile"
      mkdir_p "test-class"
      system "ant", *ant_props, "dist"
      libexec.install "dist/tla2tools.jar"
    end

    resource("community-modules").stage do
      libexec.install "CommunityModules-deps.jar"
    end

    java_home = Language::Java.overridable_java_home_env[:JAVA_HOME]
    wrappers = {
      "tlc"         => "tlc2.TLC",
      "tlasany"     => "tla2sany.SANY",
      "pcal"        => "pcal.trans",
      "tlatex"      => "tla2tex.TLA",
      "tlarepl"     => "tlc2.REPL",
      "tlafmt-java" => "formatter.Main",
    }

    wrappers.each do |cmd, main_class|
      (bin/cmd).write <<~SH
        #!/bin/bash
        set -euo pipefail
        export JAVA_HOME="${JAVA_HOME:-#{java_home}}"
        cp="#{libexec}/tla2tools.jar:#{libexec}/CommunityModules-deps.jar"
        if [[ -n "${TLA_LIBRARY:-}" ]]
        then
          cp="${TLA_LIBRARY}:${cp}"
        fi
        exec "${JAVA_HOME}/bin/java" -cp "${cp}" #{main_class} ${@+"$@"}
      SH
      chmod 0755, bin/cmd
    end
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tlaplus

      Installed wrappers (all include CommunityModules-deps.jar):
        tlc          TLC explicit-state model checker (`tlc2.TLC`)
        tlasany      SANY syntax and semantic parser (`tla2sany.SANY`)
        pcal         PlusCal translator (`pcal.trans`)
        tlatex       TLATeX typesetter (`tla2tex.TLA`)
        tlarepl      Interactive TLA+ REPL (`tlc2.REPL`)
        tlafmt-java  Official Java TLA+ formatter (`formatter.Main`)

      Upstream execution statistics telemetry is disabled by default in
      `tla2tools.jar` (no DNS lookups or HTTPS beacons). Set
      `TLAPLUS_ENABLE_STATS=1` only if you explicitly want to opt in.
    EOS
  end

  test do
    ENV["HOME"] = testpath.to_s
    java_home = Language::Java.java_home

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

    dns_log = testpath/"dns-spy.log"
    ENV["ARTAGON_NET_SPY_LOG"] = dns_log.to_s
    ENV["TLA_LIBRARY"] = spy_classes.to_s

    (testpath/"CommunitySmoke.tla").write <<~TLA
      ---- MODULE CommunitySmoke ----
      EXTENDS Naturals, Sequences, SequencesExt
      VARIABLE s
      Init == s = <<1, 2>>
      Next == s' = Reverse(s)
      Inv == Len(s) = 2 /\\ Head(Reverse(s)) \\in {1, 2}
      ====
    TLA
    (testpath/"CommunitySmoke.cfg").write <<~CFG
      INIT Init
      NEXT Next
      INVARIANT Inv
    CFG

    system bin/"tlasany", testpath/"CommunitySmoke.tla"
    tlc_out = shell_output("#{bin}/tlc -deadlock -workers 1 -config #{testpath}/CommunitySmoke.cfg " \
                           "#{testpath}/CommunitySmoke.tla")
    assert_match "Model checking completed. No error has been found.", tlc_out

    repl_out = pipe_output("#{bin}/tlarepl", "1 + 2\n")
    assert_match "3", repl_out

    assert_match "TLA+ formatter", shell_output("#{bin}/tlafmt-java --help 2>&1")

    refute_path_exists dns_log
    refute_path_exists testpath/".tlaplus"
  end
end
