# Copyright 2024 RustFS Team
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

class Rc < Formula
  VERSION = "0.1.40".freeze
  GITHUB_REPO = "rustfs/cli".freeze
  BINARIES = {
    "macos-arm64" => "292e8e39170bcfa4292ae53d1fb5b4825d403cc923f1ff4ad927249546b5c111",
    "macos-amd64" => "22cbab7677eaca3c1fa7e51c960c6386df6d9f1a2a364b49a9d7ee6b99cd19d3",
    "linux-arm64" => "9c16527d7a43d0ce57e396041e632cde38cb3b671779e0a39f3e38ed4fc18962",
    "linux-amd64" => "3cf9eb5216626f9600a51daecadb068af311adf466efcf95eb115b1bf0c78e85",
  }.freeze

  desc "A S3-compatible command-line client written in Rust."
  homepage "https://rustfs.com"
  url "https://github.com/#{GITHUB_REPO}/archive/refs/tags/v#{VERSION}.tar.gz"
  sha256 "a91c461bcb48e0d47c004004e500c35a1940ef5136c6d083c62b893105e505b7"
  license "Apache-2.0 or MIT"

  on_macos do
    on_arm do
      resource "binary" do
        url "https://github.com/#{GITHUB_REPO}/releases/download/v#{VERSION}/rustfs-cli-macos-arm64-v#{VERSION}.tar.gz"
        sha256 BINARIES["macos-arm64"]
      end
    end

    on_intel do
      resource "binary" do
        url "https://github.com/#{GITHUB_REPO}/releases/download/v#{VERSION}/rustfs-cli-macos-amd64-v#{VERSION}.tar.gz"
        sha256 BINARIES["macos-amd64"]
      end
    end
  end

  on_linux do
    on_arm do
      resource "binary" do
        url "https://github.com/#{GITHUB_REPO}/releases/download/v#{VERSION}/rustfs-cli-linux-arm64-v#{VERSION}.tar.gz"
        sha256 BINARIES["linux-arm64"]
      end
    end

    on_intel do
      resource "binary" do
        url "https://github.com/#{GITHUB_REPO}/releases/download/v#{VERSION}/rustfs-cli-linux-amd64-v#{VERSION}.tar.gz"
        sha256 BINARIES["linux-amd64"]
      end
    end
  end

  def install
    odie "This formula has no pre-compiled binary for your platform: #{system_target}" unless BINARIES.key?(system_target)

    ohai "Installing from pre-compiled binary..."
    resource("binary").stage do
      bin.install "rc"
    end
  end

  def caveats
    <<~EOS
      Thank you for installing rustfs-cli alias rc!

      === Quick Start ===
      # View all available commands and help information:
      rc --help

      # Check the version:
      rc --version

      === Developer Guide ===
      If you want to build from source manually:

      1. Clone the repository:
         git clone https://github.com/#{GITHUB_REPO}.git
         cd cli

      2. Compile the project:
         cargo build --release -p rustfs-cli

      3. The binary will be located at:
         ./target/release/rc

      === Additional Notes ===
      If you encounter issues with missing dependencies, ensure the following are installed:
      - Rust toolchain (install via Homebrew or from https://rustup.rs/)
    EOS
  end

  def test
    version_output = shell_output("#{bin}/rc -V")
    assert_match "rc #{VERSION}", version_output
  end

  private

  def system_target
    @system_target ||= begin
                         os = OS.mac? ? "macos" : "linux"
                         arch = case Hardware::CPU.arch
                                when :arm, :arm64, :aarch64 then "arm64"
                                else "amd64"
                                end
                         "#{os}-#{arch}"
                       end
  end

  # Note: Homebrew formulas must be reproducible and cannot hit the network
  # to determine versions at install time. This livecheck tells `brew livecheck`
  # to use GitHub releases to find new versions. We also provide a workflow in
  # this tap to automatically bump this formula when a new release appears.
  livecheck do
    url :stable
    strategy :github_latest
  end
end
