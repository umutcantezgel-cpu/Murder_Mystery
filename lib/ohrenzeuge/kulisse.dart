import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Kisten, die im Freien spielen: Himmel und Pflaster statt Wand und Dielen.
const freiePlaetze = {
  'regen': (Color(0xFF53687A), Color(0xFF6C6A6E)),
  'markt': (Color(0xFF9CC3CF), Color(0xFF9A8B77)),
  'prater': (Color(0xFF4D4A78), Color(0xFF7D6B52)),
  'elf': (Color(0xFFC7B48E), Color(0xFF8F8069)),
};

/// Was an der Rückwand einer Kiste hängt. Zu sehen erst bei Licht; [sicht] blendet es ein.
/// [wand] ist die Rückwand, ihre Unterkante der Boden.
void maleKulisse(Canvas canvas, String kiste, Rect wand, double sicht) {
  if (sicht <= 0) return;
  Paint f(int c, [double a = 1]) => Paint()..color = Color(c).withValues(alpha: a * sicht);
  Paint s(int c, double w, [double a = 1]) => f(c, a)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;
  final wuerfel = math.Random(kiste.hashCode & 0xFF);
  final b = wand.width, h = wand.height, l = wand.left, o = wand.top;
  switch (kiste) {
    case 'laden':
      // Regale voller Kartons, der linke Schuh fehlt.
      const farben = [0xFFB0573A, 0xFFD9B36A, 0xFF7C8F6B, 0xFFE4D3AE, 0xFF5E6C86, 0xFF9C6B45];
      for (var r = 0; r < 4; r++) {
        final y = o + h * (0.3 + 0.2 * r);
        canvas.drawRect(Rect.fromLTWH(l + b * 0.03, y, b * 0.94, h * 0.022), f(0xFF4A2E1B));
        for (var x = l + b * 0.05; x < wand.right - b * 0.07;) {
          final w = b * (0.045 + wuerfel.nextDouble() * 0.02), k = h * (0.09 + wuerfel.nextDouble() * 0.05);
          if (wuerfel.nextInt(7) > 0) {
            canvas
              ..drawRect(Rect.fromLTWH(x, y - k, w, k), f(farben[wuerfel.nextInt(farben.length)]))
              ..drawRect(Rect.fromLTWH(x + w * 0.25, y - k * 0.7, w * 0.5, k * 0.35), f(0xFFF3E9D2, 0.8));
          }
          x += w * 1.12;
        }
      }
    case 'stiege':
      // Ein Treppenlauf, ein hohes Fenster und die Briefkästen.
      final fenster = Rect.fromLTWH(l + b * 0.4, o + h * 0.06, b * 0.13, h * 0.6);
      canvas
        ..drawRRect(RRect.fromRectAndCorners(fenster, topLeft: Radius.circular(fenster.width / 2), topRight: Radius.circular(fenster.width / 2)), f(0xFF27405A))
        ..drawCircle(fenster.center.translate(fenster.width * 0.12, -fenster.height * 0.2), fenster.width * 0.14, f(0xFFF5E3B5))
        ..drawLine(fenster.topCenter, fenster.bottomCenter, s(0xFFE8DCC0, 2.4))
        ..drawLine(fenster.centerLeft, fenster.centerRight, s(0xFFE8DCC0, 2.4));
      const n = 9;
      final lauf = Path()..moveTo(l + b * 0.58, wand.bottom);
      for (var i = 0; i < n; i++) {
        lauf
          ..lineTo(l + b * (0.58 + 0.042 * i), wand.bottom - h * 0.085 * (i + 1))
          ..lineTo(l + b * (0.58 + 0.042 * (i + 1)), wand.bottom - h * 0.085 * (i + 1));
      }
      lauf
        ..lineTo(wand.right, wand.bottom)
        ..close();
      canvas.drawPath(lauf, f(0xFF7A5637));
      for (var i = 0; i < n; i++) {
        final x = l + b * (0.6 + 0.042 * i), y = wand.bottom - h * 0.085 * (i + 1);
        canvas.drawLine(Offset(x, y), Offset(x, y - h * 0.2), s(0xFF2F2320, 1.8));
      }
      canvas.drawLine(Offset(l + b * 0.6, wand.bottom - h * 0.285), Offset(l + b * 0.94, wand.bottom - h * 0.965), s(0xFFC99A55, 4));
      for (var i = 0; i < 6; i++) {
        final k = Rect.fromLTWH(l + b * (0.13 + 0.065 * (i % 3)), o + h * (0.34 + 0.2 * (i ~/ 3)), b * 0.056, h * 0.16);
        canvas
          ..drawRect(k, f(0xFF3E5A4C))
          ..drawLine(k.topLeft.translate(k.width * 0.2, k.height * 0.3), k.topRight.translate(-k.width * 0.2, k.height * 0.3), s(0xFFE8DCC0, 1.6));
      }
    case 'theater':
      // Der Vorhang von hinten, und ein Spiegel mit Glühbirnen.
      const n = 26;
      for (var i = 0; i < n; i++) {
        canvas.drawRect(Rect.fromLTWH(l + b * i / n, o, b / n + 0.6, h * 0.97), f(i.isEven ? 0xFF8E2630 : 0xFF6E1B27));
      }
      canvas.drawRect(Rect.fromLTWH(l, o + h * 0.9, b, h * 0.07), f(0xFFD0A046));
      final sp = Rect.fromLTWH(l + b * 0.09, o + h * 0.2, b * 0.17, h * 0.55);
      canvas
        ..drawRect(sp.inflate(b * 0.014), f(0xFF3B2418))
        ..drawRect(sp, f(0xFFA9BFC0));
      for (var i = 0; i < 5; i++) {
        for (final x in [sp.left - b * 0.007, sp.right + b * 0.007]) {
          canvas.drawCircle(Offset(x, sp.top + sp.height * i / 4), b * 0.0075, f(0xFFFFE9B0));
        }
      }
    case 'zug':
      // Vier Fenster, dahinter Schnee und derselbe Mond.
      canvas.drawRect(Rect.fromLTWH(l, o + h * 0.72, b, h * 0.28), f(0xFF5B3320));
      for (var i = 0; i < 4; i++) {
        final r = Rect.fromLTWH(l + b * (0.05 + 0.24 * i), o + h * 0.12, b * 0.18, h * 0.5);
        canvas
          ..drawRRect(RRect.fromRectAndRadius(r.inflate(b * 0.008), const Radius.circular(8)), f(0xFFC99A55))
          ..save()
          ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)))
          ..drawRect(r, f(0xFF1E3350))
          ..drawCircle(r.topRight.translate(-r.width * (0.2 + 0.12 * i), r.height * 0.26), r.height * 0.09, f(0xFFF5E8C8))
          ..drawOval(Rect.fromCenter(center: r.bottomCenter.translate((i - 1.5) * r.width * 0.2, r.height * 0.1), width: r.width * 1.9, height: r.height * 0.8), f(0xFFD9E3EA))
          ..drawRect(Rect.fromLTWH(r.left, r.top, r.width * 0.16, r.height), f(0xFF9C3D34))
          ..drawRect(Rect.fromLTWH(r.right - r.width * 0.16, r.top, r.width * 0.16, r.height), f(0xFF9C3D34))
          ..restore();
      }
    case 'hotel':
      // Gestreifte Tapete und das Brett mit den zwölf Schlüsseln.
      for (var i = 0; i < 24; i += 2) {
        canvas.drawRect(Rect.fromLTWH(l + b * i / 24, o, b / 24, h), f(0xFF7D2F3A, 0.55));
      }
      canvas.drawRect(Rect.fromLTWH(l, o + h * 0.8, b, h * 0.2), f(0xFF4A2A1C));
      final brett = Rect.fromLTWH(l + b * 0.34, o + h * 0.14, b * 0.32, h * 0.54);
      canvas.drawRRect(RRect.fromRectAndRadius(brett, const Radius.circular(4)), f(0xFF5B3A22));
      for (var i = 0; i < 12; i++) {
        final m = Offset(brett.left + brett.width * (0.1 + 0.16 * (i % 6)), brett.top + brett.height * (0.24 + 0.48 * (i ~/ 6)));
        canvas.drawCircle(m, b * 0.005, f(0xFFE8DCC0));
        if (i == 11) continue; // Zwölf hängt nie am Brett.
        canvas
          ..drawLine(m, m.translate(0, brett.height * 0.18), s(0xFFE0B45A, 2.6))
          ..drawCircle(m.translate(0, brett.height * 0.2), b * 0.007, f(0xFFE0B45A));
      }
    case 'uhren':
      // Uhren, Uhren, Uhren. Keine zwei gehen gleich.
      for (var i = 0; i < 22; i++) {
        final r = h * (0.055 + wuerfel.nextDouble() * 0.05), m = Offset(l + b * (0.06 + 0.128 * (i % 8) + (i ~/ 8 == 1 ? 0.06 : 0)), o + h * (0.15 + 0.29 * (i ~/ 8) + wuerfel.nextDouble() * 0.06));
        if (i % 4 == 0) {
          final k = Rect.fromCenter(center: m.translate(0, r * 0.9), width: r * 2.2, height: r * 4);
          canvas
            ..drawRRect(RRect.fromRectAndRadius(k, Radius.circular(r * 0.3)), f(0xFF5B3520))
            ..drawLine(m.translate(0, r), m.translate(r * 0.3, r * 2.4), s(0xFFE0B45A, 1.6))
            ..drawCircle(m.translate(r * 0.3, r * 2.4), r * 0.28, f(0xFFE0B45A));
        }
        final z = wuerfel.nextDouble() * math.pi * 2;
        canvas
          ..drawCircle(m, r, f(const [0xFFC99A55, 0xFF3E5A4C, 0xFF8E2630, 0xFF33486A][i % 4]))
          ..drawCircle(m, r * 0.8, f(0xFFF6EDD8))
          ..drawLine(m, m + Offset(math.cos(z), math.sin(z)) * r * 0.62, s(0xFF2B2622, 1.8))
          ..drawLine(m, m + Offset(math.cos(z * 3.1), math.sin(z * 3.1)) * r * 0.42, s(0xFF2B2622, 2.4));
      }
    case 'schere':
      // Das Archiv: Schachteln, Spulen und eine rote Lampe.
      for (var r = 0; r < 3; r++) {
        final y = o + h * (0.32 + 0.27 * r);
        canvas.drawRect(Rect.fromLTWH(l + b * 0.04, y, b * 0.92, h * 0.025), f(0xFF26343A));
        for (var i = 0; i < 30; i++) {
          final x = l + b * (0.05 + 0.03 * i);
          if (i % 9 == 4 + r) {
            final m = Offset(x + b * 0.02, y - h * 0.095);
            canvas
              ..drawCircle(m, h * 0.09, f(0xFF8A5A34))
              ..drawCircle(m, h * 0.035, f(0xFFE8DCC0));
          } else if ((i + 1) % 9 != 4 + r + 1 && (i - 1) % 9 != 4 + r) {
            canvas.drawRect(Rect.fromLTWH(x, y - h * 0.17, b * 0.026, h * 0.17), f(const [0xFFB9A77F, 0xFFA08A5F, 0xFF8C6A48, 0xFFC9BC98][wuerfel.nextInt(4)]));
          }
        }
      }
      canvas
        ..drawCircle(Offset(l + b * 0.5, o + h * 0.05), b * 0.035, f(0xFFFF5A3C, 0.3))
        ..drawCircle(Offset(l + b * 0.5, o + h * 0.05), b * 0.014, f(0xFFFF5A3C));
    case 'poldi':
      // Girlanden und Lampions.
      for (var k = 0; k < 3; k++) {
        final a = Offset(l + b * k / 3, o + h * 0.08), e = Offset(l + b * (k + 1) / 3, o + h * 0.08), tief = h * 0.3;
        canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..quadraticBezierTo((a.dx + e.dx) / 2, a.dy + tief * 2, e.dx, e.dy),
            s(0xFFE8DCC0, 1.6));
        for (var i = 1; i < 8; i++) {
          final t = i / 8, p = Offset(a.dx + (e.dx - a.dx) * t, a.dy + tief * 4 * t * (1 - t));
          canvas.drawPath(Path()..addPolygon([p.translate(-b * 0.011, 0), p.translate(b * 0.011, 0), p.translate(0, h * 0.13)], true), f(const [0xFFD9503A, 0xFFE8B64C, 0xFF3F8C83, 0xFFF3E9D2][(i + k) % 4]));
        }
      }
      for (final (i, x) in const [0.17, 0.5, 0.83].indexed) {
        final m = Offset(l + b * x, o + h * 0.62);
        canvas
          ..drawCircle(m, h * 0.24, f(0xFFFFD98A, 0.2))
          ..drawOval(Rect.fromCenter(center: m, width: h * 0.22, height: h * 0.27), f(const [0xFFE8B64C, 0xFFD9503A, 0xFFE8B64C][i]));
        for (var k = -1; k < 2; k++) {
          canvas.drawLine(m.translate(-h * 0.1, k * h * 0.07), m.translate(h * 0.1, k * h * 0.07), s(0xFF7A3A1E, 1, 0.4));
        }
      }
    case 'bahnhof':
      // Das Hallendach aus Glas, die große Uhr, die Tafel und ein Zug unter Dampf.
      final dach = Path()
        ..moveTo(l, o + h * 0.62)
        ..quadraticBezierTo(l + b / 2, o - h * 0.55, wand.right, o + h * 0.62)
        ..lineTo(wand.right, o)
        ..lineTo(l, o)
        ..close();
      canvas.drawRect(wand, f(0xFF9DB4BC, 0.55));
      for (var i = 1; i < 14; i++) {
        final x = l + b * i / 14, t = i / 14, y = o + h * (0.62 - 4 * 0.585 * t * (1 - t));
        canvas.drawLine(Offset(x, wand.bottom - h * 0.12), Offset(x, y), s(0xFF4F5F66, i % 3 == 0 ? 3 : 1.2, 0.8));
      }
      for (final q in const [0.3, 0.5, 0.7]) {
        canvas.drawLine(Offset(l, o + h * q), Offset(wand.right, o + h * q), s(0xFF4F5F66, 1.2, 0.7));
      }
      canvas
        ..drawPath(dach, f(0xFF3B4247))
        ..drawPath(dach, s(0xFF6E7B80, 4));
      final uhr = Offset(l + b * 0.5, o + h * 0.3);
      canvas
        ..drawCircle(uhr, h * 0.15, f(0xFF2B2622))
        ..drawCircle(uhr, h * 0.13, f(0xFFF6EDD8));
      for (var i = 0; i < 12; i++) {
        final r = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
        canvas.drawLine(uhr + r * h * 0.105, uhr + r * h * 0.12, s(0xFF2B2622, 1.8));
      }
      canvas
        ..drawLine(uhr, uhr + Offset(h * 0.05, -h * 0.045), s(0xFF2B2622, 3))
        ..drawLine(uhr, uhr + Offset(-h * 0.02, h * 0.095), s(0xFF2B2622, 2));
      // Die Lokomotive steht hinten am Prellbock.
      final lok = Rect.fromLTWH(l + b * 0.52, o + h * 0.62, b * 0.4, h * 0.3);
      canvas
        ..drawRect(lok, f(0xFF5A2B26))
        ..drawRect(Rect.fromLTWH(lok.left, lok.top + lok.height * 0.62, lok.width, lok.height * 0.1), f(0xFFE0B45A, 0.8));
      for (var i = 0; i < 5; i++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(lok.left + lok.width * (0.05 + 0.19 * i), lok.top + lok.height * 0.16, lok.width * 0.13, lok.height * 0.36), const Radius.circular(3)), f(0xFFF3DCA0));
      }
      for (var i = 0; i < 6; i++) {
        canvas.drawCircle(Offset(l + b * (0.5 - 0.035 * i), o + h * (0.84 - 0.05 * i)), h * (0.05 + 0.022 * i), f(0xFFF1EDE4, 0.34 - 0.035 * i));
      }
      final tafel = Rect.fromLTWH(l + b * 0.08, o + h * 0.46, b * 0.24, h * 0.3);
      canvas.drawRRect(RRect.fromRectAndRadius(tafel, const Radius.circular(4)), f(0xFF20262A));
      for (var i = 0; i < 4; i++) {
        final y = tafel.top + tafel.height * (0.2 + 0.2 * i);
        canvas
          ..drawLine(Offset(tafel.left + tafel.width * 0.08, y), Offset(tafel.left + tafel.width * (0.42 + 0.06 * (i % 3)), y), s(0xFFF3E9D2, 2.4, 0.85))
          ..drawLine(Offset(tafel.right - tafel.width * 0.24, y), Offset(tafel.right - tafel.width * 0.08, y), s(0xFFE8B64C, 2.4, 0.9));
      }
    case 'tram':
      // Der Wagen von innen: Fenster, dahinter die Mariahilfer Straße, oben die Riemen.
      canvas.drawRect(Rect.fromLTWH(l, o + h * 0.74, b, h * 0.26), f(0xFF7A4A28));
      const haeuser = [0xFFD9C08A, 0xFFB98A6A, 0xFFCDB9A0, 0xFFA9B59A, 0xFFD6A878];
      for (var i = 0; i < 5; i++) {
        final r = Rect.fromLTWH(l + b * (0.035 + 0.193 * i), o + h * 0.16, b * 0.158, h * 0.5);
        canvas
          ..drawRRect(RRect.fromRectAndRadius(r.inflate(b * 0.008), const Radius.circular(9)), f(0xFFB98A4A))
          ..save()
          ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)))
          ..drawRect(r, f(0xFFA9CBD6));
        for (var k = 0; k < 3; k++) {
          final w = r.width * 0.46, x = r.left + w * k - r.width * 0.1 * (i % 3), y = r.top + r.height * (0.12 + 0.1 * ((i + k) % 3));
          canvas.drawRect(Rect.fromLTWH(x, y, w, r.height), f(haeuser[(i * 2 + k) % 5]));
          for (var n = 0; n < 6; n++) {
            canvas.drawRect(Rect.fromLTWH(x + w * (0.2 + 0.4 * (n % 2)), y + r.height * (0.1 + 0.22 * (n ~/ 2)), w * 0.18, r.height * 0.12), f(0xFF55606A, 0.8));
          }
        }
        canvas.restore();
      }
      canvas.drawLine(Offset(l, o + h * 0.055), Offset(wand.right, o + h * 0.055), s(0xFFE0B45A, 3.4));
      for (var i = 0; i < 11; i++) {
        final x = l + b * (0.05 + 0.09 * i);
        canvas
          ..drawLine(Offset(x, o + h * 0.055), Offset(x, o + h * 0.17), s(0xFF55301A, 3.4))
          ..drawOval(Rect.fromCenter(center: Offset(x, o + h * 0.215), width: h * 0.085, height: h * 0.1), s(0xFFF1E8D3, 3.4));
      }
      final linie = Rect.fromCenter(center: Offset(l + b * 0.5, o + h * 0.86), width: b * 0.09, height: h * 0.16);
      canvas.drawRRect(RRect.fromRectAndRadius(linie, const Radius.circular(4)), f(0xFFF6EDD8));
      _ziffern(canvas, '52', linie, f(0xFF8E2630).color);
    case 'regen':
      // Links die Stiege hinauf, rechts der Torbogen, dazwischen nasse Häuser.
      _haeuser(canvas, wand, f, const [0xFF6E7B83, 0xFF7E7468, 0xFF66747A, 0xFF847A70, 0xFF6B7378], 0.18);
      _stufen(canvas, Rect.fromLTRB(l + b * 0.05, o + h * 0.1, l + b * 0.31, wand.bottom), f, s, 0xFF8C8A86, 0xFF55585A, 13);
      final bogen = Rect.fromLTRB(l + b * 0.72, o + h * 0.2, l + b * 0.97, wand.bottom);
      canvas
        ..drawRect(Rect.fromLTRB(l + b * 0.67, o + h * 0.02, wand.right, wand.bottom), f(0xFF7A6F62))
        ..drawRRect(RRect.fromRectAndCorners(bogen, topLeft: Radius.circular(bogen.width / 2), topRight: Radius.circular(bogen.width / 2)), f(0xFF231E22))
        ..drawRRect(RRect.fromRectAndCorners(bogen, topLeft: Radius.circular(bogen.width / 2), topRight: Radius.circular(bogen.width / 2)), s(0xFFB7AB98, 5));
      final licht = Offset(l + b * 0.5, o + h * 0.42);
      canvas
        ..drawLine(licht, Offset(licht.dx, wand.bottom), s(0xFF24272A, 4))
        ..drawCircle(licht, h * 0.2, f(0xFFFFE2A0, 0.18))
        ..drawCircle(licht, h * 0.05, f(0xFFFFE9B8));
      for (var i = 0; i < 90; i++) {
        final x = l + b * wuerfel.nextDouble(), y = o + h * wuerfel.nextDouble();
        canvas.drawLine(Offset(x, y), Offset(x - h * 0.02, y + h * 0.09), s(0xFFDCEBF2, 1.1, 0.4));
      }
    case 'markt':
      // Stände mit gestreiften Planen, dahinter die Häuser an der Wienzeile.
      _haeuser(canvas, wand, f, const [0xFFE3CE9C, 0xFFD5B48C, 0xFFE6DAC0, 0xFFC9BE93, 0xFFDDB79A], 0.06);
      const planen = [0xFFB8433A, 0xFF3F7A5E, 0xFFD08A2C, 0xFF3E6B8A];
      for (var i = 0; i < 4; i++) {
        final r = Rect.fromLTWH(l + b * (0.03 + 0.245 * i), o + h * 0.44, b * 0.205, h * 0.56);
        canvas
          ..drawRect(Rect.fromLTRB(r.left + r.width * 0.04, r.top, r.right - r.width * 0.04, r.bottom), f(0xFF4A3426))
          ..drawRect(Rect.fromLTRB(r.left, r.bottom - r.height * 0.34, r.right, r.bottom), f(0xFF9C6B45));
        // Obst und Gemüse in drei Kisten je Stand.
        for (var k = 0; k < 3; k++) {
          for (var n = 0; n < 7; n++) {
            canvas.drawCircle(Offset(r.left + r.width * (0.1 + 0.3 * k + 0.035 * n), r.bottom - r.height * (0.38 + 0.035 * (n % 2))), r.width * 0.032, f(const [0xFFD9503A, 0xFFE8B64C, 0xFF7FA04A, 0xFF8E3F5E, 0xFFE2894A][(i * 2 + k) % 5]));
          }
        }
        for (var k = 0; k < 8; k++) {
          final x = r.left - r.width * 0.05 + r.width * 1.1 * k / 8, w = r.width * 1.1 / 8;
          canvas.drawPath(
            Path()
              ..moveTo(x + w * 0.4, r.top - r.height * 0.24)
              ..lineTo(x + w * 1.4 - (k == 7 ? w * 0.4 : 0), r.top - r.height * 0.24)
              ..lineTo(x + w, r.top + r.height * 0.04)
              ..arcToPoint(Offset(x, r.top + r.height * 0.04), radius: Radius.circular(w * 0.6))
              ..close(),
            f(k.isEven ? planen[i] : 0xFFF3E9D2),
          );
        }
      }
    case 'institut':
      // Hohe Fenster, eine Landkarte zum Tasten und die Tafel mit dem Klopfalphabet.
      canvas.drawRect(Rect.fromLTWH(l, o + h * 0.7, b, h * 0.3), f(0xFF6F8577));
      for (final x in const [0.05, 0.22, 0.78]) {
        final r = Rect.fromLTWH(l + b * x, o + h * 0.08, b * 0.11, h * 0.56);
        canvas
          ..drawRRect(RRect.fromRectAndCorners(r.inflate(b * 0.006), topLeft: Radius.circular(r.width / 2), topRight: Radius.circular(r.width / 2)), f(0xFFF1E8D3))
          ..drawRRect(RRect.fromRectAndCorners(r, topLeft: Radius.circular(r.width / 2), topRight: Radius.circular(r.width / 2)), f(0xFFBFD9DE))
          ..drawCircle(Offset(r.left + r.width * 0.3, r.top + r.height * 0.66), r.width * 0.34, f(0xFFC98A3A, 0.85))
          ..drawCircle(Offset(r.right - r.width * 0.2, r.top + r.height * 0.86), r.width * 0.36, f(0xFFA9642C, 0.85))
          ..drawLine(r.topCenter, r.bottomCenter, s(0xFFF1E8D3, 3))
          ..drawLine(r.centerLeft, r.centerRight, s(0xFFF1E8D3, 3));
      }
      final tafel = Rect.fromLTWH(l + b * 0.4, o + h * 0.1, b * 0.32, h * 0.54);
      canvas
        ..drawRect(tafel.inflate(b * 0.009), f(0xFF7A4A28))
        ..drawRect(tafel, f(0xFF26352E));
      // Fünf Reihen zu fünf: Reihe und Platz als Punkte.
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          final m = Offset(tafel.left + tafel.width * (0.14 + 0.18 * c), tafel.top + tafel.height * (0.14 + 0.18 * r));
          canvas.drawCircle(m, h * 0.03, r == 2 && c == 3 || r == 1 && c == 4 || r == 2 && c == 1 ? f(0xFFE8B64C) : f(0xFFF3E9D2, 0.42));
        }
      }
    case 'prater':
      // Das Riesenrad gegen den Abendhimmel, kahle Kastanien, ein zugeklapptes Zelt.
      canvas.drawRect(wand, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF4D4A78).withValues(alpha: sicht), const Color(0xFFE39A62).withValues(alpha: sicht)]).createShader(wand));
      final rad = Offset(l + b * 0.76, o + h * 0.44), rr = h * 0.42;
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12, e = rad + Offset(math.cos(a), math.sin(a)) * rr;
        canvas.drawLine(rad, e, s(0xFF2A2434, 1.1, 0.85));
        if (i.isEven && i % 4 != 2) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: e.translate(0, h * 0.025), width: h * 0.075, height: h * 0.05), const Radius.circular(2)), f(0xFF8E2630));
        }
      }
      canvas
        ..drawCircle(rad, rr, s(0xFF2A2434, 3))
        ..drawCircle(rad, rr * 0.86, s(0xFF2A2434, 1.4))
        ..drawPath(
            Path()
              ..moveTo(rad.dx - h * 0.2, wand.bottom)
              ..lineTo(rad.dx, rad.dy)
              ..lineTo(rad.dx + h * 0.2, wand.bottom),
            s(0xFF2A2434, 4));
      for (final x in const [0.06, 0.2, 0.33]) {
        final fuss = Offset(l + b * x, wand.bottom);
        canvas.drawLine(fuss, fuss.translate(0, -h * 0.5), s(0xFF3A2A26, 7));
        for (var i = 0; i < 9; i++) {
          final a = -math.pi * (0.12 + 0.095 * i);
          canvas.drawLine(fuss.translate(0, -h * (0.36 + 0.016 * i)), fuss.translate(math.cos(a) * h * 0.3, -h * 0.46 + math.sin(a) * h * 0.34), s(0xFF3A2A26, 2));
        }
        for (var i = 0; i < 16; i++) {
          canvas.drawCircle(fuss.translate((wuerfel.nextDouble() - 0.5) * h * 0.6, -h * (0.5 + wuerfel.nextDouble() * 0.36)), h * 0.018, f(i.isEven ? 0xFFD98A34 : 0xFFB5682C));
        }
      }
      // Das Dach vom Ringelspiel.
      final spitze = Offset(l + b * 0.5, o + h * 0.42);
      for (var i = 0; i < 8; i++) {
        final x = spitze.dx + b * 0.3 * (i / 8 - 0.5), x2 = spitze.dx + b * 0.3 * ((i + 1) / 8 - 0.5);
        canvas.drawPath(Path()..addPolygon([spitze, Offset(x, o + h * 0.66), Offset(x2, o + h * 0.66)], true), f(i.isEven ? 0xFFB8433A : 0xFFF3E3C2));
      }
      for (var i = 0; i < 5; i++) {
        final x = spitze.dx + b * 0.29 * (i / 4 - 0.5);
        canvas.drawLine(Offset(x, o + h * 0.66), Offset(x, wand.bottom), s(0xFFE0B45A, 3));
      }
    case 'zoll':
      // Regale mit verschnürten Paketen, ein Schalterfenster und das Schild mit dem Adler, der keiner ist.
      canvas.drawRect(Rect.fromLTWH(l, o + h * 0.66, b, h * 0.34), f(0xFF55614F));
      for (var r = 0; r < 3; r++) {
        final y = o + h * (0.3 + 0.24 * r);
        canvas.drawRect(Rect.fromLTWH(l + b * 0.6, y, b * 0.37, h * 0.022), f(0xFF3A2E22));
        for (var x = l + b * 0.612; x < l + b * 0.93;) {
          final w = b * (0.035 + wuerfel.nextDouble() * 0.035), k = h * (0.1 + wuerfel.nextDouble() * 0.09), p = Rect.fromLTWH(x, y - k, w, k);
          canvas
            ..drawRect(p, f(const [0xFFB48A55, 0xFFC9A56C, 0xFF9C7446, 0xFFA8926B][wuerfel.nextInt(4)]))
            ..drawLine(p.topCenter, p.bottomCenter, s(0xFF5B3A22, 1.4))
            ..drawLine(p.centerLeft, p.centerRight, s(0xFF5B3A22, 1.4));
          x += w * 1.12;
        }
      }
      final schalter = Rect.fromLTWH(l + b * 0.36, o + h * 0.2, b * 0.18, h * 0.46);
      canvas
        ..drawRect(schalter.inflate(b * 0.01), f(0xFF5B3A22))
        ..drawRect(schalter, f(0xFFE9D9A8));
      for (var i = 1; i < 6; i++) {
        canvas.drawLine(Offset(schalter.left + schalter.width * i / 6, schalter.top), Offset(schalter.left + schalter.width * i / 6, schalter.bottom), s(0xFF8A6A3A, 2));
      }
      final schild = Rect.fromLTWH(l + b * 0.07, o + h * 0.16, b * 0.2, h * 0.2);
      canvas
        ..drawRRect(RRect.fromRectAndRadius(schild, const Radius.circular(5)), f(0xFFF6EDD8))
        ..drawRRect(RRect.fromRectAndRadius(schild.deflate(3), const Radius.circular(4)), s(0xFF8E2630, 2));
      _ziffern(canvas, 'ZOLL', schild, f(0xFF8E2630).color);
      // Das Tonbandgerät der Behörde, Spulen verkehrt herum.
      final geraet = Rect.fromLTWH(l + b * 0.08, o + h * 0.52, b * 0.18, h * 0.2);
      canvas.drawRRect(RRect.fromRectAndRadius(geraet, const Radius.circular(6)), f(0xFF33302E));
      for (final x in const [0.28, 0.72]) {
        final m = Offset(geraet.left + geraet.width * x, geraet.center.dy);
        canvas
          ..drawCircle(m, h * 0.075, f(0xFFD9CDB6))
          ..drawCircle(m, h * 0.05, f(0xFF7A4326))
          ..drawCircle(m, h * 0.018, f(0xFFF6EDD8));
      }
    case 'elf':
      // Der Hof: gelbe Mauer, die Stiege, oben der Gang mit den Türen zehn, elf und zwölf.
      canvas.drawRect(wand, f(0xFFDDBE7C));
      final einfahrt = Rect.fromLTRB(l + b * 0.02, o + h * 0.34, l + b * 0.23, wand.bottom);
      canvas
        ..drawRRect(RRect.fromRectAndCorners(einfahrt, topLeft: Radius.circular(einfahrt.width / 2), topRight: Radius.circular(einfahrt.width / 2)), f(0xFF2A2126))
        ..drawRRect(RRect.fromRectAndCorners(einfahrt, topLeft: Radius.circular(einfahrt.width / 2), topRight: Radius.circular(einfahrt.width / 2)), s(0xFFF1E0B4, 5));
      final gang = o + h * 0.44;
      for (final (i, x) in const [0.36, 0.56, 0.9].indexed) {
        final t = Rect.fromLTRB(l + b * (x - 0.035), gang - h * 0.34, l + b * (x + 0.035), gang);
        canvas
          ..drawRect(t.inflate(b * 0.006), f(0xFFF1E0B4))
          ..drawRect(t, f(const [0xFF3F6B55, 0xFF7A4326, 0xFF3F6B55][i]));
        _ziffern(canvas, const ['10', '12', '11'][i], Rect.fromCenter(center: t.topCenter.translate(0, h * 0.07), width: t.width * 0.8, height: h * 0.1), f(0xFFF6EDD8).color);
      }
      for (final x in const [0.33, 0.47, 0.6]) {
        final r = Rect.fromLTWH(l + b * x, o + h * 0.62, b * 0.07, h * 0.24);
        canvas
          ..drawRect(r.inflate(b * 0.005), f(0xFFF1E0B4))
          ..drawRect(r, f(0xFFFFDE92))
          ..drawLine(r.topCenter, r.bottomCenter, s(0xFFF1E0B4, 2.4))
          ..drawLine(r.centerLeft, r.centerRight, s(0xFFF1E0B4, 2.4));
      }
      canvas.drawRect(Rect.fromLTRB(l + b * 0.27, gang, wand.right, gang + h * 0.05), f(0xFF8C6B4A));
      _stufen(canvas, Rect.fromLTRB(l + b * 0.7, gang, l + b * 0.84, wand.bottom), f, s, 0xFFB7A98F, 0xFF7C7060, 9);
      for (var i = 0; i < 40; i++) {
        final x = l + b * (0.275 + 0.0181 * i);
        if (x > l + b * 0.695 && x < l + b * 0.845) continue;
        canvas.drawLine(Offset(x, gang), Offset(x, gang - h * 0.15), s(0xFF2F2A2E, 1.8));
      }
      canvas
        ..drawLine(Offset(l + b * 0.27, gang - h * 0.15), Offset(l + b * 0.695, gang - h * 0.15), s(0xFF2F2A2E, 3))
        ..drawLine(Offset(l + b * 0.845, gang - h * 0.15), Offset(wand.right, gang - h * 0.15), s(0xFF2F2A2E, 3));
      // Blumen, die jemand trotz November nicht hereingeholt hat.
      for (final x in const [0.44, 0.64]) {
        for (var i = 0; i < 6; i++) {
          canvas.drawCircle(Offset(l + b * (x - 0.02 + 0.008 * i), gang - h * (0.16 + 0.015 * (i % 2))), h * 0.018, f(i.isEven ? 0xFFC8463A : 0xFF5E7F3C));
        }
      }
  }
}

/// Eine Häuserzeile mit Fenstern; [luft] ist der Himmel darüber.
void _haeuser(Canvas canvas, Rect wand, Paint Function(int, [double]) f, List<int> farben, double luft) {
  final b = wand.width, h = wand.height, n = farben.length;
  for (var i = 0; i < n; i++) {
    final r = Rect.fromLTRB(wand.left + b * i / n, wand.top + h * (luft + 0.07 * (i * 3 % 4)), wand.left + b * (i + 1) / n + 0.6, wand.bottom);
    canvas
      ..drawRect(r, f(farben[i]))
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, h * 0.03), f(0xFF6B4A3A, 0.7));
    for (var y = 0; y < 3; y++) {
      for (var x = 0; x < 4; x++) {
        canvas.drawRect(Rect.fromLTWH(r.left + r.width * (0.1 + 0.22 * x), r.top + h * (0.1 + 0.2 * y), r.width * 0.11, h * 0.11), f((i * 5 + y * 3 + x) % 7 == 0 ? 0xFFFFE2A0 : 0xFF3E4A55, 0.75));
      }
    }
  }
}

/// Eine Stiege von vorn: Wer hinaufgeht, geht im Bild gerade nach oben.
void _stufen(Canvas canvas, Rect r, Paint Function(int, [double]) f, Paint Function(int, double, [double]) s, int tritt, int setz, int n) {
  for (var i = 0; i < n; i++) {
    final a = r.bottom - r.height * i / n, e = r.bottom - r.height * (i + 1) / n, rein = r.width * 0.05 * i / n;
    canvas
      ..drawRect(Rect.fromLTRB(r.left + rein, e, r.right - rein, a), f(setz))
      ..drawRect(Rect.fromLTRB(r.left + rein, e, r.right - rein, e + (a - e) * 0.42), f(tritt));
  }
  for (final x in [r.left, r.right]) {
    canvas.drawLine(Offset(x, r.bottom - r.height * 0.02), Offset(x, r.top), s(0xFF2F2A2E, 3));
  }
}

/// Ziffern oder ein Wort auf einem Schild. Sie gehören zum Bild, nicht zur Oberfläche.
void _ziffern(Canvas canvas, String text, Rect feld, Color farbe) {
  final p = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: 'AlegreyaSans', fontWeight: FontWeight.w800, fontSize: feld.height * 0.62, height: 1, color: farbe)), textDirection: TextDirection.ltr)..layout();
  p
    ..paint(canvas, feld.center - Offset(p.width / 2, p.height / 2))
    ..dispose();
}

/// Bilder für die Dinge im Raum (`bild=…` in der Kistendatei).
const Map<String, IconData> dingBilder = {
  'kasse': Icons.point_of_sale,
  'stuhl': Icons.chair_alt,
  'sessel': Icons.chair,
  'tisch': Icons.table_restaurant,
  'klavier': Icons.piano,
  'ofen': Icons.fireplace,
  'bett': Icons.bed,
  'koffer': Icons.luggage,
  'telefon': Icons.phone_in_talk,
  'uhr': Icons.schedule,
  'buch': Icons.menu_book,
  'tasse': Icons.coffee,
  'flasche': Icons.wine_bar,
  'korb': Icons.shopping_basket,
  'post': Icons.markunread_mailbox,
  'spiegel': Icons.crop_portrait,
  'mikrofon': Icons.mic,
  'schere': Icons.content_cut,
  'spule': Icons.album,
  'torte': Icons.cake,
  'lampe': Icons.light,
  'blumen': Icons.local_florist,
  'wasser': Icons.water_drop,
  'fenster': Icons.window,
  'truhe': Icons.inventory_2,
  'kleider': Icons.checkroom,
  'besen': Icons.cleaning_services,
  'schluessel': Icons.key,
  'glocke': Icons.room_service,
  'lift': Icons.elevator,
  'werkzeug': Icons.handyman,
  'radio': Icons.radio,
  'kohle': Icons.fireplace,
  'treppe': Icons.stairs,
  'geschenk': Icons.redeem,
  'kuckuck': Icons.cottage,
  'waage': Icons.scale,
  'vogel': Icons.flutter_dash,
  'figur': Icons.accessibility_new,
};
