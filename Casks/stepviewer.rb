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

  postflight do
    app_path   = "#{appdir}/StepViewer.app"
    appex_path = "#{app_path}/Contents/PlugIns/StepViewerQuickLook.appex"

    # 1. Снимаем карантин Gatekeeper
    system_command "/usr/bin/xattr",
                   args: ["-cr", app_path],
                   sudo: false

    require "tempfile"
    ql_ent = Tempfile.new(["StepViewerQuickLook", ".entitlements"])
    ql_ent.write(<<~XML)
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
      <plist version="1.0">
      <dict>
        <key>com.apple.security.app-sandbox</key>
        <true/>
      </dict>
      </plist>
    XML
    ql_ent.close

    app_ent = Tempfile.new(["StepViewer", ".entitlements"])
    app_ent.write(<<~XML)
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
      <plist version="1.0">
      <dict/>
      </plist>
    XML
    app_ent.close

    begin
      # 2. Сначала подписываем все dylib внутри приложения и расширения
      Dir.glob("#{app_path}/**/*.dylib").each do |dylib|
        system_command "/usr/bin/codesign",
                       args: ["--force", "--sign", "-", "--timestamp=none", dylib],
                       sudo: false
      end

      # 3. Затем подписываем расширение Quick Look с sandbox entitlements
      system_command "/usr/bin/codesign",
                     args: [
                       "--force",
                       "--sign", "-",
                       "--entitlements", ql_ent.path,
                       "--timestamp=none",
                       appex_path,
                     ],
                     sudo: false

      # 4. В самом конце переподписываем главный бандл приложения, чтобы deep-подпись оставалась валидной
      system_command "/usr/bin/codesign",
                     args: [
                       "--force",
                       "--sign", "-",
                       "--entitlements", app_ent.path,
                       "--timestamp=none",
                       app_path,
                     ],
                     sudo: false
    ensure
      ql_ent.unlink
      app_ent.unlink
    end

    # 5. Регистрируем расширение в pkd и сбрасываем кэш Quick Look
    system_command "/usr/bin/pluginkit",
                   args: ["-a", appex_path],
                   sudo: false,
                   must_succeed: false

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
