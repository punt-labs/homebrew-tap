# typed: false
# frozen_string_literal: true

class McpProxy < Formula
  desc "Lightweight proxy bridging MCP stdio to shared daemon processes"
  homepage "https://github.com/punt-labs/mcp-proxy"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/punt-labs/mcp-proxy/releases/download/v0.7.0/mcp-proxy-darwin-arm64"
      sha256 "aa0778a77c2afa5a50f9c4ed13edcd4e5b5d63f9a7e461162c319d8fc9dbae3a"
    end

    on_intel do
      url "https://github.com/punt-labs/mcp-proxy/releases/download/v0.7.0/mcp-proxy-darwin-amd64"
      sha256 "97a378de08b4c1d4982359bd4f407a1deee3e0d63f40970c44e27f5a508193bf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/punt-labs/mcp-proxy/releases/download/v0.7.0/mcp-proxy-linux-arm64"
      sha256 "09fc38785c1b0ae016c751e18ca0642e5530fc3203342cb56b77cff21103e43d"
    end

    on_intel do
      url "https://github.com/punt-labs/mcp-proxy/releases/download/v0.7.0/mcp-proxy-linux-amd64"
      sha256 "f32f1fb992efab342290e9337c637a1abd5800f1633927ab567b7d6c62569971"
    end
  end

  def install
    binary = Dir["mcp-proxy-*"].first || "mcp-proxy"
    bin.install binary => "mcp-proxy"
  end

  test do
    system "#{bin}/mcp-proxy", "version"
    assert_equal "mcp-proxy #{version}", shell_output("#{bin}/mcp-proxy --version").strip
    result = shell_output("#{bin}/mcp-proxy --config missing --profile-version 1 --check-config 2>&1", 1)
    assert_match "profile is required", result
  end
end
