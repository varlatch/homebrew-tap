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
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.1/varlatch-0.64.1-darwin-arm64"
      sha256 "bc08eda7e615f5bad2fbf82d56e6761ffff269124c364f1e555047674592b964"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.1/varlatch-0.64.1-darwin-amd64"
      sha256 "e529c9f030d43ef69b0c85789acf58375a9ff5034ef6afe9d85fb7293b83e8c6"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.1/varlatch-0.64.1-linux-arm64"
      sha256 "b13bca4980bd9df5edd1fcb683ab96c2d558752e240064942388b1f8058b7360"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.1/varlatch-0.64.1-linux-amd64"
      sha256 "1a383d949a768ebb75196ce8c103aed0a4bfb7664a1827d0045aa653f3632d9d"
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
