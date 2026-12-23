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
      default:
        return result(FlutterMethodNotImplemented)
      }
      result(nil)
    }
  }
}
