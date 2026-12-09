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
      url "https://github.com/varlatch/varlatch/releases/download/v0.61.0/varlatch-0.61.0-darwin-arm64"
      sha256 "bfea5f092cc1de1cea594a36e27d3e34232a6f2020296396265127faaffe9c89"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.61.0/varlatch-0.61.0-darwin-amd64"
      sha256 "bb7ab0acd64e68b9e56ba9327b6beef92dce7353270466c769e8cc48e91d4f00"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.61.0/varlatch-0.61.0-linux-arm64"
      sha256 "f5e459b4fe49b25b6da7c64c7a2b97f851121661f18504b82e49695901123e03"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.61.0/varlatch-0.61.0-linux-amd64"
      sha256 "2e631b830c472770d0c7ab20388ee690a5bbc266f3b9d1f70848a9723cc8618c"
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
