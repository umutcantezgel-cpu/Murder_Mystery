import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, halb sechs: ein heiserer Sturm, ein Bericht ohne ein einziges kleines e und ein Buch, das gebadet hat.
class AnkunftKleinesE extends Ankunftsbild {
  AnkunftKleinesE(super.look);

  static const _bericht = 1, _buch = 2;

  @override
  List<String> get atmo => const ['atmo_nachsturm'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.ziehen((l) => l.ankunft_bp8_fenster, Icons.window_outlined, richtung: AxisDirection.up, dauer: 1.8, weg: 0.4, ab: 1.2, klang: (n) {
      if (n == 5) Klang.instanz.spiele('ding_fenster', varianten: 1, laut: 0.6);
      if (n == 8) Klang.instanz.einmal('szene_heisererwind', laut: 0.9);
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp8_taste, Icons.keyboard_outlined, mal: 4, ab: 1.4, pause: 0.5, klang: (n) => n == 4 ? Klang.instanz.einmal('szene_ohnee', laut: 0.8) : Klang.instanz.spiele('regung_taste', varianten: 3, laut: 0.8))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, klang: () => Klang.instanz.spiele('klopfen', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 300)), tat: Tat.tippen((l) => l.ankunft_bp8_oeffnen, Icons.meeting_room_outlined, mal: 1, ab: 1.4, klang: (_) {
      Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.4);
      Klang.instanz.einmal('szene_buchtropft', laut: 0.9, nach: const Duration(milliseconds: 900));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _bericht:
        _maleBericht(c, b, a);
      case _buch:
        _maleBuch(c, b, a);
      default:
        _maleFenster(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Ein Motelzimmer: Tapete mit Muscheln, Teppich in einer Farbe, die es sonst nirgends gibt.
  static void _zimmer(Canvas c, Buehne b, double m) {
    c
      ..drawRect(Rect.fromLTRB(-80, -b.hoch - 2, b.breit + 80, 1), Paint()..color = const Color(0xFF4E7F8C))
      ..drawRect(Rect.fromLTRB(-80, -12, b.breit + 80, 1), Paint()..color = const Color(0xFF3A6470))
      ..drawRect(Rect.fromLTRB(-80, -12.6, b.breit + 80, -11.6), Paint()..color = const Color(0xFFD9C9B4));
    for (var y = 0; y < 8; y++) {
      for (var x = m % 12 - 84 + (y.isEven ? 0 : 6); x < b.breit + 80; x += 12) {
        final o = Offset(x, -17 - 7.0 * y);
        for (var k = -1; k <= 1; k++) {
          c.drawLine(o, o + Offset(1.5 * k, -2.2 + 0.4 * k.abs()), strich(const Color(0x2EFFFFFF), 0.5));
        }
      }
    }
    verlauf(c, Rect.fromLTRB(-80, 0, b.breit + 80, b.tief + 2), const [Color(0xFF8A5A6E), Color(0xFF3A2438)]);
  }

  // ------------------------------------------------------------------ Er flüstert nur noch um die Ecken

  void _maleFenster(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.02), m = b.breit / 2 + (weit ? 2 : 4), t = a.zeit, p = a.anteil(0);
    _zimmer(c, b, m);
    final r = Rect.fromLTRB(m - 13, -42, m + 17, -15);
    c
      ..drawRect(r.inflate(1.8), Paint()..color = Motel.creme)
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF4A5478), Color(0xFF8A86A0), Color(0xFFD9B0A8)]);
    // Draußen eine Hausecke und eine Palme, die sich noch nicht traut, gerade zu stehen.
    c
      ..drawRect(Rect.fromLTRB(m - 14, -19, m + 18, -14), Paint()..color = const Color(0xFF4A5470))
      ..drawPath(Path()..moveTo(m - 14, -36)..lineTo(m - 3, -33)..lineTo(m - 3, -15)..lineTo(m - 14, -14)..close(), Paint()..color = const Color(0xFF9A6A74))
      ..drawPath(Path()..moveTo(m - 14, -38.6)..lineTo(m - 1.6, -35)..lineTo(m - 1.6, -32.6)..lineTo(m - 14, -36)..close(), Paint()..color = const Color(0xFF2F6F70));
    Motel.palme(c, Offset(m + 11, -14), 0.6, 0.2 + 0.05 * math.sin(t), t, stamm: const Color(0xFF4A3E4E), blatt: const Color(0xFF2A5650));
    c.restore();
    // Das Flüstern: dünne Linien, die um die Ecke biegen und durchs Fenster schauen.
    for (var i = 0; i < 5; i++) {
      final h = (t * 0.28 + i / 5) % 1, y = -33 + 4 * i.toDouble(), rein = p * 26;
      final pts = [for (var k = 0; k <= 10; k++) Offset(m - 4 + (18 + rein) * (h * 1.2 - 0.2 + 0.02 * k) + (k < 4 ? -3 + k * 0.8 : 0), y + 1.6 * math.sin(k * 0.8 + i + t * 2) - (k < 4 ? 4 - k : 0))];
      c.drawPath(glatt(pts), strich(Colors.white.withValues(alpha: 0.55 * math.sin(h * math.pi)), 0.5));
    }
    // Der Rahmen, der hochgeht.
    final unten = -15 - 12 * p;
    c
      ..drawRect(Rect.fromLTRB(r.left, r.top, r.right, unten), Paint()..color = const Color(0x1EFFFFFF))
      ..drawRect(Rect.fromLTRB(r.left, unten - 1.6, r.right, unten), Paint()..color = Motel.creme)
      ..drawLine(Offset(m + 2, r.top), Offset(m + 2, unten), strich(Motel.creme, 0.9));
    for (final s in const [-1.0, 1.0]) {
      final x = m + 2 + 17.5 * s, w = 1.6 * p * math.sin(t * 2.2 + s);
      c.drawPath(Path()..moveTo(x - 4, -45)..lineTo(x + 4, -45)..quadraticBezierTo(x + 3 - s * w, -28, x + 3.4 - s * 3 * w, -11)..lineTo(x - 3.4 - s * 3 * w, -11)..quadraticBezierTo(x - 3 - s * w, -28, x - 4, -45)..close(), Paint()..color = const Color(0xFFD98A7E));
    }
    c.drawRect(Rect.fromLTRB(m - 22, -46.4, m + 26, -45), Paint()..color = const Color(0xFFC9A24A));
    // Der Tisch mit der Maschine. Ein Blatt hebt sich, sobald das Fenster offen ist.
    final tx = m + (weit ? 36 : 24);
    if (weit) {
      Haus.tisch(c, tx - 9, tx + 20);
      c
        ..drawRRect(RRect.fromLTRBR(tx - 2, -17, tx + 12, -12.4, const Radius.circular(1)), Paint()..color = const Color(0xFF3F7F8C))
        ..drawRect(Rect.fromLTRB(tx - 0.6, -19.4, tx + 10.6, -17), Paint()..color = const Color(0xFF2B5C68));
      c.drawPath(Path()..moveTo(tx + 0.6, -18.6)..quadraticBezierTo(tx + 0.4 + 2 * p * math.sin(t * 3), -23, tx + 1 + 3 * p * math.sin(t * 3), -27)..lineTo(tx + 9 + 3 * p * math.sin(t * 3), -27)..quadraticBezierTo(tx + 9 + 2 * p * math.sin(t * 3), -23, tx + 9.4, -18.6)..close(), Paint()..color = Colors.white);
    }
    c
      ..save()
      ..translate(m - (weit ? 6 : 6), 1.8);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: -0.04, hand: Offset(5.4, -14.4 - 9 * p), andere: Offset(4.4, -14 - 9 * p));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Jedes kleine e fehlt

  void _maleBericht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, schlag = n > 0 ? stoss(a.seit, 0.24) : 0.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF6A4434));
    schein(c, Offset(m - 20, -40), 60, Motel.warm, 0.35);
    // Das Blatt in der Walze. Der Text ist dein eigener, nur ohne e.
    final r = Rect.fromLTRB(m - 26, -b.hoch - 4, m + 26, -10);
    c
      ..drawRect(r.shift(const Offset(1.4, 0)), Paint()..color = const Color(0x44000000))
      ..drawRect(r, Paint()..color = const Color(0xFFFBF8F0));
    final text = saetze[1].replaceAll('e', '\u00a0');
    schreibe(c, text, Offset(m, weit ? -33 : -35), gross: weit ? 3.5 : 3.4, farbe: const Color(0xFF2B2B38), breite: 46, buendig: TextAlign.left, stil: const TextStyle(fontFamily: MSchriftFamilie.papierMaschine, height: 1.45));
    // Du drückst das e. Es kommt nur eine kleine Delle.
    for (var i = 0; i < n; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(m - 12 + 4.4 * i, -17), width: 2, height: 2.2), strich(const Color(0x33443A44), 0.35));
    }
    final wagen = -4.4 * math.min(n, 3).toDouble();
    c
      ..drawRRect(RRect.fromLTRBR(m - 36 + wagen * 0.4, -12, m + 36 + wagen * 0.4, -5.4, const Radius.circular(3)), Paint()..color = const Color(0xFF17131A))
      ..drawRRect(RRect.fromLTRBR(m - 35 + wagen * 0.4, -11.4, m + 35 + wagen * 0.4, -9.6, const Radius.circular(1)), Paint()..color = const Color(0xFF3A3440))
      ..drawCircle(Offset(m - 38 + wagen * 0.4, -8.6), 3, Paint()..color = const Color(0xFF2B5C68))
      ..drawCircle(Offset(m + 38 + wagen * 0.4, -8.6), 3, Paint()..color = const Color(0xFF2B5C68))
      ..drawPath(Path()..moveTo(m - 32, -6)..lineTo(m + 32, -6)..lineTo(m + 38, 18)..lineTo(m - 38, 18)..close(), Paint()..color = const Color(0xFF3F7F8C))
      ..drawPath(Path()..moveTo(m - 14, -6)..quadraticBezierTo(m, 4, m + 14, -6)..close(), Paint()..color = const Color(0xFF17131A));
    // Der Typenhebel springt, aber vorn dran fehlt etwas.
    for (var i = -5; i <= 5; i++) {
      c.drawLine(Offset(m + 1.2 * i, 0), Offset(m + 2.2 * i, -4.6), strich(const Color(0xFF9AA6B2), 0.4));
    }
    if (schlag > 0) c.drawLine(Offset(m - 2, 0), Offset.lerp(Offset(m - 4, -4), Offset(m + 0.4 + 4.4 * (n - 3.6) * 0.2, -16), schlag)!, strich(const Color(0xFFC9D3DC), 0.8));
    const reihen = ['QWERTYUIOP', 'ASDFGHJKL', 'ZXCVBNM'];
    for (final (z, reihe) in reihen.indexed) {
      for (final (k, taste) in reihe.split('').indexed) {
        final e = taste == 'E', o = Offset(m + (k - (reihe.length - 1) / 2) * 6.2 + (z == 2 ? -1 : 0), 6.4 + 6 * z + (e ? 1.4 * schlag : 0));
        if (e) schein(c, o, 6, Motel.gelb, 0.5 + 0.2 * math.sin(t * 3));
        c
          ..drawCircle(o + const Offset(0, 0.8), 2.5, Paint()..color = const Color(0xFF17131A))
          ..drawCircle(o, 2.4, Paint()..color = e ? Motel.gelb : Motel.creme);
        schreibe(c, taste, o, gross: 2.6, farbe: Motel.tinte, stil: const TextStyle(fontFamily: MSchriftFamilie.papierMaschine, height: 1));
      }
    }
    // Dein Zeigefinger. Mehr benutzt du beim Tippen nicht.
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), f = Offset(m + (2 - 4.5) * 6.2, 6.4 - 2.4 * (1 - schlag) + 1.4 * schlag);
    c
      ..drawLine(f + const Offset(-10, 16), f + const Offset(-26, 42), strich(mantel, 11))
      ..drawOval(Rect.fromCenter(center: f + const Offset(-6.6, 10.6), width: 11, height: 11), Paint()..color = haut)
      ..drawLine(f, f + const Offset(-4.6, 7.4), strich(haut, 3.3))
      ..drawOval(Rect.fromCenter(center: f + const Offset(-0.2, 0.2), width: 2, height: 2), Paint()..color = mische(haut, Colors.white, 0.45))
      ..restore();
  }

  // ------------------------------------------------------------------ Das trocknen wir jetzt

  void _maleBuch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.4 : 1.08), m = b.breit / 2 + (weit ? 8 : 6), t = a.zeit, f = a.fertigHer(_buch), auf = f < 0 ? 0.0 : sanft(f, 0, 0.6), klopft = f < 0 ? stoss((a.her(_buch) - 0.3) % 1.8, 0.3) : 0.0;
    _zimmer(c, b, m);
    final r = Rect.fromLTRB(m - 1, -34, m + 19, 0.4);
    c.drawRect(r.inflate(1.7).intersect(Rect.fromLTRB(m - 9, -50, m + 40, 0.4)), Paint()..color = Motel.creme);
    c
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF5A6488), Color(0xFFB9A0AC), Color(0xFFE6BCA8)]);
    c.drawRect(Rect.fromLTRB(m - 2, -6, m + 20, 1), Paint()..color = const Color(0xFF6A7088));
    if (auf > 0) {
      // Dottie hält das Buch weit vor sich. Es tropft, und es ist sehr still, wie frisch gebadete Kinder.
      Motel.dottie.male(c, Offset(m + 12.6, 0.8), zeit: t, links: true, nickt: 0.05, beugt: -0.04, hand: const Offset(8.4, -16.4), andere: const Offset(8, -15), inDerHand: (c) => c
        ..drawRRect(RRect.fromLTRBR(-2.6, -5.4, 3.4, 2.6, const Radius.circular(0.6)), Paint()..color = const Color(0xFF14121A))
        ..drawRect(const Rect.fromLTRB(2.6, -4.8, 3.6, 2), Paint()..color = const Color(0xFFD9CDB4))
        ..drawLine(const Offset(-1.6, -5), const Offset(-1.6, 2.2), strich(const Color(0xFF3A3440), 0.4)));
      for (var i = 0; i < 4; i++) {
        final h = (t * 0.9 + i / 4) % 1;
        c.drawOval(Rect.fromCenter(center: Offset(m + 2 + 1.1 * i, -11 + 12 * h * h), width: 0.6, height: 1.1), Paint()..color = const Color(0xFFBFE2EE));
      }
    }
    c.restore();
    final w = 20 * (1 - 0.86 * auf), zuck = 0.4 * klopft;
    c
      ..drawPath(Path()..moveTo(m + 19, -34)..lineTo(m + 19 - w + zuck, -34 + 2.6 * auf)..lineTo(m + 19 - w + zuck, 0.4 + 2.4 * auf)..lineTo(m + 19, 0.4)..close(), Paint()..color = Motel.tuerkis)
      ..drawCircle(Offset(m + 19 - w + 2.2 + zuck, -14), 0.9, Paint()..color = Motel.gelb);
    if (klopft > 0) {
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCircle(center: Offset(m + 9, -20), radius: 4 + 2.6 * i + 2 * klopft), -2.6, 1.0, false, strich(Motel.creme.withValues(alpha: 0.7 * klopft), 0.6));
      }
    }
    blase(c, Offset(m + 6, -30), weit ? zitat(2) : zweizeilig(zitat(2)), sanft(f, 0.8, 1.1), gross: 3.6, links: true);
    c
      ..save()
      ..translate(m - (weit ? 15 : 12), 2);
    final hin = f < 0 ? 0.0 : 1 - sanft(f, 0.4, 0.9);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.04, beugt: 0.06 * hin, hand: Offset.lerp(const Offset(3, -12), const Offset(9, -14.4), hin), andere: const Offset(1.6, -11.8));
    c
      ..restore()
      ..restore();
  }
}
