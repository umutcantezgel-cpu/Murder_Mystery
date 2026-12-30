import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

/// Ein Glas voller Kleinkram: Wie viel ist drin?
class Glas {
  Glas(this.saat) {
    final w = RngRandom(Rng(saat));
    inhalt = Glasinhalt.values[w.nextInt(Glasinhalt.values.length)];
    zahl = 38 + w.nextInt(73);
  }
  final int saat;
  late final Glasinhalt inhalt;
  late final int zahl;

  /// So lange steht das Glas auf dem Tisch, und so weit reicht der Schieber.
  static const sekunden = 5, hoechstens = 150;
}

enum Glasinhalt { knoepfe, murmeln, muttern, bonbons }

/// Ein Zeiger, der im Dunkeln weiterläuft.
class Umlauf {
  Umlauf(int saat) : sekunden = 7 + RngRandom(Rng(saat)).nextInt(17) / 4;

  /// So lange braucht der Zeiger einmal herum.
  final double sekunden;

  /// Dieser Anteil ist zu sehen, dann geht das Licht aus.
  static const sichtbar = 0.3;
}

enum Fenstergast { dieb, katze, oma, geist }

/// Ein dunkles Haus mit neun Fenstern. Hinter manchen geht kurz das Licht an.
class Tatort {
  Tatort(int saat) {
    final w = RngRandom(Rng(saat)), wer = [for (var i = 0; i < diebe; i++) Fenstergast.dieb, for (var i = 0; i < andere; i++) Fenstergast.values[1 + i % 3]]..shuffle(w);
    var zuletzt = -1;
    for (final g in wer) {
      final f = (zuletzt + 1 + w.nextInt(fenster - 1)) % fenster;
      auftritte.add((fenster: f, wer: g, pause: 500 + w.nextInt(900)));
      zuletzt = f;
    }
  }
  static const fenster = 9, diebe = 5, andere = 5;

  /// So lange bleibt ein Fenster hell, und so viel kostet jedes falsche.
  static const hell = 1500, strafe = 1000;

  /// Nacheinander: hinter welchem Fenster, wer, und wie viele Millisekunden es vorher dunkel bleibt.
  final List<({int fenster, Fenstergast wer, int pause})> auftritte = [];
}

/// Acht winzige Aufgaben hintereinander. Zuerst zählt, wie viele danebengehen, dann die Zeit.
abstract final class Klingelsturm {
  static const klingeln = 8;

  /// So viele Sekunden kostet eine Aufgabe, die danebengeht.
  static const verpasst = 6.0;

  static int packe(int patzer, double sekunden) => patzer * 1000 + math.min(999, (sekunden * 10).round());
  static int patzer(int antwort) => antwort ~/ 1000;
  static int zehntel(int antwort) => antwort % 1000;
  static bool gueltig(int antwort) => antwort >= 0 && patzer(antwort) <= klingeln;
}

/// Wie viele besser waren, je Person. Kleinere Werte sind besser.
Map<String, int> _rang(Map<String, int> werte) => {for (final MapEntry(:key, :value) in werte.entries) key: werte.values.where((v) => v < value).length};

/// Punkte fürs Näherkommen: drei, zwei, einer, und einer obendrauf, wer es genau trifft.
Map<String, int> naechste(Map<String, int> abstand, {bool genauZaehlt = false}) => {
  for (final MapEntry(key: wer, value: rang) in _rang(abstand).entries)
    wer: math.max(0, (abstand.length == 2 && rang == 1 ? 1 : 3 - rang)) + (genauZaehlt && abstand[wer] == 0 ? 1 : 0),
};

/// „Wer von uns?“: Zwei Punkte, wer mit den meisten einer Meinung war. Einer für die Person, die alle meinen.
({Map<String, int> punkte, Set<int> gewaehlt}) einig(Map<String, int> stimmen, String Function(int platz) kennung) {
  final zahl = <int, int>{};
  for (final p in stimmen.values) {
    zahl[p] = (zahl[p] ?? 0) + 1;
  }
  final meiste = zahl.values.fold(0, math.max);
  final gewaehlt = {for (final e in zahl.entries) if (meiste > 1 && e.value == meiste) e.key};
  final punkte = {for (final e in stimmen.entries) e.key: gewaehlt.contains(e.value) ? 2 : 0};
  for (final p in gewaehlt) {
    punkte[kennung(p)] = (punkte[kennung(p)] ?? 0) + 1;
  }
  return (punkte: punkte, gewaehlt: gewaehlt);
}

/// Was eine große Nummer für den Abend zählt: fünf, drei, zwei, und wer dabei war, bekommt immer einen.
Map<String, int> platzpunkte(Map<String, int> imSpiel) => {
  for (final MapEntry(key: wer, value: rang) in _rang({for (final e in imSpiel.entries) e.key: -e.value}).entries) wer: const [5, 3, 2].elementAtOrNull(rang) ?? 1,
};

/// Ein Tisch voller Requisiten. Der Vorhang geht zu, und danach fehlt eine.
class Requisitentisch {
  Requisitentisch(int saat, {int stufe = 2}) {
    final w = RngRandom(Rng(saat)), alle = [for (var i = 0; i < sachen.length; i++) i]..shuffle(w);
    for (var r = 0; r < runden; r++) {
      final n = 5 + stufe.clamp(1, 3) + 2 * r;
      // Nichts kommt an einem Abend zweimal auf den Tisch.
      final da = alle.sublist(0, n), fremd = alle[n];
      alle.removeRange(0, n + 1);
      final plaetze = [for (var i = 0; i < felder; i++) i]..shuffle(w), nachher = [for (var i = 0; i < felder; i++) i]..shuffle(w);
      // Zwei stehen noch da, eine war nie dabei.
      auftritte.add((da: da, vorher: plaetze.take(n).toList(), nachher: nachher.take(n).toList(), wahl: [da[0], da[1], da[2], fremd]..shuffle(w)));
    }
  }
  static const runden = 3, felder = 12;

  /// So lange ist der Tisch zu sehen, und so viel kostet jeder falsche Griff, in Millisekunden.
  static int schau(int sachen) => 1800 + 450 * sachen;
  static const strafe = 3000, hoechstens = 99000;

  /// Je Runde die Sachen (die erste fehlt nachher), ihre Felder vorher und nachher und was zur Wahl steht.
  final List<({List<int> da, List<int> vorher, List<int> nachher, List<int> wahl})> auftritte = [];

  /// Alles, was im Theater so herumsteht, unter dem Namen, den die Fundstücke haben.
  static const sachen = [
    'pokal', 'krone', 'maske', 'akkordeon', 'strohhut', 'melone', 'flamingo', 'koffer', 'telefon', 'uhr', 'brille', 'lupe', 'giesskanne', 'rose', 'apfel', 'zitrone', 'osterei', 'papierlaterne', 'glocke', 'schachfigur', //
    'zinnsoldat', 'teetasse', 'torte', 'schluessel', 'brautstrauss', 'schildkroete', 'muschel', 'gartenzwerg', 'stiefel', 'socken', 'peruecke', 'bart', 'mikrofon', 'garnrolle', 'filmkamera', 'spieluhr', 'schreibmaschine', //
    'papierkranich', 'moehre', 'kokosnuss', 'honigglas', 'zahnrad', 'schere', 'eimer',
  ];
}
