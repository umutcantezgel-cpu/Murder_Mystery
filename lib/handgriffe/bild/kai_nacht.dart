import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Der Kai in der längsten Nacht: vorn die sieben b von hinten, jede Hand hoch
/// mit einem Licht, dahinter schwarzes Wasser und ein Schiff, das hinausfährt.
class Kaibild {
  Kaibild(this.pixel, this.frei, double dichte) {
    final hoch = frei.height;
    horizont = frei.top + hoch * 0.4;
    kante = frei.top + hoch * (_quer ? 0.77 : 0.8);
    // Hochkant stehen sie in zwei Reihen.
    reihen = _quer ? 1 : 2;
    final n = 28 ~/ reihen, breite = math.min(pixel.width - 12, hoch * 2.4), schritt = breite / n;
    gross = schritt * 1.32;
    koepfe = [
      for (var i = 0; i < 28; i++)
        Offset(
          pixel.width / 2 + ((i % n) - (n - 1) / 2) * schritt + (reihen == 2 ? (i < n ? schritt * 0.22 : -schritt * 0.22) : 0),
          kante + gross * (reihen == 2 && i >= n ? 1.25 : 0.32) - ((i * 7) % 5) * gross * 0.07,
        ),
    ];
    schiffLang = _quer ? pixel.width * 0.42 : pixel.width * 0.8;
    grund = rastere(pixel * dichte, (c) {
      c.scale(dichte);
      _male(c);
    });
    kinderDunkel = _kinder(false);
    kinderHell = _kinder(true);
  }

  final Size pixel;
  final Rect frei;
  late final double horizont, kante, gross, schiffLang;
  late final int reihen;

  /// Wo jeder Kopf ist; darüber hält jede Hand ihr Licht.
  late final List<Offset> koepfe;
  late final ui.Image grund;
  late final ui.Picture kinderDunkel, kinderHell;

  bool get _quer => pixel.width > pixel.height;

  Offset lampe(int i) => koepfe[i].translate(gross * (i.isEven ? 0.3 : -0.3), -gross * (0.92 + (i * 5 % 4) * 0.05));

  void dispose() {
    grund.dispose();
    kinderDunkel.dispose();
    kinderHell.dispose();
  }

  void _male(Canvas c) {
    final w = pixel.width, s = Stift(c, 24);
    c.drawRect(Rect.fromLTRB(0, 0, w, horizont), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, horizont), const [Color(0xFF070B18), Color(0xFF17223D), Color(0xFF2E3A58)], const [0, 0.7, 1]));
    // Drüben: Speicher, Kräne und kleine Fenster.
    var x = -10.0;
    final u = frei.height * 0.02;
    while (x < w) {
      final b = s.z.zwischen(u * 2.6, u * 6), h = s.z.zwischen(u * 1.1, u * 3.4);
      c.drawRect(Rect.fromLTWH(x, horizont - h, b + 1, h), Paint()..color = Color.lerp(const Color(0xFF101728), const Color(0xFF1A2236), s.z.zwischen(0, 1))!);
      for (var i = 0; i < (b * h / (u * u) / 3).round(); i++) {
        c.drawRect(Rect.fromLTWH(x + s.z.zwischen(2, b - 3), horizont - s.z.zwischen(3, h), u * 0.12, u * 0.16), Paint()..color = const Color(0xFFFFD28A).withValues(alpha: s.z.zwischen(0.35, 0.9)));
      }
      x += b;
    }
    for (final k in const [0.14, 0.34, 0.86]) {
      final o = Offset(w * k, horizont), h = u * 7.5, p = Paint()..color = const Color(0xFF0D1422)..strokeWidth = u * 0.3;
      c
        ..drawLine(o.translate(-u * 1.1, 0), o.translate(-u * 0.5, -h), p)
        ..drawLine(o.translate(u * 1.1, 0), o.translate(u * 0.5, -h), p)
        ..drawLine(o.translate(-u * 2, -h * 0.92), o.translate(u * 5, -h * 1.24), p)
        ..drawLine(o.translate(u * 4.4, -h * 1.2), o.translate(u * 4.4, -h * 0.7), p..strokeWidth = u * 0.1)
        ..drawCircle(o.translate(u * 5, -h * 1.24), u * 0.16, Paint()..color = const Color(0xFFFF6A5A));
    }
    // Wasser mit langen Lichtern.
    final wasser = Rect.fromLTRB(0, horizont, w, kante + gross);
    c.drawRect(wasser, Paint()..shader = ui.Gradient.linear(wasser.topCenter, wasser.bottomCenter, const [Color(0xFF26324E), Color(0xFF101A2E), Color(0xFF0A1120)], const [0, 0.35, 1]));
    for (var i = 0; i < 150; i++) {
      final t = s.z.zwischen(0, 1), y = horizont + (kante - horizont) * t * t + 1, l = u * (0.6 + t * 3.4);
      final o = Offset(s.z.zwischen(0, w), y);
      c.drawLine(o, o.translate(l, 0), Paint()..color = (i % 6 == 0 ? const Color(0xFFFFCF8A) : const Color(0xFF8FA6CC)).withValues(alpha: 0.05 + 0.13 * s.z.zwischen(0, 1))..strokeWidth = 0.8 + t);
    }
    // Der Kai: eine Kante aus Stein mit Schnee.
    final kai = Rect.fromLTRB(0, kante + gross * 0.62, w, pixel.height);
    c
      ..drawRect(kai, Paint()..shader = ui.Gradient.linear(kai.topCenter, kai.bottomCenter, const [Color(0xFF55617C), Color(0xFF1C2233)]))
      ..drawRect(Rect.fromLTWH(0, kai.top - 3, w, 5), Paint()..color = const Color(0xFFB9C6DE));
    for (var i = 0; i < 60; i++) {
      final o = Offset(s.z.zwischen(0, w), s.z.zwischen(kai.top + 6, kai.bottom));
      c.drawOval(Rect.fromCenter(center: o, width: s.z.zwischen(4, 16), height: s.z.zwischen(1.5, 4)), Paint()..color = const Color(0x26FFFFFF));
    }
  }

  static const _jacken = [Color(0xFFB5423C), Color(0xFF2F6F8C), Color(0xFFD9A23B), Color(0xFF4D7A54), Color(0xFF6E4F8C), Color(0xFFC96A3A), Color(0xFF34507E), Color(0xFF8C3F5C)];
  static const _muetzen = [Color(0xFFE9C46A), Color(0xFFC0392B), Color(0xFF3E7CB1), Color(0xFFEDE4D3), Color(0xFF5E9C76), Color(0xFFDB7F67), Color(0xFF7B5EA7)];

  ui.Picture _kinder(bool hell) {
    final rec = ui.PictureRecorder(), c = Canvas(rec), s = Stift(c, 6);
    Color f(Color x) => hell ? Color.lerp(x, const Color(0xFFFFC978), 0.18)! : Color.lerp(x, const Color(0xFF0B1222), 0.62)!;
    for (var i = 0; i < 28; i++) {
      final o = koepfe[i], g = gross, jacke = f(_jacken[(i * 5 + i ~/ 8) % _jacken.length]), muetze = f(_muetzen[(i * 3 + i ~/ 7) % _muetzen.length]), links = i.isOdd;
      final hand = lampe(i).translate(0, g * 0.14), schulter = o.translate(links ? -g * 0.24 : g * 0.24, g * 0.44);
      s.linie(
        Path()
          ..moveTo(schulter.dx, schulter.dy)
          ..quadraticBezierTo(schulter.dx + (links ? -g * 0.16 : g * 0.16), o.dy, hand.dx, hand.dy),
        ton(jacke, -0.12),
        g * 0.17,
      );
      s
        ..kreis(hand, g * 0.075, f(const Color(0xFFE6BFA2)))
        ..koerper(
          Path()
            ..moveTo(o.dx - g * 0.24, o.dy + g * 0.3)
            ..quadraticBezierTo(o.dx, o.dy + g * 0.2, o.dx + g * 0.24, o.dy + g * 0.3)
            ..quadraticBezierTo(o.dx + g * 0.4, o.dy + g * 0.5, o.dx + g * 0.37, o.dy + g * 1.5)
            ..lineTo(o.dx - g * 0.37, o.dy + g * 1.5)
            ..quadraticBezierTo(o.dx - g * 0.4, o.dy + g * 0.5, o.dx - g * 0.24, o.dy + g * 0.3)
            ..close(),
          jacke,
          h: g * 0.03,
          kante: g * 0.012,
        )
        // Schal, dann der Kopf mit der Mütze; ein paar haben Zöpfe.
        ..koerper(eckPfad(o.translate(0, g * 0.27), g * 0.42, g * 0.13, g * 0.06), f(_muetzen[(i * 5 + 2) % _muetzen.length]), h: 0, kante: g * 0.01)
        ..koerper(kreisPfad(o, g * 0.23), f(i % 3 == 0 ? const Color(0xFF6B4426) : (i % 3 == 1 ? const Color(0xFFC9A26A) : const Color(0xFF2E221C))), h: 0, kante: g * 0.01);
      if (i % 4 == 1) {
        for (final d in const [-1.0, 1.0]) {
          s.strich(o.translate(d * g * 0.17, g * 0.12), o.translate(d * g * 0.21, g * 0.5), f(const Color(0xFFC9A26A)), g * 0.08);
        }
      }
      s
        ..koerper(
          Path()
            ..moveTo(o.dx - g * 0.25, o.dy + g * 0.04)
            ..quadraticBezierTo(o.dx - g * 0.24, o.dy - g * 0.3, o.dx, o.dy - g * 0.3)
            ..quadraticBezierTo(o.dx + g * 0.24, o.dy - g * 0.3, o.dx + g * 0.25, o.dy + g * 0.04)
            ..close(),
          muetze,
          h: 0,
          kante: g * 0.01,
        )
        ..strich(o.translate(-g * 0.22, g * 0.02), o.translate(g * 0.22, g * 0.02), ton(muetze, hell ? 0.2 : -0.1), g * 0.09)
        ..kreis(o.translate(0, -g * 0.33), g * 0.085, f(const Color(0xFFF6F3EA)));
      // Die Lampe selbst: ein kleines Gehäuse mit Glas.
      final l = lampe(i);
      s
        ..koerper(eckPfad(l, g * 0.17, g * 0.22, g * 0.04), hell ? const Color(0xFFFFE6A6) : const Color(0xFF3A3F4C), h: 0, kante: g * 0.012)
        ..strich(l.translate(-g * 0.09, -g * 0.12), l.translate(g * 0.09, -g * 0.12), const Color(0xFF20242E), g * 0.04);
    }
    return rec.endRecording();
  }

  /// Wo die Lampe auf der Brücke des Schiffs sitzt, wenn sein Bug bei [bug] ist.
  Offset schiffslampe(Offset bug) => bug.translate(-schiffLang * 0.735, -schiffLang * 0.262);

  /// Das Schiff von der Seite, der Bug zeigt nach rechts.
  static void schiff(Canvas c, Offset bug, double lang) {
    final s = Stift(c, 12), l = lang;
    Offset p(double x, double y) => bug.translate(-l * x, -l * y);
    final rumpf = Path()
      ..moveTo(bug.dx, bug.dy - l * 0.135)
      ..quadraticBezierTo(bug.dx - l * 0.05, bug.dy - l * 0.02, bug.dx - l * 0.075, bug.dy)
      ..lineTo(bug.dx - l * 0.95, bug.dy)
      ..quadraticBezierTo(bug.dx - l, bug.dy - l * 0.05, bug.dx - l, bug.dy - l * 0.115)
      ..lineTo(bug.dx - l * 0.14, bug.dy - l * 0.1)
      ..close();
    s.koerper(rumpf, const Color(0xFF22304E), h: 0, kante: l * 0.002);
    c
      ..save()
      ..clipPath(rumpf)
      ..drawRect(Rect.fromLTWH(bug.dx - l, bug.dy - l * 0.022, l, l * 0.03), Paint()..color = const Color(0xFF7A332C))
      ..drawRect(Rect.fromLTWH(bug.dx - l, bug.dy - l * 0.112, l, l * 0.007), Paint()..color = const Color(0xFFC9D1DE))
      ..restore();
    for (var i = 0; i < 15; i++) {
      s.kreis(p(0.2 + i * 0.05, 0.062), l * 0.0052, const Color(0xFFFFD78E));
    }
    // Aufbau hinten mit der Brücke, Schornstein, zwei Ladebäume.
    s
      ..koerper(Path()..addRect(Rect.fromPoints(p(0.93, 0.108), p(0.68, 0.19))), const Color(0xFF9AA4B8), h: 0, kante: l * 0.002)
      ..koerper(Path()..addRect(Rect.fromPoints(p(0.9, 0.19), p(0.7, 0.24))), const Color(0xFFB4BCCB), h: 0, kante: l * 0.002)
      ..koerper(Path()..addRect(Rect.fromPoints(p(0.88, 0.24), p(0.72, 0.262))), const Color(0xFF8B95A9), h: 0, kante: l * 0.002)
      ..koerper(Path()..addPolygon([p(0.88, 0.24), p(0.8, 0.24), p(0.81, 0.33), p(0.87, 0.33)], true), const Color(0xFF8E4A35), h: 0, kante: l * 0.002)
      ..strich(p(0.815, 0.305), p(0.865, 0.305), const Color(0xFFE3D9C4), l * 0.014);
    for (var i = 0; i < 7; i++) {
      c
        ..drawRect(Rect.fromCenter(center: p(0.715 + i * 0.027, 0.218), width: l * 0.017, height: l * 0.018), Paint()..color = const Color(0xFFFFE0A0))
        ..drawRect(Rect.fromCenter(center: p(0.7 + i * 0.034, 0.15), width: l * 0.013, height: l * 0.015), Paint()..color = i % 3 == 1 ? const Color(0xFF59657E) : const Color(0xFFFFD78E));
    }
    for (final x in const [0.24, 0.5]) {
      s
        ..strich(p(x, 0.1), p(x, 0.3), const Color(0xFF6B7690), l * 0.008)
        ..strich(p(x, 0.13), p(x + 0.12, 0.25), const Color(0xFF56617A), l * 0.005)
        ..strich(p(x, 0.13), p(x - 0.1, 0.24), const Color(0xFF56617A), l * 0.005)
        ..strich(p(x, 0.3), p(x + 0.12, 0.25), const Color(0x886B7690), l * 0.002)
        ..strich(p(x, 0.3), p(x - 0.1, 0.24), const Color(0x886B7690), l * 0.002);
      c.drawCircle(p(x, 0.305), l * 0.02, Paint()..shader = ui.Gradient.radial(p(x, 0.305), l * 0.02, const [Color(0xCCFFF3D0), Color(0x00FFE9B0)]));
    }
  }
}
