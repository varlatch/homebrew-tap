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
      url "https://github.com/varlatch/varlatch/releases/download/v0.68.0/varlatch-0.68.0-darwin-arm64"
      sha256 "78ff7ba0ef0a0ddc1ee6c72fe8376821ada161b1b2c3dde0085b4236f8373613"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.68.0/varlatch-0.68.0-darwin-amd64"
      sha256 "85e60c74ffe00f1973b35d2e35db46faa81eb9a91adbcec9e5aa6364805d701f"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.68.0/varlatch-0.68.0-linux-arm64"
      sha256 "7662241de4cd0ff820df04b310dac7de5706f9c5a1d434b12832380c945ca525"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.68.0/varlatch-0.68.0-linux-amd64"
      sha256 "8e1766499da4b6c1de5da13142fff57b3e04824c0436a46a88439e7dd6568017"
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
