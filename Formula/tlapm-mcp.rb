class TlapmMcp < Formula
  desc "Local stdio MCP server for TLAPS TLA+ proof checking and strict proving"
  homepage "https://github.com/marco6/tlapm-mcp"
  url "https://github.com/marco6/tlapm-mcp/archive/refs/tags/v0.0.2.tar.gz"
  sha256 "dde8dc98dbd01779cf8e08c1e0ba8d31d83deb80135f545c35341655f9aabf30"
  license "MIT"
  head "https://github.com/marco6/tlapm-mcp.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tlapm-mcp-0.0.2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "4dffcc80397024ccd425a1aea615c991b1c1def260601547855848213507d854"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "5f2ea2d9c4204cf6c47d12c5e5235469fc0eb69e79d3e754d6d3e8975264ce81"
    sha256 cellar: :any,                 x86_64_linux: "bf61547fba8ca7ecd0826d1b5fd78477561cdc77209a7802bea0c173f92b1b64"
  end

  depends_on "go" => :build
  depends_on "artagon/formal/tlaps"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -s -w
      -X main.version=#{version}
    ]
    system "go", "build", *std_go_args(output: libexec/"tlapm-mcp", ldflags:), "./cmd/tlapm-mcp"
    chmod 0755, libexec/"tlapm-mcp"

    tlaps_bin = formula_opt_bin("artagon/formal/tlaps")
    (bin/"tlapm-mcp").write <<~SH
      #!/bin/bash
      set -euo pipefail
      export PATH="#{tlaps_bin}:${PATH:-/usr/bin:/bin}"
      if (($# > 0))
      then
        exec "#{libexec}/tlapm-mcp" "$@"
      fi
      exec "#{libexec}/tlapm-mcp"
    SH
  end

  def caveats
    <<~EOS
      Homebrew manages upgrades via:
        brew upgrade artagon/formal/tlapm-mcp

      `tlapm-mcp` is a local stdio MCP server (`#{opt_bin}/tlapm-mcp`) backed by
      `artagon/formal/tlaps` (`tlapm`). It makes zero outbound network calls and
      does not modify any user or agent configuration files.
    EOS
  end

  test do
    require "open3"
    require "timeout"

    ENV["HOME"] = testpath.to_s
    (testpath/"SimpleProof.tla").write <<~TLA
      ---- MODULE SimpleProof ----
      THEOREM Simple == TRUE
      OBVIOUS
      ====
    TLA

    init_req = {
      jsonrpc: "2.0",
      id:      1,
      method:  "initialize",
      params:  {
        protocolVersion: "2025-06-18",
        capabilities:    {},
        clientInfo:      { name: "homebrew", version: "1" },
      },
    }.to_json
    inited = { jsonrpc: "2.0", method: "notifications/initialized" }.to_json
    list_req = { jsonrpc: "2.0", id: 2, method: "tools/list" }.to_json
    check_req = {
      jsonrpc: "2.0",
      id:      3,
      method:  "tools/call",
      params:  {
        name:      "check",
        arguments: { file: (testpath/"SimpleProof.tla").to_s },
      },
    }.to_json
    prove_req = {
      jsonrpc: "2.0",
      id:      4,
      method:  "tools/call",
      params:  {
        name:      "prove",
        arguments: { file: (testpath/"SimpleProof.tla").to_s, line: 2 },
      },
    }.to_json

    Open3.popen3((bin/"tlapm-mcp").to_s) do |stdin, stdout, _stderr, wait_thr|
      Timeout.timeout(60) do
        stdin.puts init_req
        stdin.flush
        init_resp = JSON.parse(stdout.gets)
        assert_equal 1, init_resp["id"]

        stdin.puts inited
        stdin.puts list_req
        stdin.flush
        list_resp = JSON.parse(stdout.gets)
        tool_names = list_resp.dig("result", "tools").map { |t| t["name"] }
        assert_includes tool_names, "check"
        assert_includes tool_names, "prove"

        stdin.puts check_req
        stdin.flush
        check_resp = JSON.parse(stdout.gets)
        assert_equal 3, check_resp["id"]
        refute check_resp.key?("error"), "check failed: #{check_resp}"

        stdin.puts prove_req
        stdin.flush
        prove_resp = JSON.parse(stdout.gets)
        assert_equal 4, prove_resp["id"]
        refute prove_resp.key?("error"), "prove failed: #{prove_resp}"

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
