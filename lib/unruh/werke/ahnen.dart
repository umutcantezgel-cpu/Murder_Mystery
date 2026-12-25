import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../../augenzeuge/gesicht.dart';
import '../werk.dart';

/// Jemand aus der Verwandtschaft: Name (Nummer im Vorrat, Frauen und Männer getrennt), Gesicht und woran man die Person erkennt.
typedef Ahne = ({int name, Gesicht gesicht, List<Griff> merkmale});

/// Die Ahnengalerie: Vier Bilder hängen im Schrank, und alle wollen der Reihe nach gegrüßt werden. Die Reihe steht im
/// Handbuch, dort aber nur in Worten.
class Ahnenbuch {
  Ahnenbuch(Rng r) {
    final w = RngRandom(r), frauen = [for (var i = 0; i < namen; i++) i], maenner = [...frauen];
    r
      ..shuffle(frauen)
      ..shuffle(maenner);
    final leute = <Ahne>[];
    while (leute.length < anzahl) {
      final g = Gesicht.zufall(w), schon = leute.where((a) => a.gesicht.weiblich == g.weiblich).length;
      if (schon >= anzahl ~/ 2) continue;
      final m = _merkmale(r, g);
      // Was von der einen Person im Buch steht, darf auf keine andere passen.
      if (m == null || leute.any((a) => passt(m, g, a.gesicht) || passt(a.merkmale, a.gesicht, g))) continue;
      leute.add((name: (g.weiblich ? frauen : maenner)[schon], gesicht: g, merkmale: m));
    }
    this.leute = leute;
  }

  static const anzahl = 8, namen = 10;

  /// Wer zuerst steht, wird zuerst gegrüßt.
  late final List<Ahne> leute;

  static const _auffaellig = [Griff.hut, Griff.bart, Griff.extra, Griff.kleidung, Griff.haare, Griff.haarfarbe];

  static List<Griff>? _merkmale(Rng r, Gesicht g) {
    final da = [
      for (final x in _auffaellig)
        if (switch (x) { Griff.hut || Griff.bart || Griff.extra => g[x] != 0, Griff.kleidung => g[x] != 0, Griff.haare => g[Griff.hut] == 0, _ => g[Griff.hut] == 0 && g[Griff.haare] != 6 }) x,
    ];
    if (da.length < 2) return null;
    r.shuffle(da);
    return da.take(2).toList()..sort((a, b) => a.index - b.index);
  }

  static bool passt(List<Griff> merkmale, Gesicht so, Gesicht wer) => so.weiblich == wer.weiblich && merkmale.every((m) => so[m] == wer[m]);
}

class Ahnenfach extends Fach {
  Ahnenfach(Ahnenbuch buch, Rng r) : super(Werk.ahnen) {
    final wer = [for (var i = 0; i < Ahnenbuch.anzahl; i++) i];
    r.shuffle(wer);
    final da = wer.take(4).toList();
    bilder = [for (final i in da) buch.leute[i].gesicht];
    folge = [for (final i in [...da]..sort()) da.indexOf(i)];
  }

  late final List<Gesicht> bilder;
  late final List<int> folge;
  int gegruesst = 0;

  bool nickt(int bild) => folge.indexOf(bild) < gegruesst;

  @override
  int get stand => gegruesst;
  @override
  int get schritte => 4;
  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < 4 && !nickt(was.first);
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (was.first != folge[gegruesst]) return Antwort.falsch;
    return ++gegruesst == 4 ? offen() : Antwort.weiter;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [folge[gegruesst]]);
}
