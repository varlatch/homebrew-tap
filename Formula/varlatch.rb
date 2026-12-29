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
      url "https://github.com/varlatch/varlatch/releases/download/v0.70.0/varlatch-0.70.0-darwin-arm64"
      sha256 "c5252c3607e566f6a5309c3cceed312d0e69fcea97fd594f538a266ec471b01f"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.70.0/varlatch-0.70.0-darwin-amd64"
      sha256 "ef2578a43d2a22fb878c9f08531cbd49f08267718672a60454ea6168ca4ab3bc"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.70.0/varlatch-0.70.0-linux-arm64"
      sha256 "af384191f9b32c7d2681238f6d742263b86808acc7cf460c773537a951a4b335"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.70.0/varlatch-0.70.0-linux-amd64"
      sha256 "96cb783aafd2e94ecb7d8297650021b307af61585e354f27bce54358801d6afe"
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
