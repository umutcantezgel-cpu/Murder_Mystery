import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'schwerkraft_stub.dart' if (dart.library.js_interop) 'schwerkraft_web.dart';

/// Wohin „oben“ zeigt, in g und bezogen auf den Bildschirm, wie er gerade steht: x nach rechts, y zur Oberkante, z aus dem
/// Glas heraus. Flach auf dem Tisch ist das (0, 0, 1), aufrecht (0, 1, 0), mit dem Glas nach unten (0, 0, −1).
typedef Oben = ({double x, double y, double z});

/// Der Lagesensor. Läuft nur, solange jemand zuhört, und versorgt beliebig viele zugleich.
///
/// Auf Android und iPhone über `MainActivity.kt` und `AppDelegate.swift`, im Browser über `deviceorientation`. Am PC und in
/// Tests kommt nichts an; ein Gerät ohne Sensor meldet einen Fehler.
abstract final class Schwerkraft {
  /// Nur für Tests: ersetzt den Sensor.
  @visibleForTesting
  static Stream<Oben>? statt;

  static bool get _app => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Stream<Oben> get strom => statt ?? (kIsWeb ? _browser.stream : (_app ? _geraet.stream : const Stream.empty()));

  /// Fragt um Erlaubnis, wo das nötig ist (Safari auf dem iPhone). Muss direkt aus einem Tipp heraus aufgerufen werden.
  static Future<void> erlauben() => kIsWeb && statt == null ? schwerkraftErlauben() : Future.value();

  static final StreamController<Oben> _browser = _imBrowser();
  static StreamController<Oben> _imBrowser() {
    late final StreamController<Oben> c;
    return c = StreamController<Oben>.broadcast(onListen: () => schwerkraftAn((x, y, z) => c.add((x: x, y: y, z: z))), onCancel: schwerkraftAus);
  }

  static const _technik = MethodChannel('mordakte/neigung');
  static final StreamController<Oben> _geraet = StreamController<Oben>.broadcast(
    onListen: () {
      ServicesBinding.instance.defaultBinaryMessenger.setMessageHandler(_technik.name, (nachricht) async {
        if (nachricht == null) return null;
        try {
          if (_technik.codec.decodeEnvelope(nachricht) case [final num x, final num y, final num z]) _geraet.add((x: x.toDouble(), y: y.toDouble(), z: z.toDouble()));
        } on PlatformException catch (e) {
          _geraet.addError(e);
        }
        return null;
      });
      unawaited(_rufe('listen'));
    },
    onCancel: () {
      ServicesBinding.instance.defaultBinaryMessenger.setMessageHandler(_technik.name, null);
      unawaited(_rufe('cancel'));
    },
  );

  /// Wie ein [EventChannel]; fehlt die Gegenstelle (Tests), bleibt es still, statt dass Flutter einen Fehler meldet.
  static Future<void> _rufe(String was) async {
    try {
      await _technik.invokeMethod<void>(was);
    } on MissingPluginException {
      // Kein Sensor auf dieser Plattform.
    } on PlatformException catch (e) {
      _geraet.addError(e);
    }
  }
}
