cask "varlatch-menubar" do
  version "0.6.1"
  sha256 "a9d29ae186ad93a962c98c22f770f12eea7fd2bd8691577964e6c985071df4ee"

  url "https://github.com/varlatch/macos-menubar/releases/download/v#{version}/Varlatch-#{version}.dmg"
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
