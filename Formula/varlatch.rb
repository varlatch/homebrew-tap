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
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.3/varlatch-0.76.3-darwin-arm64"
      sha256 "5bffb0e2e88f22ae0a577cf83d7de58d0f313733537a453a8e9ceaacbecde527"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.3/varlatch-0.76.3-darwin-amd64"
      sha256 "a3520a4b85c8a05e4f8bc80b31fed3b0df1dfe5bb05ce19db2a18cc50a135f5f"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.3/varlatch-0.76.3-linux-arm64"
      sha256 "d2efe54c9613753b31f9a30c39aa1f3c93dc34032ce24aee14f5214c0c0ef782"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.3/varlatch-0.76.3-linux-amd64"
      sha256 "684b4c9f83d2b6517e011fd3d26561e5793aa16366e6722b669d78b11e51def2"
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
