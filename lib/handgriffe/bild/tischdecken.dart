import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../tischdecken_spiel.dart';
import 'stift.dart';

/// Oben oder links das Haus mit seinen Fenstern, daneben die lange Tafel von oben, der Tellerstapel und die Glocke.
class Deckplan {
  Deckplan(Rect frei, this.g, List<Deckfenster> fenster) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final unten = g.height * 0.765, h = unten - frei.top;
      haus = Rect.fromLTWH(g.width * 0.07, frei.top + 3.6, g.width * 0.86, h * 0.34);
      final mitte = Offset(g.width / 2, (haus.bottom + unten) / 2 + 1.4), hoehe = unten - haus.bottom - 17.5;
      tafel = Rect.fromCenter(center: mitte, width: math.min(g.width * 0.5, 34), height: math.min(hoehe, 44));
      stapel = Offset(g.width * 0.14, tafel.bottom + 4);
      glocke = Offset(g.width * 0.86, tafel.bottom + 4);
      hocker = Offset(g.width * 0.88, tafel.top - 3);
    } else {
      haus = Rect.fromLTWH(g.width * 0.03, g.height * 0.27, g.width * 0.36, g.height * 0.4);
      tafel = Rect.fromCenter(center: Offset(g.width * 0.665, g.height * 0.5), width: math.min(g.width * 0.36, 50), height: math.min(g.height * 0.4, 28));
      stapel = Offset(g.width * 0.47, g.height * 0.86);
      glocke = Offset(g.width * 0.86, g.height * 0.87);
      hocker = Offset(g.width * 0.905, g.height * 0.24);
    }
    final kurz = hoch ? tafel.width : tafel.height, lang = hoch ? tafel.height : tafel.width;
    r = math.min(kurz * 0.145, lang * 0.115);
    platz = [
      for (var i = 0; i < DeckSpiel.stuehle; i++) _platz(i),
      tafel.center,
      hocker,
    ];
    // Die Fenster: je Stockwerk eine Reihe.
    final z = haus.height / 5.2;
    scheibe = [
      for (final f in fenster)
        switch (f.id) {
          'dritter' => Rect.fromCenter(center: Offset(haus.center.dx, haus.top + z * 0.77), width: z * 2.7, height: z * 0.82),
          'zweiter' => Rect.fromCenter(center: Offset(haus.center.dx, haus.top + z * 1.77), width: z * 2.7, height: z * 0.82),
          'links' => Rect.fromCenter(center: Offset(haus.center.dx - z * 1.5, haus.top + z * 2.77), width: z * 1.5, height: z * 0.82),
          'rechts' => Rect.fromCenter(center: Offset(haus.center.dx + z * 1.5, haus.top + z * 2.77), width: z * 1.5, height: z * 0.82),
          'unten' => Rect.fromCenter(center: Offset(haus.center.dx - z * 1.5, haus.top + z * 3.77), width: z * 1.5, height: z * 0.82),
          _ => Rect.fromCenter(center: Offset(haus.center.dx - z * 1.5, haus.top + z * 4.75), width: z * 1.5, height: z * 0.66),
        },
    ];
  }

  final Size g;
  late final bool hoch;
  late final Rect haus, tafel;
  late final Offset stapel, glocke, hocker;

  /// Halbmesser eines Tellers.
  late final double r;
  late final List<Offset> platz;
  late final List<Rect> scheibe;

  /// Drei an jeder langen Seite, einer an jedem Ende.
  Offset _platz(int i) {
    final kopf = i == 6 ? -1 : 1, t = tafel, nah = r * 1.25;
    if (hoch) {
      if (i > 5) return Offset(t.center.dx, kopf < 0 ? t.top + nah : t.bottom - nah);
      return Offset(i.isEven ? t.left + nah : t.right - nah, t.top + t.height * (0.24 + 0.26 * (i ~/ 2)));
    }
    if (i > 5) return Offset(kopf < 0 ? t.left + nah : t.right - nah, t.center.dy);
    return Offset(t.left + t.width * (0.24 + 0.26 * (i ~/ 2)), i.isEven ? t.top + nah : t.bottom - nah);
  }

  /// Von der Mitte weg: Da steht der Stuhl.
  Offset hinaus(int i) => hoch ? (i > 5 ? Offset(0, i == 6 ? -1 : 1) : Offset(i.isEven ? -1 : 1, 0)) : (i > 5 ? Offset(i == 6 ? -1 : 1, 0) : Offset(0, i.isEven ? -1 : 1));
  Offset stuhl(int i) => platz[i] + hinaus(i) * (r * 2.2);

  int? beiPlatz(Offset p) {
    for (final (i, o) in platz.indexed) {
      if ((p - o).distance < r * 1.35 || i < DeckSpiel.stuehle && (p - stuhl(i)).distance < r * 1.1) return i;
    }
    return null;
  }

  int? beiFenster(Offset p) {
    for (final (i, f) in scheibe.indexed) {
      if (f.inflate(0.5).contains(p)) return i;
    }
    return null;
  }

  static double teil(Size g) => 0.4;
}

abstract final class Deckmaler {
  static const _tuch = Color(0xFFF6F1E6), _blau = Color(0xFF5E86B8);

  static void raum(Canvas c, Deckplan p) {
    final g = p.g, s = Stift(c, 1601), alles = Offset.zero & g;
    // Dielen, darauf liegt warmes Licht.
    c.drawRect(alles, Paint()..color = const Color(0xFF5A3A28));
    final breit = p.hoch ? 7.2 : 6.4;
    for (var y = 0.0, n = 0; y < g.height; y += breit, n++) {
      final f = Color.lerp(const Color(0xFF6E4830), const Color(0xFF8A5C3C), s.z.zwischen(0, 1))!;
      c.drawRect(Rect.fromLTWH(0, y, g.width, breit - 0.16), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + breit), [ton(f, 0.06), f, ton(f, -0.1)], const [0, 0.5, 1]));
      for (var i = 0; i < 9; i++) {
        final x = s.z.zwischen(-10, g.width), q = y + s.z.zwischen(0.6, breit - 0.8);
        s.linie(Path()
          ..moveTo(x, q)
          ..quadraticBezierTo(x + 9, q + s.z.zwischen(-0.6, 0.6), x + s.z.zwischen(12, 24), q), const Color(0x1A2A1008), 0.16);
      }
      s.strich(Offset((n * 37 % g.width), y), Offset((n * 37 % g.width), y + breit), const Color(0x552A1008), 0.18);
    }
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.tafel.center, g.longestSide * 0.66, const [Color(0x33FFCF8A), Color(0x22140A06), Color(0xCC120806)], const [0, 0.5, 1]));
    _haus(c, s, p);
    for (var i = 0; i < DeckSpiel.stuehle; i++) {
      _stuhl(c, p, i);
    }
    // Der Klavierhocker steht nur zufällig hier.
    s
      ..koerper(kreisPfad(p.hocker, p.r * 1.12), const Color(0xFF2E2420), h: 0.9, glanz: 0.3)
      ..koerper(kreisPfad(p.hocker, p.r * 0.92), const Color(0xFF7A3E5E), h: 0.2, glanz: 0.3)
      ..kreis(p.hocker, p.r * 0.12, const Color(0xFFC79A3F));
    // Das Tuch mit gestickter Kante und einem Stern in der Mitte.
    final t = eckPfad(p.tafel.center, p.tafel.width, p.tafel.height, 0.8);
    s.koerper(t, _tuch, h: 1.4, glanz: 0.12, tief: 0.1);
    c
      ..save()
      ..clipPath(t);
    for (final x in const [0.333, 0.667]) {
      final a = p.hoch ? Offset(p.tafel.left, p.tafel.top + p.tafel.height * x) : Offset(p.tafel.left + p.tafel.width * x, p.tafel.top);
      final b = p.hoch ? Offset(p.tafel.right, a.dy) : Offset(a.dx, p.tafel.bottom);
      s
        ..strich(a, b, const Color(0x1A8A7A60), 0.5)
        ..strich(a + const Offset(0.3, 0.3), b + const Offset(0.3, 0.3), const Color(0x44FFFFFF), 0.3);
    }
    c.restore();
    s.linie(eckPfad(p.tafel.center, p.tafel.width - 1.4, p.tafel.height - 1.4, 0.5), const Color(0x885E86B8), 0.2);
    final m = p.tafel.center, r = p.r * 1.3;
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4;
      s
        ..strich(m + Offset.fromDirection(w, r * 0.3), m + Offset.fromDirection(w, r * (i.isEven ? 1.1 : 0.8)), const Color(0x885E86B8), 0.24)
        ..kreis(m + Offset.fromDirection(w, r * (i.isEven ? 1.2 : 0.9)), 0.3, const Color(0x885E86B8));
    }
    // Der Tellerstapel wartet auf einem Hocker aus Holz.
    s.koerper(eckPfad(p.stapel + const Offset(0, 0.4), p.r * 2.7, p.r * 2.7, 0.6), const Color(0xFF7A5232), h: 1, glanz: 0.1);
    s.linie(eckPfad(p.stapel + const Offset(0, 0.4), p.r * 2.4, p.r * 2.4, 0.4), const Color(0x44FFE0B0), 0.16);
  }

  static void _stuhl(Canvas c, Deckplan p, int i) {
    final s = Stift(c, 1610), o = p.stuhl(i), w = p.hinaus(i).direction + math.pi / 2, b = p.r * 2.1;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    s
      ..koerper(eckPfad(Offset(0, p.r * 0.2), b, p.r * 2, 0.7), const Color(0xFF9A6A3E), h: 0.8)
      ..koerper(eckPfad(Offset(0, p.r * 0.2), b * 0.78, p.r * 1.5, 0.6), const Color(0xFF4E7A6A), h: 0.1, glanz: 0.2)
      ..koerper(eckPfad(Offset(0, -p.r * 0.86), b * 1.06, p.r * 0.42, 0.4), const Color(0xFFB07E4C), h: 0.5);
    c.restore();
  }

  // --------------------------------------------------------------- Das Haus

  static void _haus(Canvas c, Stift s, Deckplan p) {
    final h = p.haus, z = h.height / 5.2, erde = h.top + z * 4.28;
    // Es ist nur eine Karte, an die Wand gepinnt: Schnee, Himmel und das Haus.
    final karte = h.inflate(1.5).translate(0, -0.5), blatt = eckPfad(karte.center, karte.width, karte.height + 2.6, 0.6);
    s.papier(blatt, const Color(0xFFF3E9D2), h: 0.9);
    final bild = Path()..addRect(Rect.fromLTRB(karte.left + 0.8, karte.top - 0.5, karte.right - 0.8, karte.bottom + 0.5));
    c
      ..save()
      ..clipPath(bild)
      ..drawRect(bild.getBounds(), Paint()..shader = ui.Gradient.linear(karte.topCenter, karte.bottomCenter, const [Color(0xFF14203C), Color(0xFF30486C)]));
    for (var i = 0; i < 60; i++) {
      s.kreis(Offset(s.z.zwischen(karte.left, karte.right), s.z.zwischen(karte.top - 1, erde)), s.z.zwischen(0.1, 0.3), const Color(0xBBFFFFFF));
    }
    c.drawRect(Rect.fromLTRB(karte.left, erde, karte.right, karte.bottom + 2), Paint()..color = const Color(0xFF4A3628));
    // Mauer, Gesims und Dach.
    final m = Rect.fromLTRB(h.center.dx - z * 2.7, h.top + z * 0.22, h.center.dx + z * 2.7, h.bottom);
    s.koerper(Path()..addRect(m), const Color(0xFFC58A5E), h: 0.5, glanz: 0.1, tief: 0.2);
    c.drawRect(Rect.fromLTRB(m.left, erde, m.right, m.bottom), Paint()..color = const Color(0xFF6A6058));
    for (var i = 1; i < 5; i++) {
      final y = h.top + z * (0.25 + i) + (i == 4 ? z * 0.02 : 0);
      s
        ..strich(Offset(m.left - 0.4, y), Offset(m.right + 0.4, y), const Color(0xFFE8C9A0), 0.36)
        ..strich(Offset(m.left, y + 0.3), Offset(m.right, y + 0.3), const Color(0x44301008), 0.2);
    }
    final dach = vieleck([Offset(m.left - 1.4, m.top + 0.3), Offset(m.left + m.width * 0.1, h.top - 1.6), Offset(m.right - m.width * 0.1, h.top - 1.6), Offset(m.right + 1.4, m.top + 0.3)]);
    s.koerper(dach, const Color(0xFF5E4A5A), h: 0.4);
    c.drawPath(vieleck([Offset(m.left - 0.4, m.top - 0.8), Offset(m.left + m.width * 0.1, h.top - 1.9), Offset(m.right - m.width * 0.1, h.top - 1.9), Offset(m.right + 0.4, m.top - 0.8), Offset(m.right - m.width * 0.2, m.top - 0.4), Offset(m.center.dx, m.top - 1.0), Offset(m.left + m.width * 0.24, m.top - 0.3)]), Paint()..color = const Color(0xEEF4F8FC));
    // Verschneite Tannen links und rechts, und eine Lichterkette von Fenster zu Fenster.
    for (final x in [(karte.left + m.left) / 2, (karte.right + m.right) / 2]) {
      s.strich(Offset(x, erde), Offset(x, erde - z * 0.5), const Color(0xFF4A3020), 0.7);
      for (var i = 0; i < 4; i++) {
        final y = erde - z * (0.3 + i * 0.62), b = z * (0.86 - i * 0.18);
        s
          ..koerper(vieleck([Offset(x - b, y), Offset(x + b, y), Offset(x, y - z * 0.95)]), const Color(0xFF2F6250), h: 0.2)
          ..linie(Path()
            ..moveTo(x - b, y)
            ..quadraticBezierTo(x - b * 0.4, y - 0.7, x, y - 0.1)
            ..quadraticBezierTo(x + b * 0.5, y - 0.8, x + b, y), const Color(0xEEF4F8FC), 0.5);
      }
    }
    final kette = Path()..moveTo(m.left + 0.4, h.top + z * 2.2);
    for (var i = 0; i < 5; i++) {
      final x = m.left + 0.4 + (m.width - 0.8) * (i + 1) / 5;
      kette.quadraticBezierTo(x - m.width * 0.1, h.top + z * 2.42, x, h.top + z * 2.2);
    }
    s.linie(kette, const Color(0xFF2A3A30), 0.16);
    for (final q in kette.computeMetrics()) {
      for (var d = 0.6; d < q.length; d += 1.5) {
        final o = q.getTangentForOffset(d)!.position;
        s
          ..hauch(o, 0.8, const Color(0x88FFD98A))
          ..kreis(o, 0.26, const Color(0xFFFFE9A8));
      }
    }
    // Die Haustür, neben Herrn Kubin.
    final tuer = Rect.fromLTWH(h.center.dx + z * 1.15, h.top + z * 3.32, z * 0.7, erde - h.top - z * 3.32);
    s
      ..koerper(eckPfad(tuer.center, tuer.width, tuer.height, 0.3), const Color(0xFF3E6A5A), h: 0.3)
      ..kreis(tuer.centerRight - Offset(tuer.width * 0.2, 0), 0.24, const Color(0xFFE9C46A))
      ..linie(kreisPfad(tuer.center - Offset(0, tuer.height * 0.18), tuer.width * 0.24), const Color(0xFF7ABF5A), 0.4);
    c.drawRect(Rect.fromLTRB(karte.left, erde - 0.5, karte.right, erde + 0.2), Paint()..color = const Color(0xFFF1F5FA));
    c.restore();
    for (final x in [karte.left + 1.4, karte.right - 1.4]) {
      s
        ..kreis(Offset(x + 0.15, karte.top - 0.6), 0.6, const Color(0x66000000))
        ..kreis(Offset(x, karte.top - 0.8), 0.55, const Color(0xFFE9B44C));
    }
  }

  /// Ein Fenster, [auf] zwischen dunkel und hell. Dahinter stehen die Leute.
  static void fenster(Canvas c, Rect r, double auf, List<ui.Image> leute, String ding, double t) {
    final s = Stift(c, 1620), licht = 0.94 + 0.06 * math.sin(t * 1.7 + r.left);
    s.koerper(eckPfad(r.center, r.width + 0.9, r.height + 0.9, 0.2), const Color(0xFFF3E6CF), h: 0.25);
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [Color.lerp(const Color(0xFF1E2A40), const Color(0xFFFFE2A0), auf * licht)!, Color.lerp(const Color(0xFF2A3850), const Color(0xFFE9A94E), auf * licht)!]));
    if (auf > 0.02) {
      final h = r.height, n = leute.length;
      if (ding == 'klavier') {
        final k = Rect.fromLTRB(r.left + r.width * 0.52, r.top + h * 0.34, r.right - r.width * 0.06, r.bottom);
        s
          ..koerper(Path()..addRect(k), const Color(0xFF3A2620), h: 0.3)
          ..koerper(Path()..addRect(Rect.fromLTRB(k.left - h * 0.12, k.top + h * 0.3, k.right, k.top + h * 0.42)), const Color(0xFFF7F2E4), h: 0.1);
        for (var x = k.left; x < k.right; x += h * 0.12) {
          s.strich(Offset(x, k.top + h * 0.3), Offset(x, k.top + h * 0.37), const Color(0xFF201818), h * 0.05);
        }
        s.kreis(Offset(k.right - h * 0.2, k.top - h * 0.04), h * 0.08, const Color(0xFFE9C46A));
      } else if (ding == 'kessel') {
        final m = r.center;
        s
          ..koerper(eckPfad(m + Offset(0, h * 0.1), r.width * 0.42, h * 0.86, h * 0.16), const Color(0xFF8A929C), h: 0.3)
          ..kreis(m + Offset(-r.width * 0.09, -h * 0.02), h * 0.14, const Color(0xFFF7F2E4))
          ..strich(m + Offset(-r.width * 0.09, -h * 0.02), m + Offset(-r.width * 0.09, -h * 0.02) + Offset.fromDirection(-1 + 0.4 * math.sin(t * 3), h * 0.12), const Color(0xFF3A3030), 0.16)
          ..kreis(m + Offset(r.width * 0.1, h * 0.14), h * 0.15, const Color(0xFFFF9A3A))
          ..strich(m + Offset(r.width * 0.21, 0), Offset(r.right, m.dy), const Color(0xFFB87A4A), h * 0.12);
      }
      for (final (i, b) in leute.indexed) {
        final x = ding == 'klavier' ? r.left + r.width * 0.27 : r.left + r.width * (i + 0.5) / n, a = h * 1.16;
        c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(x - a / 2, r.top + h * 0.02 + (1 - auf) * h * 0.5, a, a), Paint()..filterQuality = FilterQuality.medium);
      }
    }
    // Vorhänge, die aufgehen.
    for (final d in const [-1, 1]) {
      final b = r.width * (0.5 - 0.4 * auf), x = d < 0 ? r.left : r.right - b;
      c.drawRect(Rect.fromLTWH(x, r.top, b, r.height), Paint()..color = Color.lerp(const Color(0xFF3A4A66), const Color(0xFFB8604A), auf)!.withValues(alpha: 0.94));
      for (var i = 1; i < 4; i++) {
        s.strich(Offset(x + b * i / 4, r.top), Offset(x + b * i / 4, r.bottom), const Color(0x44100818), 0.16);
      }
    }
    c.restore();
    s
      ..strich(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), const Color(0x99F3E6CF), 0.18)
      ..strich(Offset(r.left - 0.6, r.bottom + 0.5), Offset(r.right + 0.6, r.bottom + 0.5), const Color(0xFFFFFFFF), 0.4);
  }

  // ----------------------------------------------------------- Das Gedeck

  static void teller(Canvas c, Offset o, double r, {double hebt = 0}) {
    final s = Stift(c, 1630), m = o - Offset(0, hebt * 1.4);
    if (hebt > 0) {
      c.drawCircle(o + Offset(0.8 * hebt, 1.4 * hebt), r, Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8)
        ..color = const Color(0x55180C06));
    }
    s
      ..koerper(kreisPfad(m, r), const Color(0xFFFDFBF6), h: hebt > 0 ? 0 : 0.45, glanz: 0.2, tief: 0.12)
      ..linie(kreisPfad(m, r * 0.9), _blau.withValues(alpha: 0.9), r * 0.045)
      ..linie(kreisPfad(m, r * 0.66), const Color(0x338A8070), r * 0.05);
    for (var i = 0; i < 16; i++) {
      s.kreis(m + Offset.fromDirection(i * math.pi / 8, r * 0.79), r * 0.05, _blau.withValues(alpha: 0.75));
    }
    c.drawArc(Rect.fromCircle(center: m, radius: r * 0.56), math.pi * 1.05, math.pi * 0.5, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.07
      ..color = const Color(0x99FFFFFF));
  }

  static void stapel(Canvas c, Deckplan p, int n) {
    for (var i = 0; i < n; i++) {
      teller(c, p.stapel - Offset(0.05 * i, 0.34 * i), p.r * 0.98);
    }
  }

  /// Ein Löffel, der Stiel nach [w].
  static void loeffel(Canvas c, Offset o, double r, double w, {double deckt = 1}) {
    final s = Stift(c, 1640);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(r / 4 * deckt);
    s
      ..metall(
        Path()
          ..moveTo(-0.16, -0.6)
          ..lineTo(-0.34, 3.4)
          ..quadraticBezierTo(0, 4, 0.34, 3.4)
          ..lineTo(0.16, -0.6)
          ..close(),
        const Color(0xFFD6DAE0),
        h: 0.3,
      )
      ..metall(ovalPfad(const Offset(0, -1.9), 1.7, 2.8), const Color(0xFFD6DAE0), h: 0.3)
      ..linie(ovalPfad(const Offset(0, -1.9), 1.1, 2), const Color(0x668A929C), 0.14);
    c.restore();
  }

  /// Eine gefaltete Serviette, noch warm.
  static void serviette(Canvas c, Offset o, double r, double w, {double deckt = 1}) {
    final s = Stift(c, 1650);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(r / 4 * deckt);
    s
      ..koerper(vieleck(const [Offset(-1.9, 1.7), Offset(0, -2.2), Offset(1.9, 1.7)]), const Color(0xFF2F8A78), h: 0.35, glanz: 0.2)
      ..koerper(vieleck(const [Offset(-1.1, 1.7), Offset(0.1, -1.6), Offset(1.9, 1.7)]), const Color(0xFF3FA58F), h: 0.1, glanz: 0.2)
      ..linie(Path()
        ..moveTo(-1.6, 1.3)
        ..lineTo(1.6, 1.3), const Color(0xFFF7E7B0), 0.2);
    c.restore();
  }

  /// Wer hier sitzt: ein kleines Bild auf der Stuhllehne.
  static void gast(Canvas c, Offset o, double r, ui.Image? kopf, double auf) {
    if (auf <= 0.01) return;
    final s = Stift(c, 1660), q = r * auf;
    s
      ..koerper(kreisPfad(o, q), const Color(0xFFE9C46A), h: 0.5)
      ..kreis(o, q * 0.86, const Color(0xFF7A94A6));
    if (kopf != null) {
      final b = Rect.fromCircle(center: o, radius: q * 0.86);
      c
        ..save()
        ..clipPath(Path()..addOval(b))
        ..drawImageRect(kopf, Rect.fromLTWH(0, 0, kopf.width.toDouble(), kopf.height.toDouble()), b, Paint()..filterQuality = FilterQuality.medium)
        ..restore();
      return;
    }
    // Du selbst: ein Hut und eine Lupe.
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(q / 4);
    s
      ..koerper(ovalPfad(const Offset(0, 0.2), 5.6, 1.5), const Color(0xFF4A3A2E), h: 0.2)
      ..koerper(
        Path()
          ..moveTo(-1.7, 0.1)
          ..quadraticBezierTo(-1.6, -2.4, -0.6, -2.3)
          ..quadraticBezierTo(0, -1.8, 0.6, -2.3)
          ..quadraticBezierTo(1.6, -2.4, 1.7, 0.1)
          ..close(),
        const Color(0xFF5E4A3A),
        h: 0.2,
      )
      ..strich(const Offset(-1.7, -0.2), const Offset(1.7, -0.2), const Color(0xFF2A201A), 0.5);
    c.restore();
  }

  static void glocke(Canvas c, Offset o, double r, double schwingt, {bool an = true}) {
    final s = Stift(c, 1670);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(r / 4)
      ..rotate(0.16 * schwingt);
    s
      ..schatten(ovalPfad(const Offset(0, 3), 8, 2.4), h: 0.6)
      ..koerper(eckPfad(const Offset(0, -4), 1, 3, 0.4), const Color(0xFF6A4326), h: 0.2)
      ..metall(
        Path()
          ..moveTo(-0.9, -2.8)
          ..cubicTo(-2.8, -2.4, -2.6, 0.6, -3.9, 2.6)
          ..quadraticBezierTo(0, 4, 3.9, 2.6)
          ..cubicTo(2.6, 0.6, 2.8, -2.4, 0.9, -2.8)
          ..close(),
        const Color(0xFFE0AE3E),
        h: 0.4,
      )
      ..linie(Path()
        ..moveTo(-3.3, 1.6)
        ..quadraticBezierTo(0, 2.8, 3.3, 1.6), const Color(0x88805010), 0.24);
    c.restore();
  }

  /// Zwei Kerzen in der Mitte. Sie brennen erst, wenn alles steht.
  static void kerzen(Canvas c, Deckplan p, double an, double t) {
    for (final d in const [-1.0, 1.0]) {
      final o = p.tafel.center + (p.hoch ? Offset(0, d * p.tafel.height * 0.165) : Offset(d * p.tafel.width * 0.165, 0)), s = Stift(c, 1680), flackert = 1 + 0.08 * math.sin(t * 9 + d);
      if (an > 0.01) s.hauch(o, 9 * an * flackert, Color.fromRGBO(255, 206, 120, 0.42 * an));
      s
        ..metall(kreisPfad(o, 1.7), const Color(0xFFD2A84A), h: 0.4)
        ..koerper(kreisPfad(o, 1.05), const Color(0xFFFBF3DC), h: 0.3)
        ..kreis(o, 0.2, const Color(0xFF3A2A20));
      if (an > 0.01) {
        s
          ..koerper(gedreht(ovalPfad(Offset.zero, 0.9 * an, 1.6 * an * flackert), 0.1 * math.sin(t * 5 + d), o - Offset(0, 0.7 * an)), const Color(0xFFFFB648), h: 0)
          ..kreis(o - Offset(0, 0.4 * an), 0.34 * an, const Color(0xFFFFF6D0));
      }
    }
  }
}
