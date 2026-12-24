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
      url "https://github.com/varlatch/varlatch/releases/download/v0.66.0/varlatch-0.66.0-darwin-arm64"
      sha256 "8f2fa2e48889c7fc95fb9bee282ebaa5ff9c06617d558e36fc41848b9ccfc65e"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.66.0/varlatch-0.66.0-darwin-amd64"
      sha256 "2b2daa5b465bc0b4e4dd1787d7a91bd69611c976aec72112ab356e61ba04b85b"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.66.0/varlatch-0.66.0-linux-arm64"
      sha256 "bd2db84990ee6e203add27251daf5f1f8f4479bf453c885ee819ee1b820104db"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.66.0/varlatch-0.66.0-linux-amd64"
      sha256 "217bd14b43b3dedd8d4bdfc65b4fdb13dedadfaa1f0ae0b5d347cbd99e4bd7c7"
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
