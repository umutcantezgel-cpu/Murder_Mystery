import 'dart:math' as math;

import 'aufgabe.dart' show Art;
import 'nacht.dart';
import 'vorrat.dart' show Nachtplan, Nachtvorrat;

/// Eine Nacht mit Oma, die mittendrin liegen blieb: Es geht vor derselben Tür weiter.
typedef Angefangen = ({Nachtplan plan, int station, int weckt, int hilfen});

/// Was von „Einbruch rückwärts“ bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.rueckwaerts`).
class Nachtstand {
  Nachtstand(this._j, [this._sichern]);
  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  int _zahl(String was) => (_j[was] as num?)?.toInt() ?? 0;
  Map<String, Object?> _karte(String was) => switch (_j[was]) { final Map m => m.cast(), _ => const {} };

  int sterneFuer(int nr) => switch (_j['sterne']) { final List l => (l.elementAtOrNull(nr) as num?)?.toInt() ?? 0, _ => 0 };
  int get sterneSumme => [for (var i = 0; i < Nachtvorrat.naechte; i++) sterneFuer(i)].fold(0, (a, b) => a + b);
  int get geschafft => [for (var i = 0; i < Nachtvorrat.naechte; i++) if (sterneFuer(i) > 0) i].length;

  /// Die Nacht, bei der die Geschichte steht. Wer bei anderen schon weiter war, darf dort auch allein hinein.
  int get naechste => [for (var i = 0; i < Nachtvorrat.naechte; i++) i].where((i) => sterneFuer(i) == 0).firstOrNull ?? Nachtvorrat.naechte;
  bool offen(int nr) => sterneFuer(nr) > 0 || nr <= naechste;
  bool get ende => geschafft == Nachtvorrat.naechte;

  int? tag(String tag) => (_karte('tage')[tag] as num?)?.toInt();
  int get tage => _karte('tage').length;

  int get gespielt => _zahl('gespielt');

  /// Nächte mit einem Menschen am anderen Ende.
  int get zuZweit => _zahl('zuzweit');

  /// Nächte, in denen niemand aufwachte.
  int get stille => _zahl('stille');

  /// Auf welchen alten Fotos man den Mann schon entdeckt hat.
  bool gefunden(int nr) => _zahl('maenner') & 1 << nr != 0;
  int get maenner => [for (var i = 0; i < Nachtvorrat.naechte; i++) if (gefunden(i)) i].length;

  bool geuebt(Art art) => _karte('arten').containsKey(art.name);
  int get arten => _karte('arten').length;

  Angefangen? get angefangen => switch (_j['mitten']) {
    [final String kennung, final num saat, final List stationen, final num station, final num weckt, final num hilfen] when Nachtvorrat.gueltig(stationen) && station < stationen.length => (
      plan: (kennung: kennung, saat: saat.toInt(), stationen: stationen.cast<int>()),
      station: station.toInt(),
      weckt: weckt.toInt(),
      hilfen: hilfen.toInt(),
    ),
    _ => null,
  };

  int get sterne => sterneSumme + tage + arten + maenner ~/ 2 + math.min<int>(10, zuZweit) + (ende ? 5 : 0);

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu}..removeWhere((_, v) => v == null));

  void finde(int nr) => gefunden(nr) ? null : _setze({'maenner': _zahl('maenner') | 1 << nr});

  /// Vor jeder Tür. Eine Übung merkt sich niemand.
  void merkeTuer(Nachttisch t) {
    if (Nachtvorrat.istUebung(t.plan.kennung)) return;
    _setze({
      'mitten': t.station == 0 ? null : [t.plan.kennung, t.plan.saat, t.plan.stationen, t.station, t.weckt, t.hilfen],
    });
  }

  void vergissTuer() => _j.containsKey('mitten') ? _setze({'mitten': null}) : null;

  void merke(Nachttisch t) {
    final k = t.plan.kennung, nr = Nachtvorrat.nrAus(k), uebung = Nachtvorrat.istUebung(k), s = t.sterne;
    _setze({
      if (t.allein) 'mitten': null,
      if (!uebung) 'gespielt': gespielt + 1,
      if (!uebung && !t.allein) 'zuzweit': zuZweit + 1,
      if (!uebung && t.weckt == 0) 'stille': stille + 1,
      if (nr != null) 'sterne': [for (var i = 0; i < Nachtvorrat.naechte; i++) i == nr ? math.max(sterneFuer(i), s) : sterneFuer(i)],
      if (Nachtvorrat.tagAus(k) != null) 'tage': _mitTag(k.substring(1), s),
      'arten': {..._karte('arten'), for (final c in t.plan.stationen) Art.values[c ~/ 10].name: 1},
    });
  }

  /// Mehr als ein Jahr muss niemand mit sich herumtragen.
  Map<String, Object?> _mitTag(String t, int sterne) {
    final tage = {..._karte('tage')};
    tage[t] = math.max(tag(t) ?? 0, sterne);
    final alle = tage.keys.toList()..sort();
    return {for (final k in alle.skip(math.max(0, alle.length - 400))) k: tage[k]};
  }
}
