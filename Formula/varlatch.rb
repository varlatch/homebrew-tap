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
      url "https://github.com/varlatch/varlatch/releases/download/v0.75.0/varlatch-0.75.0-darwin-arm64"
      sha256 "39c0459c65e5024830c0bc2388f85c44e6dd5264dc1ddd73033b6a8b9691146f"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.75.0/varlatch-0.75.0-darwin-amd64"
      sha256 "55d1285ae9f2397df136cb4902f62eb224b7552b8598dba5daf76eb71aaf7b46"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.75.0/varlatch-0.75.0-linux-arm64"
      sha256 "6613f2da9351ab7fa3242c5a240ce365ef4de19f800b1587cef68b4fa6ab3854"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.75.0/varlatch-0.75.0-linux-amd64"
      sha256 "d75a1ad176e27d5ea836a13e23686327167bd8fd0413828a27f73fc076f3fe78"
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
