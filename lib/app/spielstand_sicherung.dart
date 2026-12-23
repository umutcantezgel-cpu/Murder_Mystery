import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'spielordner.dart';

/// Sicherung des Spielstands am Rechner (Windows, Linux).
///
/// `shared_preferences` schreibt dort bei jeder Änderung die ganze Datei neu.
/// Stürzt der Rechner dabei ab oder geht der Akku aus, bleibt eine leere oder
/// halbe Datei zurück, und Profil, Karten und laufender Abend wären weg. Darum
/// liegt neben der Datei immer die letzte lesbare Fassung. macOS speichert über
/// das System und braucht das nicht.
abstract final class SpielstandSicherung {
  static const _name = 'shared_preferences';
  static Timer? _uhr;

  /// Vor dem ersten Zugriff auf den Speicher aufrufen: holt die Sicherung
  /// zurück, wenn die Datei unlesbar ist, und erneuert sie danach laufend.
  static void starten() {
    final ordner = Platform.isMacOS ? null : spielordner();
    if (ordner == null) return;
    abgleichen(ordner);
    _uhr ??= Timer.periodic(const Duration(minutes: 2), (_) => abgleichen(ordner, holen: false));
  }

  /// Ist die Datei in [ordner] lesbar, wird sie zur neuen Sicherung. Ist sie es
  /// nicht, kommt mit [holen] die Sicherung an ihre Stelle; die kaputte Datei
  /// bleibt als `….defekt.json` liegen.
  @visibleForTesting
  static void abgleichen(Directory ordner, {bool holen = true}) {
    try {
      final pfad = '${ordner.path}${Platform.pathSeparator}$_name';
      final datei = File('$pfad.json'), sicher = File('$pfad.sicher.json');
      if (!datei.existsSync()) return;
      final inhalt = _lesbar(datei);
      if (inhalt != null) {
        if (sicher.existsSync() && _lesbar(sicher) == inhalt) return;
        // Erst daneben schreiben, dann umbenennen: So ist die Sicherung nie selbst halb.
        File('$pfad.neu.json')
          ..writeAsStringSync(inhalt, flush: true)
          ..renameSync(sicher.path);
        return;
      }
      if (!holen) return;
      final stand = sicher.existsSync() ? _lesbar(sicher) : null;
      if (stand == null && datei.lengthSync() == 0) return;
      datei.renameSync('$pfad.defekt.json');
      if (stand != null) datei.writeAsStringSync(stand, flush: true);
      debugPrint('SPIELSTAND ${stand == null ? 'unlesbar, neu begonnen' : 'aus der Sicherung geholt'}');
    } catch (e) {
      debugPrint('SPIELSTAND sicherung fehler $e');
    }
  }

  static String? _lesbar(File datei) {
    try {
      final text = datei.readAsStringSync();
      return jsonDecode(text) is Map ? text : null;
    } catch (_) {
      return null;
    }
  }
}
