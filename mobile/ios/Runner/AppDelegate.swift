import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "dev.monarchprotocol/progress",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      do {
        let manager = FileManager.default
        var folder = try manager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("MonarchLocal", isDirectory: true)
        try manager.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try folder.setResourceValues(values)
        let file = folder.appendingPathComponent("progress.json")
        switch call.method {
        case "load":
          if manager.fileExists(atPath: file.path) {
            result(try String(contentsOf: file, encoding: .utf8))
          } else { result(nil) }
        case "save":
          guard let value = call.arguments as? String else {
            result(FlutterError(code: "invalid_save", message: "Invalid save", details: nil)); return
          }
          try value.write(to: file, atomically: true, encoding: .utf8)
          result(nil)
        case "clear":
          if manager.fileExists(atPath: file.path) { try manager.removeItem(at: file) }
          result(nil)
        default: result(FlutterMethodNotImplemented)
        }
      } catch {
        result(FlutterError(code: "progress_io", message: "Local progress storage failed", details: nil))
      }
    }
  }
}
