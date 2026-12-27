cask "immich-accelerator-menubar" do
  version "1.21.1"
  sha256 "994615ef30fb865378c781c175ba6a9991ad5d286e8439ab02a3564060ebe172"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.21.1/immich-accelerator-menubar-1.21.1.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sequoia

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
