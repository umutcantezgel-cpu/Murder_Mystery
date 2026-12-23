import 'package:flutter/material.dart';

import '../stil/tokens.dart';
import 'neigung.dart';

/// Eine Ebene der [TiefenBuehne].
class TiefenEbene {
  const TiefenEbene({required this.weite, required this.child});

  /// So viele Pixel wandert die Ebene bei vollem Ausschlag. Hinten eine kleine
  /// positive Zahl, vorn eine negative: Gegenläufige Ebenen wirken tief.
  final double weite;
  final Widget child;
}

/// Bild aus mehreren Ebenen, die sich beim Kippen des Geräts (am PC mit der Maus)
/// gegeneinander verschieben, als schaute man in einen Raum.
///
/// Jede Ebene füllt die Bühne und ist um ihre [TiefenEbene.weite] größer, damit
/// am Rand nie etwas fehlt. Bei „Bewegung reduzieren“ steht alles still.
class TiefenBuehne extends StatefulWidget {
  const TiefenBuehne({super.key, required this.ebenen, this.neigung});

  final List<TiefenEbene> ebenen;

  /// Vorgabe: [Neigung.instanz].
  final Neigung? neigung;

  @override
  State<TiefenBuehne> createState() => _TiefenBuehneState();
}

class _TiefenBuehneState extends State<TiefenBuehne> with SingleTickerProviderStateMixin {
  /// Am PC springt die Maus; die Bühne gleitet hinterher.
  late final AnimationController _nach = AnimationController(vsync: this, duration: const Duration(milliseconds: 350))..value = 1;
  Offset _von = Offset.zero, _nachOrt = Offset.zero;

  Neigung get _neigung => widget.neigung ?? Neigung.instanz;

  @override
  void dispose() {
    _nach.dispose();
    super.dispose();
  }

  Offset get _gleitend => Offset.lerp(_von, _nachOrt, Curves.easeOutCubic.transform(_nach.value))!;

  void _zeige(Offset? ort) {
    _von = _gleitend;
    _nachOrt = ort ?? Offset.zero;
    _nach.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final still = MBewegung.ruhig(context);
    Widget ebene(TiefenEbene e, Offset ort) {
      final rand = -e.weite.abs();
      return Positioned(
        left: rand,
        right: rand,
        top: rand,
        bottom: rand,
        child: Transform.translate(offset: ort * e.weite, child: RepaintBoundary(child: e.child)),
      );
    }

    Widget buehne(Offset ort) => ClipRect(child: Stack(fit: StackFit.expand, children: [for (final e in widget.ebenen) ebene(e, ort)]));
    if (still) return buehne(Offset.zero);
    return MouseRegion(
      opaque: false,
      onHover: (e) {
        final g = context.size;
        if (g != null && !g.isEmpty) _zeige(Offset(e.localPosition.dx / g.width * 2 - 1, e.localPosition.dy / g.height * 2 - 1));
      },
      onExit: (_) => _zeige(null),
      child: ListenableBuilder(
        listenable: Listenable.merge([_neigung, _nach]),
        builder: (context, _) {
          final ort = _neigung.value - _gleitend;
          return buehne(Offset(ort.dx.clamp(-1, 1), ort.dy.clamp(-1, 1)));
        },
      ),
    );
  }
}
