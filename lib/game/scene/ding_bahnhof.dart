part of 'ding_painter.dart';

/// Einrichtung des Bergbahnhofs: Hebelbank, Rollenbahn, Frachtwaage, der Kasten
/// für den Kontrabass und die Seilbahn mit Rad und Gondel.
extension _Bahnhof on DingPainter {
  bool bahnhof(IsoPen pen, PropDef p) {
    switch (p.gestalt) {
      case 'hebelbank':
        _hebelbank(pen, p.x.isEven);
      case 'rollenbahn':
        _rollenbahn(pen);
      case 'frachtwaage':
        _frachtwaage(pen);
      case 'basskasten':
        _basskasten(pen);
      case 'seilrad':
        _seilrad(pen);
      case 'gondel':
        _gondel(pen);
      case 'mikrofonpult':
        _schreibtisch(pen);
        _tischmikrofon(pen);
      default:
        return false;
    }
    return true;
  }

  static const _eisen = Color(0xFF3C4248), _rotLack = Color(0xFFB03A32), _blauLack = Color(0xFF2F5F8C);

  /// Vier Stellhebel auf einem Eisenbock. Einer steht anders als die übrigen.
  void _hebelbank(IsoPen pen, bool links) {
    final c = pen.c;
    pen.box(0, 0.3, 1, 0.74, 0, 0.12, shade(_eisen, -0.2));
    pen.box(0, 0.34, 1, 0.7, 0.12, 0.42, _eisen, edge: withAlpha(shade(_eisen, 0.5), 0.5));
    for (var i = 0; i < 4; i++) {
      final u = 0.14 + i * 0.24, umgelegt = links ? i == 1 : i == 3;
      final fuss = pen.p(u, 0.52, 0.4), kopf = pen.p(u, umgelegt ? 0.86 : 0.36, umgelegt ? 0.9 : 1.06);
      final lack = (i + (links ? 0 : 1)).isEven ? _rotLack : _blauLack;
      // Schlitz, Stange, Griff und Emailleschild.
      c
        ..drawLine(pen.p(u, 0.38, 0.422), pen.p(u, 0.66, 0.422), pen.stroke(DingPainter._dunkel, 2.4))
        ..drawLine(fuss, Offset.lerp(fuss, kopf, 0.72)!, pen.stroke(shade(lack, -0.35), 3.4))
        ..drawLine(fuss.translate(-0.6, 0), Offset.lerp(fuss, kopf, 0.72)!.translate(-0.6, 0), pen.stroke(lack, 2))
        ..drawLine(Offset.lerp(fuss, kopf, 0.72)!, kopf, pen.stroke(DingPainter._chrom, 3))
        ..drawCircle(kopf, 2, pen.fill(shade(DingPainter._chrom, 0.3)));
      pen.frontRect(u - 0.07, u + 0.07, 0.2, 0.32, 0.705, pen.fill(DingPainter._weissBlech));
      c.drawLine(pen.p(u - 0.04, 0.706, 0.26), pen.p(u + 0.04, 0.706, 0.26), pen.stroke(_eisen, 0.8));
    }
  }

  /// Schräge Rollenbahn: Hinten liegt sie tiefer als vorn.
  void _rollenbahn(IsoPen pen) {
    final c = pen.c;
    double z(double v) => 0.26 + 0.2 * v;
    for (final u in const [0.1, 0.9]) {
      for (final v in const [0.06, 0.94]) {
        c.drawLine(pen.p(u, v, 0), pen.p(u, v, z(v)), pen.stroke(shade(_eisen, -0.1), 2.6));
      }
    }
    for (var i = 0; i < 9; i++) {
      final v = 0.06 + i * 0.11;
      c
        ..drawLine(pen.p(0.12, v, z(v)), pen.p(0.88, v, z(v)), pen.stroke(const Color(0xFF5E676F), 4.2))
        ..drawLine(pen.p(0.12, v, z(v)).translate(0, -1.1), pen.p(0.88, v, z(v)).translate(0, -1.1), pen.stroke(const Color(0xFFD5DCE2), 1.2));
    }
    for (final u in const [0.1, 0.9]) {
      c
        ..drawLine(pen.p(u, 0, z(0)), pen.p(u, 1, z(1)), pen.stroke(_eisen, 3.6))
        ..drawLine(pen.p(u, 0, z(0) + 0.03), pen.p(u, 1, z(1) + 0.03), pen.stroke(shade(_eisen, 0.35), 1));
    }
  }

  /// Plattformwaage mit rundem Zifferblatt.
  void _frachtwaage(IsoPen pen) {
    final c = pen.c;
    pen.box(0.04, 0.3, 0.96, 0.98, 0, 0.1, _eisen, top: shade(_eisen, 0.2), edge: withAlpha(DingPainter._white, 0.2));
    for (var i = 1; i < 6; i++) {
      final u = 0.04 + 0.92 * i / 6;
      c.drawLine(pen.p(u, 0.32, 0.101), pen.p(u, 0.96, 0.101), pen.stroke(withAlpha(DingPainter._black, 0.3), 0.8));
    }
    const lack = Color(0xFF3F6B57);
    pen.box(0.38, 0.12, 0.62, 0.3, 0, 0.86, lack, edge: withAlpha(shade(lack, 0.5), 0.5));
    pen.onFront(0.31, () {
      const m = Offset(0.5, 1.02);
      c
        ..drawCircle(m, 0.27, Paint()..color = shade(lack, -0.3))
        ..drawCircle(m, 0.235, Paint()..color = DingPainter._papier)
        ..drawCircle(m, 0.235, _strich(DingPainter._brass, 0.022));
      for (var i = 0; i < 12; i++) {
        final r = Offset.fromDirection(i * math.pi / 6);
        c.drawLine(m + r * 0.18, m + r * 0.215, _strich(DingPainter._dunkel, 0.012));
      }
      c
        ..drawLine(m, m + const Offset(0.02, 0.17), _strich(_rotLack, 0.02))
        ..drawCircle(m, 0.022, Paint()..color = DingPainter._dunkel);
    });
  }

  /// Der Kasten eines Kontrabasses lehnt an der Wand, größer als ein Mensch.
  void _basskasten(IsoPen pen) {
    final c = pen.c;
    const haut = Color(0xFF2C2A30);
    weicherFleck(c, pen.p(0.5, 0.6, 0), 24, 11, 0, DingPainter._black, 0.4);
    Path umriss(double r) => Path()
      ..moveTo(0.5 - r * 0.9, 0.03)
      ..cubicTo(0.5 - r * 1.35, 0.2, 0.5 - r * 1.2, 0.62, 0.5 - r * 0.78, 0.74)
      ..cubicTo(0.5 - r * 1.05, 0.86, 0.5 - r * 0.9, 1.1, 0.5 - r * 0.3, 1.2)
      ..lineTo(0.5 - r * 0.24, 1.66)
      ..quadraticBezierTo(0.5, 1.78, 0.5 + r * 0.24, 1.66)
      ..lineTo(0.5 + r * 0.3, 1.2)
      ..cubicTo(0.5 + r * 0.9, 1.1, 0.5 + r * 1.05, 0.86, 0.5 + r * 0.78, 0.74)
      ..cubicTo(0.5 + r * 1.2, 0.62, 0.5 + r * 1.35, 0.2, 0.5 + r * 0.9, 0.03)
      ..close();
    for (var i = 0; i < 6; i++) {
      pen.onFront(0.22 + i * 0.05, () => c.drawPath(umriss(0.4), Paint()..color = shade(haut, i == 5 ? 0 : -0.35)));
    }
    pen.onFront(0.48, () {
      c
        ..drawPath(umriss(0.4), Paint()..shader = Gradient.linear(const Offset(0.1, 1.6), const Offset(0.9, 0.1), [shade(haut, 0.42), haut, shade(haut, -0.3)], const [0, 0.45, 1]))
        ..drawPath(umriss(0.4), _strich(shade(haut, 0.55), 0.016))
        ..drawPath(umriss(0.33), _strich(withAlpha(DingPainter._black, 0.45), 0.012));
      // Schnallen, ein Aufkleber und ein Luftloch, das dort nicht hingehört.
      for (final o in const [Offset(0.11, 0.42), Offset(0.89, 0.42), Offset(0.2, 0.98), Offset(0.8, 0.98), Offset(0.62, 1.45)]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 0.08, height: 0.06), const Radius.circular(0.012)), Paint()..color = DingPainter._brass);
      }
      c.save();
      c.translate(0.42, 0.4);
      c.rotate(0.18);
      c.drawRRect(_rund(-0.12, -0.08, 0.12, 0.08, 0.015), Paint()..color = const Color(0xFFD8B65C));
      c.drawCircle(Offset.zero, 0.05, Paint()..color = _rotLack);
      c.restore();
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(0.56 + i * 0.05, 0.86), 0.014, Paint()..color = DingPainter._black);
      }
    });
  }

  /// Umlenkrad mit Speichen, halb im Mauerschlitz, darüber laufen die Seile.
  void _seilrad(IsoPen pen) {
    final c = pen.c;
    for (final u in const [0.12, 0.76]) {
      pen.box(u, 0.1, u + 0.12, 0.62, 0, 0.92, shade(_eisen, -0.1), edge: withAlpha(shade(_eisen, 0.5), 0.4));
    }
    pen.onFront(0.4, () {
      const m = Offset(0.5, 0.94);
      const lack = Color(0xFF8A3B2E);
      c
        ..drawCircle(m.translate(-0.05, 0.02), 0.62, _strich(shade(lack, -0.55), 0.1))
        ..drawCircle(m, 0.62, _strich(shade(lack, -0.3), 0.115))
        ..drawCircle(m, 0.63, _strich(lack, 0.07))
        ..drawCircle(m, 0.67, _strich(const Color(0xFF9AA4AD), 0.022));
      for (var i = 0; i < 8; i++) {
        final r = Offset.fromDirection(i * math.pi / 4 + 0.22);
        c
          ..drawLine(m + r * 0.1, m + r * 0.58, _strich(shade(lack, -0.35), 0.075))
          ..drawLine(m + r * 0.1, m + r * 0.58, _strich(shade(lack, 0.08), 0.04));
      }
      c
        ..drawCircle(m, 0.14, Paint()..color = _eisen)
        ..drawCircle(m, 0.09, Paint()..color = DingPainter._brass)
        ..drawCircle(m, 0.035, Paint()..color = DingPainter._dunkel);
    });
  }

  /// Gondel aus genietetem Blech, an zwei Bügeln am Seil.
  void _gondel(IsoPen pen) {
    final c = pen.c;
    const blech = Color(0xFF5B7C8C);
    weicherFleck(c, pen.p(0.5, 0.5, 0), 27, 13, 0, DingPainter._black, 0.42);
    final o = pen.p(0.5, 0.5, 1.5);
    pen.box(0.06, 0.12, 0.94, 0.88, 0.2, 0.3, shade(blech, -0.35));
    pen.box(0.04, 0.1, 0.96, 0.9, 0.3, 0.74, blech, top: const Color(0xFF20262B), edge: withAlpha(shade(blech, 0.6), 0.6));
    pen.topRect(0.1, 0.16, 0.9, 0.84, 0.742, pen.fill(const Color(0xFF171B1F)));
    for (final z in const [0.36, 0.68]) {
      for (var i = 0; i < 7; i++) {
        c.drawCircle(pen.p(0.1 + i * 0.133, 0.9, z), 0.8, pen.fill(shade(blech, 0.45)));
      }
    }
    pen.frontRect(0.36, 0.64, 0.42, 0.62, 0.905, pen.fill(DingPainter._weissBlech));
    c.drawLine(pen.p(0.42, 0.906, 0.52), pen.p(0.58, 0.906, 0.52), pen.stroke(_eisen, 1.2));
    for (final (u, v) in const [(0.08, 0.14), (0.92, 0.14), (0.08, 0.86), (0.92, 0.86)]) {
      c.drawLine(pen.p(u, v, 0.74), o, pen.stroke(v < 0.5 ? shade(_eisen, -0.2) : _eisen, 2));
    }
    c
      ..drawLine(pen.p(0.5, -0.1, 1.56), pen.p(0.5, 1.1, 1.44), pen.stroke(const Color(0xFF9AA4AD), 1.4))
      ..drawCircle(o, 4.2, pen.fill(DingPainter._dunkel))
      ..drawCircle(o, 2.6, pen.fill(DingPainter._brass));
  }

  /// Tischmikrofon mit rundem Kopf und roter Lampe.
  void _tischmikrofon(IsoPen pen) {
    final c = pen.c;
    pen.cylinder(0.5, 0.5, 0.11, 0.5, 0.54, _eisen);
    c.drawLine(pen.p(0.5, 0.5, 0.54), pen.p(0.5, 0.5, 0.78), pen.stroke(DingPainter._chrom, 2));
    final o = pen.p(0.5, 0.5, 0.86);
    c
      ..drawCircle(o, 6, pen.fill(DingPainter._dunkel))
      ..drawCircle(o, 4.8, pen.fill(DingPainter._chrom));
    for (var i = -2; i <= 2; i++) {
      c.drawLine(o.translate(-4, i * 1.7), o.translate(4, i * 1.7), pen.stroke(withAlpha(DingPainter._dunkel, 0.6), 0.7));
    }
    c.drawCircle(pen.p(0.66, 0.62, 0.52), 1.8, pen.fill(_rotLack));
    pen.topRect(0.12, 0.3, 0.36, 0.66, 0.503, pen.fill(DingPainter._papier));
  }
}
