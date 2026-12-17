class Dafny < Formula
  desc "Verification-aware programming language (.NET 10, pinned Z3 4.16.0)"
  homepage "https://dafny.org/"
  url "https://github.com/dafny-lang/dafny/archive/3d72786e27212e989b2a0e1d0ebbe7870269b17d.tar.gz"
  version "4.11.1-20261216"
  sha256 "8df46fa008231fc33f1a7efdef6724e42a754b1aa5ce03b5d6def2c06a7a827e"
  license "MIT"
  head "https://github.com/dafny-lang/dafny.git", branch: "master"

  livecheck do
    skip "Interim .NET 10 commit pin pending first tagged .NET 10 upstream release"
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/dafny-4.11.1-20261216"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "d314c348fbf84976c5d8ad1c81f32c6a59e35d1496803a0c91f4dbf6a78b429e"
    sha256 cellar: :any,                 arm64_linux:  "13194613c2eda22e302df6fe3b28a3fdd224fe05a626b621dd95486bb5645e59"
    sha256 cellar: :any,                 x86_64_linux: "ca82982bcca39eb382134376bffb629084548e96aeb4d11f344200ee966d7c5b"
  end

  depends_on "openjdk" => [:build, :test]
  depends_on "artagon/formal/z3@4.16"
  depends_on "dotnet@10"

  def install
    dotnet_root = formula_opt_libexec("dotnet@10")
    dotnet_bin = formula_opt_bin("dotnet@10")/"dotnet"
    z3_bin = formula_opt_bin("artagon/formal/z3@4.16")/"z3"

    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
    ENV["DOTNET_NOLOGO"] = "1"
    ENV["DOTNET_ROOT"] = dotnet_root
    ENV["JAVA_HOME"] = Language::Java.java_home
    ENV["NUGET_PACKAGES"] = buildpath/".nuget/packages"

    # Fix case mismatch in RunCoco Inputs for case-sensitive Linux filesystems.
    inreplace "Source/DafnyCore/DafnyCore.csproj" do |s|
      s.gsub! "$(ProjectDir)/CoCo/Parser.frame", "$(ProjectDir)Coco/Parser.frame"
      s.gsub! "$(ProjectDir)/CoCo/Scanner.frame", "$(ProjectDir)Coco/Scanner.frame"
      s.gsub! "$(ProjectDir)/Coco/Copyright.frame", "$(ProjectDir)Coco/Copyright.frame"
    end

    # Fail fast if upstream DefaultZ3Version drifts from frozen z3@4.16.
    options_cs = (buildpath/"Source/DafnyCore/DafnyOptions.cs").read
    odie 'Upstream DefaultZ3Version drifted from "4.16.0"' unless options_cs.include?('DefaultZ3Version = "4.16.0";')

    system dotnet_bin, "tool", "restore"
    system dotnet_bin, "publish", "Source/Dafny/Dafny.csproj",
           "-c", "Release",
           "--no-self-contained",
           "-o", libexec/"dafny"

    (libexec/"dafny/z3/bin").mkpath
    ln_s z3_bin, libexec/"dafny/z3/bin/z3-4.16.0"

    (bin/"dafny").write <<~SH
      #!/bin/bash
      set -euo pipefail

      export DOTNET_CLI_TELEMETRY_OPTOUT="1"
      export DOTNET_NOLOGO="1"
      export DOTNET_ROOT="#{dotnet_root}"
      export PATH="${PATH:+${PATH}:}#{formula_opt_bin("dotnet@10")}"

      pinned_z3="${DAFNY_PINNED_Z3:-#{libexec}/dafny/z3/bin/z3-4.16.0}"
      dafny_bin="#{libexec}/dafny/Dafny"

      args=()
      if (($# > 0))
      then
        args=("$@")
      fi
      argc="${#args[@]}"

      has_solver_path=0
      has_log_location=0
      has_help=0
      subcommand=""
      subcommand_idx=-1

      i=0
      while ((i < argc))
      do
        arg="${args[i]}"
        if [[ "${arg}" == "--" ]]
        then
          break
        fi

        case "${arg}" in
          --solver-path)
            if ((i + 1 < argc)) && [[ -n "${args[i + 1]}" ]]
            then
              has_solver_path=1
              i=$((i + 2))
              continue
            fi
            ;;
          --solver-path=?*|--solver-path:?*)
            has_solver_path=1
            i=$((i + 1))
            continue
            ;;
          --log-location)
            if ((i + 1 < argc)) && [[ -n "${args[i + 1]}" ]]
            then
              has_log_location=1
              i=$((i + 2))
              continue
            fi
            ;;
          --log-location=?*|--log-location:?*)
            has_log_location=1
            i=$((i + 1))
            continue
            ;;
          -h|--help|-\\?)
            has_help=1
            i=$((i + 1))
            continue
            ;;
        esac

        if [[ -z "${subcommand}" && "${arg}" != -* ]]
        then
          subcommand="${arg}"
          subcommand_idx="${i}"
        fi

        i=$((i + 1))
      done

      if ((has_solver_path == 0))
      then
        if [[ ! -f "${pinned_z3}" || ! -x "${pinned_z3}" ]]
        then
          printf 'dafny: pinned Z3 4.16.0 binary is missing or not executable at %s (pass --solver-path to override)\\n' \
            "${pinned_z3}" >&2
          exit 2
        fi
      fi

      final_args=()
      if [[ "${subcommand}" == "server" && ${has_log_location} -eq 0 && ${has_help} -eq 0 ]]
      then
        if [[ -n "${XDG_STATE_HOME:-}" ]]
        then
          log_dir="${XDG_STATE_HOME}/dafny"
        elif [[ -n "${HOME:-}" ]]
        then
          log_dir="${HOME}/.local/state/dafny"
        else
          printf 'dafny: cannot determine writable log directory for server (set XDG_STATE_HOME, HOME, or --log-location)\\n' >&2
          exit 2
        fi
        mkdir -p "${log_dir}"

        j=0
        while ((j <= subcommand_idx))
        do
          final_args+=("${args[j]}")
          j=$((j + 1))
        done
        final_args+=("--log-location" "${log_dir}")
        while ((j < argc))
        do
          final_args+=("${args[j]}")
          j=$((j + 1))
        done
      elif ((argc > 0))
      then
        final_args=("${args[@]}")
      fi

      tmp_runtime_dir=""
      cleanup_runtime_dir() {
        if [[ -n "${tmp_runtime_dir}" ]]
        then
          rm -rf -- "${tmp_runtime_dir}"
        fi
      }

      if [[ "$(uname -s)" == "Linux" ]]
      then
        if [[ -z "${XDG_RUNTIME_DIR:-}" || ! -d "${XDG_RUNTIME_DIR}" ]]
        then
          tmp_runtime_dir="$(mktemp -d "${TMPDIR:-/tmp}/dafny-runtime.XXXXXXXXXX")"
          chmod 0700 "${tmp_runtime_dir}"
          export XDG_RUNTIME_DIR="${tmp_runtime_dir}"
          trap cleanup_runtime_dir EXIT
        fi
      fi

      if [[ -n "${tmp_runtime_dir}" ]]
      then
        rc=0
        if ((${#final_args[@]} > 0))
        then
          "${dafny_bin}" "${final_args[@]}" || rc=$?
        else
          "${dafny_bin}" || rc=$?
        fi
        exit "${rc}"
      fi

      if ((${#final_args[@]} > 0))
      then
        exec "${dafny_bin}" "${final_args[@]}"
      else
        exec "${dafny_bin}"
      fi
    SH
    chmod 0755, bin/"dafny"
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/dafny

      This formula builds Dafny on .NET 10 (`dotnet@10`) and pins Z3 4.16.0 via
      keg-only `artagon/formal/z3@4.16`. Conflicting `z3` binaries on `PATH` are
      ignored unless `--solver-path` is explicitly passed.

      Hardening defaults:
        - `DOTNET_CLI_TELEMETRY_OPTOUT=1` and `DOTNET_NOLOGO=1`
        - Missing pinned Z3 fails closed (`exit 2`)
        - `dafny server` defaults `--log-location` to `$XDG_STATE_HOME/dafny`
          (or `$HOME/.local/state/dafny`)
    EOS
  end

  test do
    ENV["HOME"] = testpath.to_s
    ENV["JAVA_HOME"] = Language::Java.java_home
    ENV.prepend_path "PATH", "#{Language::Java.java_home}/bin"

    (testpath/"Hello.dfy").write <<~DAFNY
      method Abs(x: int) returns (y: int)
        ensures y >= 0
        ensures y == x || y == -x
      {
        if x < 0 {
          return -x;
        } else {
          return x;
        }
      }

      method Main() {
        var r := Abs(-42);
        print r, "\\n";
      }
    DAFNY

    verify_out = shell_output("#{bin}/dafny verify #{testpath}/Hello.dfy")
    assert_match "2 verified, 0 errors", verify_out

    audit_out = shell_output("#{bin}/dafny audit #{testpath}/Hello.dfy")
    assert_match "0 findings", audit_out

    java_out = shell_output("#{bin}/dafny run --target:java #{testpath}/Hello.dfy")
    assert_match "42", java_out

    # Conflicting hostile z3 on PATH must be ignored (pinned z3-4.16.0 wins).
    hostile_bin = testpath/"hostile-bin"
    hostile_bin.mkpath
    (hostile_bin/"z3").write "#!/bin/sh\necho HOSTILE_Z3 >&2\nexit 99\n"
    chmod 0755, hostile_bin/"z3"
    with_env(PATH: "#{hostile_bin}:#{ENV["PATH"]}") do
      assert_match "2 verified, 0 errors", shell_output("#{bin}/dafny verify #{testpath}/Hello.dfy")
    end

    # Missing pinned Z3 must fail closed with exit code 2.
    with_env(DAFNY_PINNED_Z3: (testpath/"missing-z3").to_s) do
      refusal = shell_output("#{bin}/dafny verify #{testpath}/Hello.dfy 2>&1", 2)
      assert_match "pinned Z3 4.16.0", refusal
    end
  end
end
