import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Ein Theater aus Pappe, vorn offen wie ein Puppenhaus: Dachboden, Foyer, Garderobe, Saal, Bühne, und darunter der Keller. Links davor die Straße.
class Mondplan {
  Mondplan(Rect frei, this.g) {
    hoch = frei.height > frei.width * 0.9;
    final weg = <String, Rect>{};
    if (hoch) {
      final oben = frei.top + (g.height - frei.top) * 0.13, unten = g.height * 0.765, r = (unten - oben) / 4, x0 = g.width * 0.29, x1 = g.width - 1.4, m = x0 + (x1 - x0) * 0.53;
      weg['fundus'] = Rect.fromLTRB(x0, oben, x1, oben + r);
      weg['foyer'] = Rect.fromLTRB(x0, oben + r, m, oben + 2 * r);
      weg['garderobe'] = Rect.fromLTRB(m, oben + r, x1, oben + 2 * r);
      weg['saal'] = Rect.fromLTRB(x0, oben + 2 * r, m, oben + 3 * r);
      weg['buehne'] = Rect.fromLTRB(m, oben + 2 * r, x1, oben + 3 * r);
      weg['heizung'] = Rect.fromLTRB(x0, oben + 3 * r, m, unten);
      weg['unten'] = Rect.fromLTRB(m, oben + 3 * r, x1, unten);
      weg['strasse'] = Rect.fromLTRB(1, oben - r * 0.35, x0, oben + 3 * r);
    } else {
      final oben = g.height * 0.2, unten = g.height * 0.97, r = (unten - oben) / 3, x0 = g.width * 0.545, x1 = g.width * 0.925, b = x1 - x0;
      weg['fundus'] = Rect.fromLTRB(x0, oben, x0 + b * 0.56, oben + r);
      weg['garderobe'] = Rect.fromLTRB(x0 + b * 0.56, oben, x1, oben + r);
      weg['foyer'] = Rect.fromLTRB(x0, oben + r, x0 + b * 0.33, oben + 2 * r);
      weg['saal'] = Rect.fromLTRB(x0 + b * 0.33, oben + r, x0 + b * 0.67, oben + 2 * r);
      weg['buehne'] = Rect.fromLTRB(x0 + b * 0.67, oben + r, x1, oben + 2 * r);
      weg['heizung'] = Rect.fromLTRB(x0, oben + 2 * r, x0 + b * 0.6, unten);
      weg['unten'] = Rect.fromLTRB(x0 + b * 0.6, oben + 2 * r, x1, unten);
      weg['strasse'] = Rect.fromLTRB(g.width * 0.415, oben + r * 0.1, x0, oben + 2 * r);
    }
    raum = weg;
    stock = weg['foyer']!.height;
    final d = weg['fundus']!;
    haus = Rect.fromLTRB(weg['foyer']!.left, d.top, weg['buehne']!.right, weg['unten']!.bottom);
    ur = math.min(4.6, stock * 0.27);
    uhr = Offset(haus.center.dx, d.top - ur * 1.32);
    // Zettel, wer es gesehen hat.
    zettel = Size(math.min(12.4, weg['garderobe']!.width * 0.8), stock * 0.25);
  }

  final Size g;
  late final bool hoch;
  late final Map<String, Rect> raum;
  late final Rect haus;
  late final Offset uhr;
  late final double ur, stock;
  late final Size zettel;

  /// So hoch ist die Pappfigur.
  double get puppe => stock * 0.74;

  /// Wo ihre Füße stehen.
  Offset stand(String ort) {
    final r = raum[ort]!;
    final x = switch (ort) { 'foyer' => 0.7, 'saal' => 0.76, 'fundus' => 0.62, 'garderobe' => 0.68, 'buehne' => 0.5, 'unten' => 0.76, 'heizung' => 0.6, _ => 0.36 };
    return Offset(r.left + r.width * x, r.bottom - 1.1);
  }

  /// Bevor es losgeht, liegt sie auf dem Tisch.
  Offset get anfang => hoch ? Offset(raum['strasse']!.center.dx, haus.bottom + 0.4) : Offset(g.width * 0.33, haus.bottom - stock * 0.95);

  Offset hing(String ort) {
    final r = raum[ort]!;
    return ort == 'strasse' ? Offset(r.left + zettel.width / 2 + 0.4, r.bottom - stock * 1.22) : Offset(r.left + zettel.width / 2 + 0.9, r.top + zettel.height / 2 + 0.9);
  }

  String? bei(Offset p) => raum.entries.where((e) => e.value.contains(p)).firstOrNull?.key;

  static double teil(Size g) => 0.42;
}

abstract final class Mondmaler {
  static const pappe = Color(0xFFC79E68), golden = Color(0xFFF2C14E), eins = Color(0xFFFFCF5C), zwei = Color(0xFF7FD6E8);

  // ---------------------------------------------------------- Das Papptheater

  static void haus(Canvas c, Mondplan p) {
    final g = p.g, s = Stift(c, 1501), h = p.haus;
    // Der Tisch, auf dem es steht.
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-4, -4, g.width + 4, g.height + 4)), const Color(0xFF4A3226), h: 0);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(h.center, g.longestSide * 0.7, const [Color(0x00000000), Color(0x99000000)]));
    // Schnipsel vom Ausschneiden.
    for (var i = 0; i < 26; i++) {
      final o = Offset(s.z.zwischen(0, g.width), p.hoch ? s.z.zwischen(h.bottom + 1, g.height) : s.z.zwischen(g.height * 0.2, g.height));
      c.drawPath(gedreht(Path()..addPolygon([const Offset(-0.9, -0.3), Offset(0.7, -0.5 * (i % 3)), const Offset(0.8, 0.4)], true), s.z.zwischen(0, 6), o), Paint()..color = [pappe, golden, const Color(0xFFE9DFC8)][i % 3].withValues(alpha: 0.8));
    }
    if (!p.hoch) {
      // Der Deckel, aus dem der Mond geschnitten ist, und die Schere dazu.
      final m = Offset(g.width * 0.15, g.height * 0.48), deckel = gedreht(eckPfad(Offset.zero, g.width * 0.17, g.height * 0.32, 0.6), -0.09, m), loch = gedreht(sichel(g.height * 0.105), -0.09, m);
      s
        ..koerper(deckel, pappe, h: 0.6, glanz: 0.12, tief: 0.16)
        ..linie(gedreht(eckPfad(Offset.zero, g.width * 0.17 - 1.6, g.height * 0.32 - 1.6, 0.3), -0.09, m), const Color(0x55805A2A), 0.16);
      c.drawPath(loch, Paint()..color = const Color(0xFF2E2018));
      s
        ..linie(loch, const Color(0xFF8A6434), 0.2)
        ..linie(loch.shift(const Offset(0.25, 0.3)), const Color(0x66FFE6B0), 0.14);
      final f = fundstuecke['schere']!, k = g.height * 0.24 / math.max(f.breite, f.hoehe);
      c
        ..save()
        ..translate(g.width * 0.3, g.height * 0.38)
        ..rotate(0.5)
        ..scale(k);
      maleFundstueck(c, 'schere', 7);
      c.restore();
    }
    _strasse(c, s, p);
    // Das Dach mit der Uhr.
    final dach = vieleck([Offset(h.left - 1.6, h.top + 0.4), Offset(h.center.dx - p.ur * 2.6, h.top - p.ur * 0.9), Offset(h.center.dx - p.ur * 1.4, h.top - p.ur * 2.6), Offset(h.center.dx + p.ur * 1.4, h.top - p.ur * 2.6), Offset(h.center.dx + p.ur * 2.6, h.top - p.ur * 0.9), Offset(h.right + 1.6, h.top + 0.4)]);
    s.koerper(dach, const Color(0xFF6E4A5E), h: 1, glanz: 0.2, tief: 0.3);
    c
      ..save()
      ..clipPath(dach);
    for (var y = h.top - p.ur * 2.6; y < h.top; y += 1.1) {
      for (var x = h.left - 2 + (y * 7 % 2); x < h.right + 2; x += 1.7) {
        c.drawArc(Rect.fromCenter(center: Offset(x, y), width: 1.7, height: 1.6), 0, math.pi, false, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.14
          ..color = const Color(0x55301828));
      }
    }
    c.restore();
    s
      ..linie(dach, const Color(0xFFE9C98E), 0.36)
      ..metall(kreisPfad(p.uhr, p.ur), const Color(0xFFC79A3F), h: 0.8)
      ..koerper(kreisPfad(p.uhr, p.ur * 0.86), const Color(0xFFFBF3DF), h: 0, glanz: 0.1, tief: 0.12);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, a = p.uhr + Offset.fromDirection(w, p.ur * 0.77), b = p.uhr + Offset.fromDirection(w, p.ur * (i % 3 == 0 ? 0.6 : 0.68));
      s.strich(a, b, const Color(0xFF3A2A22), i % 3 == 0 ? 0.4 : 0.2);
    }
    // Der Kasten aus Pappe.
    final aussen = Path()..addRect(h.inflate(0.9));
    s.schatten(aussen, h: 1.6, staerke: 0.8);
    c.drawPath(aussen, Paint()..color = pappe);
    for (final e in p.raum.entries) {
      if (e.key == 'strasse') continue;
      c
        ..save()
        ..clipRect(e.value.deflate(0.35));
      _raum(c, Stift(c, 1510 + e.key.hashCode % 7), e.key, e.value.deflate(0.35));
      // Oben und links fällt der Schatten der Pappe hinein.
      final r = e.value;
      c
        ..drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 2.2), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + const Offset(0, 2.2), const [Color(0x88000000), Color(0x00000000)]))
        ..drawRect(Rect.fromLTRB(r.left, r.top, r.left + 1.8, r.bottom), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + const Offset(1.8, 0), const [Color(0x66000000), Color(0x00000000)]))
        ..restore();
    }
    for (final e in p.raum.entries) {
      if (e.key != 'strasse') s.linie(Path()..addRect(e.value.deflate(0.3)), const Color(0xFFE6C592), 0.22, rund: false);
    }
    s.linie(aussen, const Color(0xFF7A5A34), 0.2);
  }

  static void _strasse(Canvas c, Stift s, Mondplan p) {
    final r = p.raum['strasse']!, b = r.bottom, tief = p.haus.bottom;
    final hinten = Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(r.left, r.top, r.right + 1, tief + 0.9), topLeft: const Radius.circular(2.4)));
    s.schatten(hinten, h: 1.2, staerke: 0.7);
    c
      ..save()
      ..clipPath(hinten)
      ..drawRect(hinten.getBounds(), Paint()..shader = ui.Gradient.linear(r.topCenter, Offset(r.center.dx, b), const [Color(0xFF16233F), Color(0xFF2E4668), Color(0xFF6A7F96)], const [0, 0.6, 1]));
    for (var i = 0; i < 16; i++) {
      s.kreis(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, b - 14)), s.z.zwischen(0.08, 0.22), const Color(0xCCFFF3C8));
    }
    // Häuser gegenüber.
    for (var x = r.left - 1, i = 0; x < r.right; x += 5.4, i++) {
      final top = b - (15 + (i * 5 % 7));
      c.drawRect(Rect.fromLTRB(x, top, x + 5, b), Paint()..color = Color.lerp(const Color(0xFF22304A), const Color(0xFF34435E), (i % 3) / 2)!);
      for (var y = top + 2; y < b - 6; y += 3.2) {
        for (final dx in const [1.0, 3.0]) {
          c.drawRect(Rect.fromLTWH(x + dx, y, 1.1, 1.5), Paint()..color = (i + y.toInt() + dx.toInt()) % 3 == 0 ? const Color(0xFFFFD98A) : const Color(0x44101828));
        }
      }
    }
    // Boden: Schnee, darunter Erde.
    c
      ..drawRect(Rect.fromLTRB(r.left, b, r.right + 1, tief + 1), Paint()..color = const Color(0xFF6A4A34))
      ..drawPath(
        Path()
          ..moveTo(r.left, b - 1)
          ..quadraticBezierTo(r.center.dx, b - 2.4, r.right + 1, b - 1.1)
          ..lineTo(r.right + 1, b + 1)
          ..quadraticBezierTo(r.center.dx, b + 1.6, r.left, b + 0.8)
          ..close(),
        Paint()..color = const Color(0xFFF1F5FA),
      );
    for (var i = 0; i < 24; i++) {
      final o = Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(b + 2, tief));
      c.drawOval(Rect.fromCenter(center: o, width: s.z.zwischen(0.5, 1.6), height: s.z.zwischen(0.4, 0.9)), Paint()..color = i.isEven ? const Color(0x55301C10) : const Color(0x44D8B890));
    }
    // Die Laterne.
    final l = Offset(r.left + r.width * 0.15, b - 1.2);
    s
      ..hauch(l - const Offset(0, 15), 6, const Color(0x66FFD98A))
      ..strich(l, l - const Offset(0, 13.4), const Color(0xFF1E2430), 0.6)
      ..koerper(vieleck([l + const Offset(-1.2, -16.4), l + const Offset(1.2, -16.4), l + const Offset(0.8, -13.4), l + const Offset(-0.8, -13.4)]), const Color(0xFFFFE3A0), h: 0.2)
      ..koerper(vieleck([l + const Offset(-1.6, -16.4), l + const Offset(0, -17.8), l + const Offset(1.6, -16.4)]), const Color(0xFF1E2430), h: 0.2);
    // Der Schaukasten am Haus.
    final k = Rect.fromLTWH(r.right - 5.6, b - 11.4, 4.8, 7.4);
    s
      ..koerper(eckPfad(k.center, k.width, k.height, 0.4), const Color(0xFF5A2E44), h: 0.4)
      ..koerper(eckPfad(k.center, k.width - 1, k.height - 1, 0.2), const Color(0xFFFFF0C8), h: 0, glanz: 0.2)
      ..strich(k.bottomCenter, Offset(k.center.dx, b - 1), const Color(0xFF3A2030), 0.5);
    for (var i = 0; i < 4; i++) {
      s.strich(Offset(k.left + 1.1, k.top + 1.7 + i * 1.2), Offset(k.right - (i == 3 ? 2.2 : 1.1), k.top + 1.7 + i * 1.2), const Color(0x995A3A2A), 0.24);
    }
    for (var i = 0; i < 46; i++) {
      s.kreis(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, b)), s.z.zwischen(0.12, 0.34), const Color(0xDDFFFFFF));
    }
    c.restore();
    s.linie(hinten, const Color(0xFFE6C592), 0.24);
  }

  static const _tapete = {
    'fundus': (Color(0xFF6A5546), Color(0xFF8A6E54)),
    'foyer': (Color(0xFFB8604A), Color(0xFF9A4A3E)),
    'garderobe': (Color(0xFF7A9A8E), Color(0xFF4E7068)),
    'saal': (Color(0xFF7A3E5A), Color(0xFF4E2840)),
    'buehne': (Color(0xFF3E5E8A), Color(0xFF2A3E62)),
    'heizung': (Color(0xFF6A6660), Color(0xFF45423E)),
    'unten': (Color(0xFF4A4038), Color(0xFF2E2824)),
  };

  static void _raum(Canvas c, Stift s, String id, Rect r) {
    final (a, b) = _tapete[id]!;
    final boden = r.bottom - 1.5, k = r.height / 16, m = r.center.dx;
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [a, b]))
      ..drawRect(Rect.fromLTRB(r.left, boden, r.right, r.bottom), Paint()..color = const Color(0xFFA9743F));
    s.strich(Offset(r.left, boden), Offset(r.right, boden), const Color(0x66FFE0B0), 0.2);
    for (var x = r.left + 2; x < r.right; x += 3.4) {
      s.strich(Offset(x, boden + 0.2), Offset(x - 0.6, r.bottom), const Color(0x44402010), 0.14);
    }
    Offset o(double x, double y) => Offset(r.left + r.width * x, boden - y * k);
    void lampe(Offset p, double w) {
      s
        ..strich(Offset(p.dx, r.top), p, const Color(0xFF2A2020), 0.2)
        ..hauch(p + Offset(0, 2 * k), w * 2, const Color(0x55FFE0A0))
        ..koerper(vieleck([p + Offset(-w * 0.4, 0), p + Offset(w * 0.4, 0), p + Offset(w, w * 0.7), p + Offset(-w, w * 0.7)]), const Color(0xFFE9B44C), h: 0.2)
        ..kreis(p + Offset(0, w * 0.74), w * 0.3, const Color(0xFFFFF6D8));
    }

    switch (id) {
      case 'fundus':
        // Balken und eine lange Stange voller Kostüme.
        for (final x in const [0.06, 0.94]) {
          s.strich(Offset(r.left + r.width * x, r.bottom), Offset(r.left + r.width * (x < 0.5 ? x + 0.12 : x - 0.12), r.top), const Color(0xFF4A3626), 1.1);
        }
        final y = 11.6, von = o(0.05, y), bis = o(0.52, y);
        s
          ..strich(von, bis, const Color(0xFFB9BCC2), 0.4)
          ..strich(von, o(0.05, 0), const Color(0xFF8A8D93), 0.4)
          ..strich(bis, o(0.52, 0), const Color(0xFF8A8D93), 0.4);
        const f = [Color(0xFF3FA7A0), Color(0xFFE2A63A), Color(0xFF7B5BD6), Color(0xFFD96A4E), Color(0xFF5A8AC8), Color(0xFF9ABF5A), Color(0xFFEDE3CF)];
        for (var i = 0; i < 7; i++) {
          final x = von.dx + (bis.dx - von.dx) * (i + 0.7) / 7.4, lang = (6.4 + (i * 3 % 4)) * k, w = r.width * 0.032 + 0.3;
          s.koerper(
            Path()
              ..moveTo(x - w * 0.5, von.dy + 0.7)
              ..lineTo(x + w * 0.5, von.dy + 0.7)
              ..quadraticBezierTo(x + w * 1.2, von.dy + 1.4, x + w * 1.1, von.dy + lang)
              ..lineTo(x - w * 1.1, von.dy + lang)
              ..quadraticBezierTo(x - w * 1.2, von.dy + 1.4, x - w * 0.5, von.dy + 0.7)
              ..close(),
            f[i],
            h: 0.25,
          );
        }
        // Hutschachteln und oben drauf ein Zylinder.
        final h = o(0.86, 0);
        s
          ..koerper(eckPfad(h - Offset(0, 1.7 * k), 5.4 * k, 3.4 * k, 0.4), const Color(0xFFD98AA8), h: 0.3)
          ..koerper(eckPfad(h - Offset(-0.3, 4.7 * k), 4.4 * k, 2.6 * k, 0.4), const Color(0xFF6AA8B8), h: 0.3)
          ..koerper(ovalPfad(h - Offset(-0.3, 6.2 * k), 4.6 * k, 0.8 * k), const Color(0xFF2A2430), h: 0.2)
          ..koerper(eckPfad(h - Offset(-0.3, 7.8 * k), 2.8 * k, 3.2 * k, 0.3), const Color(0xFF2A2430), h: 0.2);
        lampe(Offset(o(0.66, 0).dx, r.top + 2.2 * k), 1.5 * k);
      case 'foyer':
        // Girlanden und der Tisch mit dem Kuchen.
        for (final (y0, q) in const [(0.6, 3.2), (1.0, 5.0)]) {
          for (var i = 0; i < 9; i++) {
            final u = (i + 0.5) / 9, d = Offset(r.left + r.width * u, r.top + (y0 + q * 4 * u * (1 - u) * 0.5) * k);
            s.koerper(vieleck([d + Offset(-0.8 * k, 0), d + Offset(0.8 * k, 0), d + Offset(0, 1.7 * k)]), const [Color(0xFFFFC94A), Color(0xFF5BC8B8), Color(0xFFF7F0DC)][i % 3], h: 0.15);
          }
        }
        final t = o(0.32, 0), w = r.width * 0.24;
        s.koerper(
          Path()
            ..moveTo(t.dx - w, t.dy - 5.4 * k)
            ..lineTo(t.dx + w, t.dy - 5.4 * k)
            ..lineTo(t.dx + w * 1.08, t.dy)
            ..lineTo(t.dx - w * 1.08, t.dy)
            ..close(),
          const Color(0xFFF5EEE0),
          h: 0.3,
        );
        for (final (y, b, f) in [(6.4, w * 0.7, const Color(0xFFF3D2DC)), (8.2, w * 0.48, const Color(0xFFFDF7EA)), (9.7, w * 0.26, const Color(0xFFF3D2DC))]) {
          s.koerper(eckPfad(Offset(t.dx, t.dy - y * k), b * 2, 1.9 * k, 0.3), f, h: 0.2);
        }
        s.kreis(Offset(t.dx, t.dy - 11 * k), 0.6 * k, const Color(0xFF7A2A5A));
      case 'garderobe':
        // Der Spiegel mit den Glühbirnen, davor Tisch und Hocker.
        final sp = Rect.fromCenter(center: o(0.3, 9.4), width: r.width * 0.42, height: 6.4 * k);
        s
          ..koerper(eckPfad(sp.center, sp.width, sp.height, 0.5), const Color(0xFFE9DFC8), h: 0.3)
          ..koerper(eckPfad(sp.center, sp.width - 2 * k, sp.height - 2 * k, 0.3), const Color(0xFFBFD8E2), h: 0, glanz: 0.4)
          ..strich(sp.center + Offset(-1.6 * k, 1.4 * k), sp.center + Offset(1 * k, -1.6 * k), const Color(0x99FFFFFF), 0.4);
        for (var i = 0; i < 5; i++) {
          final x = sp.left + sp.width * (i + 0.5) / 5;
          s
            ..hauch(Offset(x, sp.top + 0.5 * k), 1.2 * k, const Color(0x88FFE9A8))
            ..kreis(Offset(x, sp.top + 0.5 * k), 0.42 * k, const Color(0xFFFFF6D8));
        }
        s
          ..koerper(eckPfad(o(0.3, 5.2), r.width * 0.5, 0.9 * k, 0.1), const Color(0xFF8A5A34), h: 0.2)
          ..strich(o(0.1, 5), o(0.1, 0), const Color(0xFF6A4326), 0.5 * k)
          ..strich(o(0.5, 5), o(0.5, 0), const Color(0xFF6A4326), 0.5 * k)
          ..koerper(ovalPfad(o(0.3, 3.2), 3.2 * k, 1 * k), const Color(0xFFD96A4E), h: 0.2)
          ..strich(o(0.3, 3), o(0.3, 0), const Color(0xFF3A3030), 0.4 * k);
        // Die Treppe nach unten.
        s.koerper(eckPfad(o(0.9, 4.4), r.width * 0.16, 8.8 * k, 0.1), const Color(0xFF3A5650), h: 0.2);
        s.kreis(o(0.86, 4.2), 0.34 * k, const Color(0xFFE9C46A));
      case 'saal':
        // Ein Leuchter, und Sitze in ansteigenden Reihen.
        final l = Offset(m, r.top + 3.4 * k);
        s
          ..strich(Offset(m, r.top), l, const Color(0xFFC79A3F), 0.24)
          ..hauch(l, 6 * k, const Color(0x55FFE0A0))
          ..linie(Path()
            ..moveTo(l.dx - 3.4 * k, l.dy - 0.6 * k)
            ..quadraticBezierTo(l.dx, l.dy + 2 * k, l.dx + 3.4 * k, l.dy - 0.6 * k), const Color(0xFFE9C46A), 0.4);
        for (final x in const [-3.4, -1.7, 0.0, 1.7, 3.4]) {
          s.kreis(l + Offset(x * k, (x.abs() < 2 ? 0.1 : -1) * k), 0.5 * k, const Color(0xFFFFF6D8));
        }
        for (var i = 0; i < 4; i++) {
          final x = r.left + r.width * (0.04 + 0.145 * i), stufe = (3 - i) * 1.3 * k;
          s
            ..koerper(Path()..addRect(Rect.fromLTRB(x, boden - stufe, x + r.width * 0.15, boden + 0.1)), const Color(0xFF6A4A5E), h: 0)
            ..koerper(eckPfad(Offset(x + r.width * 0.045, boden - stufe - 2.6 * k), r.width * 0.042, 4 * k, 0.5), const Color(0xFFB85A7A), h: 0.2)
            ..koerper(eckPfad(Offset(x + r.width * 0.085, boden - stufe - 1.4 * k), r.width * 0.11, 1.2 * k, 0.4), const Color(0xFFCF7494), h: 0.2);
        }
      case 'buehne':
        // Ein gemalter Himmel, vorn der Vorhang.
        for (final (x, y) in const [(0.36, 10.4), (0.64, 8.4)]) {
          for (final d in const [-1.3, 0.0, 1.3]) {
            s.kreis(o(x, y) + Offset(d * k, d == 0 ? -0.6 * k : 0), 1.3 * k, const Color(0xFFDCE6F0));
          }
          s.strich(o(x, y) + Offset(0, -1.6 * k), Offset(o(x, y).dx, r.top), const Color(0x66FFFFFF), 0.12);
        }
        s
          ..koerper(vieleck([o(0.2, 0), o(0.38, 4.6), o(0.52, 2), o(0.64, 5.4), o(0.84, 0)]), const Color(0xFF5E8A6A), h: 0.2)
          ..koerper(eckPfad(Offset(m, r.top + 1 * k), r.width, 2.4 * k, 0), const Color(0xFF7A3E8A), h: 0.4);
        for (final links in const [true, false]) {
          for (var i = 2; i >= 0; i--) {
            final x = links ? r.left + i * r.width * 0.055 : r.right - i * r.width * 0.055, d = links ? 1 : -1;
            s.koerper(
              Path()
                ..moveTo(x, r.top + 1.6 * k)
                ..lineTo(x + d * r.width * 0.075, r.top + 1.6 * k)
                ..quadraticBezierTo(x + d * r.width * 0.09, r.center.dy, x + d * r.width * 0.05, boden)
                ..lineTo(x, boden)
                ..close(),
              Color.lerp(const Color(0xFF8E4A9E), const Color(0xFF6A3478), i / 2)!,
              h: 0.2,
            );
          }
        }
        for (var x = r.left + 0.8; x < r.right; x += 1.6) {
          s.kreis(Offset(x, r.top + 2.3 * k), 0.34 * k, const Color(0xFFE9C46A));
        }
      case 'heizung':
        // Der Kessel mit seinen Rohren. Er gluckert, das sieht man ihm an.
        final q = o(0.28, 4.6);
        s
          ..strang(Path()
            ..moveTo(q.dx, q.dy - 3 * k)
            ..lineTo(q.dx, r.top + 2 * k)
            ..quadraticBezierTo(q.dx, r.top + 1.2 * k, q.dx + 1.4, r.top + 1.2 * k)
            ..lineTo(r.right + 1, r.top + 1.2 * k), const Color(0xFFB87A4A), 1 * k)
          ..koerper(eckPfad(q, r.width * 0.32, 8.4 * k, 1.4), const Color(0xFF8A8F98), h: 0.4)
          ..kreis(q + Offset(0, -1.8 * k), 1.3 * k, const Color(0xFFF7F2E4))
          ..strich(q + Offset(0, -1.8 * k), q + Offset(0.7 * k, -2.6 * k), const Color(0xFF3A3030), 0.24)
          ..koerper(eckPfad(q + Offset(0, 1.8 * k), 3 * k, 2 * k, 0.3), const Color(0xFF3A2A24), h: 0)
          ..hauch(q + Offset(0, 1.9 * k), 1.6 * k, const Color(0xAAFF9A3A))
          ..strich(o(0.86, 9), o(0.82, 1.6), const Color(0xFFC79E68), 0.44)
          ..koerper(vieleck([o(0.82, 1.8) + Offset(-0.9 * k, 0), o(0.82, 1.8) + Offset(0.9 * k, 0), o(0.82, 0) + Offset(1.4 * k, 0), o(0.82, 0) + Offset(-1.4 * k, 0)]), const Color(0xFFD9B25A), h: 0.2);
      case 'unten':
        // Kisten, eine Leiter und das große Rad der Drehbühne.
        final rad = o(0.44, 6);
        s
          ..koerper(kreisPfad(rad, 3.6 * k), const Color(0xFF8A6238), h: 0.3)
          ..kreis(rad, 2.7 * k, const Color(0xFF3A2F28));
        for (var i = 0; i < 6; i++) {
          s.strich(rad, rad + Offset.fromDirection(i * math.pi / 3 + 0.3, 3 * k), const Color(0xFF8A6238), 0.5 * k);
        }
        s
          ..kreis(rad, 0.9 * k, const Color(0xFFC79A3F))
          ..koerper(eckPfad(o(0.44, 1.4), 4.6 * k, 2.8 * k, 0.1), const Color(0xFFB88A52), h: 0.3)
          ..linie(eckPfad(o(0.44, 1.4), 3.4 * k, 1.6 * k, 0.1), const Color(0x66402010), 0.2);
        for (final x in const [0.08, 0.2]) {
          s.strich(o(x, 0), Offset(o(x, 0).dx, r.top), const Color(0xFFC79E68), 0.4);
        }
        for (var y = 1.4; y < 14; y += 2) {
          s.strich(o(0.08, y), o(0.2, y), const Color(0xFFC79E68), 0.34);
        }
        lampe(Offset(o(0.9, 0).dx, r.top + 1.6 * k), 1.2 * k);
    }
  }

  // --------------------------------------------------------------- Die Uhr

  static void zeiger(Canvas c, Mondplan p, double minute) {
    final s = Stift(c, 1), r = p.ur;
    s
      ..strich(p.uhr, p.uhr + Offset.fromDirection(minute / 720 * 2 * math.pi - math.pi / 2, r * 0.44), const Color(0xFF3A2A22), r * 0.13)
      ..strich(p.uhr, p.uhr + Offset.fromDirection(minute / 60 * 2 * math.pi - math.pi / 2, r * 0.68), const Color(0xFF3A2A22), r * 0.08)
      ..kreis(p.uhr, r * 0.09, const Color(0xFFC79A3F));
  }

  // ----------------------------------------------------------- Die Pappfigur

  /// Eine Sichel um den Ursprung, [r] im Halbmesser, der Bauch nach links.
  static Path sichel(double r) => Path()
    ..moveTo(r * 0.42, -r * 0.94)
    ..arcToPoint(Offset(r * 0.42, r * 0.94), radius: Radius.circular(r * 1.03), clockwise: false, largeArc: true)
    ..arcToPoint(Offset(r * 0.42, -r * 0.94), radius: Radius.circular(r * 1.1), clockwise: true)
    ..close();

  /// Der Mond im alten Frack, die Füße bei [o], [h] hoch. [seite] läuft von 1 (Bauch links) bis minus 1 (Bauch rechts).
  static void puppe(Canvas c, Offset o, double h, double seite, {Color fliege = const Color(0xFF7A3E8A), double hebt = 0, double neigt = 0, double doppelt = 0, double t = 0}) {
    final k = h / 12;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    c.drawOval(Rect.fromCenter(center: Offset(0.4 + hebt, 0.1 + hebt * 1.4), width: 6 - hebt, height: 1.3), Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.4)
      ..color = Color.fromRGBO(20, 10, 6, 0.5 - 0.2 * hebt));
    c
      ..translate(0, -hebt * 1.2)
      ..rotate(neigt);
    if (doppelt > 0.01) {
      // Dahinter steht noch eine Kante heraus. Je länger man hinsieht, desto weiter.
      c
        ..save()
        ..translate(0.34 * doppelt, 0.1)
        ..rotate(0.05 * doppelt * (1 + math.sin(t * 5)));
      _blatt(c, k: seite, fliege: const Color(0xFF2F8A9A), hinten: true);
      c.restore();
    }
    _blatt(c, k: seite, fliege: fliege);
    c.restore();
  }

  static void _blatt(Canvas c, {required double k, required Color fliege, bool hinten = false}) {
    final s = Stift(c, 1540);
    // Der Fuß aus einem Korken.
    s.koerper(eckPfad(const Offset(0, -0.4), 3.4, 1, 0.3), const Color(0xFFB88A5A), h: 0.2);
    c
      ..save()
      ..scale(k.abs() < 0.06 ? 0.06 * (k < 0 ? -1 : 1) : k, 1);
    // Beine, Frack, Hemd.
    final frack = Path()
      ..moveTo(-1.5, -5.6)
      ..quadraticBezierTo(-2.5, -5.2, -2.6, -3.6)
      ..lineTo(-2.2, -1.4)
      ..lineTo(-0.9, -2.2)
      ..lineTo(0.9, -2.2)
      ..lineTo(2.2, -1.4)
      ..lineTo(2.6, -3.6)
      ..quadraticBezierTo(2.5, -5.2, 1.5, -5.6)
      ..close();
    for (final x in const [-0.8, 0.8]) {
      s.koerper(eckPfad(Offset(x, -1.6), 1.1, 2.4, 0.2), const Color(0xFF3A3644), h: 0);
    }
    s
      ..koerper(frack, const Color(0xFF2E2A3A), h: 0.3)
      ..koerper(vieleck(const [Offset(-0.8, -5.6), Offset(0.8, -5.6), Offset(0, -3)]), const Color(0xFFF7F2E8), h: 0)
      ..kreis(const Offset(0, -2.8), 0.16, golden)
      ..koerper(vieleck(const [Offset(-0.9, -5.7), Offset(0, -5.25), Offset(0.9, -5.7), Offset(0.9, -4.8), Offset(0, -5.2), Offset(-0.9, -4.8)]), fliege, h: 0.1);
    // Die Maske: eine große Sichel mit einem geschlossenen Auge.
    c.translate(0.2, -8.9);
    final m = sichel(3.3);
    s.koerper(m, hinten ? const Color(0xFFD8B06A) : golden, h: 0.4, glanz: 0.4, tief: 0.3);
    if (!hinten) {
      s
        ..linie(m, const Color(0xFF8A5A1E), 0.16)
        ..linie(Path()
          ..moveTo(-2.7, -0.7)
          ..quadraticBezierTo(-2.0, 0.1, -1.2, -0.5), const Color(0xFF5A3A1A), 0.3);
      for (final (x, y) in const [(-2.5, -0.1), (-1.95, 0.15), (-1.4, -0.05)]) {
        s.strich(Offset(x, y - 0.3), Offset(x - 0.1, y + 0.4), const Color(0xFF5A3A1A), 0.18);
      }
      s.hauch(const Offset(-1.8, 1.1), 0.8, const Color(0x66E8864A));
    }
    c.restore();
  }

  // ----------------------------------------------------- Zettel und Fußspuren

  /// Ein kleiner Zettel an der Wand: wer es war, die Sichel, die Zeit.
  static void zettel(Canvas c, Offset m, Size g, ui.Image? kopf, bool links, String zeit, {double auf = 1, Color? rand}) {
    if (auf <= 0.01) return;
    final s = Stift(c, 1560), h = g.height, r = h * 0.44;
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(auf)
      ..rotate(-0.03);
    final p = eckPfad(Offset.zero, g.width, h, 0.5);
    s.koerper(p, const Color(0xFFFDF6E3), h: 0.5, glanz: 0.1, tief: 0.08);
    if (rand != null) s.linie(p, rand, 0.4);
    final o = Offset(-g.width / 2 + r + 0.3, 0);
    if (kopf != null) {
      final q = Rect.fromCircle(center: o, radius: r);
      c
        ..drawCircle(o, r, Paint()..color = const Color(0xFF8AA0AE))
        ..save()
        ..clipPath(Path()..addOval(q))
        ..drawImageRect(kopf, Rect.fromLTWH(0, 0, kopf.width.toDouble(), kopf.height.toDouble()), q, Paint()..filterQuality = FilterQuality.medium)
        ..restore();
    }
    final x = o.dx + r + h * 0.34;
    c
      ..save()
      ..translate(x, 0);
    if (!links) c.scale(-1, 1);
    c
      ..drawPath(sichel(h * 0.3), Paint()..color = const Color(0xFFD9982A))
      ..restore();
    maleText(c, zeit, Offset((x + h * 0.3 + g.width / 2) / 2, 0), h * 0.42, const Color(0xFF3A2A22), dick: FontWeight.w700);
    c.restore();
  }

  /// Fußspuren von [a] nach [b], bis [u] schon gelaufen.
  static void spur(Canvas c, Offset a, Offset b, double u, Color f, {double deckt = 1}) {
    if (u <= 0 || deckt <= 0.01) return;
    final m = Offset.lerp(a, b, 0.5)! + Offset((b.dy - a.dy) * 0.16, -(b.dx - a.dx).abs() * 0.16 - 1.2), weg = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
    for (final z in weg.computeMetrics()) {
      final n = (z.length / 1.9).floor();
      for (var i = 0; i <= n * u; i++) {
        final q = z.getTangentForOffset(i * 1.9)!, quer = Offset(-q.vector.dy, q.vector.dx) * (i.isEven ? 0.5 : -0.5), w = math.atan2(q.vector.dy, q.vector.dx);
        c
          ..drawPath(gedreht(ovalPfad(Offset.zero, 1.35, 0.72), w, q.position + quer + const Offset(0.12, 0.2)), Paint()..color = Color.fromRGBO(20, 10, 6, 0.55 * deckt))
          ..drawPath(gedreht(ovalPfad(Offset.zero, 1.25, 0.64), w, q.position + quer), Paint()..color = f.withValues(alpha: deckt));
      }
    }
  }
}
