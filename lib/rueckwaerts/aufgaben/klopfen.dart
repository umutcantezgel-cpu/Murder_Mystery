import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

/// Reden darf man nicht, die Wand ist dünn. Also klopfen: Eine Person sieht den Rhythmus, die andere hört ihn und sucht
/// die passende Tür. Nach jeder Tür wird getauscht.
///
/// Züge: `wahl Runde Tür`.
class Klopfen extends Aufgabe {
  Klopfen(super.saat, super.stufe) {
    final z = wuerfel();
    for (var r = 0; r < runden; r++) {
      // Am Anfang unterscheiden sich die Rhythmen schon in der Zahl, später nur noch in den Pausen.
      final leicht = r + stufe < 2, vorrat = [for (var i = 0; i < muster.length; i++) i]..shuffle(z);
      final wahl = <int>[];
      for (final m in vorrat) {
        if (wahl.length == 4) break;
        if (leicht && wahl.where((w) => muster[w].length == muster[m].length).length > 1) continue;
        wahl.add(m);
      }
      tueren.add((muster: wahl, bilder: ([for (var i = 0; i < 8; i++) i]..shuffle(z)).take(4).toList(), richtig: z.nextInt(4)));
    }
  }

  late final int runden = 4 + stufe;

  /// Pausen zwischen den Schlägen: eins ist kurz, drei ist lang.
  static const muster = [
    [1, 1],
    [1, 3],
    [3, 1],
    [1, 1, 1],
    [1, 3, 1],
    [3, 1, 1],
    [1, 1, 3],
    [1, 1, 1, 1],
    [1, 3, 1, 1],
    [1, 1, 3, 1],
  ];
  static const kurz = 0.27, lang = 0.78;

  final List<({List<int> muster, List<int> bilder, int richtig})> tueren = [];
  int runde = 0;

  /// Türen, hinter denen in dieser Runde schon jemand geschimpft hat.
  final Set<int> falsch = {};

  int get klopfer => (runde + saat) % 2;
  ({List<int> muster, List<int> bilder, int richtig}) get jetzt => tueren[math.min(runde, runden - 1)];
  List<int> get gesucht => muster[jetzt.muster[jetzt.richtig]];

  @override
  bool get fertig => runde >= runden;
  @override
  double get anteil => runde / runden;

  @override
  bool darf(int rolle, List<Object?> was) => switch (was) {
    ['wahl', final int r, final int i] => !fertig && r == runde && rolle != klopfer && i >= 0 && i < 4 && !falsch.contains(i),
    _ => false,
  };
  @override
  int tu(int rolle, List<Object?> was) {
    final i = was[2]! as int;
    if (i == jetzt.richtig) {
      runde++;
      falsch.clear();
      return 0;
    }
    falsch.add(i);
    return 2;
  }
}

/// Welcher Rhythmus gemeint war: Zeiten in Sekunden seit dem ersten Schlag. `null`, wenn es keiner sein kann.
int? erkenne(List<double> zeiten, Iterable<int> zurWahl) {
  if (zeiten.length < 3) return null;
  final pausen = [for (var i = 1; i < zeiten.length; i++) zeiten[i] - zeiten[i - 1]], kurz = pausen.reduce(math.min);
  int? best;
  var fehler = 9.0;
  for (final m in zurWahl) {
    final soll = Klopfen.muster[m];
    if (soll.length != pausen.length) continue;
    // Jeder klopft anders schnell. Es zählt nur das Verhältnis.
    var f = 0.0;
    for (final (i, p) in pausen.indexed) {
      f += (math.log(math.max(1, p / math.max(0.08, kurz))) - math.log(soll[i].toDouble())).abs();
    }
    if (f / pausen.length < fehler) (best, fehler) = (m, f / pausen.length);
  }
  return fehler < 0.62 ? best : null;
}

/// Bilder an den Türen, damit man sich nicht verliest.
void tuerbild(Canvas c, int was, Offset m, double gross, Color f) => c.um(m, 0, gross: gross, () {
  switch (was) {
    case 0:
      c.kreis(Offset.zero, 18, f);
      c.kreis(const Offset(9, -4), 15, Nacht.moebel);
    case 1:
      c.funkel(Offset.zero, 21, f);
    case 2:
      c.drawCircle(const Offset(-9, 0), 8, stift(f, 5));
      c.strich(const Offset(-1, 0), const Offset(18, 0), 5, f);
      c.strich(const Offset(11, 0), const Offset(11, 9), 5, f);
      c.strich(const Offset(18, 0), const Offset(18, 8), 5, f);
    case 3:
      c.flaeche(
        Path()
          ..moveTo(-19, 0)
          ..quadraticBezierTo(0, -19, 13, 0)
          ..lineTo(22, -10)
          ..lineTo(22, 10)
          ..lineTo(13, 0)
          ..quadraticBezierTo(0, 19, -19, 0),
        f,
      );
      c.kreis(const Offset(-9, -3), 2.4, Nacht.moebel);
    case 4:
      c.flaeche(Path()..addPolygon(const [Offset(-18, 14), Offset(-20, -10), Offset(-9, 0), Offset(0, -16), Offset(9, 0), Offset(20, -10), Offset(18, 14)], true), f);
    case 5:
      for (var i = 0; i < 5; i++) {
        final w = i * math.pi * 2 / 5 - math.pi / 2;
        c.kreis(Offset(math.cos(w) * 11, math.sin(w) * 11), 7.5, f);
      }
      c.kreis(Offset.zero, 5, Nacht.moebel);
    case 6:
      c.drawArc(const Rect.fromLTRB(-16, -20, 16, 12), math.pi, math.pi, true, fuell(f));
      c.zug(
        Path()
          ..moveTo(0, -4)
          ..lineTo(0, 13)
          ..quadraticBezierTo(0, 20, 8, 17),
        4,
        f,
      );
    case _:
      c.kasten(const Rect.fromLTRB(-17, -10, 11, 14), f, 8);
      c.drawArc(const Rect.fromLTRB(4, -6, 22, 10), -math.pi / 2, math.pi, false, stift(f, 4));
      for (final x in const [-9.0, 0.0]) {
        c.strich(Offset(x, -15), Offset(x + 3, -21), 3, f);
      }
  }
});

/// Schläge als Punkte auf einer Linie. [hell] ist der Schlag, der gerade klingt.
void schlagreihe(Canvas c, List<double> zeiten, Offset m, double breit, Color f, {int? hell, double dick = 11}) {
  if (zeiten.isEmpty) return;
  final ganz = math.max(zeiten.last, 0.2), mass = math.min(breit / ganz, 96.0), links = m.dx - ganz * mass / 2;
  c.strich(Offset(links - 14, m.dy), Offset(links + ganz * mass + 14, m.dy), 3, f.withValues(alpha: 0.35));
  for (final (i, z) in zeiten.indexed) {
    c.kreis(Offset(links + z * mass, m.dy), i == hell ? dick * 1.5 : dick, i == hell ? Bunt.weiss : f);
  }
}

class KlopfPosten extends Posten {
  KlopfPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Klopfen aufgabe;

  bool get klopft => rolle == aufgabe.klopfer;
  int _runde = 0, tuer = 0;

  /// Eigene Schläge in Bühnenzeit, und die gehörten samt der Zeit, zu der sie klangen.
  List<double> geklopft = [], gehoert = [];
  double _basis = 0, _hand = 9, _welle = 9;
  bool _mitTasten = false;

  /// Zählt mit jedem neuen Versuch, damit alte Schläge nicht in den nächsten geraten.
  int _lauf = 0, _hoerLauf = -1;

  static List<double> zeiten(List<int> pausen) {
    var t = 0.0;
    return [0, for (final p in pausen) t += p == 1 ? Klopfen.kurz : Klopfen.lang];
  }

  @override
  List<String> get rufe => klopft ? const [] : const ['nochmal'];

  @override
  void tick(double dt) {
    _hand += dt;
    _welle += dt;
    if (aufgabe.runde == _runde) return;
    _runde = aufgabe.runde;
    geklopft = [];
    gehoert = [];
    tuer = 0;
  }

  @override
  void druck(Offset? wo) {
    if (klopft) return klopfe();
    if (wo == null) {
      _mitTasten = true;
      return nimm(tuer);
    }
    _mitTasten = false;
    for (var i = 0; i < 4; i++) {
      if (tuerort(i).contains(wo)) return nimm(i);
    }
  }

  void klopfe() {
    if (geklopft.isEmpty || t - geklopft.last > 1.9) {
      geklopft = [];
      _lauf++;
    }
    geklopft = [...geklopft, t];
    _hand = 0;
    funk.klang('klopfen', 0.9);
    // Jeder Schlag zählt: nicht sammeln, gleich schicken.
    funk.winke(['k', _lauf, geklopft.length - 1, ((t - geklopft.first) * 1000).round()]);
  }

  void nimm(int i) {
    if (gehoert.isEmpty || aufgabe.falsch.contains(i)) return;
    funk.klang('tuer', 0.7);
    funk.tu(['wahl', aufgabe.runde, i]);
  }

  @override
  void wisch(Seite s) {
    if (klopft) return;
    _mitTasten = true;
    tuer = (tuer ~/ 2 * 2 + (tuer % 2 + s.x.round()).clamp(0, 1)) % 4;
    tuer = (tuer ~/ 2 + s.y.round()).clamp(0, 1) * 2 + tuer % 2;
  }

  @override
  void wink(List<Object?> was) {
    if (was case ['k', final num lauf, final num nr, final num ms] when !klopft) {
      if (lauf != _hoerLauf || nr == 0) {
        _hoerLauf = lauf.toInt();
        gehoert = [];
        // Ein kleiner Vorsprung, damit der Rhythmus auch bei wackliger Verbindung stimmt.
        _basis = t + 0.28 - ms / 1000;
      }
      nach(math.max(0, _basis + ms / 1000 - t), () {
        if (_hoerLauf != lauf || klopft) return;
        gehoert = [...gehoert, ms / 1000];
        _welle = 0;
        funk.klang('klopfen', 0.9);
      });
    }
  }

  static Rect tuerort(int i) => Rect.fromLTWH(28 + (i % 2) * 180, 118 + (i ~/ 2) * 146, 164, 130);

  @override
  Object get hintenVon => klopft;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, Nacht.wand);
    if (klopft) {
      // Eine Ziegelwand, an die man klopfen kann.
      for (var y = (ganz.top / 38).floor() * 38.0; y < ganz.bottom; y += 38) {
        final versatz = (y ~/ 38).isEven ? 0.0 : 42.0;
        for (var x = (ganz.left / 84).floor() * 84.0 - versatz; x < ganz.right; x += 84) {
          c.kasten(Rect.fromLTWH(x + 2, y + 2, 80, 34), Color.lerp(Nacht.wand, Nacht.wandHell, 0.3 + ((x * 7 + y * 3).abs() % 50) / 100)!, 4);
        }
      }
    } else {
      zimmer(c, ganz, 404);
      c.kasten(Rect.fromLTRB(ganz.left, 98, ganz.right, 392), Nacht.himmel.withValues(alpha: 0.45));
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    final a = aufgabe;
    if (a.fertig) return;
    if (klopft) {
      final soll = zeiten(a.gesucht), im = geklopft.isEmpty ? null : t - geklopft.first;
      zettel(c, const Rect.fromLTRB(34, 8, 366, 158));
      tuerbild(c, a.jetzt.bilder[a.jetzt.richtig], const Offset(200, 46), 1, Nacht.moebel);
      schlagreihe(c, soll, const Offset(200, 112), 260, Nacht.tinte);
      const mitte = Offset(200, 292);
      for (var i = 0; i < 3; i++) {
        final w = _hand * 2.4 - i * 0.28;
        if (w > 0 && w < 1) c.drawCircle(mitte, 34 + w * 120, stift(Nacht.lampe.withValues(alpha: 1 - w), 6));
      }
      handschuh(c, Offset(214, 352 - 26 * klemm(1 - _hand * 5)), Haltung.faust, gross: 1.2);
      if (im != null && im < 4) schlagreihe(c, [for (final x in geklopft) x - geklopft.first], const Offset(200, 190), 260, Nacht.lampe, dick: 8);
      return;
    }
    for (var i = 0; i < 4; i++) {
      final r = tuerort(i), zu = a.falsch.contains(i);
      c.kasten(r.shift(const Offset(0, 5)), const Color(0x66000000), 10);
      c.kasten(r, zu ? Nacht.himmel : Nacht.moebel, 10);
      c.kasten(r.deflate(8), zu ? Nacht.himmel : Color.lerp(Nacht.moebel, Nacht.moebelHell, 0.4)!, 7);
      final f = zu ? Nacht.moebel : Nacht.mond;
      tuerbild(c, a.jetzt.bilder[i], r.topCenter + const Offset(0, 42), 1.1, f);
      schlagreihe(c, zeiten(Klopfen.muster[a.jetzt.muster[i]]), r.bottomCenter - const Offset(0, 30), 118, f, dick: 6.5);
      if (_mitTasten && i == tuer) wahlrahmen(c, r.inflate(3));
    }
    // Die Wand, hinter der geklopft wird.
    final an = klemm(1 - _welle * 2.2);
    for (final s in const [1.0, -1.0]) {
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCircle(center: const Offset(200, 52), radius: 26 + i * 15 + (1 - an) * 6), s > 0 ? -0.7 : math.pi - 0.7, 1.4, false, stift(Nacht.lampe.withValues(alpha: an * (1 - i * 0.22)), 5));
      }
    }
    c.ball(const Offset(200, 52), 19 + an * 5, gehoert.isEmpty ? Nacht.kante : Nacht.lampe);
  }
}

class KlopfKopf extends Kopf {
  KlopfKopf(this.p, super.saat);
  @override
  final KlopfPosten p;
  double _wann = 1.6, _still = 0;
  int _zahl = 0, _runde = -1;

  @override
  void gerufen(String ruf) {
    if (ruf == 'nochmal' && p.klopft) _wann = math.min(_wann, t + 0.6);
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.fertig) return;
    if (_runde != a.runde) {
      _runde = a.runde;
      _wann = t + 1.8;
      _still = 0;
      _zahl = 0;
      if (a.runde > 0) sagBald(p.klopft ? 'klopf_ich' : 'klopf_du', 3);
      return;
    }
    if (p.klopft) {
      if (t < _wann) return;
      _wann = t + 7;
      for (final z0 in KlopfPosten.zeiten(a.gesucht)) {
        p.nach(z0 * 1.08 + z.nextDouble() * 0.04, p.klopfe);
      }
      return;
    }
    if (p.gehoert.length != _zahl) {
      _zahl = p.gehoert.length;
      _still = 0;
      return;
    }
    if (_zahl == 0) return;
    _still += dt;
    if (_still < 1.35) return;
    _still = 0;
    _zahl = 0;
    final m = erkenne(p.gehoert, [for (final (i, m) in a.jetzt.muster.indexed) if (!a.falsch.contains(i)) m]);
    p.gehoert = [];
    if (m == null) {
      p.funk.rufe('nochmal');
      return sagBald('klopf_wie', 6);
    }
    p
      ..gehoert = [0]
      ..nimm(a.jetzt.muster.indexOf(m));
  }
}
