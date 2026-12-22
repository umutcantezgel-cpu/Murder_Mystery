import Cocoa
import FlutterMacOS

/// Das Fenster der App: Vollbild und Beenden über den Kanal „mordakte/fenster“.
class MainFlutterWindow: NSWindow {
  private var fensterKanal: FlutterMethodChannel?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    self.title = "Mordakte"
    self.minSize = NSSize(width: 480, height: 640)
    self.backgroundColor = NSColor(red: 0x0D / 255.0, green: 0x0C / 255.0, blue: 0x11 / 255.0, alpha: 1)
    self.collectionBehavior.insert(.fullScreenPrimary)
    let platz = NSScreen.main?.visibleFrame.size ?? NSSize(width: 1440, height: 900)
    self.setContentSize(NSSize(width: min(1440, platz.width), height: min(900, platz.height - 28)))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    let kanal = FlutterMethodChannel(
      name: "mordakte/fenster", binaryMessenger: flutterViewController.engine.binaryMessenger)
    kanal.setMethodCallHandler { [weak self] aufruf, antwort in
      guard let self = self else { return antwort(nil) }
      let ist = self.styleMask.contains(.fullScreen)
      switch aufruf.method {
      case "vollbild":
        let soll = aufruf.arguments as? Bool ?? !ist
        if soll != ist { self.toggleFullScreen(nil) }
        antwort(soll)
      case "istVollbild":
        antwort(ist)
      case "beenden":
        antwort(nil)
        NSApp.terminate(nil)
      default:
        antwort(FlutterMethodNotImplemented)
      }
    }
    fensterKanal = kanal

    super.awakeFromNib()
  }
}
