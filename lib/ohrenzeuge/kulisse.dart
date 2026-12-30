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
  }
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
};
