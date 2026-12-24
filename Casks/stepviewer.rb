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
    app_path   = "#{appdir}/StepViewer.app"
    appex_path = "#{app_path}/Contents/PlugIns/StepViewerQuickLook.appex"

    # 1. Снимаем карантин Gatekeeper
    system_command "/usr/bin/xattr",
                   args: ["-cr", app_path],
                   sudo: false

    # 2. Создаем временный файл entitlements для Quick Look sandbox
    require "tempfile"
    entitlements = Tempfile.new(["StepViewerQuickLook", ".entitlements"])
    entitlements.write(<<~XML)
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
      <plist version="1.0">
      <dict>
        <key>com.apple.security.app-sandbox</key>
        <true/>
      </dict>
      </plist>
    XML
    entitlements.close

    begin
      # 3. Переподписываем все dylib внутри расширения
      Dir.glob("#{appex_path}/**/*.dylib").each do |dylib|
        system_command "/usr/bin/codesign",
                       args: ["--force", "--sign", "-", "--timestamp=none", dylib],
                       sudo: false
      end

      # 4. Переподписываем само расширение с нужными entitlements
      system_command "/usr/bin/codesign",
                     args: [
                       "--force",
                       "--sign", "-",
                       "--entitlements", entitlements.path,
                       "--timestamp=none",
                       appex_path,
                     ],
                     sudo: false
    ensure
      entitlements.unlink
    end

    # 5. Регистрируем расширение и сбрасываем кэш Quick Look
    system_command "/usr/bin/pluginkit",
                   args: ["-e", "use", "-i", "pavel.dolgopolov.StepViewer.StepViewerQuickLook"],
                   sudo: false,
                   must_succeed: false

    system_command "/usr/bin/qlmanage",
                   args: ["-r"],
                   sudo: false,
                   must_succeed: false

    system_command "/usr/bin/qlmanage",
                   args: ["-r", "cache"],
                   sudo: false,
                   must_succeed: false

    system_command "/usr/bin/killall",
                   args: ["-9", "quicklookd", "com.apple.quicklook.ThumbnailsAgent", "pkd"],
                   sudo: false,
                   must_succeed: false
  end

  uninstall quit: "pavel.dolgopolov.StepViewer"

  zap trash: [
    "~/Library/Preferences/pavel.dolgopolov.StepViewer.plist",
    "~/Library/Saved Application State/pavel.dolgopolov.StepViewer.savedState",
  ]
end
