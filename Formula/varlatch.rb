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
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.0/varlatch-0.64.0-darwin-arm64"
      sha256 "bec0b0b7997781672a867bae5b93278896aa384ebc7378b7c6ba589f68af7c01"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.0/varlatch-0.64.0-darwin-amd64"
      sha256 "8d7427775ad30c61890a1bd8664bfafa40c566ac54c58e36c266259939bb4500"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.0/varlatch-0.64.0-linux-arm64"
      sha256 "0857b52d67607307f6e1782953284ce27a85acab1344a57d21f762a2396c0152"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.64.0/varlatch-0.64.0-linux-amd64"
      sha256 "685c3b98f79e944a9229fff7d0ffe9e574a9b82d3f68a7919c811607c5ef587d"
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
