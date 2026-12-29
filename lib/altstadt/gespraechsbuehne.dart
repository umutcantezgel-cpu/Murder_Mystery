import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../einsatz/bausteine.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';

/// Ein Gespräch wie im Film: links [gegenueber], rechts der eigene Detektiv ([ich]), dazwischen die Tafel mit dem Text.
/// Wer redet, steht im Licht. Am Rechner stehen beide groß am Bildrand, auf dem Handy hinter der Tafel.
class Gespraechsbuehne extends StatelessWidget {
  const Gespraechsbuehne({super.key, required this.gegenueber, required this.wer, required this.ich, required this.dran, this.waehlt = false, required this.spricht, required this.fokus, required this.child});

  /// Aussehen und Kennung dessen, mit dem man redet. `null`: Nur jemand erzählt.
  final LookDef? gegenueber;
  final String? wer;
  final LookDef ich;

  /// Wer gerade das Wort hat. Der andere hört im Halbdunkel zu.
  final Redner dran;

  /// Der Detektiv sucht sich gerade eine Antwort aus.
  final bool waehlt;

  /// Wann sich an der Stimme etwas ändert, und ob gerade jemand zu hören ist.
  final (Listenable, bool Function()) spricht;

  /// Ändert sich, wenn neue Knöpfe dastehen.
  final Object fokus;
  final Widget child;

  Widget _bueste(BuildContext context, LookDef look, double gross, {required bool redner, required bool hell, required bool rechts}) {
    final f = MFarben.von(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(look),
      tween: Tween(begin: 0, end: 1),
      duration: MBewegung.normal(context),
      curve: Curves.easeOutCubic,
      builder: (context, k, kind) => Opacity(opacity: k, child: Transform.translate(offset: Offset((rechts ? 60 : -60) * (1 - k), 0), child: kind)),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: hell ? 1 : 0),
        duration: MBewegung.normal(context),
        // Durchsichtig wäre falsch: Die Straße dahinter schiene durchs Gesicht.
        builder: (context, k, kind) => ColorFiltered(
          colorFilter: ColorFilter.mode(Color.lerp(Color.lerp(f.grund, Colors.white, 0.42), Colors.white, k)!, BlendMode.modulate),
          child: Transform.scale(scale: 0.94 + 0.06 * k, alignment: Alignment.bottomCenter, child: kind),
        ),
        child: Transform.flip(
          flipX: rechts,
          child: ListenableBuilder(
            listenable: spricht.$1,
            builder: (_, _) => LebendesPortrait(look: look, size: gross, spricht: redner && spricht.$2(), kante: f.akzent, accent: f.akzent),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, platz) {
      final w = platz.maxWidth, h = platz.maxHeight, gross = w >= 1000 && h >= 560;
      final f = MFarben.von(context), er = gegenueber;
      Widget paar(double links, double rechts, double hinaus) => ExcludeSemantics(
        child: IgnorePointer(
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              Positioned(right: -hinaus, bottom: 0, child: _bueste(context, ich, rechts, redner: dran == Redner.ich, hell: waehlt || dran == Redner.ich, rechts: true)),
              if (er != null)
                Positioned(
                  left: -hinaus,
                  bottom: 0,
                  child: AnimatedSwitcher(
                    duration: MBewegung.normal(context),
                    layoutBuilder: mBlendstapel,
                    child: KeyedSubtree(key: ValueKey(wer), child: _bueste(context, er, links, redner: dran == Redner.er, hell: dran != Redner.ich, rechts: false)),
                  ),
                ),
            ],
          ),
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [f.grund.withValues(alpha: 0.12), f.grund.withValues(alpha: 0.42), f.grund.withValues(alpha: 0.9)],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          if (gross) paar(math.min(h * 0.84, w * 0.44), math.min(h * 0.78, w * 0.41), w * 0.06),
          Auflage(
            unten: true,
            breite: gross ? math.min(780, w * 0.5) : 780,
            fokus: fokus,
            darueber: gross
                ? null
                : LayoutBuilder(
                    builder: (context, rest) {
                      final g = math.min(rest.maxHeight, math.min(rest.maxWidth * 0.6, 340.0));
                      return g < 72 ? const SizedBox.shrink() : paar(g, g * 0.86, 0);
                    },
                  ),
            child: child,
          ),
        ],
      );
    },
  );
}

/// Wer in einem Gespräch das Wort hat.
enum Redner { er, ich, niemand }
