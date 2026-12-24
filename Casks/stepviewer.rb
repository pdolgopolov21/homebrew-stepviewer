cask "stepviewer" do
  arch arm: "arm64", intel: "x86_64"

  version "1.2.0"
  sha256 arm:   "e07e71f05ff594bb2e0e16be7573f314f6f947093cbf47791f5dd31930e69c50",
         intel: "8e6a7854856d6f5cd2246ae299321d6e26ee871a43e8e3ab30ea7fd3a7663e61"

  url "https://github.com/pdolgopolov21/StepViewer/releases/download/v#{version}/StepViewer-v#{version}-#{arch}.dmg"
  name "StepViewer"
  desc "Native macOS 3D CAD, mesh, G-code, DXF, and Gerber viewer with Quick Look"
  homepage "https://github.com/pdolgopolov21/StepViewer"

  depends_on macos: ">= :big_sur"

  app "StepViewer.app"
  binary "#{appdir}/StepViewer.app/Contents/MacOS/StepViewer", target: "stepviewer"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-cr", "#{appdir}/StepViewer.app"],
                   sudo: false
  end

  zap trash: [
    "~/Library/Preferences/pavel.dolgopolov.StepViewer.plist",
    "~/Library/Saved Application State/pavel.dolgopolov.StepViewer.savedState",
  ]
end