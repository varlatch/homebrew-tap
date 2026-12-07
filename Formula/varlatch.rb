class Varlatch < Formula
  desc "Self-host-first secrets and configuration manager CLI"
  homepage "https://varlatch.com"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # The Go CLI, one native binary per platform (varlatch/varlatch ADR-0059).
  # Each sha256 is the file's line in the release's SHA256SUMS, whose
  # Sigstore signature bump-varlatch.yml checks before it changes them.
  on_macos do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.59.0/varlatch-0.59.0-darwin-arm64"
      sha256 "c17a856a3ae04afa157cef1f8072352875b0693be1a2582f344c3dc418b9fdad"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.59.0/varlatch-0.59.0-darwin-amd64"
      sha256 "f633f1a84fbae2e1db802c5184e4491f943f3fc27cb1e9d54234ce35f64dcdbc"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.59.0/varlatch-0.59.0-linux-arm64"
      sha256 "5d00ed0eb1aa422bca9eac2e243884edc526e4b57d80a738739b443346cc438a"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.59.0/varlatch-0.59.0-linux-amd64"
      sha256 "ef569f3f87835ea7b8904c3b81b54e85d7f0b22c5fe864c1c4ae29e6beaa21cb"
    end
  end

  def install
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    # Homebrew owns this file: `brew upgrade` updates it, and the CLI's
    # self-update sees it under the Cellar and points there.
    bin.install "varlatch-#{version}-#{os}-#{arch}" => "varlatch"
  end

  def caveats
    <<~EOS
      varlatch is now one native binary and no longer needs Node.js.
      If nothing else uses it, `brew autoremove` removes the node an
      earlier varlatch pulled in.

      `varlatch self-update` refuses for a Homebrew install; upgrade with
        brew upgrade varlatch
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/varlatch --version")

    ENV["VARLATCH_CONFIG_DIR"] = testpath
    assert_match '"servers":[]', shell_output("#{bin}/varlatch status --json").gsub(/\s/, "")

    assert_match "brew upgrade varlatch", shell_output("#{bin}/varlatch self-update 2>&1", 1)
  end
end
