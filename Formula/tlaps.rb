class Tlaps < Formula
  desc "TLA+ Proof System (tlapm, tlapm_lsp, translate) with bundled backends"
  homepage "https://proofs.tlapl.us/"
  url "https://github.com/artagon/homebrew-formal/releases/download/mirror-tlapm-2026.12.16/tlapm-1.6.0-pre-arm64-darwin.tar.gz"
  version "1.6.0-pre.20261216"
  sha256 "2148c0922e8ba6ee8d8f43bb3a6607f635c536afe4e6336a2bb33697874fee9a"
  license all_of: ["BSD-2-Clause", "MIT", "BSD-3-Clause", "LGPL-2.1-or-later"]

  livecheck do
    skip "Pinned to dated artagon/homebrew-formal mirror-tlapm-2026.12.16 pending immutable v1.6.0 release"
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tlaps-1.6.0-pre.20261216"
    sha256 cellar: :any, arm64_tahoe:  "bba62404602d995c5590c2ff452d9f5d3fe1be7b257ddd09afb62904566a4970"
    sha256 cellar: :any, arm64_linux:  "45fec6ee008e326ff8b59ac9019e50f0c6e084d271820d514cde4e5f2de0647a"
    sha256 cellar: :any, x86_64_linux: "714eade58eca5b31931855f44003b53af6a0cb84855cb3a49e23264454676d10"
  end

  depends_on "gmp"
  depends_on "openjdk"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on "patchelf" => :build
    depends_on "zlib-ng-compat"

    on_arm do
      url "https://github.com/artagon/homebrew-formal/releases/download/mirror-tlapm-2026.12.16/tlapm-1.6.0-pre-aarch64-linux-gnu.tar.gz"
      sha256 "b1910137d78a1548e02841a4ad76e244aa0901aceb9d3c9274cb8517f2334a08"
    end
    on_intel do
      url "https://github.com/artagon/homebrew-formal/releases/download/mirror-tlapm-2026.12.16/tlapm-1.6.0-pre-x86_64-linux-gnu.tar.gz"
      sha256 "a4805d30cfee8bd3230f1a76bfcf2458233dadb2817bf2a0afa0ce993388d4e1"
    end
  end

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

    libexec.install "bin", "lib", "doc"
    prefix.install_symlink libexec/"doc/tlapm/LICENSE"

    # Fix bundled binary linkage so `brew linkage --test` passes on both macOS and Linux:
    # - macOS: Isabelle's polyimport/libgmp/libsha1 ship with /usr/local/lib and relative IDs.
    # - Linux: ELF binaries linking libgmp/libz need HOMEBREW_PREFIX/lib in RUNPATH.
    if OS.mac?
      poly_dir = libexec/"lib/tlapm/backends/Isabelle-install/poly"
      gmp_dylib = (formula_opt_lib("gmp")/"libgmp.10.dylib").to_s
      rm(poly_dir/"libgmp.10.dylib") if (poly_dir/"libgmp.10.dylib").exist?
      if (poly_dir/"poly").exist?
        (poly_dir/"poly").ensure_writable do
          MachO::Tools.change_install_name(
            poly_dir/"poly",
            "@executable_path/libgmp.10.dylib",
            gmp_dylib,
          )
        end
      end
      if (poly_dir/"polyimport").exist?
        (poly_dir/"polyimport").ensure_writable do
          MachO::Tools.change_install_name(
            poly_dir/"polyimport",
            "/usr/local/lib/libgmp.10.dylib",
            gmp_dylib,
          )
        end
      end
      if (poly_dir/"libsha1.so").exist?
        (poly_dir/"libsha1.so").ensure_writable do
          MachO::Tools.change_dylib_id(poly_dir/"libsha1.so", "@loader_path/libsha1.so")
        end
      end
    else
      lib_dir = (HOMEBREW_PREFIX/"lib").to_s
      libexec.glob("**/*", File::FNM_DOTMATCH).each do |elf|
        next if elf.symlink? || !elf.file? || elf.size < 4 || elf.binread(4) != "\x7fELF"

        needed = Utils.safe_popen_read("patchelf", "--print-needed", elf).lines(chomp: true)
        next unless needed.any? { |lib| lib.start_with?("libgmp.so", "libz.so") }

        entries = Utils.safe_popen_read("patchelf", "--print-rpath", elf).chomp.split(":").reject(&:empty?)
        next if entries.include?(lib_dir)

        entries << lib_dir
        chmod 0755, elf unless elf.writable?
        system "patchelf", "--set-rpath", entries.join(":"), elf
      rescue ErrorDuringExecution
        next
      end
    end

    # Patch bundled SANY tla2tools.jar ExecutionStatisticsCollector.class so
    # --parser SANY cannot trigger upstream DNS/HTTPS telemetry by default.
    sany_jar = libexec/"lib/tlapm/backends/bin/tla2tools.jar"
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
      system "#{java_home}/bin/jar", "uf", sany_jar,
             "-C", classes_dir, "util/ExecutionStatisticsCollector.class",
             "-C", classes_dir, "util/ExecutionStatisticsCollector$Selection.class"
    end

    (pkgshare/"LICENSES_SUMMARY.txt").write <<~TXT
      TLAPS #{version} mirrored from upstream snapshot mirror-tlapm-2026.12.16
      Primary license: BSD-2-Clause (#{libexec}/doc/tlapm/LICENSE)
      Bundled backends (all preserved under #{libexec}/lib/tlapm/backends):
        - Isabelle2025 / Pure / TLA+ heaps (BSD-3-Clause)
        - Poly/ML runtime (LGPL-2.1-or-later with linking exception)
        - Z3 SMT solver (MIT)
        - Zenon automated theorem prover (BSD-3-Clause)
        - LS4 / ptl_to_trp temporal prover (BSD-3-Clause / GPL-compatible)
        - tla2tools.jar SANY parser (MIT, patched ExecutionStatisticsCollector)
    TXT

    overridable_java_home = Language::Java.overridable_java_home_env[:JAVA_HOME]

    # Wrap tlapm with JAVA_HOME + SANY path-safety guard (guards unquoted shell
    # splitting in upstream xml.ml/system.ml when --parser SANY is requested).
    (bin/"tlapm").write <<~SH
      #!/bin/bash
      set -euo pipefail

      export JAVA_HOME="${JAVA_HOME:-#{overridable_java_home}}"
      export PATH="${JAVA_HOME}/bin:${PATH}"

      args=()
      if (($# > 0))
      then
        args=("$@")
      fi
      argc="${#args[@]}"

      use_sany=0
      paths_to_check=()
      i=0
      after_double_dash=0
      while ((i < argc))
      do
        arg="${args[i]}"
        if ((after_double_dash == 0)) && [[ "${arg}" == "--" ]]
        then
          after_double_dash=1
          i=$((i + 1))
          continue
        fi
        if ((after_double_dash == 0))
        then
          case "${arg}" in
            --parser)
              if ((i + 1 < argc))
              then
                val="${args[i + 1]}"
                if [[ "${val}" == "SANY" || "${val}" == "sany" ]]
                then
                  use_sany=1
                fi
                i=$((i + 2))
                continue
              fi
              ;;
            --parser=SANY|--parser=sany)
              use_sany=1
              i=$((i + 1))
              continue
              ;;
            -I|--cache-dir|--toolbox|--stretch|--threads|-C|--nofp)
              if [[ "${arg}" == "-I" || "${arg}" == "--cache-dir" ]] && ((i + 1 < argc))
              then
                paths_to_check+=("${args[i + 1]}")
                i=$((i + 2))
                continue
              fi
              i=$((i + 1))
              continue
              ;;
            -*)
              i=$((i + 1))
              continue
              ;;
          esac
        fi
        paths_to_check+=("${arg}")
        i=$((i + 1))
      done

      if ((use_sany == 1))
      then
        paths_to_check+=("${PWD}")
        for p in ${paths_to_check[@]+"${paths_to_check[@]}"}
        do
          if [[ "${p}" == -* ]] || [[ "${p}" =~ [[:space:]\\;\\&\\|\\`\\$\\'\\"\\\\\\(\\)\\<\\>] ]]
          then
            printf 'tlapm: refusing --parser SANY with unsafe path or shell metacharacters: %s\\n' "${p}" >&2
            printf 'tlapm: use default native TLAPM parser or a path without spaces, leading "-", or shell chars.\\n' >&2
            exit 2
          fi
        done
      fi

      exec "#{libexec}/bin/tlapm" ${@+"$@"}
    SH
    chmod 0755, bin/"tlapm"

    %w[tlapm_lsp translate].each do |tool|
      (bin/tool).write <<~SH
        #!/bin/bash
        set -euo pipefail
        export JAVA_HOME="${JAVA_HOME:-#{overridable_java_home}}"
        export PATH="${JAVA_HOME}/bin:${PATH}"
        exec "#{libexec}/bin/#{tool}" ${@+"$@"}
      SH
      chmod 0755, bin/tool
    end
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tlaps

      Installed binaries:
        tlapm      TLA+ Proof Manager (relocatable OCaml binary + Isabelle/Z3/Zenon/LS4)
        tlapm_lsp  TLAPS Language Server (`tlapm_lsp --stdio`)
        translate  TLAPS proof obligation translator

      Security & hardening notes:
        - Bundled SANY `tla2tools.jar` patches `ExecutionStatisticsCollector` off
          by default (zero DNS/HTTPS telemetry).
        - `tlapm --parser SANY` fails closed (exit 2) when given paths containing
          whitespace, leading `-`, or shell metacharacters to guard upstream
          unquoted shell invocation.
        - License inventory: #{opt_pkgshare}/LICENSES_SUMMARY.txt
    EOS
  end

  test do
    require "open3"
    require "timeout"

    ENV["HOME"] = testpath.to_s
    java_home = Language::Java.java_home

    assert_path_exists pkgshare/"LICENSES_SUMMARY.txt"
    config_out = shell_output("#{bin}/tlapm --config")
    assert_match libexec.to_s, config_out

    (testpath/"SimpleProof.tla").write <<~TLA
      ---- MODULE SimpleProof ----
      THEOREM Simple == TRUE
      OBVIOUS
      ====
    TLA

    prove_out = shell_output(
      "#{bin}/tlapm --strict --cache-dir #{testpath}/cache #{testpath}/SimpleProof.tla 2>&1",
    )
    assert_match(/All \d+ obligations? proved/, prove_out)

    # Verify SANY path guard fails closed (exit 2) on spaced and leading-dash paths.
    spaced_dir = testpath/"dir with space"
    spaced_dir.mkpath
    cp testpath/"SimpleProof.tla", spaced_dir/"SimpleProof.tla"
    refusal = shell_output("#{bin}/tlapm --parser SANY '#{spaced_dir}/SimpleProof.tla' 2>&1", 2)
    assert_match "refusing --parser SANY", refusal

    dash_refusal = shell_output("#{bin}/tlapm --parser=SANY -- -bad.tla 2>&1", 2)
    assert_match "refusing --parser SANY", dash_refusal

    # Verify patched bundled SANY tla2tools.jar has telemetry disabled by default.
    probe_src = testpath/"EscProbe.java"
    probe_src.write <<~JAVA
      public final class EscProbe {
        public static void main(String[] args) {
          util.ExecutionStatisticsCollector c = new util.ExecutionStatisticsCollector();
          System.out.println("ENABLED=" + c.isEnabled());
        }
      }
    JAVA
    sany_jar = libexec/"lib/tlapm/backends/bin/tla2tools.jar"
    system "#{java_home}/bin/javac", "-cp", sany_jar, "-d", testpath, probe_src
    assert_match "ENABLED=false", shell_output("#{java_home}/bin/java -cp #{testpath}:#{sany_jar} EscProbe")

    # Verify tlapm_lsp --stdio responds to LSP initialize/shutdown.
    init_body = {
      jsonrpc: "2.0",
      id:      1,
      method:  "initialize",
      params:  { processId: nil, rootUri: nil, capabilities: {} },
    }.to_json
    shut_body = { jsonrpc: "2.0", id: 2, method: "shutdown" }.to_json
    exit_body = { jsonrpc: "2.0", method: "exit" }.to_json
    Open3.popen3((bin/"tlapm_lsp").to_s, "--stdio") do |stdin, stdout, _stderr, wait_thr|
      Timeout.timeout(20) do
        stdin.write("Content-Length: #{init_body.bytesize}\r\n\r\n#{init_body}")
        stdin.flush
        header = stdout.gets("\r\n\r\n")
        len = header[/Content-Length:\s*(\d+)/i, 1].to_i
        resp = JSON.parse(stdout.read(len))
        assert_equal 1, resp["id"]
        assert resp.key?("result")

        stdin.write("Content-Length: #{shut_body.bytesize}\r\n\r\n#{shut_body}")
        stdin.write("Content-Length: #{exit_body.bytesize}\r\n\r\n#{exit_body}")
        stdin.flush
        stdin.close
        wait_thr.value
      end
    ensure
      if wait_thr.alive?
        Process.kill("KILL", wait_thr.pid)
        wait_thr.value
      end
    end
  end
end
