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
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.4/varlatch-0.76.4-darwin-arm64"
      sha256 "5e508ec8e76fcce53791a44959b671fe8890dd4bfaca5dfad0e1522fbba8d75e"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.4/varlatch-0.76.4-darwin-amd64"
      sha256 "24f299abfdbca7f06c6530525d1a69dd525c2cc5dde340639c55a39e60bbbc90"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.4/varlatch-0.76.4-linux-arm64"
      sha256 "17139b68e30b8f3aec94b54bbffafb4b30d352fff7e05fc9e01876eb826a05da"
    end
    on_intel do
      url "https://github.com/varlatch/varlatch/releases/download/v0.76.4/varlatch-0.76.4-linux-amd64"
      sha256 "2b11644f74e34f40356de543d35322b210ee89728f753bdd416ef1fad97a859f"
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
