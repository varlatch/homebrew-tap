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
      url "https://github.com/varlatch/varlatch/releases/download/v0.71.0/varlatch-0.71.0-darwin-arm64"
      sha256 "45ad6d59ec4ff26f6b765ebeb725ff256cbba25b361d6b3387a11018c77527cc"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.71.0/varlatch-0.71.0-darwin-amd64"
      sha256 "0d36d831074294bf61ccb4670619d085a56bda9eb12b60f67b22b81c6c647ec4"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.71.0/varlatch-0.71.0-linux-arm64"
      sha256 "430c1edeadb7b8ab038fb317843866463ae0de337f07f7488f16da2fa716c71f"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.71.0/varlatch-0.71.0-linux-amd64"
      sha256 "68c71a91b167934b5b56e55a6f0a95bdcc4dcc301b0bd16617b7d20186c04cbf"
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
