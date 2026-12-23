import AVFoundation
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
    // wach: Solange ein Abend offen ist, bleibt der Bildschirm an (lib/geraet/wach_bleiben.dart).
    // lagerplatz: Ordner für nachgeladene Stimmen (lib/geraet/lagerplatz_io.dart). Sie lassen sich neu laden und
    // gehören darum nicht in die iCloud-Sicherung.
    // laut: Beim Vorlesen am Tisch klingt es auch, wenn das iPhone auf stumm steht; sonst gilt der Stummschalter.
    let geraet = FlutterMethodChannel(
      name: "mordakte/geraet",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    geraet.setMethodCallHandler { call, result in
      let an = call.arguments as? Bool ?? false
      switch call.method {
      case "wach":
        UIApplication.shared.isIdleTimerDisabled = an
      case "laut":
        try? AVAudioSession.sharedInstance().setCategory(an ? .playback : .soloAmbient)
      case "lagerplatz":
        do {
          var ordner = try FileManager.default
            .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("stimmen", isDirectory: true)
          try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
          var angaben = URLResourceValues()
          angaben.isExcludedFromBackup = true
          try ordner.setResourceValues(angaben)
          return result(ordner.path)
        } catch {
          return result(FlutterError(code: "lagerplatz", message: error.localizedDescription, details: nil))
        }
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
  }
}
