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
    // Solange ein Abend offen ist, bleibt der Bildschirm an (lib/geraet/wach_bleiben.dart).
    let geraet = FlutterMethodChannel(
      name: "mordakte/geraet",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    geraet.setMethodCallHandler { call, result in
      guard call.method == "wach" else { return result(FlutterMethodNotImplemented) }
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
    }
  }
}
