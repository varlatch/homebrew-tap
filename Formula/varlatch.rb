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
      url "https://github.com/varlatch/varlatch/releases/download/v0.53.0/varlatch-0.53.0-darwin-arm64"
      sha256 "59dc149894956756a12c9d618a8652b7e345486bb8f3c85baa879bff674b2711"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.53.0/varlatch-0.53.0-darwin-amd64"
      sha256 "3378ac8b169d897cfd7a635359f78aa7e142a11594316c38c2b0f20ab6bc88e8"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.53.0/varlatch-0.53.0-linux-arm64"
      sha256 "da22a243717f3c2b8236bbe53fb82ba7bd9f81ea81fb3c8e81c16e5cb02191ce"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.53.0/varlatch-0.53.0-linux-amd64"
      sha256 "5e618e1568f5aca8a3a5552643d5f04ab9a85ad8e0b3e337ebb1363907a17f09"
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
