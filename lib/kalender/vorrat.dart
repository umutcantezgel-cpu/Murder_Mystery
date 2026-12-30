import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../l10n/sprache.dart';

/// Was auf der Vorderseite unter dem Wochentag steht, an besonderen Tagen mit deren Namen.
typedef Tagesspruch = ({String? name, String text});

int _nummer(DateTime tag) => DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026)).inDays;

/// Ostersonntag nach der Regel von Meeus.
DateTime ostern(int jahr) {
  final a = jahr % 19, b = jahr ~/ 100, c = jahr % 100;
  final h = (19 * a + b - b ~/ 4 - (b - (b + 8) ~/ 25 + 1) ~/ 3 + 15) % 30;
  final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451, n = h + l - 7 * m + 114;
  return DateTime.utc(jahr, n ~/ 31, n % 31 + 1);
}

bool _faellt(String wann, DateTime tag) {
  String zwei(int n) => '$n'.padLeft(2, '0');
  bool letzterSonntag(int monat) => tag.month == monat && tag.weekday == DateTime.sunday && tag.day > 24;
  if (wann.startsWith('ostern')) return _nummer(tag) == _nummer(ostern(tag.year)) + (int.tryParse(wann.substring(6)) ?? 0);
  return switch (wann) {
    'sommerzeit' => letzterSonntag(3),
    'winterzeit' => letzterSonntag(10),
    _ => wann == '${zwei(tag.month)}-${zwei(tag.day)}',
  };
}

/// Diese Zahlen stehen rot im Kalender: Sonntage und Feiertage.
bool roterTag(DateTime tag) => tag.weekday == DateTime.sunday || const ['01-01', 'ostern-2', 'ostern+1', '05-01', 'ostern+39', 'ostern+50', '12-25', '12-26'].any((w) => _faellt(w, tag));

/// Eine Rückseite: Bruno Kolbs Fundstück und drei Leute, die so etwas vermissen.
class Kalenderfund {
  const Kalenderfund({required this.nr, required this.bild, required this.titel, required this.text, required this.leute, required this.richtig, required this.warum});

  final int nr;

  /// Name aus `fundstuecke`.
  final String bild;
  final String titel, text, warum;

  /// Kennung aus der Altstadt und was die Person dazu sagt.
  final List<({String wer, String text})> leute;

  /// Stelle in [leute].
  final int richtig;
}

/// Alles, was auf den Blättern steht (`content/kalender/blaetter.json`, geschrieben in `tool/kalender/`).
class Kalenderblaetter {
  Kalenderblaetter(Map<String, dynamic> j, String sprache) {
    final s = sprache == 'de' ? 'de' : 'en';
    String t(Object? o) => (o! as Map)[s] as String;
    sprueche = [for (final x in j['sprueche'] as List) t(x)];
    _tage = [for (final x in (j['tage'] as List).cast<Map<String, dynamic>>()) (wann: x['wann'] as String, name: t(x['name']), text: t(x['spruch']))];
    funde = [
      for (final (i, f) in (j['funde'] as List).cast<Map<String, dynamic>>().indexed)
        () {
          // Im Drehbuch steht die richtige Person oft vorn; auf dem Blatt soll die Stelle nichts verraten.
          final reihe = [0, 1, 2]..shuffle(math.Random(i * 31 + 5));
          final leute = (f['leute'] as List).cast<Map<String, dynamic>>();
          return Kalenderfund(
            nr: i,
            bild: f['bild'] as String,
            titel: t(f['titel']),
            text: t(f['text']),
            warum: t(f['warum']),
            leute: [for (final n in reihe) (wer: leute[n]['wer'] as String, text: t(leute[n]))],
            richtig: reihe.indexOf(f['richtig'] as int),
          );
        }(),
    ];
  }

  late final List<Kalenderfund> funde;
  late final List<String> sprueche;

  late final List<({String wann, String name, String text})> _tage;

  /// Der Spruch auf der Vorderseite, für alle derselbe. An besonderen Tagen steht ihr Name darüber.
  Tagesspruch spruch(DateTime tag) {
    for (final t in _tage) {
      if (_faellt(t.wann, tag)) return (name: t.name, text: t.text);
    }
    return (name: null, text: sprueche[_nummer(tag) % sprueche.length]);
  }

  static final Map<String, Kalenderblaetter> _gelesen = {};
  static Kalenderblaetter? get da => _gelesen[sprache.value];

  static Future<Kalenderblaetter> laden([AssetBundle? bundle]) async {
    final s = sprache.value;
    return _gelesen[s] ??= Kalenderblaetter(jsonDecode(await (bundle ?? rootBundle).loadString('content/kalender/blaetter.json')) as Map<String, dynamic>, s);
  }
}
