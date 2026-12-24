import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../puppenhaus/tage.dart';

/// Eine frische Aufgabe: Aus den drei Angaben baut die Werkstatt überall dieselbe.
typedef Aufgabe = ({String art, int stufe, int saat});

/// Die Runde des Tages: fünf Aufgaben, für alle dieselben, aus jeder Gruppe eine.
abstract final class Tagesrunde {
  static const gruppen = [
    ['nahaufnahme', 'abdruck', 'brief', 'schraffur'],
    ['gitter', 'zuordnen', 'reihe', 'tischordnung'],
    ['klavier', 'klopfen', 'dietrich', 'tresor', 'schritte', 'blindekuh', 'blinken', 'magnet', 'gebote', 'stille'],
    ['lampen', 'rohrpost', 'sterne', 'locken'],
    ['schloss', 'auswahl', 'scheibe'],
  ];

  /// Montags leicht, sonntags schwer. Zur Mitte hin wird es leichter, die letzte ist die härteste.
  static const _grund = [1, 2, 2, 3, 3, 4, 4], _dazu = [0, 0, -1, 0, 1];

  static int _tage(DateTime tag) => DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026, 1, 5)).inDays;

  static List<Aufgabe> vom(DateTime tag) {
    final n = _tage(tag);
    return [
      for (final (i, gruppe) in gruppen.indexed)
        (
          // Jede Art kommt einmal dran, bevor sich eine wiederholt.
          art: ([...gruppe]..mischeMit(Rng(Rng.hashString('runde.$i.${n ~/ gruppe.length}'))))[n % gruppe.length],
          stufe: (_grund[n % 7] + _dazu[i]).clamp(1, 5),
          saat: tag.year * 10000 + tag.month * 100 + tag.day,
        ),
    ];
  }

  /// Wie viele Tage bis heute ohne Lücke fertig sind. Der heutige darf noch fehlen.
  static int serie(bool Function(String tag) fertig) {
    final h = Nachtkalender.heute;
    String tag(int davor) => Nachtkalender.schreibe(DateTime(h.year, h.month, h.day - davor));
    var n = 0;
    for (var i = fertig(tag(0)) ? 0 : 1; fertig(tag(i)); i++) {
      n++;
    }
    return n;
  }
}

/// Eine Aufgabe als Wort für Adressen: `lampen-3-8f2a`.
abstract final class Aufgabencode {
  static String schreibe(Aufgabe a) => '${a.art}-${a.stufe}-${a.saat.toRadixString(36)}';

  /// `null`, wenn es die Art nicht gibt oder etwas fehlt.
  static Aufgabe? lies(String text, List<String> arten) {
    final t = text.split('-');
    if (t.length != 3 || !arten.contains(t[0])) return null;
    final stufe = int.tryParse(t[1]), saat = int.tryParse(t[2], radix: 36);
    return stufe == null || saat == null || stufe < 1 || stufe > 5 || saat < 0 || saat > 0xFFFFFFFF ? null : (art: t[0], stufe: stufe, saat: saat);
  }
}

extension on List<String> {
  void mischeMit(Rng r) => r.shuffle(this);
}
