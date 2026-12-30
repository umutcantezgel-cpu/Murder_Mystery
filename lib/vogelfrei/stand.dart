import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../puppenhaus/tage.dart' show Nachtkalender;
import 'flucht.dart';
import 'vorrat.dart';

enum Partieart { abend, tag, frei }

/// Eine Partie für eine Person: welches Brett, welche Seite, und wie gut das Programm die andere spielt.
class Partie {
  const Partie({required this.art, required this.saat, required this.plan, required this.elster, required this.schlau, this.abend = 0, this.tag});
  final Partieart art;
  final int saat, schlau, abend;
  final Fluchtplan plan;
  final bool elster;
  final String? tag;

  static Partie fuerAbend(Abend a) => Partie(art: Partieart.abend, saat: 4100 + a.nr * 37, plan: a.plan, elster: a.elster, schlau: a.schlau, abend: a.nr);

  /// Das Brett des Tages: für alle dasselbe, abwechselnd auf beiden Seiten und zum Wochenende hin schwerer.
  static Partie fuerTag(DateTime tag) {
    final t = Nachtkalender.schreibe(tag), saat = Rng.hashString('vogelfrei $t') & 0x3FFFFFFF, w = math.Random(saat);
    final gerade = DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(2026)).inDays.isEven;
    final schlau = const [1, 1, 2, 2, 2, 3, 3][tag.weekday - 1], zahl = const [3, 3, 3, 4, 3, 4, 5][tag.weekday - 1];
    return Partie(art: Partieart.tag, saat: saat, plan: Fluchtplan.fuer(_ziehe(w, zahl)), elster: gerade, schlau: schlau, tag: t);
  }

  static Partie frei({required int saat, required bool elster, required int figuren, required int schlau}) =>
      Partie(art: Partieart.frei, saat: saat, plan: Fluchtplan.fuer(_ziehe(math.Random(saat), figuren)), elster: elster, schlau: schlau);

  static List<int> _ziehe(math.Random w, int zahl) => ([for (final f in Figur.values) f.index]..shuffle(w)).take(zahl).toList()..sort();

  Map<String, Object?> toJson() => {'art': art.name, 'saat': saat, 'plan': plan.alsListe(), 'elster': elster, 'schlau': schlau, 'abend': abend, 'tag': tag};
  static Partie? aus(Object? j) => switch (j) {
    {'art': final String art, 'saat': final int saat, 'plan': final Object? plan, 'elster': final bool elster, 'schlau': final int schlau, 'abend': final int abend} when Fluchtplan.aus(plan) != null =>
      Partie(art: Partieart.values.byName(art), saat: saat, plan: Fluchtplan.aus(plan)!, elster: elster, schlau: schlau.clamp(0, 3), abend: abend, tag: j['tag'] as String?),
    _ => null,
  };
}

/// Was von „Vogelfrei“ bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.vogelfrei`).
class Vogelstand {
  Vogelstand(this._j, [this._sichern]);
  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static const abendzahl = 12;
  int _zahl(String was) => (_j[was] as num?)?.toInt() ?? 0;

  /// Gewonnene Partien auf jeder Seite, allein.
  int get alsElster => _zahl('elster');
  int get alsPolizei => _zahl('polizei');
  int get partien => _zahl('partien');
  int get runden => _zahl('runden');

  /// Bis zu diesem Abend ist die Geschichte erzählt; auch ein verlorener Abend geht vorbei.
  int get abend => _zahl('abend').clamp(0, abendzahl);
  bool get ende => _zahl('ende') > 0;
  int sterneFuer(int nr) => switch (_j['sterne']) { final List l => (l.elementAtOrNull(nr) as num?)?.toInt() ?? 0, _ => 0 };
  int get sterneSumme => [for (var i = 0; i < abendzahl; i++) sterneFuer(i)].fold(0, (a, b) => a + b);

  int? tag(String tag) => switch (_j['tage']) { final Map m => (m[tag] as num?)?.toInt(), _ => null };
  int get tage => switch (_j['tage']) { final Map m => m.length, _ => 0 };

  /// Wie beim letzten Mal eingestellt.
  bool get seiteElster => _j['seite'] == 1;
  int get figuren => _zahl('figuren').clamp(3, 5);
  int get schlau => _j.containsKey('schlau') ? _zahl('schlau').clamp(0, 3) : 1;
  bool get notizbuch => _j['notizbuch'] != 0;
  int get vorteil => _zahl('vorteil').clamp(-1, 1);

  /// Eine unterbrochene Partie: welche und alle Züge.
  (Partie, List<List<Object?>>)? get offen => switch (_j['lauf']) {
    {'partie': final Object? p, 'zuege': final List z} when Partie.aus(p) != null => (Partie.aus(p)!, [for (final x in z) (x as List).cast<Object?>()]),
    _ => null,
  };

  int get sterne => sterneSumme + tage + math.min<int>(20, alsElster + alsPolizei) + (ende ? 5 : 0);

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu}..removeWhere((_, v) => v == null));

  void merkeLauf(Partie p, List<List<Object?>> zuege) => _setze({'lauf': {'partie': p.toJson(), 'zuege': zuege}});
  void wirfWeg() => _setze({'lauf': null});
  void merkeWahl({required bool elster, required int figuren, required int schlau}) => _setze({'seite': elster ? 1 : 0, 'figuren': figuren, 'schlau': schlau});
  void merkeRunde({required int vorteil, required bool notizbuch}) => _setze({'vorteil': vorteil, 'notizbuch': notizbuch ? 1 : 0, 'runden': runden + 1});
  void merkeEnde() => _setze({'ende': 1});

  void merke(Partie p, int sterne) {
    final alle = [for (var i = 0; i < abendzahl; i++) sterneFuer(i)];
    if (p.art == Partieart.abend) alle[p.abend] = math.max(alle[p.abend], sterne);
    final tage = {if (_j['tage'] case final Map m) ...m.cast<String, Object?>()};
    if (p.tag case final t?) tage[t] = math.max(tag(t) ?? 0, sterne);
    // Mehr als ein Jahr muss niemand mit sich herumtragen.
    final schluessel = tage.keys.toList()..sort();
    _setze({
      'lauf': null,
      'partien': partien + 1,
      if (sterne > 0) p.elster ? 'elster' : 'polizei': (p.elster ? alsElster : alsPolizei) + 1,
      'sterne': alle,
      if (p.art == Partieart.abend) 'abend': math.max(abend, p.abend + 1),
      'tage': {for (final k in schluessel.skip(math.max(0, schluessel.length - 400))) k: tage[k]},
    });
  }
}
