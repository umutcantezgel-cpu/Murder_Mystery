import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';

/// Die drei Wörter, die in der Dankesrede vorkommen müssen, auf Zetteln.
class Redezettel extends StatelessWidget {
  const Redezettel(this.worte, {super.key});
  final List<String> worte;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 14,
    runSpacing: 12,
    children: [
      for (final (i, w) in worte.indexed)
        Transform.rotate(
          angle: const [-0.035, 0.02, -0.012][i % 3],
          child: AlsBild(
            rand: 8,
            feinheit: 1.5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(color: Color(0xFFFFF3CF), borderRadius: BorderRadius.all(Radius.circular(2)), boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 6, offset: Offset(0, 3))]),
              child: Text(w, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 27, height: 1.1)),
            ),
          ),
        ),
    ],
  );
}

/// Der Beifallmesser: Sobald jemand klatscht, zählt er sechs Sekunden lang mit.
class Beifallmesser extends StatefulWidget {
  const Beifallmesser({super.key, required this.onFertig});

  /// 0 bis 3.
  final ValueChanged<int> onFertig;

  static const sekunden = 6, schwellen = [8, 24, 45];
  static int stufe(int klatscher) => schwellen.where((s) => klatscher >= s).length;

  @override
  State<Beifallmesser> createState() => _BeifallmesserState();
}

class _BeifallmesserState extends State<Beifallmesser> {
  int _zahl = 0;
  Timer? _uhr;

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _klatsche() {
    _uhr ??= Timer(const Duration(seconds: Beifallmesser.sekunden), () {
      final n = Beifallmesser.stufe(_zahl);
      Klang.instanz.spiele(n >= 2 ? 'bunt_applaus' : 'szene_klatschen', laut: const [0.2, 0.4, 0.7, 1.0][n]);
      widget.onFertig(n);
    });
    Klang.instanz.spiele('stamm_klatscht', laut: 0.55, streuung: 0.06);
    // Mit jeder Schwelle klatschen mehr mit.
    if (Beifallmesser.schwellen.contains(_zahl + 1)) Klang.instanz.spiele('szene_klatschen', laut: 0.35 + _zahl * 0.01);
    setState(() => _zahl++);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return Column(
      children: [
        ExcludeSemantics(
          child: TweenAnimationBuilder(
            tween: Tween(begin: 0.0, end: math.min(1.0, _zahl / 52)),
            duration: const Duration(milliseconds: 160),
            builder: (context, wert, _) => CustomPaint(size: const Size(260, 146), painter: _Zeigermaler(wert, f.akzent)),
          ),
        ),
        const SizedBox(height: 14),
        MKnopf(key: const ValueKey('stamm-klatschen'), text: l.stamm_klatschen, icon: Icons.sign_language_rounded, gross: true, onPressed: _klatsche),
      ],
    );
  }
}

class _Zeigermaler extends CustomPainter {
  const _Zeigermaler(this.wert, this.farbe);
  final double wert;
  final Color farbe;

  @override
  bool shouldRepaint(_Zeigermaler alt) => alt.wert != wert || alt.farbe != farbe;

  @override
  void paint(Canvas c, Size s) {
    final m = Offset(s.width / 2, s.height - 12), r = s.height - 26, feld = Rect.fromCircle(center: m, radius: r);
    Paint strich(Color f, double b) => Paint()
      ..color = f
      ..style = PaintingStyle.stroke
      ..strokeWidth = b;
    c.drawArc(Rect.fromCircle(center: m, radius: r + 12), math.pi, math.pi, true, Paint()..color = const Color(0xFFF6E8C8));
    const farben = [Color(0xFF7C8D94), Color(0xFF4F9A73), Color(0xFFE0A93C), Color(0xFFCB4326)];
    var ab = 0.0;
    for (final (i, bis) in [for (final g in Beifallmesser.schwellen) g / 52, 1.0].indexed) {
      c.drawArc(feld.deflate(10), math.pi * (1 + ab), math.pi * (bis - ab) - 0.02, false, strich(farben[i], 20));
      ab = bis;
    }
    final w = math.pi * (1 + wert), spitze = m + Offset(math.cos(w), math.sin(w)) * (r - 4);
    c
      ..drawLine(m, spitze, strich(const Color(0xFF241812), 5)..strokeCap = StrokeCap.round)
      ..drawCircle(m, 11, Paint()..color = const Color(0xFF241812))
      ..drawCircle(m, 5, Paint()..color = farbe);
  }
}
