import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../faehrte_spiel.dart';
import '../handgriff.dart';
import 'fabrikhof.dart';
import 'fundstuecke.dart' show maleFundstueck, stiefelsohle;
import 'geraet.dart';
import 'stift.dart';

/// Wo der Hof auf dem Bildschirm liegt. Am hochkant gehaltenen Handy ist er eine Vierteldrehung gedreht, der Turm ist dann oben.
class Hofplan {
  Hofplan(Rect frei, this.g) {
    const w = FaehrteSpiel.feld;
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final oben = frei.top + 0.6, unten = g.height * 0.785;
      f = math.min((g.width - 2) / w.height, (unten - oben) / w.width);
      ecke = Offset((g.width - w.height * f) / 2, oben + math.max(0, (unten - oben - w.width * f) / 2));
    } else {
      f = math.min((g.height - 3.4) / w.height, (g.width - 38) / w.width);
      ecke = Offset(g.width - w.width * f - 2.4, (g.height - w.height * f) / 2);
    }
  }

  final Size g;
  late final bool hoch;

  /// Einheiten der Szene je Einheit im Hof.
  late final double f;
  late final Offset ecke;

  Rect get rahmen => ecke & (hoch ? Size(FaehrteSpiel.feld.height * f, FaehrteSpiel.feld.width * f) : FaehrteSpiel.feld * f);
  Offset zu(Offset o) => hoch ? ecke + Offset(o.dy, FaehrteSpiel.feld.width - o.dx) * f : ecke + o * f;
  Offset von(Offset p) {
    final o = (p - ecke) / f;
    return hoch ? Offset(FaehrteSpiel.feld.width - o.dy, o.dx) : o;
  }

  void stelle(Canvas c) {
    if (hoch) {
      c
        ..translate(ecke.dx, ecke.dy + FaehrteSpiel.feld.width * f)
        ..rotate(-math.pi / 2);
    } else {
      c.translate(ecke.dx, ecke.dy);
    }
    c.scale(f);
  }

  static double teil(Size g) => 0.29;
}

/// Ein Abdruck, wie er gerade zu sehen ist: wie hell ihn die Laterne trifft, wie deutlich er ist, und woher das Licht kommt.
typedef Druckbild = ({Spur spur, Abdruck druck, double hell, double deckt, Offset licht});

abstract final class Hofmaler {
  static const nacht = Color(0xFF475A86), warm = Color(0xFFFFEBC4), geleucht = Color(0xFFA9D6D9);
  static const wandfarbe = Color(0xFF7D7F8C), schiefer = Color(0xFF565F78), weiss = Color(0xFFE9EFF8), eiche = Color(0xFF5E4330);
  static const _brunnen = Offset(37.5, 28.5);

  static Color mal(Color a, Color b) => Color.from(alpha: a.a * b.a, red: a.r * b.r, green: a.g * b.g, blue: a.b * b.b);

  // ------------------------------------------------------------- Der Burghof

  /// Alles, was sich nicht bewegt, bei Tageslicht. Die Nacht kommt erst beim Malen dazu.
  static void hof(Canvas c, {required bool schnee, bool fabrik = false, List<Map<String, Object?>> dinge = const []}) {
    const g = FaehrteSpiel.feld, h = FaehrteSpiel.hof;
    final s = Stift(c, 2201);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & g, const Radius.circular(1.6)));
    c.drawRect(Offset.zero & g, Paint()..color = wandfarbe);
    schnee ? schneeboden(c, s, h) : _pflaster(c, s, h);
    // Die Mauern werfen einen weichen Schatten in den Hof.
    for (final (a, b) in [(h.topLeft, const Offset(0, 5)), (h.topLeft, const Offset(4, 0)), (h.topRight, const Offset(-4, 0))]) {
      c.drawRect(h, Paint()..shader = ui.Gradient.linear(a, a + b, const [Color(0x66202A44), Color(0x00202A44)]));
    }
    if (fabrik) {
      Fabrikhof.male(c, s, h);
    } else {
      _mauern(c, s, h);
      _torhaus(c, s);
      _tor(c, s);
      _turm(c, s);
      _keller(c, s);
      _ziehbrunnen(c, s);
      _kram(c, s);
    }
    for (final (i, d) in dinge.indexed) {
      c
        ..save()
        ..translate(d.zahl('x'), d.zahl('y'))
        ..rotate(d.zahl('dreh') * math.pi / 180)
        ..scale(d.zahl('gross', 0.2));
      maleFundstueck(c, d.text('was'), 2300 + i, farbe: farbeAus(d.text('farbe')));
      c.restore();
    }
    c.restore();
  }

  static void _pflaster(Canvas c, Stift s, Rect h) {
    c.drawRect(h, Paint()..color = const Color(0xFF6E7685));
    for (var y = h.top - 0.4, j = 0; y < h.bottom; y += 1.75, j++) {
      for (var x = h.left - (j.isOdd ? 1.3 : 0); x < h.right; x += 2.6) {
        final m = Offset(x + 1.3 + s.z.zwischen(-0.12, 0.12), y + 0.88 + s.z.zwischen(-0.1, 0.1)), b = 2.3 + s.z.zwischen(-0.15, 0.1);
        final stein = Rect.fromCenter(center: m, width: b, height: 1.5);
        c.drawRRect(RRect.fromRectAndRadius(stein, const Radius.circular(0.55)), Paint()..color = misch(const Color(0xFFB9C4D6), const Color(0xFFD9E2EE), s.z.zwischen(0, 1)));
        // Der Reif liegt auf den Kuppen am dicksten.
        c.drawOval(Rect.fromCenter(center: m + const Offset(-0.15, -0.12), width: b * 0.72, height: 0.95), Paint()..color = Color.fromRGBO(246, 250, 255, s.z.zwischen(0.35, 0.8)));
      }
    }
    // Feine Nadeln aus Eis.
    for (var i = 0; i < 700; i++) {
      final o = Offset(s.z.zwischen(h.left, h.right), s.z.zwischen(h.top, h.bottom)), w = s.z.zwischen(0, 3.1);
      c.drawLine(o, o + Offset.fromDirection(w, 0.35), Paint()
        ..strokeWidth = 0.07
        ..color = const Color(0xCCFFFFFF));
    }
  }

  static void schneeboden(Canvas c, Stift s, Rect h) {
    c.drawRect(h, Paint()..color = const Color(0xFFE6EDF8));
    for (var i = 0; i < 46; i++) {
      final o = Offset(s.z.zwischen(h.left, h.right), s.z.zwischen(h.top, h.bottom)), r = s.z.zwischen(3, 8);
      c.drawOval(Rect.fromCenter(center: o, width: r * 2.2, height: r), Paint()
        ..color = i.isEven ? const Color(0x30FFFFFF) : const Color(0x24A9BCDD)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    }
    for (var i = 0; i < 900; i++) {
      s.kreis(Offset(s.z.zwischen(h.left, h.right), s.z.zwischen(h.top, h.bottom)), s.z.zwischen(0.04, 0.11), i.isEven ? const Color(0xCCFFFFFF) : const Color(0x338FA5CC));
    }
  }

  static void _mauern(Canvas c, Stift s, Rect h) {
    const g = FaehrteSpiel.feld;
    // Der Wehrgang: Steinplatten, außen die Zinnen, jede mit einer Haube aus Schnee.
    void gang(Rect r, {required bool quer, required bool aussenOben}) {
      s.koerper(Path()..addRect(r), wandfarbe, h: 0.6, glanz: 0.1, tief: 0.14);
      for (var a = quer ? r.left : r.top; a < (quer ? r.right : r.bottom); a += 3.4) {
        quer ? s.strich(Offset(a, r.top), Offset(a, r.bottom), const Color(0x44202430), 0.16) : s.strich(Offset(r.left, a), Offset(r.right, a), const Color(0x44202430), 0.16);
      }
      for (var a = (quer ? r.left : r.top) + 1.6; a < (quer ? r.right : r.bottom) - 1; a += 4.6) {
        final m = quer ? Offset(a, aussenOben ? r.top + 1.1 : r.bottom - 1.1) : Offset(aussenOben ? r.left + 1.1 : r.right - 1.1, a);
        s.koerper(eckPfad(m, quer ? 2.7 : 1.9, quer ? 1.9 : 2.7, 0.2), ton(wandfarbe, 0.08), h: 0.7);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m + const Offset(-0.1, -0.15), width: quer ? 2.4 : 1.6, height: quer ? 1.6 : 2.4), const Radius.circular(0.6)), Paint()..color = weiss);
      }
    }

    gang(Rect.fromLTRB(0, 0, g.width, h.top - 1.4), quer: true, aussenOben: true);
    gang(Rect.fromLTRB(0, h.bottom + 1.2, g.width, g.height), quer: true, aussenOben: false);
    gang(Rect.fromLTRB(0, h.top - 1.4, h.left - 0.6, h.bottom + 1.2), quer: false, aussenOben: true);
    gang(Rect.fromLTRB(h.right + 0.6, h.top - 1.4, g.width, h.bottom + 1.2), quer: false, aussenOben: false);
  }

  /// Schiefer in Reihen, darauf Schnee, der unten schon abgerutscht ist.
  static void dach(Canvas c, Stift s, Path p, {bool liegend = true}) {
    s.koerper(p, schiefer, h: 1.2, glanz: 0.14, tief: 0.24);
    final b = p.getBounds();
    c
      ..save()
      ..clipPath(p);
    for (var y = b.top, j = 0; y < b.bottom; y += 1.15, j++) {
      for (var x = b.left - (j.isOdd ? 0.8 : 0); x < b.right; x += 1.6) {
        c.drawArc(Rect.fromCenter(center: Offset(x + 0.8, y), width: 1.6, height: 1.7), 0, math.pi, false, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.12
          ..color = const Color(0x66222A40));
      }
    }
    c.restore();
    if (liegend) {
      final n = Path()..moveTo(b.left + 0.4, b.top + 0.4);
      n.lineTo(b.right - 0.4, b.top + 0.4);
      for (var x = b.right - 0.4; x > b.left + 0.4; x -= 2.4) {
        n.quadraticBezierTo(x - 1, b.top + b.height * s.z.zwischen(0.56, 0.86), x - 2.4, b.top + b.height * s.z.zwischen(0.42, 0.62));
      }
      n.close();
      c
        ..save()
        ..clipPath(p)
        ..drawPath(n.shift(const Offset(0.1, 0.5)), Paint()..color = const Color(0x552A3452))
        ..drawPath(n, Paint()..color = weiss)
        ..restore();
    }
  }

  static void tuerblatt(Canvas c, Stift s, Offset m, double b, double t, {Offset klinke = const Offset(0.9, 0)}) {
    s.koerper(eckPfad(m, b, t, 0.15), eiche, h: 0.4);
    for (var i = 1; i < 4; i++) {
      b > t ? s.strich(m + Offset(-b / 2 + b * i / 4, -t / 2), m + Offset(-b / 2 + b * i / 4, t / 2), const Color(0x66201208), 0.12) : s.strich(m + Offset(-b / 2, -t / 2 + t * i / 4), m + Offset(b / 2, -t / 2 + t * i / 4), const Color(0x66201208), 0.12);
    }
    s.kreis(m + klinke, 0.26, const Color(0xFFD9A93C));
  }

  static void _torhaus(Canvas c, Stift s) {
    dach(c, s, Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(4, 0.6, 35, 11.4), const Radius.circular(0.5))));
    // First und Schornstein.
    s
      ..strich(const Offset(4.4, 5.6), const Offset(34.6, 5.6), const Color(0x55485470), 0.5)
      ..koerper(eckPfad(const Offset(29.6, 3.4), 2.8, 2.8, 0.2), const Color(0xFF8A5A48), h: 0.8)
      ..kreis(const Offset(29.6, 3.4), 0.8, const Color(0xFF2A1E1C));
    // Die Tür unter einem kleinen Vordach, davor eine Stufe.
    s.koerper(eckPfad(const Offset(17.5, 13.9), 6, 1.4, 0.2), const Color(0xFF9A9CA8), h: 0.4);
    tuerblatt(c, s, const Offset(17.5, 12.5), 4.4, 1.5, klinke: const Offset(1.6, 0.1));
    // Zwei Fenster, von denen man nur die Bänke sieht.
    for (final x in const [9.0, 26.0]) {
      s.koerper(eckPfad(Offset(x, 12), 3.8, 1, 0.15), const Color(0xFFA8755A), h: 0.3);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, 11.8), width: 3.4, height: 0.7), const Radius.circular(0.3)), Paint()..color = weiss);
    }
  }

  static void _tor(Canvas c, Stift s) {
    // Zwei runde Türmchen, dazwischen die Flügel mit ihren Eisenbändern.
    s.koerper(Path()..addRect(const Rect.fromLTRB(45, 9.6, 56, 13)), const Color(0xFF4A3426), h: 0.6);
    for (final x in const [47.7, 53.3]) {
      s.koerper(eckPfad(Offset(x, 11.6), 5.2, 2, 0.2), eiche, h: 0.5);
      for (final y in const [11.1, 12.2]) {
        s.strich(Offset(x - 2.4, y), Offset(x + 2.4, y), const Color(0xFF2C2A30), 0.26);
      }
    }
    s.metall(eckPfad(const Offset(50.5, 11.8), 1.3, 1.5, 0.25), const Color(0xFF9A8450), h: 0.3);
    for (final x in const [41.6, 59.4]) {
      final m = Offset(x, 7);
      s
        ..koerper(kreisPfad(m, 5.2), schiefer, h: 1.2)
        ..koerper(kreisPfad(m + const Offset(-0.3, -0.4), 4.5), weiss, h: 0.1, glanz: 0.1, tief: 0.12);
      for (var i = 0; i < 8; i++) {
        s.strich(m, m + Offset.fromDirection(i * math.pi / 4 + 0.2, 4.9), const Color(0x334A5878), 0.16);
      }
      s.kreis(m, 0.6, const Color(0xFFC79A3F));
    }
  }

  static void _turm(Canvas c, Stift s) {
    const m = Offset(82.4, 18.4);
    s
      ..koerper(kreisPfad(m, 9.2), wandfarbe, h: 1.4)
      ..koerper(kreisPfad(m, 7.8), schiefer, h: 0.8)
      ..koerper(kreisPfad(m + const Offset(-0.2, -0.3), 6.9), weiss, h: 0.1, glanz: 0.1, tief: 0.12);
    for (var i = 0; i < 12; i++) {
      s.strich(m, m + Offset.fromDirection(i * math.pi / 6 + 0.1, 7.5), const Color(0x334A5878), 0.16);
    }
    s.koerper(eckPfad(const Offset(73.3, 18), 1.4, 5.8, 0.2), const Color(0xFF9A9CA8), h: 0.4);
    tuerblatt(c, s, const Offset(74.7, 18), 1.5, 4.2, klinke: const Offset(-0.1, 1.5));
  }

  static void _keller(Canvas c, Stift s) {
    // Stufen, die im Dunkeln verschwinden.
    const r = Rect.fromLTRB(13.6, 44.4, 21.4, 51.4);
    s.koerper(Path()..addRect(r.inflate(0.9)), const Color(0xFF8E909C), h: 0.7);
    for (var i = 0; i < 7; i++) {
      final f = i / 6;
      c.drawRect(Rect.fromLTRB(r.left, r.top + i, r.right, r.top + i + 1.05), Paint()..color = misch(const Color(0xFFA3A5B0), const Color(0xFF12141E), math.pow(f, 0.7).toDouble()));
      s.strich(Offset(r.left, r.top + i), Offset(r.right, r.top + i), Color.fromRGBO(255, 255, 255, 0.4 * (1 - f)), 0.14);
    }
  }

  static void _ziehbrunnen(Canvas c, Stift s) {
    final ring = kreisPfad(_brunnen, 3.9);
    s
      ..koerper(ring, const Color(0xFF90929E), h: 1.3)
      ..kreis(_brunnen, 2.6, const Color(0xFF10141F));
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      s.strich(_brunnen + Offset.fromDirection(w, 2.65), _brunnen + Offset.fromDirection(w, 3.8), const Color(0x66282C38), 0.18);
    }
    c.drawArc(Rect.fromCircle(center: _brunnen, radius: 3.3), 2.6, 2.7, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1
      ..color = weiss);
    // Der Balken, an dem die Laterne hängt.
    s
      ..koerper(eckPfad(_brunnen, 9.4, 0.9, 0.2), eiche, h: 0.8)
      ..metall(kreisPfad(_brunnen, 1.05), const Color(0xFF8FA0A4), h: 0.6)
      ..kreis(_brunnen, 0.62, const Color(0xFFE6FBFB));
  }

  static void _kram(Canvas c, Stift s) {
    // Eine Bank, ein Handkarren und zwei Buchsbäume, alle zugeschneit.
    s.koerper(eckPfad(const Offset(61, 42.8), 9, 2.4, 0.3), const Color(0xFF7A5638), h: 0.8);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(61, 42.6), width: 8.5, height: 1.9), const Radius.circular(0.9)), Paint()..color = weiss);
    for (final o in const [Offset(8.2, 17), Offset(26.8, 16.4)]) {
      s
        ..koerper(eckPfad(o, 3.4, 3.4, 0.5), const Color(0xFF8A5A40), h: 0.7)
        ..koerper(s.klecks(o, 1.9, 1.9, unruhe: 0.12), const Color(0xFF3E6048), h: 0.6);
      c.drawPath(s.klecks(o + const Offset(-0.2, -0.25), 1.4, 1.3, unruhe: 0.2), Paint()..color = weiss);
    }
    s
      ..strich(const Offset(31.8, 43.6), const Offset(38.6, 41.2), const Color(0xFF7A5638), 0.4)
      ..strich(const Offset(32.8, 44.6), const Offset(39.4, 42.6), const Color(0xFF7A5638), 0.4);
    final karren = gedreht(eckPfad(Offset.zero, 6.6, 3.8, 0.4), -0.3, const Offset(43, 41.6));
    s.koerper(karren, const Color(0xFF6E4C30), h: 0.9);
    c.drawPath(gedreht(eckPfad(Offset.zero, 5.8, 3, 1.2), -0.3, const Offset(42.9, 41.4)), Paint()..color = weiss);
  }

  /// Was hinter den Mauern liegt: Nacht, und Tannen von oben.
  static void wald(Canvas c, Hofplan p) {
    final g = p.g, s = Stift(c, 2260), b = p.rahmen;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF27324F));
    final o = <Offset>[];
    for (var i = 0; i < 400; i++) {
      final m = Offset(s.z.zwischen(-3, g.width + 3), s.z.zwischen(-3, g.height + 3));
      if (b.inflate(1.2).contains(m) || o.any((x) => (x - m).distance < 4.6)) continue;
      o.add(m);
    }
    for (final m in o) {
      final r = s.z.zwischen(2.6, 4.4), w = s.z.zwischen(0, 1);
      for (final (q, f) in [(1.0, const Color(0xFF1C2B3A)), (0.7, const Color(0xFF2A3F4C)), (0.42, const Color(0xFF6C7FA2))]) {
        c.drawPath(vieleck([for (var i = 0; i < 18; i++) m + Offset.fromDirection(w + i * math.pi / 9, r * q * (i.isEven ? 1 : 0.68))]), Paint()..color = f);
      }
    }
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(b.center, g.longestSide * 0.62, const [Color(0x00060A18), Color(0xB0060A18)], const [0.3, 1]));
    s.schatten(Path()..addRRect(RRect.fromRectAndRadius(b, Radius.circular(1.6 * p.f))), h: 1.8, staerke: 0.9);
  }

  // ------------------------------------------------------------- Die Abdrücke

  static const _b = 10.0, _h = 24.0, _px = 8.0;

  /// Alle Stempel in einem Bild: oben, was die Sohle berührt, darunter, was sich tief eindrückt.
  static ui.Image stempel() => rastere(const Size(_b * 10 * _px, _h * 2 * _px), (c) {
    c.scale(_px);
    final voll = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.12);
    void zelle(int i, Path umriss, Path tief) {
      for (final (j, p) in [umriss, tief].indexed) {
        c
          ..save()
          ..translate((i + 0.5) * _b, (j + 0.5) * _h)
          ..drawPath(p, voll)
          ..restore();
      }
    }

    Path spiegel(Path p) => p.transform(Matrix4.diagonal3Values(-1, 1, 1).storage);
    final ganz = stiefelsohle(luecke: false), kaputt = stiefelsohle(luecke: true);
    zelle(0, ganz.umriss, ganz.stollen);
    zelle(1, kaputt.umriss, kaputt.stollen);
    zelle(2, spiegel(ganz.umriss), spiegel(ganz.stollen));
    // Ein glatter Schuh: vorn die Sohle, hinten der Absatz, dazwischen nichts.
    final schuh = Path()
      ..moveTo(-0.2, -10.6)
      ..cubicTo(2.4, -10.4, 3.5, -7.8, 3.3, -5)
      ..cubicTo(3.1, -2.6, 2, -1, 1.8, 1.2)
      ..lineTo(-2.4, 1)
      ..cubicTo(-2.8, -1.4, -3.5, -3.4, -3.3, -6)
      ..cubicTo(-3, -9, -1.8, -10.7, -0.2, -10.6)
      ..close()
      ..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-2.4, 4.6, 2.2, 10.4), topLeft: const Radius.circular(0.4), topRight: const Radius.circular(0.4), bottomLeft: const Radius.circular(2.2), bottomRight: const Radius.circular(2.2)));
    final naht = Path();
    for (var y = -8.4; y < 0; y += 1.5) {
      naht.addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-2.2, y, 2, y + 0.5), const Radius.circular(0.25)));
    }
    naht.addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.4, 6, 1.2, 9), const Radius.circular(0.9)));
    zelle(3, schuh, naht);
    zelle(4, spiegel(schuh), spiegel(naht));
    // Eine Pfote, schmal, mit feinen Krallen.
    final ballen = Path()
      ..moveTo(-2.4, 3.4)
      ..quadraticBezierTo(-2, 0.4, 0, 0.4)
      ..quadraticBezierTo(2, 0.4, 2.4, 3.4)
      ..quadraticBezierTo(0, 5, -2.4, 3.4)
      ..close();
    final krallen = Path();
    for (final (x, y, w) in const [(-3.0, -0.3, -0.35), (-1.2, -2.7, -0.1), (1.2, -2.7, 0.1), (3.0, -0.3, 0.35)]) {
      ballen.addPath(gedreht(ovalPfad(Offset.zero, 1.7, 2.7), w, Offset(x, y)), Offset.zero);
      krallen.addPath(gedreht(ovalPfad(const Offset(0, -2.3), 0.4, 1.1), w, Offset(x, y)), Offset.zero);
    }
    zelle(5, ballen..addPath(krallen, Offset.zero), krallen);
    // Ein Damenschuh: vorn spitz, in der Mitte nichts, hinten ein Absatz wie ein Fingerhut.
    final dame = Path()
      ..moveTo(-0.5, -11)
      ..cubicTo(1.6, -9.6, 3, -6.6, 2.8, -3.6)
      ..cubicTo(2.6, -1.2, 1.5, 0.4, 0.6, 1.6)
      ..quadraticBezierTo(-0.4, 2.2, -1.2, 1.4)
      ..cubicTo(-2.4, -0.8, -2.9, -3.4, -2.7, -5.8)
      ..cubicTo(-2.5, -8.2, -1.6, -10.2, -0.5, -11)
      ..close();
    final fingerhut = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.7, 6.6, 1.5, 10.2), const Radius.circular(1.3)));
    zelle(6, Path()..addPath(dame, Offset.zero)..addPath(fingerhut, Offset.zero), fingerhut);
    zelle(7, spiegel(Path()..addPath(dame, Offset.zero)..addPath(fingerhut, Offset.zero)), spiegel(fingerhut));
    // Ein Filzschuh: rund und breit und ohne jede Kante. Tief ist nur der Ballen.
    zelle(
      8,
      Path()
        ..moveTo(0, -11)
        ..cubicTo(4.6, -11, 4.8, -4, 3.6, 0)
        ..cubicTo(3, 2.6, 4, 6, 3, 8.6)
        ..quadraticBezierTo(1.8, 11, 0, 11)
        ..quadraticBezierTo(-1.8, 11, -3, 8.6)
        ..cubicTo(-4, 6, -3, 2.6, -3.6, 0)
        ..cubicTo(-4.8, -4, -4.6, -11, 0, -11)
        ..close(),
      ovalPfad(const Offset(0, -5.4), 5.4, 7),
    );
    // Ein kleiner Huf: zwei Hälften, dahinter zwei Punkte.
    final huf = Path(), klaue = Path();
    for (final x in const [-1.0, 1.0]) {
      huf
        ..addPath(gedreht(ovalPfad(Offset.zero, 2.1, 4.6), x * 0.14, Offset(x * 1.35, -1)), Offset.zero)
        ..addPath(ovalPfad(Offset(x * 1.9, 3.1), 0.9, 1.1), Offset.zero);
      klaue.addPath(gedreht(ovalPfad(Offset.zero, 0.9, 2.6), x * 0.14, Offset(x * 1.4, -1.6)), Offset.zero);
    }
    zelle(9, huf, klaue);
  });

  static int _zelle(Spur s, Abdruck a) => switch (s.art) {
    'pfote' => 5,
    'schuh' => a.links ? 3 : 4,
    'absatz' => a.links ? 6 : 7,
    'filz' => 8,
    'huf' => 9,
    _ => a.links ? (s.luecke ? 1 : 0) : 2,
  };

  /// So lang ist ein Stiefel im Hof.
  static const laenge = 3.1;

  static void drucke(Canvas c, ui.Image stempel, Iterable<Druckbild> bilder, {required bool schnee}) {
    final wohin = <RSTransform>[], woher = <Rect>[], farben = <Color>[];
    final (flach, rand, licht, tief, kante) = schnee
        ? (const Color(0xFFB4C2DC), const Color(0xFF51648C), const Color(0xFFFFFFFF), const Color(0xFF7286AC), const Color(0xFFE8F0FC))
        : (const Color(0xFF99A3B3), const Color(0xFF3A4252), const Color(0xFFF6FAFF), const Color(0xFF4A5262), const Color(0xFFC9D2DE));
    for (final b in bilder) {
      if (b.deckt <= 0.01) continue;
      final a = b.druck, k = laenge / 22 * b.spur.gross, z = _zelle(b.spur, a), t = misch(nacht, warm, b.hell);
      void lege(int reihe, Offset weg, Color f, double deckt) {
        wohin.add(RSTransform.fromComponents(rotation: a.dreh, scale: k / _px, anchorX: _b * _px / 2, anchorY: _h * _px / 2, translateX: a.ort.dx + weg.dx, translateY: a.ort.dy + weg.dy));
        woher.add(Rect.fromLTWH(z * _b * _px, reihe * _h * _px, _b * _px, _h * _px));
        farben.add(mal(f, t).withValues(alpha: b.deckt * deckt));
      }

      // Tief ist, wo die Laterne nicht hinkommt: auf ihrer Seite ein Schatten, gegenüber eine helle Kante.
      final weg = b.licht * (0.1 + 0.1 * b.hell) * b.spur.gross;
      lege(0, weg, licht, 0.55 + 0.4 * b.hell);
      lege(0, -weg, rand, 0.75);
      lege(0, Offset.zero, flach, 1);
      lege(1, weg * 0.5, kante, 0.4 + 0.5 * b.hell);
      lege(1, Offset.zero, tief, 0.95);
    }
    if (wohin.isEmpty) return;
    c.drawAtlas(stempel, wohin, woher, farben, BlendMode.modulate, null, Paint()..filterQuality = FilterQuality.medium);
  }

  // ------------------------------------------------------------- Licht

  /// Der Schein der Laterne: der Hof noch einmal, aber warm, und nach außen immer weniger davon.
  static void schein(Canvas c, ui.Image hof, Offset o, double r, {double staerke = 1}) {
    final b = Rect.fromCircle(center: o, radius: r).inflate(0.5), k = hof.width / FaehrteSpiel.feld.width;
    final r2 = b.intersect(Offset.zero & FaehrteSpiel.feld);
    c
      ..saveLayer(b.inflate(2), Paint()..color = Color.fromRGBO(0, 0, 0, staerke))
      ..drawImageRect(hof, Rect.fromLTRB(r2.left * k, r2.top * k, r2.right * k, r2.bottom * k), r2, Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = const ColorFilter.mode(warm, BlendMode.modulate))
      ..drawRect(b.inflate(1.5), Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(o, r, const [Color(0xFFFFFFFF), Color(0xE6FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)], const [0, 0.35, 0.72, 1]))
      ..restore();
  }

  static void laterne(Canvas c, Offset o, double t, {double hebt = 0}) {
    final s = Stift(c, 2210), flackert = 1 + 0.06 * math.sin(t * 11) + 0.04 * math.sin(t * 17.3);
    c.drawCircle(o, 4.6 * flackert, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, 4.6 * flackert, const [Color(0x77FFCF7A), Color(0x22FFB85A), Color(0x00FFB85A)], const [0, 0.4, 1]));
    s
      ..metall(kreisPfad(o, 1.15), const Color(0xFFB98A3A), h: 0.5)
      ..kreis(o, 0.78, const Color(0xFFFFF3CF))
      ..linie(Path()..addArc(Rect.fromCircle(center: o + const Offset(0, -0.1), radius: 1.6), math.pi * 1.1, math.pi * 0.8), const Color(0xFFD9B36A), 0.22);
  }

  /// Ein weicher runder Fleck, für alles, wovon es viele gibt.
  static ui.Image fleck() => rastere(const Size(48, 48), (c) => c.drawCircle(const Offset(24, 24), 24, Paint()..shader = ui.Gradient.radial(const Offset(24, 24), 24, const [Color(0xFFFFFFFF), Color(0xAAFFFFFF), Color(0x00FFFFFF)], const [0, 0.5, 1])));

  /// Die Gegend, in der man nachsehen soll: dunkel, wo man noch nicht war.
  static void gegend(Canvas c, ui.Image fleck, List<Offset> zellen, Set<int> gesehen, double t) {
    c.drawAtlas(fleck, [for (final (i, o) in zellen.indexed) RSTransform.fromComponents(rotation: 0, scale: (gesehen.contains(i) ? 5.6 : 5) / 48, anchorX: 24, anchorY: 24, translateX: o.dx, translateY: o.dy)], List.filled(zellen.length, const Rect.fromLTWH(0, 0, 48, 48)), [
      for (var i = 0; i < zellen.length; i++) gesehen.contains(i) ? const Color(0x22FFE9C0) : Color.fromRGBO(8, 12, 30, 0.42 + 0.08 * math.sin(t * 2 + i)),
    ], BlendMode.modulate, null, Paint()..filterQuality = FilterQuality.medium);
  }

  /// Das Geleucht am Brunnen brennt die ganze Nacht.
  static void brunnenlicht(Canvas c, double t) {
    final r = 9.5 + 0.3 * math.sin(t * 1.3);
    c.drawCircle(_brunnen, r, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(_brunnen, r, const [Color(0x66A9D6D9), Color(0x22A9D6D9), Color(0x00A9D6D9)], const [0, 0.45, 1]));
  }

  /// Licht, das aus der Tür des Torhauses auf den Boden fällt.
  static void tuerlicht(Canvas c, double an) {
    if (an < 0.02) return;
    final p = vieleck(const [Offset(15.4, 13.4), Offset(19.6, 13.4), Offset(22.6, 23), Offset(12.4, 23)]);
    c.drawPath(p, Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8)
      ..shader = ui.Gradient.linear(const Offset(17.5, 13), const Offset(17.5, 23), [Color.fromRGBO(255, 190, 100, 0.6 * an), const Color(0x00FFBE64)]));
    for (final x in const [9.0, 26.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, 14), width: 5.6, height: 3.4), Paint()
        ..blendMode = BlendMode.plus
        ..color = Color.fromRGBO(255, 190, 100, 0.3 * an)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));
    }
  }

  /// Eiskristalle, die im Schein der Laterne aufblitzen.
  static final _funken = () {
    final z = math.Random(41);
    return [for (var i = 0; i < 420; i++) (Offset(5 + z.nextDouble() * 70, 14 + z.nextDouble() * 31), z.nextDouble() * 6.28)];
  }();

  static void glitzer(Canvas c, Offset o, double r, double t) {
    final p = Paint();
    for (final (m, w) in _funken) {
      final d = (m - o).distance;
      if (d > r) continue;
      final a = math.sin(t * 1.7 + w + d * 0.8);
      if (a < 0.72) continue;
      c.drawCircle(m, 0.13, p..color = Color.fromRGBO(255, 255, 255, (a - 0.72) * 3.4 * (1 - d / r)));
    }
  }

  // ------------------------------------------------------------- Was darüber liegt

  static void name(Canvas c, Offset wo, String t, double h, double deckt, Rect feld) {
    final b = t.length * h * 0.56 + h * 1.1, o = Offset(wo.dx.clamp(feld.left + b / 2 + 0.4, feld.right - b / 2 - 0.4), wo.dy);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: b, height: h * 1.7), Radius.circular(h * 0.4)), Paint()..color = Color.fromRGBO(16, 20, 34, 0.62 * deckt));
    maleText(c, t, o, h, Color.fromRGBO(240, 226, 190, deckt));
  }

  /// Ein Holzschild mit einer Nummer, wie im Kräuterbeet. [o] ist die Spitze, die im Boden steckt.
  static void schild(Canvas c, Offset o, int nummer, double g, {double hebt = 0, bool matt = false}) {
    final s = Stift(c, 2230 + nummer), m = o - Offset(0, g * (1.5 + 0.35 * hebt));
    if (hebt > 0.02) c.drawOval(Rect.fromCenter(center: o, width: g * 0.9, height: g * 0.3), Paint()..color = Color.fromRGBO(0, 0, 0, 0.35 * hebt));
    s
      ..koerper(vieleck([m + Offset(-g * 0.16, 0), m + Offset(g * 0.16, 0), m + Offset(g * 0.1, g * 1.2), m + Offset(0, g * 1.5), m + Offset(-g * 0.1, g * 1.2)]), const Color(0xFF9A6E42), h: 0.3)
      ..koerper(eckPfad(m, g * 1.5, g * 1.25, g * 0.18), matt ? const Color(0xFF9C8A68) : const Color(0xFFEBC97E), h: 0.5);
    maleText(c, '$nummer', m, g * 0.95, const Color(0xFF3A2614));
  }

  /// Ein Blick durch die Lupe. Was darin zu sehen ist, malt [innen] in Einheiten des Hofs, mit dem Abdruck in der Mitte und der Spitze nach oben.
  static void lupe(Canvas c, Offset o, double r, double auf, {required bool schnee, required void Function() innen, required double mass}) {
    if (auf < 0.02) return;
    final q = r * auf, s = Stift(c, 2240), k = kreisPfad(o, q);
    s
      ..schatten(k, h: 1.6, staerke: 0.9)
      ..koerper(gedreht(eckPfad(Offset(0, q * 1.45), q * 0.26, q * 0.95, q * 0.12), -0.7, o), const Color(0xFF5A3A26), h: 0.8);
    c
      ..save()
      ..clipPath(k)
      ..drawCircle(o, q, Paint()..shader = ui.Gradient.radial(o - Offset(q * 0.4, q * 0.4), q * 1.7, schnee ? const [Color(0xFFFFF7E6), Color(0xFFC9D2E2)] : const [Color(0xFFE6EBF0), Color(0xFF9AA5B6)]));
    for (var i = 0; i < 90; i++) {
      s.kreis(o + Offset.fromDirection(s.z.zwischen(0, 6.3), math.sqrt(s.z.zwischen(0, 1)) * q), q * s.z.zwischen(0.006, 0.02), i.isEven ? const Color(0xAAFFFFFF) : const Color(0x33607090));
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(mass * auf);
    innen();
    c
      ..restore()
      ..drawCircle(o, q, Paint()..shader = ui.Gradient.radial(o, q, const [Color(0x00000000), Color(0x00000000), Color(0x55182038)], const [0, 0.72, 1]))
      ..drawArc(Rect.fromCircle(center: o, radius: q * 0.84), 3.5, 1.1, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = q * 0.06
        ..color = const Color(0x66FFFFFF))
      ..restore();
    c.drawCircle(o, q, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = q * 0.11
      ..shader = ui.Gradient.linear(o - Offset(q, q), o + Offset(q, q), const [Color(0xFFF2D48A), Color(0xFF8A6424), Color(0xFFD9A93C)], const [0, 0.55, 1]));
  }

  /// Wer den Weg noch einmal geht.
  static void marke(Canvas c, Offset o, double r, ui.Image? kopf, double hebt, {bool fuchs = true}) {
    final s = Stift(c, 2250), m = o - Offset(0, r * (0.5 + hebt));
    c.drawOval(Rect.fromCenter(center: o + Offset(0, r * 0.5), width: r * (1.7 - hebt * 0.6), height: r * 0.55), Paint()..color = const Color(0x66060A18));
    s
      ..koerper(kreisPfad(m, r), const Color(0xFFE9C46A), h: 0.5)
      ..kreis(m, r * 0.86, const Color(0xFF7A94A6));
    if (kopf != null) {
      final b = Rect.fromCircle(center: m, radius: r * 0.86);
      c
        ..save()
        ..clipPath(Path()..addOval(b))
        ..drawImageRect(kopf, Rect.fromLTWH(0, 0, kopf.width.toDouble(), kopf.height.toDouble()), b, Paint()..filterQuality = FilterQuality.medium)
        ..restore();
      return;
    }
    if (!fuchs) {
      maleText(c, '?', m, r * 1.3, const Color(0xFFFFF3D6));
      return;
    }
    // Der Fuchs.
    c
      ..save()
      ..translate(m.dx, m.dy + r * 0.05)
      ..scale(r / 4.4);
    const rot = Color(0xFFC8642E);
    for (final x in const [-1.0, 1.0]) {
      s
        ..koerper(vieleck([Offset(x * 0.6, -1.2), Offset(x * 2.5, -3.1), Offset(x * 2.5, -0.2)]), rot, h: 0.2)
        ..linie(vieleck([Offset(x * 1.2, -1.2), Offset(x * 2.2, -2.4), Offset(x * 2.2, -0.8)]), const Color(0xFF4A2A1C), 0.3);
    }
    s.koerper(
      Path()
        ..moveTo(-2.7, -0.6)
        ..quadraticBezierTo(0, -2.6, 2.7, -0.6)
        ..quadraticBezierTo(1.8, 1.4, 0, 2.8)
        ..quadraticBezierTo(-1.8, 1.4, -2.7, -0.6)
        ..close(),
      rot,
      h: 0.3,
    );
    for (final x in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(x * 2.6, -0.3)
          ..quadraticBezierTo(x * 1.2, 0, x * 0.2, 2.5)
          ..quadraticBezierTo(x * 1.7, 1.5, x * 2.6, -0.3)
          ..close(),
        Paint()..color = const Color(0xFFF6EBDD),
      );
      s.kreis(Offset(x * 0.95, -0.35), 0.3, const Color(0xFF241812));
    }
    s.kreis(const Offset(0, 2.5), 0.42, const Color(0xFF241812));
    c.restore();
  }
}
