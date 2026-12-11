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
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.0/varlatch-0.63.0-darwin-arm64"
      sha256 "c0b901d3be4e136396396d3dc14111f462fc96bdf6570e47391834d5e9a678a0"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.0/varlatch-0.63.0-darwin-amd64"
      sha256 "b6075f7e03e5facf1635362e55c6f11dd2ff3540407ce1edcd848fa4fb5b7a3a"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.0/varlatch-0.63.0-linux-arm64"
      sha256 "d3966ebe8100aa22669bd8380c81b549012da1666e1c8f54f078c4c0e4e97cb5"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.63.0/varlatch-0.63.0-linux-amd64"
      sha256 "d0c99f5fb412f0a99618ef92bb0a8c3e275687838bbd868e49e8df6fe82c9dc9"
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
