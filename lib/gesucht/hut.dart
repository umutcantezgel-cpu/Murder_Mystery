import 'dart:math' as math;

import 'spiel.dart';
import 'vorrat.dart';

/// Ein Zettel im Hut. [eigen]: selbst geschrieben, nicht aus dem Vorrat gezogen.
typedef Zettel = ({String text, bool eigen});

/// Was eine Runde mit dem Hut ergeben hat, bevor jemand nachgesehen hat: alle Zettel in der Reihenfolge, in der sie
/// hochkamen, die übrigen Sekunden und wie lange jeder Zettel oben war.
typedef Hutbericht = ({List<Treffer> treffer, double rest, Map<int, double> dauer});

/// „Der Hut“: Alle schreiben Zettel, und dieselben Zettel kommen Runde für Runde wieder dran. Erst wird erzählt, dann gibt
/// es nur ein Wort, dann gar keins mehr. Wer in der ersten Runde aufgepasst hat, ist später im Vorteil.
class Hutspiel {
  Hutspiel({required this.zettel, required this.banden, required this.sekunden, this.zugabe = false, math.Random? zufall})
    : _z = zufall ?? math.Random(),
      punkte = [for (final _ in banden) List.filled(zugabe ? 4 : 3, 0)] {
    _fuelle();
  }

  static const mindestens = 8, genug = 20, hoechstens = 80, jeKopf = 3, laenge = 40;

  /// Bleibt so viel Zeit übrig, wenn der Hut leer ist, fängt dieselbe Bande die nächste Runde damit an.
  static const restlohnt = 8.0;

  final List<Zettel> zettel;

  /// Nummern in `Bande.alle`.
  final List<int> banden;
  final int sekunden;
  final bool zugabe;
  final math.Random _z;

  List<Fachart> get arten => [Fachart.erklaeren, Fachart.einwort, Fachart.vormachen, if (zugabe) Fachart.geraeusche];

  /// Punkte je Bande und Runde.
  final List<List<int>> punkte;

  /// Diese Zettel sind noch im Hut, in der Reihenfolge, in der sie hochkommen.
  List<int> drin = [];
  int runde = 0, amZug = 0, zuege = 0;

  /// Sekunden aus der vorigen Runde, die dieselbe Bande noch hat.
  double? rest;

  /// Wie oft ein Zettel zurück in den Hut flog und wie lange er insgesamt oben war.
  final Map<int, int> zurueck = {};
  final Map<int, double> dauer = {};
  ({int nr, double sekunden})? flink;

  bool get vorbei => runde >= arten.length;
  Fachart get art => arten[math.min(runde, arten.length - 1)];
  int get zeit => rest?.ceil() ?? sekunden;

  /// Der Hut hat sich gerade neu gefüllt.
  bool get frisch => drin.length == zettel.length;

  void _fuelle() => drin = [for (var i = 0; i < zettel.length; i++) i]..shuffle(_z);

  /// Jeder Zettel einmal, erraten oder nicht. Wer ihn erst zurückwirft und dann doch errät, hat ihn.
  static Map<int, bool> einmal(List<Treffer> treffer) {
    final aus = <int, bool>{};
    for (final t in treffer) {
      aus[t.nr] = (aus[t.nr] ?? false) || t.richtig;
    }
    return aus;
  }

  /// [ergebnis] ist, was am Tisch gilt; es darf vom [bericht] abweichen.
  void trageEin(Hutbericht bericht, Map<int, bool> ergebnis) {
    zuege++;
    for (final t in bericht.treffer) {
      if (!t.richtig && ergebnis[t.nr] != true) zurueck[t.nr] = (zurueck[t.nr] ?? 0) + 1;
    }
    for (final MapEntry(key: nr, value: s) in bericht.dauer.entries) {
      dauer[nr] = (dauer[nr] ?? 0) + s;
      if (ergebnis[nr] == true && s > 0 && (flink == null || s < flink!.sekunden)) flink = (nr: nr, sekunden: s);
    }
    final weg = {for (final MapEntry(:key, :value) in ergebnis.entries) if (value) key};
    punkte[amZug][runde] += weg.length;
    drin = [...drin.where((i) => !weg.contains(i))]..shuffle(_z);
    if (drin.isEmpty) {
      runde++;
      if (vorbei) return;
      _fuelle();
      if (bericht.rest >= restlohnt) {
        rest = bericht.rest;
        return;
      }
    }
    rest = null;
    amZug = (amZug + 1) % banden.length;
  }

  int summe(int bande) => punkte[bande].fold(0, (a, b) => a + b);
  List<int> get summen => [for (var i = 0; i < banden.length; i++) summe(i)];
  List<int> get rang => [for (var i = 0; i < banden.length; i++) i]..sort((a, b) => summe(b) != summe(a) ? summe(b) - summe(a) : a - b);
  List<int> get sieger => [for (final i in rang) if (summe(i) == summe(rang.first)) i];

  /// Die Runde, in der diese Bande die meisten Zettel geholt hat.
  Fachart besteArt(int bande) {
    final p = punkte[bande];
    return arten[[for (var i = 0; i < p.length; i++) i].reduce((a, b) => p[b] > p[a] ? b : a)];
  }

  /// Der Zettel, an dem am längsten geknabbert wurde.
  int? get hartnaeckig => dauer.isEmpty ? null : dauer.entries.reduce((a, b) => b.value > a.value ? b : a).key;

  /// Der Zettel, der am öftesten zurückflog, wenn es mehr als einmal war.
  int? get wanderer {
    if (zurueck.isEmpty) return null;
    final e = zurueck.entries.reduce((a, b) => b.value > a.value ? b : a);
    return e.value < 2 ? null : e.key;
  }

  Map<String, Object?> toJson() => {
    'zettel': [for (final z in zettel) [z.text, z.eigen ? 1 : 0]],
    'banden': banden,
    'sekunden': sekunden,
    'zugabe': zugabe,
    'punkte': punkte,
    'drin': drin,
    'runde': runde,
    'amZug': amZug,
    'zuege': zuege,
    if (rest != null) 'rest': rest,
    'zurueck': {for (final e in zurueck.entries) '${e.key}': e.value},
    'dauer': {for (final e in dauer.entries) '${e.key}': (e.value * 10).round() / 10},
    if (flink case final f?) 'flink': [f.nr, f.sekunden],
  };

  /// `null`, wenn mit [j] nichts anzufangen ist.
  static Hutspiel? aus(Object? j, [math.Random? zufall]) {
    try {
      final m = (j! as Map).cast<String, Object?>(), zettel = zettelAus(m['zettel']);
      final s = Hutspiel(zettel: zettel, banden: (m['banden']! as List).cast<int>(), sekunden: m['sekunden']! as int, zugabe: m['zugabe'] == true, zufall: zufall);
      final p = [for (final z in m['punkte']! as List) (z as List).cast<int>()];
      if (zettel.length < 2 || s.banden.isEmpty || p.length != s.banden.length || p.any((z) => z.length != s.arten.length)) return null;
      for (final (i, z) in p.indexed) {
        s.punkte[i].setAll(0, z);
      }
      s
        ..drin = [for (final i in m['drin']! as List) if (i is int && i >= 0 && i < zettel.length) i]
        ..runde = m['runde']! as int
        ..amZug = (m['amZug']! as int) % s.banden.length
        ..zuege = m['zuege']! as int
        ..rest = (m['rest'] as num?)?.toDouble();
      s.zurueck.addAll({for (final MapEntry(:key, :value) in (m['zurueck']! as Map).entries) int.parse(key as String): value as int});
      s.dauer.addAll({for (final MapEntry(:key, :value) in (m['dauer']! as Map).entries) int.parse(key as String): (value as num).toDouble()});
      if (m['flink'] case [final int nr, final num sek]) s.flink = (nr: nr, sekunden: sek.toDouble());
      return s.vorbei || s.drin.isEmpty ? null : s;
    } catch (_) {
      return null;
    }
  }

  static List<Zettel> zettelAus(Object? j) => [
    if (j is List)
      for (final z in j)
        if (z case [final String text, final Object? eigen]) (text: text, eigen: eigen == 1),
  ];

  /// Zwei Zettel sind gleich, wenn nur Großschreibung, Satzzeichen oder ein Artikel anders sind.
  static String schluessel(String text) => text.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), '').replaceFirst(RegExp(r'^\s*(der|die|das|ein|eine|the|an|a)\s+'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
}
