cask "varlatch-menubar" do
  version "0.6.0"
  sha256 "478d59d76b4bfc9829a31bb18a7beff629ed58f2601757781dd0ca6475528ac0"

  url "https://github.com/varlatch/macos-menubar/releases/download/v#{version}/Varlatch-#{version}.dmg",
      verified: "github.com/varlatch/macos-menubar/"
  name "Varlatch"
  desc "Varlatch sessions in the menu bar"
  homepage "https://varlatch.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on formula: "varlatch/tap/varlatch"
  depends_on macos: :ventura

  app "Varlatch.app"

  uninstall quit: "com.varlatch.menubar"

  zap trash: [
    "~/Library/Application Support/com.varlatch.menubar",
    "~/Library/Preferences/com.varlatch.menubar.plist",
  ]

  caveats <<~EOS
    Coming from the varlatch-menubar formula (0.5.0 or older)? Open Varlatch
    from Applications once. It replaces the old copy, with your settings, and
    removes its link in ~/Applications. Then remove the formula:
      brew uninstall --formula varlatch-menubar
  EOS
end
