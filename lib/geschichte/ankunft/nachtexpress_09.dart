import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, Paris am sechzehnten Dezember: ein Balkon, auf dem jemand anderes frühstückt, eine Mappe, ein Umschlag und
/// dreißig Schritte Schnee zwischen einem Gefängnis und einem Café.
class AnkunftDreissigSchritte extends Ankunftsbild {
  AnkunftDreissigSchritte(super.look);

  static const _balkon = 0, _mappe = 1, _strasse = 2;

  @override
  List<String> get atmo => const ['atmo_schnee'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_n9_balkon, Icons.balcony_rounded, richtung: AxisDirection.up, dauer: 2, weg: 0.5, ab: 1.6, klang: (n) {
      if (n == 26) Klang.instanz.spiele('ding_tasse', varianten: 3, laut: 0.5);
    })),
    Augenblick(zeile: 1, nach: 1.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n9_fuehlen, Icons.back_hand_outlined, mal: 2, ab: 2.4, pause: 0.9, klang: (_) => Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.6))),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_n9_zaehlen, Icons.snowing, dauer: 5.4, ab: 0.8, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.35);
    })),
    Augenblick(zeile: 3, nach: 2.8, tat: Tat.tippen((l) => l.ankunft_n9_niesen, Icons.sick_outlined, mal: 1, ab: 2.6, klang: (_) => Klang.instanz.einmal('szene_niesen', laut: 0.9))),
  ];

  late final _du = Fussgaenger(look, karton: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _balkon:
        _maleBalkon(c, b, a);
      case _mappe:
        _maleMappe(c, b, a);
      default:
        _maleStrasse(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _himmel(Canvas c, Buehne b, [double hoeher = 0]) => verlauf(c, Rect.fromLTRB(-90, -b.hoch - 1 - hoeher, b.breit + 90, 2), const [Color(0xFF8E9DB8), Color(0xFFD9DEE8)]);

  static void _boden(Canvas c, Buehne b) {
    final p = Path()..moveTo(-90, b.tief + 1);
    for (var x = -90.0; x <= b.breit + 90; x += 4) {
      p.lineTo(x, -0.6 - 0.5 * math.sin(x * 0.16) - 0.3 * math.sin(x * 0.5));
    }
    c.drawPath(p..lineTo(b.breit + 90, b.tief + 1)..close(), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF6F8FB), Color(0xFFAFBDD2), Color(0xFF3A4560)]).createShader(Rect.fromLTRB(0, -1, b.breit, b.tief)));
  }

  /// Ein hohes Pariser Fenster mit Läden und Gitterchen, unten in der Mitte [o].
  static void _fenster(Canvas c, Offset o, {double an = 0, Color laden = const Color(0xFF7D93A6)}) {
    c
      ..drawRect(Rect.fromLTRB(o.dx - 3.6, o.dy - 14, o.dx + 3.6, o.dy), Paint()..color = const Color(0xFFF2EDE0))
      ..drawRect(Rect.fromLTRB(o.dx - 2.9, o.dy - 13.3, o.dx + 2.9, o.dy - 0.4), Paint()..color = mische(const Color(0xFF4C5A72), Nachtzug.licht, an))
      ..drawLine(Offset(o.dx, o.dy - 13.3), Offset(o.dx, o.dy), strich(const Color(0xFFF2EDE0), 0.6))
      ..drawLine(Offset(o.dx - 2.9, o.dy - 8.6), Offset(o.dx + 2.9, o.dy - 8.6), strich(const Color(0xFFF2EDE0), 0.5));
    for (final s in const [-1.0, 1.0]) {
      final r = Rect.fromLTRB(math.min(o.dx + s * 3.8, o.dx + s * 6.6), o.dy - 14, math.max(o.dx + s * 3.8, o.dx + s * 6.6), o.dy);
      c.drawRect(r, Paint()..color = laden);
      for (var y = r.top + 1.4; y < r.bottom - 0.6; y += 1.5) {
        c.drawLine(Offset(r.left + 0.5, y), Offset(r.right - 0.5, y), strich(mische(laden, Colors.black, 0.18), 0.35));
      }
    }
  }

  static void _schneekante(Canvas c, double l, double r, double y, [double dick = 1.6]) {
    final p = Path()..moveTo(l, y + 0.3);
    for (var x = l; x <= r; x += 2) {
      p.lineTo(x, y - dick * (0.7 + 0.3 * math.sin(x * 0.9)));
    }
    c.drawPath(p..lineTo(r, y + 0.3)..close(), Paint()..color = Colors.white);
  }

  // ------------------------------------------------------------------ Dein Balkon

  void _maleBalkon(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.95), m = b.breit / 2 + (weit ? 12 : 4), t = a.zeit, p = a.anteil(_balkon), hoch = (weit ? 34.0 : 14.0) * p, f = a.fertigHer(_balkon);
    c.translate(0, hoch);
    _himmel(c, b, 50);
    // Dächer im Dunst.
    for (var i = -3; i < 6; i++) {
      final x = m + i * 26.0 + 9, h = 46 + 12 * wuerfel(i + 9);
      c
        ..drawRect(Rect.fromLTRB(x, -h, x + 24, 0), Paint()..color = const Color(0xFFB4BDCC))
        ..drawRect(Rect.fromLTRB(x + 5, -h - 6, x + 8, -h), Paint()..color = const Color(0xFFA4AEC0))
        ..drawPath(Path()..moveTo(x - 1, -h)..lineTo(x + 3, -h - 4)..lineTo(x + 21, -h - 4)..lineTo(x + 25, -h)..close(), Paint()..color = const Color(0xFFE9EDF2));
    }
    // Das Hotel. Dritter Stock, Mitte: Das wäre dein Zimmer.
    const oben = -96.0;
    c
      ..drawRect(Rect.fromLTRB(m - 31, oben, m + 31, 1), Paint()..color = const Color(0xFFE3D8C0))
      ..drawRect(Rect.fromLTRB(m - 31, -23, m + 31, 1), Paint()..color = const Color(0xFFCFC2A6))
      ..drawRect(Rect.fromLTRB(m - 32.4, -24.6, m + 32.4, -22.6), Paint()..color = const Color(0xFFF2EBDA));
    for (final y in const [-52.0, -80.0]) {
      c.drawRect(Rect.fromLTRB(m - 31, y + 4, m + 31, y + 5), Paint()..color = const Color(0xFFCFC2A6));
    }
    for (final x in const [-20.0, 0.0, 20.0]) {
      _fenster(c, Offset(m + x, -31), an: x == 20 ? 0.6 : 0);
      if (x != 0) _fenster(c, Offset(m + x, -58.4), an: x < 0 ? 0.3 : 0);
      _fenster(c, Offset(m + x, -84), an: 0);
    }
    // Die Tür unten und das Schild.
    c
      ..drawRRect(RRect.fromLTRBAndCorners(m - 5.4, -17, m + 5.4, 0, topLeft: const Radius.circular(5.4), topRight: const Radius.circular(5.4)), Paint()..color = const Color(0xFF4A2A20))
      ..drawRRect(RRect.fromLTRBAndCorners(m - 4.2, -15.6, m - 0.4, -4, topLeft: const Radius.circular(4)), Paint()..color = Nachtzug.licht)
      ..drawRRect(RRect.fromLTRBAndCorners(m + 0.4, -15.6, m + 4.2, -4, topRight: const Radius.circular(4)), Paint()..color = Nachtzug.licht)
      ..drawRRect(RRect.fromLTRBR(m + 8, -18, m + 27, -12, const Radius.circular(1)), Paint()..color = Nachtzug.lack);
    schreibe(c, 'HOTEL', Offset(m + 17.5, -15), gross: 4, farbe: Nachtzug.gold, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    _schneekante(c, m + 8, m + 27, -18, 1);
    // Der Balkon: Jemand anderes sitzt dort im Morgenrock vor deinem Frühstück und winkt.
    schein(c, Offset(m, -64), 20, Nachtzug.licht, 0.6);
    c
      ..drawRect(Rect.fromLTRB(m - 6, -76, m + 6, -52), Paint()..color = const Color(0xFFF2EDE0))
      ..drawRect(Rect.fromLTRB(m - 5, -75, m + 5, -52), Paint()..color = const Color(0xFFF6CF86))
      ..drawPath(Path()..moveTo(m - 5, -75)..lineTo(m - 1, -75)..quadraticBezierTo(m - 1.6, -64, m - 5, -58)..close(), Paint()..color = const Color(0xFFF7F1E2))
      ..drawPath(Path()..moveTo(m + 5, -75)..lineTo(m + 1, -75)..quadraticBezierTo(m + 1.6, -64, m + 5, -58)..close(), Paint()..color = const Color(0xFFF7F1E2))
      ..save()
      ..clipRect(Rect.fromLTRB(m - 30, -90, m + 30, -49.4));
    final winkt = sanft(p, 0.6, 1);
    _fremder.male(c, Offset(m - 5.4, -44.6), zeit: t, licht: 1, nickt: 0.16 * winkt, hand: Offset.lerp(const Offset(4, -15), Offset(5.4 + 1.8 * math.sin(t * 7) * winkt, -27), winkt), andere: const Offset(5.4, -14.6), inDerAnderen: (c) => c
      ..drawRRect(RRect.fromLTRBR(-0.6, -2.2, 1.8, 0.4, const Radius.circular(0.6)), Paint()..color = Colors.white)
      ..drawArc(const Rect.fromLTRB(1.2, -1.8, 2.6, -0.2), -1.4, 2.8, false, strich(Colors.white, 0.4)));
    c
      ..restore()
      ..drawRect(Rect.fromLTRB(m + 3, -56, m + 10, -55.2), Paint()..color = Colors.white)
      ..drawLine(Offset(m + 6.5, -55.4), Offset(m + 6.5, -49), strich(const Color(0xFF2B2A32), 0.7))
      ..drawPath(Path()..moveTo(m + 4.4, -56)..quadraticBezierTo(m + 6.2, -59, m + 8.2, -56), strich(const Color(0xFFD9994A), 1.4))
      ..drawRect(Rect.fromLTRB(m - 13, -49.6, m + 13, -48), Paint()..color = const Color(0xFFF2EBDA));
    for (var x = -12.6; x <= 12.7; x += 1.8) {
      c.drawLine(Offset(m + x, -56.6), Offset(m + x, -49.6), strich(const Color(0xFF2B2A32), 0.4));
    }
    c.drawLine(Offset(m - 13, -56.8), Offset(m + 13, -56.8), strich(const Color(0xFF2B2A32), 0.9));
    _schneekante(c, m - 13, m + 13, -57.2, 0.9);
    _boden(c, b);
    c
      ..save()
      ..translate(m - (weit ? 30 : 20), 2.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.34 * p, beugt: -0.04 * p, hand: Offset.lerp(const Offset(3, -12), const Offset(4.6, -24), sanft(f, 0.4, 1)), andere: const Offset(2.4, -14), inDerAnderen: _mappeMalen);
    c.restore();
    schnee(c, b, t, flocken: 60, wind: 3, tempo: 6);
    c.restore();
  }

  static final _fremder = Nachtzug.gast;

  static void _mappeMalen(Canvas c) => c
    ..save()
    ..rotate(0.12)
    ..drawRRect(RRect.fromLTRBR(-6.6, -3.4, 4.6, 3.8, const Radius.circular(0.5)), Paint()..color = const Color(0xFFB98F5E))
    ..drawRect(const Rect.fromLTRB(-5.6, -4.2, 3.8, -3), Paint()..color = Nachtzug.weiss)
    ..drawLine(const Offset(-1, -3.4), const Offset(-1, 3.8), strich(Nachtzug.samt, 0.5))
    ..restore();

  // ------------------------------------------------------------------ Beides gehört nicht dir

  void _maleMappe(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    // Ganz nah: nur du, vom Gürtel aufwärts, im Schnee.
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 2.3 : 1.9), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.her(_mappe);
    c.drawRect(Rect.fromLTRB(-90, 0, b.breit + 90, b.tief + 1), Paint()..color = const Color(0xFFD9DEE8));
    _himmel(c, b);
    for (var i = -3; i < 5; i++) {
      final x = m + i * 21.0 - 4, h = 20 + 9 * wuerfel(i + 4);
      c
        ..drawRect(Rect.fromLTRB(x, -h, x + 20, 30), Paint()..color = mische(const Color(0xFFB9BFCB), const Color(0xFFCFC2A6), wuerfel(i + 7)))
        ..drawRect(Rect.fromLTRB(x - 0.4, -h - 1.4, x + 20.4, -h), Paint()..color = Colors.white);
      for (var k = 0; k < 3; k++) {
        c.drawRect(Rect.fromLTWH(x + 2.4 + 6 * k, -h + 4, 2.8, 5), Paint()..color = wuerfel(i * 3 + k) > 0.6 ? const Color(0xFFF6CF86) : const Color(0xFF7D8AA2));
      }
    }
    schnee(c, b, t * 0.8, flocken: 26, wind: 2, tempo: 4);
    final mappe = n >= 1 ? stoss(a.mal == 1 ? a.seit : 9, 1.1) : 0.0, brief = n >= 2 ? stoss(a.seit, 1.1) : 0.0, ruhig = stoss(da - 0.4, 1.4);
    schein(c, Offset(m + 1.5, weit ? 1.4 : 5), 12, const Color(0xFFFFE9B0), 0.8 * (mappe + 0.6 * ruhig));
    c
      ..save()
      ..translate(m, weit ? 11.4 : 15);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.1 + 0.14 * (mappe + brief), hand: Offset.lerp(Offset.lerp(const Offset(4.6, -12), const Offset(4.4, -11.6), mappe), const Offset(2.6, -17.6), brief), andere: const Offset(3.2, -13.2), inDerAnderen: _mappeMalen);
    // Der Umschlag schaut aus der Brusttasche.
    c
      ..save()
      ..translate(1.1, -16.6)
      ..rotate(-0.08)
      ..drawRect(const Rect.fromLTRB(-1.5, -2.4 - 0.0, 1.1, 0), Paint()..color = Nachtzug.weiss)
      ..drawLine(const Offset(-1.5, -2.4), const Offset(-0.2, -1.2), strich(const Color(0xFFB9A98A), 0.16))
      ..drawLine(const Offset(1.1, -2.4), const Offset(-0.2, -1.2), strich(const Color(0xFFB9A98A), 0.16))
      ..drawLine(const Offset(-1.8, 0), const Offset(1.4, 0), strich(const Color(0x88201820), 0.35))
      ..restore();
    schein(c, const Offset(1, -18), 5, const Color(0xFFFFE9B0), 0.8 * brief);
    if (brief > 0.2) c.drawCircle(Offset.lerp(const Offset(4.4, -11.6), const Offset(2.6, -17.6), brief)!, 1.1, Paint()..color = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Dreißig Schritte Schnee

  void _maleStrasse(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_strasse), da = a.i > _strasse ? a.her(a.i) : 0.0, mitte = sanft(da, 0, 1.6);
    final b = Villa.naeher(c, b0, weit ? 1 : 0.8), t = a.zeit, blick = a.i > _strasse ? 1 - 0.5 * mitte : sanft(p, 0.1, 0.95), schwenk = weit ? 10.0 : 62.0, m = b.breit / 2 + schwenk * (0.5 - blick) * (weit ? 2 : 1.3), niest = a.i > _strasse && a.mal > 0 ? a.seit : -1.0;
    _himmel(c, b);
    for (var i = -4; i < 6; i++) {
      final x = m + i * 17.0 - 6, h = 24 + 9 * wuerfel(i + 14);
      c
        ..drawRect(Rect.fromLTRB(x, -h, x + 16.4, 0), Paint()..color = const Color(0xFFBCC5D3))
        ..drawPath(Path()..moveTo(x - 0.4, -h)..lineTo(x + 2, -h - 3)..lineTo(x + 14.4, -h - 3)..lineTo(x + 16.8, -h)..close(), Paint()..color = const Color(0xFFEDF1F6));
    }
    // Links das Gefängnis: viel Mauer, wenig Fenster.
    final g = m - 48;
    c
      ..drawRect(Rect.fromLTRB(g - 60, -44, g + 20, 1), Paint()..color = const Color(0xFF7E8696))
      ..drawRect(Rect.fromLTRB(g - 60, -45.6, g + 21.4, -43), Paint()..color = const Color(0xFF656D7E));
    for (var y = -40.0; y < 0; y += 5) {
      for (var x = g - 60 + (y / 5).round() % 2 * 5; x < g + 19; x += 10) {
        c.drawLine(Offset(x, y), Offset(x + 6, y), strich(const Color(0xFF6E7687), 0.4));
      }
    }
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(g - 34 + 13.0 * i, -36, 5.4, 6.4), an = i == 3 ? sanft(niest, 0.5, 1.2) : 0.0;
      if (an > 0) schein(c, r.center, 11, Nachtzug.licht, 0.8 * an);
      c
        ..drawRect(r.inflate(0.6), Paint()..color = const Color(0xFF5A6272))
        ..drawRect(r, Paint()..color = mische(const Color(0xFF2B3346), Nachtzug.licht, an));
      for (var k = 1; k < 4; k++) {
        c.drawLine(Offset(r.left + 1.35 * k, r.top), Offset(r.left + 1.35 * k, r.bottom), strich(const Color(0xFF14181F), 0.5));
      }
      _schneekante(c, r.left - 0.8, r.right + 0.8, r.bottom + 1.2, 0.8);
    }
    c
      ..drawRRect(RRect.fromLTRBAndCorners(g - 8, -21, g + 8, 0.6, topLeft: const Radius.circular(8), topRight: const Radius.circular(8)), Paint()..color = const Color(0xFF565E6E))
      ..drawRRect(RRect.fromLTRBAndCorners(g - 6.4, -19.4, g + 6.4, 0.6, topLeft: const Radius.circular(6.4), topRight: const Radius.circular(6.4)), Paint()..color = const Color(0xFF33291F));
    for (var k = -2; k <= 2; k++) {
      c
        ..drawCircle(Offset(g + 2.2 * k, -12), 0.4, Paint()..color = const Color(0xFF8D949E))
        ..drawCircle(Offset(g + 2.2 * k, -5), 0.4, Paint()..color = const Color(0xFF8D949E));
    }
    _schneekante(c, g - 60, g + 21.4, -45.4, 2.2);
    // Rechts das Café: viel Fenster, wenig Mauer.
    final k = m + 48;
    c
      ..drawRect(Rect.fromLTRB(k - 21, -50, k + 60, 1), Paint()..color = const Color(0xFFE3D8C0))
      ..drawRect(Rect.fromLTRB(k - 21, -26, k + 60, 1), Paint()..color = const Color(0xFF7A2A32));
    for (var i = 0; i < 4; i++) {
      _fenster(c, Offset(k - 11 + 18.0 * i, -31), an: i == 1 ? 0.5 : 0);
    }
    final glas = Rect.fromLTRB(k - 17, -19, k + 8, -4);
    schein(c, glas.center, 30, Nachtzug.licht, 0.6);
    c
      ..drawRect(glas, Paint()..color = const Color(0xFFF6CF86))
      ..save()
      ..clipRect(glas);
    // Drinnen sitzen Leute im Warmen. Eine davon hebt den Kopf, wenn draußen jemand niest.
    for (final (dx, kopf) in const [(-12.0, false), (-1.0, true), (4.6, false)]) {
      final o = Offset(k + dx, -4 - (kopf ? 1.2 * sanft(niest, 0.6, 1) : 0)), f = Paint()..color = const Color(0xFF6E4A3C);
      c
        ..drawCircle(o + const Offset(0, -7.4), 1.9, f)
        ..drawPath(Path()..moveTo(o.dx - 3.2, 0)..quadraticBezierTo(o.dx - 2.6, o.dy - 5.4, o.dx, o.dy - 5.4)..quadraticBezierTo(o.dx + 2.6, o.dy - 5.4, o.dx + 3.2, 0)..close(), f);
    }
    c
      ..restore()
      ..drawLine(Offset(k - 4.6, -19), Offset(k - 4.6, -4), strich(const Color(0xFF7A2A32), 0.9))
      ..drawRect(Rect.fromLTRB(k + 11, -20, k + 19, 0.6), Paint()..color = const Color(0xFF4A1A20))
      ..drawRect(Rect.fromLTRB(k + 12.4, -18.6, k + 17.6, -7), Paint()..color = const Color(0xFFF6CF86));
    // Die Markise, bis jemand niest, mit einer dicken Mütze aus Schnee.
    for (var i = 0; i < 10; i++) {
      final x = k - 19 + 3.0 * i;
      c.drawPath(Path()..moveTo(x + 1.2, -25)..lineTo(x + 4.2, -25)..lineTo(x + 3, -18.4)..quadraticBezierTo(x + 1.5, -17, x, -18.4)..close(), Paint()..color = i.isEven ? const Color(0xFFF7F1E2) : const Color(0xFFB8323E));
    }
    schreibe(c, 'CAFÉ', Offset(k + 24, -23), gross: 4.2, farbe: Nachtzug.gold, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    final rutscht = niest < 0 ? 0.0 : sanft(niest, 0.35, 1.1);
    if (rutscht < 1) {
      c
        ..save()
        ..translate(-2 * rutscht, 21 * rutscht * rutscht);
      _schneekante(c, k - 18, k + 11, -25, 3.6);
      c.restore();
    } else {
      c.drawPath(Path()..moveTo(k - 21, 1.6)..quadraticBezierTo(k - 14, -4.4, k - 5, -2.4)..quadraticBezierTo(k + 4, -5, k + 11, 1.6)..close(), Paint()..color = Colors.white);
    }
    _schneekante(c, k - 21, k + 60, -50, 2.2);
    _boden(c, b);
    // Gezählt wird erst einmal mit den Augen.
    final schritte = a.i > _strasse ? 30 : (30 * p).floor();
    for (var i = 0; i < schritte; i++) {
      final x = g + 9 + (k - g - 34) * (i + 0.5) / 30, y = 5 + (i.isEven ? 1.1 : -0.7);
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 1.9, height: 0.9), Paint()..color = const Color(0xFF7F90AE).withValues(alpha: a.i > _strasse ? 0.45 : 0.8));
    }
    if (p > 0 && a.i == _strasse && schritte > 0) {
      final x = g + 9 + (k - g - 34) * (schritte - 0.5) / 30;
      schreibe(c, '$schritte', Offset(x, -7 - 1.2 * math.sin(p * 94).abs()), gross: 7, farbe: Nachtzug.samt, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    }
    // Und dann stehst du genau dazwischen.
    if (a.i > _strasse) {
      final h = niest < 0 ? 0.0 : stoss(niest, 0.7), holt = niest < 0 ? sanft(da, 2.2, 3.4) : 0.0;
      c
        ..save()
        ..translate(m, 4.4);
      final kommt = sanft(da, 0, 1.6);
      c.translate(0, 9 * (1 - kommt));
      _du.male(c, weg: 9 * kommt, tempo: kommt < 1 ? 0.6 : 0, licht: 1, zeit: t, nickt: 0.5 * h - 0.2 * holt, beugt: 0.34 * h - 0.06 * holt, augenZu: h > 0.1 || holt > 0.6, hand: Offset.lerp(const Offset(3, -12), const Offset(4.6, -19.6), math.max(h, 0.6 * holt)), andere: const Offset(2.4, -13.4), inDerAnderen: _mappeMalen);
      c.restore();
      if (niest >= 0) {
        for (var i = 0; i < 12; i++) {
          final u = (niest / 0.8).clamp(0.0, 1.0);
          c.drawCircle(Offset(m + 6 + 16 * u * (0.5 + wuerfel(i)), -16 + 9 * (wuerfel(i + 6) - 0.4) * u), 0.3 + 0.4 * wuerfel(i + 3), Paint()..color = Colors.white.withValues(alpha: 1 - u));
        }
        final wort = saetze[3].trim().split(' ').last;
        schreibe(c, wort, Offset(m, -36), gross: 7.6 * Curves.easeOutBack.transform((niest / 0.3).clamp(0, 1)) + 0.01, farbe: Nachtzug.samt, winkel: -0.08);
      }
    }
    schnee(c, b, t, flocken: 70, wind: 3, tempo: 6);
    c.restore();
  }
}
