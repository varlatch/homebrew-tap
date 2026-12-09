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
      url "https://github.com/varlatch/varlatch/releases/download/v0.60.0/varlatch-0.60.0-darwin-arm64"
      sha256 "58f6645b4c8ce1eda8ed23312855550c9083d8de1562fc8823e5b396bcd2453b"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.60.0/varlatch-0.60.0-darwin-amd64"
      sha256 "18f1fbf1f6fb89a41006271bfbe6a86b19a4a8042c177188aa7a7c3e0a61d5e3"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.60.0/varlatch-0.60.0-linux-arm64"
      sha256 "fc774bb758f7c779926a8c301185d71c196f33600902c0ee04f6dfc70e54d295"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.60.0/varlatch-0.60.0-linux-amd64"
      sha256 "0f62962a5644e20e7b73400c7f8c4b03318fd86820bce5d798ef2896f3d617ff"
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
