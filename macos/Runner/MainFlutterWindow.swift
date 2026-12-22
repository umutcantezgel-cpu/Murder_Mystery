import Cocoa
import FlutterMacOS
import GameController

/// Das Fenster der App: Vollbild und Beenden über den Kanal „mordakte/fenster“.
class MainFlutterWindow: NSWindow {
  private var fensterKanal: FlutterMethodChannel?
  private var padMelder: [NSObjectProtocol] = []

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
    horcheAufController()

    super.awakeFromNib()
  }

  /// Controller: Jede Änderung geht als „pad“ an lib/app/steuergeraet.dart.
  private func horcheAufController() {
    let zentrale = NotificationCenter.default
    padMelder.append(
      zentrale.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] meldung in
        self?.verbinde(meldung.object as? GCController)
      })
    padMelder.append(
      zentrale.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { [weak self] _ in
        self?.fensterKanal?.invokeMethod("pad", arguments: [0, 0, 0, 0, 0, 0])
      })
    GCController.controllers().forEach(verbinde)
  }

  private func verbinde(_ geraet: GCController?) {
    guard let pad = geraet?.extendedGamepad else { return }
    pad.valueChangedHandler = { [weak self] pad, _ in
      let tasten: [Bool] = [
        pad.dpad.up.isPressed, pad.dpad.down.isPressed, pad.dpad.left.isPressed, pad.dpad.right.isPressed,
        pad.buttonA.isPressed, pad.buttonB.isPressed, pad.buttonX.isPressed, pad.buttonY.isPressed,
        pad.leftShoulder.isPressed, pad.rightShoulder.isPressed,
        pad.buttonMenu.isPressed, pad.buttonOptions?.isPressed ?? false,
      ]
      let maske = tasten.enumerated().reduce(0) { $1.element ? $0 | (1 << $1.offset) : $0 }
      let stick = { (wert: Float) in Int(wert * 32767) }
      self?.fensterKanal?.invokeMethod(
        "pad",
        arguments: [
          1, maske, stick(pad.leftThumbstick.xAxis.value), -stick(pad.leftThumbstick.yAxis.value),
          stick(pad.rightThumbstick.xAxis.value), -stick(pad.rightThumbstick.yAxis.value),
        ])
    }
  }
}
