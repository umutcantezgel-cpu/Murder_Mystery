import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/haptics.dart';
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../werke/schnuere.dart';
import 'teile.dart';

/// Die Klingelzüge hängen nebeneinander an einer Messingstange.
class Schnurbild extends Werkbild<Schnurfach> {
  const Schnurbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});

  @override
  State<Schnurbild> createState() => _SchnurbildState();
}

class _SchnurbildState extends State<Schnurbild> with SingleTickerProviderStateMixin {
  late final _zug = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  int? _an;

  /// Wie weit der Finger die gefasste Schnur [_hand] schon nach unten gezogen hat.
  final _weg = ValueNotifier(0.0);
  int? _hand;

  /// So weit muss man eine Schnur ziehen, bis sie nachgibt. Antippen geht genauso.
  static const _genug = 44.0;

  void _fasse(int i) => setState(() {
    _hand = i;
    _weg.value = 0;
  });

  void _weiter(double dy) {
    final i = _hand;
    if (i == null) return;
    _weg.value = math.max(0, _weg.value + dy);
    if (_weg.value < _genug) return;
    _los();
    _zieh(i);
  }

  void _los() {
    if (!mounted) return;
    setState(() {
      _hand = null;
      _weg.value = 0;
    });
  }

  @override
  void dispose() {
    _weg.dispose();
    _zug.dispose();
    super.dispose();
  }

  void _zieh(int i) {
    Haptics.medium();
    Klang.instanz.spiele('regung_seide', laut: 0.9);
    setState(() => _an = i);
    _zug.forward(from: 0);
    widget.onTu([i]);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, n = f.schnuere.length, l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth, 110.0 * n), h = math.min(box.maxHeight, 420.0), je = b / n;
        return Center(
          child: SizedBox(
            width: b,
            height: h,
            child: Stack(
              children: [
                for (var i = 0; i < n; i++)
                  Positioned(
                    left: i * je,
                    top: 0,
                    width: je,
                    height: h,
                    child: Semantics(
                      button: true,
                      enabled: !f.fertig,
                      label: l.unruh_schnur(i + 1, widget.vorrat.farbe(f.schnuere[i])),
                      onTap: f.fertig ? null : () => _zieh(i),
                      child: GestureDetector(
                        excludeFromSemantics: true,
                        onVerticalDragStart: f.fertig ? null : (_) => _fasse(i),
                        onVerticalDragUpdate: f.fertig ? null : (d) => _weiter(d.delta.dy),
                        onVerticalDragEnd: (_) => _los(),
                        onVerticalDragCancel: _los,
                        // Vorgelesen wird nur die beschriftete Fläche darüber.
                        child: ExcludeSemantics(
                          child: MTipp(
                            key: ValueKey('schnur-$i'),
                            onTap: f.fertig ? null : () => _zieh(i),
                            child: CustomPaint(painter: _Zug(f.schnuere[i], i, f.fertig && widget.letzte?.was.first == i, _an == i ? _zug : null, _hand == i ? _weg : null)),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(left: 0, right: 0, top: 0, height: 22, child: IgnorePointer(child: CustomPaint(painter: Kleinbild((c, s) => maleMessingschild(c, Rect.fromLTWH(4, 4, s.width - 8, 13), radius: 7), b)))),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Zug extends CustomPainter {
  _Zug(this.farbe, this.nr, this.unten, this.zug, this.hand) : super(repaint: Listenable.merge([zug, hand]));
  final int farbe, nr;
  final bool unten;
  final Animation<double>? zug;
  final ValueNotifier<double>? hand;

  @override
  void paint(Canvas c, Size s) {
    final z = zug == null || !zug!.isAnimating ? (unten ? 1.0 : 0.0) : (unten ? Curves.easeOut.transform(zug!.value) : math.sin(zug!.value * math.pi));
    // Nicht alle sind gleich lang.
    final lang = s.height * (0.58 + 0.05 * (nr * 7 % 4)) + z * s.height * 0.11 + (hand?.value ?? 0), x = s.width / 2, d = math.min(15.0, s.width * 0.19), q = math.min(26.0, s.width * 0.33);
    final weg = Path()
      ..moveTo(x, 12)
      ..cubicTo(x + d * 0.4 * (1 - z), lang * 0.35, x - d * 0.4 * (1 - z), lang * 0.7, x, lang);
    maleSchnur(c, weg, farbe, d);
    maleQuaste(c, Offset(x, lang), q, farbe);
  }

  @override
  bool shouldRepaint(_Zug alt) => alt.farbe != farbe || alt.unten != unten || alt.zug != zug || alt.hand != hand;
}
