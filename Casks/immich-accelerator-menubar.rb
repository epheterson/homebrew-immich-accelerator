cask "immich-accelerator-menubar" do
  version "1.20.1"
  sha256 "c4f89e0f6c8caf9a96dfd8b38a93c72e6bc69e13a7bc42c3195a463319c02b52"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.20.1/immich-accelerator-menubar-1.20.1.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
