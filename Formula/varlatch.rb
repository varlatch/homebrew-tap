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
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.1/varlatch-0.63.1-darwin-arm64"
      sha256 "79f49e4d4e996e1390a5027a98d4daaf7772e5c1429bcf261fa830ae7b34b49f"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.1/varlatch-0.63.1-darwin-amd64"
      sha256 "877e05c7e6dc2437b79a2ba9918d30a0ff674082e2dcb56020115b84c65dcebc"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.1/varlatch-0.63.1-linux-arm64"
      sha256 "3704a81772b34e5d28f2bd218a3d3c6c52490ada785dedbc402505a23a023ae7"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.1/varlatch-0.63.1-linux-amd64"
      sha256 "691f4e65e331474e5a3538eb1feef6598f55a43dfc36b3d8e36b5bda66388b53"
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
