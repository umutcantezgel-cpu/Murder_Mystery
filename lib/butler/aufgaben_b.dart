import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'pinsel.dart';

/// Es fällt etwas vom Regal, und unten wartet ein Kissen.
class Vasen extends Aufgabe with Schieber {
  Vasen(super.los) {
    final n = je(1, 2, 3);
    var wann = 0.9;
    for (var i = 0; i < n; i++) {
      faelle.add((x: zahl(70, 330), wann: wann, vase: z.nextInt(3), dreh: zahl(-2.4, 2.4)));
      wann += je(1.4, 1.25, 1.05);
    }
  }
  final faelle = <({double x, double wann, int vase, double dreh})>[];
  final gefangen = <int>{};
  int? kaputt;
  double get fall => je(1.25, 1.1, 0.95);
  static const unten = 322.0;

  @override
  Griff get griff => Griff.schieben;
  @override
  double get dauer => 5.2;
  @override
  double get flink => 460;

  double hoehe(double s) => 104 + (unten - 104) * s * s;

  @override
  void tick(double dt, Hand h) {
    if (kaputt == null) folge(dt, h);
    if (!offen) return;
    for (final (i, f) in faelle.indexed) {
      final s = (t - f.wann) / fall;
      if (s < 1 || gefangen.contains(i)) continue;
      if ((x - f.x).abs() < 62) {
        gefangen.add(i);
        klang('regung_seide');
        if (gefangen.length == faelle.length) gut();
      } else {
        kaputt = i;
        klang('klirren');
        schlecht();
      }
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 330);
    c.block(Rect.fromLTRB(ganz.left - 10, 104, ganz.right + 10, 118), Bunt.holzHell, rund: 2, schatten: Bunt.holzDunkel);
    for (final x in const [60.0, 200.0, 340.0]) {
      c.form(Path()..addPolygon([Offset(x - 8, 118), Offset(x + 8, 118), Offset(x, 146)], true), Bunt.holzDunkel);
    }
  }

  void _ding(Canvas c, int art, Offset m, double dreh) => switch (art) {
    0 => vase(c, m, 0.72, dreh: dreh, blumen: false),
    1 => tasse(c, m, 1.5, dreh: dreh, rand: Bunt.rot),
    _ => c.um(m, dreh, () {
      c.block(const Rect.fromLTRB(-24, -14, 24, 0), Bunt.holzDunkel, rund: 3);
      c.form(
        Path()
          ..moveTo(-24, -14)
          ..cubicTo(-22, -34, -8, -34, -10, -44)
          ..lineTo(10, -44)
          ..cubicTo(8, -34, 22, -34, 24, -14)
          ..close(),
        const Color(0xFFECE6DC),
        schatten: const Color(0xFFB9B0B6),
      );
      c.ball(const Offset(0, -56), 18, const Color(0xFFECE6DC), schatten: const Color(0xFFB9B0B6));
      c.strich(const Offset(-6, -56), const Offset(-2, -56), 3, const Color(0xFF8D8490));
      c.strich(const Offset(5, -56), const Offset(9, -56), 3, const Color(0xFF8D8490));
    }),
  };

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, f) in faelle.indexed) {
      final s = (t - f.wann) / fall;
      if (gefangen.contains(i)) continue;
      if (s < 0) {
        final wackel = s > -0.5 ? schwing(t, 5) * 0.16 * (1 + s * 2) : 0.0;
        _ding(c, f.vase, Offset(f.x, 105), wackel);
      } else if (i == kaputt) {
        scherben(c, Offset(f.x, unten + 34), danach, i.isEven ? Bunt.porzellan : const Color(0xFFECE6DC), i);
      } else {
        if (offen) c.boden(Offset(f.x, unten + 34), 46 + 40 * s, 0.24, 0.12 + 0.2 * s);
        _ding(c, f.vase, Offset(f.x, hoehe(math.min(1, s))), f.dreh * s);
      }
    }
    // Zwei Hände und ein Kissen.
    final y = 342.0 + (gefangen.isNotEmpty ? 6 * math.max(0, 1 - danach * 3) : 0);
    c.boden(Offset(x, 386), 170);
    handschuh(c, Offset(x - 62, y + 28), Haltung.offen, dreh: 0.3, gross: 0.85);
    handschuh(c, Offset(x + 62, y + 28), Haltung.offen, dreh: -0.3, gross: 0.85, links: true);
    for (final (i, g) in gefangen.indexed) {
      _ding(c, faelle[g].vase, Offset(x + (i - (gefangen.length - 1) / 2) * 42, y - 12), (i - 1) * 0.12);
    }
    final p = Path()
      ..moveTo(x - 78, y - 14)
      ..quadraticBezierTo(x, y - 2, x + 78, y - 14)
      ..quadraticBezierTo(x + 68, y + 8, x + 78, y + 30)
      ..quadraticBezierTo(x, y + 22, x - 78, y + 30)
      ..quadraticBezierTo(x - 68, y + 8, x - 78, y - 14)
      ..close();
    c.form(p, const Color(0xFFB03A6A), schatten: const Color(0xFF7C2650));
    for (final s in const [-1.0, 1.0]) {
      c.ball(Offset(x + s * 80, y - 14), 6, Bunt.gold);
      c.ball(Offset(x + s * 80, y + 30), 6, Bunt.gold);
    }
    if (ausgang == true) c.funkel(Offset(x + 50, y - 60), 22 * hoppla(danach * 2));
  }
}

/// Mit dem Tablett durch die Gesellschaft: ausweichen, bis die Zeit um ist.
class Gedraenge extends Aufgabe with Schieber {
  Gedraenge(super.los) {
    // Es gibt immer einen Weg: Die freie Bahn rückt von Welle zu Welle höchstens um eine weiter.
    var frei = 1;
    for (var wann = 0.5; wann < 5.6; wann += je(1.15, 0.92, 0.78)) {
      final vorher = frei;
      frei = eins([for (final b in [vorher - 1, vorher, vorher + 1]) if (b >= 0 && b <= 2 && (b != vorher || z.nextInt(3) == 0)) b]);
      final zu = [for (var b = 0; b < 3; b++) if (b != frei) b]..sort((a, b) => a == vorher ? -1 : (b == vorher ? 1 : 0));
      for (final b in zu.take(schwer == 0 || z.nextInt(3) > schwer - 1 ? 1 : 2)) {
        kommt.add((bahn: b, wann: wann, wer: z.nextInt(gaeste.length)));
      }
      wellen.add((wann: wann, frei: frei));
    }
  }
  final wellen = <({double wann, int frei})>[];
  final kommt = <({int bahn, double wann, int wer})>[];
  static const bahnen = [84.0, 200.0, 316.0];
  int bahn = 1;
  double kipp = 0;
  double get reise => je(1.7, 1.45, 1.25);

  @override
  Griff get griff => Griff.schieben;
  @override
  bool get durchhalten => true;
  @override
  double get dauer => 5;

  @override
  void druck(Offset? wo) {
    if (wo != null && offen) _gehe(wo.dx < 142 ? 0 : (wo.dx > 258 ? 2 : 1));
  }

  @override
  void zug(Offset wo, Offset weg) => druck(wo);

  @override
  void wisch(Seite s) {
    if (offen && s.x != 0) _gehe((bahn + s.x.toInt()).clamp(0, 2));
  }

  void _gehe(int b) {
    if (b == bahn) return;
    kipp = (b - bahn) * 0.22;
    bahn = b;
    klang('gang_absatz', 0.5);
  }

  @override
  void tick(double dt, Hand h) {
    x += (bahnen[bahn] - x) * math.min(1, dt * 20);
    kipp *= math.max(0, 1 - dt * 6);
    if (!offen) return;
    for (final k in kommt) {
      final s = (t - k.wann) / reise;
      if (s > 0.85 && s < 0.98 && (x - bahnen[k.bahn]).abs() < 50) {
        klang('klirren');
        schlecht();
      }
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFF7A2A3A));
    c.verlauf(Rect.fromLTRB(ganz.left, ganz.top, ganz.right, 150), const [Color(0xFF3B1524), Color(0xFF7A2A3A)]);
    // Der Saal läuft auf einen Punkt zu.
    for (var i = -8; i <= 8; i++) {
      c.flaeche(Path()..addPolygon([Offset(200 + i * 26, 118), Offset(200 + (i + 0.5) * 26, 118), Offset(200 + (i + 0.5) * 150, ganz.bottom + 20), Offset(200 + i * 150, ganz.bottom + 20)], true), const Color(0xFF8E3546));
    }
    for (final s in const [-1.0, 1.0]) {
      c.form(Path()..addPolygon([Offset(200 + s * 130, 118), Offset(200 + s * 200, 118), Offset(200 + s * 460, ganz.bottom), Offset(200 + s * 330, ganz.bottom)], true), const Color(0xFFC9A27C));
    }
    c.kasten(Rect.fromLTRB(ganz.left, 20, ganz.right, 118), const Color(0xFF9E3C4C));
    for (var x = -20.0; x < 420; x += 70) {
      c.kasten(Rect.fromLTRB(x + 12, 40, x + 58, 118), const Color(0xFFFFDFA0), 22);
      c.kasten(Rect.fromLTRB(x + 32, 40, x + 38, 118), const Color(0xFF9E3C4C));
    }
    c.kasten(Rect.fromLTRB(ganz.left, 110, ganz.right, 120), Bunt.gold);
  }

  @override
  void male(Canvas c, Rect ganz) {
    final reihe = [...kommt]..sort((a, b) => b.wann.compareTo(a.wann));
    void einer(({int bahn, double wann, int wer}) k, double s) {
      final n = s * s, g = misch(0.18, 0.98, n), px = misch(200 + (bahnen[k.bahn] - 200) * 0.24, bahnen[k.bahn], n), py = misch(96, 236, n);
      gast(c, gaeste[k.wer], Offset(px + schwing(t + k.wann, 1.6) * 5 * g, py), gross: g, miene: s > 0.75 && ausgang == false ? Miene.schreck : Miene.froh, blick: schwing(t * 0.5 + k.wer), takt: t + k.wer, koerper: 180);
    }

    for (final k in reihe) {
      final s = (t - k.wann) / reise;
      if (s > 0 && s <= 0.95) einer(k, s);
    }
    c.boden(Offset(x, 398), 190);
    final sturz = ausgang == false ? math.min(1.0, danach * 3) : 0.0;
    handschuh(c, Offset(x, 372), Haltung.flach, gross: 1.05, dreh: kipp * 0.5);
    tablett(c, Offset(x, 326 + sturz * 10), 190, dreh: kipp + sturz * 0.5);
    for (var i = 0; i < 3; i++) {
      final gx = x + (i - 1) * 52 + kipp * -20;
      if (sturz > 0) {
        c.um(Offset(gx + danach * 160 * (i + 1), 300 - math.sin(math.min(1, danach) * 3) * 60), danach * 6 + i, () => tasse(c, const Offset(0, 16), 0.9));
      } else {
        tasse(c, Offset(gx, 324), 0.95, dreh: kipp * 0.9, rand: i == 1 ? Bunt.rot : Bunt.blau);
      }
    }
    for (final k in reihe) {
      final s = (t - k.wann) / reise;
      if (s > 0.95 && s < 1.25) {
        c.saveLayer(null, fuell(Color.fromRGBO(0, 0, 0, (1.25 - s) / 0.3)));
        einer(k, s);
        c.restore();
      }
    }
  }
}

/// Der Stapel will nach links. Oder nach rechts. Halte dagegen.
class Balance extends Aufgabe {
  Balance(super.los) {
    neig = eins(const [-1.0, 1.0]) * 0.08;
  }
  late double neig;
  double fahrt = 0, stoss = 1.2, hand = 0;

  @override
  Griff get griff => Griff.schieben;
  @override
  bool get durchhalten => true;
  @override
  double get dauer => 5.4;

  @override
  void tick(double dt, Hand h) {
    if (!offen) {
      if (ausgang == false) neig += neig.sign * dt * 3;
      return;
    }
    final will = h.x != 0 ? h.x : (h.zeiger == null || h.tasten || !h.unten ? 0.0 : ((h.zeiger!.dx - 200) / 110).clamp(-1.0, 1.0));
    hand += (will - hand) * math.min(1, dt * 14);
    // Wie ein Stab auf der Hand: Er fällt von allein, die Hand holt ihn zurück.
    fahrt += (neig * je(5.6, 7, 8.4) + hand * -je(4.6, 5.4, 6.2)) * dt;
    fahrt *= 1 - dt * 1.2;
    if (t > stoss) {
      stoss += je(1.6, 1.2, 0.95) + z.nextDouble() * 0.4;
      fahrt += eins(const [-1.0, 1.0]) * je(0.5, 0.75, 1.0);
      klang('ding_tasse', 0.4);
    }
    neig += fahrt * dt;
    if (neig.abs() > 0.62) {
      klang('scheppern');
      schlecht();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.treppe, horizont: 320);
    for (var i = 0; i < 6; i++) {
      c.block(Rect.fromLTRB(ganz.left - 10, 320 + i * 34, ganz.right + 10, 350 + i * 34), i.isEven ? const Color(0xFF9A3440) : const Color(0xFFA83F4C), rund: 0, licht: const Offset(0, -8));
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    final gx = 200 + hand * 26;
    c.boden(Offset(gx, 392), 180);
    handschuh(c, Offset(gx, 356), Haltung.flach, gross: 1.15, dreh: hand * 0.14);
    c.um(Offset(gx, 308), 0, () {
      final platz = ausgang == false ? danach : 0.0;
      for (var i = 0; i < 6; i++) {
        // Jeder Teller weiter oben schwingt etwas mehr.
        final w = neig * (0.35 + i * 0.16), bx = math.sin(neig) * i * 26 * (1 + i * 0.08), by = -i * 25.0;
        c.um(Offset(bx + platz * neig.sign * i * 130, by + platz * platz * 420 * (i > 0 ? 1 : 0)), w + platz * i, () {
          if (i == 0) {
            tablett(c, Offset.zero, 170);
          } else if (i < 5) {
            c.block(Rect.fromLTRB(-60 + i * 5, -10, 60 - i * 5, 8), Bunt.porzellan, rund: 7, schatten: Bunt.porzellanDunkel, licht: const Offset(-3, -4));
            c.kasten(Rect.fromLTRB(-56 + i * 5, -3, 56 - i * 5, 1), i.isEven ? Bunt.blau : Bunt.rot);
            c.block(Rect.fromLTRB(-30, 5, 30, 14), Bunt.porzellanDunkel, rund: 4);
          } else {
            tasse(c, const Offset(0, 10), 1.1, rand: Bunt.gold);
          }
        });
      }
    });
    // Eine Waage zeigt, wie eng es wird.
    final eng = neig.abs() / 0.62;
    c.block(const Rect.fromLTRB(110, 24, 290, 36), const Color(0xFF6A4418), rund: 6);
    c.kasten(const Rect.fromLTRB(170, 24, 230, 36), Bunt.gruen, 4);
    c.ball(Offset(200 + (neig / 0.62).clamp(-1.0, 1.0) * 84, 30), 12, eng > 0.6 ? Bunt.rot : Bunt.goldHell);
    if (ausgang == true) c.funkel(const Offset(262, 120), 26 * hoppla(danach * 2));
  }
}

/// Die Dame geht, wie sie will. Der Schirm geht mit.
class Schirm extends Aufgabe with Schieber {
  Schirm(super.los) : dame = eins2(los.z);
  final Gast dame;
  static Gast eins2(math.Random z) => const [0, 2, 4, 6].map((i) => gaeste[i]).toList()[z.nextInt(4)];
  double dx = 200, ziel = 200, wechsel = 0.8, nass = 0;

  @override
  Griff get griff => Griff.schieben;
  @override
  bool get durchhalten => true;
  @override
  double get dauer => 5.4;
  @override
  double get flink => 380;

  @override
  void tick(double dt, Hand h) {
    if (ausgang != false) folge(dt, h);
    if (!offen) return;
    if (t > wechsel) {
      wechsel += je(1.0, 0.8, 0.62) + z.nextDouble() * 0.4;
      ziel = zahl(80, 320);
    }
    final weg = ziel - dx, schritt = je(120.0, 165.0, 215.0) * dt;
    dx += weg.abs() < schritt ? weg : weg.sign * schritt;
    if ((x - dx).abs() > 56) nass += dt / je(0.9, 0.75, 0.6);
    if (nass >= 1) {
      klang('hand_platsch');
      schlecht();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.garten, horizont: 316);
    c.kasten(Rect.fromLTRB(ganz.left, 350, ganz.right, ganz.bottom), const Color(0xFF8D8296));
    for (var x = (ganz.left / 58).floor() * 58.0; x < ganz.right; x += 58) {
      c.kasten(Rect.fromLTRB(x + 2, 354, x + 54, 376), const Color(0xFFA197AA), 7);
      c.kasten(Rect.fromLTRB(x - 27, 380, x + 25, 402), const Color(0xFFA197AA), 7);
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    final hoch = dame.frisur == Haar.turm ? 24.0 : 0.0;
    void tropfen(bool vorn) {
      for (var i = vorn ? 0 : 1; i < 64; i += 2) {
        final rx = ganz.left + ((i * 73.0 + 31) % ganz.width), u = (t * 1.9 + i * 0.137) % 1, ry = ganz.top + u * (ganz.height + 40);
        final unterSchirm = (rx - x).abs() < 92 && ry > 116;
        if (!unterSchirm) c.strich(Offset(rx, ry), Offset(rx - 3, ry + 17), 3, Color.fromRGBO(190, 220, 245, vorn ? 0.8 : 0.45));
      }
    }

    tropfen(false);
    c.boden(Offset(dx, 392), 150);
    gast(c, dame, Offset(dx, 226 + hoch + (schwing(t, 2) * 3).abs()), gross: 0.86, miene: nass > 0.55 || ausgang == false ? Miene.streng : Miene.froh, blick: (ziel - dx).sign * 0.8, takt: t, koerper: 100);
    if (nass > 0.25) {
      for (var i = 0; i < 4; i++) {
        final u = (t * 1.2 + i * 0.25) % 1;
        c.oval(Rect.fromCenter(center: Offset(dx - 36 + i * 24, 210 + u * 60), width: 6, height: 11), const Color(0xCCBEDCF5));
      }
    }
    // Schirm, Stock und Hand.
    c.strich(Offset(x + 46, 98), Offset(x + 66, 330), 7, Bunt.holzDunkel);
    c.um(Offset(x + 40, 118), 0.05, () {
      final p = Path()
        ..moveTo(-140, 0)
        ..cubicTo(-120, -92, 70, -102, 96, 0);
      for (var i = 0; i < 4; i++) {
        p.quadraticBezierTo(96 - i * 59 - 29.5, -17, 96 - (i + 1) * 59, 0);
      }
      c.form(p..close(), Bunt.rot, schatten: dunkler(Bunt.rot), licht: const Offset(-10, -4));
      for (final s in const [-81.0, -22.0, 37.0]) {
        c.zug(Path()
          ..moveTo(-16, -72)
          ..quadraticBezierTo(s * 0.7 - 8, -46, s, -2), 2.4, dunkler(Bunt.rot, 0.3));
      }
      c.ball(const Offset(-18, -78), 6, Bunt.gold);
    });
    handschuh(c, Offset(x + 74, 332), Haltung.faust, gross: 0.8, dreh: 0.08);
    tropfen(true);
    c.block(const Rect.fromLTRB(110, 14, 290, 28), const Color(0xFF14233E), rund: 7, licht: Offset.zero);
    c.kasten(Rect.fromLTRB(113, 17, 113 + 174 * nass.clamp(0.0, 1.0), 25), const Color(0xFF7FC0EE), 4);
    if (ausgang == true) c.funkel(Offset(dx + 60, 190), 22 * hoppla(danach * 2));
  }
}

/// Die Fliege sitzt schief, und der Gast hält nicht still.
class FliegeRichten extends Aufgabe {
  FliegeRichten(super.los) : wer = los.z.nextInt(2) == 0 ? gaeste[3] : gaeste[7] {
    schief = eins(const [-1.0, 1.0]) * zahl(0.7, 1.25);
  }
  final Gast wer;
  late double schief;
  double ruhe = 0, zuckt = 1.2;

  @override
  Griff get griff => Griff.schieben;

  @override
  void zug(Offset wo, Offset weg) {
    if (offen) schief += weg.dx * 0.0085;
  }

  @override
  void tick(double dt, Hand h) {
    if (!offen) return;
    schief += h.x * dt * 1.5;
    schief = schief.clamp(-1.6, 1.6);
    if (schwer > 0 && t > zuckt) {
      zuckt += je(9, 1.7, 1.25);
      schief += eins(const [-1.0, 1.0]) * 0.34;
      klang('regung_stoff', 0.5);
    }
    ruhe = schief.abs() < 0.09 ? ruhe + dt : 0;
    if (ruhe > 0.42) {
      klang('regung_seide');
      gut();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) => zimmer(c, ganz, Zimmer.schlaf, horizont: 330);

  @override
  void male(Canvas c, Rect ganz) {
    final ok = schief.abs() < 0.09;
    gast(c, wer, Offset(200 + schwing(t, 0.5) * 3, 128), gross: 1.7, miene: ausgang == null ? Miene.ruhig : (ausgang! ? Miene.froh : Miene.streng), blick: 0, takt: t, hut: false);
    // Hilfslinie: So gehört es.
    if (ausgang != false) {
      for (final s in const [-1.0, 1.0]) {
        c.strich(Offset(200 + s * 104, 242), Offset(200 + s * 128, 242), 5, ok ? Bunt.gold : Bunt.weiss.withValues(alpha: 0.7));
      }
    }
    handschuh(c, Offset(200 + math.cos(schief) * 104, 262 + math.sin(schief) * 92), Haltung.zange, dreh: -0.95 + schief, gross: 0.95, links: true);
    handschuh(c, Offset(200 - math.cos(schief) * 104, 262 - math.sin(schief) * 92), Haltung.zange, dreh: 0.95 + schief, gross: 0.95);
    schleife(c, const Offset(200, 242), schief, 2.5, Bunt.rot);
    if (ausgang == true) {
      c.funkel(const Offset(272, 196), 26 * hoppla(danach * 2));
      c.funkel(const Offset(128, 214), 16 * hoppla(danach * 2 - 0.3));
    }
  }
}

/// Krümel für Krümel vom Tisch, bevor der nächste Gang kommt.
class Kruemel extends Aufgabe {
  Kruemel(super.los) {
    final n = je(5, 7, 9);
    var versuche = 0;
    while (reste.length < n && versuche++ < 400) {
      final p = Offset(zahl(56, 344), zahl(128, 344));
      if (reste.every((r) => (r - p).distance > 52) && (p - ort).distance > 70) reste.add(p);
    }
  }
  final reste = <Offset>[];
  final weg = <int>{};
  Offset ort = const Offset(200, 372);
  double wedel = 0;

  @override
  Griff get griff => Griff.schieben;
  @override
  double get dauer => je(5, 5.4, 5.8);

  @override
  void tick(double dt, Hand h) {
    final vorher = ort;
    if (h.x != 0 || h.y != 0) {
      ort += Offset(h.x, h.y) * (430 * dt);
    } else if (h.zeiger case final p? when !h.tasten) {
      final d = p - ort;
      ort = d.distance < 1300 * dt ? p : ort + d / d.distance * 1300 * dt;
    }
    ort = Offset(ort.dx.clamp(30, 370), ort.dy.clamp(110, 380));
    wedel += (ort - vorher).distance * 0.04;
    if (!offen) return;
    for (final (i, r) in reste.indexed) {
      if (!weg.contains(i) && (r - ort).distance < 38) {
        weg.add(i);
        klang('hand_koerner', 0.5);
      }
    }
    if (weg.length == reste.length) gut();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFFF4EADB));
    for (var x = (ganz.left / 40).floor() * 40.0; x < ganz.right; x += 40) {
      c.kasten(Rect.fromLTWH(x, ganz.top, 20, ganz.height), const Color(0x22C96A5A));
    }
    for (var y = (ganz.top / 40).floor() * 40.0; y < ganz.bottom; y += 40) {
      c.kasten(Rect.fromLTWH(ganz.left, y, ganz.width, 20), const Color(0x22C96A5A));
    }
    // Teller und Besteck am Rand.
    for (final m in const [Offset(200, 24), Offset(-30, 240), Offset(436, 236)]) {
      c.boden(m + const Offset(6, 12), 172, 1, 0.16);
      c.kreis(m, 84, Bunt.porzellanDunkel);
      c.kreis(m - const Offset(3, 3), 82, Bunt.porzellan);
      c.drawCircle(m, 70, stift(Bunt.blau, 5));
      c.drawCircle(m, 54, stift(Bunt.porzellanDunkel, 2));
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    for (final (i, r) in reste.indexed) {
      if (weg.contains(i)) continue;
      for (var k = 0; k < 4; k++) {
        final o = r + Offset(math.cos(k * 1.7 + i) * 11, math.sin(k * 1.7 + i) * 9);
        c.kreis(o + const Offset(2, 3), 6.5 - k, const Color(0x44502818));
        c.ball(o, 7.0 - k, k.isEven ? const Color(0xFFCF8B45) : const Color(0xFFE3AC68));
      }
    }
    // Die Bürste.
    c.um(ort, math.sin(wedel) * 0.3, () {
      c.boden(const Offset(6, 12), 96, 0.5, 0.2);
      for (var i = -6; i <= 6; i++) {
        c.strich(Offset(i * 6.0, 0), Offset(i * 7.0 + math.sin(wedel + i) * 3, 17), 5, i.isEven ? const Color(0xFFE8D7B4) : const Color(0xFFCDB68A));
      }
      c.block(const Rect.fromLTRB(-44, -15, 44, 5), Bunt.silber, rund: 9, schatten: Bunt.silberDunkel);
    });
    handschuh(c, ort + const Offset(12, 34), Haltung.faust, gross: 0.9, dreh: -0.12);
    if (ausgang == true) {
      for (var i = 0; i < 3; i++) {
        c.funkel(Offset(110 + i * 90, 180 + (i % 2) * 70), 22 * hoppla(danach * 2 - i * 0.15));
      }
    }
  }
}

/// Die große Uhr geht falsch, die Taschenuhr geht richtig.
class UhrStellen extends Aufgabe {
  UhrStellen(super.los) {
    soll = (z.nextInt(12)) * math.pi / 6;
    ist = soll + eins(const [-1.0, 1.0]) * zahl(1.2, 2.6);
  }
  late final double soll;
  late double ist;
  double ruhe = 0;
  static const mitte = Offset(200, 214);

  @override
  Griff get griff => Griff.schieben;

  double get fehlt => ((ist - soll + math.pi) % (2 * math.pi) + 2 * math.pi) % (2 * math.pi) - math.pi;

  @override
  void zug(Offset wo, Offset weg) {
    if (!offen) return;
    final a = wo - weg - mitte, b = wo - mitte;
    if (b.distance < 18) return;
    var d = b.direction - a.direction;
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    ist += d;
  }

  @override
  void tick(double dt, Hand h) {
    if (!offen) return;
    ist += h.x * dt * 2.6;
    if (schwer == 2) ist += dt * 0.22;
    ruhe = fehlt.abs() < 0.13 ? ruhe + dt : 0;
    if (ruhe > 0.4) {
      klang('glocke', 0.6);
      gut();
    }
  }

  void _uhr(Canvas c, Offset m, double r, double zeit, bool gross) {
    c.kreis(m, r, Bunt.weiss);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, d = Offset(math.sin(w), -math.cos(w));
      c.strich(m + d * (r * 0.84), m + d * (r * (i % 3 == 0 ? 0.68 : 0.76)), gross ? 5 : 2.4, Bunt.tinte);
    }
    final d = Offset(math.sin(zeit), -math.cos(zeit));
    c.strich(m - d * (r * 0.14), m + d * (r * 0.6), gross ? 10 : 4.5, gross ? Bunt.rot : Bunt.tinte);
    c.ball(m, gross ? 9 : 4, Bunt.gold);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.bibliothek, horizont: 372);
    c.block(const Rect.fromLTRB(92, 60, 308, 420), Bunt.holz, rund: 10);
    c.form(Path()..addPolygon(const [Offset(80, 66), Offset(200, 8), Offset(320, 66)], true), Bunt.holzHell, schatten: Bunt.holz);
    c.kreis(mitte, 98, Bunt.goldDunkel);
    c.kreis(mitte - const Offset(2, 2), 95, Bunt.gold);
  }

  @override
  void male(Canvas c, Rect ganz) {
    _uhr(c, mitte, 84, ist, true);
    final spitze = mitte + Offset(math.sin(ist), -math.cos(ist)) * 58;
    handschuh(c, spitze + const Offset(20, 74), Haltung.zeig, gross: 0.95, dreh: -0.06);
    // Die Taschenuhr daneben zeigt die richtige Zeit.
    c.zug(Path()
      ..moveTo(60, -20)
      ..cubicTo(40, 40, 70, 60, 62, 96), 4, Bunt.gold);
    c.kreis(const Offset(62, 104), 9, Bunt.goldDunkel);
    c.ball(const Offset(62, 158), 50, Bunt.gold);
    _uhr(c, const Offset(62, 158), 42, soll, false);
    if (ausgang == true) {
      for (var i = 0; i < 3; i++) {
        c.funkel(Offset(150 + i * 60, 96 - (i % 2) * 24), 20 * hoppla(danach * 2 - i * 0.12));
      }
    }
  }
}

/// Das Toupet schwebt über dem Kopf. Fallen lassen, wenn es passt.
class Toupet extends Aufgabe {
  Toupet(super.los) : phase = los.z.nextDouble();
  final double phase;
  double? fallX, fallt;
  double get kopf => 200 + (schwer == 2 ? schwing(t, 0.35) * 34 : 0);
  double get hx => fallX ?? 200 + math.sin((t * je(0.42, 0.56, 0.66) + phase) * 2 * math.pi) * 138;

  @override
  Griff get griff => Griff.tippen;

  @override
  void druck(Offset? wo) {
    if (!offen || fallX != null) return;
    fallX = hx;
    fallt = 0;
    klang('regung_seide');
  }

  @override
  void tick(double dt, Hand h) {
    if (fallt == null) return;
    fallt = fallt! + dt;
    if (offen && fallt! > 0.26) (fallX! - kopf).abs() < je(34, 28, 24) ? gut() : schlecht();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.schlaf, horizont: 340);
    c.block(const Rect.fromLTRB(76, 66, 324, 400), Bunt.gold, rund: 120, schatten: Bunt.goldDunkel);
    c.kasten(const Rect.fromLTRB(90, 80, 310, 400), const Color(0xFFA9C6DC), 108);
    c.um(const Offset(140, 190), 0.6, () => c.kasten(const Rect.fromLTRB(-12, -70, 12, 90), const Color(0x44FFFFFF), 12));
  }

  @override
  void male(Canvas c, Rect ganz) {
    const g = (haut: Color(0xFFF2B893), haar: Color(0xFFB4502A), frisur: Haar.glatze, bart: Bart.walross, hut: Kopfputz.kein, kleid: Color(0xFF446E4A), dame: false, monokel: false, brille: false, breit: 1.1);
    final u = math.min(1.0, (fallt ?? 0) / 0.26), sitzt = ausgang == true, fertig = ausgang == null || (hx - kopf).abs() < 40 ? kopf : hx;
    gast(c, g, Offset(kopf, 262), gross: 1.05, miene: ausgang == null ? Miene.ruhig : (sitzt ? Miene.froh : Miene.schreck), takt: t);
    final hy = misch(92, sitzt || fallX == null ? 204 : (fertig == kopf ? 206 : 330), u * u) + (fallt == null ? 0 : 0);
    c.um(Offset(sitzt ? kopf : hx, hy), ausgang == false ? 0.7 : (fallX == null ? schwing(t, 0.8) * 0.1 : 0), () {
      c.form(
        Path()
          ..moveTo(-62, 26)
          ..cubicTo(-78, -40, 70, -52, 62, 24)
          ..cubicTo(50, 0, 26, 6, 10, -2)
          ..cubicTo(-10, 10, -40, -4, -62, 26)
          ..close(),
        const Color(0xFFB4502A),
      );
      for (var i = -2; i <= 2; i++) {
        c.zug(Path()
          ..moveTo(i * 19.0, -20)
          ..quadraticBezierTo(i * 23.0 + 8, -10, i * 21.0, 2), 3, dunkler(const Color(0xFFB4502A), 0.3));
      }
    });
    final auf = fallX == null ? 0.0 : 1.0;
    handschuh(c, Offset(hx + 4, 4 - auf * 10), auf > 0 ? Haltung.offen : Haltung.zange, dreh: math.pi, gross: 0.95);
    if (sitzt) c.funkel(Offset(kopf + 62, 176), 24 * hoppla(danach * 2));
  }
}
