import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../chemie_spiel.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'stift.dart';

/// Wo auf dem Tisch in der Bibliothek alles steht. Gerechnet in Einheiten von [m], der Nullpunkt ist [ecke].
class Laborplan {
  Laborplan(Rect frei, this.g) : hoch = frei.height > frei.width {
    final s = hoch ? const Size(50, 77) : const Size(100, 55), unten = hoch ? frei.bottom : g.height - 4;
    m = math.min(frei.width / s.width, (unten - frei.top) / s.height);
    ecke = Offset(frei.center.dx - s.width * m / 2, frei.top + math.max(0, (unten - frei.top - s.height * m) * (hoch ? 0.35 : 0)));
  }

  final Size g;
  final bool hoch;
  late final double m;
  late final Offset ecke;

  Rect get alles => Rect.fromLTWH(-ecke.dx / m, -ecke.dy / m, g.width / m, g.height / m);
  Offset hin(Offset p) => (p - ecke) / m;
  Offset weg(Offset p) => ecke + p * m;

  /// Die Tischkante hinten und die Linie, auf der alles steht.
  double get kante => hoch ? 40 : 30;
  double get boden => hoch ? 66 : 47;
  Rect get kasten => hoch ? const Rect.fromLTRB(5, 20, 45, 42) : const Rect.fromLTRB(36, 14, 78, 33);

  /// Wo ein Ding ruht: der Punkt, an dem man es hält.
  Offset ruhe(Labording d) => switch (d) {
    Labording.tee => Offset(hoch ? 9 : 24, boden - 5.5),
    Labording.glas => Offset(hoch ? 24 : 48, boden - 11),
    Labording.flasche => hoch ? const Offset(36.5, 33) : const Offset(69, 25),
    Labording.papier => Offset(hoch ? 24 : 8, hoch ? 74 : boden - 2),
  };

  /// Oben am Reagenzglas, die Spitze der Flamme.
  Offset get rand => ruhe(Labording.glas) - const Offset(0, 8);
  Offset get flamme => Offset(hoch ? 41 : 87, boden - 19);

  /// Wohin ein Ding gehört, wenn es dran ist (und wo die Hand beim Antippen von selbst hinfährt).
  Offset ziel(Probe p) => switch (p) {
    Probe.tee => rand + const Offset(-7.4, -6),
    Probe.flamme => flamme + const Offset(0, -12.6),
    Probe.tropfen => rand + const Offset(5.4, -8.6),
    Probe.zaehlen => ruhe(Labording.glas),
    Probe.papier => rand + const Offset(0, 1.5),
  };

  /// Wie nah das Glas, gehalten bei [p], an der Flamme ist: null bis eins. Der Boden des Glases liegt neun tiefer.
  double nah(Offset p) {
    final d = p + const Offset(0, 9) - flamme;
    if (d.dy > 0.4 && d.dx.abs() < 4) return 1;
    return (1 - (Offset(d.dx * 1.3, math.max(0, -d.dy)).distance) / 11).clamp(0, 0.84);
  }

  /// Ob [p] mit dem Ding für [was] über der Öffnung ist.
  bool ueber(Probe was, Offset p) => switch (was) {
    Probe.papier => (p.dx - rand.dx).abs() < 4 && p.dy > rand.dy - 1.5 && p.dy < rand.dy + 9,
    _ => (p - ziel(was)).distance < 6.5 || (p.dx - ziel(was).dx).abs() < 6 && p.dy < rand.dy - 1 && p.dy > rand.dy - 20,
  };
}

/// Was sich gerade bewegt, von der Ansicht gefüllt.
class Laborlage {
  double t = 0, schlag = 9, tropfenUm = 9, brodelt = 9, ende = 0;
  bool ruhig = false;
  final ort = <Labording, Offset>{}, neigung = <Labording, double>{}, wackelt = <Labording, double>{};
  Labording? hand;
}

/// Der Tisch mit Doktor Marshs Chemiekasten.
abstract final class Labor {
  static const kalt = Color(0xFF4F2413), warm = Color(0xFF8E4420), blau = Color(0xFF6E92C4);

  static void hinten(Canvas c, Laborplan p) {
    final s = Stift(c, 101), z = s.z, a = p.alles;
    // Die Bibliothek: Regale mit Buchrücken im Dunkeln.
    c.drawRect(a, Paint()..color = const Color(0xFF1B1512));
    for (var y = p.kante - 1.0; y > a.top - 14; y -= 14.5) {
      var x = a.left - 1;
      while (x < a.right) {
        final b = z.zwischen(1.6, 3.6), h = z.zwischen(8.6, 12), f = const [Color(0xFF4A2A22), Color(0xFF2F3D34), Color(0xFF3A3326), Color(0xFF2B3344), Color(0xFF50391F)][z.zwischen(0, 4.99).floor()];
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y - h, b, h), const Radius.circular(0.3))), f, h: 0, glanz: 0.12, tief: 0.4, kante: 0.08);
        for (final k in const [0.16, 0.78]) {
          s.strich(Offset(x + 0.3, y - h * k), Offset(x + b - 0.3, y - h * k), const Color(0x66C9A052), 0.18);
        }
        x += b + (z.naechste() > 0.9 ? 2.4 : 0.1);
      }
      maleHolz(s, Path()..addRect(Rect.fromLTRB(a.left - 1, y, a.right + 1, y + 1.6)), const Color(0xFF3C2718), h: 0.4);
    }
    c.drawRect(Rect.fromLTRB(a.left, a.top, a.right, p.kante), Paint()..color = const Color(0x55060404));
    // Der Tisch, vorn heller als hinten.
    final tisch = Rect.fromLTRB(a.left - 1, p.kante, a.right + 1, a.bottom + 1);
    maleHolz(s, Path()..addRect(tisch), const Color(0xFF6B4226), h: 0);
    c.drawRect(tisch, Paint()..shader = ui.Gradient.linear(tisch.topCenter, tisch.bottomCenter, const [Color(0x88000000), Color(0x00000000), Color(0x55000000)], const [0, 0.45, 1]));
    s.strich(tisch.topLeft, tisch.topRight, const Color(0x55FFD9A0), 0.25);
    _kasten(c, s, p);
    _staender(s, p);
    _leuchter(s, p);
    // Die Schale mit den Streifen.
    final o = p.ruhe(Labording.papier) + const Offset(0, 1.4);
    s
      ..schatten(ovalPfad(o, 19, 6), h: 0.8)
      ..koerper(ovalPfad(o, 19, 6), const Color(0xFFE9E4D8), h: 0, glanz: 0.2, tief: 0.2, kante: 0.2)
      ..koerper(ovalPfad(o + const Offset(0, 0.2), 14.6, 4), const Color(0xFFD5CFC1), h: 0, glanz: -0.1, tief: -0.1);
  }

  /// Der offene Kasten: hinten der Deckel mit losem Futter, davor zwei Reihen Fläschchen.
  static void _kasten(Canvas c, Stift s, Laborplan p) {
    final k = p.kasten, z = s.z, deckel = Rect.fromLTRB(k.left + 0.6, k.top - 16.5, k.right - 0.6, k.top + 0.6);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(deckel, const Radius.circular(1))), const Color(0xFF4A2C1A), h: 1.2, glanz: 0.2, tief: 0.35, kante: 0.25);
    final futter = deckel.deflate(1.7);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(futter, const Radius.circular(0.6))), const Color(0xFF3F5A4C), h: 0, glanz: 0.1, tief: 0.25);
    // Eine Ecke vom Futter hängt herunter. Darunter ist blankes Holz.
    final e = futter.topRight;
    s
      ..koerper(vieleck([e, e + const Offset(-13, 0), e + const Offset(0, 8.6)]), const Color(0xFF7A5434), h: 0, glanz: 0.05)
      ..koerper(vieleck([e + const Offset(-13, 0), e + const Offset(0, 8.6), e + const Offset(-10.4, 7.4)]), const Color(0xFF567464), h: 0.5, glanz: 0.18);
    final schild = eckPfad(futter.center + const Offset(-6, -0.6), 13, 6, 0.3);
    s.papier(schild, const Color(0xFFE2D4B0), h: 0.2, fasern: 20);
    s.schrift(Rect.fromCenter(center: futter.center + const Offset(-6, -0.4), width: 10, height: 3.6), 3, const Color(0x99402C18), breite: 0.2);
    // Der Kasten selbst, die Vorderwand niedriger als die Flaschen.
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(0.8))), const Color(0xFF2A1A10), h: 1.4, glanz: 0, tief: 0.2);
    const farben = [Color(0xFF4E6E86), Color(0xFFB9A25C), Color(0xFF6B8A62), Color(0xFFB8B4A8), Color(0xFF8A5A74), Color(0xFFC07A3C)];
    for (var r = 0; r < 2; r++) {
      final y = k.top + 8.6 + r * 7.6, n = (k.width / 6.2).floor();
      for (var i = 0; i < n; i++) {
        final x = k.left + k.width * (i + 0.5) / n;
        // Eine Lücke bleibt für die braune Flasche.
        if ((Offset(x, y - 3) - p.ruhe(Labording.flasche)).dx.abs() < 3 && r == 1) continue;
        _flaeschchen(s, Offset(x, y), z.zwischen(3.6, 4.6), z.zwischen(6, 7.4), farben[(i * 5 + r * 2) % farben.length]);
      }
      s.koerper(Path()..addRect(Rect.fromLTRB(k.left + 0.8, y - 0.2, k.right - 0.8, y + 0.9)), const Color(0xFF5B3A22), h: 0.3);
    }
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(k.left - 0.3, k.bottom - 5.6, k.right + 0.3, k.bottom + 0.4), const Radius.circular(0.7))), const Color(0xFF55331E), h: 0.9, glanz: 0.22, tief: 0.35, kante: 0.25);
    s
      ..metall(eckPfad(Offset(k.center.dx, k.bottom - 3.6), 4, 2.8, 0.5), const Color(0xFFC9A052), h: 0.3)
      ..kreis(Offset(k.center.dx, k.bottom - 3.3), 0.45, const Color(0xFF2A1A10));
    for (final x in [k.left + 1.4, k.right - 1.4]) {
      s.metall(eckPfad(Offset(x, k.bottom - 2.6), 2.4, 5, 0.4), const Color(0xFFB98F45), h: 0.2);
    }
  }

  static void _flaeschchen(Stift s, Offset unten, double b, double h, Color f) {
    s
      ..koerper(eckPfad(unten - Offset(0, h * 0.4), b, h * 0.78, b * 0.18), f, h: 0.2, glanz: 0.35, tief: 0.4, kante: 0.1)
      ..koerper(eckPfad(unten - Offset(0, h * 0.86), b * 0.46, h * 0.2, 0.2), ton(f, 0.15), h: 0, glanz: 0.3)
      ..koerper(eckPfad(unten - Offset(0, h * 1.0), b * 0.58, h * 0.14, 0.2), const Color(0xFFB58A5A), h: 0)
      ..koerper(eckPfad(unten - Offset(0, h * 0.38), b * 0.82, h * 0.34, 0.1), const Color(0xFFE6DABB), h: 0, tief: 0.1)
      ..strich(unten + Offset(-b * 0.26, -h * 0.4), unten + Offset(b * 0.24, -h * 0.4), const Color(0x88402C18), 0.18);
  }

  static void _staender(Stift s, Laborplan p) {
    final o = Offset(p.ruhe(Labording.glas).dx, p.boden);
    s
      ..schatten(ovalPfad(o + const Offset(0, 0.4), 16, 3.4), h: 0.6)
      ..koerper(eckPfad(o - const Offset(0, 0.3), 15, 2.6, 0.7), const Color(0xFF9A6E42), h: 0.4, glanz: 0.25);
    for (final x in const [-6.2, 6.2]) {
      s.koerper(eckPfad(o + Offset(x, -6), 1.5, 10, 0.4), const Color(0xFF8A5F38), h: 0.3);
    }
  }

  /// Die Leiste, die vor dem Glas sitzt.
  static void _leiste(Stift s, Laborplan p) => s.koerper(eckPfad(Offset(p.ruhe(Labording.glas).dx, p.boden - 9.6), 15, 1.9, 0.5), const Color(0xFFA87A4B), h: 0.4, glanz: 0.3);

  static void _leuchter(Stift s, Laborplan p) {
    final o = Offset(p.flamme.dx, p.boden);
    s
      ..schatten(ovalPfad(o, 13, 3.6), h: 0.7)
      ..metall(ovalPfad(o, 13, 3.6), const Color(0xFFB98F45), h: 0)
      ..metall(ovalPfad(o - const Offset(0, 0.5), 9, 2.2), const Color(0xFFC9A052), h: 0)
      ..metall(eckPfad(o - const Offset(0, 2.4), 5.4, 3.4, 0.6), const Color(0xFFC9A052), h: 0.3)
      ..koerper(eckPfad(o - const Offset(0, 8.2), 3.9, 9.4, 0.7), const Color(0xFFF0E6CC), h: 0, glanz: 0.3, tief: 0.24)
      ..koerper(Path()..moveTo(o.dx + 0.6, o.dy - 12.8)..quadraticBezierTo(o.dx + 2.6, o.dy - 12.4, o.dx + 2.2, o.dy - 8.6)..quadraticBezierTo(o.dx + 1.6, o.dy - 7.4, o.dx + 1.3, o.dy - 9.4)..close(), const Color(0xFFF7EFDB), h: 0, kante: 0.08);
  }

  static void vorn(Canvas c, Laborplan p, ChemieSpiel spiel, Laborlage l) {
    final s = Stift(c, 103), t = l.t;
    Offset bei(Labording d) => (l.ort[d] ?? p.ruhe(d)) + Offset(math.sin(t * 40) * 0.6 * (l.wackelt[d] ?? 0), 0);
    _flamme(c, s, p, l, l.hand == Labording.glas ? p.nah(bei(Labording.glas)) : 0);
    // Erst was hinten steht, dann das Glas, dann was die Hand hält.
    void flasche() => _braune(c, s, bei(Labording.flasche), l.neigung[Labording.flasche] ?? 0, spiel);
    void tee() => _glaeschen(c, s, bei(Labording.tee), l.neigung[Labording.tee] ?? 0, 1 - spiel.tee);
    void papier() => _streifen(c, s, p, bei(Labording.papier), spiel, l);
    if (l.hand != Labording.flasche) flasche();
    if (l.hand != Labording.tee) tee();
    final imGlas = l.hand == Labording.papier && p.ueber(Probe.papier, bei(Labording.papier));
    if (imGlas) papier();
    _roehrchen(c, s, bei(Labording.glas), spiel, l, gehalten: (bei(Labording.glas) - p.ruhe(Labording.glas)).distance > 0.6, links: bei(Labording.glas).dx > (p.hoch ? 25 : 62));
    _leiste(s, p);
    if (!imGlas && !spiel.geschafft) papier();
    // Der Strahl und der Tropfen.
    final rand = p.rand;
    if (l.hand == Labording.tee && (l.neigung[Labording.tee] ?? 0) > 0.8 && spiel.jetzt?.was == Probe.tee) {
      final von = bei(Labording.tee) + const Offset(6.4, 1.2);
      s.linie(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(rand.dx, von.dy + 0.6, rand.dx, rand.dy + 15 - 11 * spiel.tee), const Color(0xFF7A3A1C), 0.9);
    }
    if (l.hand == Labording.tee) tee();
    if (l.hand == Labording.flasche) flasche();
    if (l.tropfenUm < 0.4) {
      final k = l.tropfenUm / 0.4, o = Offset(rand.dx, rand.dy - 5 + 14 * k * k);
      s.koerper(Path()..moveTo(o.dx, o.dy - 1.1)..quadraticBezierTo(o.dx + 1, o.dy + 0.4, o.dx, o.dy + 0.8)..quadraticBezierTo(o.dx - 1, o.dy + 0.4, o.dx, o.dy - 1.1)..close(), const Color(0xFFB0702A), h: 0, kante: 0.05);
    }
    if (spiel.jetzt?.was == Probe.zaehlen && spiel.gezaehlt > 0) _zahl(c, s, p, spiel, l);
    if (spiel.geschafft) _ergebnis(c, s, p, spiel, l);
  }

  static void _flamme(Canvas c, Stift s, Laborplan p, Laborlage l, double nah) {
    final o = p.flamme + const Offset(0, 5.6), t = l.ruhig ? 0.0 : l.t, w = math.sin(t * 7.3) * 0.35 + math.sin(t * 11.9) * 0.2 + 1.1 * math.pow(math.max(0, math.sin(t * 0.5)), 12), h = 5.6 + 0.35 * math.sin(t * 9.1) - 1.2 * nah;
    s.strich(o + const Offset(0, 0.4), o - const Offset(0, 0.9), const Color(0xFF2A1A10), 0.35);
    s.hauch(o - Offset(0, h * 0.5), 9, const Color(0x66FFB347));
    for (final (b, k, f) in const [(1.7, 1.0, Color(0xFFFF9A2E)), (1.15, 0.78, Color(0xFFFFC95C)), (0.6, 0.5, Color(0xFFFFF3C4))]) {
      final e = o + Offset(w * k, -h * k), g = 1 + 0.9 * nah;
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..cubicTo(o.dx - b * 1.5 * g, o.dy - h * k * 0.25, o.dx - b * 0.7 * g, o.dy - h * k * 0.7, e.dx, e.dy)
          ..cubicTo(o.dx + b * 0.7 * g, o.dy - h * k * 0.7, o.dx + b * 1.5 * g, o.dy - h * k * 0.25, o.dx, o.dy)
          ..close(),
        Paint()..color = f,
      );
    }
  }

  static void _glaeschen(Canvas c, Stift s, Offset o, double neigung, double voll) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(1.15 * neigung);
    final r = const Rect.fromLTRB(-4.2, -5.4, 4.2, 5.4), innen = r.deflate(0.7);
    if (voll > 0.02) {
      final y = innen.bottom - innen.height * 0.7 * voll, k = math.tan(1.15 * neigung).clamp(0.0, 1.6) * innen.width / 2 * voll;
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(innen, const Radius.circular(0.9)))
        ..drawPath(vieleck([Offset(innen.left, y + k), Offset(innen.right, y - k), innen.bottomRight, innen.bottomLeft]), Paint()..shader = ui.Gradient.linear(innen.topCenter, innen.bottomCenter, [ton(kalt, 0.3), ton(kalt, -0.05)]))
        ..restore();
    }
    s
      ..glas(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.2))), const Color(0xFFDCEBEA), h: neigung > 0 ? 1.2 : 0.4, dichte: 0.08)
      ..glas(eckPfad(Offset(0, r.top), 9.2, 1.1, 0.5), const Color(0xFFE6F1F0), h: 0.2);
    c.restore();
  }

  static void _roehrchen(Canvas c, Stift s, Offset o, ChemieSpiel spiel, Laborlage l, {required bool gehalten, bool links = false}) {
    final t = l.t, r = Rect.fromLTRB(o.dx - 2.6, o.dy - 8, o.dx + 2.6, o.dy + 9), form = RRect.fromRectAndCorners(r, bottomLeft: const Radius.circular(2.6), bottomRight: const Radius.circular(2.6));
    s.glas(Path()..addRRect(form), const Color(0xFFDCEBEA), h: gehalten ? 1.3 : 0.3, dichte: 0.12);
    if (spiel.tee > 0) {
      final y = r.bottom - 0.6 - 10.6 * spiel.tee, w = (spiel.waerme / ChemieSpiel.warm).clamp(0.0, 1.0), kocht = (spiel.waerme - 0.85).clamp(0.0, 0.25) * 4 + math.exp(-l.brodelt * 3), hell = spiel.gezaehlt / spiel.bis;
      final f = misch(misch(kalt, warm, w), const Color(0xFFB4702E), 0.35 * hell);
      c
        ..save()
        ..clipRRect(form.deflate(0.55))
        ..drawRect(Rect.fromLTRB(r.left, y, r.right, r.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, r.bottom), [ton(f, 0.18), f, ton(f, -0.3)], const [0, 0.3, 1]));
      // Der Oberflächenrand, Bläschen, und nach dem Tropfen eine Schliere, die beim Zählen verschwindet.
      c.drawOval(Rect.fromCenter(center: Offset(o.dx, y + 0.12 * math.sin(t * (3 + 9 * kocht)) * (0.3 + kocht)), width: 4.4, height: 0.9), Paint()..color = ton(f, 0.32));
      for (var i = 0; i < 9; i++) {
        final k = (t * (0.5 + 0.13 * (i % 4)) + i * 0.23) % 1;
        if (i > 2 + 9 * kocht || w < 0.4) continue;
        c.drawCircle(Offset(o.dx - 1.7 + 3.4 * ((i * 0.37) % 1), r.bottom - 0.8 - (r.bottom - y - 0.8) * k), 0.16 + 0.22 * kocht, Paint()..color = const Color(0x88FFE2B8));
      }
      if (spiel.gefallen > 0 && hell < 1) {
        final a = 1 - hell;
        for (var i = 0; i < 3; i++) {
          final q = Path()..moveTo(o.dx + math.sin(t * 0.9 + i * 2) * 1.2, y + 0.6);
          for (var k = 1; k <= 8; k++) {
            q.lineTo(o.dx + math.sin(t * 0.9 + i * 2 + k * 0.7) * (1.3 + 0.4 * hell), y + 0.6 + k * (0.6 + 0.5 * hell) * 1.1);
          }
          s.linie(q, Color.fromRGBO(240, 190, 110, 0.55 * a), 0.35 + 0.5 * hell);
        }
      }
      c.restore();
      // Dampf, sobald es warm ist.
      if (w >= 1) {
        for (var i = 0; i < 4; i++) {
          final k = l.ruhig ? 0.2 + i * 0.2 : (t * 0.35 + i / 4) % 1;
          s.hauch(Offset(o.dx + math.sin(t + i * 1.9) * (0.6 + 2 * k), r.top - 1 - 9 * k), 1.2 + 2.4 * k, Color.fromRGBO(240, 236, 228, 0.4 * (1 - k)));
        }
      }
      if (l.brodelt < 0.8) {
        for (var i = 0; i < 8; i++) {
          final k = l.brodelt / 0.8;
          c.drawCircle(Offset(o.dx + (i - 3.5) * 1.3 * k, r.top - 7 * math.sin(k * math.pi) * (0.5 + (i % 3) * 0.25) + 5 * k * k), 0.55 * (1 - k * 0.6), Paint()..color = warm);
        }
      }
    }
    s
      ..strich(Offset(r.left + 1, r.top + 2), Offset(r.left + 1, r.bottom - 3), const Color(0x88FFFFFF), 0.4)
      ..glas(eckPfad(Offset(o.dx, r.top), 6.6, 1.1, 0.5), const Color(0xFFE6F1F0), h: 0.2);
    // Die Holzklammer, wenn es jemand hält.
    if (!gehalten) return;
    final d = links ? -1.0 : 1.0;
    s
      ..koerper(eckPfad(Offset(o.dx + 7 * d, r.top + 3.4), 13, 1.5, 0.5), const Color(0xFFC29B66), h: 0.7, glanz: 0.3)
      ..koerper(eckPfad(Offset(o.dx + 7.4 * d, r.top + 5), 12, 1.4, 0.5), const Color(0xFFB08750), h: 0.4)
      ..metall(eckPfad(Offset(o.dx + 5.2 * d, r.top + 4.2), 1.2, 3.6, 0.4), const Color(0xFF9EA3A6), h: 0.2);
  }

  static void _braune(Canvas c, Stift s, Offset o, double neigung, ChemieSpiel spiel) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-2.1 * neigung);
    const f = Color(0xFF7A4418);
    s
      ..koerper(eckPfad(const Offset(0, 1), 5.4, 7, 1.1), f, h: neigung > 0 ? 1.2 : 0.4, glanz: 0.45, tief: 0.45)
      ..koerper(eckPfad(const Offset(0, -3.2), 2.4, 2, 0.4), f, h: 0, glanz: 0.4)
      ..koerper(eckPfad(const Offset(0, 1.2), 4.4, 3.4, 0.2), const Color(0xFFEBDFC2), h: 0, tief: 0.1)
      ..linie(Path()..moveTo(-1.2, 0.8)..lineTo(1.2, 0.8)..moveTo(-1.2, 1.8)..lineTo(0.6, 1.8), const Color(0xAA402C18), 0.25)
      ..kreis(const Offset(-1.7, -1.2), 0.45, const Color(0x99FFE2B8));
    if (neigung < 0.05) s.koerper(eckPfad(const Offset(0, -4.6), 2.9, 1.5, 0.4), const Color(0xFF23201E), h: 0.2, glanz: 0.3);
    // Der Tropfen hängt und wird dicker.
    c.restore();
    if (spiel.tropfen <= 0 || neigung < 0.7) return;
    final q = o + Offset.fromDirection(-math.pi / 2 - 2.1 * neigung, 4.6), g = 0.35 + 0.65 * spiel.tropfen;
    s.koerper(Path()..moveTo(q.dx, q.dy - 0.3)..quadraticBezierTo(q.dx + 1.2 * g, q.dy + 1.1 * g, q.dx, q.dy + 1.7 * g)..quadraticBezierTo(q.dx - 1.2 * g, q.dy + 1.1 * g, q.dx, q.dy - 0.3)..close(), const Color(0xFFB0702A), h: 0, glanz: 0.5, kante: 0.06);
  }

  /// Ein Streifen Papier in der Pinzette. [o] ist, wo man hält, das Papier hängt nach unten.
  static void _streifen(Canvas c, Stift s, Laborplan p, Offset o, ChemieSpiel spiel, Laborlage l) {
    final liegt = (o - p.ruhe(Labording.papier)).distance < 0.6;
    if (liegt) {
      for (final (dx, w) in const [(-3.0, 0.12), (2.6, -0.1), (0.0, 0.03)]) {
        s.papier(gedreht(eckPfad(Offset.zero, 9.4, 2.5, 0.15), w, o + Offset(dx, 1.2)), blau, h: 0.25, fasern: 14);
      }
      return;
    }
    final w = l.ruhig ? 0.0 : math.sin(l.t * 2.4) * 0.05;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    _papier(s, const Rect.fromLTRB(-1.4, 0, 1.4, 11), spiel.nass);
    s
      ..metall(vieleck(const [Offset(-0.7, 1.6), Offset(0.1, 1.4), Offset(5.4, -9), Offset(4.2, -9.4)]), const Color(0xFFB9BEC0), h: 0.5)
      ..metall(vieleck(const [Offset(0.9, 1.6), Offset(0.2, 1.5), Offset(6.4, -8.4), Offset(7.4, -8)]), const Color(0xFF9EA3A6), h: 0.3);
    c.restore();
  }

  static void _papier(Stift s, Rect r, double nass) {
    s.papier(Path()..addRect(r), blau, h: r.width * 0.12, fasern: 24);
    if (nass <= 0) return;
    final h = r.height * 0.6 * nass, q = Rect.fromLTRB(r.left, r.bottom - h, r.right, r.bottom);
    s.c.drawRect(q, Paint()..shader = ui.Gradient.linear(q.topCenter, q.bottomCenter, const [Color(0x00203A66), Color(0x99203A66), Color(0xAA1B3259)], const [0, 0.12, 1]));
  }

  /// Die Zahl schlägt wie ein Herz.
  static void _zahl(Canvas c, Stift s, Laborplan p, ChemieSpiel spiel, Laborlage l) {
    final o = p.hoch ? const Offset(25, 11) : const Offset(18, 20), k = math.exp(-l.schlag * 5);
    s.hauch(o, 11 + 3 * k, const Color(0xCC0B0706));
    s.linie(kreisPfad(o, 7.4 + 1.2 * k), Color.fromRGBO(240, 214, 160, 0.35 + 0.5 * k), 0.4);
    s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: 7.4 + 1.2 * k), -math.pi / 2, 2 * math.pi * spiel.gezaehlt / spiel.bis), const Color(0xFFFFD98A), 0.9);
    maleText(c, '${spiel.gezaehlt}', o, 7.4 * (1 + 0.14 * k), const Color(0xFFFFF1CF), schrift: MSchriftFamilie.titel);
  }

  /// Am Ende hängt das Papier groß im Kerzenlicht. Einen Moment lang ist nicht sicher, welche Farbe es hat.
  static void _ergebnis(Canvas c, Stift s, Laborplan p, ChemieSpiel spiel, Laborlage l) {
    final k = Curves.easeOutBack.transform((l.ende / 0.9).clamp(0.0, 1.0)), hier = p.hoch ? const Offset(25, 32) : const Offset(18, 28), o = Offset.lerp(p.rand + const Offset(0, -4), hier, k)!;
    s.hauch(o, 30 * k, const Color(0xE60B0706));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(l.ruhig ? 0 : math.sin(l.t * 1.7) * 0.04)
      ..scale(1 + 1.5 * k);
    const r = Rect.fromLTRB(-2.2, -7, 2.2, 7);
    _papier(s, r, 1);
    // Im Flackern sieht es kurz violett aus. Dann bleibt es blau.
    final zweifel = l.ruhig ? 0.0 : math.sin((l.ende / 2.2).clamp(0.0, 1.0) * math.pi) * (0.55 + 0.45 * math.sin(l.t * 9));
    c.drawRect(Rect.fromLTRB(r.left, -1.4, r.right, r.bottom), Paint()..color = Color.fromRGBO(150, 70, 150, 0.4 * zweifel.clamp(0.0, 1.0)));
    s
      ..metall(vieleck(const [Offset(-0.8, -5.6), Offset(0, -5.8), Offset(3.6, -11.6), Offset(2.6, -12)]), const Color(0xFFB9BEC0), h: 0.4)
      ..metall(vieleck(const [Offset(0.8, -5.6), Offset(0.1, -5.7), Offset(4.6, -11.2), Offset(5.4, -10.8)]), const Color(0xFF9EA3A6), h: 0.2);
    c.restore();
  }

  /// Kerzenlicht und Dunkel, in Einheiten der Szene.
  static void licht(Canvas c, Laborplan p, Laborlage l) {
    final o = p.weg(p.flamme), f = l.ruhig ? 0.0 : 0.06 * math.sin(l.t * 7.7) + 0.04 * math.sin(l.t * 12.3), g = p.g;
    c
      ..drawRect(Offset.zero & g, Paint()..blendMode = BlendMode.softLight..shader = ui.Gradient.radial(o, 62 * p.m, [Color.fromRGBO(255, 196, 110, 0.7 + f), const Color(0x00FFC46E)]))
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset.lerp(o, g.center(Offset.zero), 0.4)!, g.longestSide * (0.72 + 0.1 * f), const [Color(0x00000000), Color(0xC2060404)], const [0.35, 1]));
  }
}
