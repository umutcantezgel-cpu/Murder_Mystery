import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show LookDef;

/// Woran man an einem Gesicht dreht. Die Namen der Teile stehen in `tool/augenzeuge/teile.txt`, in derselben Reihenfolge.
enum Griff {
  haare(7),
  haarfarbe(6),
  hut(9),
  brille(2),

  /// Schnurrbart und Vollbart, oder Brosche und Medaillon: je nachdem, wer es ist ([Gesicht.weiblich]).
  bart(3),
  kleidung(10),
  farbe(8),
  extra(8);

  const Griff(this.teile);
  final int teile;
}

/// Ein Gesicht aus dem Baukasten. Haut und Gesichtszüge stehen fest, alles andere sind Teile.
class Gesicht {
  const Gesicht({required this.weiblich, required this.haut, required this.teile});

  /// So fängt jedes Bild an, bevor sich jemand erinnert.
  factory Gesicht.anfang(Gesicht ziel) => Gesicht(weiblich: ziel.weiblich, haut: ziel.haut, teile: const [1, 1, 0, 0, 0, 0, 5, 0]);

  factory Gesicht.zufall(math.Random w) {
    final weiblich = w.nextBool(), hut = _oft(w, 0.42, Griff.hut);
    // Unter einem Hut sieht man nur, was heraushängt.
    final haare = hut == 0 ? w.nextInt(weiblich ? 6 : 7) : (weiblich ? const [1, 2, 3, 4] : const [0, 2, 3, 4])[w.nextInt(4)];
    return Gesicht(
      weiblich: weiblich,
      haut: w.nextInt(haeute.length),
      teile: [haare, w.nextInt(Griff.haarfarbe.teile), hut, w.nextDouble() < 0.4 ? 1 : 0, _oft(w, 0.4, Griff.bart), w.nextInt(Griff.kleidung.teile), w.nextInt(Griff.farbe.teile), _oft(w, 0.3, Griff.extra)],
    );
  }

  static int _oft(math.Random w, double nichts, Griff g) => w.nextDouble() < nichts ? 0 : 1 + w.nextInt(g.teile - 1);

  final bool weiblich;
  final int haut;

  /// Je [Griff] die Nummer des Teils.
  final List<int> teile;

  int operator [](Griff g) => teile[g.index];

  Gesicht mit(Griff g, int teil) => Gesicht(weiblich: weiblich, haut: haut, teile: [for (final x in Griff.values) x == g ? teil : this[x]]);

  static const haeute = ['#F0CDB4', '#E8C2A4', '#D8A882', '#B98563', '#8E5E40', '#6E4630'];
  static const haarfarben = ['#17131A', '#5A3B1E', '#A8431E', '#D8B45A', '#8E8E94', '#ECE8E0'];
  static const farben = ['#A32A2A', '#2F5F8A', '#2F6B46', '#C89A2C', '#6A4426', '#55555F', '#6B3B78', '#D9D2C4'];
  static const _haare = ['kurzer Haarschnitt', 'gescheitelt', 'Locken', 'lange Haare', 'Zopf', 'nach hinten gebunden', 'Glatze'];
  static const _huete = ['none', 'bowler', 'fedora', 'cap', 'top', 'beret', 'cloche', 'none', 'none'];
  static const _kleidung = ['Mantel', 'Frack', 'Rollkragenpullover', 'Strickjacke über Hemd', 'Latzhose', 'Uniform', 'Weste über Hemd', 'Kapuzenpulli', 'kariertes Hemd', 'Schürze über Hemd'];
  static const _extras = ['', '', '', 'Kopfhörer um den Hals', 'Kamera vor dem Bauch', 'Stoppuhr', 'Stift hinter dem Ohr', 'Pflaster auf der Nase'];

  /// Der Zeichner liest die Merkmale aus Worten, wie sie im Kanon der Akten stehen.
  LookDef get look => LookDef(
    skin: haeute[haut],
    hair: haarfarben[this[Griff.haarfarbe]],
    coat: farben[this[Griff.farbe]],
    hat: this[Griff.haare] == 5 && this[Griff.hut] == 0 ? 'bun' : _huete[this[Griff.hut]],
    gender: weiblich ? 'w' : 'm',
    clothing: [
      _kleidung[this[Griff.kleidung]],
      if (this[Griff.extra] == 1) 'roter Schal',
      if (this[Griff.extra] == 2) 'gelber Schal',
    ].join(', '),
    feature: [
      _haare[this[Griff.haare]],
      if (this[Griff.hut] == 7) 'Strohhut',
      if (this[Griff.hut] == 8) 'Tropenhelm',
      this[Griff.brille] == 1 ? 'runde Brille' : 'ohne Brille',
      ...switch ((weiblich, this[Griff.bart])) { (false, 1) => ['Schnurrbart'], (false, 2) => ['Vollbart'], (true, 1) => ['Brosche'], (true, 2) => ['Medaillon'], _ => ['glatt rasiert'] },
      ?switch (_extras[this[Griff.extra]]) { '' => null, final e => e },
    ].join(', '),
  );

  /// Unter einem Hut ist kurz, hochgesteckt und kahl dasselbe.
  static int _unterHut(bool weiblich, int haare) => switch (haare) { 5 || 6 => 0, 1 when !weiblich => 0, _ => haare };

  /// Stimmt dieses Teil mit [ziel] überein, soweit man es sehen konnte?
  bool trifft(Griff g, Gesicht ziel) => this[g] == ziel[g] || (g == Griff.haare && ziel[Griff.hut] != 0 && _unterHut(ziel.weiblich, this[g]) == _unterHut(ziel.weiblich, ziel[g]));

  /// So viele Teile stimmen, höchstens [hoechstens].
  int treffer(Gesicht ziel) => Griff.values.where((g) => trifft(g, ziel)).length;
  static final hoechstens = Griff.values.length;

  /// Jemand, der fast genauso aussieht: [anders] Teile sind sichtbar vertauscht.
  Gesicht fast(math.Random w, int anders) {
    var aus = this;
    for (final g in (Griff.values.toList()..shuffle(w)).take(anders)) {
      final wahl = [
        for (var i = 0; i < g.teile; i++)
          if (!(weiblich && g == Griff.haare && i == 6) && !mit(g, i).trifft(g, this)) i,
      ];
      aus = aus.mit(g, wahl[w.nextInt(wahl.length)]);
    }
    return aus;
  }

  /// Kurz genug für einen Zug übers Netz: `w3` und je Griff eine Ziffer.
  String get kennung => '${weiblich ? 'w' : 'm'}$haut${teile.join()}';

  static Gesicht? lies(Object? v) {
    if (v is! String || !RegExp(r'^[wm]\d{9}$').hasMatch(v)) return null;
    final z = [for (final c in v.substring(1).codeUnits) c - 48];
    if (z[0] >= haeute.length || Griff.values.any((g) => z[g.index + 1] >= g.teile)) return null;
    return Gesicht(weiblich: v[0] == 'w', haut: z[0], teile: z.sublist(1));
  }

  @override
  bool operator ==(Object other) => other is Gesicht && other.kennung == kennung;
  @override
  int get hashCode => kennung.hashCode;
}
