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
  VERSION = "0.1.41".freeze
  GITHUB_REPO = "rustfs/cli".freeze
  BINARIES = {
    "macos-arm64" => "9e73e5664374ca23ffe31c71f84d331da8cef9ef372c5147ccaa14bb5237ca13",
    "macos-amd64" => "d8a0cbea74c92cb89faa59ebbef19dafc1cd64f0123083e1bc725f8d35307a5f",
    "linux-arm64" => "103d262bb3125523cbd1a009f00e0dd82870f87463adf6e054be8d9c53349f44",
    "linux-amd64" => "f63716e4697c7448d42e1a39029464c446d6299619e5db0c0c6f3126b50f444b",
  }.freeze

  desc "A S3-compatible command-line client written in Rust."
  homepage "https://rustfs.com"
  url "https://github.com/#{GITHUB_REPO}/archive/refs/tags/v#{VERSION}.tar.gz"
  sha256 "fefeee81cd022fabdcf83f17bc665f7aa00ec2bc0c5e8782b81d80e6f69fda11"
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
