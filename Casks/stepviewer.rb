cask "stepviewer" do
  arch arm: "arm64", intel: "x86_64"

  version "1.2.0"
  sha256 arm:   "6b9b74516818a10d658344232dc1b2eeb89ae2efb8e8617a1399d990bf903a43",
         intel: "e246b053f51a34bfe47d24514f7b29f1d6c5c411e800ee9ec7f1ca8c699ce8e7"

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