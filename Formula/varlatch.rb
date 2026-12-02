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
      url "https://github.com/varlatch/varlatch/releases/download/v0.55.0/varlatch-0.55.0-darwin-arm64"
      sha256 "d5f72ef5ee0c033098222fdf5b855146b48285e6209f9e271e031362364116c3"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.55.0/varlatch-0.55.0-darwin-amd64"
      sha256 "22561b87d5e8eddc3c464717428b7e5e25339b629885279d6c6a47a352e875df"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.55.0/varlatch-0.55.0-linux-arm64"
      sha256 "de51b2b2ad0cc0a2fd420f44eca64192a61b3a37eea21bbde3d5dfdae9a5e45b"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.55.0/varlatch-0.55.0-linux-amd64"
      sha256 "93d8ec78b9c89d4ec8c0f7e716dd969c8ca8d0362cf7c47af26bf65b0286968d"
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
