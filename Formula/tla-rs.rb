class TlaRs < Formula
  desc "Native Rust TLA+ model checker, interactive TUI, and stdio MCP server"
  homepage "https://github.com/fabracht/tla-rs"
  url "https://static.crates.io/crates/tla-checker/tla-checker-0.24.12.crate"
  sha256 "9ce42fd94c184c7cdaf61ed979a0bdee195202562f083acc86d8d9d99865e485"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/fabracht/tla-rs.git", branch: "main"

  livecheck do
    url :stable
    strategy :crate
  end

  bottle do
    root_url "https://github.com/artagon/homebrew-formal/releases/download/tla-rs-0.24.12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "fafe2f3b954752cd48e43a030f877e34854e6045110d8921c63d9770728f8800"
    sha256 cellar: :any,                 arm64_linux:  "b7663db42d40ef98cb90d17c1c6b0afa4a9b51436395dcb22dd78edd9dc3ca73"
    sha256 cellar: :any,                 x86_64_linux: "326d380983884111de511d49efef03b0695aceef9f9249058a3d16ad057f56ef"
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
        brew upgrade artagon/formal/tla-rs

      Installed binaries:
        tla      Native Rust TLA+ checker and interactive TUI (`-i`)
        tla-mcp  Zero-network stdio MCP server (`#{opt_bin}/tla-mcp`)

      `tla-mcp` `check_spec` requires explicit `max_states`, `max_depth`, and
      `max_seconds` bounds (no unbounded defaults). This formula makes zero
      network calls and does not modify any user or agent configuration files.
    EOS
  end

  test do
    require "open3"
    require "timeout"

    ENV["HOME"] = testpath.to_s
    (testpath/"Counter.tla").write <<~TLA
      ---- MODULE Counter ----
      EXTENDS Naturals
      VARIABLE x
      Init == x = 0
      Next == x < 3 /\\ x' = x + 1
      Spec == Init /\\ [][Next]_x
      TypeOK == x \\in 0..3
      ====
    TLA
    (testpath/"Counter.cfg").write <<~CFG
      SPECIFICATION Spec
      INVARIANT TypeOK
    CFG

    assert_match version.to_s, shell_output("#{bin}/tla --version")
    val_out = shell_output("#{bin}/tla #{testpath}/Counter.tla --validate")
    refute_match "error", val_out.downcase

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
    unbounded_req = {
      jsonrpc: "2.0",
      id:      3,
      method:  "tools/call",
      params:  {
        name:      "check_spec",
        arguments: {
          spec_path: (testpath/"Counter.tla").to_s,
        },
      },
    }.to_json
    bounded_req = {
      jsonrpc: "2.0",
      id:      4,
      method:  "tools/call",
      params:  {
        name:      "check_spec",
        arguments: {
          spec_path:   (testpath/"Counter.tla").to_s,
          config_path: (testpath/"Counter.cfg").to_s,
          max_states:  1000,
          max_depth:   20,
          max_seconds: 10,
        },
      },
    }.to_json

    Open3.popen3((bin/"tla-mcp").to_s) do |stdin, stdout, _stderr, wait_thr|
      Timeout.timeout(20) do
        stdin.puts init_req
        stdin.flush
        init_resp = JSON.parse(stdout.gets)
        assert_equal 1, init_resp["id"]

        stdin.puts inited
        stdin.puts list_req
        stdin.flush
        list_resp = JSON.parse(stdout.gets)
        tool_names = list_resp.dig("result", "tools").map { |t| t["name"] }
        assert_includes tool_names, "validate_spec"
        assert_includes tool_names, "check_spec"

        stdin.puts unbounded_req
        stdin.flush
        bound_resp = JSON.parse(stdout.gets)
        assert_equal 3, bound_resp["id"]
        assert(bound_resp.key?("error") || bound_resp.dig("result", "isError") == true,
               "Expected check_spec without bounds to be rejected, got: #{bound_resp}")

        stdin.puts bounded_req
        stdin.flush
        ok_resp = JSON.parse(stdout.gets)
        assert_equal 4, ok_resp["id"]
        refute ok_resp.key?("error"), "Expected budgeted check_spec to succeed, got: #{ok_resp}"
        refute_equal true, ok_resp.dig("result", "isError")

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
