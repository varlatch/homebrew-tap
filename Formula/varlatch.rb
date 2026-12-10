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
      url "https://github.com/varlatch/varlatch/releases/download/v0.62.0/varlatch-0.62.0-darwin-arm64"
      sha256 "43dd692469752c8d9c830f01b312b9cf9e065b8f2c271f906db94459285aa648"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.62.0/varlatch-0.62.0-darwin-amd64"
      sha256 "db7b120b77f4f7650ed519af82a1108138a63eb80356809f84673969daf0b928"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.62.0/varlatch-0.62.0-linux-arm64"
      sha256 "0d7f090a80a08253c34caae29cb7ce62c1b3c053c710add9ad8b831eb49f263f"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.62.0/varlatch-0.62.0-linux-amd64"
      sha256 "63d33a01fd2be66c3afb92f47637294f7c28916de6d8d837fac819382f73c3e0"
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
