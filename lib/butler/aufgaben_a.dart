import 'dart:math' as math;
import 'dart:ui';

import 'aufgabe.dart';
import 'pinsel.dart';

/// Halten und im richtigen Augenblick loslassen: Tee bis zum goldenen Strich.
class Tee extends Aufgabe {
  Tee(super.los) : ziel = 0.55 + los.z.nextDouble() * 0.25;
  final double ziel;
  double voll = 0, kipp = 0;
  bool giesst = false, gegossen = false;
  double get band => je(0.13, 0.1, 0.075);

  @override
  Griff get griff => Griff.halten;

  @override
  void druck(Offset? wo) {
    if (offen) klang('einschenken', 0.5);
    giesst = true;
  }

  @override
  void los() {
    giesst = false;
    if (offen && voll > ziel - band) gut();
  }

  @override
  void tick(double dt, Hand h) {
    kipp += ((giesst && offen ? 1 : 0) - kipp) * math.min(1, dt * 12);
    if (kipp > 0.6 && offen) voll += dt * je(0.34, 0.44, 0.56);
    if (offen && voll > ziel + band * 0.55) {
      schlecht();
      klang('hand_platsch');
    }
    if (ausgang == false) voll = math.min(1.06, voll + dt * 0.6);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 250);
    tisch(c, ganz, 330);
    c.boden(const Offset(170, 334), 230);
  }

  @override
  void male(Canvas c, Rect ganz) {
    // Untertasse und Tasse, durch die man den Tee sieht.
    c.block(const Rect.fromLTRB(60, 316, 280, 332), Bunt.porzellan, rund: 9, schatten: Bunt.porzellanDunkel);
    c.drawCircle(const Offset(262, 226), 30, stift(Bunt.porzellanDunkel, 15));
    c.drawCircle(const Offset(260, 224), 30, stift(Bunt.porzellan, 12));
    final p = Path()
      ..moveTo(78, 160)
      ..lineTo(262, 160)
      ..cubicTo(262, 262, 218, 312, 196, 316)
      ..lineTo(144, 316)
      ..cubicTo(122, 312, 78, 262, 78, 160)
      ..close();
    c.form(p, Bunt.porzellan, schatten: Bunt.porzellanDunkel);
    c.save();
    c.clipPath(p);
    double hoehe(double v) => 312 - v * 146;
    final y = hoehe(voll), welle = kipp > 0.6 ? 3.0 : 1.2;
    final innen = Path()
      ..moveTo(92, 168)
      ..lineTo(248, 168)
      ..cubicTo(246, 254, 210, 300, 190, 305)
      ..lineTo(150, 305)
      ..cubicTo(130, 300, 94, 254, 92, 168)
      ..close();
    c.flaeche(innen, const Color(0xFFEADFD6));
    c.clipPath(innen);
    if (voll > 0.02) {
      final f = Path()..moveTo(60, 330);
      for (var x = 60.0; x <= 280; x += 20) {
        f.lineTo(x, y + math.sin(x * 0.07 + t * 9) * welle);
      }
      c.flaeche(f..lineTo(280, 330), Bunt.tee);
      c.kasten(Rect.fromLTRB(60, y + 5, 280, y + 11), heller(Bunt.tee, 0.25));
    }
    c.restore();
    // Der goldene Strich.
    final a = hoehe(ziel);
    c.kasten(Rect.fromLTRB(70, a - band * 80, 270, a + band * 80), const Color(0x55F2C14E));
    for (var x = 74.0; x < 268; x += 20) {
      c.strich(Offset(x, a), Offset(x + 10, a), 4, Bunt.goldDunkel);
    }
    c.um(const Offset(46, 0), 0, () => c.form(Path()..addPolygon([Offset(0, a - 11), Offset(22, a), Offset(0, a + 11)], true), Bunt.gold));
    // Kanne mit Hand.
    c.um(const Offset(268, 92), -0.12 - kipp * 0.5, () {
      if (kipp > 0.6 && offen) c.um(const Offset(-104, -8), 0.62, () => c.block(Rect.fromLTRB(-6, 0, 6, 200 - voll * 90), Bunt.tee, rund: 6));
      c.form(
        Path()
          ..moveTo(-48, 18)
          ..cubicTo(-80, 14, -82, -14, -108, -20)
          ..lineTo(-104, -4)
          ..cubicTo(-92, 14, -84, 36, -44, 40)
          ..close(),
        Bunt.porzellan,
        schatten: Bunt.porzellanDunkel,
      );
      c.drawArc(const Rect.fromLTRB(32, -40, 96, 38), -1.5, 3, false, stift(Bunt.porzellanDunkel, 14));
      c.form(Path()..addOval(const Rect.fromLTRB(-62, -46, 62, 54)), Bunt.porzellan, schatten: Bunt.porzellanDunkel);
      c.save();
      c.clipPath(Path()..addOval(const Rect.fromLTRB(-62, -46, 62, 54)));
      c.kasten(const Rect.fromLTRB(-70, 0, 70, 10), Bunt.rot);
      c.kasten(const Rect.fromLTRB(-70, 15, 70, 19), Bunt.gold);
      c.restore();
      c.form(Path()..addArc(const Rect.fromLTRB(-34, -66, 34, -22), math.pi, math.pi), Bunt.porzellan, schatten: Bunt.porzellanDunkel);
      c.ball(const Offset(0, -68), 8, Bunt.gold);
      handschuh(c, const Offset(108, 10), Haltung.faust, dreh: -1.35);
    });
    if (ausgang == true) {
      for (var i = 0; i < 3; i++) {
        final u = (danach * 0.8 + i * 0.33) % 1;
        c.zug(Path()
          ..moveTo(130 + i * 40, 150 - u * 50)
          ..cubicTo(140 + i * 40, 136 - u * 50, 120 + i * 40, 122 - u * 50, 130 + i * 40, 106 - u * 50), 6, Bunt.weiss.withValues(alpha: 0.7 * (1 - u)));
      }
      c.funkel(const Offset(250, 170), 22 * hoppla(danach * 2));
    }
    if (ausgang == false) {
      for (var i = 0; i < 5; i++) {
        final u = (danach * 1.4 + i * 0.2) % 1;
        c.oval(Rect.fromCenter(center: Offset(i.isEven ? 74 : 268, 170 + u * 150 + i * 6), width: 13, height: 22), Bunt.tee);
      }
      c.oval(Rect.fromCenter(center: const Offset(170, 336), width: math.min(300, 90 + danach * 500), height: 26), Bunt.tee.withValues(alpha: 0.85));
    }
  }
}

/// Im richtigen Augenblick drücken: Die Gräfin steht genau vor dir.
class Verbeugung extends Aufgabe {
  Verbeugung(super.los) : wer = gaeste[los.z.nextInt(gaeste.length)], start = 0.5 + los.z.nextDouble() * 1.1;
  final Gast wer;
  final double start;
  double beugt = 0;
  bool getan = false;
  double get tempo => je(190, 250, 320);
  double get gx => 470 - math.max(0, t - start) * tempo * (schwer == 2 && t - start > 0.5 && t - start < 0.9 ? 1 : 1);
  static const hier = 225.0;
  double get weit => je(58, 48, 40);

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 4.6;

  @override
  void druck(Offset? wo) {
    if (!offen || getan) return;
    getan = true;
    klang('regung_stoff');
    (gx - hier).abs() < weit ? gut() : schlecht();
  }

  @override
  void wisch(Seite s) {
    if (s == Seite.runter) druck(null);
  }

  @override
  void tick(double dt, Hand h) {
    beugt += ((getan ? 1 : 0) - beugt) * math.min(1, dt * 14);
    if (offen && gx < hier - weit * 1.4) schlecht();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.halle, horizont: 290);
    c.form(Path()..addPolygon([Offset(ganz.left, 336), Offset(ganz.right, 336), Offset(ganz.right, 392), Offset(ganz.left, 392)], true), Bunt.rot, schatten: dunkler(Bunt.rot), licht: const Offset(0, -8));
    c.kasten(Rect.fromLTRB(ganz.left, 342, ganz.right, 346), Bunt.gold);
    c.oval(const Rect.fromLTRB(160, 334, 290, 394), const Color(0x66FFE9A8));
    rahmen(c, const Rect.fromLTWH(250, 70, 76, 96), () {
      c.kasten(const Rect.fromLTWH(250, 70, 76, 96), const Color(0xFF35506E));
      gast(c, gaeste[(gaeste.indexOf(wer) + 3) % gaeste.length], const Offset(288, 122), gross: 0.42);
    });
  }

  @override
  void male(Canvas c, Rect ganz) {
    // Der Gast wandelt vorbei.
    final wipp = (schwing(t, 2.4) * 4).abs();
    c.boden(Offset(gx, 372), 150);
    gast(c, wer, Offset(gx, 198 - wipp), gross: 0.82, miene: ausgang == true ? Miene.froh : (ausgang == false ? Miene.streng : Miene.ruhig), blick: -0.8, takt: t, koerper: 146);
    // Der Butler von der Seite, er steht links und verbeugt sich aus der Hüfte.
    c.boden(const Offset(92, 374), 110);
    c.block(const Rect.fromLTRB(70, 268, 88, 370), Bunt.frackDunkel, rund: 6);
    c.block(const Rect.fromLTRB(92, 268, 112, 370), Bunt.frack, rund: 6, schatten: Bunt.frackDunkel);
    c.block(const Rect.fromLTRB(66, 360, 98, 376), Bunt.tinte, rund: 7);
    c.block(const Rect.fromLTRB(90, 360, 126, 376), Bunt.tinte, rund: 7);
    c.um(const Offset(90, 274), beugt * 1.25, () {
      c.form(
        Path()
          ..moveTo(-27, 6)
          ..lineTo(-30, 66 * (1 - beugt * 0.4))
          ..lineTo(-6, 8)
          ..close(),
        Bunt.frackDunkel,
      );
      c.block(const Rect.fromLTRB(-28, -104, 28, 10), Bunt.frack, rund: 20, schatten: Bunt.frackDunkel);
      c.form(Path()..addPolygon(const [Offset(8, -100), Offset(29, -90), Offset(27, -40), Offset(14, -48)], true), Bunt.weiss);
      c.block(const Rect.fromLTRB(-12, -90, 8, -30), heller(Bunt.frack, 0.08), rund: 10, schatten: Bunt.frackDunkel);
      c.block(const Rect.fromLTRB(-8, -40, 32, -22), heller(Bunt.frack, 0.08), rund: 9, schatten: Bunt.frackDunkel);
      c.ball(const Offset(34, -31), 11, Bunt.handschuh, schatten: Bunt.naht);
      // Kopf im Profil.
      c.block(const Rect.fromLTRB(-8, -118, 12, -96), const Color(0xFFD9A583), rund: 6);
      c.form(
        Path()
          ..addOval(const Rect.fromLTRB(-26, -166, 28, -108))
          ..addOval(const Rect.fromLTRB(22, -142, 40, -128)),
        const Color(0xFFF2C6A4),
      );
      c.form(Path()..addArc(const Rect.fromLTRB(-29, -170, 30, -112), math.pi * 0.86, math.pi * 0.98), const Color(0xFF3A3340), licht: const Offset(-3, -3));
      c.strich(const Offset(14, -138), const Offset(21, -138), 4, Bunt.tinte);
      c.strich(const Offset(16, -120), const Offset(25, -121), 3.4, dunkler(const Color(0xFFF2C6A4), 0.5));
      schleife(c, const Offset(16, -100), 0.2, 0.6, Bunt.weiss);
    });
    if (ausgang == true) {
      for (var i = 0; i < 3; i++) {
        c.funkel(Offset(gx - 60 + i * 60, 90 - i % 2 * 26), 16 * hoppla(danach * 2 - i * 0.2));
      }
    }
  }
}

/// Lauschen, solange niemand die Klinke drückt.
class Lauschen extends Aufgabe {
  Lauschen(super.los) {
    var wann = 0.9 + z.nextDouble() * 0.7;
    for (var i = 0; i < je(1, 2, 3); i++) {
      stoerung.add(wann);
      wann += 1.0 + z.nextDouble() * 0.9 + 0.5;
    }
    satz = eins(worte('lauschen'));
  }
  final stoerung = <double>[];
  late final String satz;
  double gehoert = 0, ohr = 0, blick = 0;
  bool lauscht = false;

  /// Erst zuckt die Klinke, dann geht die Tür einen Spalt auf.
  double get vorwarnung => je(0.55, 0.46, 0.38);
  double get klinke => stoerung.map((s) => t >= s && t < s + vorwarnung + 0.6 ? math.min(1.0, (t - s) / 0.12) : 0.0).fold(0, math.max);
  bool get auf => stoerung.any((s) => t >= s + vorwarnung && t < s + vorwarnung + 0.6);

  @override
  Griff get griff => Griff.halten;
  @override
  double get dauer => 6.4;

  @override
  void druck(Offset? wo) {
    if (offen && !lauscht) horch(satz);
    lauscht = true;
  }

  @override
  void los() {
    if (offen) horch(null);
    lauscht = false;
  }

  @override
  void tick(double dt, Hand h) {
    ohr += ((lauscht ? 1 : 0) - ohr) * math.min(1, dt * 16);
    blick += ((auf && offen || ausgang == false ? 1 : 0) - blick) * math.min(1, dt * 14);
    if (!offen) return;
    if (stoerung.any((s) => t - dt < s && t >= s)) klang('tuer_quietsch', 0.5);
    if (auf && lauscht) {
      horch(null);
      return schlecht();
    }
    if (lauscht) gehoert += dt / je(2.4, 2.7, 2.9);
    if (gehoert >= 1) gut();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.halle, horizont: 330);
    c.block(const Rect.fromLTRB(150, 20, 350, 336), Bunt.goldDunkel, rund: 4);
    c.kasten(const Rect.fromLTRB(164, 34, 336, 330), const Color(0xFFFFE9B8));
  }

  @override
  void male(Canvas c, Rect ganz) {
    // Hinter der Tür steht jemand.
    if (blick > 0.02) {
      c.save();
      c.clipRect(const Rect.fromLTRB(164, 34, 336, 330));
      gast(c, gaeste[4], const Offset(196, 150), gross: 0.8, miene: ausgang == false ? Miene.schreck : Miene.streng, blick: -1, koerper: 200);
      c.restore();
    }
    final w = 172 * (1 - blick * 0.42);
    c.save();
    c.translate(336, 0);
    c.scale(w / 172, 1);
    c.translate(-336, 0);
    c.block(const Rect.fromLTRB(164, 34, 336, 330), Bunt.holz, rund: 2, licht: const Offset(-10, -6));
    for (final r in const [Rect.fromLTRB(184, 56, 316, 156), Rect.fromLTRB(184, 200, 316, 312)]) {
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(5)), stift(Bunt.holzDunkel, 5));
    }
    c.um(const Offset(186, 180), klinke * 0.55 * (blick < 0.5 ? 1 : 0.4) + (klinke > 0 && !auf ? schwing(t, 9) * 0.06 : 0), () {
      c.block(const Rect.fromLTRB(-4, -6, 42, 7), Bunt.gold, rund: 6, schatten: Bunt.goldDunkel);
    });
    c.ball(const Offset(186, 180), 9, Bunt.gold);
    c.restore();
    if (klinke > 0 && !auf) {
      for (var i = 0; i < 3; i++) {
        final a = -0.6 + i * 0.6;
        c.strich(Offset(164 - 14 * math.cos(a), 180 + 14 * math.sin(a)), Offset(164 - 30 * math.cos(a), 180 + 30 * math.sin(a)), 5, Bunt.goldHell);
      }
    }
    // Der lauschende Kopf.
    c.um(Offset(misch(34, 116, ohr), 196), ohr * 0.16, () {
      c.block(const Rect.fromLTRB(-46, 50, 40, 700), Bunt.frack, rund: 30, schatten: Bunt.frackDunkel);
      c.block(const Rect.fromLTRB(-14, 34, 16, 62), const Color(0xFFD9A583), rund: 8);
      c.ball(const Offset(0, 0), 46, const Color(0xFFF2C6A4));
      c.form(Path()..addArc(const Rect.fromLTRB(-51, -52, 48, 44), math.pi * 0.8, math.pi * 1.06), const Color(0xFF3A3340));
      c.ball(const Offset(44, 6), 15, const Color(0xFFE9AE8C));
      c.kreis(const Offset(44, 6), 6, const Color(0xFFC07F60));
      ausgang == false ? c.kreis(const Offset(12, -6), 6, Bunt.tinte) : c.strich(const Offset(6, -6), const Offset(18, -6), 4.4, Bunt.tinte);
      c.strich(const Offset(-2, 26), const Offset(14, 24), 4, const Color(0xFF9A5C48));
      schleife(c, const Offset(8, 62), 0, 0.8, Bunt.weiss);
    });
    // Das Geflüster wird Wort für Wort lesbar.
    c.block(const Rect.fromLTRB(20, 340, 380, 398), Bunt.weiss, rund: 14, schatten: Bunt.porzellanDunkel, licht: const Offset(-3, -4));
    c.form(Path()..addPolygon(const [Offset(236, 342), Offset(256, 318), Offset(268, 342)], true), Bunt.weiss, licht: Offset.zero);
    schrift(c, satz.substring(0, (satz.length * math.min(1, gehoert)).ceil()), const Offset(200, 364), 18, Bunt.tinte, breit: 344);
    c.block(const Rect.fromLTRB(36, 386, 364, 392), const Color(0xFFDDD3DE), rund: 3, licht: Offset.zero);
    c.kasten(Rect.fromLTRB(36, 386, 36 + 328 * math.min(1, gehoert), 392), Bunt.gruen, 3);
  }
}

/// Die Katze will an den Kuchen. Haube drauf, sobald die Pfote über der Kante ist, nicht früher.
class Katze extends Aufgabe {
  Katze(super.los) {
    var w = 0.7 + z.nextDouble() * 0.5;
    for (var i = 0; i < je(0, 1, 2); i++) {
      finten.add(w);
      w += 0.9 + z.nextDouble() * 0.4;
    }
    ernst = w + z.nextDouble() * 0.6;
  }
  final finten = <double>[];
  late final double ernst;
  double haubeZu = 0;
  bool zu = false;

  /// Null: Pfote weg. Eins: über der Torte.
  double get pfote {
    for (final f in finten) {
      if (t >= f && t < f + 0.7) return math.sin((t - f) / 0.7 * math.pi) * 0.5;
    }
    return t < ernst ? 0 : weich((t - ernst) / je(0.5, 0.42, 0.34));
  }

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 5.2;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    zu = true;
    klang('hand_topfdeckel');
    pfote > 0.62 ? gut() : schlecht();
  }

  @override
  void tick(double dt, Hand h) {
    haubeZu += ((zu ? 1 : 0) - haubeZu) * math.min(1, dt * 22);
    if (offen && t > ernst + je(1.15, 0.95, 0.78)) {
      klang('eigen_kicher', 0.6);
      schlecht();
    }
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.kueche, horizont: 260);
    tisch(c, ganz, 330, decke: const Color(0xFFE8685E));
  }

  void _torte(Canvas c, Offset m, bool angebissen) => c.um(m, 0, () {
    c.block(const Rect.fromLTRB(-62, -6, 62, 6), Bunt.silber, rund: 6, schatten: Bunt.silberDunkel);
    c.block(const Rect.fromLTRB(-50, -62, 50, -6), const Color(0xFFF6D9A8), rund: 6);
    c.kasten(const Rect.fromLTRB(-50, -38, 50, -30), Bunt.rot);
    final p = Path()..moveTo(-54, -70);
    p.lineTo(54, -70);
    for (var i = 0; i < 6; i++) {
      final x = 54 - i * 18.0;
      p.cubicTo(x, -46 + (i % 2) * 7, x - 18, -46 + (i % 2) * 7, x - 18, -58);
    }
    c.form(p..close(), Bunt.weiss, schatten: Bunt.porzellanDunkel);
    if (!angebissen) {
      c.ball(const Offset(0, -80), 13, Bunt.rot);
      c.zug(Path()
        ..moveTo(0, -90)
        ..quadraticBezierTo(4, -106, 16, -108), 3.4, Bunt.gruen);
    }
  });

  @override
  void male(Canvas c, Rect ganz) {
    final weg = ausgang == true ? math.min(1.0, danach * 3) : 0.0, fell = const Color(0xFFE79A4B), p = pfote * (1 - weg), klau = ausgang == false && !zu;
    // Die Katze schaut über die Tischkante.
    final kx = 318 + weg * 30, ky = 272 + (1 - weich(t * 2)) * 90 + weg * 120;
    c.form(Path()..addPolygon([Offset(kx - 44, ky - 20), Offset(kx - 40, ky - 78), Offset(kx - 6, ky - 40)], true), fell);
    c.form(Path()..addPolygon([Offset(kx + 44, ky - 20), Offset(kx + 40, ky - 78), Offset(kx + 6, ky - 40)], true), fell);
    c.form(Path()..addOval(Rect.fromCenter(center: Offset(kx, ky), width: 112, height: 92)), fell);
    for (final s in const [-1.0, 1.0]) {
      c.oval(Rect.fromCenter(center: Offset(kx + s * 23, ky - 6), width: 24, height: klau ? 8 : 26), const Color(0xFFF7F0B8));
      c.oval(Rect.fromCenter(center: Offset(kx + s * 23 - 6 * (1 - weg), ky - 5), width: p > 0.1 ? 15 : 7, height: klau ? 6 : 21), Bunt.tinte);
      for (var i = -1; i <= 1; i++) {
        c.strich(Offset(kx + s * 30, ky + 18 + i * 3), Offset(kx + s * 62, ky + 14 + i * 11), 2, Bunt.weiss);
      }
    }
    c.form(Path()..addPolygon([Offset(kx - 8, ky + 11), Offset(kx + 8, ky + 11), Offset(kx, ky + 20)], true), Bunt.rosa);
    c.zug(Path()
      ..moveTo(kx - 13, ky + 26)
      ..quadraticBezierTo(kx - 5, ky + 32, kx, ky + 22)
      ..quadraticBezierTo(kx + 5, ky + 32, kx + 13, ky + 26), 3, dunkler(fell, 0.5));
    c.kasten(Rect.fromLTRB(-66, 318, ganz.right + 10, 340), const Color(0xFFE8685E));
    _torte(c, const Offset(132, 326), klau && danach > 0.15);
    // Die Pfote.
    final px = misch(330, 178, p), py = 292 - math.sin(p * math.pi * 0.8) * 60;
    if (p > 0.02 || klau) {
      c.zug(Path()
        ..moveTo(346, 330)
        ..quadraticBezierTo((px + 346) / 2 + 20, py - 24, px, py), 34, dunkler(fell, 0.12));
      c.zug(Path()
        ..moveTo(343, 326)
        ..quadraticBezierTo((px + 340) / 2 + 18, py - 28, px, py - 3), 28, fell);
      c.ball(Offset(px - 4, py), 21, Bunt.weiss, schatten: Bunt.porzellanDunkel);
      for (var i = -1; i <= 1; i++) {
        c.strich(Offset(px - 16, py + i * 9), Offset(px - 24, py + i * 11), 3, Bunt.porzellanDunkel);
      }
      if (klau) c.ball(Offset(px - 20, py - 16), 13, Bunt.rot);
    }
    // Die Haube wartet darüber.
    final hy = misch(112 + schwing(t, 0.7) * 4, 326, haubeZu);
    haube(c, Offset(132, hy), 168);
    handschuh(c, Offset(132, hy - 110), Haltung.zange, dreh: math.pi, gross: 0.9);
    if (ausgang == true) c.funkel(Offset(196, hy - 76), 24 * hoppla(danach * 2));
  }
}

/// Alle schauen in die Kamera, aber nur einen Augenblick lang.
class Foto extends Aufgabe {
  Foto(super.los) {
    final n = je(2, 3, 3);
    leute = ([...gaeste]..shuffle(z)).take(n).toList();
    jetzt = 1.2 + z.nextDouble() * 1.8;
  }
  late final List<Gast> leute;
  late final double jetzt;
  double get fenster => je(1.0, 0.8, 0.62);
  double blitz = 0;

  /// Schaut Person [i] gerade nett? In der richtigen Zeit alle, sonst fehlt immer mindestens einer.
  bool nett(int i) => (t > jetzt && t < jetzt + fenster) || (i != (t * 1.9).floor() % leute.length && (t * 2.3 + i).floor() % 3 != 0);
  bool get alle => t > jetzt && t < jetzt + fenster + 0.12;

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 5;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    klang('foto');
    blitz = 1;
    alle ? gut() : schlecht();
    bild = [for (var i = 0; i < leute.length; i++) alle || nett(i)];
  }

  List<bool>? bild;

  @override
  void tick(double dt, Hand h) => blitz = math.max(0, blitz - dt * 3.4);

  @override
  void maleHinten(Canvas c, Rect ganz) => zimmer(c, ganz, Zimmer.treppe, horizont: 316);

  @override
  void male(Canvas c, Rect ganz) {
    final n = leute.length;
    for (var i = 0; i < n; i++) {
      final ok = bild?[i] ?? nett(i), x = 200 + (i - (n - 1) / 2) * (n == 2 ? 168 : 122), falsch = Miene.values[const [2, 3, 4][(i + schwer) % 3]];
      gast(c, leute[i], Offset(x, 214 + (i.isEven ? 0 : -26)), gross: n == 2 ? 0.95 : 0.78, miene: ok ? Miene.froh : falsch, blick: ok ? 0 : (i.isEven ? 1 : -1));
    }
    // Der Sucher.
    const r = Rect.fromLTRB(26, 70, 374, 340);
    for (final (a, sx, sy) in const [(Offset(26, 70), 1.0, 1.0), (Offset(374, 70), -1.0, 1.0), (Offset(26, 340), 1.0, -1.0), (Offset(374, 340), -1.0, -1.0)]) {
      c.strich(a, a + Offset(40 * sx, 0), 6, Bunt.weiss);
      c.strich(a, a + Offset(0, 40 * sy), 6, Bunt.weiss);
    }
    c.drawCircle(r.center, 13, stift(Bunt.weiss.withValues(alpha: 0.7), 3));
    handschuh(c, Offset(318, 372 - blitz * 8), Haltung.zeig, dreh: -0.5, gross: 0.95);
    if (blitz > 0) c.kasten(ganz, Bunt.weiss.withValues(alpha: blitz * 0.55));
    if (bild != null && danach > 0.25) {
      final u = hoppla((danach - 0.25) * 1.6);
      c.um(Offset(200, 210 + (1 - u) * 300), -0.06, () {
        c.block(const Rect.fromLTRB(-150, -120, 150, 130), Bunt.weiss, rund: 4, schatten: Bunt.porzellanDunkel);
        c.save();
        c.clipRect(const Rect.fromLTRB(-136, -106, 136, 86));
        c.kasten(const Rect.fromLTRB(-136, -106, 136, 86), const Color(0xFFB99C74));
        for (var i = 0; i < n; i++) {
          gast(c, leute[i], Offset((i - (n - 1) / 2) * (n == 2 ? 120 : 92), 6 + (i.isEven ? 0 : -18)), gross: 0.62, miene: bild![i] ? Miene.froh : Miene.schlaf);
        }
        c.restore();
      });
    }
  }
}

/// Der Speisenaufzug fährt vorbei. Halt, wenn er genau vor der Klappe steht.
class Aufzug extends Aufgabe {
  Aufzug(super.los) : phase = los.z.nextDouble();
  final double phase;
  double? halt;

  /// Fährt auf und ab, von −1 (unten) bis 1 (oben), null steht vor der Klappe.
  double get lage => halt ?? math.sin((t * je(0.34, 0.46, 0.6) + phase) * 2 * math.pi) * 1.25;

  @override
  Griff get griff => Griff.tippen;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    halt = lage;
    klang('hand_bremse');
    halt!.abs() < je(0.2, 0.16, 0.13) ? gut() : schlecht();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.kueche, horizont: 340);
    c.block(const Rect.fromLTRB(96, ganzOben, 304, 344), Bunt.holzDunkel, rund: 0);
  }

  static const ganzOben = -160.0;

  @override
  void male(Canvas c, Rect ganz) {
    const loch = Rect.fromLTRB(112, 104, 288, 268);
    c.save();
    c.clipRect(Rect.fromLTRB(112, ganz.top, 288, 330));
    c.kasten(Rect.fromLTRB(112, ganz.top, 288, 330), const Color(0xFF241522));
    for (final x in const [150.0, 250.0]) {
      c.strich(Offset(x, ganz.top), Offset(x, 340), 4, const Color(0xFF8C7A62));
    }
    c.um(Offset(200, 186 - lage * 150), 0, () {
      c.block(const Rect.fromLTRB(-82, -80, 82, 80), Bunt.holz, rund: 3);
      c.kasten(const Rect.fromLTRB(-70, -66, 70, 66), const Color(0xFFFFDFA0));
      // Ein Pudding, der mitzittert.
      final z = halt == null ? schwing(t, 3) * 4 : schwing(t, 5) * 7 * math.max(0, 1 - danach * 2);
      c.block(const Rect.fromLTRB(-52, 50, 52, 60), Bunt.porzellan, rund: 5, schatten: Bunt.porzellanDunkel);
      c.form(
        Path()
          ..moveTo(-40, 50)
          ..cubicTo(-38, 10, -30 + z, -26, -20 + z, -28)
          ..lineTo(20 + z, -28)
          ..cubicTo(30 + z, -26, 38, 10, 40, 50)
          ..close(),
        const Color(0xFFF6C65B),
      );
      c.form(
        Path()
          ..moveTo(-22 + z, -30)
          ..lineTo(22 + z, -30)
          ..cubicTo(30 + z, -4, 18 + z, 4, 12 + z, -8)
          ..cubicTo(6 + z, 12, -8 + z, 10, -10 + z, -6)
          ..cubicTo(-20 + z, 4, -28 + z, -6, -22 + z, -30)
          ..close(),
        const Color(0xFF8A3F1E),
      );
    });
    c.restore();
    // Davor die Wand mit der Klappe, darüber und darunter zu.
    void wand(Rect r) => c.block(r, Bunt.holz, rund: 0, licht: const Offset(0, -6));
    wand(Rect.fromLTRB(104, ganz.top - 10, 296, loch.top - 50));
    wand(Rect.fromLTRB(104, loch.bottom + 50, 296, 344));
    c.drawRect(loch.inflate(6), stift(Bunt.gold, 9, rund: false));
    for (final x in const [92.0, 308.0]) {
      c.form(Path()..addPolygon([Offset(x, 174), Offset(x + (x < 200 ? 18 : -18), 186), Offset(x, 198)], true), Bunt.rot);
    }
    // Hebel mit Hand.
    c.block(const Rect.fromLTRB(322, 150, 338, 300), Bunt.silberDunkel, rund: 8);
    final y = halt == null ? 172.0 : 268.0;
    c.ball(Offset(330, y), 17, Bunt.rot);
    handschuh(c, Offset(344, y + 44), Haltung.faust, gross: 0.86);
    if (ausgang == true) {
      gast(c, gaeste[5], Offset(56, 250 + (1 - hoppla(danach * 2)) * 220), gross: 0.72, miene: Miene.froh, blick: 1);
    } else if (ausgang == false) {
      c.strich(const Offset(150, 140), const Offset(250, 240), 12, Bunt.rot);
      c.strich(const Offset(250, 140), const Offset(150, 240), 12, Bunt.rot);
    }
  }
}

/// Genau so viele Stücke Zucker wie bestellt, und dann die Finger weg.
class Zucker extends Aufgabe {
  Zucker(super.los) : bestellt = 2 + los.z.nextInt(los.schwer + 2), wer = gaeste[los.z.nextInt(gaeste.length)];
  final int bestellt;
  final Gast wer;
  final wuerfe = <double>[];
  double zuletzt = 0;
  bool probiert = false;

  @override
  Griff get griff => Griff.tippen;
  @override
  double get dauer => 5;
  @override
  bool get durchhalten => wuerfe.length == bestellt;

  @override
  void druck(Offset? wo) {
    if (!offen) return;
    wuerfe.add(t);
    klang('wuerfel', 0.6);
    if (wuerfe.length > bestellt) schlecht();
  }

  @override
  void tick(double dt, Hand h) {
    if (offen && wuerfe.length == bestellt && t - wuerfe.last > 1.1) gut();
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.salon, horizont: 270);
  }

  @override
  void male(Canvas c, Rect ganz) {
    gast(c, wer, const Offset(120, 176), gross: 0.95, miene: ausgang == null ? Miene.ruhig : (ausgang! ? Miene.froh : Miene.schreck), blick: 0.8, takt: t, koerper: 200);
    tisch(c, ganz, 332);
    // Die Bestellung.
    c.block(const Rect.fromLTRB(20, 6, 188, 72), Bunt.weiss, rund: 18, schatten: Bunt.porzellanDunkel, licht: const Offset(-3, -4));
    c.form(Path()..addPolygon(const [Offset(110, 66), Offset(140, 66), Offset(136, 96)], true), Bunt.weiss, licht: Offset.zero);
    schrift(c, worte('zahlen')[bestellt - 1], const Offset(104, 38), 34, Bunt.tinte, breit: 150);
    c.um(const Offset(262, 326), 0, () {
      tasse(c, Offset.zero, 2, unter: true, rand: Bunt.rot);
    });
    for (final (i, w) in wuerfe.indexed) {
      final u = math.min(1.0, (t - w) * 4);
      if (i < bestellt || u < 1) c.um(Offset(262 + (i - 1) * 9, misch(150, 238, u * u)), u * 5 + i, () => c.block(const Rect.fromLTRB(-11, -11, 11, 11), Bunt.weiss, rund: 3, schatten: Bunt.porzellanDunkel));
      if (u >= 1 && t - w < 0.5) {
        for (final s in const [-1.0, 1.0]) {
          c.kreis(Offset(262 + s * (10 + (t - w) * 60), 236 - math.sin((t - w) * 6.2) * 26), 4, Bunt.tee);
        }
      }
    }
    if (ausgang == false) {
      for (var i = 0; i < 6; i++) {
        c.um(Offset(222 + i * 17, 236 - (i % 3) * 14 - math.min(1, danach * 3) * 14), i * 0.6, () => c.block(const Rect.fromLTRB(-11, -11, 11, 11), Bunt.weiss, rund: 3, schatten: Bunt.porzellanDunkel));
      }
    }
    final z = wuerfe.isEmpty ? 0.0 : math.max(0.0, 1 - (t - wuerfe.last) * 5);
    handschuh(c, Offset(300 + z * 4, 84 + z * 14), Haltung.zange, dreh: math.pi + 0.5, gross: 0.9);
    if (ausgang == true) c.funkel(const Offset(318, 226), 20 * hoppla(danach * 2));
  }
}

/// Bloß nicht lachen. Wer etwas anfasst, prustet los.
class NichtLachen extends Aufgabe {
  NichtLachen(super.los);
  double weg = 0;

  @override
  Griff get griff => Griff.nichts;
  @override
  double get dauer => 4.4;
  @override
  bool get durchhalten => true;

  void _prust() {
    if (!offen || t < 0.35) return;
    klang('eigen_kicher');
    schlecht();
  }

  @override
  void druck(Offset? wo) => _prust();
  @override
  void wisch(Seite s) => _prust();

  @override
  void tick(double dt, Hand h) {
    if (t > 1) weg += dt;
    if (weg > 0 && weg - dt <= 0) klang('wind', 0.4);
  }

  @override
  void maleHinten(Canvas c, Rect ganz) {
    zimmer(c, ganz, Zimmer.halle, horizont: 330);
    c.kasten(const Rect.fromLTRB(268, 40, 384, 220), const Color(0xFF9CC7DE));
    c.drawRect(const Rect.fromLTRB(268, 40, 384, 220), stift(Bunt.weiss, 10, rund: false));
    c.strich(const Offset(326, 40), const Offset(326, 220), 6, Bunt.weiss);
  }

  @override
  void male(Canvas c, Rect ganz) {
    const g = (haut: Color(0xFFF2B893), haar: Color(0xFF6B3A24), frisur: Haar.glatze, bart: Bart.zwirbel, hut: Kopfputz.kein, kleid: Color(0xFF2E5E8C), dame: false, monokel: true, brille: false, breit: 1.15);
    for (var i = 0; i < 4; i++) {
      final y = 80.0 + i * 34, u = (t * 1.3 + i * 0.27) % 1;
      if (t > 0.8) {
        c.zug(Path()
        ..moveTo(390 - u * 330, y)
        ..relativeCubicTo(-26, -14, -44, 14, -74, 0), 4, Bunt.weiss.withValues(alpha: 0.5 * math.sin(u * math.pi)));
      }
    }
    gast(c, g, Offset(196 + (ausgang == false ? 0 : 0), 218), gross: 1.25, miene: ausgang == false ? Miene.schreck : Miene.streng, takt: t);
    // Das Toupet macht sich selbstständig.
    final u = weg, fx = 196 - weich(u * 0.9) * 40 - math.max(0, u - 1) * 60 + (u > 0 ? schwing(u, 1.3) * 24 : 0), fy = 142 - weich(u) * 86 + math.max(0, u - 1.2) * 20;
    c.um(Offset(fx, fy), u > 0 ? schwing(u, 1.1) * 0.5 : schwing(t, 3) * 0.02, () {
      c.form(
        Path()
          ..moveTo(-66, 22)
          ..cubicTo(-80, -44, 74, -56, 66, 18)
          ..cubicTo(52, -8, 30, 2, 14, -6)
          ..cubicTo(-10, 8, -40, -8, -66, 22)
          ..close(),
        const Color(0xFF6B3A24),
      );
      for (var i = -2; i <= 2; i++) {
        c.zug(Path()
          ..moveTo(i * 20.0, -22)
          ..quadraticBezierTo(i * 24.0 + 8, -12, i * 22.0, 0), 3, dunkler(const Color(0xFF6B3A24), 0.3));
      }
      if (u > 0.5) {
        for (final s in const [-1.0, 1.0]) {
          c.um(Offset(s * 60, 0), s * (0.5 + schwing(u, 4) * 0.5), () => c.oval(const Rect.fromLTRB(-10, -30, 10, 4), const Color(0xCCFFFFFF)));
        }
      }
    });
    // Dein eigenes Gesicht: eisern oder nicht.
    c.block(const Rect.fromLTRB(16, 282, 126, 392), const Color(0xFF3E2A44), rund: 14);
    c.save();
    c.clipRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(22, 288, 120, 386), const Radius.circular(10)));
    c.kasten(const Rect.fromLTRB(22, 288, 120, 386), const Color(0xFFB9A2C8));
    final zitter = offen ? schwing(t, 6 + t * 2) * (0.6 + t * 0.7) : 0.0;
    c.um(Offset(71 + zitter, 334), 0, () {
      c.ball(Offset.zero, 34, const Color(0xFFF2C6A4));
      c.form(Path()..addArc(const Rect.fromLTRB(-37, -39, 36, 32), math.pi * 0.98, math.pi * 1.04), const Color(0xFF3A3340), licht: const Offset(-3, -3));
      if (ausgang == false) {
        for (final s in const [-1.0, 1.0]) {
          c.zug(Path()..addArc(Rect.fromCenter(center: Offset(s * 13, 0), width: 14, height: 10), math.pi, math.pi), 3.4, Bunt.tinte);
        }
        c.oval(const Rect.fromLTRB(-13, 8, 13, 28), const Color(0xFF7A2230));
      } else {
        for (final s in const [-1.0, 1.0]) {
          c.kreis(Offset(s * 13, 0), 3.8, Bunt.tinte);
        }
        c.kreis(const Offset(-22, 12), 7 + t, Bunt.rosa);
        c.kreis(const Offset(22, 12), 7 + t, Bunt.rosa);
        c.zug(Path()
          ..moveTo(-10, 18)
          ..cubicTo(-4, 18 + zitter * 2, 4, 18 - zitter * 2, 10, 18), 3.6, const Color(0xFF9A5C48));
      }
      schleife(c, const Offset(0, 44), 0, 0.7, Bunt.weiss);
    });
    c.restore();
  }
}
