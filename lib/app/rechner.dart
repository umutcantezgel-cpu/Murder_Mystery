import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geraet/fernseher.dart';
import '../stil/eingabe.dart';
import '../stil/schriften.dart';
import 'steuergeraet.dart';
import 'vollbild_stub.dart' if (dart.library.js_interop) 'vollbild_web.dart';

/// Die App als Programm am Rechner (Windows, Linux, macOS, Steam Deck):
/// Vollbild, Größe der Oberfläche, weniger Bewegung, Beenden.
///
/// Das Fenster steuert ein eigener, kleiner Kanal in den drei Startprogrammen
/// (`windows/runner/flutter_window.cpp`, `linux/runner/my_application.cc`,
/// `macos/Runner/MainFlutterWindow.swift`); ein Zusatzpaket braucht es nicht (A-042).
class Rechner {
  Rechner._();

  static final Rechner instanz = Rechner._();

  static const _kanal = MethodChannel('mordakte/fenster');
  static const _schluesselVollbild = 'mordakte.rechner.vollbild';
  static const _schluesselGroesse = 'mordakte.rechner.groesse';
  static const _schluesselRuhig = 'mordakte.rechner.ruhig';
  static const _schluesselKlar = 'mordakte.anzeige.klare_schrift';

  /// Stufen für „Größe der Oberfläche“.
  static const groessen = [0.85, 1.0, 1.15, 1.3];

  /// Läuft die App als Programm am Rechner? In Widget-Tests nie (dort gilt Android).
  static bool get aktiv => !kIsWeb && Eingabe.tastatur;

  /// Im Browser, und der kann Vollbild. Es gilt bis zum Verlassen und wird nicht gemerkt: Von selbst dürfte eine Seite es
  /// nicht einschalten.
  static final bool imBrowser = kIsWeb && vollbildMoeglich;
  static bool get kannVollbild => aktiv || imBrowser;

  /// Große Fenster vergrößern die Oberfläche: am Rechner, im Browser und am Fernseher. Handy und
  /// Tablet behalten die Größe des Systems.
  static bool get skaliert => aktiv || kIsWeb || Fernseher.ist;

  final ValueNotifier<bool> vollbild = ValueNotifier(false);
  final ValueNotifier<double> groesse = ValueNotifier(1);

  /// „Weniger Bewegung“: gilt wie die gleichnamige Einstellung des Systems, auch wenn diese aus ist.
  final ValueNotifier<bool> ruhig = ValueNotifier(false);

  /// Einmal beim Start: stellt Vollbild und Größe der letzten Sitzung wieder her.
  /// Beim ersten Start am Rechner beginnt das Spiel im Vollbild.
  Future<void> starten() async {
    try {
      MKlareSchrift.setze((await SharedPreferences.getInstance()).getBool(_schluesselKlar) ?? false);
    } catch (e) {
      debugPrint('ANZEIGE start fehler $e');
    }
    if (!skaliert) return;
    if (imBrowser) vollbildBeobachten((an) => vollbild.value = an);
    if (aktiv) {
      _kanal.setMethodCallHandler((aufruf) async {
        if (aufruf.method == 'pad') Steuergeraet.instanz.empfange((aufruf.arguments as List).cast<int>());
      });
    }
    try {
      final p = await SharedPreferences.getInstance();
      final g = p.getDouble(_schluesselGroesse);
      if (g != null && groessen.contains(g)) groesse.value = g;
      ruhig.value = p.getBool(_schluesselRuhig) ?? false;
      if (aktiv && (p.getBool(_schluesselVollbild) ?? true)) {
        await _fensterBereit();
        await setzeVollbild(true, merken: false);
      }
    } catch (e) {
      debugPrint('RECHNER start fehler $e');
    }
  }

  /// Dart läuft schon, bevor das Fenster seinen Kanal angemeldet hat. Gewartet
  /// wird kurz, damit das Fenster gleich im Vollbild erscheint.
  Future<void> _fensterBereit() async {
    for (var i = 0; i < 40; i++) {
      try {
        await _kanal.invokeMethod<bool>('istVollbild');
        return;
      } on MissingPluginException {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    }
  }

  Future<void> setzeVollbild(bool wert, {bool merken = true}) async {
    if (imBrowser) {
      try {
        await vollbildImBrowser(wert);
      } catch (e) {
        debugPrint('RECHNER vollbild fehler $e');
      }
      vollbild.value = vollbildAn;
      return;
    }
    if (!aktiv) return;
    try {
      vollbild.value = await _kanal.invokeMethod<bool>('vollbild', wert) ?? wert;
      if (merken) await (await SharedPreferences.getInstance()).setBool(_schluesselVollbild, vollbild.value);
    } catch (e) {
      debugPrint('RECHNER vollbild fehler $e');
    }
  }

  /// Wechselt nach dem wirklichen Zustand: Vollbild lässt sich auch über das System verlassen.
  Future<void> vollbildUmschalten() async {
    if (imBrowser) return setzeVollbild(!vollbildAn);
    if (!aktiv) return;
    var ist = vollbild.value;
    try {
      ist = await _kanal.invokeMethod<bool>('istVollbild') ?? ist;
    } catch (_) {}
    await setzeVollbild(!ist);
  }

  Future<void> setzeGroesse(double wert) async {
    groesse.value = wert;
    try {
      await (await SharedPreferences.getInstance()).setDouble(_schluesselGroesse, wert);
    } catch (_) {}
  }

  Future<void> setzeRuhig(bool wert) async {
    ruhig.value = wert;
    try {
      await (await SharedPreferences.getInstance()).setBool(_schluesselRuhig, wert);
    } catch (_) {}
  }

  /// „Klare Schrift“ gilt auf allen Geräten, auch am Handy.
  Future<void> setzeKlareSchrift(bool wert) async {
    MKlareSchrift.setze(wert);
    try {
      await (await SharedPreferences.getInstance()).setBool(_schluesselKlar, wert);
    } catch (_) {}
  }

  Future<void> beenden() async {
    if (!aktiv) return;
    try {
      await _kanal.invokeMethod<void>('beenden');
    } catch (e) {
      debugPrint('RECHNER beenden fehler $e');
    }
  }
}
