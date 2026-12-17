cask "immich-accelerator-menubar" do
  version "1.19.3"
  sha256 "03eab0e586308717e99686e4ba752ae52f1702efb62b5b5f0af68657fe398338"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.19.3/immich-accelerator-menubar-1.19.3.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
