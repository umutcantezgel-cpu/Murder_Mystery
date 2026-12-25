import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import 'fundstuecke.dart' show maleFundstueck;
import 'geraet.dart' show maleHolz;
import 'mime.dart';
import 'stift.dart';

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Oben oder links die Treppe, auf der jemand sitzt und antwortet, darunter oder daneben ein Blatt mit Schlitzen, durch das Papierstreifen laufen.
class Frageplan {
  Frageplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6, y = frei.top + frei.height * (schmal ? 0.385 : 0.44);
      buehne = Rect.fromLTRB(0, 0, g.width, y);
      oben = frei.top;
      blatt = Rect.fromLTRB(g.width * 0.075, y + 2, g.width * 0.925, g.height * (schmal ? 0.785 : 0.8));
      final unten = schmal ? 11.0 : 10.0;
      knopf = Offset(blatt.center.dx, blatt.bottom - unten * 0.5);
      _fenster = Rect.fromLTRB(blatt.left + 1.8, blatt.top + 2.6, blatt.right - 1.8, blatt.bottom - unten);
    } else {
      buehne = Rect.fromLTRB(0, 0, g.width * teil(g), g.height);
      oben = frei.top;
      blatt = Rect.fromLTRB(buehne.right + 5, math.max(frei.top - 1, 7), g.width - 5, g.height * 0.8);
      knopf = Offset(blatt.right - 6.4, blatt.center.dy + 0.6);
      _fenster = Rect.fromLTRB(blatt.left + 1.8, blatt.top + 2.6, blatt.right - 12.4, blatt.bottom - 1.4);
    }
  }

  /// Quer bekommt die Treppe diesen Teil der Breite, und Meldungen auch.
  static double teil(Size g) => 0.4;

  final Size g;
  final int zahl;
  late final bool hoch;
  late final Rect buehne, blatt, _fenster;
  late final double oben;

  /// Hier steht das Fragezeichen.
  late final Offset knopf;
  static const gross = 4.7;

  /// Das Fenster des Streifens [i]: So weit sieht man ihn.
  Rect fenster(int i) {
    final h = _fenster.height / zahl;
    return Rect.fromLTRB(_fenster.left, _fenster.top + h * (i + 0.09), _fenster.right, _fenster.top + h * (i + 0.91));
  }

  /// Wo jemand sitzt, der [nah] von [zahl] Schritten näher gerückt ist: die Mitte der Stufe und die Breite des Bildes.
  (Offset, double) sitz(double nah) {
    final u = (nah / zahl).clamp(0.0, 1.0), r = buehne, b = hoch ? 25 + 6.0 * u : math.min(r.width * 0.62, r.height * 0.48) * (0.82 + 0.18 * u);
    final weit = hoch ? r.bottom - r.height * 0.13 : r.height * 0.74;
    return (Offset(r.left + r.width * (hoch ? 0.56 : 0.58), weit - (1 - u) * (hoch ? 5 : 7.6)), b);
  }
}

/// Wer antwortet und dabei auf einer Stufe sitzt, einen Schlüsselbund im Schoß. [stimmt]: wie viel an der letzten Frage gestimmt hat, null bis eins.
Haltung gibtAntwort(Mime m, double t, {required String was, required double stimmt}) {
  final y = m.masse.schulterY + 30, h = ruhe(m, t)
    ..a = Offset(40, y)
    ..ha = Hand.tasse.mit(w: 1.0)
    ..b = Offset(60, y)
    ..hb = Hand.tasse.mit(w: -1.0, d: -1);
  switch (was) {
    case 'sagt':
      return h
        ..mund = 0.3 + 0.3 * _s(t, 2.9)
        ..nick = stimmt > 0.5 ? 0.5 * _s(t, 1.1) : 0
        ..kopf = 0.05 * _s(t, 0.6)
        ..miene = stimmt > 0.6 ? 'hoch' : (stimmt > 0.2 ? 'ruhig' : 'schief');
    case 'still':
      // Jetzt hat jemand gefragt.
      return h
        ..a = Offset(45, y + 1)
        ..ha = Hand.faust.mit(w: 1.1)
        ..b = Offset(56, y - 1)
        ..hb = Hand.faust.mit(w: -1.1, d: -1)
        ..lid = 0
        ..miene = 'staunt';
    default:
      return h
        ..kopf = 0.03 * _s(t, 0.23)
        ..miene = t % 6 > 4.2 ? 'runter' : (stimmt > 0.6 ? 'hoch' : 'ruhig');
  }
}

abstract final class Fragemaler {
  static const _blei = Color(0xFF34343A), streifenfarben = [Color(0xFFF6E3A1), Color(0xFFBFD9DE), Color(0xFFE9C6B4), Color(0xFFCBD9AE)];

  static TextPainter wort(String t, double grad) =>
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1, fontWeight: FontWeight.w600, color: _blei)), textDirection: TextDirection.ltr)..layout();

  /// Die größte Schrift, bei der jedes der [worte] in [breite] mal [hoehe] passt.
  static double grad(Iterable<String> worte, double breite, double hoehe) {
    var g = hoehe * 0.62;
    for (final w in worte) {
      final t = wort(w, g);
      if (t.width > breite) g *= breite / t.width;
      t.dispose();
    }
    return g;
  }

  // -------------------------------------------------------------------- Bühne

  /// Alles, was stillsteht: die Treppe und der Tisch, auf dem das Blatt liegt.
  static void raum(Canvas c, Frageplan p) {
    final g = p.g, s = Stift(c, 1101), alles = Rect.fromLTRB(-1, -1, g.width + 1, g.height + 1);
    maleHolz(s, Path()..addRect(alles), const Color(0xFF4E3524), h: 0);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.blatt.center, math.max(g.width, g.height) * 0.6, const [Color(0x00000000), Color(0xC0100804)]));
    final r = p.buehne.inflate(1);
    c
      ..save()
      ..clipRect(r);
    _treppe(c, p, r);
    c.restore();
    // Die Kante zwischen Treppe und Tisch.
    final (a, b) = p.hoch ? (p.buehne.bottomLeft, p.buehne.bottomRight) : (p.buehne.topRight, p.buehne.bottomRight);
    c
      ..drawLine(a + const Offset(0.4, 0.6), b + const Offset(0.4, 0.6), Paint()
        ..strokeWidth = 1.5
        ..color = const Color(0x88000000))
      ..drawLine(a, b, Paint()
        ..strokeWidth = 1
        ..color = const Color(0xFF8A6A44));
  }

  static void _treppe(Canvas c, Frageplan p, Rect r) {
    final s = Stift(c, 1102), hoch = p.hoch, unten = hoch ? r.bottom : r.height * 0.93, stufe = hoch ? 6.4 : 7.6, mitte = r.left + r.width * (hoch ? 0.56 : 0.58);
    c.drawRect(r, Paint()..color = const Color(0xFF394A44));
    // Bilder von Leuten, die auch niemand gefragt hat.
    for (final (i, x) in const [0.13, 0.9].indexed) {
      final o = Offset(r.left + r.width * x, p.oben + (hoch ? 7.0 : 10));
      s
        ..koerper(ovalPfad(o, 8.4, 10.4), const Color(0xFF9A7438), h: 0.6)
        ..koerper(ovalPfad(o, 6.8, 8.8), i == 0 ? const Color(0xFF4A4238) : const Color(0xFF3B4450), h: 0);
      c
        ..save()
        ..clipPath(ovalPfad(o, 6.8, 8.8))
        ..drawOval(Rect.fromCenter(center: o + const Offset(0, 5), width: 7.4, height: 6), Paint()..color = const Color(0xFF241E1A))
        ..drawOval(Rect.fromCenter(center: o + const Offset(0, -0.6), width: 3.2, height: 4), Paint()..color = const Color(0xFFC9A88A))
        ..drawOval(Rect.fromCenter(center: o + const Offset(0, -2.3), width: 3.6, height: 2), Paint()..color = i == 0 ? const Color(0xFFCFCAC0) : const Color(0xFF5A4030))
        ..restore();
    }
    // Die Stufen, von oben nach unten, jede ein wenig breiter.
    const n = 7;
    for (var i = n; i >= 0; i--) {
      final y = unten - stufe * i, u = 1 - i / n, b = r.width * (0.36 + 0.3 * u), auf = Rect.fromLTRB(mitte - b, y - stufe * 0.36, mitte + b, y + 0.2), vor = Rect.fromLTRB(mitte - b, y, mitte + b, y + stufe * 0.72);
      maleHolz(s, Path()..addRect(vor), ton(const Color(0xFF5C3F29), -0.18 * (1 - u)), h: 0);
      maleHolz(s, Path()..addRect(auf), ton(const Color(0xFF8A6340), -0.22 * (1 - u)), h: 0.4);
      final l = b * 0.52, laeufer = ton(const Color(0xFF3E6A72), -0.2 * (1 - u));
      c
        ..drawRect(Rect.fromLTRB(mitte - l, auf.top, mitte + l, auf.bottom), Paint()..color = ton(laeufer, 0.1))
        ..drawRect(Rect.fromLTRB(mitte - l, vor.top, mitte + l, vor.bottom), Paint()..color = laeufer);
      for (final x in [mitte - l + 0.9, mitte + l - 0.9]) {
        c.drawLine(Offset(x, auf.top), Offset(x, vor.bottom), Paint()
          ..strokeWidth = 0.4
          ..color = const Color(0xCCD8B568));
      }
      s.strang(Path()
        ..moveTo(mitte - l - 0.7, vor.bottom - 0.1)
        ..lineTo(mitte + l + 0.7, vor.bottom - 0.1), const Color(0xFFC9A04E), 0.36);
    }
    // Links das Geländer, unten mit einer Kugel, die blank ist von vielen Händen.
    final x0 = mitte - r.width * 0.36, x1 = mitte - r.width * (hoch ? 0.6 : 0.56);
    for (var i = 0; i < 6; i++) {
      final u = i / 6, x = x0 + (x1 - x0) * u, y = unten - stufe * n * (1 - u) - stufe * 0.3;
      s.strang(Path()
        ..moveTo(x, y)
        ..lineTo(x, y - 8), const Color(0xFF6B4A2E), 0.8);
    }
    s
      ..strang(Path()
        ..moveTo(x0, unten - stufe * n - 8.6)
        ..lineTo(x1, unten - 8.8), const Color(0xFF7A5434), 1.7)
      ..koerper(Path()..addRect(Rect.fromLTRB(x1 - 1.8, unten - 11, x1 + 1.8, r.bottom + 1)), const Color(0xFF6B4A2E), h: 0.8)
      ..koerper(kreisPfad(Offset(x1, unten - 12.4), 2.4), const Color(0xFF8E6540), h: 0.7, glanz: 0.5);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [Color(0xAA0E0A08), Color(0x110E0A08), Color(0x660E0A08)], const [0, 0.5, 1]));
  }

  /// Rock, Schürze und Schuhe, dazwischen im Schoß die Schlüssel, in Hundertsteln der Büste. [klirrt]: wie weit der Bund schwingt.
  static void schoss(Canvas c, Mime m, Color kleid, double t, double klirrt) {
    final s = Stift(c, 1103), y = m.masse.schulterY + 24;
    for (final x in const [-1.0, 1.0]) {
      s.koerper(Path()
        ..moveTo(50 + x * 7, y + 55)
        ..quadraticBezierTo(50 + x * 8, y + 63, 50 + x * 16, y + 64)
        ..quadraticBezierTo(50 + x * 21, y + 63, 50 + x * 17, y + 55)
        ..close(), const Color(0xFF2A2422), h: 0.8, glanz: 0.4);
    }
    s.koerper(Path()
      ..moveTo(28, y - 3)
      ..quadraticBezierTo(15, y + 10, 17, y + 23)
      ..quadraticBezierTo(21, y + 42, 22, y + 57)
      ..quadraticBezierTo(50, y + 61, 78, y + 57)
      ..quadraticBezierTo(79, y + 42, 83, y + 23)
      ..quadraticBezierTo(85, y + 10, 72, y - 3)
      ..close(), kleid, h: 1.4);
    s.koerper(Path()
      ..moveTo(34, y - 4)
      ..quadraticBezierTo(24, y + 12, 26, y + 23)
      ..quadraticBezierTo(30, y + 36, 31, y + 46)
      ..quadraticBezierTo(50, y + 50, 69, y + 46)
      ..quadraticBezierTo(70, y + 36, 74, y + 23)
      ..quadraticBezierTo(76, y + 12, 66, y - 4)
      ..close(), const Color(0xFFF1EEE4), h: 0.6);
    // Die Knie und die Falten darunter.
    for (final (x0, x1) in const [(38.0, 40.0), (50.0, 50.0), (62.0, 60.0)]) {
      s.linie(Path()
        ..moveTo(x0, y + 22)
        ..quadraticBezierTo((x0 + x1) / 2 + 1, y + 34, x1, y + 46), const Color(0x44706A5C), 0.9);
    }
    s.linie(Path()
      ..moveTo(28, y + 19)
      ..quadraticBezierTo(39, y + 13, 49, y + 19)
      ..quadraticBezierTo(61, y + 13, 72, y + 19), const Color(0x55706A5C), 1);
    c
      ..save()
      ..translate(50, y + 5)
      ..rotate(0.42 * klirrt * math.sin(t * 11) + 0.06 * math.sin(t * 1.3) * (klirrt > 0 ? 1 : 0.2))
      ..translate(0, 4)
      ..scale(2.5);
    maleFundstueck(c, 'schluesselbund', 77);
    c.restore();
  }

  /// Eine graue Katze ohne jedes Schuldgefühl. Null ist, wo sie sitzt. [wach]: Von ihr ist die Rede. Der Bart war schon blauer.
  static void katze(Canvas c, double t, double wach) {
    const fell = Color(0xFF7D7F86), hell = Color(0xFFA9ABB0);
    final s = Stift(c, 1104), schwanz = 1.2 * _s(t, 0.21);
    s
      ..schatten(ovalPfad(const Offset(0, 0), 13, 2.4), h: 0.4)
      ..strang(Path()
        ..moveTo(4, -1.4)
        ..quadraticBezierTo(10, 0, 9.4, -4 + schwanz)
        ..quadraticBezierTo(9, -7 + schwanz, 11 + schwanz * 0.4, -8.4 + schwanz), fell, 2)
      ..koerper(Path()
        ..moveTo(-5.6, 0)
        ..quadraticBezierTo(-7, -6, -3.6, -10)
        ..quadraticBezierTo(0, -12.6, 3.4, -10)
        ..quadraticBezierTo(7.2, -6, 5.8, 0)
        ..quadraticBezierTo(0, 1.3, -5.6, 0)
        ..close(), fell, h: 0.8)
      ..koerper(ovalPfad(const Offset(0, -4.6), 5.4, 7), hell, h: 0);
    for (final x in const [-1.9, 1.9]) {
      s.koerper(ovalPfad(Offset(x, -0.4), 3, 2), hell, h: 0.3);
    }
    c
      ..save()
      ..translate(0, -12.4)
      ..rotate(0.05 * _s(t, 0.17) - 0.1 * wach);
    for (final x in const [-1.0, 1.0]) {
      final zuckt = x > 0 && t % 4.7 < 0.16 ? 0.5 : 0.0;
      s
        ..koerper(vieleck([Offset(x * 1.1, -2.9), Offset(x * (3.5 + zuckt), -6.6 + zuckt), Offset(x * 4.3, -1.3)]), fell, h: 0.3)
        ..koerper(vieleck([Offset(x * 1.9, -3), Offset(x * (3.3 + zuckt), -5.4 + zuckt), Offset(x * 3.7, -1.9)]), const Color(0xFFC79A9A), h: 0);
    }
    s.koerper(ovalPfad(Offset.zero, 9.6, 8), fell, h: 0.6);
    for (final x in const [-2.6, 0.0, 2.6]) {
      s.strich(Offset(x * 0.5, -3.6), Offset(x * 0.34, -2.2), const Color(0x88505258), 0.5);
    }
    // Der Bart: Er hat an einer Tasse geleckt, an der auch ein anderer hätte lecken können.
    final bart = Path()..moveTo(-2.7, 1.7);
    for (final (x, y) in const [(-2.9, 2.9), (-2.1, 2.8), (-2.0, 4.0), (-1.2, 3.6), (-0.7, 4.9), (0.0, 4.1), (0.7, 4.9), (1.2, 3.6), (2.0, 4.0), (2.1, 2.8), (2.9, 2.9), (2.7, 1.7)]) {
      bart.lineTo(x, y);
    }
    bart
      ..quadraticBezierTo(1.4, 1.2, 0, 1.9)
      ..quadraticBezierTo(-1.4, 1.2, -2.7, 1.7)
      ..close();
    s
      ..koerper(ovalPfad(const Offset(0, 1.7), 4.8, 2.6), hell, h: 0)
      ..koerper(bart, const Color(0xFF9CC4DD), h: 0);
    s
      ..koerper(vieleck(const [Offset(-0.7, 0.7), Offset(0.7, 0.7), Offset(0, 1.5)]), const Color(0xFFB77F7F), h: 0.1)
      ..linie(Path()
        ..moveTo(-1.5, 2.3)
        ..quadraticBezierTo(-0.7, 2.9, 0, 1.9)
        ..quadraticBezierTo(0.7, 2.9, 1.5, 2.3), const Color(0xFF45464C), 0.24);
    for (final x in const [-1.0, 1.0]) {
      final o = Offset(x * 2.2, -0.9), auf = t % 5.3 > 5.15 ? 0.0 : 0.25 + 0.75 * wach;
      if (auf > 0.3) {
        c
          ..drawOval(Rect.fromCenter(center: o, width: 2, height: 1.9 * auf), Paint()..color = const Color(0xFFD9C45A))
          ..drawOval(Rect.fromCenter(center: o, width: 0.5, height: 1.7 * auf), Paint()..color = const Color(0xFF1C1A18));
      } else {
        s.linie(Path()
          ..moveTo(o.dx - 1, o.dy)
          ..quadraticBezierTo(o.dx, o.dy + 0.9, o.dx + 1, o.dy), const Color(0xFF2C2C30), 0.32);
      }
      for (final y in const [0.0, 0.7]) {
        s.strich(Offset(x * 2.4, 1.5 + y), Offset(x * 6.4, 0.9 + y * 2), const Color(0x99F4F4F4), 0.13);
      }
    }
    c.restore();
  }

  // --------------------------------------------------------------------- Blatt

  /// Die Streifen und das Blatt darüber. [lage] sagt je Streifen, welches Wort in der Mitte steht, auch halb dazwischen.
  static void blatt(Canvas c, Frageplan p, List<List<String>> worte, List<double> lage, List<double> grade, {int? glimmt, int? gewaehlt, double t = 0, double gestellt = 0}) {
    final s = Stift(c, 1105), b = p.blatt;
    final loch = Path()..fillType = PathFillType.evenOdd;
    loch.addRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)));
    for (var i = 0; i < worte.length; i++) {
      loch.addRect(p.fenster(i));
    }
    // Zuerst die Streifen, die links und rechts unter dem Blatt hervorschauen.
    for (var i = 0; i < worte.length; i++) {
      final f = p.fenster(i), farbe = streifenfarben[i % streifenfarben.length], bahn = Rect.fromLTRB(p.hoch ? -2 : p.buehne.right + 1.4, f.top + 0.35, p.g.width + 2, f.bottom - 0.35);
      s.papier(Path()..addRect(bahn), farbe, h: 0.35, fasern: 40);
      c
        ..save()
        ..clipRect(bahn);
      final n = worte[i].length, von = lage[i].floor() - 1, weit = f.width;
      for (var k = von; k <= von + 3; k++) {
        final x = f.center.dx + (k - lage[i]) * weit, w = wort(worte[i][k % n], grade[i]);
        if ((k - lage[i]).abs() < 1.3) w.paint(c, Offset(x - w.width / 2, f.center.dy - w.height / 2));
        w.dispose();
        // Zwischen zwei Stücken ist ein Strich mit dem Lineal.
        c.drawLine(Offset(x + weit / 2, bahn.top + 0.8), Offset(x + weit / 2, bahn.bottom - 0.8), Paint()
          ..strokeWidth = 0.22
          ..color = const Color(0x66504838));
      }
      c.restore();
    }
    // Darüber das Blatt mit seinen Fenstern.
    c.drawPath(loch.shift(const Offset(0.5, 0.8)), Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    c
      ..save()
      ..clipPath(loch);
    s.papier(Path()..addRect(b), const Color(0xFFF7F3E6), h: 0);
    final karo = Paint()
      ..strokeWidth = 0.1
      ..color = const Color(0x4A6E96BE);
    for (var x = b.left + 1.7; x < b.right; x += 1.7) {
      c.drawLine(Offset(x, b.top), Offset(x, b.bottom), karo);
    }
    for (var y = b.top + 1.7; y < b.bottom; y += 1.7) {
      c.drawLine(Offset(b.left, y), Offset(b.right, y), karo);
    }
    for (var x = b.left + 1.6; x < b.right - 0.8; x += 2.1) {
      c.drawCircle(Offset(x, b.top + 1.1), 0.44, Paint()..color = const Color(0xCC3A2616));
    }
    c.restore();
    for (var i = 0; i < worte.length; i++) {
      final f = p.fenster(i), hier = glimmt == i, dran = gewaehlt == i;
      c.drawRect(f, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hier || dran ? 0.8 : 0.24
        ..color = hier ? Color.fromRGBO(70, 170, 90, 0.65 + 0.35 * math.sin(t * 6)) : (dran ? const Color(0xE0E0A030) : const Color(0x885A5040)));
      // Kleine Pfeile: Hier kann man ziehen.
      for (final x in const [-1.0, 1.0]) {
        final o = Offset(x < 0 ? f.left + 1.5 : f.right - 1.5, f.center.dy), d = 0.16 * math.sin(t * 2.6 + i);
        c.drawPath(Path()
          ..moveTo(o.dx - x * 0.5 + x * d, o.dy - 1.1)
          ..lineTo(o.dx + x * 0.5 + x * d, o.dy)
          ..lineTo(o.dx - x * 0.5 + x * d, o.dy + 1.1), Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.42
          ..color = const Color(0xAA7A4A22));
      }
    }
    // Das Fragezeichen, mehrmals nachgezogen, damit man es ernst meint.
    final o = p.knopf, k = 1 - 0.1 * gestellt;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    for (var i = 0; i < 2; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(0.12 * i, -0.1 * i), width: Frageplan.gross * 1.9 + i * 0.3, height: Frageplan.gross * 1.76), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.34
        ..color = const Color(0xCC2F5F8A));
    }
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: Frageplan.gross * 1.8, height: Frageplan.gross * 1.66), Paint()..color = Color.fromRGBO(90, 150, 200, 0.12 + 0.3 * gestellt));
    final q = TextPainter(text: const TextSpan(text: '?', style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 7.4, height: 1, fontWeight: FontWeight.w700, color: Color(0xFF2F5F8A))), textDirection: TextDirection.ltr)..layout();
    q
      ..paint(c, Offset(-q.width / 2, -q.height / 2 - 0.2))
      ..dispose();
    c.restore();
  }
}
