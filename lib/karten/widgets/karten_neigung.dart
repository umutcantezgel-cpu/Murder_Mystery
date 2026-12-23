import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../geraet/neigung.dart';
import '../../stil/tokens.dart';

/// Eine Karte, die man in der Hand hält: Sie kippt mit dem Gerät, am PC mit der Maus, am Handy auch
/// unter dem Finger, und das Licht wandert dabei über sie. Bei „Bewegung reduzieren“ liegt sie still.
class KartenNeigung extends StatefulWidget {
  const KartenNeigung({super.key, required this.child, this.glanz = Colors.white, this.kraft = 0.3, this.neigung});

  final Widget child;

  /// Farbe des Lichts, das über die Karte wandert.
  final Color glanz;

  /// Größter Winkel in Bogenmaß.
  final double kraft;

  /// Vorgabe: [Neigung.instanz].
  final Neigung? neigung;

  @override
  State<KartenNeigung> createState() => _KartenNeigungState();
}

class _KartenNeigungState extends State<KartenNeigung> with SingleTickerProviderStateMixin {
  late final AnimationController _nach = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..value = 1;
  Offset _von = Offset.zero, _ziel = Offset.zero;

  Neigung get _neigung => widget.neigung ?? Neigung.instanz;

  @override
  void dispose() {
    _nach.dispose();
    super.dispose();
  }

  Offset get _hand => Offset.lerp(_von, _ziel, Curves.easeOutCubic.transform(_nach.value))!;

  void _zeige(Offset? ort) {
    final g = context.size;
    _von = _hand;
    _ziel = ort == null || g == null || g.isEmpty ? Offset.zero : Offset(ort.dx / g.width * 2 - 1, ort.dy / g.height * 2 - 1);
    _nach.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (MBewegung.ruhig(context)) return widget.child;
    return Listener(
      onPointerDown: (e) => _zeige(e.localPosition),
      onPointerMove: (e) => _zeige(e.localPosition),
      onPointerUp: (_) => _zeige(null),
      onPointerCancel: (_) => _zeige(null),
      child: MouseRegion(
        opaque: false,
        onHover: (e) => _zeige(e.localPosition),
        onExit: (_) => _zeige(null),
        child: ListenableBuilder(
          listenable: Listenable.merge([_neigung, _nach]),
          child: RepaintBoundary(child: widget.child),
          builder: (context, karte) {
            final s = _neigung.value + _hand;
            final (x, y) = (s.dx.clamp(-1.0, 1.0), s.dy.clamp(-1.0, 1.0));
            final licht = math.min(1.0, s.distance);
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateX(-y * widget.kraft)
                ..rotateY(x * widget.kraft),
              child: Stack(
                children: [
                  karte!,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          backgroundBlendMode: BlendMode.plus,
                          gradient: RadialGradient(
                            center: Alignment(x * 1.1, y * 1.1),
                            radius: 0.9,
                            colors: [widget.glanz.withValues(alpha: 0.3 * licht), widget.glanz.withValues(alpha: 0)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
