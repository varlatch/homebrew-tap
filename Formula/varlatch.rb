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
      url "https://github.com/varlatch/varlatch/releases/download/v0.54.1/varlatch-0.54.1-darwin-arm64"
      sha256 "5560c14c5fe0607d7f1e8a6eba43ab41328e813c3437a60f1d881d74f355d1f8"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.54.1/varlatch-0.54.1-darwin-amd64"
      sha256 "c4f47539e39c206189893aa500739c1a5e70e633c07cbe29f818f1c74a32c122"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.54.1/varlatch-0.54.1-linux-arm64"
      sha256 "86e558f2909d3a94522caa4b6a474b03ffb9f3c4eb9e18e803ebbc851f9b4920"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.54.1/varlatch-0.54.1-linux-amd64"
      sha256 "57d7cb93d2808f280318abe489ab675688b02825da73b23505a149fc114d9bca"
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
