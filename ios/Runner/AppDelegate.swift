import AVFoundation
import CoreMotion
import Flutter
import StoreKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Wer auf die Meldung der Zeitung tippt, landet in der Zeitung. War die App zu, übernimmt das SceneDelegate.swift.
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if let adresse = response.adresse, UIApplication.shared.applicationState != .background {
      UIApplication.shared.open(adresse)
    }
    completionHandler()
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
      case "zeitung":
        // Die Schlagzeilen der nächsten Tage (lib/zeitung/bote.dart).
        Zeitungsbote.bringe(call.arguments as? String ?? "")
      case "zeitung_erlaubnis":
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { erlaubt, _ in
          DispatchQueue.main.async { result(erlaubt) }
        }
        return
      case "sprache":
        // Was in den Einstellungen des iPhones nur für dieses Spiel als Sprache gewählt ist (lib/app/sprachwahl.dart).
        let eigene = Bundle.main.bundleIdentifier.flatMap { UserDefaults.standard.persistentDomain(forName: $0) }
        let wahl = (eigene?["AppleLanguages"] as? [String])?.first
        return result(wahl.map { String($0.prefix { $0 != "-" && $0 != "_" }) })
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

/// Klopft zur gewünschten Stunde mit der Schlagzeile an. Die Meldungen liegen für zwei Wochen beim System bereit; jede
/// neue Lieferung ersetzt die alte. Ohne Erlaubnis zeigt iOS nichts an.
private enum Zeitungsbote {
  private struct Stapel: Decodable {
    struct Ausgabe: Decodable {
      let tag: String
      let titel: String
      let dazu: String
      let zeit: Double?
    }

    let klopft: Bool
    let kopf: String
    let adresse: String
    let ausgaben: [Ausgabe]
  }

  static func bringe(_ text: String) {
    let zentrale = UNUserNotificationCenter.current()
    // Die App plant keine anderen Meldungen.
    zentrale.removeAllPendingNotificationRequests()
    guard let stapel = try? JSONDecoder().decode(Stapel.self, from: Data(text.utf8)), stapel.klopft else { return }
    for ausgabe in stapel.ausgaben {
      guard let zeit = ausgabe.zeit.map({ Date(timeIntervalSince1970: $0 / 1000) }), zeit > Date() else { continue }
      let meldung = UNMutableNotificationContent()
      meldung.title = stapel.kopf
      meldung.body = ausgabe.titel + "\n" + ausgabe.dazu
      meldung.sound = .default
      meldung.userInfo = ["adresse": stapel.adresse]
      let wann = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: zeit)
      zentrale.add(
        UNNotificationRequest(
          identifier: "zeitung." + ausgabe.tag,
          content: meldung,
          trigger: UNCalendarNotificationTrigger(dateMatching: wann, repeats: false)
        )
      )
    }
  }
}

extension UNNotificationResponse {
  /// Wohin eine Meldung führt.
  var adresse: URL? {
    (notification.request.content.userInfo["adresse"] as? String).flatMap { URL(string: $0) }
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
