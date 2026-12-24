import AVFoundation
import CoreMotion
import Flutter
import StoreKit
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
      case "spruenge":
        // Das Menü am App-Symbol (lib/geraet/schnellstart.dart); die Wahl nimmt SceneDelegate.swift entgegen.
        UIApplication.shared.shortcutItems = (call.arguments as? [[String: String]] ?? []).compactMap(eintrag)
      case "bewertung":
        // Das Fenster von Apple für eine Bewertung (lib/geraet/bewertung.dart). Ob es erscheint, entscheidet iOS.
        Task { @MainActor in
          let szenen = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
          guard let szene = szenen.first(where: { $0.activationState == .foregroundActive }) else { return }
          if #available(iOS 18.0, *) {
            AppStore.requestReview(in: szene)
          } else {
            SKStoreReviewController.requestReview(in: szene)
          }
        }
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
    FlutterEventChannel(name: "mordakte/neigung", binaryMessenger: engineBridge.applicationRegistrar.messenger())
      .setStreamHandler(Neigungssensor())
  }
}

private func eintrag(_ angaben: [String: String]) -> UIApplicationShortcutItem? {
  guard let titel = angaben["titel"], let adresse = angaben["adresse"] else { return nil }
  let bilder = ["weiter": "play.fill", "geschichte": "book.fill", "tag": "calendar", "mitspielen": "person.2.fill"]
  return UIApplicationShortcutItem(
    type: adresse,
    localizedTitle: titel,
    localizedSubtitle: angaben["dazu"],
    icon: UIApplicationShortcutIcon(systemImageName: bilder[angaben["id"] ?? ""] ?? "magnifyingglass")
  )
}

/// Wie das Gerät gehalten wird (lib/geraet/neigung.dart): Schwerkraft in g, bezogen auf den Bildschirm, wie er gerade
/// steht. Vorzeichen wie bei Android: flach auf dem Tisch ist z = 1. Der Sensor läuft nur, solange die App zuhört.
private final class Neigungssensor: NSObject, FlutterStreamHandler {
  private let bewegung = CMMotionManager()

  func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
    guard bewegung.isDeviceMotionAvailable else {
      return FlutterError(code: "neigung", message: "Kein Lagesensor", details: nil)
    }
    bewegung.deviceMotionUpdateInterval = 0.02
    bewegung.startDeviceMotionUpdates(to: .main) { lage, _ in
      guard let g = lage?.gravity else { return }
      let szene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
      switch szene?.interfaceOrientation {
      case .landscapeRight: eventSink([g.y, -g.x, -g.z])
      case .landscapeLeft: eventSink([-g.y, g.x, -g.z])
      case .portraitUpsideDown: eventSink([g.x, g.y, -g.z])
      default: eventSink([-g.x, -g.y, -g.z])
      }
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    bewegung.stopDeviceMotionUpdates()
    return nil
  }
}
