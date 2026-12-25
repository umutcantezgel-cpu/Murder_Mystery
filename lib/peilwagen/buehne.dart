import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Wo ein Gespräch stattfindet.
enum Schauplatz { wagen, tuer }

/// Wie es hinter der Tür aussieht: Wand, Boden, Licht und was herumsteht (von links nach rechts,
/// 0 bis 1, dazu die Größe).
class Heim {
  const Heim(this.wand, this.boden, this.dinge, {this.licht = const Color(0xFFFFD08A), this.schraege = false, this.rund = false});
  final Color wand, boden, licht;
  final List<(String ding, double x, double mass)> dinge;

  /// Dachschräge; Schiffswand.
  final bool schraege, rund;

  static Heim von(String id) => _heime[id] ?? _zimmer;

  static const _zimmer = Heim(Color(0xFF6B5A44), Color(0xFF4A3323), [('bild', 0.2, 1), ('apparat', 0.78, 1), ('lampe', 0.5, 1)]);

  static const _heime = {
    'bertl': Heim(Color(0xFF5E4630), Color(0xFF3B2A1C), [('leine', 0.5, 1), ('buecher', 0.16, 1), ('apparat', 0.8, 1), ('luke', 0.62, 1)], schraege: true),
    'kielmann': Heim(Color(0xFF6E2F42), Color(0xFF6B4427), [('spiegel', 0.2, 1.1), ('luster', 0.5, 1), ('fluegel', 0.8, 1.15)]),
    'toth': Heim(Color(0xFF8A8272), Color(0xFF6C6154), [('ofen', 0.2, 1.2), ('brote', 0.55, 1), ('apparat', 0.84, 0.9)], licht: Color(0xFFFF9A4A)),
    'marek': Heim(Color(0xFF36505A), Color(0xFF3A2C22), [('stadtplan', 0.22, 1.1), ('lampe', 0.52, 1), ('apparat', 0.8, 1.2)]),
    'emil': Heim(Color(0xFF6A6040), Color(0xFF45321F), [('schrank', 0.18, 1.1), ('bild', 0.5, 0.9), ('apparat', 0.8, 1)]),
    'hanna': Heim(Color(0xFF7A5230), Color(0xFF45321F), [('bild', 0.2, 1), ('koffer', 0.52, 1), ('apparat', 0.82, 1)]),
    'novotny': Heim(Color(0xFF3E4634), Color(0xFF3A2C22), [('stimmgabeln', 0.24, 1), ('fluegel', 0.76, 1.2)], licht: Color(0xFFE8C890)),
    'jolan': Heim(Color(0xFF54402A), Color(0xFF3A2A1A), [('bullauge', 0.2, 1), ('steuerrad', 0.52, 1), ('bullauge', 0.84, 1)], rund: true),
    'zahlen': Heim(Color(0xFF2A2E36), Color(0xFF1E1C20), [('fenster', 0.24, 1.1), ('stuhl', 0.55, 1), ('bandgeraet', 0.8, 1.1)], licht: Color(0xFFB8C8D8)),
    'kral': Heim(Color(0xFF7C3226), Color(0xFF4A2A1E), [('riesenfenster', 0.5, 1.5), ('apparat', 0.86, 0.85)], licht: Color(0xFFFFE0A0)),
    'edith': Heim(Color(0xFF5A4C38), Color(0xFF3C2E22), [('vermittlung', 0.5, 1.5), ('uhr', 0.12, 0.9)]),
    'agathe': Heim(Color(0xFF8E9C9C), Color(0xFF5E6666), [('bett', 0.24, 1.1), ('kaefig', 0.55, 1), ('apparat', 0.84, 0.9)], licht: Color(0xFFFFF0CC)),
    'chef': Heim(Color(0xFF3A3A3C), Color(0xFF2A2624), [('kisten', 0.2, 1.1), ('rinder', 0.52, 1.2), ('autorad', 0.86, 1)], licht: Color(0xFFFFB45A)),
    'zinner': Heim(Color(0xFF4C4030), Color(0xFF3A281B), [('buecher', 0.16, 1.2), ('schreibmaschine', 0.52, 1), ('apparat', 0.84, 1)]),
    'pokorny': Heim(Color(0xFF5E3A62), Color(0xFF46281F), [('buegel', 0.2, 1.1), ('spiegel', 0.52, 1), ('apparat', 0.82, 1.1)]),
    'poldi': Heim(Color(0xFF6E6248), Color(0xFF4A3524), [('herd', 0.17, 1.1), ('lampe', 0.52, 1), ('kuechentisch', 0.6, 1.3)]),
    'studio': Heim(Color(0xFF3A5A54), Color(0xFF4A3524), [('vermittlung', 0.2, 1), ('apparat', 0.8, 1.2), ('lampe', 0.5, 1)]),
  };
}

/// Das Bild hinter den Köpfen: der Wagen von innen oder eine offene Wohnungstür.
class BuehnenMaler extends CustomPainter {
  const BuehnenMaler(this.ort, {this.heim, this.schnee = false});
  final Schauplatz ort;
  final Heim? heim;
  final bool schnee;

  static Paint _p(Color c) => Paint()..color = c;
  static Paint _s(Color c, double b) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas c, Size g) {
    c
      ..save()
      ..clipRect(Offset.zero & g);
    ort == Schauplatz.wagen ? _wagen(c, g) : _tuer(c, g);
    c.restore();
  }

  /// Von hinten nach vorn: Nacht, Gasse, Scheibe, Armaturen und links der Peilempfänger.
  void _wagen(Canvas c, Size g) {
    final w = g.width, h = g.height, e = math.min(w, h * 1.5);
    c.drawRect(Offset.zero & g, _p(const Color(0xFF12181C)));
    final scheibe = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.06, h * 0.05, w * 0.94, h * 0.66), Radius.circular(e * 0.05));
    c
      ..save()
      ..clipRRect(scheibe);
    final sr = scheibe.outerRect, fluchtpunkt = Offset(w * 0.5, h * 0.4);
    c.drawRect(sr, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0A1624), Color(0xFF1C3140), Color(0xFF3A4038)]).createShader(sr));
    final z = math.Random(9);
    for (final seite in const [-1, 1]) {
      var x = 1.0;
      for (var i = 0; i < 5; i++) {
        final x2 = x * 0.66, hoch = 0.42 + z.nextDouble() * 0.12;
        Offset ort(double a, double y) => Offset(fluchtpunkt.dx + seite * a * w * 0.52, fluchtpunkt.dy + y * a * h * 0.62);
        final wand = Path()..addPolygon([ort(x, -hoch * 1.9), ort(x2, -hoch * 1.9), ort(x2, 0.42), ort(x, 0.42)], true);
        c.drawPath(wand, _p(Color.lerp(const Color(0xFF1A2229), const Color(0xFF34404A), i / 5 + z.nextDouble() * 0.12)!));
        for (var k = 0; k < 9; k++) {
          final a = x + (x2 - x) * (0.16 + 0.3 * (k % 3)), y = -hoch * 1.6 + (k ~/ 3) * 0.42;
          final an = z.nextDouble() < 0.3;
          c.drawPath(
            Path()..addPolygon([ort(a, y), ort(a + (x2 - x) * 0.14, y), ort(a + (x2 - x) * 0.14, y + 0.22), ort(a, y + 0.22)], true),
            _p(an ? const Color(0xFFFFCF7A) : const Color(0xFF10171C)),
          );
        }
        x = x2;
      }
    }
    // Das Pflaster mit den Schienen und dem Licht der Laternen.
    final gasse = Path()..addPolygon([Offset(w * 0.02, h * 0.68), fluchtpunkt + Offset(-w * 0.05, h * 0.035), fluchtpunkt + Offset(w * 0.05, h * 0.035), Offset(w * 0.98, h * 0.68)], true);
    c.drawPath(gasse, _p(schnee ? const Color(0xFF93A3AC) : const Color(0xFF38424A)));
    for (final x in const [-0.2, -0.08, 0.08, 0.2]) {
      c.drawLine(fluchtpunkt + Offset(x * w * 0.12, h * 0.035), Offset(w * (0.5 + x * 1.9), h * 0.7), _s(const Color(0x88C9B48A), 1.6));
    }
    for (final (x, y, r) in const [(0.27, 0.23, 1.0), (0.73, 0.23, 1.0), (0.385, 0.31, 0.55), (0.615, 0.31, 0.55)]) {
      final o = Offset(w * x, h * y);
      c
        ..drawLine(o, Offset(o.dx, h * (0.4 + 0.2 * r)), _s(const Color(0xFF0C1216), 3.4 * r))
        ..drawCircle(o, e * 0.11 * r, Paint()..shader = const RadialGradient(colors: [Color(0xCCFFD58A), Color(0x33FFC25A), Color(0x00FFC25A)], stops: [0, 0.3, 1]).createShader(Rect.fromCircle(center: o, radius: e * 0.11 * r)))
        ..drawCircle(o, e * 0.013 * r, _p(const Color(0xFFFFF4D2)));
    }
    if (schnee) {
      for (var i = 0; i < 130; i++) {
        c.drawCircle(Offset(z.nextDouble() * w, z.nextDouble() * h * 0.66), 0.8 + z.nextDouble() * 1.8, _p(Colors.white.withValues(alpha: 0.3 + 0.5 * z.nextDouble())));
      }
    }
    c
      ..drawPath(Path()..addPolygon([Offset(w * 0.12, 0), Offset(w * 0.3, 0), Offset(w * 0.16, h * 0.7), Offset(-w * 0.04, h * 0.7)], true), _p(const Color(0x0DFFFFFF)))
      ..restore()
      ..drawRRect(scheibe, _s(const Color(0xFF05080A), e * 0.016))
      ..drawLine(Offset(w * 0.5, h * 0.05), Offset(w * 0.5, h * 0.66), _s(const Color(0xFF0B1013), e * 0.012));
    // Armaturenbrett, dahinter das Skalenlicht des Empfängers.
    final brett = Rect.fromLTRB(0, h * 0.66, w, h);
    c.drawRect(brett, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF39474B), Color(0xFF141B1E)]).createShader(brett));
    final skala = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.5, h * 0.76), width: e * 0.42, height: e * 0.085), Radius.circular(e * 0.012));
    c
      ..drawRRect(skala.inflate(e * 0.012), _p(const Color(0xFF0A0F11)))
      ..drawRRect(skala, Paint()..shader = const LinearGradient(colors: [Color(0xFFE6B86A), Color(0xFFFFE6AE), Color(0xFFE6B86A)]).createShader(skala.outerRect));
    for (var i = 1; i < 24; i++) {
      final x = skala.left + skala.width * i / 24;
      c.drawLine(Offset(x, skala.top + e * 0.012), Offset(x, skala.top + e * (i % 4 == 0 ? 0.045 : 0.028)), _s(const Color(0xFF4A3216), 1.2));
    }
    c.drawLine(Offset(skala.left + skala.width * 0.36, skala.top + 2), Offset(skala.left + skala.width * 0.36, skala.bottom - 2), _s(const Color(0xFFC0301E), 2.4));
    for (final x in const [-0.3, 0.3]) {
      final o = Offset(w * 0.5 + x * e, h * 0.76);
      c
        ..drawCircle(o, e * 0.038, _p(const Color(0xFF080C0E)))
        ..drawCircle(o, e * 0.031, _p(const Color(0xFF5B676B)))
        ..drawLine(o, o + Offset(0, -e * 0.026), _s(const Color(0xFFFFE6AE), 2));
    }
    // Das Rad oben am Dach, an dem man dreht.
    final rad = Offset(w * 0.5, h * 0.015);
    c
      ..drawOval(Rect.fromCenter(center: rad, width: e * 0.34, height: e * 0.07), _s(const Color(0xFF0A0F11), e * 0.026))
      ..drawOval(Rect.fromCenter(center: rad, width: e * 0.34, height: e * 0.07), _s(const Color(0xFFC98A3E), e * 0.013));
  }

  /// Das Stiegenhaus im Dunkeln, in der Mitte die offene Tür.
  void _tuer(Canvas c, Size g) {
    final w = g.width, h = g.height, m = heim ?? Heim._zimmer;
    c.drawRect(Offset.zero & g, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1C2322), Color(0xFF2B3230)]).createShader(Offset.zero & g));
    // Ein Ölsockel bis zur halben Höhe, wie in jedem Wiener Stiegenhaus.
    c
      ..drawRect(Rect.fromLTRB(0, h * 0.44, w, h * 0.9), _p(const Color(0xFF27403A)))
      ..drawLine(Offset(0, h * 0.44), Offset(w, h * 0.44), _s(const Color(0xFF6E8A76), 2))
      ..drawRect(Rect.fromLTRB(0, h * 0.88, w, h), _p(const Color(0xFF1A1614)));
    for (var i = 0; i < 12; i++) {
      c.drawLine(Offset(w * (i - 1) / 9, h), Offset(w * (0.5 + (i - 5.5) / 13), h * 0.88), _s(const Color(0x22FFFFFF), 1));
    }
    final breit = math.min(w * 0.86, h * 1.25), t = Rect.fromLTRB(w / 2 - breit / 2, h * 0.03, w / 2 + breit / 2, h * 0.92);
    c
      ..drawRect(t.inflate(h * 0.035), _p(const Color(0xFF3B2A1E)))
      ..drawRect(t.inflate(h * 0.02), _p(const Color(0xFF6A4B32)))
      ..drawRect(t.inflate(h * 0.006), _p(const Color(0xFF241812)))
      ..save()
      ..clipRect(t);
    _zimmer(c, t, m);
    c.restore();
    // Licht fällt auf die Dielen heraus.
    c.drawPath(
      Path()..addPolygon([t.bottomLeft, t.bottomRight, Offset(t.right + w * 0.09, h), Offset(t.left - w * 0.09, h)], true),
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [m.licht.withValues(alpha: 0.5), m.licht.withValues(alpha: 0.08)]).createShader(Rect.fromLTRB(0, t.bottom, w, h)),
    );
  }

  void _zimmer(Canvas c, Rect t, Heim m) {
    // Ein hohes, schmales Bild auf dem Handy zeigt das Zimmer kleiner und die Decke höher.
    final e = math.min(t.height, t.width * 1.12), fuss = t.top + t.height * 0.76;
    c
      ..drawRect(t, _p(m.wand))
      ..drawRect(Rect.fromLTRB(t.left, fuss, t.right, t.bottom), _p(m.boden))
      ..drawLine(Offset(t.left, fuss), Offset(t.right, fuss), _s(Color.lerp(m.wand, Colors.black, 0.5)!, e * 0.012));
    if (m.schraege) {
      c
        ..drawPath(Path()..addPolygon([t.topLeft, Offset(t.left + t.width * 0.34, t.top), Offset(t.left, t.top + t.height * 0.5)], true), _p(Color.lerp(m.wand, Colors.black, 0.45)!))
        ..drawPath(Path()..addPolygon([t.topRight, Offset(t.right - t.width * 0.34, t.top), Offset(t.right, t.top + t.height * 0.5)], true), _p(Color.lerp(m.wand, Colors.black, 0.45)!));
    }
    if (m.rund) {
      for (var i = 1; i < 8; i++) {
        final y = t.top + t.height * 0.76 * i / 8;
        c.drawLine(Offset(t.left, y), Offset(t.right, y), _s(Color.lerp(m.wand, Colors.black, 0.3)!, 1.6));
      }
    }
    final mitte = Offset(t.center.dx, fuss - e * 0.46);
    c.drawRect(t, Paint()..shader = RadialGradient(colors: [m.licht.withValues(alpha: 0.5), m.licht.withValues(alpha: 0.12), const Color(0x59000000)], stops: const [0, 0.5, 1]).createShader(Rect.fromCircle(center: mitte, radius: t.width * 0.62)));
    for (final (ding, x, mass) in m.dinge) {
      c
        ..save()
        ..translate(t.left + t.width * x, fuss)
        ..scale(e * 0.1 * mass);
      _ding(c, ding);
      c.restore();
    }
  }

  /// Ein Möbel, das am Nullpunkt auf dem Boden steht. Zehn Einheiten sind die Höhe der Tür.
  static void _ding(Canvas c, String ding) {
    const holz = Color(0xFF7A4E2C), holzHell = Color(0xFF9C6A3E), holzDunkel = Color(0xFF452A18), messing = Color(0xFFD9A64E), papier = Color(0xFFE9DCBE), dunkel = Color(0xFF17191B);
    Rect r(double a, double b, double x, double y) => Rect.fromLTRB(a, b, x, y);
    void beine(double b, double h) {
      for (final x in [-b, b]) {
        c.drawRect(r(x - 0.11, -h, x + 0.11, 0.3), _p(holzDunkel));
      }
    }

    void tisch(double b, double h) {
      beine(b * 0.86, h);
      c
        ..drawRect(r(-b, -h - 0.25, b, -h), _p(holzHell))
        ..drawRect(r(-b * 0.94, -h, b * 0.94, -h + 0.45), _p(holz));
    }

    switch (ding) {
      case 'apparat':
        // Selbstgebauter Sender: Röhren, Spule, Mikrofon.
        tisch(1.7, 1.9);
        c.drawRect(r(-1.3, -3.3, 0.6, -2.15), _p(const Color(0xFF3A4448)));
        for (final x in const [-1.0, -0.55, -0.1]) {
          c
            ..drawCircle(Offset(x, -3.75), 0.42, _p(const Color(0x55FF9A3C)))
            ..drawRRect(RRect.fromRectAndRadius(r(x - 0.15, -4.05, x + 0.15, -3.3), const Radius.circular(0.15)), _p(const Color(0xFFFFC27A)));
        }
        c
          ..drawCircle(const Offset(-0.9, -2.7), 0.27, _p(messing))
          ..drawRect(r(-0.35, -3.0, 0.35, -2.45), _p(const Color(0xFFFFE6AE)))
          ..drawLine(const Offset(0, -2.5), const Offset(0.16, -2.95), _s(const Color(0xFFC0301E), 0.07))
          ..drawLine(const Offset(1.15, -2.15), const Offset(1.15, -3), _s(dunkel, 0.12))
          ..drawCircle(const Offset(1.15, -3.25), 0.34, _p(const Color(0xFFB9C2C7)))
          ..drawCircle(const Offset(1.15, -3.25), 0.34, _s(dunkel, 0.07));
      case 'lampe':
        c
          ..drawLine(const Offset(0, -30), const Offset(0, -6.6), _s(dunkel, 0.07))
          ..drawCircle(const Offset(0, -5.9), 1.5, _p(const Color(0x33FFE6AE)))
          ..drawPath(Path()..addPolygon(const [Offset(-0.25, -6.7), Offset(0.25, -6.7), Offset(1, -5.9), Offset(-1, -5.9)], true), _p(const Color(0xFF2F5A4E)))
          ..drawOval(r(-0.45, -6.1, 0.45, -5.6), _p(const Color(0xFFFFF4D2)));
      case 'luster':
        c.drawLine(const Offset(0, -30), const Offset(0, -6.8), _s(messing, 0.08));
        c.drawArc(r(-1.6, -7.6, 1.6, -5.6), 0.15, math.pi - 0.3, false, _s(messing, 0.13));
        for (final x in const [-1.55, -0.8, 0.0, 0.8, 1.55]) {
          final y = -5.6 - x.abs() * 0.55;
          c
            ..drawCircle(Offset(x, y - 0.55), 0.55, _p(const Color(0x44FFE6AE)))
            ..drawRect(r(x - 0.08, y - 0.5, x + 0.08, y), _p(papier))
            ..drawCircle(Offset(x, y - 0.62), 0.13, _p(const Color(0xFFFFF4D2)));
        }
      case 'leine':
        c
          ..drawLine(const Offset(-5, -7), const Offset(5, -6.4), _s(papier, 0.05))
          ..drawLine(const Offset(-5, -6.6), const Offset(5, -6), _s(const Color(0xFFC9803A), 0.06));
        for (final (x, f) in const [(-3.2, Color(0xFFC25A4A)), (-1.9, Color(0xFFD8CDB0)), (0.4, Color(0xFF5E86A0)), (3.1, Color(0xFFD8CDB0))]) {
          c.drawPath(Path()..addPolygon([Offset(x - 0.5, -6.75), Offset(x + 0.5, -6.68), Offset(x + 0.42, -5.2), Offset(x - 0.42, -5.25)], true), _p(f));
        }
      case 'luke':
        c
          ..drawRect(r(-0.95, -8, 0.95, -6.5), _p(holzDunkel))
          ..drawRect(r(-0.75, -7.8, 0.75, -6.7), _p(const Color(0xFF1C3A54)))
          ..drawCircle(const Offset(0.25, -7.35), 0.24, _p(const Color(0xFFFFF4D2)));
      case 'buecher':
        c.drawRect(r(-1.5, -6.2, 1.5, 0.2), _p(holzDunkel));
        final z = math.Random(4);
        for (var y = 0; y < 4; y++) {
          c.drawRect(r(-1.35, -6.05 + y * 1.55, 1.35, -4.65 + y * 1.55), _p(const Color(0xFF2A1A10)));
          for (var x = -1.3; x < 1.1; x += 0.27) {
            final hoch = 0.85 + z.nextDouble() * 0.45;
            c.drawRect(r(x, -4.65 + y * 1.55 - hoch, x + 0.23, -4.65 + y * 1.55), _p(const [Color(0xFF8E3B2E), Color(0xFF3F6A5E), Color(0xFFC29A4E), Color(0xFF3E5278), Color(0xFFD8CDB0)][z.nextInt(5)]));
          }
        }
      case 'spiegel':
        c
          ..drawOval(r(-1.1, -7, 1.1, -3), _p(messing))
          ..drawOval(r(-0.9, -6.8, 0.9, -3.2), _p(const Color(0xFFA9C2C4)))
          ..drawLine(const Offset(-0.35, -5.9), const Offset(0.35, -4.4), _s(const Color(0x99FFFFFF), 0.12));
      case 'fluegel':
        beine(1.6, 2);
        c
          ..drawPath(Path()..addPolygon(const [Offset(-1.7, -3.1), Offset(1.9, -6), Offset(1.9, -5.6), Offset(-1.5, -2.8)], true), _p(const Color(0xFF26201E)))
          ..drawRect(r(-2, -3.1, 2, -1.9), _p(const Color(0xFF14100F)))
          ..drawRect(r(-2.3, -2.3, -0.6, -2.0), _p(papier));
        for (var i = 0; i < 6; i++) {
          c.drawRect(r(-2.2 + i * 0.27, -2.3, -2.1 + i * 0.27, -2.12), _p(dunkel));
        }
        c.drawPath(Path()..addPolygon(const [Offset(-1.4, -3.1), Offset(-0.1, -3.1), Offset(-0.2, -4), Offset(-1.3, -4)], true), _p(papier));
      case 'ofen':
        c
          ..drawRect(r(-1.9, -5.4, 1.9, 0.3), _p(const Color(0xFF8E5A46)))
          ..drawRect(r(-1.5, -3.6, 1.5, -1.3), _p(dunkel))
          ..drawRect(r(-1.3, -3.3, 1.3, -1.5), Paint()..shader = const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xFFFFB03A), Color(0xFFB23418)]).createShader(r(-1.3, -3.3, 1.3, -1.5)));
        for (var y = 0; y < 5; y++) {
          c.drawLine(Offset(-1.9, -5.4 + y * 1.1), Offset(1.9, -5.4 + y * 1.1), _s(const Color(0x33000000), 0.05));
        }
      case 'brote':
        tisch(2, 2);
        for (final (x, y) in const [(-1.3, -2.55), (-0.3, -2.55), (0.7, -2.55), (1.5, -2.5), (-0.8, -3.1), (0.25, -3.1)]) {
          c
            ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 1.05, height: 0.66), _p(const Color(0xFFC98A3E)))
            ..drawLine(Offset(x - 0.2, y - 0.14), Offset(x + 0.2, y - 0.2), _s(const Color(0xFFF2D9A0), 0.08));
        }
      case 'stadtplan':
        c
          ..drawRect(r(-1.7, -6.8, 1.7, -3.2), _p(papier))
          ..drawLine(const Offset(-1.6, -4), const Offset(1.6, -6.2), _s(const Color(0xFF5E93A8), 0.2))
          ..drawLine(const Offset(-1.4, -6.4), const Offset(1.2, -3.5), _s(const Color(0xFFC0301E), 0.07))
          ..drawLine(const Offset(-1.5, -5), const Offset(1.6, -4.3), _s(const Color(0xFFC0301E), 0.07));
        for (final o in const [Offset(-0.6, -5.5), Offset(0.4, -4.55), Offset(0.9, -5.7)]) {
          c.drawCircle(o, 0.13, _p(const Color(0xFF2B1D16)));
        }
      case 'schrank':
        c
          ..drawRect(r(-1.4, -6, 1.4, 0.2), _p(holz))
          ..drawRect(r(-1.2, -5.7, -0.05, -0.2), _p(holzHell))
          ..drawRect(r(0.05, -5.7, 1.2, -0.2), _p(holzHell))
          ..drawCircle(const Offset(-0.2, -2.9), 0.1, _p(messing))
          ..drawCircle(const Offset(0.2, -2.9), 0.1, _p(messing));
      case 'bild':
        c
          ..drawRect(r(-1, -6.4, 1, -4.4), _p(messing))
          ..drawRect(r(-0.8, -6.2, 0.8, -4.6), _p(const Color(0xFF4A6E74)))
          ..drawPath(Path()..addPolygon(const [Offset(-0.8, -4.6), Offset(-0.1, -5.6), Offset(0.3, -5.1), Offset(0.5, -5.3), Offset(0.8, -4.6)], true), _p(const Color(0xFF2B4438)));
      case 'koffer':
        c
          ..drawRRect(RRect.fromRectAndRadius(r(-1.2, -1.7, 1.2, 0.1), const Radius.circular(0.2)), _p(const Color(0xFF9C5A34)))
          ..drawArc(r(-0.4, -2.1, 0.4, -1.3), math.pi, math.pi, false, _s(holzDunkel, 0.14))
          ..drawLine(const Offset(-0.7, -1.7), const Offset(-0.7, 0.1), _s(messing, 0.14))
          ..drawLine(const Offset(0.7, -1.7), const Offset(0.7, 0.1), _s(messing, 0.14));
      case 'stimmgabeln':
        c.drawRect(r(-1.6, -6.8, 1.6, -3.6), _p(holzDunkel));
        for (final (i, x) in const [-1.15, -0.55, 0.05, 0.65, 1.2].indexed) {
          final l = 2.4 - i * 0.28;
          c
            ..drawArc(r(x - 0.16, -6.4 + l - 0.32, x + 0.16, -6.4 + l), 0, math.pi, false, _s(const Color(0xFFC9D2D6), 0.09))
            ..drawLine(Offset(x - 0.16, -6.4), Offset(x - 0.16, -6.56 + l), _s(const Color(0xFFC9D2D6), 0.09))
            ..drawLine(Offset(x + 0.16, -6.4), Offset(x + 0.16, -6.56 + l), _s(const Color(0xFFC9D2D6), 0.09));
        }
      case 'bullauge':
        c
          ..drawCircle(const Offset(0, -5.4), 1.15, _p(messing))
          ..drawCircle(const Offset(0, -5.4), 0.9, _p(const Color(0xFF1C4A5E)))
          ..drawArc(r(-0.9, -6.3, 0.9, -4.5), 0.2, math.pi - 0.4, true, _p(const Color(0xFF0E2A38)))
          ..drawCircle(const Offset(0.35, -5.75), 0.16, _p(const Color(0xFFFFF4D2)));
      case 'steuerrad':
        const o = Offset(0, -4.9);
        for (var i = 0; i < 8; i++) {
          final v = Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4));
          c.drawLine(o, o + v * 1.75, _s(holzHell, 0.18));
        }
        c
          ..drawCircle(o, 1.25, _s(holzHell, 0.3))
          ..drawCircle(o, 0.32, _p(messing));
      case 'fenster':
        c
          ..drawRect(r(-1.4, -7, 1.4, -2.8), _p(const Color(0xFF15181C)))
          ..drawRect(r(-1.2, -6.8, -0.08, -3), _p(const Color(0xFF27435C)))
          ..drawRect(r(0.08, -6.8, 1.2, -3), _p(const Color(0xFF27435C)))
          ..drawPath(Path()..addPolygon(const [Offset(-1.7, -7.2), Offset(-0.7, -7.2), Offset(-1.3, -2.4), Offset(-1.7, -2.4)], true), _p(const Color(0xFF4A3C44)))
          ..drawPath(Path()..addPolygon(const [Offset(1.7, -7.2), Offset(0.9, -7.2), Offset(1.4, -2.4), Offset(1.7, -2.4)], true), _p(const Color(0xFF4A3C44)));
      case 'stuhl':
        beine(0.7, 1.7);
        c
          ..drawRect(r(-0.85, -1.9, 0.85, -1.6), _p(holzHell))
          ..drawRect(r(0.58, -4, 0.82, -1.7), _p(holz))
          ..drawRect(r(-0.82, -4, -0.58, -1.7), _p(holz))
          ..drawRect(r(-0.8, -3.9, 0.8, -3.3), _p(holzHell));
      case 'bandgeraet':
        tisch(1.8, 1.9);
        c.drawRRect(RRect.fromRectAndRadius(r(-1.5, -4.2, 1.5, -2.15), const Radius.circular(0.15)), _p(const Color(0xFF6E6A5E)));
        for (final x in const [-0.72, 0.72]) {
          c
            ..drawCircle(Offset(x, -3.4), 0.6, _p(dunkel))
            ..drawCircle(Offset(x, -3.4), 0.22, _p(const Color(0xFFB9C2C7)));
        }
        c.drawRect(r(-0.3, -2.6, 0.3, -2.35), _p(const Color(0xFFC0301E)));
      case 'riesenfenster':
        // Aus der Gondel über die Lichter der Stadt.
        c
          ..drawRect(r(-3.3, -5.6, 3.3, -1.7), _p(const Color(0xFF2B1612)))
          ..drawRect(r(-3.1, -5.4, 3.1, -1.9), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0E2036), Color(0xFF3A4A5A)]).createShader(r(-3.1, -5.4, 3.1, -1.9)));
        final z = math.Random(8);
        for (var i = 0; i < 70; i++) {
          c.drawCircle(Offset(-3 + z.nextDouble() * 6, -2 - z.nextDouble() * 1.4), 0.04 + z.nextDouble() * 0.05, _p(Color.lerp(const Color(0xFFFFD98C), const Color(0xFFFFFFFF), z.nextDouble())!));
        }
        for (final x in const [-1.05, 1.05]) {
          c.drawRect(r(x - 0.1, -5.5, x + 0.1, -1.8), _p(const Color(0xFF2B1612)));
        }
      case 'vermittlung':
        c.drawRect(r(-2.4, -5.4, 2.4, 0.2), _p(holzDunkel));
        c.drawRect(r(-2.2, -5.2, 2.2, -2.2), _p(const Color(0xFF2A2420)));
        for (var y = 0; y < 5; y++) {
          for (var x = 0; x < 13; x++) {
            c.drawCircle(Offset(-1.98 + x * 0.33, -4.9 + y * 0.55), 0.09, _p((x * 7 + y * 5) % 9 == 0 ? const Color(0xFFFFC25A) : const Color(0xFF8A8276)));
          }
        }
        for (final (a, b, f) in const [(-1.3, -0.3, Color(0xFFC0301E)), (0.35, 1.3, Color(0xFF5E93A8)), (-0.6, 0.7, Color(0xFFD9A64E))]) {
          c.drawPath(
            Path()
              ..moveTo(a, -3.8)
              ..quadraticBezierTo((a + b) / 2, -0.9, b, -3.25),
            _s(f, 0.1),
          );
        }
        c.drawRect(r(-2.5, -2.2, 2.5, -1.85), _p(holzHell));
      case 'uhr':
        c
          ..drawCircle(const Offset(0, -7), 0.85, _p(dunkel))
          ..drawCircle(const Offset(0, -7), 0.72, _p(papier))
          ..drawLine(const Offset(0, -7), const Offset(0.35, -7.05), _s(dunkel, 0.1))
          ..drawLine(const Offset(0, -7), const Offset(-0.05, -7.55), _s(dunkel, 0.07));
      case 'bett':
        c
          ..drawRect(r(-2, -3.2, -1.8, 0.2), _p(const Color(0xFFDDE3E3)))
          ..drawRect(r(1.8, -2.4, 2, 0.2), _p(const Color(0xFFDDE3E3)))
          ..drawRect(r(-1.9, -1.7, 1.9, -0.7), _p(const Color(0xFFF2F4F2)))
          ..drawRect(r(-0.8, -1.9, 1.9, -0.8), _p(const Color(0xFF7FA0A8)))
          ..drawRRect(RRect.fromRectAndRadius(r(-1.75, -2.2, -0.75, -1.6), const Radius.circular(0.2)), _p(Colors.white));
      case 'kaefig':
        c
          ..drawLine(const Offset(0, 0.2), const Offset(0, -3.2), _s(messing, 0.12))
          ..drawOval(r(-1, -3.5, 1, -3), _p(messing))
          ..drawOval(r(-0.38, -4.7, 0.32, -3.6), _p(const Color(0xFF4F9A54)))
          ..drawCircle(const Offset(0.05, -4.75), 0.32, _p(const Color(0xFFE0C23E)))
          ..drawCircle(const Offset(0.15, -4.8), 0.05, _p(dunkel))
          ..drawPath(Path()..addPolygon(const [Offset(0.32, -4.85), Offset(0.6, -4.65), Offset(0.3, -4.58)], true), _p(const Color(0xFFC0501E)));
        for (final x in const [-1.0, -0.6, -0.2, 0.2, 0.6, 1.0]) {
          c.drawPath(
            Path()
              ..moveTo(x, -3.25)
              ..quadraticBezierTo(x * 1.05, -5.4, 0, -6),
            _s(messing.withValues(alpha: 0.8), 0.05),
          );
        }
      case 'kisten':
        for (final (x, y) in const [(-0.9, 0.2), (0.9, 0.2), (0.0, -1.5)]) {
          c
            ..drawRect(r(x - 0.85, y - 1.65, x + 0.85, y), _p(holz))
            ..drawRect(r(x - 0.85, y - 1.65, x + 0.85, y), _s(holzDunkel, 0.12))
            ..drawLine(Offset(x - 0.8, y - 1.6), Offset(x + 0.8, y - 0.05), _s(holzDunkel, 0.12));
        }
        c.drawRect(r(-0.35, -2.6, 0.35, -2.2), _p(papier));
      case 'rinder':
        // Zwei Köpfe über einem Gatter.
        for (final (x, f) in const [(-1.2, Color(0xFF7A4A2E)), (1.1, Color(0xFFD8CDB0))]) {
          c
            ..drawOval(r(x - 0.75, -4.6, x + 0.75, -2.4), _p(f))
            ..drawOval(r(x - 0.5, -3.1, x + 0.5, -2.2), _p(const Color(0xFFE0B0A0)))
            ..drawOval(r(x - 1.35, -4.35, x - 0.6, -3.95), _p(f))
            ..drawOval(r(x + 0.6, -4.35, x + 1.35, -3.95), _p(f))
            ..drawArc(r(x - 0.75, -5.4, x + 0.75, -4.1), 0.2, math.pi - 0.4, false, _s(papier, 0.17))
            ..drawCircle(Offset(x - 0.32, -3.7), 0.1, _p(dunkel))
            ..drawCircle(Offset(x + 0.32, -3.7), 0.1, _p(dunkel));
        }
        for (final y in const [-2.3, -1.3]) {
          c.drawRect(r(-2.6, y, 2.6, y + 0.35), _p(holzHell));
        }
        for (final x in const [-2.4, 0.0, 2.4]) {
          c.drawRect(r(x - 0.15, -2.8, x + 0.15, 0.2), _p(holz));
        }
      case 'autorad':
        for (final y in const [-0.8, -2.1]) {
          c
            ..drawCircle(Offset(0, y), 0.95, _p(const Color(0xFF111315)))
            ..drawCircle(Offset(0, y), 0.42, _p(const Color(0xFF7C868A)));
        }
      case 'schreibmaschine':
        tisch(1.8, 2);
        c
          ..drawPath(Path()..addPolygon(const [Offset(-0.9, -2.25), Offset(0.9, -2.25), Offset(0.7, -3), Offset(-0.7, -3)], true), _p(const Color(0xFF23282A)))
          ..drawRect(r(-1, -3.3, 1, -3), _p(const Color(0xFF3C4548)))
          ..drawRect(r(-0.6, -4.4, 0.6, -3.15), _p(papier));
        for (var i = 0; i < 4; i++) {
          c.drawLine(Offset(-0.45, -4.2 + i * 0.25), Offset(i == 3 ? 0.1 : 0.45, -4.2 + i * 0.25), _s(const Color(0xFF6A6050), 0.05));
        }
      case 'buegel':
        c.drawLine(const Offset(-1.7, -6.3), const Offset(1.7, -6.3), _s(messing, 0.13));
        for (final (x, f) in const [(-1.1, Color(0xFFB04A6A)), (0.0, Color(0xFF3E5278)), (1.1, Color(0xFFC29A4E))]) {
          c.drawPath(Path()..addPolygon([Offset(x - 0.12, -6.2), Offset(x + 0.12, -6.2), Offset(x + 0.55, -5.7), Offset(x + 0.42, -2.4), Offset(x - 0.42, -2.4), Offset(x - 0.55, -5.7)], true), _p(f));
        }
      case 'herd':
        c
          ..drawRect(r(-1.5, -2.6, 1.5, 0.2), _p(const Color(0xFFDAD2BE)))
          ..drawRect(r(-1.6, -2.8, 1.6, -2.55), _p(dunkel))
          ..drawRect(r(-1, -1.7, 1, -0.4), _p(const Color(0xFFB9AE96)))
          ..drawOval(r(-0.95, -4.1, 0.45, -2.75), _p(const Color(0xFF5E86A0)))
          ..drawArc(r(-0.75, -4.7, 0.25, -3.6), math.pi, math.pi, false, _s(dunkel, 0.11))
          ..drawPath(Path()..addPolygon(const [Offset(0.35, -3.5), Offset(0.95, -4), Offset(0.4, -3.15)], true), _p(const Color(0xFF5E86A0)));
      case 'kuechentisch':
        // Zwei Häferl, zwei Sessel. Auf dem einen sitzt niemand.
        for (final x in const [-2.3, 2.3]) {
          c
            ..drawRect(r(x - 0.12 - (x > 0 ? -0.5 : 0.5), -3.6, x + 0.12 - (x > 0 ? -0.5 : 0.5), 0.3), _p(holz))
            ..drawRect(r(x - 0.7, -1.7, x + 0.7, -1.45), _p(holzHell))
            ..drawRect(r(x + (x > 0 ? -0.65 : 0.45), -1.5, x + (x > 0 ? -0.45 : 0.65), 0.3), _p(holz));
        }
        tisch(1.8, 2);
        for (final x in const [-0.9, 0.9]) {
          c
            ..drawRect(r(x - 0.26, -2.8, x + 0.26, -2.25), _p(const Color(0xFFF2EBD8)))
            ..drawCircle(Offset(x + 0.32, -2.52), 0.16, _s(const Color(0xFFF2EBD8), 0.08))
            ..drawLine(Offset(x - 0.26, -2.66), Offset(x + 0.26, -2.66), _s(const Color(0xFF5E86A0), 0.07));
        }
    }
  }

  @override
  bool shouldRepaint(BuehnenMaler a) => a.ort != ort || a.heim != heim || a.schnee != schnee;
}
