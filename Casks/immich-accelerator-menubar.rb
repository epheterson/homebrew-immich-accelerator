cask "immich-accelerator-menubar" do
  version "1.19.0"
  sha256 "a5283c1c0b5ccb337453dc13e1fd8fedc774a21e3eff0c617168dc7140decd77"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.19.0/immich-accelerator-menubar-1.19.0.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
