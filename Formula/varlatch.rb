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
      url "https://github.com/varlatch/varlatch/releases/download/v0.58.0/varlatch-0.58.0-darwin-arm64"
      sha256 "97c838633fbf3af88dcb181496f10ae798309da9b32bc762ba9e33df98ed6bf8"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.58.0/varlatch-0.58.0-darwin-amd64"
      sha256 "76e14dc13b881d8fa7f89ad6816d204cc5747ff8ebce06e80585faa613f0ea44"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.58.0/varlatch-0.58.0-linux-arm64"
      sha256 "e7ee1402ec9f8ad308752a9648190ab728718796c29eb44265589494ab58f2da"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.58.0/varlatch-0.58.0-linux-amd64"
      sha256 "d0aaf2d3ce2641dcd0fe6856dd9023ecb62a753957f61fb04799d6f0c813d849"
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
