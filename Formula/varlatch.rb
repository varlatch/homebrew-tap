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
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.1/varlatch-0.76.1-darwin-arm64"
      sha256 "8582b4892c70f2f6e76869b1bd82b00fec88276b31b968886d78a0bee28a6218"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.1/varlatch-0.76.1-darwin-amd64"
      sha256 "bd62692b49798477a72b417cbd1a1e7a122c538e31f822b570065497acd183fb"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.1/varlatch-0.76.1-linux-arm64"
      sha256 "9fd6fb5ce0f61d2b0f0cf94ff3cd18dc77047822d908bccca58458d26084b0c8"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.1/varlatch-0.76.1-linux-amd64"
      sha256 "7cf8823d45abd1d715d62f2ed1d9427a843dd533f419ec39f7e67bbcc74c7966"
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
