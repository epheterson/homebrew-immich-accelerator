cask "immich-accelerator-menubar" do
  version "1.18.4"
  sha256 "3f46e0680620e276c41a2b3498a239877a8362610a3c55c76e0aeab3dfb00cc8"

  url "https://github.com/epheterson/immich-apple-silicon/releases/download/v1.18.4/immich-accelerator-menubar-1.18.4.zip"
  name "Immich Accelerator Menu Bar"
  desc "Menu-bar status and controls for Immich Accelerator"
  homepage "https://github.com/epheterson/immich-apple-silicon"

  depends_on macos: :sonoma

  app "Immich Accelerator.app", target: "#{Dir.home}/Applications/Immich Accelerator.app"
end
