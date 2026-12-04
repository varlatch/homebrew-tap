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
      url "https://github.com/varlatch/varlatch/releases/download/v0.57.0/varlatch-0.57.0-darwin-arm64"
      sha256 "48cdb58a6ab0609ca8b36158e4092adba2ae86f011c9a09ce93158df459a490d"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.57.0/varlatch-0.57.0-darwin-amd64"
      sha256 "2027947a746b48e68d8691f16fa83075403447ec210c20b1f89099b114e70ff0"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.57.0/varlatch-0.57.0-linux-arm64"
      sha256 "a3f31c95c41e250e248a15919ae1995efa193527ae442843ad282bf45163d2d8"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.57.0/varlatch-0.57.0-linux-amd64"
      sha256 "993acf65d9badb8d454c7d65ac66efe4fa0be40132a24773080cbf57c64f9b7e"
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
