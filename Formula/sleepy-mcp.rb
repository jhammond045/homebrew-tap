# sleepy-mcp formula. Installs the release executable as is (no archive, nothing built).
# Update version and checksums for each release: see packaging/homebrew/README.md in the sleepy-mcp repository.
class SleepyMcp < Formula
  desc "Stdio MCP proxy that keeps servers asleep until an agent needs them"
  homepage "https://github.com/jhammond045/sleepy-mcp"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/jhammond045/sleepy-mcp/releases/download/v0.3.1/sleepy-mcp-aarch64-apple-darwin"
      sha256 "a524e8056fcd8bf87fdea515e6eb6aa1e574df5744b201bb35e4396b08f8777b"
    end
    on_intel do
      url "https://github.com/jhammond045/sleepy-mcp/releases/download/v0.3.1/sleepy-mcp-x86_64-apple-darwin"
      sha256 "90388de0c693fb1ea1d36aea330e337ab06711392e11a0952aae108d3e00cf51"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/jhammond045/sleepy-mcp/releases/download/v0.3.1/sleepy-mcp-aarch64-unknown-linux-musl"
      sha256 "87cd2a4fcd342ef92d7fa984eaf53ae1f87a83fec021f347c2d7edaa972ceea7"
    end
    on_intel do
      url "https://github.com/jhammond045/sleepy-mcp/releases/download/v0.3.1/sleepy-mcp-x86_64-unknown-linux-musl"
      sha256 "907fda8f6789924bc16490e2fa1e186ea32f34f306e6805580d177b2cfa6f9b7"
    end
  end

  def install
    # The download is the executable itself, staged under its release name.
    bin.install Dir["sleepy-mcp-*"].fetch(0) => "sleepy-mcp"
  end

  def caveats
    <<~EOS
      To put the MCP servers in your agents' configs behind sleepy-mcp:
        sleepy-mcp setup --launcher #{opt_bin}/sleepy-mcp
      (--launcher keeps the configs pointing at a path that survives `brew upgrade`.)
      Before `brew uninstall`, restore the configs with:
        sleepy-mcp unwrap --all
    EOS
  end

  test do
    assert_match "sleepy-mcp #{version}", shell_output("#{bin}/sleepy-mcp --version")
    (testpath/"servers.json").write <<~JSON
      {"mcpServers": {"demo": {"command": "npx", "args": ["-y", "some-mcp-server"]}}}
    JSON
    wrapped = shell_output("#{bin}/sleepy-mcp wrap #{testpath}/servers.json --launcher #{opt_bin}/sleepy-mcp")
    assert_match "\"command\": \"#{opt_bin}/sleepy-mcp\"", wrapped
    # status reads configs under HOME and starts nothing.
    ENV["HOME"] = testpath
    assert_match "No MCP client configs found", shell_output("#{bin}/sleepy-mcp status")
  end
end
