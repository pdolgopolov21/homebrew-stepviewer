cask "stepviewer" do
  version "1.2.0"
  sha256 "6b9b74516818a10d658344232dc1b2eeb89ae2efb8e8617a1399d990bf903a43"

  url "https://github.com/pdolgopolov21/StepViewer/releases/download/v1.2.0/StepViewer-v1.2.0-arm64.dmg"
  name "StepViewer"
  desc "Native macOS 3D CAD, mesh, G-code, DXF, and Gerber viewer with Quick Look"
  homepage "https://github.com/pdolgopolov21/StepViewer"

  depends_on macos: ">= :big_sur"
  depends_on arch: :arm64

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
