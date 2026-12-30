import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'pinsel.dart';

/// Die Motte hat Hunger, der Pelz war teuer. Glas drüber.
class Motte extends Aufgabe {
  Motte(super.los) : phase = los.z.nextDouble() * 9;
  final double phase;
  Offset hand = const Offset(200, 330);
  double? zu;
  Offset? gefangen;
  bool tasten = false;

  Offset get motte => ausgang == true ? gefangen! : _bahn(t);

  Offset _bahn(double t) {
    final s = t * je(0.8, 1.05, 1.3) + phase;
    return Offset(200 + math.sin(s * 1.7) * 104 + math.sin(s * 3.9) * 26, 196 + math.sin(s * 2.3 + 1) * 74 + math.cos(s * 5.1) * 16);
  }

  double get weite => je(50, 44, 38);

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 5;

  @override
  void druck(Offset? wo) {
    if (!offen || (zu != null && t - zu! < 0.3)) return;
    if (wo != null) hand = wo;
    zu = t;
    klang('regung_glas', 0.6);
    if ((motte - hand).distance < weite) {
      gefangen = hand;
      gut();
    }
  }

  @override
  void tick(double dt, Hand h) {
    tasten = h.tasten;
    if (offen && (h.x != 0 || h.y != 0)) hand = Offset((hand.dx + h.x * 420 * dt).clamp(40, 360), (hand.dy + h.y * 420 * dt).clamp(70, 350));
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.schlaf, horizont: 370);
    // Der Pelzmantel auf dem Bügel.
    c.strich(const Offset(200, -10), const Offset(200, 40), 6, Bunt.goldDunkel);
    c.strich(const Offset(130, 74), const Offset(200, 40), 9, Bunt.holzHell);
    c.strich(const Offset(270, 74), const Offset(200, 40), 9, Bunt.holzHell);
    const pelz = Color(0xFFB98452);
    c.form(
      Path()
        ..moveTo(140, 62)
        ..cubicTo(80, 80, 62, 200, 54, 300)
        ..lineTo(106, 306)
        ..lineTo(104, 372)
        ..lineTo(296, 372)
        ..lineTo(294, 306)
        ..lineTo(346, 300)
        ..cubicTo(338, 200, 320, 80, 260, 62)
        ..cubicTo(230, 90, 170, 90, 140, 62)
        ..close(),
      pelz,
    );
    final r = math.Random(4);
    for (var i = 0; i < 90; i++) {
      final p = Offset(100 + r.nextDouble() * 200, 100 + r.nextDouble() * 262);
      c.strich(p, p + Offset(r.nextDouble() * 6 - 3, 11), 3, i.isEven ? const Color(0xFFCB9966) : const Color(0xFFA2703F));
    }
    for (var i = 0; i < 9; i++) {
      c.ball(Offset(142 + i * 14.5, 78 + 16 * math.sin(i / 8 * math.pi)), 17, const Color(0xFFE8D2AE));
    }
    c.strich(const Offset(200, 110), const Offset(200, 368), 4, const Color(0xFF8E6036));
  }

  void _motte(Canvas c, Offset m) {
    final f = (math.sin(t * 34)).abs();
    c.um(m, math.sin(t * 5) * 0.4, () {
      for (final q in const [-1.0, 1.0]) {
        c.form(
          Path()
            ..moveTo(0, -4)
            ..cubicTo(q * 14, -26, q * (30 * f + 12), -22, q * (28 * f + 10), -2)
            ..cubicTo(q * (24 * f + 8), 14, q * 8, 14, 0, 6)
            ..close(),
          const Color(0xFFEDE3F2),
          schatten: const Color(0xFFBDAFCB),
          licht: const Offset(-3, -3),
        );
        c.strich(const Offset(0, -10), Offset(q * 9, -21), 2, const Color(0xFF7B6A86));
      }
      c.block(const Rect.fromLTRB(-5, -13, 5, 14), const Color(0xFF9A87A8), rund: 5);
      c.kreis(const Offset(-3, -9), 1.8, Bunt.tinte);
      c.kreis(const Offset(3, -9), 1.8, Bunt.tinte);
    });
  }

  @override
  void male(Canvas c, Rect ganz) {
    final m = motte;
    if (ausgang != true) {
      for (var i = 1; i < 5; i++) {
        c.kreis(_bahn(t - i * 0.09), 3.4 - i * 0.6, const Color(0x99FFFFFF));
      }
    }
    _motte(c, m + (ausgang == true ? Offset(math.sin(danach * 20) * 6, 0) : Offset.zero));
    final u = zu == null ? 0.0 : math.max(0.0, 1 - (t - zu!) * 3), drauf = ausgang == true ? 1.0 : u, o = tasten || zu != null ? hand : const Offset(200, 330);
    // Das Glas von oben.
    c.kreis(o, weite * misch(1.1, 0.96, drauf), const Color(0x4DBFE6F2));
    c.drawCircle(o, weite * misch(1.1, 0.96, drauf), stift(const Color(0xFFE6F8FF), 5));
    c.drawArc(Rect.fromCircle(center: o, radius: weite * 0.72), 3.6, 0.9, false, stift(Bunt.weiss, 6));
    handschuh(c, o + Offset(weite + 18, weite + 24), Haltung.zange, dreh: -0.75, gross: 0.9);
    if (ausgang == true) c.funkel(o + Offset(-weite, -weite), 24 * hoppla(danach * 2));
    if (ausgang == false) {
      for (final p in const [Offset(150, 190), Offset(238, 160), Offset(190, 270)]) {
        c.oval(Rect.fromCenter(center: p, width: 34, height: 27), const Color(0xFF41518C));
      }
    }
  }
}

/// Der Kronleuchter kommt herunter, solange du die Kurbel drehst. Ein Mal loslassen, dann hängt er.
class Leuchter extends Aufgabe {
  Leuchter(super.los) : ziel = 0.45 + los.z.nextDouble() * 0.35;
  final double ziel;
  double tief = 0;
  bool laeuft = false, gelaufen = false;
  double get band => je(0.075, 0.06, 0.048);

  @override
  Griff get griff => Griff.halten;
  @override
  double get dauer => 4.6;

  @override
  void druck(Offset? wo) {
    if (gelaufen || !offen) return;
    laeuft = gelaufen = true;
    klang('kette', 0.6);
  }

  @override
  void los() {
    if (!laeuft) return;
    laeuft = false;
    if (!offen) return;
    klang('hand_bremse', 0.6);
    (tief - ziel).abs() < band ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) {
    if (laeuft && offen) tief += dt * je(0.38, 0.52, 0.68);
    if (offen && tief > ziel + band * 2.4) {
      schlecht();
      klang('klirren');
    }
    if (ausgang == false && tief > ziel) tief = math.min(1.12, tief + dt * 1.6);
  }

  double hoehe(double u) => 60 + u * 240;

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 350);
    // Der Putzeimer wartet auf einer Leiter genau in der richtigen Höhe.
    final y = hoehe(ziel) + 60;
    for (final x in const [286.0, 352.0]) {
      c.strich(Offset(x, ganz.bottom), Offset(x + (x < 300 ? 14 : -14), y), 9, Bunt.holzHell);
    }
    for (var s = y + 26; s < ganz.bottom; s += 34) {
      c.strich(Offset(296, s), Offset(342, s), 7, Bunt.holz);
    }
    c.block(Rect.fromLTRB(280, y - 8, 358, y + 6), Bunt.holzHell, rund: 4, schatten: Bunt.holz);
  }

  @override
  void male(Canvas c, Rect ganz) {
    final z = hoehe(ziel), y = hoehe(tief), sauber = ausgang == true;
    // Die Magd mit dem Staubtuch steht auf der Leiter.
    gast(c, gaeste[2], Offset(319, z - 52), gross: 0.5, miene: ausgang == null ? Miene.ruhig : (sauber ? Miene.froh : Miene.schreck), blick: -1, takt: t, koerper: 90);
    c.kasten(Rect.fromLTRB(56, z - band * 240, 258, z + band * 240), const Color(0x4DF2C14E), 6);
    for (var x = 60.0; x < 256; x += 22) {
      c.strich(Offset(x, z), Offset(x + 10, z), 4, Bunt.gold);
    }
    // Die Kette.
    for (var k = ganz.top - 10; k < y - 34; k += 15) {
      c.drawOval(Rect.fromCenter(center: Offset(156, k + 7), width: 9, height: 15), stift(Bunt.goldDunkel, 3.4));
    }
    final schwank = laeuft ? schwing(t, 1.2) * 0.02 : schwing(danach, 1.4) * 0.07 * math.max(0, 1 - danach);
    c.um(Offset(156, y - 34), schwank, () {
      c.ball(const Offset(0, 6), 12, Bunt.gold, schatten: Bunt.goldDunkel);
      c.block(const Rect.fromLTRB(-6, 6, 6, 58), Bunt.gold, rund: 5, schatten: Bunt.goldDunkel);
      c.ball(const Offset(0, 62), 14, Bunt.gold, schatten: Bunt.goldDunkel);
      for (final q in const [-1.0, 1.0]) {
        for (final (w, h) in const [(84.0, 28.0), (46.0, 18.0)]) {
          c.zug(Path()
            ..moveTo(0, 56)
            ..cubicTo(q * w * 0.5, 74, q * w, 66, q * w, h), 7, Bunt.goldDunkel);
          c.block(Rect.fromLTRB(q * w - 6, h - 24, q * w + 6, h), const Color(0xFFFFF2D6), rund: 3);
          c.schein(Offset(q * w, h - 34), 22, const Color(0x88FFD27A));
          c.oval(Rect.fromCenter(center: Offset(q * w, h - 34), width: 9, height: 18), const Color(0xFFFFD45E));
          for (var i = 0; i < 2; i++) {
            c.flaeche(Path()..addPolygon([Offset(q * w * 0.8 + i * 9 - 6, 68), Offset(q * w * 0.8 + i * 9 - 1, 78), Offset(q * w * 0.8 + i * 9 - 6, 90), Offset(q * w * 0.8 + i * 9 - 11, 78)], true), const Color(0xFFD5F1FA));
          }
        }
      }
      if (sauber) {
        for (var i = 0; i < 4; i++) {
          c.funkel(Offset(-80 + i * 54, 40 + (i % 2) * 36), 18 * hoppla(danach * 2 - i * 0.15));
        }
      }
    });
    // Die Kurbel.
    c.block(const Rect.fromLTRB(20, 270, 66, 346), Bunt.silberDunkel, rund: 8);
    final w = tief * 26;
    c.strich(const Offset(43, 306), Offset(43 + math.cos(w) * 28, 306 + math.sin(w) * 28), 9, Bunt.silber);
    c.ball(Offset(43 + math.cos(w) * 28, 306 + math.sin(w) * 28), 9, Bunt.rot);
    handschuh(c, Offset(47 + math.cos(w) * 28, 342 + math.sin(w) * 28), Haltung.faust, gross: 0.78);
  }
}

/// Der Gong will genau in der Mitte getroffen werden.
class Gong extends Aufgabe {
  Gong(super.los) : phase = los.z.nextDouble();
  final double phase;
  double? schlag;
  double get lage => schlag ?? math.sin((t * je(0.5, 0.7, 0.92) + phase) * 2 * math.pi);

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 4.6;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    schlag = lage;
    if (schlag!.abs() < je(0.24, 0.2, 0.17)) {
      klang('gong');
      gut();
    } else {
      klang('scheppern');
      schlecht();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.halle, horizont: 336);
    c.block(const Rect.fromLTRB(52, 50, 72, 372), Bunt.holzDunkel, rund: 6);
    c.block(const Rect.fromLTRB(328, 50, 348, 372), Bunt.holzDunkel, rund: 6);
    c.block(const Rect.fromLTRB(36, 40, 364, 60), Bunt.holzDunkel, rund: 8);
    c.block(const Rect.fromLTRB(34, 362, 90, 380), Bunt.holzDunkel, rund: 6);
    c.block(const Rect.fromLTRB(310, 362, 366, 380), Bunt.holzDunkel, rund: 6);
  }

  @override
  void male(Canvas c, Rect ganz) {
    final beb = ausgang == true ? schwing(danach, 11) * 7 * math.max(0, 1 - danach) : 0.0, m = Offset(200 + beb, 188);
    c.strich(const Offset(150, 58), Offset(150 + beb, 96), 4, Bunt.rot);
    c.strich(const Offset(250, 58), Offset(250 + beb, 96), 4, Bunt.rot);
    if (ausgang == true) {
      for (var i = 0; i < 4; i++) {
        final u = (danach * 1.6 + i * 0.25) % 1;
        c.drawCircle(m, 104 + u * 120, stift(Bunt.goldHell.withValues(alpha: 0.7 * (1 - u)), 6));
      }
    }
    c.ball(m, 106, Bunt.gold, schatten: Bunt.goldDunkel);
    c.drawCircle(m, 88, stift(Bunt.goldDunkel, 4));
    c.kreis(m, 40, Bunt.goldHell);
    c.drawCircle(m, 40, stift(Bunt.goldDunkel, 4));
    // Der Zielbalken unten und der Klöppel darüber.
    final x = 200 + lage * 128;
    c.block(const Rect.fromLTRB(60, 322, 340, 340), const Color(0xFF3B1524), rund: 9, licht: Offset.zero);
    final b = je(0.24, 0.2, 0.17) * 128;
    c.kasten(Rect.fromLTRB(200 - b, 324, 200 + b, 338), Bunt.gruen, 7);
    c.ball(Offset(x, 331), 12, Bunt.weiss, schatten: Bunt.porzellanDunkel);
    final hin = schlag == null ? 0.0 : math.sin(math.min(1, danach * 5) * math.pi * 0.5), ziel = Offset(200 + lage * 128, 188);
    c.um(Offset.lerp(Offset(x + 40, 250), ziel + const Offset(26, 30), hin)!, -0.5, () {
      c.block(const Rect.fromLTRB(-6, -20, 6, 90), Bunt.holzHell, rund: 5);
      c.ball(const Offset(0, -34), 25, Bunt.rot);
      handschuh(c, const Offset(2, 104), Haltung.faust, gross: 0.85);
    });
    if (ausgang == false) {
      c.um(ziel + const Offset(0, -20), 0, () {
        for (var i = 0; i < 5; i++) {
          final w = -2.6 + i * 0.5;
          c.strich(Offset(math.cos(w) * 34, math.sin(w) * 34), Offset(math.cos(w) * 54, math.sin(w) * 54), 5, Bunt.weiss);
        }
      });
    }
  }
}

/// Sturm drückt, du drückst zurück.
class Fenster extends Aufgabe {
  Fenster(super.los);
  double zu = 0.25;
  int _seite = 0;

  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => 5;

  void _schieb(double um) {
    if (!offen) return;
    zu = math.min(1, zu + um);
    if (zu >= 1) {
      klang('ding_fenster');
      gut();
    }
  }

  @override
  void zug(Offset wo, Offset weg) {
    if (weg.dy > 0) _schieb(weg.dy / je(560, 640, 740));
  }

  @override
  void druck(Offset? wo) {
    if (wo == null) _schieb(je(0.13, 0.115, 0.1));
  }

  @override
  void wisch(Seite s) {
    if (s == Seite.runter || (s.x != 0 && s.x != _seite)) {
      _seite = s.x.toInt();
      _schieb(je(0.13, 0.115, 0.1));
    }
  }

  @override
  void tick(double dt, Hand h) {
    if (offen) zu = math.max(0.05, zu - dt * je(0.12, 0.2, 0.27) * (1 + schwing(t, 0.7) * 0.5));
    if (ausgang == false) zu = math.max(0, zu - dt * 1.4);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.bibliothek, horizont: 350);
  }

  @override
  void male(Canvas c, Rect ganz) {
    const f = Rect.fromLTRB(92, 40, 308, 300);
    c.verlauf(f, const [Color(0xFF26305A), Color(0xFF58658E)]);
    c.save();
    c.clipRect(f);
    for (var i = 0; i < 22; i++) {
      final u = (t * 2.1 + i * 0.217) % 1, x = 80 + (i * 47.0) % 250;
      c.strich(Offset(x + u * 60, 30 + u * 290), Offset(x + u * 60 - 7, 10 + u * 290), 3, const Color(0xAABEDCF5));
    }
    final b = schwing(t, 0.9) * 10;
    c.zug(Path()
      ..moveTo(300, 310)
      ..quadraticBezierTo(270, 230, 220 + b, 180), 9, const Color(0xFF1B2140));
    c.zug(Path()
      ..moveTo(272, 240)
      ..quadraticBezierTo(240, 230, 210 + b, 236), 6, const Color(0xFF1B2140));
    c.restore();
    // Was das Wetter hereinträgt.
    if (zu < 0.98) {
      for (var i = 0; i < 6; i++) {
        final u = (t * 0.9 + i * 0.17) % 1, y = misch(300, 330, u) - math.sin(u * 3) * 90;
        c.um(Offset(misch(200, i.isEven ? 420 : -30, u), y), u * 9 + i, () => i % 3 == 0 ? c.form(Path()..addOval(const Rect.fromLTRB(-11, -5, 11, 5)), Bunt.gruen) : c.block(const Rect.fromLTRB(-12, -9, 12, 9), Bunt.weiss, rund: 2, schatten: Bunt.porzellanDunkel));
      }
    }
    c.drawRect(f, stift(Bunt.weiss, 14, rund: false));
    // Der bewegliche Flügel.
    final y = misch(-190, 40, zu);
    c.save();
    c.clipRect(const Rect.fromLTRB(80, 34, 320, 310));
    c.kasten(Rect.fromLTRB(99, y, 301, y + 254), const Color(0x558FC4DE));
    c.drawRect(Rect.fromLTRB(104, y + 5, 296, y + 249), stift(Bunt.porzellan, 13, rund: false));
    c.strich(Offset(200, y + 8), Offset(200, y + 246), 8, Bunt.porzellan);
    c.strich(Offset(108, y + 126), Offset(292, y + 126), 8, Bunt.porzellan);
    c.restore();
    c.block(const Rect.fromLTRB(76, 298, 324, 318), Bunt.weiss, rund: 4, schatten: Bunt.porzellanDunkel);
    for (final (q, x) in const [(-1.0, 78.0), (1.0, 322.0)]) {
      final weh = zu < 1 ? (schwing(t, 1.1) * 18 + 34) * (1 - zu * 0.6) : 0.0;
      c.form(
        Path()
          ..moveTo(x - q * 14, 26)
          ..lineTo(x + q * 30, 26)
          ..cubicTo(x + q * (34 + weh), 140, x + q * (20 + weh * 1.6), 220, x + q * (26 + weh * 2), 330)
          ..lineTo(x - q * 16 + q * weh, 330)
          ..cubicTo(x - q * 20, 220, x + q * 4, 130, x - q * 14, 26)
          ..close(),
        Bunt.rot,
      );
    }
    c.block(const Rect.fromLTRB(46, 14, 354, 30), Bunt.gold, rund: 8, schatten: Bunt.goldDunkel);
    final hy = math.max(70.0, y + 262);
    handschuh(c, Offset(150, hy + 44), Haltung.offen, gross: 0.92, links: true);
    handschuh(c, Offset(250, hy + 44), Haltung.offen, gross: 0.92);
    if (ausgang == true) c.funkel(const Offset(276, 84), 26 * hoppla(danach * 2));
  }
}

/// Der Toast fliegt, und die Marmelade will nach unten.
class Toast extends Aufgabe {
  Toast(super.los) : dreher = los.z.nextDouble() * 2;
  final double dreher;
  double? fang;

  /// Drehung des Brots, null heißt Marmelade oben.
  double get dreh => (fang ?? t) * je(3.0, 4.0, 5.2) + dreher;
  double get daneben => ((dreh + math.pi) % (2 * math.pi) - math.pi).abs();

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 5;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    fang = t;
    klang('regung_geschirr');
    daneben < je(0.62, 0.52, 0.45) ? gut() : schlecht();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.kueche, horizont: 300);
    tisch(c, ganz, 346, decke: const Color(0xFF59B0A8));
    c.block(const Rect.fromLTRB(262, 262, 372, 338), Bunt.silber, rund: 18, schatten: Bunt.silberDunkel);
    c.kasten(const Rect.fromLTRB(282, 258, 352, 268), Bunt.tinte, 4);
    c.block(const Rect.fromLTRB(366, 284, 382, 296), Bunt.tinte, rund: 4);
  }

  @override
  void male(Canvas c, Rect ganz) {
    final u = fang == null ? 0.0 : math.min(1.0, danach * 5), y = misch(130 + schwing(t, 0.45) * 26, 268, u * u), w = ausgang == true ? 0.0 : (ausgang == false ? math.pi : dreh);
    // Teller und Hand.
    handschuh(c, const Offset(150, 336), Haltung.flach, gross: 1.05);
    c.block(const Rect.fromLTRB(68, 282, 232, 296), Bunt.porzellan, rund: 8, schatten: Bunt.porzellanDunkel);
    c.kasten(const Rect.fromLTRB(74, 287, 226, 290), Bunt.blau);
    if (fang == null) {
      for (var i = 0; i < 2; i++) {
        final q = i == 0 ? -1.0 : 1.0;
        c.drawArc(Rect.fromCircle(center: Offset(150, y), radius: 76), q * 0.9 + (i == 0 ? math.pi : 0) - 0.35, 0.7, false, stift(const Color(0x99FFFFFF), 5));
      }
    }
    c.um(Offset(150, y), w, () {
      c.block(const Rect.fromLTRB(-54, -8, 54, 14), const Color(0xFFC98650), rund: 6, schatten: Bunt.holz);
      c.block(const Rect.fromLTRB(-50, -12, 50, 2), const Color(0xFFF3D9A6), rund: 5, licht: const Offset(-2, -4));
      c.form(
        Path()
          ..moveTo(-44, -10)
          ..cubicTo(-46, -26, -20, -30, -6, -24)
          ..cubicTo(10, -32, 44, -28, 44, -10)
          ..close(),
        const Color(0xFFC4263C),
        schatten: const Color(0xFF8E1730),
      );
      c.ball(const Offset(-18, -22), 7, const Color(0xFFE2465A));
      c.ball(const Offset(16, -23), 8, const Color(0xFFE2465A));
    });
    if (ausgang == false) {
      c.oval(Rect.fromCenter(center: const Offset(150, 288), width: 60 + math.min(1.0, danach * 2) * 80, height: 15), const Color(0xFFC4263C));
      for (var i = 0; i < 6; i++) {
        final v = math.min(1.0, danach * 2.2);
        c.kreis(Offset(150 + (i - 2.5) * 44 * v, 270 - math.sin(v * 3.1) * (40 + i * 6)), 7, const Color(0xFFC4263C));
      }
    }
    if (ausgang == true) c.funkel(const Offset(214, 238), 26 * hoppla(danach * 2));
  }
}

/// Hüte aus der Entfernung an den Haken werfen. Das spart Wege.
class Hutwurf extends Aufgabe {
  Hutwurf(super.los) : haken = 90 + los.z.nextDouble() * 220, phase = los.z.nextDouble();
  final double haken, phase;
  double? wurf;
  double get zielX => wurf ?? 200 + math.sin((t * je(0.44, 0.58, 0.74) + phase) * 2 * math.pi) * 146;

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 4.8;

  @override
  void druck(Offset? wo) {
    if (!offen || wurf != null) return;
    wurf = zielX;
    _seit = 0;
    klang('regung_stoff');
  }

  double _seit = 0;

  @override
  void tick(double dt, Hand h) {
    if (wurf == null) return;
    _seit += dt;
    if (offen && _seit > 0.42) {
      final ok = (wurf! - haken).abs() < je(32, 27, 23);
      klang(ok ? 'erfolg' : 'pech', 0.5);
      ok ? gut() : schlecht();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.treppe, horizont: 320);
    c.block(Rect.fromLTRB(ganz.left - 10, 96, ganz.right + 10, 116), Bunt.holzDunkel, rund: 0);
    c.zug(Path()
      ..moveTo(haken, 106)
      ..lineTo(haken, 132)
      ..quadraticBezierTo(haken, 152, haken + 16, 146), 9, Bunt.gold);
    c.ball(Offset(haken + 18, 144), 7, Bunt.gold);
    c.ball(Offset(haken, 106), 9, Bunt.goldDunkel);
  }

  void _hut(Canvas c, Offset m, double dreh, double g) => c.um(m, dreh, gross: g, () {
    c.block(const Rect.fromLTRB(-30, -64, 30, 0), Bunt.frack, rund: 6, schatten: Bunt.frackDunkel);
    c.kasten(const Rect.fromLTRB(-30, -18, 30, -6), Bunt.rot);
    c.block(const Rect.fromLTRB(-50, -5, 50, 6), Bunt.frack, rund: 6, schatten: Bunt.frackDunkel);
  });

  @override
  void male(Canvas c, Rect ganz) {
    final x = zielX, u = math.min(1.0, _seit / 0.42);
    if (wurf == null) {
      for (var i = 1; i < 8; i++) {
        final s = i / 8;
        c.kreis(Offset(misch(200, x, s), misch(320, 148, s) - math.sin(s * math.pi) * 60), 5, Bunt.weiss.withValues(alpha: 0.85 - s * 0.4));
      }
      c.drawCircle(Offset(x, 140), 23, stift(Bunt.weiss, 5));
    }
    if (ausgang == true) {
      _hut(c, Offset(haken + 2, 152), schwing(danach, 1.6) * 0.3 * math.max(0, 1 - danach), 0.92);
      c.funkel(Offset(haken + 50, 90), 26 * hoppla(danach * 2));
    } else if (ausgang == false) {
      _hut(c, Offset(x + danach * 30, math.min(330, 150 + danach * danach * 700)), danach * 3, 0.92);
    } else if (wurf != null) {
      _hut(c, Offset(misch(200, x, u), misch(300, 150, u) - math.sin(u * math.pi) * 70), u * 6.28, misch(1.2, 0.92, u));
    } else {
      _hut(c, const Offset(200, 292), schwing(t, 1) * 0.05, 1.2);
    }
    handschuh(c, Offset(206, 352 - (wurf != null ? math.sin(math.min(1, _seit * 4) * math.pi) * 40 : 0)), wurf == null ? Haltung.zange : Haltung.offen, gross: 1.05);
  }
}

/// „Der Butler war’s!“ Der Finger sucht dich. Duck dich, wenn er kommt.
class Finger extends Aufgabe {
  Finger(super.los) {
    var w = 1.0 + z.nextDouble() * 0.6;
    for (var i = 0; i < je(1, 2, 3); i++) {
      kommt.add(w);
      w += je(1.6, 1.4, 1.1) + z.nextDouble() * 0.4;
    }
  }
  final kommt = <double>[];
  double duckt = 0;
  bool unten = false;
  double get vorlauf => je(0.6, 0.48, 0.4);

  /// Minus eins bis eins: Der Finger zeigt auf dich, wenn er null ist.
  double get richtung {
    for (final k in kommt) {
      if (t > k - vorlauf && t < k + 0.8) {
        final u = (t - k + vorlauf) / vorlauf;
        return u < 1 ? misch(0.9, 0, weich(u)) : misch(0, -0.9, weich((t - k - 0.3) * 2));
      }
    }
    return 0.75 + schwing(t, 0.5) * 0.15;
  }

  bool get zeigt => kommt.any((k) => t >= k && t < k + 0.3);

  /// Unten bleiben gilt nicht: Wer zu lange hockt, fällt auf.
  double hocke = 0;

  @override
  Griff get griff => Griff.halten;
  @override
  bool get durchhalten => true;
  @override
  double get dauer => kommt.last + 1.2;

  @override
  void druck(Offset? wo) => unten = true;
  @override
  void los() => unten = false;

  @override
  void tick(double dt, Hand h) {
    final will = unten || h.y > 0;
    duckt += ((will ? 1 : 0) - duckt) * math.min(1, dt * 20);
    if (!offen) return;
    hocke = will ? hocke + dt : 0;
    if ((zeigt && duckt < 0.6) || hocke > 1.5) {
      klang('knall', 0.5);
      schlecht();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 310);
    rahmen(c, const Rect.fromLTWH(262, 60, 84, 104), () {
      c.kasten(const Rect.fromLTWH(262, 60, 84, 104), const Color(0xFF6B4058));
      gast(c, gaeste[0], const Offset(304, 128), gross: 0.42);
    });
  }

  @override
  void male(Canvas c, Rect ganz) {
    final ab = duckt * 120, erwischt = ausgang == false;
    c.um(Offset(200, 214 + ab), 0, () {
      const haut = Color(0xFFF2C6A4);
      c.form(
        Path()
          ..moveTo(-24, 52)
          ..cubicTo(-40, 64, -86, 66, -92, 118)
          ..lineTo(-106, 640)
          ..lineTo(106, 640)
          ..lineTo(92, 118)
          ..cubicTo(86, 66, 40, 64, 24, 52)
          ..close(),
        Bunt.frack,
        schatten: Bunt.frackDunkel,
      );
      c.flaeche(Path()..addPolygon(const [Offset(-26, 54), Offset(26, 54), Offset(0, 132)], true), Bunt.weiss);
      c.block(const Rect.fromLTRB(-16, 26, 16, 64), dunkler(haut, 0.2), rund: 12);
      c.form(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-45, -52, 45, 54), const Radius.circular(42))), haut);
      c.form(Path()..addArc(const Rect.fromLTRB(-49, -58, 48, 40), math.pi * 0.98, math.pi * 1.04), const Color(0xFF3A3340));
      for (final q in const [-1.0, 1.0]) {
        c.oval(Rect.fromCenter(center: Offset(q * 18, 0), width: erwischt ? 21 : 16, height: erwischt ? 25 : 18), Bunt.weiss);
        c.kreis(Offset(q * 18 + richtung * 5, erwischt ? 0 : -1), 4.4, Bunt.tinte);
      }
      c.form(Path()..addOval(const Rect.fromLTRB(-8, 8, 10, 23)), dunkler(haut, 0.12));
      erwischt ? c.oval(const Rect.fromLTRB(-9, 28, 9, 46), const Color(0xFF6A1F2A)) : c.strich(const Offset(-10, 36), const Offset(10, 36), 4, const Color(0xFF9A5C48));
      schleife(c, const Offset(0, 68), 0, 1.05, Bunt.weiss);
    });
    // Ein Sofa zum Dahinterducken.
    c.block(const Rect.fromLTRB(20, 300, 380, 470), const Color(0xFF9B3A5E), rund: 34);
    c.block(const Rect.fromLTRB(-14, 322, 64, 480), const Color(0xFFB04870), rund: 30);
    c.block(const Rect.fromLTRB(336, 322, 414, 480), const Color(0xFFB04870), rund: 30);
    for (var i = 0; i < 5; i++) {
      c.ball(Offset(100 + i * 50, 344), 5, Bunt.gold);
    }
    // Der große Zeigefinger.
    final r = richtung, m = Offset(200 + r * 260, 96 - r.abs() * 30);
    c.um(m, math.pi + r * 0.5, () => handschuh(c, const Offset(0, 24), Haltung.zeig, gross: 1.6, arm: 340));
    if (erwischt) {
      c.um(const Offset(200, 210), 0, () {
        for (var i = 0; i < 10; i++) {
          final w = i * math.pi / 5 + 0.2;
          c.strich(Offset(math.cos(w) * 86, math.sin(w) * 86), Offset(math.cos(w) * 116, math.sin(w) * 116), 8, Bunt.goldHell);
        }
      });
    }
    if (ausgang == true) c.funkel(const Offset(286, 200), 24 * hoppla(danach * 2));
  }
}

/// Rühren, rundherum, bis nichts mehr klumpt.
class Suppe extends Aufgabe {
  Suppe(super.los);
  double winkel = -1.6, gedreht = 0;
  static const mitte = Offset(200, 214);
  double get soll => je(3.0, 4.2, 5.4) * 2 * math.pi;
  Seite? _letzte;

  @override
  Griff get griff => Griff.wischen;
  @override
  double get dauer => je(4.8, 5, 5.2);

  void _dreh(double um) {
    if (!offen) return;
    winkel += um;
    final vorher = gedreht;
    gedreht += um.abs();
    if ((gedreht / 6.28).floor() != (vorher / 6.28).floor()) klang('ruehren', 0.6);
    if (gedreht >= soll) gut();
  }

  @override
  void zug(Offset wo, Offset weg) {
    final a = wo - weg - mitte, b = wo - mitte;
    if (a.distance < 14 || b.distance < 14) return;
    var d = b.direction - a.direction;
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    _dreh(d);
  }

  /// Mit Pfeilen: immer im Kreis, jede neue Richtung eine Vierteldrehung.
  @override
  void wisch(Seite s) {
    if (s == _letzte) return;
    _letzte = s;
    _dreh(math.pi / 2);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFF7FA9A8));
    for (var y = (ganz.top / 60).floor() * 60.0; y < ganz.bottom; y += 60) {
      for (var x = (ganz.left / 60).floor() * 60.0; x < ganz.right; x += 60) {
        c.kasten(Rect.fromLTWH(x + 2, y + 2, 56, 56), const Color(0xFF8DB6B4), 5);
      }
    }
    c.boden(const Offset(210, 232), 350, 1, 0.22);
    c.block(const Rect.fromLTRB(-4, 188, 60, 240), Bunt.silberDunkel, rund: 14);
    c.block(const Rect.fromLTRB(340, 188, 404, 240), Bunt.silberDunkel, rund: 14);
    c.ball(mitte, 156, Bunt.silber, schatten: Bunt.silberDunkel);
    c.kreis(mitte, 138, const Color(0xFF6D7892));
  }

  @override
  void male(Canvas c, Rect ganz) {
    final fertig = math.min(1.0, gedreht / soll);
    const m = mitte;
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: m, radius: 132)));
    final f = Color.lerp(const Color(0xFFC07F3A), const Color(0xFFF0A93C), fertig)!;
    c.kreis(m, 132, f);
    for (var i = 0; i < 3; i++) {
      final p = Path();
      for (var k = 0; k < 34; k++) {
        final w = winkel - k * 0.16 + i * 2.1, r = 24 + k * 3.1;
        final o = m + Offset(math.cos(w) * r, math.sin(w) * r);
        k == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c.zug(p, 7, heller(f, 0.25));
    }
    for (var i = 0; i < 14; i++) {
      if (i / 14 < fertig) continue;
      final w = winkel * 0.7 + i * 1.9, r = 34 + (i * 37) % 86;
      c.ball(m + Offset(math.cos(w) * r, math.sin(w) * r), 15 - i % 4 * 2, const Color(0xFFE9D3A0));
    }
    for (var i = 0; i < 6; i++) {
      final w = winkel * 0.8 + i * 1.05, r = 60.0 + (i % 3) * 24;
      c.ball(m + Offset(math.cos(w) * r, math.sin(w) * r), 8, i.isEven ? Bunt.rot : Bunt.gruen);
    }
    c.restore();
    // Der Löffel.
    final o = m + Offset(math.cos(winkel) * 82, math.sin(winkel) * 82);
    c.um(o, 0.5, () {
      c.block(const Rect.fromLTRB(-8, -8, 8, 150), Bunt.holzHell, rund: 8, schatten: Bunt.holz);
      c.form(Path()..addOval(const Rect.fromLTRB(-22, -34, 22, 18)), Bunt.holzHell, schatten: Bunt.holz);
      handschuh(c, const Offset(4, 118), Haltung.faust, gross: 0.9);
    });
    // Wie weit noch.
    c.drawArc(Rect.fromCircle(center: m, radius: 147), -math.pi / 2, 2 * math.pi * fertig, false, stift(Bunt.gruen, 9));
    if (ausgang == true) {
      for (var i = 0; i < 3; i++) {
        c.funkel(m + Offset(-70 + i * 70, -60 + (i % 2) * 50), 26 * hoppla(danach * 2 - i * 0.15));
      }
    }
  }
}

/// Über den Flur, solange der Hausherr schläft.
class Zehenspitzen extends Aufgabe {
  Zehenspitzen(super.los) {
    var w = 0.9 + z.nextDouble() * 0.5;
    while (w < dauer) {
      final lang = je(0.65, 0.62, 0.6);
      wach.add((von: w, bis: w + lang));
      w += lang + je(1.5, 1.35, 1.2) + z.nextDouble() * 0.5;
    }
  }
  final wach = <({double von, double bis})>[];
  bool geht = false;
  double x = 0;
  double get warnung => je(0.5, 0.42, 0.34);
  bool get schaut => wach.any((w) => t >= w.von + warnung && t < w.bis + warnung);
  bool get zuckt => wach.any((w) => t >= w.von && t < w.von + warnung);

  @override
  Griff get griff => Griff.halten;
  @override
  double get dauer => 7;

  @override
  void druck(Offset? wo) => geht = true;
  @override
  void los() => geht = false;

  @override
  void tick(double dt, Hand h) {
    final laeuft = geht || h.x > 0;
    if (!offen) return;
    if (laeuft) {
      final vorher = (x * 9).floor();
      x += dt / je(2.6, 2.8, 2.9);
      if ((x * 9).floor() != vorher) klang('gang_socke', 0.5);
      if (schaut) {
        klang('diele');
        return schlecht();
      }
    }
    if (x >= 1) gut();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.schlaf, horizont: 290);
    c.block(const Rect.fromLTRB(312, 120, 420, 340), Bunt.holz, rund: 4);
    c.kasten(const Rect.fromLTRB(324, 132, 420, 336), const Color(0xFFFFDFA0));
    // Der Ohrensessel von vorn.
    c.boden(const Offset(200, 250), 190);
    c.block(const Rect.fromLTRB(118, 60, 282, 250), const Color(0xFF8E3546), rund: 40);
    c.block(const Rect.fromLTRB(104, 150, 146, 254), const Color(0xFFA83F4C), rund: 20);
    c.block(const Rect.fromLTRB(254, 150, 296, 254), const Color(0xFFA83F4C), rund: 20);
  }

  @override
  void male(Canvas c, Rect ganz) {
    final guckt = schaut || ausgang == false;
    c.save();
    c.clipRect(Rect.fromLTRB(ganz.left, ganz.top, ganz.right, 262));
    gast(c, gaeste[1], Offset(200, 142 + (guckt ? -6 : schwing(t, 0.35) * 3)), gross: 0.86, miene: ausgang == false ? Miene.streng : (guckt ? Miene.schreck : Miene.schlaf), blick: (misch(20, 340, x) - 200) / 160, koerper: 60);
    c.restore();
    if (!guckt) {
      for (var i = 0; i < 2; i++) {
        final u = (t * 0.5 + i * 0.5) % 1;
        if (!zuckt) schrift(c, 'Z', Offset(262 + u * 34, 92 - u * 70), 20 + u * 16, Bunt.weiss.withValues(alpha: 0.9), plakat: true);
      }
    }
    if (zuckt) schrift(c, '?', Offset(276 + schwing(t, 6) * 3, 62), 54, Bunt.gold, plakat: true);
    if (guckt) schrift(c, '!', const Offset(276, 62), 58, ausgang == false ? Bunt.rot : Bunt.gold, plakat: true);
    // Der Butler auf Socken.
    final bx = misch(24, 344, x), lauf = (geht && offen) ? schwing(x * 9) : 0.0;
    c.boden(Offset(bx, 382), 90);
    c.um(Offset(bx, 372), 0, gross: 0.92, () {
      for (final q in const [-1.0, 1.0]) {
        c.um(Offset(q * 6, -92), lauf * q * 0.4, () {
          c.block(const Rect.fromLTRB(-9, 0, 9, 82), q < 0 ? Bunt.frackDunkel : Bunt.frack, rund: 7);
          c.block(const Rect.fromLTRB(-9, 74, 24, 90), q < 0 ? const Color(0xFFC83E38) : Bunt.rot, rund: 8);
        });
      }
      c.um(const Offset(0, -92), 0.12 + lauf.abs() * 0.04, () {
        c.block(const Rect.fromLTRB(-26, -100, 26, 8), Bunt.frack, rund: 20, schatten: Bunt.frackDunkel);
        c.form(Path()..addPolygon(const [Offset(7, -96), Offset(26, -86), Offset(24, -40), Offset(12, -46)], true), Bunt.weiss);
        c.strich(const Offset(-4, -78), Offset(40, -92 + lauf * 5), 17, heller(Bunt.frack, 0.1));
        c.ball(Offset(48, -95 + lauf * 5), 11, Bunt.handschuh, schatten: Bunt.naht);
        c.form(
          Path()
            ..addOval(const Rect.fromLTRB(-24, -158, 28, -102))
            ..addOval(const Rect.fromLTRB(22, -135, 38, -122)),
          const Color(0xFFF2C6A4),
        );
        c.form(Path()..addArc(const Rect.fromLTRB(-27, -162, 30, -106), math.pi * 0.86, math.pi * 0.98), const Color(0xFF3A3340), licht: const Offset(-3, -3));
        ausgang == false ? c.kreis(const Offset(16, -130), 4.6, Bunt.tinte) : c.strich(const Offset(12, -130), const Offset(20, -130), 4, Bunt.tinte);
        schleife(c, const Offset(14, -96), 0.2, 0.6, Bunt.weiss);
      });
    });
    c.block(const Rect.fromLTRB(20, 390, 380, 397), const Color(0x66140A24), rund: 3, licht: Offset.zero);
    c.kasten(Rect.fromLTRB(20, 390, 20 + 360 * math.min(1, x), 397), Bunt.gold, 3);
    if (ausgang == true) c.funkel(const Offset(350, 180), 26 * hoppla(danach * 2));
  }
}

/// Jemand kommt mit einem Turm aus Schachteln. Die Tür geht nicht von allein auf.
class Tuer extends Aufgabe {
  Tuer(super.los) : start = 0.4 + los.z.nextDouble() * 1.0;
  final double start;
  double auf = 0;
  double? gedrueckt;
  double get tempo => je(150, 200, 255);

  /// Wo der Gast ist; die Tür steht bei 250.
  double get x => -70 + math.max(0, (ausgang == false ? _halt ?? t : t) - start) * tempo;
  double? _halt;

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => start + 420 / tempo + 0.4;

  @override
  void druck(Offset? wo) {
    if (!offen || gedrueckt != null) return;
    gedrueckt = t;
    klang('tuer');
  }

  /// Die Tür fällt nach einer Weile wieder zu, darum nicht zu früh.
  bool get steht => gedrueckt != null && t - gedrueckt! > 0.12 && t - gedrueckt! < je(1.25, 0.95, 0.75);

  @override
  void tick(double dt, Hand h) {
    auf += ((steht ? 1 : 0) - auf) * math.min(1, dt * 14);
    if (!offen) return;
    if (x > 196 && x < 270 && !steht) {
      _halt = t;
      klang('hand_kiste');
      schlecht();
    }
    if (x > 292) gut();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.halle, horizont: 320);
    c.block(const Rect.fromLTRB(238, 52, 262, 376), Bunt.goldDunkel, rund: 0);
    c.kasten(Rect.fromLTRB(262, ganz.top, ganz.right, 320), const Color(0xFF41518C));
    for (var x = 262.0; x < ganz.right; x += 50) {
      c.kasten(Rect.fromLTRB(x + 14, ganz.top, x + 34, 320), const Color(0xFF4F609E));
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    void leute() {
      final gx = x, wipp = (schwing(t, 2.2) * 5).abs(), s = schwing(t, 2.2), platz = ausgang == false ? danach : 0.0;
      c.boden(Offset(gx - 10, 372), 110);
      for (final q in const [-1.0, 1.0]) {
        c.um(Offset(gx - 12 + q * 11, 288), platz > 0 ? 0 : s * q * 0.3, () {
          c.block(const Rect.fromLTRB(-12, 0, 12, 72), const Color(0xFF39405E), rund: 8);
          c.block(const Rect.fromLTRB(-12, 66, 28, 84), Bunt.tinte, rund: 8);
        });
      }
      c.block(Rect.fromLTRB(gx - 54, 192 - wipp, gx + 26, 300 - wipp), gaeste[7].kleid, rund: 26);
      gast(c, gaeste[7], Offset(gx - 14, 160 - wipp), gross: 0.62, miene: platz > 0 ? Miene.schreck : Miene.ruhig, blick: 1, koerper: 0);
      const farben = [Bunt.rosa, Color(0xFF59B0A8), Bunt.gold, Color(0xFFB79AE0), Bunt.weiss];
      for (var i = 0; i < 5; i++) {
        final w = schwing(t + i * 0.12, 1.1) * 3 * i, b = 40.0 - i * 3;
        c.um(Offset(gx + 38 + w * 0.5 + platz * (30 + i * 60), math.min(356, 272 - wipp - i * 40 + platz * platz * 900)), platz * (i - 2) * 2, () {
          c.block(Rect.fromLTRB(-b, -20, b, 20), farben[i], rund: 5);
          c.block(Rect.fromLTRB(-b - 4, -22, b + 4, -10), heller(farben[i], 0.25), rund: 4);
          c.kasten(const Rect.fromLTRB(-5, -22, 5, 20), i == 4 ? Bunt.rot : Bunt.weiss);
        });
      }
      if (platz == 0) c.strich(Offset(gx - 6, 236 - wipp), Offset(gx + 26, 282 - wipp), 17, dunkler(gaeste[7].kleid, 0.12));
    }

    if (x < 250) leute();
    // Die Tür, von der Seite gesehen: Sie klappt nach hinten weg.
    final b = misch(10, 92, auf);
    c.form(Path()..addPolygon([const Offset(244, 60), Offset(244 + b, 60 + auf * 26), Offset(244 + b, 372 - auf * 10), const Offset(244, 372)], true), Bunt.holz);
    if (auf > 0.4) {
      c.zug(Path()..addPolygon([Offset(256, 84 + auf * 6), Offset(232 + b, 100 + auf * 12), Offset(232 + b, 200), const Offset(256, 204)], true), 4, Bunt.holzDunkel);
      c.ball(Offset(236 + b, 236), 8, Bunt.gold);
    }
    if (x >= 250) leute();
    // Die Hand am Griff.
    handschuh(c, Offset(misch(292, 356, auf), 290), auf > 0.3 ? Haltung.offen : Haltung.faust, gross: 0.95, links: true, dreh: 0.1);
    if (ausgang == true) c.funkel(const Offset(330, 110), 26 * hoppla(danach * 2));
  }
}

/// Am Flügel wird umgeblättert, genau wenn die letzte Note verklingt.
class Noten extends Aufgabe {
  Noten(super.los) {
    for (var i = 0; i < 12; i++) {
      hoehen.add(z.nextInt(7));
    }
  }
  final hoehen = <int>[];
  double? _blatt;
  int _ton = -1;

  /// Wie weit der Kopf gelesen hat; bei eins ist die Seite zu Ende.
  double get lage => t / je(3.4, 2.9, 2.4);

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => je(3.4, 2.9, 2.4) * 1.12;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    _blatt = t;
    klang('zettel_weiter');
    lage > je(0.86, 0.88, 0.89) ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) {
    final i = (lage * 12).floor();
    if (!offen || i == _ton || i > 11) return;
    _ton = i;
    klang('taste_klavier_${const [57, 63, 69, 75, 81, 87, 87][hoehen[i]]}', 0.5);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 330);
    // Der Flügel und das Notenpult.
    c.form(
      Path()
        ..moveTo(ganz.left, 300)
        ..lineTo(ganz.right, 300)
        ..lineTo(ganz.right, ganz.bottom)
        ..lineTo(ganz.left, ganz.bottom)
        ..close(),
      Bunt.frack,
    );
    for (var x = (ganz.left / 26).floor() * 26.0; x < ganz.right; x += 26) {
      c.kasten(Rect.fromLTRB(x + 1, 338, x + 25, 420), Bunt.weiss, 3);
    }
    for (var x = (ganz.left / 26).floor(); x * 26 < ganz.right; x++) {
      if (const {0, 1, 3, 4, 5}.contains(x % 7)) c.kasten(Rect.fromLTRB(x * 26 + 17, 338, x * 26 + 35, 384), Bunt.tinte, 3);
    }
    c.kasten(Rect.fromLTRB(ganz.left, 330, ganz.right, 340), Bunt.rot);
    c.block(const Rect.fromLTRB(24, 286, 376, 302), Bunt.holzDunkel, rund: 4);
  }

  void _seite(Canvas c, Rect r, bool fertig) {
    c.block(r, Bunt.weiss, rund: 4, schatten: Bunt.porzellanDunkel);
    for (var z = 0; z < 2; z++) {
      for (var i = 0; i < 5; i++) {
        final y = r.top + 40 + z * 100 + i * 13;
        c.strich(Offset(r.left + 14, y), Offset(r.right - 14, y), 1.6, const Color(0xFFB0A6B8));
      }
    }
    if (fertig) return;
    for (final (i, h) in hoehen.indexed) {
      final o = _ort(r, i, h), an = i < lage * 12;
      c.strich(o + const Offset(8, -2), o + const Offset(8, -34), 3, an ? Bunt.rot : Bunt.tinte);
      c.um(o, -0.35, () => c.oval(const Rect.fromLTRB(-9, -6.5, 9, 6.5), an ? Bunt.rot : Bunt.tinte));
    }
  }

  Offset _ort(Rect r, int i, int h) => Offset(r.left + 34 + (i % 6) * (r.width - 60) / 5.4, r.top + 92 + (i ~/ 6) * 100 - h * 6.5);

  @override
  void male(Canvas c, Rect ganz) {
    const r = Rect.fromLTRB(66, 28, 334, 286);
    // Die Nase der Pianistin schaut von der Seite herein.
    gast(c, gaeste[4], const Offset(26, 214), gross: 0.78, miene: ausgang == null ? Miene.ruhig : (ausgang! ? Miene.froh : Miene.streng), blick: misch(0.4, 1, lage.clamp(0, 1)), takt: t, koerper: 90);
    _seite(c, r, ausgang == true);
    if (_blatt == null) {
      final i = (lage * 12).clamp(0, 11.99), a = _ort(r, i.floor(), hoehen[i.floor()]);
      c.kreis(a + Offset(0, -52 - (math.sin((i % 1) * math.pi) * 18)), 8, Bunt.gold);
      final rest = ((lage - 0.8) * 5).clamp(0.0, 1.0);
      if (rest > 0) c.um(r.bottomRight, 0, () => c.flaeche(Path()..addPolygon([Offset.zero, Offset(-34 * rest, 0), Offset(0, -34 * rest)], true), const Color(0xFFD8CFE2)));
    } else {
      final u = weich(math.min(1, danach * 2.6));
      if (u < 1) {
        // Die Seite wandert von rechts nach links.
        final x = misch(r.right, r.left - 60, u), b = math.sin(u * math.pi) * 60;
        c.form(
          Path()
            ..moveTo(r.left, r.top)
            ..quadraticBezierTo((x + r.left) / 2, r.top - b, x, r.top - b * 0.4)
            ..lineTo(x, r.bottom - b * 0.4)
            ..quadraticBezierTo((x + r.left) / 2, r.bottom - b, r.left, r.bottom)
            ..close(),
          Bunt.porzellan,
        );
      }
    }
    final hin = _blatt == null ? 0.0 : weich(math.min(1, danach * 2.6));
    handschuh(c, Offset(misch(338, 90, hin), misch(300, 250, math.sin(hin * math.pi))), Haltung.zange, dreh: misch(0.3, -0.5, hin), gross: 0.95);
    if (ausgang == true) c.funkel(const Offset(300, 60), 26 * hoppla(danach * 2));
    if (ausgang == false) schrift(c, '?!', const Offset(96, 120), 50, Bunt.rot, plakat: true);
  }
}
