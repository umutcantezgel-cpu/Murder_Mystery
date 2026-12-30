import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Ravensmoor, Oktober 1891: Die Kutsche steckt im Schlamm, das Moor lässt sich höflich bitten, und hinter der
/// beschlagenen Scheibe steht ein Haus mit vierzehn Schornsteinen.
class AnkunftRavensmoor extends Ankunftsbild {
  AnkunftRavensmoor(super.look);

  static const _bitten = 1, _karte = 3, _hinten = 4, _scheibe = 5, _bruecke = 6;

  @override
  List<String> get atmo => const ['atmo_moor'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 0.5, klang: () => Klang.instanz.einmal('szene_hufe', laut: 0.5)),
    Augenblick(
      zeile: 1,
      nach: 1.6,
      tat: Tat.tippen((l) => l.ankunft_rm_bitten, Icons.front_hand_outlined, mal: 3, pause: 1.05, klang: (n) {
        // Beim dritten Mal lässt das Moor nach vier Zehntelsekunden los, genau dann fährt die Kutsche an.
        Klang.instanz.einmal('ankunft_kutsche$n', laut: 0.9);
        if (n == 3) Klang.instanz.spiele('ruettel', varianten: 2, laut: 0.4, nach: const Duration(milliseconds: 400));
      }),
    ),
    Augenblick(zeile: 2, nach: 0.4, klang: () => Klang.instanz.einmal('szene_hufe', laut: 0.6, nach: const Duration(milliseconds: 2800))),
    Augenblick(zeile: 3, nach: 0.6, klang: () => Klang.instanz.spiele('zettel', varianten: 3, laut: 0.6)),
    Augenblick(zeile: 4, nach: 0.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_rm_umdrehen, Icons.flip_rounded, mal: 1, klang: (_) => Klang.instanz.spiele('karte', varianten: 3, laut: 0.7))),
    Augenblick(
      zeile: 5,
      nach: 1.8,
      schnitt: true,
      tat: Tat.wischen((l) => l.ankunft_rm_scheibe, Icons.waving_hand_outlined, hin: const Rect.fromLTRB(0.22, 0.14, 0.82, 0.58), klang: (n) {
        if (n.isOdd) Klang.instanz.spiele('hand_tuch', varianten: 3, laut: 0.35, spuerbar: false);
      }),
    ),
    Augenblick(zeile: 6, nach: 1.4, klang: () => Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.4)),
  ];

  static const _nacht = Color(0xFF15151F), _moor = Color(0xFF23262A), _gras = Color(0xFF343A33), _schlamm = Color(0xFF2A221D), _lack = Color(0xFF4A1F28), _messing = Color(0xFFC79A4B), _licht = Color(0xFFFFD98C);

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _kutscher = Fussgaenger(const LookDef(coat: '#3A3F4C', hat: 'top', skin: '#d9a98a', hair: '#8b8680'), karton: false);

  static final _huegelFern = aufnahme((c) => c.drawPath(huegel(-20, 420, 14, 9, 100 / math.pi), Paint()..color = const Color(0xFF35334A)));
  static final _huegelNah = aufnahme((c) => c.drawPath(huegel(-20, 620, 5, 6, 50 / math.pi, 1.4), Paint()..color = const Color(0xFF2A2B38)));
  static final _pflanzen = aufnahme(_malePflanzen);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    switch (a.i) {
      case _scheibe:
        _maleScheibe(c, s, a);
      case _bruecke:
        _maleBruecke(c, s, a);
      default:
        _maleMoor(c, s, a);
        if (a.i >= _karte) _maleKarte(c, s, a);
    }
  }

  // ------------------------------------------------------------------ Im Moor

  /// Wie weit die Kutsche schon gefahren ist, seit das Moor sie losgelassen hat.
  static double _gefahren(Ankunftsstand a) {
    final t = a.fertigHer(_bitten);
    return t <= 0.35 ? 0 : 19 * (t - 0.35) * (t - 0.35) / (t + 0.9);
  }

  static void _himmel(Canvas c, Buehne b) {
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), const [Color(0xFF1A1B2C), Color(0xFF3B3650), Color(0xFF8A5D59), Color(0xFFB98663)], const [0, 0.5, 0.86, 1]);
    // Der Mond hinter dünnen Wolken.
    final m = Offset(b.breit * 0.76, -b.hoch * 0.78);
    schein(c, m, 26, const Color(0xFFE9DFC6), 0.34);
    c.drawCircle(m, 5.2, Paint()..color = const Color(0xFFEFE6CF));
    c.drawCircle(m + const Offset(-1.6, 0.8), 1.1, Paint()..color = const Color(0xFFD9CDB0));
    for (final (x, y, w) in const [(0.6, 0.74, 46.0), (0.3, 0.86, 60.0), (0.88, 0.62, 52.0)]) {
      c.drawOval(Rect.fromCenter(center: Offset(b.breit * x, -b.hoch * y), width: w, height: 3), Paint()..color = const Color(0x4D2A2740));
    }
  }

  void _maleMoor(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 96), weg = _gefahren(a), t = a.zeit;
    _himmel(c, b);
    void ebene(double anteil, ui.Picture p, double wieder) {
      c
        ..save()
        ..translate(-((weg * anteil) % wieder), 0)
        ..drawPicture(p)
        ..restore();
    }

    ebene(0.12, _huegelFern, 200);
    _nebel(c, b, -9, 14, t * 1.6 + weg * 0.2, 0.2);
    ebene(0.4, _huegelNah, 300);
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), const [Color(0xFF2D2C2B), Color(0xFF15131A)]);
    ebene(1, _pflanzen, 260);

    // Die Kutsche steht auf dem ersten Drittel und zieht nach vorn, sobald sie frei ist.
    final frei = sanft(a.fertigHer(_bitten), 0, 0.5), tief = 4.6 * (1 - frei), ruck = a.i == _bitten ? stoss(a.seit, 0.8) : 0.0;
    final x = b.breit * 0.5 - 34 + 8 * sanft(a.fertigHer(_bitten), 0.4, 4);
    c
      ..save()
      ..translate(x, 0);
    if (frei < 1) {
      c
        ..drawOval(Rect.fromLTRB(-10, -1.6, 44, 5), Paint()..color = _schlamm)
        ..drawOval(Rect.fromLTRB(-4, -0.9, 36, 2.6), Paint()..color = const Color(0xFF3A2F28));
    }
    _pferd(c, Offset(55 + ruck * 1.4, 0), weg, a, t);
    _kutsche(c, weg, a, tief - ruck * 1.7, t);
    if (frei < 1) {
      // Vorn schwappt der Schlamm über die Räder.
      final p = Path()..moveTo(-8, 5);
      for (var i = 0.0; i <= 48; i += 3) {
        p.lineTo(-8 + i, 0.4 - 1.5 * math.sin(i * 0.32 + t * 0.7).abs() - (i > 6 && i < 42 ? 0.7 : 0));
      }
      c.drawPath(p..lineTo(40, 5)..close(), Paint()..color = _schlamm);
      for (final (bx, ph) in const [(-3.0, 0.0), (17.0, 1.7), (38.0, 3.1)]) {
        final g = (t * 0.6 + ph) % 2;
        if (g < 1.2) c.drawArc(Rect.fromCircle(center: Offset(bx, 1), radius: 1.3 * g), math.pi, math.pi, false, strich(const Color(0xFF5A493D), 0.4));
      }
    }
    if (a.mal > 0 && a.i == _bitten) _spritzer(c, a.seit, a.mal);
    if (a.i == _bitten && a.mal > 0) {
      final bitten = l.ankunft_rm_bitte.split('|');
      blase(c, const Offset(33.5, -42), bitten[math.min(a.mal, bitten.length) - 1], sanft(a.seit, 0.05, 0.3) * (1 - sanft(a.seit, 2.1, 2.4)), links: true);
    }
    c.restore();
    _nebel(c, b, 2, 12, t * 3.1 + weg * 1.3, 0.34);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _nebel(Canvas c, Buehne b, double y, double h, double schub, double wie) {
    for (var i = 0; i < 6; i++) {
      final w = 60.0 + 26 * wuerfel(i), x = (wuerfel(i + 20) * (b.breit + 140) + schub * (0.6 + 0.6 * wuerfel(i + 9))) % (b.breit + 140) - 70;
      final o = Offset(x, y - 5 * wuerfel(i + 3));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(w / h, 1)
        ..drawCircle(Offset.zero, h / 2, Paint()..shader = ui.Gradient.radial(Offset.zero, h / 2, [const Color(0xFFC9C3CF).withValues(alpha: wie), const Color(0x00C9C3CF)]))
        ..restore();
    }
  }

  static void _malePflanzen(Canvas c) {
    // Alles doppelt, damit die Landschaft nahtlos weiterläuft.
    for (final ab in const [0.0, 260.0, 520.0]) {
      for (var i = 0; i < 46; i++) {
        final x = ab + wuerfel(i + 60) * 260, y = 1 + 11 * wuerfel(i + 90), h = 1.6 + 2.6 * wuerfel(i + 30), p = strich(mische(_gras, const Color(0xFF6B5B3E), wuerfel(i)), 0.42);
        for (var k = -2; k <= 2; k++) {
          c.drawPath(Path()..moveTo(x + k * 0.5, y)..quadraticBezierTo(x + k * 0.8, y - h * 0.7, x + k * 1.35 + 0.5, y - h), p);
        }
      }
      for (final (x, w) in const [(70.0, 17.0), (150.0, 22.0), (232.0, 14.0)]) {
        c
          ..drawOval(Rect.fromLTWH(ab + x, 5, w, 2.6), Paint()..color = const Color(0xFF3F4257))
          ..drawOval(Rect.fromLTWH(ab + x + w * 0.2, 5.4, w * 0.4, 0.7), Paint()..color = const Color(0xFF8D7484));
      }
      _baum(c, Offset(ab + 24, 0.6), 1, 1);
      _baum(c, Offset(ab + 178, 0.4), 0.72, -1);
      // Ein Wegweiser, den der Wind verdreht hat.
      c
        ..save()
        ..translate(ab + 118, 0.6)
        ..rotate(-0.08)
        ..drawRect(const Rect.fromLTRB(-0.7, -19, 0.7, 0), Paint()..color = const Color(0xFF241D1B))
        ..drawPath(Path()..moveTo(-3, -18.4)..lineTo(11, -17.4)..lineTo(13.4, -15.6)..lineTo(11, -14)..lineTo(-3, -14.6)..close(), Paint()..color = const Color(0xFF3B2E28))
        ..restore();
    }
  }

  static void _baum(Canvas c, Offset o, double g, double seite) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g * seite, g);
    final p = Paint()..color = _nacht;
    c.drawPath(
      Path()
        ..moveTo(-3.4, 0)
        ..cubicTo(-1.4, -8, -2.6, -18, 0.2, -27)
        ..lineTo(2.4, -26)
        ..cubicTo(1.4, -18, 2.6, -8, 4, 0)
        ..close(),
      p,
    );
    for (final (x, y, x2, y2, x3, y3, w) in const [
      (0.6, -22.0, -6.0, -29.0, -13.0, -30.0, 1.4),
      (1.2, -25.0, 3.0, -36.0, 11.0, -41.0, 1.6),
      (0.8, -24.0, -1.0, -35.0, -5.0, -44.0, 1.4),
      (1.6, -18.0, 7.0, -23.0, 15.0, -24.0, 1.1),
      (-7.0, -29.4, -11.0, -34.0, -11.0, -39.0, 0.7),
      (6.0, -38.6, 8.0, -44.0, 7.0, -49.0, 0.7),
      (9.0, -23.6, 13.0, -29.0, 17.0, -30.0, 0.6),
    ]) {
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x2, y2, x3, y3), strich(_nacht, w));
    }
    c.restore();
  }

  void _spritzer(Canvas c, double seit, int mal) {
    if (seit > 0.9) return;
    final p = Paint()..color = const Color(0xFF4A3B31);
    for (var i = 0; i < 16; i++) {
      final r = wuerfel(i + mal * 31), vx = (r - 0.5) * 34, vy = -(12 + 16 * wuerfel(i + mal * 17)) * (mal == 3 ? 1.35 : 0.8), x = (i.isEven ? 3.0 : 31.0) + vx * seit, y = vy * seit + 34 * seit * seit;
      if (y < 1.4) c.drawCircle(Offset(x, y), 0.45 + 0.6 * wuerfel(i + 8), p);
    }
  }

  void _kutsche(Canvas c, double weg, Ankunftsstand a, double tief, double t) {
    final faehrt = a.fertigHer(_bitten) > 0.4 ? 1.0 : 0.0, wippt = faehrt * 0.45 * math.sin(weg * 0.55) + (a.i <= _bitten ? 0.18 * math.sin(t * 1.3) : 0);
    // Deichsel und Zügel zum Pferd.
    c
      ..drawLine(const Offset(36, -7.5), const Offset(56, -13), strich(const Color(0xFF2B211E), 0.9))
      ..drawPath(Path()..moveTo(37, -27)..quadraticBezierTo(54, -21, 71, -26.6), strich(const Color(0xFF17120F), 0.35));
    void rad(Offset o, double r) {
      c
        ..save()
        ..translate(o.dx, o.dy + tief)
        ..rotate(weg / r);
      c
        ..drawCircle(Offset.zero, r, strich(const Color(0xFF17120F), 1.15))
        ..drawCircle(Offset.zero, r - 0.95, strich(const Color(0xFF5B2B2B), 0.6));
      for (var i = 0; i < 10; i++) {
        final w = i * math.pi / 5;
        c.drawLine(Offset(math.cos(w), math.sin(w)) * 1.2, Offset(math.cos(w), math.sin(w)) * (r - 0.9), strich(const Color(0xFF6E3732), 0.5));
      }
      c
        ..drawCircle(Offset.zero, 1.5, Paint()..color = _messing)
        ..restore();
    }

    c
      ..save()
      ..translate(17, tief - wippt)
      ..rotate(-0.055 * (tief / 4.6).clamp(0.0, 1.2))
      ..translate(-17, 0);
    // Der Kasten: unten geschwungen, oben ein flaches Dach mit deinem Koffer.
    final kasten = Path()
      ..moveTo(1, -31)
      ..lineTo(27, -31)
      ..cubicTo(28, -24, 28, -18, 26, -12)
      ..cubicTo(23, -7.4, 8, -7.4, 3.6, -11.4)
      ..cubicTo(0.4, -16, 0, -24, 1, -31)
      ..close();
    c
      ..drawPath(Path()..moveTo(1, -9)..cubicTo(8, -3.4, 24, -3.4, 33, -8.4), strich(const Color(0xFF17120F), 1))
      ..drawPath(kasten, Paint()..color = _lack)
      ..save()
      ..clipPath(kasten)
      ..drawRect(const Rect.fromLTRB(-2, -17.4, 30, -5), Paint()..color = const Color(0xFF3A1720))
      ..drawRect(const Rect.fromLTRB(-2, -17.9, 30, -17.2), Paint()..color = _messing)
      ..drawRect(const Rect.fromLTRB(24, -32, 30, -5), Paint()..color = const Color(0x33FFD98C))
      ..restore()
      ..drawRRect(RRect.fromLTRBR(-0.8, -33, 28.8, -30.8, const Radius.circular(1)), Paint()..color = const Color(0xFF21161A))
      ..drawRRect(RRect.fromLTRBR(4, -39.4, 17, -33, const Radius.circular(1)), Paint()..color = const Color(0xFF6B4630))
      ..drawRect(const Rect.fromLTRB(6.4, -39.4, 7.4, -33), Paint()..color = const Color(0xFF3A2519))
      ..drawRect(const Rect.fromLTRB(13.6, -39.4, 14.6, -33), Paint()..color = const Color(0xFF3A2519));
    // Drinnen brennt ein Lämpchen, und du siehst hinaus.
    final fenster = RRect.fromLTRBR(8.6, -28.6, 21, -18.6, const Radius.circular(1.6));
    c
      ..drawRRect(fenster.inflate(0.9), Paint()..color = _messing)
      ..save()
      ..clipRRect(fenster)
      ..drawRRect(fenster, Paint()..shader = ui.Gradient.radial(const Offset(10.4, -26), 13, const [Color(0xFFFFE2A0), Color(0xFFB9773F), Color(0xFF5A332A)], const [0, 0.5, 1]))
      ..translate(13.4, -3.6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.05 * math.sin(t * 0.8));
    c
      ..restore()
      ..drawRRect(RRect.fromLTRBR(7.2, -30, 22.4, -9.4, const Radius.circular(1.2)), strich(const Color(0xFF2A1016), 0.4))
      ..drawCircle(const Offset(21, -14), 0.6, Paint()..color = _messing);
    // Laterne vorn am Kasten.
    schein(c, const Offset(29.6, -23), 21, _licht, 0.42 + 0.03 * math.sin(t * 9));
    c
      ..drawRect(const Rect.fromLTRB(28.2, -25.6, 31, -20.6), Paint()..color = const Color(0xFFFFEFC0))
      ..drawRect(const Rect.fromLTRB(28.2, -25.6, 31, -20.6), strich(const Color(0xFF17120F), 0.5))
      ..drawPath(Path()..moveTo(27.7, -25.6)..lineTo(29.6, -27.6)..lineTo(31.5, -25.6)..close(), Paint()..color = const Color(0xFF17120F));
    // Der Kutscher auf dem Bock. Beim Bitten lüpft er den Hut.
    c
      ..drawPath(Path()..moveTo(26.6, -20)..lineTo(38, -20)..lineTo(40.6, -11.6)..lineTo(39.4, -11)..lineTo(36.6, -17.6)..lineTo(27, -17.6)..close(), Paint()..color = const Color(0xFF21161A))
      ..save()
      ..clipRect(const Rect.fromLTRB(20, -70, 60, -19.4))
      ..translate(33, -9);
    final hoch = a.i == _bitten && a.mal > 0 ? stoss(a.seit, 1.5) : 0.0, gruesst = hoch > 0.12;
    _kutscher.male(
      c,
      weg: 0,
      tempo: 0,
      licht: 0.5,
      zeit: t,
      nickt: hoch * 0.3,
      beugt: hoch * 0.16,
      ohneHut: gruesst,
      hand: gruesst ? Offset(4.6 + 2 * hoch, -20 - 8.5 * hoch) : const Offset(5.6, -15.6),
      andere: const Offset(6, -14.8),
      inDerHand: !gruesst ? null : (c) => c
        ..drawRect(const Rect.fromLTRB(-2.4, -6.4, 2.4, -1), Paint()..color = const Color(0xFF1D2029))
        ..drawRect(const Rect.fromLTRB(-2.4, -2.2, 2.4, -1), Paint()..color = const Color(0xFF0D0E13))
        ..drawRRect(RRect.fromLTRBR(-4.2, -1.4, 4.2, -0.5, const Radius.circular(0.4)), Paint()..color = const Color(0xFF1D2029)),
    );
    c
      ..restore()
      ..drawRRect(RRect.fromLTRBR(29, -20.4, 39, -11.2, const Radius.circular(2)), Paint()..color = const Color(0xFF3B2A33))
      ..restore();
    rad(const Offset(4, -7.2), 7.6);
    rad(const Offset(31, -5.8), 6.2);
  }

  void _pferd(Canvas c, Offset o, double weg, Ankunftsstand a, double t) {
    final geht = sanft(a.fertigHer(_bitten), 0.3, 0.9), zieht = a.i == _bitten ? stoss(a.seit, 0.9) : 0.0;
    const fell = Color(0xFF4B3A34), dunkel = Color(0xFF322622), maehne = Color(0xFF1B1514);
    final phase = weg / 26 % 1, wippt = geht * 0.7 * math.sin(phase * 4 * math.pi);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawOval(const Rect.fromLTRB(-14, -0.6, 16, 1.6), Paint()..color = const Color(0x66000000));
    Offset fuss(double p, double bei) {
      final u = (phase + p) % 1, steht = u < 0.62, v = steht ? u / 0.62 : (u - 0.62) / 0.38;
      final x = steht ? 5.6 * (1 - 2 * v) : 5.6 * (-1 + 2 * v), y = steht ? 0.0 : -3.4 * math.sin(v * math.pi);
      return Offset(bei + x * geht - zieht * 2.4, y * geht);
    }

    void einBein(double bei, double p, Color f, {required bool vorn}) {
      final z = fuss(p, bei), h = Offset(bei + (vorn ? -0.4 : 0.8), -12.4 - wippt);
      bein(c, h, z + const Offset(0, -1.2), 6.1, strich(f, vorn ? 2.3 : 2.7), vor: vorn);
      c.drawPath(Path()..moveTo(z.dx - 1.2, z.dy)..lineTo(z.dx + 1.9, z.dy)..lineTo(z.dx + 1, z.dy - 1.9)..lineTo(z.dx - 0.9, z.dy - 1.9)..close(), Paint()..color = maehne);
    }

    einBein(-8, 0.5, dunkel, vorn: false);
    einBein(9.6, 0.25, dunkel, vorn: true);
    c
      ..save()
      ..translate(0, -wippt)
      ..rotate(zieht * 0.05);
    // Schweif.
    final sw = math.sin(t * 1.9) * 1.4;
    c.drawPath(Path()..moveTo(-12, -20)..cubicTo(-17, -19, -16 + sw, -11, -17 + sw, -6)..cubicTo(-14 + sw, -8, -12, -12, -10.6, -17)..close(), Paint()..color = maehne);
    // Kopf und Hals nicken mit.
    final nick = geht * 0.07 * math.sin(phase * 4 * math.pi + 1) + zieht * 0.24 + 0.03 * math.sin(t * 0.9);
    c
      ..save()
      ..translate(9, -19)
      ..rotate(nick)
      ..translate(-9, 19)
      ..drawPath(
        Path()
          ..moveTo(5, -21.4)
          ..cubicTo(10, -25, 12, -30, 15.2, -33.4)
          ..lineTo(18, -32)
          ..cubicTo(20, -30, 23.4, -27.4, 24.2, -25.6)
          ..cubicTo(24.6, -24, 23, -23, 21.6, -23.6)
          ..cubicTo(19, -24.6, 18, -26, 17, -26)
          ..cubicTo(16, -21, 15, -17, 12.6, -13.6)
          ..close(),
        Paint()..color = fell,
      )
      ..drawPath(Path()..moveTo(15, -33)..lineTo(15.6, -36)..lineTo(17.2, -32.8)..close(), Paint()..color = dunkel)
      ..drawPath(Path()..moveTo(4.6, -21.2)..cubicTo(8.6, -26, 10.4, -31.6, 15, -34.2)..cubicTo(14.4, -30, 12.4, -25, 7.6, -19.6)..close(), Paint()..color = maehne)
      ..drawCircle(const Offset(18.6, -29.4), 0.5, Paint()..color = const Color(0xFF0D0A0A))
      ..drawRRect(RRect.fromLTRBR(16.8, -30.6, 18.2, -28.2, const Radius.circular(0.4)), Paint()..color = const Color(0xFF17120F))
      // Zaumzeug.
      ..drawPath(Path()..moveTo(16.2, -32.6)..lineTo(20.4, -25.4)..moveTo(20, -28.4)..lineTo(20.8, -24), strich(const Color(0xFF17120F), 0.45));
    // Der Atem steht in der Luft.
    final hauch = (t * 0.55) % 1;
    schein(c, Offset(26 + hauch * 7, -25 - hauch * 2), 2 + hauch * 4, const Color(0xFFE2DEE6), 0.4 * (1 - hauch));
    c
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(-12.4, -17)
          ..cubicTo(-12.6, -22.6, -7, -22.4, -2, -21)
          ..cubicTo(3, -20.4, 7, -22.6, 10, -20.6)
          ..cubicTo(14, -18, 13.4, -12.6, 10, -11)
          ..cubicTo(4, -9.4, -3, -10, -6, -11)
          ..cubicTo(-10, -10.6, -12.4, -12.6, -12.4, -17)
          ..close(),
        Paint()..color = fell,
      )
      ..drawPath(Path()..moveTo(-1.6, -21)..quadraticBezierTo(-0.4, -15, -1.8, -10)..moveTo(6, -21.6)..quadraticBezierTo(10.6, -16, 9.6, -11), strich(const Color(0xFF17120F), 0.8))
      ..restore();
    einBein(-9.6, 0, fell, vorn: false);
    einBein(8, 0.75, fell, vorn: true);
    c.restore();
  }

  // ------------------------------------------------------------------ Die Karte

  void _maleKarte(Canvas c, Size s, Ankunftsstand a) {
    final auf = Curves.easeOutCubic.transform((a.her(_karte) / 0.8).clamp(0.0, 1.0)), dreh = a.anteil(_hinten), seite = math.cos(dreh * math.pi);
    final schmal = s.width < s.height, b = schmal ? s.width * 0.86 : math.min(s.width * 0.44, s.height * 0.8), h = b * 0.62;
    c
      ..drawRect(Offset.zero & s, Paint()..color = Color.fromRGBO(10, 8, 12, 0.55 * auf))
      ..save()
      ..translate(s.width / 2, s.height * (schmal ? 0.34 : 0.4) + s.height * (1 - auf))
      ..rotate(-0.035 + 0.02 * dreh)
      ..scale(seite.abs().clamp(0.02, 1.0), 1)
      ..scale(b / 100);
    final r = Rect.fromCenter(center: Offset.zero, width: 100, height: h / b * 100);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.8, 1.6)), const Radius.circular(1.6)), Paint()..color = const Color(0x80000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6)), Paint()..color = const Color(0xFFF3EAD3))
      ..drawRRect(RRect.fromRectAndRadius(r.deflate(3), const Radius.circular(1)), strich(const Color(0xFFB08A45), 0.55))
      ..drawRRect(RRect.fromRectAndRadius(r.deflate(4.2), const Radius.circular(1)), strich(const Color(0xFFB08A45), 0.25));
    if (seite >= 0) {
      _rabe(c, Offset(0, r.top + 13));
      final teile = zitat(3).split('. '), name = teile.length > 1 ? teile.removeLast().replaceFirst(RegExp(r'\.$'), '') : '';
      const tinte = Color(0xFF2B2430), hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.15);
      schreibe(c, teile.map((x) => x.endsWith('.') ? x : '$x.').join('\n'), const Offset(0, 5), gross: 6.6, farbe: tinte, stil: hand, breite: 88);
      schreibe(c, name, Offset(14, r.bottom - 11), gross: 7.2, farbe: const Color(0xFF6B1F2A), stil: hand, breite: 70, winkel: -0.05);
    } else {
      // Auf der Rückseite steht der Pudding. Er wackelt.
      c.scale(-1, 1);
      _pudding(c, a.zeit);
    }
    c.restore();
  }

  static void _rabe(Canvas c, Offset o) => c
    ..save()
    ..translate(o.dx, o.dy)
    ..drawPath(
      Path()
        ..moveTo(-9, 3)
        ..cubicTo(-6, 0, -4, -4, 1, -5)
        ..cubicTo(3, -6.4, 5.4, -5.6, 5.8, -4)
        ..lineTo(9.2, -3.2)
        ..lineTo(5.8, -2.4)
        ..cubicTo(5, 1.6, 1.6, 3.4, -2, 3)
        ..close(),
      Paint()..color = const Color(0xFF1E1A22),
    )
    ..drawCircle(const Offset(4, -4.1), 0.5, Paint()..color = const Color(0xFFF3EAD3))
    ..drawLine(const Offset(0, 3), const Offset(-0.6, 6), strich(const Color(0xFF1E1A22), 0.5))
    ..drawLine(const Offset(1.6, 2.8), const Offset(1.6, 6), strich(const Color(0xFF1E1A22), 0.5))
    ..restore();

  static void _pudding(Canvas c, double t) {
    final w = math.sin(t * 5) * 1.1;
    c
      ..drawOval(const Rect.fromLTRB(-27, 10, 27, 19), Paint()..color = const Color(0xFFD9CDB2))
      ..drawOval(const Rect.fromLTRB(-24, 10.6, 24, 17), Paint()..color = const Color(0xFFEDE4CC))
      ..drawPath(
        Path()
          ..moveTo(-17, 14)
          ..cubicTo(-16, 2, -13 + w, -7, -11 + w, -11)
          ..quadraticBezierTo(w, -15, 11 + w, -11)
          ..cubicTo(13 + w, -7, 16, 2, 17, 14)
          ..quadraticBezierTo(0, 19, -17, 14)
          ..close(),
        Paint()..color = const Color(0xFF7A4A33),
      )
      ..drawPath(
        Path()
          ..moveTo(-12.4 + w, -7)
          ..quadraticBezierTo(-10 + w, -13, w, -13.4)
          ..quadraticBezierTo(10 + w, -13, 12.4 + w, -7)
          ..quadraticBezierTo(10 + w * 0.8, 0, 7.4 + w * 0.7, -4.6)
          ..quadraticBezierTo(4 + w * 0.7, 4.6, 0.6 + w * 0.7, -4)
          ..quadraticBezierTo(-3 + w * 0.7, 1.6, -6 + w * 0.8, -4.6)
          ..quadraticBezierTo(-9.6 + w * 0.8, -1, -12.4 + w, -7)
          ..close(),
        Paint()..color = const Color(0xFFF6E3B0),
      )
      ..drawCircle(Offset(w * 1.1, -16), 2.6, Paint()..color = const Color(0xFFB3202F))
      ..drawPath(Path()..moveTo(w * 1.1, -18)..quadraticBezierTo(3 + w, -23, 7 + w, -22), strich(const Color(0xFF3F5A35), 0.6))
      ..drawCircle(Offset(-0.8 + w * 1.1, -16.9), 0.7, Paint()..color = const Color(0xFFF1B7B0));
    for (var i = 0; i < 3; i++) {
      final h = (t * 0.45 + i / 3) % 1, x = -8.0 + i * 8;
      c.drawPath(Path()..moveTo(x, -19 - h * 8)..quadraticBezierTo(x + 2.4, -21.6 - h * 8, x, -24 - h * 8)..quadraticBezierTo(x - 2.4, -26.4 - h * 8, x, -29 - h * 8), strich(Color.fromRGBO(120, 96, 76, 0.34 * math.sin(h * math.pi)), 0.7));
    }
  }

  // ------------------------------------------------------------------ Die Scheibe

  static ui.Picture? _haus;
  static Size? _hausFuer;

  /// Der Blick aus der Kutsche: erst beschlagen, dann das Haus auf dem Hügel.
  void _maleScheibe(Canvas c, Size s, Ankunftsstand a) {
    if (_hausFuer != s) {
      _hausFuer = s;
      _haus = aufnahme((c) => _aussicht(c, s, klar: true));
    }
    final frei = sanft(a.fertigHer(_scheibe), 0, 0.8);
    void warm(Canvas c) {
      c.save();
      final b = buehne(c, s, sicht: 96);
      _rauch(c, b, a.zeit);
      c.restore();
    }

    if (frei < 1) {
      _aussicht(c, s, klar: false);
      if (a.spuren.isNotEmpty || frei > 0) {
        final p = Path(), r = math.min(s.height * 0.12, s.width * 0.15);
        for (final (i, o) in a.spuren.indexed) {
          p.addOval(Rect.fromCenter(center: Offset(o.dx * s.width, o.dy * s.height), width: r * (1.9 + 0.3 * wuerfel(i)), height: r * (1.6 + 0.3 * wuerfel(i + 5))));
        }
        if (frei > 0) p.addOval(Rect.fromCircle(center: Offset(s.width / 2, s.height * 0.4), radius: s.longestSide * frei));
        c
          ..save()
          ..clipPath(p)
          ..drawPicture(_haus!);
        warm(c);
        c.restore();
      }
      _tropfen(c, s, a);
    } else {
      c.drawPicture(_haus!);
      warm(c);
    }
    _rahmen(c, s, a);
  }

  /// Von draußen läuft Wasser über die Scheibe.
  void _tropfen(Canvas c, Size s, Ankunftsstand a) {
    final p = strich(const Color(0x40FFFFFF), s.height * 0.003);
    for (var i = 0; i < 14; i++) {
      final x = s.width * (0.12 + 0.76 * wuerfel(i + 2)), y = s.height * ((wuerfel(i + 40) + a.zeit * (0.02 + 0.03 * wuerfel(i))) % 1) * 0.8;
      c
        ..drawLine(Offset(x, y - s.height * 0.05 * wuerfel(i + 12)), Offset(x, y), p)
        ..drawCircle(Offset(x, y), s.height * 0.004, Paint()..color = const Color(0x66FFFFFF));
    }
  }

  static void _aussicht(Canvas c, Size s, {required bool klar}) {
    c.save();
    final b = buehne(c, s, sicht: 96);
    if (!klar) {
      // Beschlagen: nur Farben, keine Umrisse, und das Licht der Laterne darin.
      verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, b.tief + 1), const [Color(0xFF5A5768), Color(0xFF8B8390), Color(0xFFA99A98), Color(0xFF6F6870)], const [0, 0.4, 0.62, 1]);
      schein(c, Offset(b.breit * 0.5, -b.hoch * 0.42), 46, const Color(0xFFE9DFC6), 0.25);
      c.restore();
      return;
    }
    _himmel(c, b);
    final m = b.breit / 2;
    c
      ..drawPicture(_huegelFern)
      ..drawPath(
        Path()
          ..moveTo(-4, 2)
          ..lineTo(-4, -4)
          ..cubicTo(m - 60, -6, m - 44, -18, m - 26, -20)
          ..lineTo(m + 30, -20)
          ..cubicTo(m + 46, -18, m + 62, -4, b.breit + 4, -3)
          ..lineTo(b.breit + 4, 2)
          ..close(),
        Paint()..color = const Color(0xFF1F1D2A),
      );
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), const [Color(0xFF26232A), Color(0xFF131118)]);
    // Der Weg hinauf.
    c.drawPath(
      Path()
        ..moveTo(m - 8, b.tief)
        ..cubicTo(m + 26, 6, m - 34, -2, m - 12, -10)
        ..cubicTo(m + 6, -14, m - 4, -17, m + 1, -20)
        ..lineTo(m + 4, -20)
        ..cubicTo(m + 2, -16, m + 14, -15, m - 4, -9)
        ..cubicTo(m - 20, -2, m + 44, 6, m + 16, b.tief)
        ..close(),
      Paint()..color = const Color(0xFF4A4048),
    );
    _villa(c, m);
    c.restore();
  }

  /// Vierzehn Schornsteine: Stelle und Höhe, von links nach rechts.
  static const _schlote = <(double, double)>[
    (-23, -39), (-19.5, -41), (-16, -46), (-12.4, -47), (-8.6, -50), (-4.6, -51.6), (-1, -54),
    (3, -54), (6.6, -51.4), (10.6, -50), (14.6, -47.4), (18.4, -46), (22.4, -42), (26, -39.4),
  ];

  /// Über neun davon flimmert es, die übrigen sehen zu.
  static const _warm = {0, 2, 3, 5, 6, 8, 9, 11, 13};

  static void _aufDemHuegel(Canvas c, double m) => c
    ..translate(m + 1, -20)
    ..scale(0.8)
    ..translate(0, 23.4);

  static void _villa(Canvas c, double m) {
    const wand = Color(0xFF14131C), dach = Color(0xFF0E0D14), fenster = Color(0xFFF0B95E);
    c.save();
    _aufDemHuegel(c, m);
    final p = Paint()..color = wand, d = Paint()..color = dach;
    for (final (x, y) in _schlote) {
      c
        ..drawRect(Rect.fromLTRB(x - 0.85, y, x + 0.85, y + 14), d)
        ..drawRect(Rect.fromLTRB(x - 1.25, y, x + 1.25, y + 1), d);
    }
    c
      ..drawRect(const Rect.fromLTRB(-26, -34, 29, -23), p)
      ..drawRect(const Rect.fromLTRB(-10, -44, 13, -23), p)
      ..drawPath(Path()..moveTo(-28, -33.6)..lineTo(-22, -38.4)..lineTo(-10, -41)..lineTo(-10, -33.6)..close(), d)
      ..drawPath(Path()..moveTo(31, -33.6)..lineTo(25, -38.4)..lineTo(13, -41)..lineTo(13, -33.6)..close(), d)
      ..drawPath(Path()..moveTo(-12, -43.6)..lineTo(-6, -49.4)..lineTo(9, -49.4)..lineTo(15, -43.6)..close(), d)
      // Turm links, Giebel in der Mitte.
      ..drawRect(const Rect.fromLTRB(-29, -40, -23.6, -23), p)
      ..drawPath(Path()..moveTo(-30, -39.8)..lineTo(-26.3, -48)..lineTo(-22.6, -39.8)..close(), d)
      ..drawPath(Path()..moveTo(-3, -43.6)..lineTo(1.6, -49.6)..lineTo(6.2, -43.6)..close(), p);
    final an = Paint()..color = fenster, aus = Paint()..color = const Color(0xFF2B2A3A);
    for (final (i, x) in const [-20.0, -16.0, -12.6, -7.0, -3.0, 5.4, 9.4, 15.6, 19.4, 23.6].indexed) {
      c.drawRect(Rect.fromLTWH(x, -31, 1.7, 3), i % 3 == 1 ? aus : an);
    }
    for (final (i, x) in const [-7.0, -3.0, 5.4, 9.4].indexed) {
      c.drawRect(Rect.fromLTWH(x, -39.6, 1.7, 3), i == 2 ? an : aus);
    }
    c
      ..drawRect(const Rect.fromLTRB(-27.2, -36.4, -25.4, -33), an)
      ..drawPath(Path()..moveTo(-0.6, -23)..lineTo(-0.6, -27)..arcToPoint(const Offset(3.4, -27), radius: const Radius.circular(2))..lineTo(3.4, -23)..close(), an);
    schein(c, const Offset(1.4, -25), 14, fenster, 0.4);
    c.restore();
  }

  void _rauch(Canvas c, Buehne b, double t) {
    _aufDemHuegel(c, b.breit / 2);
    for (final i in _warm) {
      final (x, y) = _schlote[i];
      final p = Path()..moveTo(x, y - 0.6);
      for (var h = 1.0; h <= 9; h += 1) {
        p.lineTo(x + math.sin(h * 0.9 - t * 4 + i) * 0.35 * (1 + h * 0.12), y - 0.6 - h);
      }
      c
        ..drawPath(p, strich(Color.fromRGBO(255, 214, 150, 0.32 + 0.1 * math.sin(t * 3 + i)), 0.55))
        ..drawPath(p.shift(const Offset(0.8, 0)), strich(const Color(0x30FFE9C0), 0.4));
    }
  }

  /// Rahmen und Vorhang der Kutsche, dazu dein Ärmel beim Wischen.
  void _rahmen(Canvas c, Size s, Ankunftsstand a) {
    final d = math.min(s.width, s.height) * 0.045, wackelt = math.sin(a.zeit * 5) * d * 0.05;
    if (a.hand case final h?) {
      final o = Offset(h.dx * s.width, h.dy * s.height), g = math.min(s.height, s.width) * 0.052, coat = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
      final weg = Offset(s.width * 0.18, s.height * 0.5);
      c
        ..drawLine(o + weg * 0.12, o + weg * 1.6, strich(mische(coat, _nacht, 0.35), g * 2.5))
        ..drawLine(o + weg * 0.1, o + weg * 0.14, strich(const Color(0xFFEDE3CC), g * 2.2))
        ..drawOval(Rect.fromCenter(center: o, width: g * 2.5, height: g * 2.2), Paint()..color = haut);
      for (var i = 0; i < 4; i++) {
        c.drawLine(o + Offset(-g * 0.9 + i * g * 0.56, -g * 0.3), o + Offset(-g * 1.25 + i * g * 0.7, -g * (1.6 + (i == 1 || i == 2 ? 0.3 : 0))), strich(haut, g * 0.52));
      }
      c.drawLine(o + Offset(-g * 0.8, g * 0.3), o + Offset(-g * 1.9, -g * 0.2), strich(haut, g * 0.55));
    }
    final aussen = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & s)
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(d * 1.4, d * 1.2 + wackelt, s.width - d * 1.4, s.height + d * 3), Radius.circular(d * 1.4)));
    c
      ..drawPath(aussen, Paint()..color = const Color(0xFF2A141A))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(d * 1.4, d * 1.2 + wackelt, s.width - d * 1.4, s.height + d * 3), Radius.circular(d * 1.4)), strich(_messing, d * 0.16));
    // Vorhänge, zur Seite gebunden.
    for (final seite in const [0, 1]) {
      c
        ..save()
        ..translate(seite == 0 ? 0 : s.width, 0)
        ..scale(seite == 0 ? 1 : -1, 1);
      final v = Path()
        ..moveTo(0, 0)
        ..lineTo(d * 5.6, 0)
        ..cubicTo(d * 5.4, s.height * 0.2, d * 4.2 + wackelt * 3, s.height * 0.34, d * 1.7, s.height * 0.42)
        ..cubicTo(d * 2.6, s.height * 0.5, d * 2.8 - wackelt * 2, s.height * 0.62, d * 2.4, s.height * 0.8)
        ..lineTo(0, s.height * 0.8)
        ..close();
      c.drawPath(v, Paint()..color = const Color(0xFF6B2230));
      for (var i = 1; i < 5; i++) {
        c.drawPath(Path()..moveTo(d * 1.15 * i, 0)..quadraticBezierTo(d * 1.05 * i, s.height * 0.26, d * (0.7 + i * 0.2), s.height * 0.41), strich(const Color(0xFF4A1520), d * 0.12));
      }
      c
        ..drawLine(Offset(0, s.height * 0.415), Offset(d * 1.95, s.height * 0.425), strich(_messing, d * 0.34))
        ..restore();
    }
  }

  // ------------------------------------------------------------------ Die Brücke

  void _maleBruecke(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 104), t = a.her(_bruecke), z = a.zeit, m = b.breit * 0.42;
    _himmel(c, b);
    c
      ..drawPicture(_huegelFern)
      ..save()
      ..translate(-60, 0)
      ..drawPicture(_huegelNah)
      ..restore();
    verlauf(c, Rect.fromLTRB(0, -1, b.breit, b.tief + 1), const [Color(0xFF2B2A2E), Color(0xFF141219)]);
    // Der Fluss steigt, ganz ohne Eile.
    final hoch = 1.5 + 7.6 * sanft(t, 0.8, 7.5);
    // Ufer rechts, wohin die Kutsche fährt.
    c.drawPath(Path()..moveTo(m + 38, 3)..cubicTo(m + 44, -3.4, m + 50, -5, b.breit + 4, -5)..lineTo(b.breit + 4, b.tief)..lineTo(m + 38, b.tief)..close(), Paint()..color = _moor);
    final fern = math.min(1.0, t / 7);
    c
      ..save()
      ..translate(m + 44 + 30 * fern, -4.6)
      ..scale(0.62 - 0.2 * fern);
    _kutscheHinten(c, z);
    c.restore();
    // Die Brücke: drei Bögen, die einer nach dem anderen verschwinden.
    final stein = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(m - 46, 8)
      ..lineTo(m - 46, -6)
      ..quadraticBezierTo(m, -19, m + 46, -6)
      ..lineTo(m + 46, 8)
      ..close();
    for (final (x, r) in [(m - 27.0, 8.0), (m, 10.0), (m + 27.0, 8.0)]) {
      stein.addPath(Path()..moveTo(x - r, 8)..lineTo(x - r, 1)..arcToPoint(Offset(x + r, 1), radius: Radius.circular(r))..lineTo(x + r, 8)..close(), Offset.zero);
    }
    c
      ..drawPath(stein, Paint()..color = const Color(0xFF4B4653))
      ..drawPath(Path()..moveTo(m - 46, -6)..quadraticBezierTo(m, -19, m + 46, -6), strich(const Color(0xFF6A6370), 1.8));
    for (var i = 0; i < 34; i++) {
      final x = m - 44 + wuerfel(i + 3) * 88, dy = -6 - 6.4 * (1 - math.pow((x - m) / 46, 2)), y = dy + 2.4 + 3 * wuerfel(i + 70);
      c.drawLine(Offset(x, y), Offset(x + 2.2, y), strich(const Color(0xFF3B3743), 0.4));
    }
    // Zwei Brückenlaternen. Die linke geht aus, wenn das Wasser sie erreicht hat.
    for (final (x, an) in [(m - 38.0, 1 - sanft(t, 5.2, 5.5)), (m + 38.0, 1.0)]) {
      schein(c, Offset(x, -20), 15, _licht, 0.5 * an);
      c
        ..drawLine(Offset(x, -8), Offset(x, -18.4), strich(const Color(0xFF17151D), 0.8))
        ..drawRect(Rect.fromCenter(center: Offset(x, -20), width: 2.4, height: 3.4), Paint()..color = mische(const Color(0xFF2B2833), const Color(0xFFFFEFC0), an))
        ..drawPath(Path()..moveTo(x - 1.8, -21.7)..lineTo(x, -23.6)..lineTo(x + 1.8, -21.7)..close(), Paint()..color = const Color(0xFF17151D));
    }
    // Das Wasser, in drei Lagen, vorn das hellste.
    for (final (i, (dy, f)) in const [(0.0, Color(0xFF39405A)), (2.6, Color(0xFF2F3650)), (6.0, Color(0xFF252A42))].indexed) {
      final y = 7.0 - hoch * 1.6 + dy, p = Path()..moveTo(-2, b.tief + 1);
      for (var x = -2.0; x <= b.breit + 4; x += 3) {
        p.lineTo(x, y - 0.55 * math.sin(x * 0.21 + z * (1.4 + i * 0.4) + i * 2));
      }
      c.drawPath(p..lineTo(b.breit + 4, b.tief + 1)..close(), Paint()..color = f);
      for (var k = 0; k < 7; k++) {
        final x = (wuerfel(k + i * 11) * b.breit + z * (3 + i)) % (b.breit + 16) - 8;
        c.drawLine(Offset(x, y + 1.3), Offset(x + 5 + 4 * wuerfel(k), y + 1.3), strich(const Color(0x408FA0C8), 0.35));
      }
    }
    // Ein Ast treibt vorbei.
    final x = (z * 4.2) % (b.breit + 30) - 15, y = 7.2 - hoch * 1.6 + 2.2 + 0.4 * math.sin(z * 1.7);
    c.drawPath(Path()..moveTo(x, y)..lineTo(x + 11, y - 0.8)..moveTo(x + 5, y - 0.4)..lineTo(x + 8, y - 3.4), strich(const Color(0xFF17131A), 0.9));
    _nebel(c, b, 1, 13, z * 2.4, 0.26);
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  void _kutscheHinten(Canvas c, double z) {
    final w = 0.4 * math.sin(z * 4);
    c
      ..drawOval(const Rect.fromLTRB(-9, -1, 13, 1.6), Paint()..color = const Color(0x66000000))
      ..drawRRect(RRect.fromLTRBR(-7, -24 + w, 9, -6 + w, const Radius.circular(2.6)), Paint()..color = _lack)
      ..drawRRect(RRect.fromLTRBR(-3, -21 + w, 5, -14.6 + w, const Radius.circular(1.2)), Paint()..color = const Color(0xFFE0A458))
      ..drawRRect(RRect.fromLTRBR(-8, -26 + w, 10, -23.6 + w, const Radius.circular(0.8)), Paint()..color = const Color(0xFF21161A))
      ..drawRect(Rect.fromLTRB(-4, -31 + w, 5, -26 + w), Paint()..color = const Color(0xFF6B4630));
    for (final x in const [-8.4, 10.4]) {
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, -6), width: 2.6, height: 12), strich(const Color(0xFF17120F), 1))
        ..drawLine(Offset(x, -11), Offset(x, -1), strich(const Color(0xFF6E3732), 0.4));
    }
    schein(c, Offset(12, -18 + w), 12, _licht, 0.55);
    c.drawCircle(Offset(12, -18 + w), 1.1, Paint()..color = const Color(0xFFFFEFC0));
  }
}
