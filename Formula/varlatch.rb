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
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.0/varlatch-0.76.0-darwin-arm64"
      sha256 "83e4d949fda3a5025183d6e8ce25f631262c0588c78716f66cb7e8563f23ea50"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.0/varlatch-0.76.0-darwin-amd64"
      sha256 "2caa2334ddff05172ac2614f64631690e359aec3741f880d9493485993ceb96b"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.0/varlatch-0.76.0-linux-arm64"
      sha256 "cbdb62c5fda357d293902e00af9e07ee99d76799b0da1e18723828087366a946"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.0/varlatch-0.76.0-linux-amd64"
      sha256 "3f3fe1c70dede7ad83eb1e93b94169477340e12503faec3b76f03e90c96a8deb"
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
