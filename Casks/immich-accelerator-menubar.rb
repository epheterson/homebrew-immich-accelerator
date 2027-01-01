cask "immich-accelerator-menubar" do
  version "1.21.2"
  sha256 "c0cce18ba469fd3df9a93a7ec467cfe50e58c5cd03ee3e46546b8f96f3c6af0b"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.21.2/immich-accelerator-menubar-1.21.2.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sequoia

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
