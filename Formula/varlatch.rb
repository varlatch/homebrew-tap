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
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.2/varlatch-0.76.2-darwin-arm64"
      sha256 "05f1147392436d50b3efa4b4f0b1e69e89ca6688906d5c3246c438bd3b9a8fff"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.2/varlatch-0.76.2-darwin-amd64"
      sha256 "f55c40471e70f046f76996ba1efc66c1972a6280b6ac3915d3bcde55e6e0e905"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.2/varlatch-0.76.2-linux-arm64"
      sha256 "da4175efb00b664795a2c8d1354853f7ee886f120828b6365c393aca0e7712bb"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.2/varlatch-0.76.2-linux-amd64"
      sha256 "68ea4a79e56391456ca0603a9a96fbf7e0650b5aa7408c349b96f8cd59515abd"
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
