import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/pfade.dart';

/// Der Zylinder, kopfüber auf dem Tisch. Wird [zettel] mehr, fliegt einer gefaltet hinein, und der Hut wackelt.
class Hutbild extends StatefulWidget {
  const Hutbild({super.key, required this.zettel, this.hoehe = 190});
  final int zettel;
  final double hoehe;

  @override
  State<Hutbild> createState() => _HutbildState();
}

class _HutbildState extends State<Hutbild> with SingleTickerProviderStateMixin {
  late final AnimationController _flug = AnimationController(vsync: this, duration: const Duration(milliseconds: 780), value: 1);

  @override
  void didUpdateWidget(Hutbild alt) {
    super.didUpdateWidget(alt);
    if (widget.zettel > alt.zettel) {
      MediaQuery.disableAnimationsOf(context) ? _flug.value = 1 : _flug.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flug.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: L.of(context).hut_drin(widget.zettel),
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: widget.hoehe,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _flug,
            builder: (_, _) => CustomPaint(painter: Hutmaler(zettel: widget.zettel, flug: _flug.value, schild: '${widget.zettel}')),
          ),
        ),
      ),
    ),
  );
}

class Hutmaler extends CustomPainter {
  const Hutmaler({required this.zettel, this.flug = 1, this.schild = ''});
  final int zettel;

  /// Von null (ein Zettel fliegt los) bis eins (er liegt drin).
  final double flug;
  final String schild;

  static const _papier = [Color(0xFFFFF6DC), Color(0xFFF7E3B4), Color(0xFFFFFDF2), Color(0xFFF1D9C0)];

  @override
  void paint(Canvas c, Size s) {
    final u = math.min(s.width, s.height * 2.1), mitte = Offset(s.width / 2, s.height * 0.36);
    _tisch(c, s, mitte, u);
    // Beim Aufschlag wackelt der Hut kurz.
    final wackeln = flug > 0.72 && flug < 1 ? math.sin((flug - 0.72) / 0.28 * math.pi * 3) * (1 - flug) * 0.16 : 0.0, fuss = mitte + Offset(0, u * 0.29);
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..rotate(wackeln)
      ..translate(-fuss.dx, -fuss.dy);
    _hut(c, mitte, u);
    c.restore();
    if (flug < 0.72) _fliegend(c, s, mitte, u);
  }

  void _tisch(Canvas c, Size s, Offset mitte, double u) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(MMass.r6)), licht = Rect.fromCircle(center: mitte + Offset(0, u * 0.12), radius: u * 0.62);
    c
      ..save()
      ..clipRRect(r)
      ..drawRRect(r, Paint()..color = const Color(0xFF2A1638))
      ..drawRect(Offset.zero & s, Paint()..shader = const RadialGradient(colors: [Color(0xFF8C5BB0), Color(0xFF57317A), Color(0x0057317A)], stops: [0, 0.45, 1]).createShader(licht));
    // Eine Tischkante mit Troddeln, darüber ein paar Sterne auf dem Stoff.
    final kante = s.height * 0.93, z = math.Random(11);
    for (var i = 0; i < 26; i++) {
      final p = Offset(z.nextDouble() * s.width, z.nextDouble() * kante * 0.92);
      if ((p - mitte).distance < u * 0.34) continue;
      _stern(c, p, 1.6 + z.nextDouble() * 3.6, Paint()..color = const Color(0xFFFFD978).withValues(alpha: 0.25 + z.nextDouble() * 0.5));
    }
    c
      ..drawRect(Rect.fromLTRB(0, kante, s.width, s.height), Paint()..color = const Color(0xFFB98A2E))
      ..drawRect(Rect.fromLTRB(0, kante, s.width, kante + 2), Paint()..color = const Color(0xFFFFE3A0));
    for (var x = 8.0; x < s.width; x += 15) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, kante + 3, 6, s.height - kante), const Radius.circular(3)), Paint()..color = const Color(0xFF7A5416));
    }
    c.restore();
  }

  void _stern(Canvas c, Offset m, double r, Paint p) {
    final weg = Path();
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4 - math.pi / 2, d = i.isEven ? r : r * 0.36, q = m + Offset(math.cos(w), math.sin(w)) * d;
      i == 0 ? weg.moveTo(q.dx, q.dy) : weg.lineTo(q.dx, q.dy);
    }
    c.drawPath(weg..close(), p);
  }

  void _hut(Canvas c, Offset m, double u) {
    final krempe = Rect.fromCenter(center: m, width: u * 0.62, height: u * 0.155), loch = Rect.fromCenter(center: m, width: u * 0.42, height: u * 0.092), unten = m.dy + u * 0.29;
    // Schatten auf dem Tisch.
    c.drawOval(Rect.fromCenter(center: Offset(m.dx + u * 0.03, unten + u * 0.012), width: u * 0.56, height: u * 0.1), Paint()..color = const Color(0x77000000));
    // Der Kopf des Hutes, nach unten etwas weiter.
    final bauch = Path()
      ..moveTo(m.dx - u * 0.212, m.dy)
      ..cubicTo(m.dx - u * 0.2, m.dy + u * 0.12, m.dx - u * 0.215, m.dy + u * 0.2, m.dx - u * 0.236, unten - u * 0.02)
      ..arcToPoint(Offset(m.dx + u * 0.236, unten - u * 0.02), radius: Radius.elliptical(u * 0.236, u * 0.05), clockwise: false)
      ..cubicTo(m.dx + u * 0.215, m.dy + u * 0.2, m.dx + u * 0.2, m.dy + u * 0.12, m.dx + u * 0.212, m.dy)
      ..close();
    final seide = const LinearGradient(
      colors: [Color(0xFF0E0B16), Color(0xFF2B2438), Color(0xFF5A5070), Color(0xFF241D31), Color(0xFF0B0911)],
      stops: [0, 0.22, 0.34, 0.6, 1],
    ).createShader(Rect.fromCenter(center: m, width: u * 0.47, height: u * 0.3));
    c.drawPath(bauch, Paint()..shader = seide);
    // Das Band sitzt an der Krempe, also oben.
    c
      ..save()
      ..clipPath(bauch);
    final band = Path()
      ..moveTo(m.dx - u * 0.25, m.dy + u * 0.03)
      ..quadraticBezierTo(m.dx, m.dy + u * 0.115, m.dx + u * 0.25, m.dy + u * 0.03)
      ..lineTo(m.dx + u * 0.25, m.dy + u * 0.098)
      ..quadraticBezierTo(m.dx, m.dy + u * 0.183, m.dx - u * 0.25, m.dy + u * 0.098)
      ..close();
    c
      ..drawPath(band, Paint()..shader = const LinearGradient(colors: [Color(0xFF7D1720), Color(0xFFD23B36), Color(0xFFF0685A), Color(0xFFB62A2C), Color(0xFF6A121B)], stops: [0, 0.25, 0.35, 0.62, 1]).createShader(Rect.fromCenter(center: m, width: u * 0.47, height: u * 0.2)))
      ..restore();
    // Krempe, Loch, Zettel, und die vordere Hälfte der Krempe noch einmal darüber.
    final rand = Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3B3350), Color(0xFF1A1524)]).createShader(krempe);
    c
      ..drawOval(krempe.shift(Offset(0, u * 0.012)), Paint()..color = const Color(0xFF08060C))
      ..drawOval(krempe, rand)
      ..drawOval(loch, Paint()..color = const Color(0xFF050308))
      ..drawOval(loch.deflate(u * 0.008).shift(Offset(0, -u * 0.004)), Paint()..color = const Color(0xFF7B2530))
      ..drawOval(loch.deflate(u * 0.016).shift(Offset(0, u * 0.006)), Paint()..color = const Color(0xFF14060B));
    final z = math.Random(5), sichtbar = math.min(flug < 0.72 ? zettel - 1 : zettel, 16);
    for (var i = 0; i < sichtbar; i++) {
      final x = (z.nextDouble() - 0.5) * u * 0.32, tief = z.nextDouble() * 0.028, hoch = u * (0.055 + z.nextDouble() * 0.05 + (i > 8 ? 0.02 : 0)), dreh = (z.nextDouble() - 0.5) * 0.9;
      _blatt(c, m + Offset(x, u * (0.012 + tief) - hoch * 0.5), Size(u * 0.075, hoch + u * 0.03), dreh, _papier[i % 4]);
    }
    final vorn = verschneide(PathOperation.difference, Path()..addOval(krempe), Path()..addOval(loch));
    c
      ..save()
      ..clipRect(Rect.fromLTRB(krempe.left, m.dy + u * 0.012, krempe.right, krempe.bottom + 4))
      ..drawPath(vorn, rand)
      ..restore()
      ..drawArc(
        krempe.deflate(1),
        0.25,
        math.pi - 0.5,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * 0.007
          ..color = const Color(0x88B7A9D6),
      );
    _schild(c, m + Offset(u * 0.1, u * 0.115), u);
  }

  /// Eine Karte steckt im Band, darauf steht, wie viele es sind.
  void _schild(Canvas c, Offset p, double u) {
    if (schild.isEmpty) return;
    final r = Rect.fromCenter(center: Offset.zero, width: u * 0.115, height: u * 0.125);
    c
      ..save()
      ..translate(p.dx, p.dy)
      ..rotate(0.13)
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(1.5, 2.5)), const Radius.circular(2)), Paint()..color = const Color(0x66000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(2)), Paint()..color = const Color(0xFFFFF6DC));
    final t = TextPainter(
      text: TextSpan(text: schild, style: MDruckSchrift.titel.copyWith(fontSize: u * 0.085, height: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(c, -t.size.center(Offset.zero));
    t.dispose();
    c.restore();
  }

  void _blatt(Canvas c, Offset m, Size g, double dreh, Color farbe) {
    final r = Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(dreh)
      ..drawRect(r.shift(const Offset(1, 1.5)), Paint()..color = const Color(0x55000000))
      ..drawRect(r, Paint()..color = farbe)
      ..drawRect(Rect.fromLTRB(0, r.top, r.right, r.bottom), Paint()..color = const Color(0x14000000))
      ..drawLine(r.topCenter, r.bottomCenter, Paint()..color = const Color(0x33000000))
      ..restore();
  }

  void _fliegend(Canvas c, Size s, Offset ziel, double u) {
    final t = Curves.easeIn.transform(flug / 0.72), a = Offset(ziel.dx - u * 0.1, s.height + 24), b = Offset(ziel.dx - u * 0.42, -s.height * 0.35);
    final p = a * ((1 - t) * (1 - t)) + b * (2 * t * (1 - t)) + (ziel + Offset(0, u * 0.01)) * (t * t);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(MMass.r6)));
    _blatt(c, p, Size(u * 0.1, u * 0.085) * (1.35 - t * 0.35), t * 7, _papier.first);
    c.restore();
  }

  @override
  bool shouldRepaint(Hutmaler alt) => alt.zettel != zettel || alt.flug != flug || alt.schild != schild;
}
