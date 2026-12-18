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
      url "https://github.com/varlatch/varlatch/releases/download/v0.65.0/varlatch-0.65.0-darwin-arm64"
      sha256 "6d8b216c8c0ff6dc3903a9370f8bee62914251cffc186d3b474cef2ce54504d5"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.65.0/varlatch-0.65.0-darwin-amd64"
      sha256 "0e9593ec174ca69e8126701c6c8bb96a9cfc6e8910c1707615f378a3adf7a7e9"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.65.0/varlatch-0.65.0-linux-arm64"
      sha256 "6f6e84b58dade64597a89211cc3f322b8c64826aef965eec1e68685c685d86c8"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.65.0/varlatch-0.65.0-linux-amd64"
      sha256 "9df02a38c6181bee0ca5825408b16a38f67afb96c02f6211087d6dea18afacb6"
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
