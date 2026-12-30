import 'dart:async';

import 'package:flutter/material.dart';

import '../klang/kapitelstimme.dart';

/// Leiht den Handgriffen die Stimmen des Kapitels, in dem sie vorkommen: Was auf
/// einem Fund steht, wird vorgelesen, und wer befragt wird, spricht selbst.
///
/// Gesprochen wird, was im Band liegt (`werkstatt/stimme.py`, `griffzeilen`).
/// Alles andere, auch jede Bedienhilfe, bleibt stumm.
class Vorleser extends InheritedWidget {
  const Vorleser({super.key, required this.stimme, required super.child});

  final Kapitelstimme? stimme;

  /// Die geliehenen Stimmen, um sie einer Seite mitzugeben, die über allem liegt.
  static Kapitelstimme? von(BuildContext context) => _von(context);

  static Kapitelstimme? _von(BuildContext context) => context.getInheritedWidgetOfExactType<Vorleser>()?.stimme;

  /// Liest [text] vor, als [wer] oder als Erzähler, je nachdem, was aufgenommen
  /// ist. Gibt zurück, wie lange das dauert, oder `null`, wenn es still bleibt.
  static Duration? lies(BuildContext context, String text, {String? wer}) {
    final s = _von(context);
    if (s == null || text.isEmpty) return null;
    final person = s.hat(wer, text) ? wer : null;
    if (!s.hat(person, text)) return null;
    // Nicht mitten im Aufbau: Wer der Stimme zuhört, zeichnet sich neu.
    scheduleMicrotask(() => s.sprich(person, text));
    return s.dauer(person, text);
  }

  /// Wie lange [wer] für [text] braucht, ohne ihn zu sprechen.
  static Duration? dauer(BuildContext context, String text, {String? wer}) => switch (_von(context)) {
    final s? when s.hat(wer, text) => s.dauer(wer, text),
    _ => null,
  };

  /// Jemand legt den Fund weg oder redet dazwischen.
  static void still(BuildContext context) => _von(context)?.stopp();

  @override
  bool updateShouldNotify(Vorleser oldWidget) => false;
}
