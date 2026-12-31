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
      url "https://github.com/varlatch/varlatch/releases/download/v0.74.0/varlatch-0.74.0-darwin-arm64"
      sha256 "30d8df5d2806364e40370b0d974e8642bb0f36447b60b9376b5b4c936ae311d0"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.74.0/varlatch-0.74.0-darwin-amd64"
      sha256 "0c2c7ca47c76ac60e4f89a524b48542c2349d8a687fc06eead5b82e7130b6cd7"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.74.0/varlatch-0.74.0-linux-arm64"
      sha256 "8b09417232f29980f82b5eab9c82706817c9fc0e7f98637726cd88574907cc2d"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.74.0/varlatch-0.74.0-linux-amd64"
      sha256 "0664568e41d05c419583d8246c36b976c699fc750175fa2e728a6823e2282f56"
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
