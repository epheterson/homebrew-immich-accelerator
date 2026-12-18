cask "immich-accelerator-menubar" do
  version "1.20.0"
  sha256 "9a066d7f6c0d1c20b8f2e5a336d4280724f32e82899a651bf9b79e9a023b1b08"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.20.0/immich-accelerator-menubar-1.20.0.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
