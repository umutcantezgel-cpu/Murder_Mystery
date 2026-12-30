import 'dart:math' as math;

import 'jagd.dart';

/// Woher eine Jagd kommt: aus der Geschichte, vom Kalender oder frei ausgelost.
enum Auftragsart { kapitel, tag, frei }

/// Ein Auftrag, wie er im Dienstzimmer auf dem Tisch liegt.
class Auftrag {
  const Auftrag.kapitel(this.kapitel, this.nummer) : art = Auftragsart.kapitel, tag = null, _saat = 0, _stufe = 0;
  const Auftrag.tag(String this.tag, {required this._saat, required this._stufe}) : art = Auftragsart.tag, kapitel = 0, nummer = 0;
  const Auftrag.frei({required this._saat, required this._stufe}) : art = Auftragsart.frei, kapitel = 0, nummer = 0, tag = null;

  final Auftragsart art;
  final int kapitel, nummer;
  final String? tag;
  final int _saat, _stufe;

  static const kapitelzahl = 10, jeKapitel = 3;

  /// Je Kapitel die Stufe und die drei Fälle: wo es losgeht und wer es war (Nummer in der Kartei).
  static const plan = <(int, List<(String, int)>)>[
    (1, [('paris', 16), ('koeln', 4), ('wien', 0)]),
    (1, [('london', 11), ('amsterdam', 1), ('muenchen', 21)]),
    (2, [('kopenhagen', 14), ('hamburg', 15), ('rom', 8)]),
    (3, [('bergen', 9), ('prag', 5), ('lissabon', 2)]),
    (3, [('istanbul', 19), ('porto', 17), ('zuerich', 12)]),
    (4, [('edinburgh', 3), ('budapest', 7), ('venedig', 20)]),
    (5, [('stockholm', 6), ('madrid', 18), ('krakau', 10)]),
    (6, [('athen', 13), ('berlin', 0), ('marseille', 22)]),
    (7, [('riga', 4), ('palermo', 11), ('dublin', 9)]),
    (8, [('sofia', 16), ('barcelona', 19), ('oslo', 22)]),
  ];

  int get saat => art == Auftragsart.kapitel ? 9000 + kapitel * 10 + nummer : _saat;
  int get stufe => art == Auftragsart.kapitel ? plan[kapitel].$1 : _stufe;
  String? get start => art == Auftragsart.kapitel ? plan[kapitel].$2[nummer].$1 : null;
  int? get dieb => art == Auftragsart.kapitel ? plan[kapitel].$2[nummer].$2 : null;

  Map<String, Object?> toJson() => {'art': art.name, 'k': kapitel, 'n': nummer, 'tag': tag, 'saat': _saat, 'stufe': _stufe};
  static Auftrag aus(Map<Object?, Object?> j) => switch (j['art']) {
    'kapitel' => Auftrag.kapitel(j['k']! as int, j['n']! as int),
    'tag' => Auftrag.tag(j['tag']! as String, saat: j['saat']! as int, stufe: j['stufe']! as int),
    _ => Auftrag.frei(saat: j['saat']! as int, stufe: j['stufe']! as int),
  };
}

/// Was von den Jagden bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.elstern`).
class Elsternstand {
  Elsternstand(this._j, [this._sichern]);
  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  int _zahl(String was) => (_j[was] as num?)?.toInt() ?? 0;
  Set<T> _menge<T>(String was) => {if (_j[was] case final List l) ...l.whereType<T>()};

  int get gefasst => _zahl('gefasst');
  int get entwischt => _zahl('entwischt');
  int get kilometer => _zahl('km');
  int get gelesen => _zahl('gelesen');

  /// Der Zug hat gehalten.
  bool get ende => _zahl('ende') > 0;

  late final Set<int> kartei = _menge('kartei');
  late final Set<String> beute = _menge('beute'), staedte = _menge('staedte');

  int sterneFuer(int kapitel, int nummer) => switch (_j['kapitel']) { final List l => (l.elementAtOrNull(kapitel * Auftrag.jeKapitel + nummer) as num?)?.toInt() ?? 0, _ => 0 };
  bool geschafft(int kapitel) => [for (var i = 0; i < Auftrag.jeKapitel; i++) sterneFuer(kapitel, i)].every((s) => s > 0);
  bool offen(int kapitel) => kapitel == 0 || geschafft(kapitel - 1);

  /// So viele Kapitel sind zu Ende.
  int get kapitel => [for (var k = 0; k < Auftrag.kapitelzahl; k++) k].takeWhile(geschafft).length;
  bool get alles => kapitel == Auftrag.kapitelzahl;

  /// Der nächste ungelöste Fall der Geschichte.
  Auftrag? get naechster {
    if (alles) return null;
    final k = kapitel;
    return Auftrag.kapitel(k, [for (var i = 0; i < Auftrag.jeKapitel; i++) i].firstWhere((i) => sterneFuer(k, i) == 0));
  }

  /// Bis zu dieser Stufe darf man frei jagen: eine weiter als alles, was man schon geschafft hat.
  int get stufen => math.min(Stufe.alle.length, math.max(2, 1 + math.max(_zahl('frei'), kapitel == 0 ? 0 : Auftrag.plan[kapitel - 1].$1)));

  int? tag(String tag) => switch (_j['tage']) { final Map m => (m[tag] as num?)?.toInt(), _ => null };
  int get tage => switch (_j['tage']) { final Map m => m.length, _ => 0 };

  Map<Object?, Object?>? get jagd => switch (_j['jagd']) { final Map m => m, _ => null };

  int get sterne => beute.length + kartei.length + [for (var k = 0; k < Auftrag.kapitelzahl; k++) for (var i = 0; i < Auftrag.jeKapitel; i++) sterneFuer(k, i)].fold(0, (a, b) => a + b);

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu}..removeWhere((_, v) => v == null));

  void merkeJagd(Auftrag a, Jagd j) => _setze({'jagd': {'auftrag': a.toJson(), ...j.toJson()}, 'staedte': [...staedte, for (final s in {...j.route}) if (!staedte.contains(s)) s]});
  void wirfWeg() => _setze({'jagd': null});
  void merkeGelesen(int seiten) => _setze({'gelesen': math.max(gelesen, seiten)});
  void merkeEnde() => _setze({'ende': 1});

  /// Die Jagd ist vorbei. [km]: wie weit man dabei gefahren ist.
  void merke(Auftrag a, Jagd j, int km) {
    final gut = j.ausgang == Ausgang.gefasst, tatort = j.fall.weg.first.stadt;
    final sterne = [for (var k = 0; k < Auftrag.kapitelzahl; k++) for (var i = 0; i < Auftrag.jeKapitel; i++) sterneFuer(k, i)];
    if (gut && a.art == Auftragsart.kapitel) {
      final s = a.kapitel * Auftrag.jeKapitel + a.nummer;
      sterne[s] = math.max(sterne[s], j.sterne);
    }
    final tage = {if (_j['tage'] case final Map m) ...m.cast<String, Object?>()};
    if (a.tag case final t?) tage[t] = math.max(tag(t) ?? 0, j.sterne);
    // Mehr als ein Jahr muss niemand mit sich herumtragen.
    final schluessel = tage.keys.toList()..sort();
    _setze({
      'jagd': null,
      'km': kilometer + km,
      gut ? 'gefasst' : 'entwischt': (gut ? gefasst : entwischt) + 1,
      'kapitel': sterne,
      'tage': {for (final k in schluessel.skip(math.max(0, schluessel.length - 400))) k: tage[k]},
      if (gut && a.art == Auftragsart.frei) 'frei': math.max(_zahl('frei'), a.stufe),
      if (gut && !kartei.contains(j.fall.dieb)) 'kartei': [...kartei, j.fall.dieb],
      if (gut && !beute.contains(tatort)) 'beute': [...beute, tatort],
    });
  }
}
