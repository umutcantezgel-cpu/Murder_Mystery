import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../party/rechner_datei.dart' show dateiOeffnen;
import 'spielordner.dart';

/// Das Fehlerprotokoll am Rechner: Meldungen und Fehler des laufenden Spiels in einer Textdatei.
///
/// Es verlässt den Rechner nie von selbst. Klappt etwas nicht, zeigt der Knopf in den Einstellungen
/// den Ordner, und wer Hilfe sucht, kann die Datei schicken.
class Protokoll {
  Protokoll._(this._datei);

  static Protokoll? _laufend;

  /// Stand und Nummer des Baus, gesetzt in `.github/workflows/desktop.yml`.
  static const fassung = String.fromEnvironment('FASSUNG', defaultValue: 'Entwicklung');

  /// Mehr schreibt ein Lauf nicht, damit eine Schleife voller Fehler die Platte nicht füllt.
  static const _hoechstens = 4000;

  final File _datei;
  int _zeilen = 0;
  String? _letzte;

  /// Beginnt eine neue Datei; die des vorigen Laufs bleibt als `protokoll-vorher.txt` liegen.
  static void starten() {
    final ordner = spielordner();
    if (ordner == null || _laufend != null) return;
    final p = _laufend = beginnen(ordner);
    if (p == null) return;
    final ausgabe = debugPrint;
    debugPrint = (text, {wrapWidth}) {
      ausgabe(text, wrapWidth: wrapWidth);
      if (text != null) p.schreibe(text);
    };
    // FlutterError.presentError schreibt im fertigen Spiel nur eine Zeile; hier soll der ganze Weg stehen.
    final vorher = FlutterError.onError;
    FlutterError.onError = (fehler) {
      p.schreibe('FEHLER ${fehler.exceptionAsString()} (${fehler.context ?? 'ohne Angabe'})\n${fehler.stack ?? ''}');
      vorher?.call(fehler);
    };
    PlatformDispatcher.instance.onError = (fehler, weg) {
      p.schreibe('FEHLER $fehler\n$weg');
      return false;
    };
  }

  /// Zeigt den Ordner mit den beiden Dateien.
  static Future<void> zeigen() async {
    final p = _laufend;
    if (p != null) await dateiOeffnen(p._datei.parent.path);
  }

  @visibleForTesting
  static Protokoll? beginnen(Directory ordner) {
    try {
      ordner.createSync(recursive: true);
      final datei = File('${ordner.path}${Platform.pathSeparator}protokoll.txt');
      if (datei.existsSync()) datei.renameSync('${ordner.path}${Platform.pathSeparator}protokoll-vorher.txt');
      datei.writeAsStringSync('Mordakte $fassung, ${Platform.operatingSystemVersion}, ${DateTime.now().toIso8601String()}\n');
      return Protokoll._(datei);
    } catch (_) {
      return null;
    }
  }

  /// Hängt [text] mit Uhrzeit an. Dieselbe Meldung hintereinander steht nur einmal da.
  void schreibe(String text) {
    if (text == _letzte || _zeilen >= _hoechstens) return;
    _letzte = text;
    _zeilen += '\n'.allMatches(text).length + 1;
    final zeit = DateTime.now().toIso8601String().substring(11, 19);
    try {
      _datei.writeAsStringSync('$zeit ${text.trimRight()}\n', mode: FileMode.append, flush: true);
    } catch (_) {
      _zeilen = _hoechstens;
    }
  }
}
