import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';

enum Lampenteil { alles, schirm, licht }

/// Die Lampe über dem Verhör, so groß wie der Platz, den sie bekommt. Sie steht still, wenn wenig
/// Bewegung gewünscht ist.
class Verhoerlampe extends StatefulWidget {
  const Verhoerlampe({super.key, required double this.x, required double this.gesicht, required double this.weite, this.unruhig = false, this.teil = Lampenteil.alles});

  /// Hinter der Person, wenn sie antwortet: ohne genaue Maße, dafür mit eigenem dunklen Grund.
  const Verhoerlampe.dahinter({super.key, this.unruhig = false})
      : x = null,
        gesicht = null,
        weite = null,
        teil = Lampenteil.alles;
  final double? x, gesicht, weite;
  final bool unruhig;

  /// Schirm und Licht lassen sich trennen, damit ein hoher Hut vor dem Schirm steht und trotzdem beleuchtet ist.
  final Lampenteil teil;

  /// So weit rechts sitzt die Person am PC, wenn sie antwortet, als Anteil der Breite.
  static const mitteBreit = 0.65;

  @override
  State<Verhoerlampe> createState() => _VerhoerlampeState();
}

class _VerhoerlampeState extends State<Verhoerlampe> with RuhigerTakt {
  late final _t = AnimationController(vsync: ruhig, duration: const Duration(milliseconds: 5600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MBewegung.ruhig(context) ? _t.stop() : _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), oben = MediaQuery.paddingOf(context).top;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          return RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _Lampe(
                _t,
                x: widget.x ?? w * (breit ? Verhoerlampe.mitteBreit : 0.5),
                gesicht: widget.gesicht ?? h * (breit ? 0.42 : 0.4),
                weite: widget.weite ?? math.min(h * 0.72, w * 1.1),
                breit: breit,
                oben: oben,
                dunkel: Color.lerp(f.grund, Colors.black, 0.45)!,
                unruhig: widget.unruhig,
                teil: widget.teil,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Die Lampe über dem Tisch: Sie pendelt ein wenig, um das Gesicht herum ist es dunkel. Reißt der
/// Geduldsfaden bald, flackert sie.
class _Lampe extends CustomPainter {
  _Lampe(this.t, {required this.x, required this.gesicht, required this.weite, required this.breit, required this.oben, required this.dunkel, required this.unruhig, required this.teil}) : super(repaint: t);
  final Animation<double> t;
  final double x, gesicht, weite, oben;
  final bool breit, unruhig;
  final Color dunkel;
  final Lampenteil teil;

  @override
  void paint(Canvas canvas, Size size) {
    final winkel = math.sin(t.value * 2 * math.pi) * 0.034;
    final zittern = unruhig && math.sin(t.value * 97) + math.sin(t.value * 251) > 1.25 ? 0.45 : 1.0;
    const warm = Color(0xFFFFE2A8);
    // Auf dem Handy steht gleich darunter die Überschrift: Der Schirm hängt so hoch, dass seine Kante sie nicht durchstreicht.
    final b = breit ? 168.0 : 96.0, hut = b * 0.4, tief = oben - (breit ? -24.0 : 28.0);
    if (teil != Lampenteil.schirm) _licht(canvas, size, winkel, zittern, warm, b, tief + hut);
    if (teil != Lampenteil.licht) _schirm(canvas, winkel, zittern, warm, b, hut, tief);
  }

  void _licht(Canvas canvas, Size size, double winkel, double zittern, Color warm, double b, double kante) {
    // Ringsum fällt das Licht ab; der helle Fleck wandert mit der Lampe.
    final mitte = Offset(x - math.sin(winkel) * gesicht, gesicht);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(colors: [dunkel.withValues(alpha: 0.1 + 0.3 * (1 - zittern)), dunkel.withValues(alpha: 0.3), dunkel.withValues(alpha: 0.86)], stops: const [0, 0.5, 1]).createShader(Rect.fromCircle(center: mitte, radius: weite * (breit ? 0.95 : 0.8))),
    );
    canvas
      ..save()
      ..translate(x, 0)
      ..rotate(winkel);
    final lang = gesicht + weite * 0.62;
    for (var i = 0; i < 4; i++) {
      final fuss = weite * (0.3 + 0.075 * i);
      canvas.drawPath(
        Path()
          ..moveTo(-b * 0.4, kante)
          ..lineTo(b * 0.4, kante)
          ..lineTo(fuss, lang)
          ..lineTo(-fuss, lang)
          ..close(),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [warm.withValues(alpha: 0.13 * zittern), warm.withValues(alpha: 0.035 * zittern), warm.withValues(alpha: 0)], stops: const [0, 0.6, 1]).createShader(Rect.fromLTRB(-fuss, kante, fuss, lang)),
      );
    }
    canvas.restore();
  }

  void _schirm(Canvas canvas, double winkel, double zittern, Color warm, double b, double hut, double tief) {
    canvas
      ..save()
      ..translate(x, 0)
      ..rotate(winkel);
    canvas.drawLine(const Offset(0, -60), Offset(0, tief), Paint()..color = const Color(0xFF16110E)..strokeWidth = 3);
    final birne = Offset(0, tief + hut);
    canvas
      ..drawOval(Rect.fromCenter(center: birne, width: b * 1.5, height: b * 0.7), Paint()..shader = RadialGradient(colors: [warm.withValues(alpha: 0.6 * zittern), warm.withValues(alpha: 0)]).createShader(Rect.fromCenter(center: birne, width: b * 1.5, height: b * 0.7)))
      ..drawOval(Rect.fromCenter(center: birne, width: b * 0.34, height: b * 0.24), Paint()..color = Color.lerp(const Color(0xFF6B5532), Colors.white, zittern)!);
    final schirm = Path()
      ..moveTo(-b * 0.12, tief)
      ..lineTo(b * 0.12, tief)
      ..quadraticBezierTo(b * 0.2, tief + hut * 0.55, b * 0.5, tief + hut)
      ..lineTo(-b * 0.5, tief + hut)
      ..quadraticBezierTo(-b * 0.2, tief + hut * 0.55, -b * 0.12, tief)
      ..close();
    canvas
      ..drawPath(schirm, Paint()..shader = const LinearGradient(colors: [Color(0xFF17231F), Color(0xFF3E5A50), Color(0xFF1B2925)], stops: [0, 0.35, 1]).createShader(Rect.fromLTRB(-b / 2, tief, b / 2, tief + hut)))
      ..drawLine(Offset(-b * 0.5, tief + hut), Offset(b * 0.5, tief + hut), Paint()..color = warm.withValues(alpha: 0.75 * zittern)..strokeWidth = 2.4)
      ..restore();
  }

  @override
  bool shouldRepaint(_Lampe alt) => alt.x != x || alt.gesicht != gesicht || alt.weite != weite || alt.unruhig != unruhig || alt.dunkel != dunkel || alt.teil != teil;
}
