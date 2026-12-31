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
      url "https://github.com/varlatch/varlatch/releases/download/v0.73.0/varlatch-0.73.0-darwin-arm64"
      sha256 "de0b31172d2508e0319aecfcd65686b898ce5ee038884064100cdeb27b38e760"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.73.0/varlatch-0.73.0-darwin-amd64"
      sha256 "1d75e05f4c17ff6d8e6832601366bff8866cd60b75b6c2d2ebef0a0007f094a0"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.73.0/varlatch-0.73.0-linux-arm64"
      sha256 "717ab1bb8b824370ac0a6ae59a1e3ef91387f76ba3201f10eb9bf08d56c747bc"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.73.0/varlatch-0.73.0-linux-amd64"
      sha256 "850b231ff3eb312455e1684ac0b28b1ee03ff8f6381a46c1d85bee1726012add"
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
