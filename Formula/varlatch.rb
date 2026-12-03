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
      url "https://github.com/varlatch/varlatch/releases/download/v0.56.0/varlatch-0.56.0-darwin-arm64"
      sha256 "3ca64f79daae6d680442deb93093174fe751dad6f1d7ea52d170ae0bff661054"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.56.0/varlatch-0.56.0-darwin-amd64"
      sha256 "255b92a65e35d96674f9d633ee52656b629c0ee089b355c6d4dc58206c0b6336"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.56.0/varlatch-0.56.0-linux-arm64"
      sha256 "f62a3c498f04700dd0a7fa7e455d640ef7e335fadddbeeaa0eee47c2953e155c"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.56.0/varlatch-0.56.0-linux-amd64"
      sha256 "bfbe26c8a9ad65eb875368f248dd1300d31ea763ac3f83af8e739647f66fc6d6"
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
