import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, zwei Uhr nachmittags: Man hört die Butter hart werden, der Kahn fährt zur Stadt, und ein Koffer steht schon da.
class AnkunftDerRand extends Ankunftsbild {
  AnkunftDerRand(super.look);

  static const _butter = 0, _decke = 1, _kahn = 2, _koffer = 3, _rand = 4;

  @override
  List<String> get atmo => const ['atmo_keller', 'atmo_salon', 'atmo_moor', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_ra8_lauschen, Icons.hearing_rounded, dauer: 4.4, klang: (n) {
      if (n == 7 || n == 13 || n == 18) Klang.instanz.spiele('eigen_knie', varianten: 1, laut: 0.25);
    })),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_ra8_decke, Icons.bed_outlined, richtung: AxisDirection.left, dauer: 2.2, klang: (n) {
      if (n == 1 || n == 12) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.6);
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.treffen((l) => l.ankunft_ra8_rudern, Icons.rowing_rounded, mal: 3, takt: 1.9, pause: 0.9, klang: (_) => Klang.instanz.spiele('pass_ruder', varianten: 2, laut: 0.8))),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, klang: () => Klang.instanz.spiele('ding_koffer', varianten: 1, laut: 0.5)),
    Augenblick(zeile: 4, nach: 0.7, tat: Tat.ziehen((l) => l.ankunft_ra8_rand, Icons.search_rounded, dauer: 3, ab: 1, klang: (n) {
      if (n == 1) Klang.instanz.spiele('hand_blatt', varianten: 2, laut: 0.5);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _butter:
        _maleButter(c, b, a);
      case _decke:
        _maleDecke(c, b, a);
      case _kahn:
        _maleKahn(c, b, a);
      case _koffer:
        _maleKoffer(c, b, a);
      default:
        _maleRand(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ So still

  void _maleButter(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.45 : 1.12), m = b.breit / 2, t = a.zeit, p = a.anteil(_butter);
    Villa.raum(c, b, m, ton: const Color(0xFF7A5A3A), hell: 0.6);
    Villa.standuhr(c, Offset(m - 27, 0), 14, pendel: math.sin(t * 2.1), hell: 0.7);
    if (b.breit > 90) Villa.ahne(c, Offset(m + 38, -34), 0, hell: 0.6, g: 1.2);
    // Der Speiseschrank: feines Gitter in den Türen, dahinter ist es kühl.
    final holz = Villa.eiche(0.8), r = Rect.fromLTRB(m - 1, -36, m + 25, 0);
    c
      ..drawRect(Rect.fromLTRB(r.left + 1, -2, r.left + 3.4, 1.4), Paint()..color = mische(holz, Colors.black, 0.3))
      ..drawRect(Rect.fromLTRB(r.right - 3.4, -2, r.right - 1, 1.4), Paint()..color = mische(holz, Colors.black, 0.3))
      ..drawRect(r.translate(0, -1), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(r.left - 1.4, r.top - 2.8, r.right + 1.4, r.top - 0.6), Paint()..color = mische(holz, Colors.white, 0.12))
      ..drawRect(Rect.fromLTRB(r.left + 2, r.top + 1.4, r.right - 2, -3.4), Paint()..color = const Color(0xFF26303A));
    for (final y in const [-25.0, -14.4]) {
      c.drawRect(Rect.fromLTRB(r.left + 2, y, r.right - 2, y + 0.9), Paint()..color = holz);
    }
    // Oben Käse und Eier, unten Krüge, in der Mitte die Butter.
    c
      ..drawPath(Path()..moveTo(m + 4, -25)..lineTo(m + 11, -25)..lineTo(m + 11, -28.6)..close(), Paint()..color = const Color(0xFFE8B84A))
      ..drawCircle(Offset(m + 9.4, -26.1), 0.5, Paint()..color = const Color(0xFFC08F2C));
    for (var i = 0; i < 3; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(m + 15.4 + 2.4 * i, -26.3), width: 2, height: 2.6), Paint()..color = const Color(0xFFEFD7BC));
      c.drawRRect(RRect.fromLTRBAndCorners(m + 3.6 + 6.4 * i, -10.4, m + 8 + 6.4 * i, -3.4, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6)), Paint()..color = [const Color(0xFF9A5A3A), const Color(0xFFCFC2A8), const Color(0xFF5E7A86)][i]);
    }
    final o = Offset(m + 12, -14.4), knack = [0.35, 0.65, 0.9].map((k) => (1 - (p - k).abs() / 0.06).clamp(0.0, 1.0)).reduce(math.max);
    c
      ..drawOval(Rect.fromLTRB(o.dx - 6, o.dy - 1.1, o.dx + 6, o.dy + 0.1), Paint()..color = const Color(0xFFF3EFE6))
      ..drawRRect(RRect.fromLTRBR(o.dx - 4, o.dy - 4.6 + 0.4 * (1 - p), o.dx + 4, o.dy - 0.6, Radius.circular(1.4 - 1.1 * p)), Paint()..color = mische(const Color(0xFFFFE27A), const Color(0xFFF4DB92), p))
      ..drawRect(Rect.fromLTRB(o.dx - 3.2, o.dy - 4.2, o.dx + 1.6, o.dy - 3.6), Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - p)));
    // Sie wird hart. Das hört man.
    for (var i = 0; i < 5; i++) {
      final w = -math.pi * (0.12 + 0.76 * i / 4), q = o + const Offset(0, -3) + Offset(math.cos(w) * 6, math.sin(w) * 4.4);
      c.drawLine(q, q + Offset(math.cos(w), math.sin(w)) * 2, strich(const Color(0xFFFFF3C0).withValues(alpha: knack), 0.5));
    }
    // Das Gitter davor, und der Knauf.
    final gitter = strich(const Color(0x3DC9D3DA), 0.2);
    for (var x = r.left + 3; x < r.right - 2; x += 1.6) {
      c.drawLine(Offset(x, r.top + 1.4), Offset(x, -3.4), gitter);
    }
    for (var y = r.top + 2.4; y < -3.4; y += 1.6) {
      c.drawLine(Offset(r.left + 2, y), Offset(r.right - 2, y), gitter);
    }
    c
      ..drawRect(Rect.fromLTRB(m + 11.4, r.top + 1.4, m + 12.6, -3.4), Paint()..color = holz)
      ..drawCircle(Offset(m + 12, -19), 0.8, Paint()..color = Villa.messing);
    // Du, das Ohr am Schrank, eine Hand schon mahnend erhoben: Pst.
    c
      ..save()
      ..translate(m - 8.6 + 2.6 * p, 1.2);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.12 + 0.08 * p, nickt: 0.1 * p, hand: const Offset(6.4, -18.4), andere: Offset(-3.4, -20 - 1.4 * knack), augenZu: p > 0.12);
    c.restore();
    c.restore();
  }

  // ------------------------------------------------------------------ Bis zum Kinn

  void _maleDecke(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_decke), da = sanft(a.fertigHer(_decke), 0.2, 1.2);
    Villa.raum(c, b, m, ton: const Color(0xFF4A5E7A), hell: 0.62);
    Villa.fenster(c, Rect.fromLTRB(m + 30, -46, m + 50, -18), (c, r) => Villa.flut(c, r, t), vorhang: const Color(0xFF4E5E86));
    if (b.breit > 100) Villa.kamin(c, Offset(m - 48, 0), 0.25, t, hell: 0.5);
    // Der Himmel über dem Bett.
    const holz = Color(0xFF6A4030), stoff = Color(0xFF4E5E86);
    c
      ..drawRect(Rect.fromLTRB(m - 25, -46, m - 23, 1), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(m + 21, -46, m + 23, 1), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(m - 26.4, -49, m + 24.4, -45), Paint()..color = holz);
    for (var i = 0; i < 12; i++) {
      final x = m - 26 + i * 4.2;
      c.drawPath(Path()..moveTo(x, -45)..lineTo(x + 4.2, -45)..lineTo(x + 4.2, -42)..quadraticBezierTo(x + 2.1, -40, x, -42)..close(), Paint()..color = i.isEven ? stoff : mische(stoff, Colors.black, 0.14));
    }
    // Mrs Hobbs dahinter, ihre Hand führt den Saum.
    final saum = m + 9 - 22.4 * p, x = saum + 9;
    Villa.hobbs.male(c, Offset(x, -2), zeit: t, links: true, licht: 1, beugt: 0.16 - 0.12 * da, nickt: 0.2, hand: Offset.lerp(const Offset(7, -14), const Offset(3, -15.4), da), andere: Offset.lerp(const Offset(6, -14.4), const Offset(2, -15), da), augenZu: da > 0.6);
    // Das Bett, das Kissen, der alte Herr.
    c
      ..drawRRect(RRect.fromLTRBAndCorners(m - 27, -24, m - 23.4, 1, topLeft: const Radius.circular(2.4), topRight: const Radius.circular(1)), Paint()..color = mische(holz, Colors.white, 0.08))
      ..drawRRect(RRect.fromLTRBR(m - 24, -11, m + 22, -4, const Radius.circular(1.4)), Paint()..color = const Color(0xFFF2EBDC))
      ..drawRect(Rect.fromLTRB(m - 24, -5, m + 22, -1.6), Paint()..color = holz)
      ..drawPath(Path()..moveTo(m - 23.4, -11)..quadraticBezierTo(m - 23, -15.4, m - 17, -15)..quadraticBezierTo(m - 11.6, -14.6, m - 12, -11)..close(), Paint()..color = Colors.white)
      ..save()
      ..translate(m + 8, -12.4)
      ..rotate(-math.pi / 2);
    Villa.edmund.male(c, Offset.zero, zeit: 0, licht: 1, augenZu: true, schatten: false, nickt: 0.08, hand: const Offset(2.6, -13.4), andere: const Offset(2.8, -12.6));
    c.restore();
    // Die Decke folgt der Hand, bis zum Kinn.
    final d = Path()
      ..moveTo(saum, -15.8)
      ..quadraticBezierTo(saum + 8, -17.4, m + 14, -15)
      ..quadraticBezierTo(m + 22.4, -14, m + 22.4, -9)
      ..lineTo(m + 22.4, -1)
      ..lineTo(saum - 1, -1)
      ..quadraticBezierTo(saum - 2, -8, saum, -15.8)
      ..close();
    c
      ..drawPath(d, Paint()..color = const Color(0xFF8A3040))
      ..save()
      ..clipPath(d);
    for (var k = 0; k < 9; k++) {
      final x = m + 20 - k * 6.4;
      c.drawPath(Path()..moveTo(x, -20)..quadraticBezierTo(x - 1.4, -10, x + 0.6, 0), strich(const Color(0x33201018), 0.6));
      for (var y = -12.0; y < 0; y += 5) {
        c.drawCircle(Offset(x - 3, y), 0.7, Paint()..color = const Color(0xFFD7AE5C));
      }
    }
    c
      ..drawRect(Rect.fromLTRB(saum - 3, -20, saum + 2.6, 0), Paint()..color = const Color(0xFFF7F1E4))
      ..restore();
    schein(c, Offset(m - 16, -20), 22, const Color(0xFFFFF0CC), 0.4 + 0.2 * da);
    c.restore();
  }

  // ------------------------------------------------------------------ Zur Stadt

  void _maleKahn(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, zug = a.mal == 0 ? 0.0 : a.mal - 1 + sanft(a.seit, 0, 1.3), weg = 11.0 * zug + 0.6 * a.her(_kahn), kippelt = a.danebenSeit < 1.2 ? (1 - a.danebenSeit / 1.2) * math.sin(a.danebenSeit * 14) : 0.0;
    final wasser = Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief * 0.7 + 1);
    Villa.flut(c, wasser, t);
    // Die Stadt am Horizont kommt näher.
    final h = wasser.top + wasser.height * 0.5, g = 0.7 + 0.12 * zug, sx = m + (b.breit > 100 ? 50 : 19);
    c
      ..save()
      ..translate(sx, h + 0.6)
      ..scale(g);
    final stadt = Paint()..color = const Color(0xFF746A84);
    for (final (x, w, ho) in const [(-12.0, 5.0, 4.0), (-7.0, 4.0, 5.6), (-3.0, 4.6, 7.4), (6.0, 5.0, 5.0), (10.6, 4.0, 3.8)]) {
      c
        ..drawRect(Rect.fromLTRB(x, -ho, x + w, 0), stadt)
        ..drawPath(Path()..moveTo(x - 0.4, -ho)..lineTo(x + w / 2, -ho - 2.4)..lineTo(x + w + 0.4, -ho)..close(), stadt);
    }
    c
      ..drawRect(const Rect.fromLTRB(2, -11, 5.4, 0), stadt)
      ..drawPath(Path()..moveTo(1.4, -11)..lineTo(3.7, -18)..lineTo(6, -11)..close(), stadt)
      ..drawCircle(const Offset(3.7, -9), 0.8, Paint()..color = const Color(0xFFF6E3B0))
      ..restore();
    // Schilf zieht vorbei.
    for (var i = 0; i < 5; i++) {
      final x = b.breit + 14 - (weg * 2.2 + i * 41) % (b.breit + 40), y = -2.0 + 3 * wuerfel(i);
      for (var k = 0; k < 4; k++) {
        c.drawPath(Path()..moveTo(x + k * 1.3, y)..quadraticBezierTo(x + k * 1.4, y - 6, x + k * 1.7 + 0.5 * math.sin(t + k + i), y - 9 - 2 * wuerfel(i * 5 + k)), strich(const Color(0xFF7A7A4E), 0.5));
      }
    }
    // Der gute Moment ist, wenn das Blatt vorn ins Wasser taucht.
    final offen = a.fertigHer(_kahn) < 0, schlag = a.seit < 1.3 && a.mal > 0 ? 0.5 + 0.5 * sanft(a.seit, 0, 1.3) : offen ? 0.25 + 0.25 * a.pendel : 0.25;
    c
      ..save()
      ..translate(m - 1 + 2.4 * stoss(a.seit, 1.2), 5)
      ..rotate(0.05 * kippelt);
    Villa.kahn(c, Offset.zero, t, (c) {
      // Die Beine sind im Kahn, nicht davor.
      c.clipRect(const Rect.fromLTRB(-40, -60, 40, -4));
      Villa.pim.sitze(c, const Offset(-15, 1.8), zeit: t, licht: 1, sitz: 6.4, hand: Offset(5, -13.6 - 9 * kippelt.abs()), andere: const Offset(3, -13), nickt: 0.05 * math.sin(t));
      final arm = 3 + 2.6 * math.cos(schlag * 2 * math.pi);
      Villa.silas.sitze(c, const Offset(9, 1.8), zeit: t, links: true, licht: 1, sitz: 6.4, beugt: 0.12 * math.cos(schlag * 2 * math.pi) * -1, hand: Offset((9 - arm) / 1.14, -13), andere: Offset((9 - arm) / 1.14 - 0.8, -12.6));
      // Pell sitzt vorn. So gerade, wie man in einem Kahn sitzen kann.
      Villa.pell.sitze(c, const Offset(18, 1.8), zeit: t, licht: 1, sitz: 6.4, nickt: -0.06, hand: const Offset(4.8, -13.4), andere: const Offset(5.4, -13.2));
    }, schlag: schlag, wasser: const Color(0xFFA5C2CA));
    c.restore();
    if (a.mal > 0 && a.seit < 0.9) {
      for (var i = 0; i < 7; i++) {
        final w = -math.pi * (0.1 + 0.8 * i / 6), z = a.seit / 0.9, o = Offset(m - 12, 5) + Offset(math.cos(w) * 9 * z, math.sin(w) * 9 * z + 11 * z * z);
        c.drawCircle(o, 0.55 * (1 - z * 0.7), Paint()..color = Colors.white.withValues(alpha: 0.9));
      }
    }
    // Zwei Wellen vorn, damit man fährt und nicht schwebt.
    for (var i = 0; i < 6; i++) {
      final x = b.breit + 10 - (weg * 3 + i * 33) % (b.breit + 24), y = 10.0 + 2.4 * i;
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 3, y - 1.2, x + 6, y)..quadraticBezierTo(x + 9, y + 1, x + 12, y), strich(Colors.white.withValues(alpha: 0.4), 0.5));
    }
  }

  // ------------------------------------------------------------------ Der Koffer

  void _maleKoffer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1.05), m = b.breit / 2, t = a.zeit, da = a.her(_koffer);
    // Alle paar Augenblicke schiebt er ihn mit dem Fuß ein kleines Stück weiter. Ganz unauffällig.
    var schub = 0.0, tritt = 0.0;
    for (final s in const [1.3, 2.7, 4.1, 5.5]) {
      schub += 1.7 * sanft(da - s, 0, 0.3);
      tritt = math.max(tritt, stoss(da - s + 0.12, 0.5));
    }
    Villa.raum(c, b, m, hell: 0.72);
    Villa.ahne(c, Offset(m - 26, -37), 1, hell: 0.7, g: 1.2);
    if (b.breit > 90) Villa.standuhr(c, Offset(m - 42, 0), 14.05, pendel: math.sin(t * 2.1), hell: 0.75);
    Villa.tuer(c, Offset(m + 20, 0), auf: 0.86, hell: 0.8, breit: 19, drin: (c, r) => Villa.flut(c, Rect.fromLTRB(r.left - 4, r.top, r.right, r.bottom + 8), t, frei: 6, pegel: 0.7));
    Villa.teppichlaeufer(c, m - 24, m + 30, const Color(0xFF8A2F3A), hell: 0.7);
    Villa.crane.male(c, Offset(m - 9 + schub, 1), zeit: t, licht: 1, nickt: 0.16 - 0.3 * tritt, hand: const Offset(4.4, -16.6), andere: const Offset(-2.4, -11), beugt: -0.05 * tritt, inDerHand: (c) => c
      ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(-2, 5, -4.6, 3), strich(Villa.messing, 0.3))
      ..drawCircle(const Offset(0.8, -0.8), 1.5, Paint()..color = Villa.messing)
      ..drawCircle(const Offset(0.8, -0.8), 1.1, Paint()..color = const Color(0xFFFBF5E6))
      ..drawLine(const Offset(0.8, -0.8), const Offset(0.8, -1.6), strich(Villa.tinte, 0.25))
      ..drawLine(const Offset(0.8, -0.8), const Offset(1.4, -0.5), strich(Villa.tinte, 0.25)));
    if (tritt > 0.02) c.drawLine(Offset(m - 7.4 + schub, -6), Offset(m - 4 + 2.6 * tritt + schub, -0.4), strich(const Color(0xFF2A2630), 2.2));
    final k = Offset(m + 3 + schub, 1.6);
    c
      ..drawOval(Rect.fromCenter(center: k + const Offset(0, 0.2), width: 18, height: 1.8), Paint()..color = const Color(0x55000000))
      ..drawArc(Rect.fromCenter(center: k + const Offset(0, -11.6), width: 6, height: 4), math.pi, math.pi, false, strich(const Color(0xFF3A241A), 0.9))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(k.dx - 8, k.dy - 11.6, k.dx + 8, k.dy), const Radius.circular(1.2)), Paint()..color = const Color(0xFF8A5A38));
    for (final x in const [-5.0, 3.6]) {
      c
        ..drawRect(Rect.fromLTRB(k.dx + x, k.dy - 11.6, k.dx + x + 1.4, k.dy), Paint()..color = const Color(0xFF5A3724))
        ..drawRect(Rect.fromLTRB(k.dx + x - 0.2, k.dy - 8, k.dx + x + 1.6, k.dy - 6.4), Paint()..color = Villa.messing);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der schmale Streifen

  void _maleRand(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.25 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_rand), glanz = sanft(p, 0.82, 1);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF4A3026));
    for (var y = -b.hoch; y < b.tief; y += 8) {
      c.drawLine(Offset(-2, y), Offset(b.breit + 2, y + 1), strich(const Color(0xFF3A241C), 0.5));
    }
    schein(c, Offset(m, -20), 60, Villa.licht, 0.35);
    // Pells Medaillon liegt offen daneben.
    final med = Offset(m - 17, -39);
    c.drawPath(Path()..moveTo(med.dx - 14, med.dy - 12)..quadraticBezierTo(med.dx - 8, med.dy - 2, med.dx - 3, med.dy - 4), strich(Villa.messing, 0.5));
    for (final dx in const [0.0, 7.6]) {
      c
        ..drawOval(Rect.fromCenter(center: med + Offset(dx, 0), width: 7.2, height: 9), Paint()..color = Villa.messing)
        ..drawOval(Rect.fromCenter(center: med + Offset(dx, 0), width: 5.6, height: 7.4), Paint()..color = dx == 0 ? const Color(0xFF6E5530) : const Color(0xFFE9DCC0));
    }
    // Der Streifen: Was darauf steht, weiß man längst auswendig. Hier sind es nur Schwünge.
    void streifen() {
      c
        ..save()
        ..translate(m, -18)
        ..rotate(-0.05)
        ..drawRect(const Rect.fromLTRB(-25.4, -5.4, 26.6, 6.6), Paint()..color = const Color(0x55000000))
        ..drawPath(Path()..moveTo(-26, -6)..lineTo(25.6, -6)..lineTo(26, 6)..lineTo(-25.6, 6)..close(), Paint()..color = const Color(0xFFF3E8CC));
      for (final (y, von, bis) in const [(-2.4, -22.0, 15.0), (2.0, -22.0, 9.0)]) {
        final z = Path()..moveTo(von, y);
        for (var x = von; x < bis; x += 0.5) {
          final wort = wuerfel((x / 5).floor() + y) < 0.16;
          wort ? z.moveTo(x, y) : z.lineTo(x, y + 1.0 * math.sin(x * 2.6 + y) * (0.5 + 0.5 * wuerfel((x * 0.8).floor() + 9 + y)));
        }
        c.drawPath(z, strich(const Color(0xFF3A3F6A), 0.45));
      }
      c.restore();
    }

    streifen();
    // Die Lupe wandert zum Rand. Was dort zu sehen ist, gehört ins Kapitel: Vorher blitzt das Glas.
    final o = Offset(m - 18 + 40 * p + 0.4 * math.sin(t * 1.2), -19 - 0.8 * math.sin(p * 3)), glas = Rect.fromCircle(center: o, radius: 9.4);
    c
      ..drawLine(o + const Offset(6.6, 6.6), o + const Offset(17, 17), strich(const Color(0xFF6A4030), 2.8))
      ..save()
      ..clipPath(Path()..addOval(glas))
      ..drawRect(glas, Paint()..color = const Color(0xFF5A3A2C))
      ..translate(o.dx, o.dy)
      ..scale(1.9)
      ..translate(-o.dx, -o.dy);
    streifen();
    c.restore();
    schein(c, o + Offset(4 * glanz, -2 * glanz), 12, Colors.white, glanz);
    c
      ..drawCircle(o, 9.4, Paint()..color = Colors.white.withValues(alpha: 0.05 + 0.75 * glanz))
      ..drawCircle(o, 9.4, strich(Villa.messing, 1.5))
      ..drawArc(Rect.fromCircle(center: o, radius: 7.4), -2.6, 0.9, false, strich(Colors.white.withValues(alpha: 0.6), 0.7));
    c.restore();
  }
}
