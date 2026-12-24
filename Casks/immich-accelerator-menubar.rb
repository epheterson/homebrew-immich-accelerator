cask "immich-accelerator-menubar" do
  version "1.21.0"
  sha256 "0d1b4f62d81dd4e41933cdd77701b3bd6ea5f80cd95e0c8392d51e521c9df63d"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.21.0/immich-accelerator-menubar-1.21.0.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sequoia

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
