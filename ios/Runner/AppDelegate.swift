import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    registerBackupExclusion()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Keeps data the app can download or rebuild again (recitation audio,
  /// hadith collections, smart search, the bundled Quran's copy) out of
  /// iCloud backup, as App Store Review Guideline 2.23 requires. Bookmarks
  /// and settings are still backed up.
  private func registerBackupExclusion() {
    guard let registrar = self.registrar(forPlugin: "BackupExclusion") else { return }
    let channel = FlutterMethodChannel(
      name: "quran_app/backup", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "exclude",
        let args = call.arguments as? [String: Any],
        let path = args["path"] as? String
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      var url = URL(fileURLWithPath: path)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      do {
        try url.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "exclude", message: error.localizedDescription, details: nil))
      }
    }
  }
}
