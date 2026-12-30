import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'wach_stub.dart' if (dart.library.js_interop) 'wach_web.dart';

/// Hält den Bildschirm von Handy und Tablet an, in der App und im Browser, solange ein Abend offen ist.
/// Am Tisch wird vorgelesen und geredet; geht das Gerät dabei schlafen, muss
/// jemand es entsperren, und beim Gastgeber reißt die Verbindung ab.
///
/// Rührt [ruhe] lang niemand den Bildschirm an, darf das Gerät wieder schlafen,
/// damit ein vergessener Abend nicht den Akku leert. Die nächste Berührung oder
/// Taste schaltet es wieder an. Gegenstellen: `MainActivity.kt`, `AppDelegate.swift`.
class Wachhalter {
  Wachhalter._();

  static final instanz = Wachhalter._();
  static const kanal = MethodChannel('mordakte/geraet');
  static const ruhe = Duration(minutes: 30);

  int _offen = 0;
  Duration _ruhe = ruhe;
  bool _wach = false;
  Timer? _schlaf;

  static bool get _geraet => kIsWeb || (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// [hoechstens]: so lange darf auf dieser Seite niemand tippen, bevor das Gerät
  /// schlafen darf. Sind mehrere Seiten offen, gilt die längste Zeit.
  void an({Duration hoechstens = ruhe}) {
    if (!_geraet) return;
    if (_offen == 0 || hoechstens > _ruhe) _ruhe = hoechstens;
    if (_offen++ == 0) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_beruehrt);
      HardwareKeyboard.instance.addHandler(_gedrueckt);
    }
    wecken();
  }

  void aus() {
    if (_offen == 0 || --_offen > 0) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_beruehrt);
    HardwareKeyboard.instance.removeHandler(_gedrueckt);
    _schlaf?.cancel();
    _schlaf = null;
    _setzen(false);
  }

  void _beruehrt(PointerEvent e) {
    if (e is PointerDownEvent) wecken();
  }

  bool _gedrueckt(KeyEvent e) {
    if (e is KeyDownEvent) wecken();
    return false;
  }

  /// Es tut sich etwas: Die Ruhezeit beginnt von vorn.
  void wecken() {
    if (_offen == 0) return;
    _schlaf?.cancel();
    _schlaf = Timer(_ruhe, () => _setzen(false));
    _setzen(true);
  }

  void _setzen(bool wach) {
    if (kIsWeb) return wachImBrowser(wach);
    if (_wach == wach) return;
    _wach = wach;
    unawaited(kanal.invokeMethod<void>('wach', wach).catchError((Object e) => debugPrint('GERAET wach fehler $e')));
  }
}

/// Für den Zustand einer Seite, auf der ein Abend läuft.
mixin WachBleiben<T extends StatefulWidget> on State<T> {
  /// Ruhezeit dieser Seite. Eine Seite, neben der lange auf Papier gespielt wird,
  /// nimmt eine längere.
  Duration get wachRuhe => Wachhalter.ruhe;

  @override
  void initState() {
    super.initState();
    Wachhalter.instanz.an(hoechstens: wachRuhe);
  }

  @override
  void dispose() {
    Wachhalter.instanz.aus();
    super.dispose();
  }
}
