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
      url "https://github.com/varlatch/varlatch/releases/download/v0.69.0/varlatch-0.69.0-darwin-arm64"
      sha256 "e177f8b9cc96ebdb415c319e12d696d60bfb6724d9de8069feaeb7f7b20ba0ce"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.69.0/varlatch-0.69.0-darwin-amd64"
      sha256 "8310a4112825f4ea9e954442be110197a396b7ea307946465337d01b849b2e3e"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.69.0/varlatch-0.69.0-linux-arm64"
      sha256 "d4bb33b90e1d1d092a18f2ff8714f3d003fe1d00bbefed4ae51029e5bfcd3c97"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.69.0/varlatch-0.69.0-linux-amd64"
      sha256 "6bbd54f2ee9295e864edfd8ee85e253fb303f2d65acd041f6d2e86e61b36cfdd"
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
