import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';

/// Was an der Tür im ersten Stock gerade geschieht. Der Maler hört darauf.
class Tuerstand extends ChangeNotifier {
  double zeit = 0;

  /// So oft hat es geläutet, und wann zuletzt.
  int gelaeutet = 0;
  double zuletzt = -9;

  /// Marlies kommt hinter dem Milchglas näher (0 bis 1), dann geht die Tür auf (0 bis 1).
  double naeher = 0, offen = 0;
  bool kommt = false, geht = false;

  void laeute() {
    if (gelaeutet >= 2) return;
    gelaeutet++;
    zuletzt = zeit;
    notifyListeners();
  }

  void vor(double s) {
    zeit += s;
    if (kommt) naeher = math.min(1, naeher + s / 5.5);
    if (geht) offen = math.min(1, offen + s / 2.6);
    notifyListeners();
  }
}

/// Die Tür der Detektei von Nahem: Milchglas, ein Messingschild, daneben der Klingelknopf.
/// Eine Einheit ist ein Hundertstel der kürzeren Seite; die Tür steht mittig.
class Tuermaler extends CustomPainter {
  Tuermaler(this.stand, {required this.schild, required this.faden}) : super(repaint: stand);

  final Tuerstand stand;

  /// Was auf dem Schild steht, Zeile für Zeile.
  final List<String> schild;
  final Color faden;

  static const _holz = Color(0xFF21382F), _rahmen = Color(0xFF16261F), _messing = Color(0xFFC99C48), _wand = Color(0xFF3B2A2A);

  /// So groß ist eine Einheit, und hier steht die Mitte der Tür.
  static (double, Offset) lage(Size s) {
    final schmal = s.width < s.height;
    final e = schmal ? s.width / 92 : s.height / 100;
    return (e, schmal ? Offset(s.width * 0.42, s.height * 0.36) : Offset(s.width * 0.5, s.height * 0.36));
  }

  /// Der Klingelknopf auf dem Schirm.
  static Rect knopf(Size s) {
    final (e, m) = lage(s);
    return Rect.fromCircle(center: m + const Offset(39, 24) * e, radius: 7 * e);
  }

  @override
  void paint(Canvas c, Size s) {
    final (e, m) = lage(s);
    final b = s.width / e, h = s.height / e, t = stand.zeit;
    final seitLaeuten = t - stand.zuletzt, bebt = seitLaeuten < 0.9 ? math.sin(seitLaeuten * 70) * 0.22 * (1 - seitLaeuten / 0.9) : 0.0;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate(m.dx, m.dy)
      ..scale(e);
    final alles = Rect.fromLTRB(-b, -h, b, h), auf = Curves.easeInOutCubic.transform(stand.offen);

    // Treppenhaus: Tapete in Streifen, eine Holzleiste, von links fällt Licht aus einem hohen Fenster.
    c.drawRect(alles, Paint()..color = _wand);
    final streif = Paint()..color = const Color(0xFF442F2E);
    for (var x = -132.0; x < 132; x += 12) {
      c.drawRect(Rect.fromLTRB(x, -h, x + 6, h), streif);
    }
    c
      ..drawRect(Rect.fromLTRB(-b, 46, b, h), Paint()..color = const Color(0xFF2A1C1C))
      ..drawRect(Rect.fromLTRB(-b, 44, b, 46.4), Paint()..color = const Color(0xFF5B3B30));
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(const Offset(0, -6), 92, [const Color(0xFFF2C46B).withValues(alpha: 0.16 + 0.1 * auf), const Color(0x00F2C46B), const Color(0x8C0B0A10)], const [0, 0.5, 1]));

    // Der rote Faden kommt die Treppe herauf und verschwindet unter der Tür.
    final weg = Path()
      ..moveTo(-b, 88)
      ..cubicTo(-70, 70, -52, 96, -34, 80)
      ..cubicTo(-22, 70, -12, 84, 0, 70);

    // Rahmen und Tür.
    const tuer = Rect.fromLTRB(-28, -58, 28, 72);
    c
      ..drawRect(tuer.inflate(5), Paint()..color = _rahmen)
      ..drawRect(tuer.inflate(3.6), Paint()..color = const Color(0xFF2C463B))
      ..drawRect(tuer, Paint()..color = const Color(0xFFFFE7B4));
    if (auf > 0) _drinnen(c, tuer);
    c
      ..save()
      ..translate(tuer.left, 0);
    // Die Tür geht nach innen auf: Sie wird schmaler, der Lichtspalt breiter.
    c
      ..scale(1 - 0.86 * auf, 1)
      ..translate(-tuer.left, 0)
      ..drawRect(tuer, Paint()..color = _holz);
    const glas = Rect.fromLTRB(-21, -50, 21, 12);
    c
      ..drawRect(glas.inflate(2), Paint()..color = const Color(0xFF182B23))
      ..save()
      ..clipRect(glas)
      ..drawRect(glas, Paint()..shader = ui.Gradient.radial(const Offset(2, -24), 52, const [Color(0xFFF6D793), Color(0xFFC08F4E), Color(0xFF6E4A30)], const [0, 0.55, 1]));
    _schatten(c, stand.naeher, t);
    // Geriffeltes Glas.
    final riffel = Paint()
      ..strokeWidth = 0.35
      ..color = const Color(0x2EFFFFFF);
    for (var x = -20.0; x < 21; x += 2.6) {
      c.drawLine(Offset(x, -50), Offset(x, 12), riffel);
    }
    c
      ..drawPath(
        Path()
          ..moveTo(-21, -22)
          ..lineTo(3, -50)
          ..lineTo(10, -50)
          ..lineTo(-21, -13)
          ..close(),
        Paint()..color = const Color(0x1FFFFFFF),
      )
      ..restore();
    // Kassetten und Klinke.
    for (final r in const [Rect.fromLTRB(-21, 34, -2, 66), Rect.fromLTRB(2, 34, 21, 66)]) {
      c
        ..drawRect(r, Paint()..color = const Color(0xFF182B23))
        ..drawRect(r.deflate(1.6), Paint()..color = const Color(0xFF274338));
    }
    c
      ..drawRRect(RRect.fromLTRBR(20.4, 18, 25, 31, const Radius.circular(1.6)), Paint()..color = const Color(0xFF9A7432))
      ..drawRRect(RRect.fromLTRBR(12.6, 21.4, 24, 24.2, const Radius.circular(1.4)), Paint()..color = _messing)
      ..drawCircle(const Offset(22.8, 28.2), 0.8, Paint()..color = const Color(0xFF2A1D0C));
    _messingschild(c, Offset(bebt, 0));
    c.restore();

    _klingel(c, bebt, seitLaeuten);
    c
      ..drawPath(
        weg.shift(const Offset(0.3, 0.8)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = const Color(0x80000000),
      )
      ..drawPath(
        weg,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..strokeCap = StrokeCap.round
          ..color = faden,
      );
    // Zuletzt füllt das Licht alles.
    if (auf > 0) {
      final licht = Path()
        ..moveTo(tuer.left + 56 * 0.14, tuer.top)
        ..lineTo(tuer.right, tuer.top)
        ..lineTo(tuer.right + 70 * auf, h)
        ..lineTo(tuer.left - 60 * auf, h)
        ..close();
      c.drawPath(licht, Paint()..shader = ui.Gradient.linear(const Offset(0, -58), Offset(0, h * 0.8), [const Color(0xFFFFE7B4).withValues(alpha: 0.3 * auf), const Color(0x00FFE7B4)]));
      final hell = ((stand.offen - 0.62) / 0.38).clamp(0.0, 1.0);
      if (hell > 0) c.drawRect(alles, Paint()..color = const Color(0xFFFFF1D2).withValues(alpha: hell));
    }
    c.restore();
  }

  /// Marlies hinter dem Milchglas: erst ein kleiner Fleck, dann unverkennbar ein Dutt.
  static void _schatten(Canvas c, double naeher, double t) {
    if (naeher <= 0) return;
    final g = 0.42 + 0.58 * Curves.easeOut.transform(naeher), geht = naeher < 1 ? math.sin(t * 6.5) * 0.8 : 0.0;
    c
      ..save()
      ..translate(2 + (1 - naeher) * 9, 13 + geht.abs() * -0.6)
      ..scale(g);
    // Drei Lagen übereinander sind so gut wie weichgezeichnet und kosten fast nichts.
    for (final (w, a) in const [(1.9, 0.18), (0.9, 0.3), (0.0, 0.5)]) {
      // Dutt, Kopf, Hals mit Kragen, abfallende Schultern, schmale Taille: eine kleine, sehr gerade Dame.
      c.drawPath(
        Path()
          ..addOval(Rect.fromCenter(center: const Offset(1.6, -43.6), width: 7.4 + 2 * w, height: 6.2 + 2 * w))
          ..addOval(Rect.fromCenter(center: const Offset(0, -35), width: 11.8 + 2 * w, height: 13.6 + 2 * w))
          ..addPath(
            Path()
              ..moveTo(-2.6 - w, -30)
              ..lineTo(2.6 + w, -30)
              ..cubicTo(2.8 + w, -26.5, 4 + w, -25.4 - w * 0.5, 7 + w * 0.8, -24.2 - w * 0.8)
              ..cubicTo(11 + w, -22.6 - w * 0.6, 12.2 + w, -19, 12.4 + w, -14)
              ..cubicTo(12.8 + w, -6, 12.2 + w, 2, 11.4 + w, 10)
              ..lineTo(12.6 + w, 30)
              ..lineTo(-12.6 - w, 30)
              ..lineTo(-11.4 - w, 10)
              ..cubicTo(-12.2 - w, 2, -12.8 - w, -6, -12.4 - w, -14)
              ..cubicTo(-12.2 - w, -19, -11 - w, -22.6 - w * 0.6, -7 - w * 0.8, -24.2 - w * 0.8)
              ..cubicTo(-4 - w, -25.4 - w * 0.5, -2.8 - w, -26.5, -2.6 - w, -30)
              ..close(),
            Offset.zero,
          ),
        Paint()..color = const Color(0xFF2B1A17).withValues(alpha: a * (0.35 + 0.65 * naeher)),
      );
    }
    c.restore();
  }

  /// Was man durch den Spalt sieht: ein warmer Flur mit Garderobe.
  static void _drinnen(Canvas c, Rect tuer) {
    c
      ..drawRect(tuer, Paint()..shader = ui.Gradient.radial(const Offset(8, -20), 70, const [Color(0xFFFFF3D6), Color(0xFFF2C46B), Color(0xFFB5743C)], const [0, 0.5, 1]))
      ..drawRect(Rect.fromLTRB(tuer.left, 48, tuer.right, tuer.bottom), Paint()..color = const Color(0xFF8A4A34))
      ..drawRect(const Rect.fromLTRB(18, -30, 19.4, 52), Paint()..color = const Color(0xFF6E4427))
      ..drawPath(
        Path()
          ..moveTo(15.4, -26)
          ..quadraticBezierTo(18.7, -28, 22, -26)
          ..cubicTo(24.4, -24, 24.6, -12, 24.8, 14)
          ..quadraticBezierTo(18.7, 16.4, 12.6, 14)
          ..cubicTo(12.8, -12, 13, -24, 15.4, -26)
          ..close(),
        Paint()..color = const Color(0xFF6F3A3A),
      )
      ..drawLine(const Offset(18.7, -26), const Offset(18.7, 14), Paint()
        ..strokeWidth = 0.5
        ..color = const Color(0xFF4E2626))
      ..drawOval(const Rect.fromLTRB(12.4, -33, 25, -30.6), Paint()..color = const Color(0xFF4A2F22))
      ..drawRRect(RRect.fromLTRBR(15, -37, 22.4, -31.6, const Radius.circular(2.4)), Paint()..color = const Color(0xFF4A2F22));
  }

  void _messingschild(Canvas c, Offset d) {
    const r = Rect.fromLTRB(-20, 15.4, 17, 31);
    c
      ..save()
      ..translate(d.dx, d.dy)
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.4, 0.7)), const Radius.circular(0.8)), Paint()..color = const Color(0x80000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFE3C07A), Color(0xFFB88A3A), Color(0xFFD9B266)], const [0, 0.55, 1]))
      ..drawRRect(
        RRect.fromRectAndRadius(r.deflate(1), const Radius.circular(0.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.22
          ..color = const Color(0xFF6A4A18),
      );
    for (final p in [r.topLeft + const Offset(1.9, 1.9), r.topRight + const Offset(-1.9, 1.9), r.bottomLeft + const Offset(1.9, -1.9), r.bottomRight + const Offset(-1.9, -1.9)]) {
      c.drawCircle(p, 0.5, Paint()..color = const Color(0xFF7A5722));
    }
    var y = r.top + 2.6;
    for (final (i, z) in schild.take(3).indexed) {
      final t = TextPainter(
        text: TextSpan(text: i == 0 ? z.toUpperCase() : z, style: TextStyle(fontFamily: i == 0 ? MSchriftFamilie.titel : MSchriftFamilie.erzaehlung, fontSize: i == 0 ? 4.6 : 3.1, height: 1.12, fontWeight: i == 0 ? FontWeight.w800 : FontWeight.w500, color: const Color(0xFF3A2708))),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final g = math.min(1.0, (r.width - 5) / t.width);
      c
        ..save()
        ..translate(r.center.dx - t.width * g / 2, y)
        ..scale(g);
      t.paint(c, Offset.zero);
      c.restore();
      y += t.height * (i == 0 ? g : 1) + (i == 0 ? 0.5 : 0);
      t.dispose();
    }
    c.restore();
  }

  void _klingel(Canvas c, double bebt, double seit) {
    const m = Offset(39, 24);
    final tief = seit < 0.18;
    // Wellen, solange es läutet.
    for (var i = 0; i < 3; i++) {
      final t = seit / 0.9 - i * 0.18;
      if (t <= 0 || t >= 1) continue;
      c.drawCircle(
        m,
        5 + t * 13,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = const Color(0xFFF2C46B).withValues(alpha: 0.7 * (1 - t)),
      );
    }
    if (stand.gelaeutet < 2 && seit > 1) {
      final p = 0.5 + 0.5 * math.sin(stand.zeit * 3.2);
      c.drawCircle(m, 9, Paint()..shader = ui.Gradient.radial(m, 9, [const Color(0xFFF2C46B).withValues(alpha: 0.12 + 0.2 * p), const Color(0x00F2C46B)]));
    }
    c
      ..drawCircle(m + const Offset(0.4, 0.8), 5, Paint()..color = const Color(0x80000000))
      ..drawCircle(m, 5, Paint()..shader = ui.Gradient.linear(m - const Offset(5, 5), m + const Offset(5, 5), const [Color(0xFFE8C988), Color(0xFF96702E)]))
      ..drawCircle(m, 3.6, Paint()..color = const Color(0xFF5E431A))
      ..drawCircle(m + Offset(bebt, tief ? 0.3 : -0.2), tief ? 2.6 : 2.8, Paint()..color = tief ? const Color(0xFFD9CDB4) : const Color(0xFFF7F0DF))
      ..drawCircle(m + Offset(-0.8, tief ? -0.5 : -1), 0.7, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(Tuermaler alt) => alt.stand != stand || alt.faden != faden || !identical(alt.schild, schild);
}
