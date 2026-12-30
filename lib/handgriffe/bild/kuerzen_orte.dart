import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../kuerzen_spiel.dart' show Kuerzort;
import 'fundstuecke.dart' show maleFundstueck;
import 'geraet.dart' show maleHolz;
import 'kuerzen.dart';
import 'mime.dart';
import 'reihe_toene.dart' show Reihentoene;
import 'stift.dart';

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Die drei Orte, an denen man ohne Telefon kürzt: die Halle hinter der offenen Tür, wo jemand so tut, als zähle er Handschuhe, das Pult mit
/// dem Schlüsselbrett, an dem jemand zwei Brillen trägt, und der Tisch im Besuchsraum, an dem zwei Finger eine Schere sind. Dazu die
/// verschneite Wache von neunzehnhundertacht: Dort hängt das Telefon an der Wand.
abstract final class Kuerzorte {
  static Color haut(LookDef l) => l.skin.length == 7 ? Color(0xFF000000 | (int.tryParse(l.skin.substring(1), radix: 16) ?? 0xE0B89A)) : const Color(0xFFE0B89A);

  static void _an(Canvas c, Offset o, double k, double w, VoidCallback f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    f();
    c.restore();
  }

  // --------------------------------------------------------------------- Räume

  static void raum(Canvas c, Kuerzplan p, Kuerzort ort) {
    final g = p.g, s = Stift(c, 971), alles = Rect.fromLTRB(-1, -1, g.width + 1, g.height + 1);
    maleHolz(s, Path()..addRect(alles), switch (ort) { Kuerzort.halle => const Color(0xFF8E6E48), Kuerzort.amt => const Color(0xFF5A3A22), Kuerzort.wache => const Color(0xFF6B4630), _ => const Color(0xFF9C8F7A) }, h: 0);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.gross.center, math.max(g.width, g.height) * 0.62, const [Color(0x00000000), Color(0xB0100804)]));
    final d = vieleck(p.drueben), r = d.getBounds();
    c
      ..save()
      ..clipPath(d);
    switch (ort) {
      case Kuerzort.halle:
        _halle(c, p, r);
      case Kuerzort.amt:
        _amt(c, p, r);
      case Kuerzort.wache:
        _wache(c, p, r);
      default:
        _besuch(c, p, r);
    }
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [Color(0x88100A04), Color(0x14100A04), Color(0x55100A04)], const [0, 0.45, 1]))
      ..restore();
  }

  /// Wo in der Halle der leere Bügel hängt.
  static Offset _buegel(Kuerzplan p, Rect r) => Offset(r.left + r.width * 0.23, p.oben + 3.4);

  static void _halle(Canvas c, Kuerzplan p, Rect r) {
    final s = Stift(c, 972), z = MaterialZufall(973), oben = p.oben, sockel = oben + (p.hoch ? 17 : 25);
    c.drawRect(r, Paint()..color = const Color(0xFF35493E));
    // Eine Tapete mit Farnen, die schon alles gehört hat.
    for (var y = r.top + 2, i = 0; y < sockel; y += 5.2, i++) {
      for (var x = r.left + (i.isEven ? 1.5 : 4.6); x < r.right + 3; x += 6.2) {
        final f = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.3
          ..color = const Color(0x3CB9C99A);
        for (final e in const [-1.0, 0.0, 1.0]) {
          c.drawPath(Path()
            ..moveTo(x, y + 1.8)
            ..quadraticBezierTo(x + e * 0.4, y, x + e * 1.7, y - 1.6 + e.abs() * 0.7), f);
        }
      }
    }
    maleHolz(s, Path()..addRect(Rect.fromLTRB(r.left, sockel, r.right, r.bottom)), const Color(0xFF563A25), h: 0.3);
    for (var x = r.left + 3; x < r.right; x += 9) {
      final f = Rect.fromLTRB(x, sockel + 3, x + 6.6, r.bottom + 3);
      s
        ..linie(Path()..addRect(f), const Color(0x99241409), 0.5)
        ..linie(Path()..addRect(f.shift(const Offset(0.35, 0.35))), const Color(0x44FFDDA8), 0.24);
    }
    s.koerper(Path()..addRect(Rect.fromLTRB(r.left - 1, sockel - 0.7, r.right + 1, sockel + 0.8)), const Color(0xFF6B4A2E), h: 0.5);
    // Die Garderobe mit allem, was nass war.
    final y = oben + 2.4;
    s.koerper(Path()..addRect(Rect.fromLTRB(r.left - 1, y - 1.1, r.right + 1, y + 0.9)), const Color(0xFF6B4A2E), h: 0.8);
    for (final (i, x) in const [0.05, 0.23, 0.79, 0.95].indexed) {
      final o = Offset(r.left + r.width * x, y);
      if (i != 1) _an(c, o + Offset(0, p.hoch ? 9.4 : 12), p.hoch ? 0.52 : 0.68, z.zwischen(-0.03, 0.03), () => maleFundstueck(c, 'mantel', 60 + i, farbe: const [Color(0xFF4B5563), Color(0xFF000000), Color(0xFF6A5B3C), Color(0xFF3C4A3A)][i]));
      s
        ..strang(Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 0.2, o.dy + 1.5, o.dx + 1.1, o.dy + 0.9), const Color(0xFFC79A4B), 0.45)
        ..metall(kreisPfad(o, 0.55), const Color(0xFFC79A4B), h: 0.2);
    }
  }

  static void _amt(Canvas c, Kuerzplan p, Rect r) {
    final s = Stift(c, 974), z = MaterialZufall(975), oben = p.oben, sockel = oben + (p.hoch ? 22 : 34);
    c
      ..drawRect(r, Paint()..color = const Color(0xFFE2CF9F))
      ..drawRect(Rect.fromLTRB(r.left, sockel, r.right, r.bottom), Paint()..color = const Color(0xFF7D8F6A))
      ..drawRect(Rect.fromLTRB(r.left, sockel - 0.5, r.right, sockel + 0.4), Paint()..color = const Color(0xFF54614A));
    s.koernung(Path()..addRect(r), 260, const Color(0x30FFFFFF), const Color(0x24705020), r: 0.16);
    // Das Schlüsselbrett. Hier hat jede Tür einen Namen und jeder Schlüssel einen Haken.
    final b = Rect.fromLTRB(r.left + 1.6, oben + 1.2, r.right - 1.6, oben + (p.hoch ? 19.5 : 29));
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8))), const Color(0xFF7A5230), h: 0.7);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(b.deflate(0.9), const Radius.circular(0.5))), const Color(0x66301A0A), 0.25);
    const breit = 5.6, hoch = 8.8;
    for (var y = b.top + 1.9, n = 0; y + 7 < b.bottom; y += hoch) {
      for (var x = b.left + 3; x < b.right - 1.6; x += breit, n++) {
        s
          ..metall(kreisPfad(Offset(x, y), 0.42), const Color(0xFFD9B45C), h: 0.2)
          ..papier(eckPfad(Offset(x + 1.7, y + 0.1), 1.7, 1.2, 0.2), const Color(0xFFF3EAD0), h: 0.1, fasern: 3)
          ..strich(Offset(x + 1.25, y + 0.1), Offset(x + 2.1, y + 0.1), const Color(0xAA3A2A18), 0.26);
        if (n % 9 == 4) continue; // Dieser ist gerade unterwegs.
        _an(c, Offset(x, y + 0.2), z.zwischen(0.86, 1.06), z.zwischen(-0.06, 0.06), () => _schluessel(Stift(c, 980 + n), n));
      }
    }
    // Vormittagssonne, schräg durchs Gitter.
    for (final dx in const [-14.0, -6.0, 2.0]) {
      final x = r.left + r.width * 0.5 + dx;
      c.drawPath(vieleck([Offset(x + 16, r.top), Offset(x + 21, r.top), Offset(x + 1, r.bottom), Offset(x - 5, r.bottom)]), Paint()
        ..blendMode = BlendMode.plus
        ..color = const Color(0x20FFE196));
    }
  }

  /// Eine kleine Wache im Winter: gekalkte Wand, eine Holzvertäfelung, hinter dem Fenster nur Schnee und eine Laterne.
  static void _wache(Canvas c, Kuerzplan p, Rect r) {
    final s = Stift(c, 977), z = MaterialZufall(978), oben = p.oben, sockel = oben + (p.hoch ? 23 : 38);
    c.drawRect(r, Paint()..color = const Color(0xFFCDBE9C));
    s.koernung(Path()..addRect(r), 320, const Color(0x30FFFFFF), const Color(0x24604020), r: 0.18);
    for (var x = r.left; x < r.right + 4; x += 4.2) {
      maleHolz(s, eckPfad(Offset(x + 2, sockel + 30), 4, 60, 0.2), const Color(0xFF6E4A2C), h: 0.2);
    }
    maleHolz(s, Path()..addRect(Rect.fromLTRB(r.left, sockel - 0.8, r.right, sockel + 1)), const Color(0xFF8A603A), h: 0.5);
    // Das Fenster, halb zugeschneit.
    final f = Rect.fromLTWH(r.left + r.width * (p.hoch ? 0.62 : 0.54), oben + 2, r.width * (p.hoch ? 0.3 : 0.36), p.hoch ? 16 : 25);
    c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF17203A), Color(0xFF33456C)]));
    final l = Offset(f.left + f.width * 0.3, f.top + f.height * 0.5);
    c
      ..save()
      ..clipRect(f);
    s
      ..strich(l, Offset(l.dx, f.bottom), const Color(0xFF10131C), 0.5)
      ..hauch(l, 7, const Color(0xAAFFC870))
      ..kreis(l, 0.9, const Color(0xFFFFE6A8));
    for (var i = 0; i < 70; i++) {
      s.kreis(Offset(z.zwischen(f.left, f.right), z.zwischen(f.top, f.bottom)), z.zwischen(0.12, 0.34), Color.fromRGBO(240, 246, 255, z.zwischen(0.5, 1)));
    }
    s.koerper(Path()..moveTo(f.left, f.bottom)..lineTo(f.left, f.bottom - 4)..quadraticBezierTo(f.left + f.width * 0.3, f.bottom - 7, f.left + f.width * 0.6, f.bottom - 3)..quadraticBezierTo(f.right - 2, f.bottom - 1.6, f.right, f.bottom - 3.4)..lineTo(f.right, f.bottom)..close(), const Color(0xFFE9F0F8), h: 0.2);
    c.restore();
    for (final b in [Rect.fromLTRB(f.left - 0.9, f.top - 0.9, f.right + 0.9, f.top + 0.3), Rect.fromLTRB(f.left - 1.4, f.bottom - 0.3, f.right + 1.4, f.bottom + 1.1), Rect.fromLTRB(f.left - 0.9, f.top, f.left + 0.3, f.bottom), Rect.fromLTRB(f.right - 0.3, f.top, f.right + 0.9, f.bottom), Rect.fromLTRB(f.center.dx - 0.4, f.top, f.center.dx + 0.4, f.bottom), Rect.fromLTRB(f.left, f.center.dy - 2.4, f.right, f.center.dy - 1.6)]) {
      maleHolz(s, Path()..addRect(b), const Color(0xFF7C5634), h: 0.4);
    }
    // Zwei Haken: ein Mantel mit Schnee auf den Schultern, daneben eine Trillerpfeife.
    final h = Offset(r.left + r.width * (p.hoch ? 0.13 : 0.15), oben + (p.hoch ? 5 : 7));
    s
      ..koerper(Path()..moveTo(h.dx - 1.4, h.dy)..quadraticBezierTo(h.dx - 6, h.dy + 2, h.dx - 5.4, h.dy + 19)..lineTo(h.dx + 5.4, h.dy + 19)..quadraticBezierTo(h.dx + 6, h.dy + 2, h.dx + 1.4, h.dy)..close(), const Color(0xFF2F3E5C), h: 0.7)
      ..linie(Path()..moveTo(h.dx, h.dy + 1)..lineTo(h.dx + 0.3, h.dy + 19), const Color(0x55101828), 0.3)
      ..linie(Path()..moveTo(h.dx - 4.6, h.dy + 3)..quadraticBezierTo(h.dx - 2, h.dy + 0.4, h.dx, h.dy + 0.5)..quadraticBezierTo(h.dx + 2, h.dy + 0.4, h.dx + 4.6, h.dy + 3), const Color(0xEEF4F8FF), 0.9)
      ..metall(kreisPfad(h, 0.6), const Color(0xFFD9B45C), h: 0.2);
    for (var i = 0; i < 4; i++) {
      s.metall(kreisPfad(Offset(h.dx - 1.3, h.dy + 5 + i * 3.4), 0.5), const Color(0xFFD9B45C), h: 0.15);
    }
    // Die Lampe steht auf dem Tisch, man sieht nur, was sie hell macht.
    final a = Offset(r.left + r.width * 0.3, r.bottom - 6);
    c.drawCircle(a, r.width * 0.8, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(a, r.width * 0.8, const [Color(0x55FFC060), Color(0x00FFC060)]));
  }

  /// Ein Schlüssel, so lang wie ein Suppenlöffel. Null ist der Haken.
  static void _schluessel(Stift s, int n) {
    final f = const [Color(0xFF8C8F92), Color(0xFFA38A55), Color(0xFF74777B)][n % 3];
    s
      ..linie(ovalPfad(const Offset(0, 1.1), 1.7, 2.1), ton(f, -0.3), 0.72)
      ..linie(ovalPfad(const Offset(-0.05, 1.05), 1.7, 2.1), f, 0.46)
      ..metall(eckPfad(const Offset(0, 4.3), 0.56, 4.3, 0.2), f, h: 0.3)
      ..metall(Path()..addRect(Rect.fromLTRB(0.2, 4.7 + n % 2 * 0.4, 1.5, 5.5 + n % 2 * 0.2)), f, h: 0.2)
      ..metall(Path()..addRect(const Rect.fromLTRB(0.2, 5.7, 1.2, 6.3)), f, h: 0.2);
  }

  static void _besuch(Canvas c, Kuerzplan p, Rect r) {
    final s = Stift(c, 976), oben = p.oben, sockel = oben + (p.hoch ? 20 : 31), w = r.width;
    c
      ..drawRect(r, Paint()..color = const Color(0xFFC9D6C6))
      ..drawRect(Rect.fromLTRB(r.left, sockel, r.right, r.bottom), Paint()..color = const Color(0xFF7C9C94))
      ..drawRect(Rect.fromLTRB(r.left, sockel - 0.35, r.right, sockel + 0.35), Paint()..color = const Color(0xFF4C6A64));
    s.koernung(Path()..addRect(r), 160, const Color(0x2AFFFFFF), const Color(0x1C2A4A40), r: 0.14);
    // Das Fenster zum Hof. Dort steht ein Busch, dem jemand einen Mantel gestrickt hat.
    final f = Rect.fromLTRB(r.left + w * 0.05, oben + 1.8, r.left + w * 0.31, oben + (p.hoch ? 17.6 : 24));
    s.koerper(Path()..addRect(f.inflate(1)), const Color(0xFFF1EFE6), h: 0.6);
    c
      ..save()
      ..clipRect(f)
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF9FB6C8), Color(0xFFDDE7EC)]))
      ..drawRect(Rect.fromLTRB(f.left, f.top + f.height * 0.42, f.right, f.top + f.height * 0.72), Paint()..color = const Color(0xFFA98F78))
      ..drawRect(Rect.fromLTRB(f.left, f.top + f.height * 0.40, f.right, f.top + f.height * 0.45), Paint()..color = const Color(0xFFF7FAFC))
      ..drawRect(Rect.fromLTRB(f.left, f.top + f.height * 0.72, f.right, f.bottom), Paint()..color = const Color(0xFFF4F8FA));
    final m = Offset(f.center.dx + 0.4, f.top + f.height * 0.72), k = f.width / 12;
    for (final x in const [-1.0, -0.3, 0.5, 1.2]) {
      s.strich(m + Offset(x * k * 0.7, -3 * k), m + Offset(x * k * 2.2, -7.4 * k), const Color(0xFF5B4634), 0.3 * k);
    }
    final mantel = Path()
      ..moveTo(m.dx - 3.1 * k, m.dy + 1.6 * k)
      ..quadraticBezierTo(m.dx - 4.2 * k, m.dy - 3 * k, m.dx - 1.7 * k, m.dy - 5.6 * k)
      ..quadraticBezierTo(m.dx, m.dy - 6.6 * k, m.dx + 1.9 * k, m.dy - 5.5 * k)
      ..quadraticBezierTo(m.dx + 4.1 * k, m.dy - 3 * k, m.dx + 3.2 * k, m.dy + 1.6 * k)
      ..close();
    s.koerper(mantel, const Color(0xFFE58FAE), h: 0.4);
    c
      ..save()
      ..clipPath(mantel);
    for (var y = -6.0; y < 2; y += 0.9) {
      for (var x = -4.0; x < 4.4; x += 0.9) {
        c.drawPath(Path()
          ..moveTo(m.dx + x * k, m.dy + y * k)
          ..lineTo(m.dx + (x + 0.35) * k, m.dy + (y + 0.5) * k)
          ..lineTo(m.dx + (x + 0.7) * k, m.dy + y * k), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.17 * k
          ..color = const Color(0x66A64A72));
      }
    }
    c.restore();
    for (final y in const [-3.6, -1.6, 0.4]) {
      s.koerper(kreisPfad(m + Offset(0, y * k), 0.42 * k), const Color(0xFFF7F0DA), h: 0.1);
    }
    c.restore();
    for (var i = 1; i < 4; i++) {
      final x = f.left + f.width * i / 4;
      s.strang(Path()
        ..moveTo(x, f.top)
        ..lineTo(x, f.bottom), const Color(0xFF6F7A7C), 0.55);
    }
    // Eine Hausordnung, die man zu Ende lesen kann.
    final a = Rect.fromLTRB(r.left + w * 0.84, oben + 3, r.left + w * 0.985, oben + (p.hoch ? 15 : 17));
    s
      ..papier(Path()..addRect(a), const Color(0xFFFBF8EE), h: 0.3)
      ..schrift(a.deflate(1), p.hoch ? 7 : 9, const Color(0xAA39424A), breite: 0.2, gedruckt: true)
      ..koerper(kreisPfad(a.topCenter + const Offset(0, 0.6), 0.45), const Color(0xFF3F7FB0), h: 0.2);
  }

  static void kante(Canvas c, Offset a, Offset b, Kuerzort ort) {
    final (breit, farbe, hell) = switch (ort) {
      Kuerzort.halle => (2.4, const Color(0xFF7A5434), const Color(0x99E9C08A)),
      Kuerzort.amt => (1.5, const Color(0xFFB08A3E), const Color(0xCCFFE9A8)),
      Kuerzort.wache => (1.3, const Color(0xFFF1EDE2), const Color(0xFFFFFFFF)),
      _ => (1.3, const Color(0xFFC6CBCB), const Color(0xCCFFFFFF)),
    };
    final n = Offset(-(b - a).dy, (b - a).dx) / (b - a).distance;
    c
      ..drawLine(a + const Offset(0.5, 0.9), b + const Offset(0.5, 0.9), Paint()
        ..strokeWidth = breit + 0.5
        ..color = const Color(0x77000000))
      ..drawLine(a, b, Paint()
        ..strokeWidth = breit
        ..color = farbe)
      ..drawLine(a - n * breit * 0.3, b - n * breit * 0.3, Paint()
        ..strokeWidth = 0.28
        ..color = hell);
  }

  // -------------------------------------------------------------------- Papier

  /// Der Einkaufszettel aus der Küche, das Formular vom Pult, ein Pralinenpapier oder ein Blatt aus Juttas Ordner.
  static void blatt(Canvas c, Rect r, int nr, double masch, Kuerzort ort) {
    final s = Stift(c, 990 + nr), z = MaterialZufall(991 + nr), p = Paint()..strokeWidth = 0.12;
    switch (ort) {
      case Kuerzort.halle:
        s.papier(Path()..addRect(r), const Color(0xFFF5EACD), h: 0.5);
        p.color = const Color(0x55A07A4A);
        for (var y = r.top + masch * 1.9; y < r.bottom - 0.4; y += masch * 1.5) {
          c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
        }
        // Pflaumenmus. In dieser Küche bleibt kein Papier sauber.
        for (var i = 0; i < 3; i++) {
          final o = Offset(r.right - masch * z.zwischen(1.2, 3.4), r.bottom - masch * z.zwischen(0.9, 2.2));
          c.drawPath(s.klecks(o, masch * z.zwischen(0.3, 0.8), masch * z.zwischen(0.25, 0.6)), Paint()..color = const Color(0x4A4C3566));
        }
      case Kuerzort.amt:
        s.papier(Path()..addRect(r), const Color(0xFFEDE4C9), h: 0.5);
        final f = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.16
          ..color = const Color(0x99365E50);
        c
          ..drawRect(r.deflate(masch * 0.28), f)
          ..drawRect(r.deflate(masch * 0.44), f..strokeWidth = 0.09);
        // Gedruckt ist nur der Kopf, und jemand hat ein Wort darin unterstrichen.
        final k = Rect.fromLTRB(r.left + masch * 1.1, r.top + masch * 0.62, r.left + r.width * 0.5, r.top + masch * 1.02);
        s
          ..schrift(k, 1, const Color(0xBB2F4A40), breite: masch * 0.11, gedruckt: true)
          ..strich(Offset(k.left + k.width * 0.4, k.bottom + masch * 0.16), Offset(k.left + k.width * 0.66, k.bottom + masch * 0.1), const Color(0xFFC46A3A), masch * 0.09);
        c.drawCircle(Offset(r.right - masch * 1.7, r.top + masch * 0.9), masch * 0.42, f..strokeWidth = 0.12);
      case Kuerzort.wache:
        Reihentoene.pralinenpapier(s, r, nr, rand: math.min(1.3, masch * 0.62));
      default:
        s.papier(Path()..addRect(r), const Color(0xFFF0F5E8), h: 0.5);
        p.color = const Color(0x5574A06E);
        for (var y = r.top + masch * 1.6; y < r.bottom - 0.4; y += masch * 1.25) {
          c.drawLine(Offset(r.left, y), Offset(r.right, y), p);
        }
        p
          ..color = const Color(0x66C48A5A)
          ..strokeWidth = 0.16;
        for (final x in [r.right - masch * 1.5, r.right - masch * 3.2]) {
          c.drawLine(Offset(x, r.top), Offset(x, r.bottom), p);
        }
        for (final x in const [0.36, 0.64]) {
          c.drawCircle(Offset(r.left + r.width * x, r.top + masch * 0.62), masch * 0.34, Paint()..color = const Color(0xCC3A3026));
        }
    }
  }

  // --------------------------------------------------------------------- Leute

  static Haltung haltung(Kuerzort ort, Mime m, double t, {required String was}) => switch (ort) { Kuerzort.halle => _lauert(m, t, was), Kuerzort.amt => _prueft(m, t, was), _ => _schneidet(m, t, was) };

  /// Er zählt Handschuhe. Seit einer Viertelstunde sind es sechs.
  static Haltung _lauert(Mime m, double t, String was) {
    final y = m.masse.schulterY, h = ruhe(m, t)
      ..a = Offset(33, y + 12)
      ..ha = Hand.tasse.mit(w: 0.15);
    switch (was) {
      case 'hin':
        return h
          ..b = Offset(50 + m.masse.kopf + 5, m.masse.auge + 11)
          ..hb = Hand.flach.mit(w: -0.25, d: -1)
          ..eb = const Offset(1, 0.45)
          ..kopf = 0.1
          ..kopfweg = const Offset(2.2, 0)
          ..miene = 'weg';
      case 'gut':
        return h
          ..b = Offset(66, y + 5)
          ..hb = Hand.offen.mit(w: 0.1, d: -1)
          ..lid = 0
          ..kopfweg = const Offset(0, -1.2)
          ..miene = 'staunt';
      case 'fragt' || 'nein':
        return h
          ..b = Offset(57, m.masse.kinn + 3 + 0.8 * _s(t, 1.4))
          ..hb = Hand.zeigt.mit(w: -0.5, d: -1)
          ..kopf = -0.09
          ..miene = 'schief';
      case 'still':
        // Der Handschuh für Donnerstag. Man hat es auf einmal eilig.
        return h
          ..a = Offset(41, y + 6)
          ..ha = Hand.offen.mit(w: 0.12)
          ..b = Offset(45 + 1.6 * _s(t, 0.8).abs(), y + 15 + 2.2 * _s(t, 0.8).abs())
          ..hb = Hand.faust.mit(w: -0.9, d: -1)
          ..kopf = 0.05
          ..kopfweg = Offset(1.4 + 0.5 * _s(t, 0.5), 0)
          ..miene = 'weg';
      default:
        final tippt = (t * 0.9) % 1;
        return h
          ..b = Offset(56 - 4 * ((t * 0.9).floor() % 3) - (tippt < 0.25 ? 3 * math.sin(tippt * 4 * math.pi) : 0), y + 4)
          ..hb = Hand.zeigt.mit(w: -1.25, d: -1)
          ..mund = 0.14 + 0.12 * _s(t, 0.9)
          ..miene = t % 4.4 > 2.7 ? 'weg' : 'runter';
    }
  }

  /// Sie faltet Zettel, und was sie liest, liest sie mit zwei Brillen.
  static Haltung _prueft(Mime m, double t, String was) {
    final y = m.masse.schulterY, h = ruhe(m, t);
    switch (was) {
      case 'hin' || 'still':
        return h
          ..a = Offset(34, y + 9)
          ..ha = Hand.tasse.mit(w: 0.5)
          ..b = Offset(66, y + 9)
          ..hb = Hand.tasse.mit(w: -0.5, d: -1)
          ..kopfweg = Offset(1.4 * _s(t, 0.3), 1.8)
          ..nick = 0.5
          ..mund = was == 'hin' ? 0.3 + 0.3 * _s(t, 2.7) : 0
          ..miene = 'runter';
      case 'gut':
        return h
          ..a = Offset(36, y + 22)
          ..b = Offset(68, y + 2)
          ..hb = Hand(w: 0.1, f: const [1, 0, 0, 0, 0], spreiz: 0, d: -1)
          ..eb = const Offset(0.9, 0.6)
          ..nick = 0.6 * _s(t, 1.2)
          ..miene = 'froh';
      case 'fragt' || 'nein':
        return h
          ..b = Offset(50 + m.masse.kopf + 1, m.masse.auge - 4 * _tausch(t))
          ..hb = Hand.spitz.mit(w: -0.9, d: -1)
          ..eb = const Offset(1, 0.4)
          ..kopf = -0.05
          ..kopfweg = const Offset(0, 1)
          ..miene = 'schief';
      default:
        final f = 5 * _s(t, 0.42);
        return h
          ..a = Offset(39 + f * 0.3, y + 12)
          ..ha = Hand.flach.mit(w: 1.1)
          ..b = Offset(61 + f, y + 11 - f.abs() * 0.4)
          ..hb = Hand.flach.mit(w: -1.1, d: -1)
          ..miene = t % 5 > 3.2 ? 'hoch' : 'runter';
    }
  }

  /// Null: die eine Brille auf der Nase. Eins: die andere.
  static double _tausch(double t) => 0.5 - 0.5 * math.cos(t * 3.4);

  /// Zwei Finger sind die Schere. Echte gibt es hier nicht.
  static Haltung _schneidet(Mime m, double t, String was) {
    final y = m.masse.schulterY, h = ruhe(m, t)..eb = const Offset(0.95, 0.6);
    Hand schere(double auf) => Hand(w: -0.35, f: const [0, 1, 1, 0, 0], spreiz: 2 * auf, d: -1);
    switch (was) {
      case 'hin':
        return h
          ..b = Offset(75, y - 6)
          ..hb = schere(1.5)
          ..kopf = 0.06
          ..miene = 'weg';
      case 'gut':
        return h
          ..b = Offset(72, y + 10)
          ..hb = schere(0.1)
          ..nick = 0.6 * _s(t, 1.2)
          ..miene = 'froh';
      case 'fragt' || 'nein':
        return h
          ..b = Offset(72 + 1.2 * _s(t, 2.4), y - 8)
          ..hb = schere(0.75 + 0.8 * _s(t, 2.4))
          ..kopf = -0.07
          ..mund = 0.2 + 0.2 * _s(t, 2.4)
          ..miene = 'schief';
      case 'still':
        // Schnipp hat sie nicht gesagt. Die Finger wissen es noch nicht.
        return h
          ..b = Offset(73, y - 3)
          ..hb = schere(0.9)
          ..lid = 0
          ..miene = t % 4 > 2.4 ? 'froh' : 'staunt';
      default:
        return h
          ..b = Offset(75, y - 2 + 0.8 * _s(t, 0.4))
          ..hb = schere(0.75 + 0.35 * _s(t, 0.7))
          ..miene = 'schief';
    }
  }

  /// Was zwischen Leib und Händen ist, in Hundertsteln der Büste: Handschuhe, ein Zettel, zwei Brillen.
  static void davor(Canvas c, Kuerzort ort, Mime m, Haltung h, double t, String was) {
    final kopf = h.kopfweg + Offset(0, h.nick * 2.4);
    if (ort == Kuerzort.halle) {
      const farben = [Color(0xFF5D6670), Color(0xFF6E4E2E), Color(0xFF2F3E55)];
      for (var i = was == 'still' ? 1 : 0; i < 3; i++) {
        final w = 0.36 * (i - 1) - 0.06, o = was == 'still' ? Offset(24, m.masse.schulterY + 16) : h.a + const Offset(0, 3);
        _an(c, o + Offset(math.sin(w), -math.cos(w)) * 13, 1.55, w, () => maleFundstueck(c, 'handschuh', 40 + i, farbe: farben[i]));
      }
    }
    if (ort == Kuerzort.amt) {
      final s = Stift(c, 995), y = m.masse.schulterY;
      if (was == 'hin' || was == 'still' || was == 'wartet') {
        final mitte = was == 'wartet' ? Offset(50, y + 11) : Offset(50, y + 5), gross = was == 'wartet' ? const Size(19, 9) : const Size(29, 17);
        _an(c, mitte, 1, was == 'wartet' ? 0.04 : -0.03, () {
          s
            ..papier(eckPfad(Offset.zero, gross.width, gross.height), const Color(0xFFF3EBD3), h: 0.8, fasern: 8)
            ..schrift(Rect.fromCenter(center: Offset.zero, width: gross.width * 0.8, height: gross.height * 0.7), was == 'wartet' ? 2 : 4, const Color(0x99404038), breite: 0.5);
        });
      }
      final u = was == 'fragt' || was == 'nein' ? _tausch(t) : 0.0, nase = Offset(50 + m.masse.dreh * 0.8, m.masse.auge + 1) + kopf, stirn = Offset(50 + m.masse.dreh * 0.5, m.masse.auge - 11) + kopf;
      c
        ..save()
        ..translate(50, m.masse.kinn)
        ..rotate(h.kopf)
        ..translate(-50, -m.masse.kinn);
      _an(c, Offset.lerp(nase, stirn, u)!, 2.3, 0, () => maleFundstueck(c, 'brille', 31, farbe: const Color(0xFF3A2A1E)));
      _an(c, Offset.lerp(stirn, nase, u)!, 2.3, 0, () => maleFundstueck(c, 'brille', 32, farbe: const Color(0xFF8A5A24)));
      c.restore();
    }
  }

  /// Was vor allem anderen liegt und sich bewegt: Licht, und in der Halle der leere Bügel.
  static void vorn(Canvas c, Kuerzplan p, Kuerzort ort, double t, double klappert) {
    final r = vieleck(p.drueben).getBounds();
    switch (ort) {
      case Kuerzort.halle:
        final o = _buegel(p, r), w = 0.55 * math.sin(t * 13) * klappert * klappert + 0.03 * math.sin(t * 0.9), s = Stift(c, 996);
        _an(c, o, p.hoch ? 1.0 : 1.2, w, () {
          s
            ..linie(Path()
              ..moveTo(-0.6, 0.2)
              ..quadraticBezierTo(0.1, -1.1, 0.7, 0)
              ..quadraticBezierTo(0.8, 0.9, 0, 1.2)
              ..lineTo(0, 2), const Color(0xFFB9BCC0), 0.3)
            ..koerper(Path()
              ..moveTo(-5.2, 4.7)
              ..quadraticBezierTo(-2.4, 2.2, 0, 1.9)
              ..quadraticBezierTo(2.4, 2.2, 5.2, 4.7)
              ..lineTo(4.8, 5.4)
              ..quadraticBezierTo(2.2, 3.4, 0, 3.1)
              ..quadraticBezierTo(-2.2, 3.4, -4.8, 5.4)
              ..close(), const Color(0xFFB98B4E), h: 0.5);
        });
        // Aus der Küche fällt Licht durch die offene Tür.
        final von = p.hoch ? r.bottomCenter : r.centerRight, bis = p.hoch ? Offset(r.center.dx, r.bottom - r.height * 0.7) : Offset(r.left + r.width * 0.2, r.center.dy);
        c.drawRect(r, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(von, bis, [Color.fromRGBO(255, 190, 100, 0.26 + 0.02 * math.sin(t * 5)), const Color(0x00FFBE64)]));
      case Kuerzort.wache:
        c.drawRect(r, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(r.bottomLeft, r.width * 0.9, [Color.fromRGBO(255, 190, 100, 0.16 + 0.02 * math.sin(t * 6) * math.sin(t * 2.3)), const Color(0x00FFBE64)]));
      case Kuerzort.amt:
        c.drawRect(r, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(r.topRight, r.width * 0.9, [Color.fromRGBO(255, 215, 130, 0.2 + 0.015 * math.sin(t * 0.8)), const Color(0x00FFD782)]));
      default:
        c.drawRect(r, Paint()
          ..blendMode = BlendMode.plus
          ..color = Color.fromRGBO(200, 225, 255, 0.05 + (t % 7.3 < 0.06 ? 0.05 : 0)));
    }
  }
}
