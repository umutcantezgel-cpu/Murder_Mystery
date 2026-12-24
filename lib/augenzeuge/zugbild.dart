import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'fahrt.dart';
import 'gesicht.dart';

/// Wo der Zug zu welcher Zeit steht.
///
/// Jedes helle Fenster hat einen Punkt, an dem es in der Mitte liegt. Der Bummelzug bleibt dort stehen, der Eilzug wird
/// langsam, der Nachtexpress fährt durch.
class Fahrplan {
  Fahrplan(this.zug, {required int fenster, required this.breite, required this.wagen}) {
    // Vorn die Lok, dann je Fenster ein Wagen, hinten der Packwagen mit den Schlusslichtern.
    double mitte(int i) => breite / 2 - wagen * (i + 1.5);
    // Auf breiten Bildschirmen zählt der Wagen, sonst wäre das nächste Fenster schon vor dem ersten da.
    final weg = math.min(breite, wagen * 1.25), gleiten = switch (zug) { Zugart.bummel => 0.0, Zugart.eil => weg * 0.2, Zugart.nacht => weg * 0.62 }, tempo = gleiten / zug.blick;
    final schnell = -breite * 1.1;
    final an = zug == Zugart.nacht ? (breite + 10 - mitte(0) - gleiten / 2) * 2 / (tempo - schnell) : 2.1;
    var t = 0.0;
    void punkt(double dauer, double x, double v) => _punkte.add((t += dauer, x, v));
    punkt(0, breite + 10, schnell);
    for (var i = 0; i < fenster; i++) {
      punkt(i == 0 ? an : (zug == Zugart.nacht ? (wagen - gleiten) / (tempo * 1.25) : 0.95), mitte(i) + gleiten / 2, -tempo);
      blicke.add(t + zug.blick / 2);
      punkt(zug.blick, mitte(i) - gleiten / 2, -tempo);
    }
    punkt(zug == Zugart.nacht ? 1.3 : 2.0, -wagen * (fenster + 2) - 10, schnell * 1.5);
    dauer = t;
  }

  final Zugart zug;
  final double breite, wagen;
  final List<(double, double, double)> _punkte = [];

  /// Wann jedes Fenster in der Mitte liegt.
  final List<double> blicke = [];
  late final double dauer;

  /// Linke Kante der Lok nach [t] Sekunden.
  double ort(double t) {
    final i = _punkte.lastIndexWhere((p) => p.$1 <= t).clamp(0, _punkte.length - 2);
    final (t0, x0, v0) = _punkte[i];
    final (t1, x1, v1) = _punkte[i + 1];
    final d = t1 - t0, s = ((t - t0) / d).clamp(0.0, 1.0), q = s * s, k = q * s;
    return (2 * k - 3 * q + 1) * x0 + (k - 2 * q + s) * v0 * d + (3 * q - 2 * k) * x1 + (k - q) * v1 * d;
  }
}

/// Der Blick vom Bahnübergang: Nacht, Schranke, und dann kommt der Zug.
class Bahnuebergang extends StatefulWidget {
  const Bahnuebergang({super.key, required this.zug, required this.fenster, required this.faehrt, required this.onVorbei, required this.breite, required this.hoehe});
  final Zugart zug;
  final List<Gesicht> fenster;

  /// Solange nicht, wartet man vor der Schranke.
  final bool faehrt;
  final VoidCallback onVorbei;
  final double breite, hoehe;

  @override
  State<Bahnuebergang> createState() => BahnuebergangState();
}

class BahnuebergangState extends State<Bahnuebergang> with SingleTickerProviderStateMixin {
  double get _wagen => math.max(widget.hoehe * 0.8, 260);
  Fahrplan _neuerPlan() => Fahrplan(widget.zug, fenster: widget.fenster.length, breite: widget.breite, wagen: _wagen);
  late Fahrplan plan = _neuerPlan();
  late final _uhr = AnimationController(vsync: this, duration: Duration(milliseconds: (plan.dauer * 1000).round()));
  bool _vorbei = false;

  @override
  void initState() {
    super.initState();
    _uhr.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_vorbei) {
        _vorbei = true;
        widget.onVorbei();
      }
    });
    if (widget.faehrt) _los();
  }

  @override
  void didUpdateWidget(Bahnuebergang oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.breite != oldWidget.breite || widget.hoehe != oldWidget.hoehe) plan = _neuerPlan();
    if (widget.faehrt && !oldWidget.faehrt) _los();
  }

  void _los() {
    Klang.instanz.spiele(widget.zug == Zugart.nacht ? 'szene_vorbei' : 'szene_einfahrt', laut: 0.7);
    _uhr.forward();
  }

  @override
  void dispose() {
    _uhr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.breite, h = widget.hoehe, w = _wagen, ruhig = MediaQuery.disableAnimationsOf(context);
    final zug = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.fenster.length + 2; i++)
          AlsBild(
            child: SizedBox(
              width: w,
              child: i == 0
                  ? const CustomPaint(painter: _Lok())
                  : i > widget.fenster.length
                  ? const CustomPaint(painter: _Wagen(hell: false, schluss: true))
                  : Zugfenster(widget.fenster[i - 1], nummer: i),
            ),
          ),
      ],
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: b,
        height: h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AlsBild(child: CustomPaint(painter: _Nacht(), child: SizedBox.expand())),
            if (widget.faehrt)
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _uhr,
                  builder: (context, kind) {
                    final t = _uhr.value * plan.dauer;
                    // Ohne Bewegung steht jedes Fenster einfach eine Weile da.
                    final x = !ruhig ? plan.ort(t) : switch (plan.blicke.indexWhere((m) => (t - m).abs() <= widget.zug.blick / 2)) { -1 => b + 10, final i => b / 2 - w * (i + 1.5) };
                    return Transform.translate(offset: Offset(x, ruhig ? 0 : math.sin(t * 31) * 0.6), child: kind);
                  },
                  child: OverflowBox(alignment: Alignment.topLeft, maxWidth: double.infinity, child: zug),
                ),
              ),
            const IgnorePointer(child: AlsBild(child: CustomPaint(painter: _Schranke(), child: SizedBox.expand()))),
          ],
        ),
      ),
    );
  }
}

/// Ein Wagen mit einem hellen Fenster, darin jemand.
class Zugfenster extends StatelessWidget {
  const Zugfenster(this.gesicht, {super.key, required this.nummer});
  final Gesicht gesicht;
  final int nummer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final f = _Wagen.fenster(box.biggest), g = f.width;
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _Wagen(hell: true, nummer: nummer)),
          Positioned.fromRect(
            rect: f,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(g * 0.08),
              child: Stack(
                children: [
                  Positioned(left: 0, bottom: 0, child: Portrait(look: gesicht.look, size: g, background: false)),
                  const Positioned.fill(child: CustomPaint(painter: _Scheibe())),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _Wagen extends CustomPainter {
  const _Wagen({required this.hell, this.nummer = 0, this.schluss = false});
  final bool hell, schluss;
  final int nummer;

  /// Quadratisch wie das Bild darin, mitten im Wagen.
  static Rect fenster(Size s) {
    final g = math.min(s.width * 0.66, s.height * 0.5);
    return Rect.fromCenter(center: Offset(s.width / 2, s.height * 0.415), width: g, height: g);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height, w = s.width, oben = h * 0.1, unten = h * 0.8;
    raeder(canvas, s);
    // Das Fenster wirft Licht auf den Schotter.
    if (hell) {
      final licht = Path()..addPolygon([Offset(w * 0.24, h * 0.86), Offset(w * 0.76, h * 0.86), Offset(w * 0.9, h), Offset(w * 0.1, h)], true);
      canvas.drawPath(licht, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x44FFCF7A), Color(0x00FFCF7A)]).createShader(Rect.fromLTRB(0, h * 0.86, w, h)));
    }
    // Zwischen den Wagen hängt der Faltenbalg.
    canvas.drawRect(Rect.fromLTRB(0, h * 0.2, w, h * 0.74), Paint()..color = const Color(0xFF0D0B10));
    final kasten = RRect.fromRectAndCorners(Rect.fromLTRB(w * 0.015, oben, w * 0.985, unten), topLeft: Radius.circular(h * 0.05), topRight: Radius.circular(h * 0.05), bottomLeft: Radius.circular(h * 0.012), bottomRight: Radius.circular(h * 0.012));
    canvas
      ..drawRRect(kasten, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2C2A35), Color(0xFF233A44), Color(0xFF1C313B), Color(0xFF122027)], stops: [0, 0.1, 0.55, 1]).createShader(kasten.outerRect))
      ..save()
      ..clipRRect(kasten);
    final gold = Paint()..color = const Color(0xFFC79A4B);
    canvas
      ..drawRect(Rect.fromLTRB(0, h * 0.7, w, h * 0.708), gold)
      ..drawRect(Rect.fromLTRB(0, h * 0.722, w, h * 0.727), gold)
      ..drawRect(Rect.fromLTRB(0, oben, w, oben + h * 0.03), Paint()..color = const Color(0x33FFFFFF));
    for (final x in [0.045, 0.955]) {
      canvas.drawRect(Rect.fromCenter(center: Offset(w * x, h * 0.45), width: w * 0.012, height: h * 0.56), Paint()..color = const Color(0x33000000));
    }
    canvas.restore();
    final f = fenster(s);
    if (!hell) {
      _dunkel(canvas, s);
    } else {
      final rahmen = RRect.fromRectAndRadius(f.inflate(h * 0.018), Radius.circular(f.width * 0.1));
      canvas
        ..drawRRect(rahmen.inflate(h * 0.05), Paint()..shader = RadialGradient(colors: const [Color(0x66FFCB73), Color(0x00FFCB73)], stops: const [0.7, 1]).createShader(rahmen.outerRect.inflate(h * 0.08)))
        ..drawRRect(rahmen, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE9C47C), Color(0xFF7E5A26)]).createShader(rahmen.outerRect))
        ..drawRRect(RRect.fromRectAndRadius(f, Radius.circular(f.width * 0.08)), Paint()..shader = const RadialGradient(center: Alignment(-0.2, -0.7), radius: 1.2, colors: [Color(0xFFFFE9B8), Color(0xFFE2A95A), Color(0xFF7A4A28)]).createShader(f));
      _schild(canvas, Offset(w / 2, h * 0.757), h);
    }
    if (schluss) {
      for (final y in [0.3, 0.66]) {
        final o = Offset(w * 0.955, h * y);
        canvas
          ..drawCircle(o, h * 0.05, Paint()..shader = const RadialGradient(colors: [Color(0xAAFF3B28), Color(0x00FF3B28)]).createShader(Rect.fromCircle(center: o, radius: h * 0.05)))
          ..drawCircle(o, h * 0.014, Paint()..color = const Color(0xFFFF6A50));
      }
    }
  }

  void _dunkel(Canvas canvas, Size s) {
    final tor = Rect.fromCenter(center: Offset(s.width / 2, s.height * 0.44), width: s.width * 0.4, height: s.height * 0.46);
    canvas.drawRect(tor, Paint()..color = const Color(0xFF16262E));
    for (var i = 1; i < 6; i++) {
      final x = tor.left + tor.width * i / 6;
      canvas.drawLine(Offset(x, tor.top), Offset(x, tor.bottom), Paint()..color = const Color(0x33000000)..strokeWidth = 2);
    }
    canvas.drawRect(tor, Paint()..style = PaintingStyle.stroke..color = const Color(0xFF3A525C)..strokeWidth = 2);
  }

  void _schild(Canvas canvas, Offset mitte, double h) {
    final r = Rect.fromCenter(center: mitte, width: h * 0.075, height: h * 0.05);
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), Paint()..color = const Color(0xFFEFE3C8));
    // Punkte statt Ziffern: Das erste Fenster hat einen.
    for (var i = 0; i < nummer; i++) {
      canvas.drawCircle(mitte.translate((i - (nummer - 1) / 2) * h * 0.016, 0), h * 0.0055, Paint()..color = const Color(0xFF2A1C14));
    }
  }

  static void raeder(Canvas canvas, Size s) {
    final h = s.height, w = s.width;
    canvas.drawRect(Rect.fromLTRB(0, h * 0.8, w, h * 0.83), Paint()..color = const Color(0xFF0A090D));
    for (final x in [0.16, 0.3, 0.7, 0.84]) {
      final o = Offset(w * x, h * 0.85);
      canvas
        ..drawCircle(o, h * 0.043, Paint()..color = const Color(0xFF17151C))
        ..drawCircle(o, h * 0.036, Paint()..style = PaintingStyle.stroke..color = const Color(0xFF4A4A55)..strokeWidth = h * 0.006)
        ..drawCircle(o, h * 0.01, Paint()..color = const Color(0xFF6A6A75));
    }
  }

  @override
  bool shouldRepaint(_Wagen alt) => alt.hell != hell || alt.nummer != nummer || alt.schluss != schluss;
}

/// Spiegelungen auf dem Glas.
class _Scheibe extends CustomPainter {
  const _Scheibe();

  @override
  void paint(Canvas canvas, Size s) {
    for (final (x, b) in [(0.62, 0.1), (0.78, 0.035)]) {
      canvas.drawPath(
        Path()..addPolygon([Offset(s.width * x, 0), Offset(s.width * (x + b), 0), Offset(s.width * (x + b - 0.42), s.height), Offset(s.width * (x - 0.42), s.height)], true),
        Paint()..color = const Color(0x12FFFFFF),
      );
    }
    // Ein Vorhang an jeder Seite, zusammengebunden.
    for (final links in [true, false]) {
      final v = Path()
        ..moveTo(0, 0)
        ..lineTo(s.width * 0.13, 0)
        ..quadraticBezierTo(s.width * 0.1, s.height * 0.3, s.width * 0.03, s.height * 0.52)
        ..quadraticBezierTo(s.width * 0.05, s.height * 0.75, s.width * 0.045, s.height)
        ..lineTo(0, s.height)
        ..close();
      canvas.save();
      if (!links) {
        canvas
          ..translate(s.width, 0)
          ..scale(-1, 1);
      }
      canvas
        ..drawPath(v, Paint()..shader = const LinearGradient(colors: [Color(0xFF6E1F24), Color(0xFFA6383A), Color(0xFF7A2428)]).createShader(Rect.fromLTWH(0, 0, s.width * 0.13, s.height)))
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Scheibe alt) => false;
}

class _Lok extends CustomPainter {
  const _Lok();

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height, w = s.width;
    _Wagen.raeder(canvas, s);
    canvas.drawRect(Rect.fromLTRB(w * 0.7, h * 0.2, w, h * 0.74), Paint()..color = const Color(0xFF0D0B10));
    final form = Path()
      ..moveTo(w * 0.985, h * 0.1)
      ..lineTo(w * 0.38, h * 0.1)
      ..cubicTo(w * 0.2, h * 0.11, w * 0.12, h * 0.3, w * 0.045, h * 0.52)
      ..quadraticBezierTo(w * 0.01, h * 0.66, w * 0.03, h * 0.8)
      ..lineTo(w * 0.985, h * 0.8)
      ..close();
    canvas
      ..drawPath(form, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF45242B), Color(0xFF7C2B31), Color(0xFF5E2027), Color(0xFF2F1216)], stops: [0, 0.18, 0.6, 1]).createShader(Offset.zero & s))
      ..save()
      ..clipPath(form)
      ..drawRect(Rect.fromLTRB(0, h * 0.6, w, h * 0.625), Paint()..color = const Color(0xFFD9B36A))
      ..drawRect(Rect.fromLTRB(0, h * 0.64, w, h * 0.648), Paint()..color = const Color(0xFFD9B36A));
    // Führerstand, matt erleuchtet
    final stand = Path()
      ..moveTo(w * 0.3, h * 0.2)
      ..lineTo(w * 0.46, h * 0.2)
      ..lineTo(w * 0.46, h * 0.39)
      ..lineTo(w * 0.17, h * 0.39)
      ..close();
    canvas
      ..drawPath(stand, Paint()..color = const Color(0xFF2F4A54))
      ..drawPath(stand, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFD9B36A));
    for (var i = 0; i < 5; i++) {
      canvas.drawRRect(RRect.fromLTRBR(w * (0.56 + i * 0.075), h * 0.24, w * (0.605 + i * 0.075), h * 0.5, const Radius.circular(3)), Paint()..color = const Color(0x44000000));
    }
    canvas.restore();
    // Der Scheinwerfer sticht nach vorn.
    final o = Offset(w * 0.075, h * 0.56);
    canvas
      ..drawCircle(o, h * 0.13, Paint()..shader = const RadialGradient(colors: [Color(0xCCFFF3CE), Color(0x44FFDF9A), Color(0x00FFDF9A)], stops: [0, 0.4, 1]).createShader(Rect.fromCircle(center: o, radius: h * 0.13)))
      ..drawCircle(o, h * 0.026, Paint()..color = const Color(0xFFFFF8E4));
  }

  @override
  bool shouldRepaint(_Lok alt) => false;
}

/// Himmel, Hügel, ein Dorf in der Ferne und die Gleise.
class _Nacht extends CustomPainter {
  const _Nacht();

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height, w = s.width, z = math.Random(7);
    canvas.drawRect(Offset.zero & s, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B1024), Color(0xFF1B2547), Color(0xFF3A3558), Color(0xFF14131F)], stops: [0, 0.45, 0.66, 0.9]).createShader(Offset.zero & s));
    for (var i = 0; i < 60; i++) {
      canvas.drawCircle(Offset(z.nextDouble() * w, z.nextDouble() * h * 0.5), 0.5 + z.nextDouble() * 0.9, Paint()..color = Colors.white.withValues(alpha: 0.25 + z.nextDouble() * 0.6));
    }
    final mond = Offset(w * 0.78, h * 0.17);
    canvas
      ..drawCircle(mond, h * 0.16, Paint()..shader = const RadialGradient(colors: [Color(0x55E8E2C4), Color(0x00E8E2C4)]).createShader(Rect.fromCircle(center: mond, radius: h * 0.16)))
      ..drawCircle(mond, h * 0.045, Paint()..color = const Color(0xFFF2EBCF))
      ..drawCircle(mond.translate(-h * 0.012, h * 0.008), h * 0.009, Paint()..color = const Color(0x33806F4A));
    void huegel(double y, double hub, double lauf, Color farbe) {
      final p = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w + 8; x += 8) {
        p.lineTo(x, y * h - hub * h * (math.sin(x / h * 2.1 + lauf) + 0.5 * math.sin(x / h * 4.7 + lauf * 2)));
      }
      canvas.drawPath(p..lineTo(w + 8, h)..close(), Paint()..color = farbe);
    }

    huegel(0.6, 0.05, 1.2, const Color(0xFF1C2140));
    for (var i = 0; i < 9; i++) {
      canvas.drawRect(Rect.fromLTWH(w * (0.12 + z.nextDouble() * 0.4), h * (0.6 + z.nextDouble() * 0.05), 2.6, 3.2), Paint()..color = const Color(0xCCFFC76B));
    }
    huegel(0.7, 0.03, 4, const Color(0xFF12152B));
    // Telegrafenmasten
    final draht = Paint()..color = const Color(0x55000000)..strokeWidth = 1.2..style = PaintingStyle.stroke;
    for (var x = -0.2 * h; x < w + h; x += 0.62 * h) {
      canvas
        ..drawLine(Offset(x, h * 0.3), Offset(x, h * 0.84), Paint()..color = const Color(0xFF0A0B16)..strokeWidth = 4)
        ..drawLine(Offset(x - h * 0.04, h * 0.34), Offset(x + h * 0.04, h * 0.34), Paint()..color = const Color(0xFF0A0B16)..strokeWidth = 3);
      for (final d in [-0.035, 0.035]) {
        canvas.drawPath(Path()..moveTo(x + d * h, h * 0.335)..quadraticBezierTo(x + d * h + 0.31 * h, h * 0.39, x + d * h + 0.62 * h, h * 0.335), draht);
      }
    }
    // Schotter, Schwellen, Schienen
    canvas.drawRect(Rect.fromLTRB(0, h * 0.86, w, h), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2B2830), Color(0xFF121016)]).createShader(Rect.fromLTRB(0, h * 0.86, w, h)));
    for (var i = 0; i < 160; i++) {
      canvas.drawCircle(Offset(z.nextDouble() * w, h * (0.875 + z.nextDouble() * 0.12)), 0.8 + z.nextDouble() * 1.8, Paint()..color = Color.lerp(const Color(0xFF3E3A44), const Color(0xFF0E0D12), z.nextDouble())!);
    }
    for (var x = 0.0; x < w; x += h * 0.07) {
      canvas.drawRect(Rect.fromLTWH(x, h * 0.888, h * 0.034, h * 0.02), Paint()..color = const Color(0xFF2E211B));
    }
    canvas.drawRect(Rect.fromLTRB(0, h * 0.884, w, h * 0.893), Paint()..color = const Color(0xFF8A8F9C));
  }

  @override
  bool shouldRepaint(_Nacht alt) => false;
}

/// Davor die geschlossene Schranke mit ihrer Laterne.
class _Schranke extends CustomPainter {
  const _Schranke();

  @override
  void paint(Canvas canvas, Size s) {
    final h = s.height, w = s.width, y = h * 0.945, d = h * 0.032;
    canvas
      ..drawRect(Rect.fromLTRB(0, y + d * 0.7, w, y + d * 1.3), Paint()..color = const Color(0x55000000))
      ..save()
      ..clipRect(Rect.fromLTRB(0, y - d / 2, w, y + d / 2));
    for (var i = 0, x = -d; x < w + d; i++, x += h * 0.1) {
      canvas.drawPath(Path()..addPolygon([Offset(x, y - d / 2), Offset(x + h * 0.1, y - d / 2), Offset(x + h * 0.1 - d, y + d / 2), Offset(x - d, y + d / 2)], true), Paint()..color = i.isEven ? const Color(0xFFC43A2E) : const Color(0xFFEDE4D2));
    }
    canvas
      ..drawRect(Rect.fromLTRB(0, y, w, y + d / 2), Paint()..color = const Color(0x33000000))
      ..restore();
    final o = Offset(w / 2, y + d * 0.1);
    canvas
      ..drawCircle(o, h * 0.075, Paint()..shader = const RadialGradient(colors: [Color(0x99FF4B32), Color(0x00FF4B32)]).createShader(Rect.fromCircle(center: o, radius: h * 0.075)))
      ..drawCircle(o, h * 0.022, Paint()..color = const Color(0xFF2A1512))
      ..drawCircle(o, h * 0.016, Paint()..color = const Color(0xFFFF7A5C));
    // Am Rand wird es dunkel: Man sieht nur, was gerade vorbeikommt.
    canvas.drawRect(Offset.zero & s, Paint()..shader = const LinearGradient(colors: [Color(0xE6070810), Color(0x00070810), Color(0x00070810), Color(0xE6070810)], stops: [0, 0.2, 0.8, 1]).createShader(Offset.zero & s));
  }

  @override
  bool shouldRepaint(_Schranke alt) => false;
}
