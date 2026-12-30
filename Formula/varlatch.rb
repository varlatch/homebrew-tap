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
      url "https://github.com/varlatch/varlatch/releases/download/v0.72.0/varlatch-0.72.0-darwin-arm64"
      sha256 "55ac584b85814056974b045ed09a8a070754457aff0df5468a527a1d1e0fa790"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.72.0/varlatch-0.72.0-darwin-amd64"
      sha256 "49d72000a76ace314243abdf196ed5c0e5b9387c99fb039aa412163af2eb3c6f"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.72.0/varlatch-0.72.0-linux-arm64"
      sha256 "b5f71f2cd8fdc0c97317b3ef7243abcf27d8581d028143c7e7ba43d1dd80a44d"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.72.0/varlatch-0.72.0-linux-amd64"
      sha256 "8bf6189caf9d184861bf8ed6e7d30a60533352b51a89c574b2cd8e208176b902"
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
