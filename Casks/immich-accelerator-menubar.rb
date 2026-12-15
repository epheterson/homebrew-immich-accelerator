cask "immich-accelerator-menubar" do
  version "1.19.2"
  sha256 "27a3858e8a6680a0f3db9bc16dc09ef44393f020a6ead89febb5230642eec274"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.19.2/immich-accelerator-menubar-1.19.2.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
