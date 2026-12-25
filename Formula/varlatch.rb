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
      url "https://github.com/varlatch/varlatch/releases/download/v0.67.0/varlatch-0.67.0-darwin-arm64"
      sha256 "9d807be17586854bcbaf24c6fc9f286fcedcc69e432c5d9d84bfe29f788b45a9"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.67.0/varlatch-0.67.0-darwin-amd64"
      sha256 "0f28b73fc860051977a378f6ed5c662cec1780c98f7a1ab482117a84004be5c4"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.67.0/varlatch-0.67.0-linux-arm64"
      sha256 "6efcfc1912940fe2689b0b56e171d8c609427a3ce085de336e4da99ac1245730"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.67.0/varlatch-0.67.0-linux-amd64"
      sha256 "0904ab11eb8172071b52f76eb68544157eb52e8d844bde93b28530dcf933e9ef"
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
