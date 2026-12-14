cask "immich-accelerator-menubar" do
  version "1.19.1"
  sha256 "4f8f604235b5ff3a56eb79fb282b8864c9e0ab8d3791d51d089586294bef5d89"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.19.1/immich-accelerator-menubar-1.19.1.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
