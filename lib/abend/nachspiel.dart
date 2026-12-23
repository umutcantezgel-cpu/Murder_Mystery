import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show FallCode, Rng;

import '../l10n/sprache.dart';
import '../meta/meta_store.dart';

/// Was nach einem gelösten Abend geschah: ein Blatt je möglichem Täter (Brief, Zeitungsmeldung,
/// Postkarte …). Es liegt versiegelt in der Akte, bis die Anklage diese Person einmal richtig trifft.
class Nachspiel {
  const Nachspiel({required this.pfad, required this.art, required this.datum, required this.titel, required this.zeilen, required this.satz});

  /// Täter-Pfad, zugleich die Kennung der Figur.
  final String pfad;

  /// Papier des Blatts: `brief`, `zeitung`, `postkarte`, `aushang` …
  final String art;

  /// Kopfzeile: Absender oder Blatt und Datum.
  final String datum;
  final String titel;

  /// Die Absätze.
  final List<String> zeilen;

  /// Schlusszeile (Gruß, Nachsatz).
  final String satz;

  static Nachspiel _aus(Map<String, Object?> j) => Nachspiel(
        pfad: j['pfad'] as String,
        art: j['art'] as String,
        datum: j['datum'] as String,
        titel: j['titel'] as String,
        zeilen: (j['zeilen'] as List).cast<String>(),
        satz: j['satz'] as String,
      );

  /// Alle Nachspiele einer Akte aus `content/party/zusatz/<akte>/nachspiel.json`, je Täter-Pfad;
  /// ohne Datei (oder bei Fehlern) keine.
  static Future<Map<String, Nachspiel>> laden(String akte, [AssetBundle? bundle]) async {
    try {
      final text = await inhalte(bundle ?? rootBundle).loadString('content/party/zusatz/$akte/nachspiel.json');
      final liste = (jsonDecode(text) as Map)['wahrheiten'] as List;
      return {for (final n in liste.map((e) => _aus((e as Map).cast<String, Object?>()))) n.pfad: n};
    } catch (_) {
      return const {};
    }
  }
}

/// Ein zufälliger Fall-Code für einen neuen Abend, der Täter bevorzugt, die dieses Gerät noch nicht
/// hatte: ungesehene am stärksten, dann solche, die entwischt sind. Auch gelöste kommen vor, damit
/// niemand den letzten Täter durch Abzählen findet.
String neuerFallCode(AkteStand stand, List<String> pfade, {math.Random? zufall}) {
  final z = zufall ?? math.Random();
  FallCode code() => FallCode.zufall(Rng(z.nextInt(1 << 30)));
  if (pfade.length < 2 || stand.gesehen.isEmpty) return code().code;
  int gewicht(String p) => stand.wahrheiten.contains(p) ? 1 : (stand.gesehen.contains(p) ? 2 : 4);
  var los = z.nextInt(pfade.fold(0, (s, p) => s + gewicht(p)));
  final ziel = pfade.firstWhere((p) => (los -= gewicht(p)) < 0);
  while (true) {
    final c = code();
    if (c.pfad(pfade) == ziel) return c.code;
  }
}
