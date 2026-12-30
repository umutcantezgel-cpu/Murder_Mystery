import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

typedef Stueck = ({Zierrat was, Muster muster});

/// Alles muss wieder so stehen wie auf dem Foto von damals. Das Foto hat eine Person, das Bord steht vor der anderen.
/// Farben gibt es auf dem alten Foto keine, nur Streifen und Punkte.
///
/// Züge: `tausch Platz Platz`, `fertig Versuch`.
class Foto extends Aufgabe {
  Foto(super.saat, super.stufe) {
    final z = wuerfel(), alle = [for (final w in Zierrat.values) for (final m in Muster.values) (was: w, muster: m)]..shuffle(z);
    // Mindestens zwei Sorten kommen mehrfach vor, sonst gäbe es nichts zu beschreiben.
    final sorten = [...Zierrat.values]..shuffle(z);
    stuecke = [
      ...alle.where((s) => s.was == sorten[0]).take(3),
      ...alle.where((s) => s.was == sorten[1]).take(2),
      ...alle.where((s) => s.was != sorten[0] && s.was != sorten[1]),
    ].take(6 + (stufe + 1) ~/ 2).toList();
    soll = [for (var i = 0; i < plaetze; i++) i < stuecke.length ? i : -1]..shuffle(z);
    ist = [...soll];
    while (falsch < math.min(6, stuecke.length)) {
      ist.shuffle(z);
    }
  }

  static const plaetze = 9;
  late final List<Stueck> stuecke;

  /// Je Platz die Nummer des Stücks oder minus eins.
  late final List<int> soll;
  late List<int> ist;
  int versuche = 0;
  bool _stimmt = false;

  /// So viele Plätze passten beim letzten Vergleich nicht.
  int? zuletztFalsch;
  int get falsch => [for (var i = 0; i < plaetze; i++) if (ist[i] != soll[i]) i].length;

  @override
  bool get fertig => _stimmt;
  @override
  double get anteil => _stimmt ? 1 : 0.95 * (1 - falsch / plaetze);
  @override
  bool darf(int rolle, List<Object?> was) => switch (was) {
    ['tausch', final int a, final int b] => !_stimmt && rolle == 1 && a >= 0 && a < plaetze && b >= 0 && b < plaetze && a != b,
    ['fertig', final int n] => !_stimmt && rolle == 1 && n == versuche,
    _ => false,
  };
  @override
  int tu(int rolle, List<Object?> was) {
    if (was case ['tausch', final int a, final int b]) {
      final x = ist[a];
      ist[a] = ist[b];
      ist[b] = x;
      return 0;
    }
    versuche++;
    zuletztFalsch = falsch;
    if (falsch == 0) {
      _stimmt = true;
      return 0;
    }
    return falsch > 3 ? 2 : 1;
  }
}

class FotoPosten extends Posten {
  FotoPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Foto aufgabe;
  bool get stellt => rolle == 1;

  /// Angetippter Platz, und wo der Rahmen für Tasten steht. Neun ist der Knopf „Stimmt so“.
  int? gewaehlt;
  int stelle = 4;
  bool _mitTasten = false;
  int? gezeigt;
  double _seitZeig = 9, _pech = 9;
  int _versuche = 0;

  @override
  List<String> get rufe => stellt ? const ['muster', 'nochmal'] : const ['glatt', 'streifen', 'punkte', 'stimmt'];

  @override
  void tick(double dt) {
    _seitZeig += dt;
    _pech += dt;
    if (aufgabe.versuche != _versuche) {
      _versuche = aufgabe.versuche;
      if (!aufgabe.fertig) {
        _pech = 0;
        funk.klang('hoppla', 0.7);
      }
    }
  }

  static Rect platzort(int i) => Rect.fromLTWH(49 + (i % 3) * 101, 8 + (i ~/ 3) * 104, 100, 98);
  static const knopf = Rect.fromLTRB(110, 336, 290, 392);

  int? _bei(Offset o) {
    for (var i = 0; i < Foto.plaetze; i++) {
      if (platzort(i).contains(o)) return i;
    }
    return stellt && knopf.inflate(6).contains(o) ? 9 : null;
  }

  @override
  void druck(Offset? wo) {
    _mitTasten = wo == null;
    final i = wo == null ? stelle : _bei(wo);
    if (i != null) tippe(i);
  }

  void tippe(int i) {
    stelle = i;
    if (!stellt) {
      if (i == 9) return;
      gezeigt = i;
      _seitZeig = 0;
      return funk.rufe('f_$i');
    }
    if (i == 9) {
      gewaehlt = null;
      return funk.tu(['fertig', aufgabe.versuche]);
    }
    final g = gewaehlt;
    if (g == null) {
      if (aufgabe.ist[i] < 0) return;
      gewaehlt = i;
      return funk.klang('nimm', 0.5);
    }
    gewaehlt = null;
    if (g == i) return;
    funk.klang('stell', 0.7);
    funk.tu(['tausch', g, i]);
  }

  @override
  void wisch(Seite s) {
    _mitTasten = true;
    if (stelle == 9) {
      if (s == Seite.hoch) stelle = 7;
      return;
    }
    if (stellt && stelle > 5 && s == Seite.runter) {
      stelle = 9;
      return;
    }
    stelle = (stelle ~/ 3 + s.y.round()).clamp(0, 2) * 3 + (stelle % 3 + s.x.round()).clamp(0, 2);
  }

  @override
  void gerufen(String ruf) {
    if (stellt && ruf.startsWith('f_')) {
      gezeigt = int.tryParse(ruf.substring(2));
      _seitZeig = 0;
    }
  }

  @override
  void wink(List<Object?> was) {
    if (was case ['zeig', final num i] when stellt) gerufen('f_$i');
  }

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    if (stellt) {
      zimmer(c, ganz, 420, wand: const Color(0xFF274060));
      c.block(const Rect.fromLTRB(34, -8, 366, 326), const Color(0xFF6E4326), rund: 6);
      for (var y = 0; y < 3; y++) {
        c.kasten(Rect.fromLTRB(44, 4 + y * 104, 356, 98 + y * 104), const Color(0xFF3A2418));
        c.kasten(Rect.fromLTRB(40, 98 + y * 104, 360, 110 + y * 104), const Color(0xFF99633A), 2);
      }
      return;
    }
    c.kasten(ganz, const Color(0xFF3E2C2A));
    c.um(const Offset(200, 172), -0.012, () {
      c.kasten(const Rect.fromLTRB(-184, -188, 188, 206), const Color(0x66000000), 4);
      c.kasten(const Rect.fromLTRB(-188, -194, 188, 200), const Color(0xFFF1E7D2), 3);
      c.verlauf(const Rect.fromLTRB(-170, -176, 170, 158), const [Color(0xFFB7A98F), Color(0xFF9C8D75)]);
      for (var y = 0; y < 3; y++) {
        c.kasten(Rect.fromLTRB(-160, -70 + y * 104, 160, -60 + y * 104), const Color(0xFF6E6250), 2);
      }
      // Der Knick, weil es fünfzig Jahre in einer Handtasche lag.
      c.strich(const Offset(-188, 40), const Offset(188, 28), 1.6, const Color(0x55FFFFFF));
    });
  }

  @override
  void male(Canvas c, Rect ganz) {
    final a = aufgabe, was = stellt ? a.ist : a.soll;
    for (var i = 0; i < Foto.plaetze; i++) {
      final r = platzort(i);
      if (stellt && _seitZeig < 6 && gezeigt == i) c.kasten(r.deflate(4), Nacht.lampe.withValues(alpha: 0.35), 8);
      if (gewaehlt == i) c.kasten(r.deflate(4), Nacht.lampe.withValues(alpha: 0.55), 8);
      if (was[i] >= 0) {
        final s = a.stuecke[was[i]];
        maleZierrat(c, s.was, s.muster, r.bottomCenter - Offset(0, gewaehlt == i ? 18 : 6), 1.24, grau: !stellt);
      }
      if (!stellt && _seitZeig < 1.4 && gezeigt == i) c.drawRRect(RRect.fromRectAndRadius(r.deflate(3), const Radius.circular(8)), stift(Nacht.rot, 5));
      if (_mitTasten && stelle == i) wahlrahmen(c, r.deflate(2));
    }
    if (!stellt) return;
    c.block(knopf, a.falsch == a.stuecke.length ? Nacht.moebelHell : Nacht.gruen, rund: 14);
    c.zug(
      Path()
        ..moveTo(184, 364)
        ..lineTo(196, 376)
        ..lineTo(218, 350),
      8,
      Nacht.tinte,
    );
    if (_mitTasten && stelle == 9) wahlrahmen(c, knopf.inflate(5), 16);
    if (a.zuletztFalsch case final n? when _pech < 5) {
      // So viele stehen noch falsch.
      for (var i = 0; i < n; i++) {
        final m = Offset(200 + (i - (n - 1) / 2) * 24, 324);
        c.kreis(m, 9, Nacht.rot);
        c.strich(m - const Offset(4, 4), m + const Offset(4, 4), 3, Nacht.papier);
        c.strich(m + const Offset(-4, 4), m + const Offset(4, -4), 3, Nacht.papier);
      }
    }
  }
}

/// Oma hat das Foto und beschreibt es, Stück für Stück und nicht immer vollständig.
class FotoBeschreibt extends Kopf {
  FotoBeschreibt(this.p, super.saat);
  @override
  final FotoPosten p;
  late final List<int> _reihe = [for (var i = 0; i < Foto.plaetze; i++) if (p.aufgabe.soll[i] >= 0) i]..shuffle(z);
  int _bei = -1, _versuche = 0;
  double _wann = 1.6;

  @override
  void gerufen(String ruf) {
    if (_bei < 0) return;
    if (ruf == 'nochmal') _sag(genau: false);
    if (ruf == 'muster') _sag(genau: true);
  }

  void _sag({required bool genau}) {
    final i = _reihe[_bei], a = p.aufgabe, s = a.stuecke[a.soll[i]], einzig = a.stuecke.where((x) => x.was == s.was).length == 1;
    // Gibt es davon nur eins, reicht das Wort. Sonst nennt sie mal die Sorte, mal nur das Muster.
    final satz = genau ? 'foto_genau' : (einzig || z.nextInt(3) > 0 ? 'foto_sorte' : 'foto_muster');
    sag(satz, {'platz': '#platz_$i', 'ding': '#ding_${s.was.name}', 'muster': '#muster_${s.muster.name}'});
    p.gezeigt = i;
    p.funk.winke(['zeig', i]);
    _wann = t + 9;
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.fertig) return;
    if (a.versuche != _versuche) {
      _versuche = a.versuche;
      sag(a.zuletztFalsch == 2 ? 'foto_zwei' : 'foto_nein');
      _bei = -1;
      _reihe.sort((x, y) => (a.ist[x] == a.soll[x] ? 1 : 0) - (a.ist[y] == a.soll[y] ? 1 : 0));
      _wann = t + 2.6;
      return;
    }
    if (_bei >= 0 && _bei < _reihe.length && a.ist[_reihe[_bei]] == a.soll[_reihe[_bei]]) _wann = math.min(_wann, t + 0.9);
    if (t < _wann) return;
    if (a.falsch == 0) {
      _wann = t + 8;
      return sag('foto_fertig');
    }
    _bei = (_bei + 1) % _reihe.length;
    _sag(genau: false);
  }
}

/// Oma stellt um, was man ihr zeigt.
class FotoStellt extends Kopf {
  FotoStellt(this.p, super.saat);
  @override
  final FotoPosten p;
  int? _platz;
  Muster? _muster;
  double _wann = -1;
  final Set<int> _sicher = {};

  @override
  void gerufen(String ruf) {
    if (ruf.startsWith('f_')) {
      _platz = int.tryParse(ruf.substring(2));
      _muster = null;
      _wann = t + 0.9;
      final k = _kandidaten;
      if (k.length > 1) {
        p.funk.rufe('muster');
        _wann = t + 5;
      }
    } else if (ruf == 'stimmt') {
      _wann = -1;
      p.nach(0.8, () => p.tippe(9));
    } else if (Muster.values.where((m) => m.name == ruf).firstOrNull case final m? when _platz != null) {
      _muster = m;
      _wann = t + 0.6;
    }
  }

  /// Was gemeint sein kann: Die Sorte hört sie, das Muster muss man ihr sagen.
  List<int> get _kandidaten {
    final a = p.aufgabe, s = a.soll[_platz!];
    if (s < 0) return const [];
    return [for (final (i, x) in a.stuecke.indexed) if (x.was == a.stuecke[s].was && (_muster == null || x.muster == _muster) && !_sicher.contains(i)) i];
  }

  @override
  void denke(double dt) {
    if (_wann < 0 || t < _wann) return;
    _wann = -1;
    final a = p.aufgabe, k = _kandidaten, nach = _platz!;
    if (k.isEmpty) return;
    final von = a.ist.indexOf(k.first);
    if (k.length == 1) _sicher.add(k.first);
    if (von != nach) {
      p.tippe(von);
      p.nach(0.35, () => p.tippe(nach));
    }
    if (a.falsch <= 2) p.nach(1.2, () => sagBald('foto_fragt', 6));
  }
}
