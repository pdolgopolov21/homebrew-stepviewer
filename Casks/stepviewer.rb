cask "stepviewer" do
  arch arm: "arm64", intel: "x86_64"

  version "1.3.0"
  sha256 arm:   "2e97c31b8d5703e22844772e2c8401735b9972bc4d4215f2a5d861c2d2e3b50e",
         intel: "8d892eb48ff8f058149d5950117701c597d1eff58993c5feb4aec725ab7f88c8"

  url "https://github.com/pdolgopolov21/StepViewer/releases/download/v#{version}/StepViewer-v#{version}-#{arch}.dmg"
  name "StepViewer"
  desc "Native macOS 3D CAD, mesh, G-code, DXF, and Gerber viewer with Quick Look"
  homepage "https://github.com/pdolgopolov21/StepViewer"

  depends_on macos: ">= :big_sur"

  app "StepViewer.app"
  binary "#{appdir}/StepViewer.app/Contents/MacOS/StepViewer", target: "stepviewer"

  postflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/StepViewer.app"]

      run "/bin/sh", args: ["-c", "find '{{appdir}}/StepViewer.app' -name '*.dylib' -exec /usr/bin/codesign --force --sign - --timestamp=none {} \\;"]

      run "/usr/bin/codesign", args: [
        "--force", "--sign", "-",
        "--timestamp=none",
        "{{appdir}}/StepViewer.app/Contents/PlugIns/StepViewerQuickLook.appex"
      ]

      run "/usr/bin/codesign", args: [
        "--force", "--sign", "-",
        "--timestamp=none",
        "{{appdir}}/StepViewer.app"
      ]

      run "/usr/bin/pluginkit", args: ["-a", "{{appdir}}/StepViewer.app/Contents/PlugIns/StepViewerQuickLook.appex"], must_succeed: false
      run "/usr/bin/pluginkit", args: ["-e", "use", "-i", "pavel.dolgopolov.StepViewer.StepViewerQuickLook"], must_succeed: false
      run "/usr/bin/qlmanage", args: ["-r"], must_succeed: false
      run "/usr/bin/qlmanage", args: ["-r", "cache"], must_succeed: false
      run "/usr/bin/killall", args: ["-9", "quicklookd", "com.apple.quicklook.ThumbnailsAgent", "pkd"], must_succeed: false
    end
  end

  uninstall quit: "pavel.dolgopolov.StepViewer"

  zap trash: [
    "~/Library/Preferences/pavel.dolgopolov.StepViewer.plist",
    "~/Library/Saved Application State/pavel.dolgopolov.StepViewer.savedState",
  ]
end