import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

/// Vor einem Ort, in dem man gleich herumläuft: Wer schon eine Richtungstaste drückt, will nicht erst den Knopf suchen.
/// Bleibt die Taste unten, geht die Figur danach gleich in diese Richtung.
class MLaufstart extends StatelessWidget {
  const MLaufstart({
    super.key,
    required this.onLos,
    this.pfeile = true,
    required this.child,
  });

  /// Null, solange der Ort noch nicht bereit ist.
  final VoidCallback? onLos;

  /// Aus, wo die Pfeile schon blättern.
  final bool pfeile;
  final Widget child;

  static const _buchstaben = [
    LogicalKeyboardKey.keyW,
    LogicalKeyboardKey.keyA,
    LogicalKeyboardKey.keyS,
    LogicalKeyboardKey.keyD,
  ];
  static const _pfeile = [
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  ];

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      if (onLos case final los?)
        for (final t in [..._buchstaben, if (pfeile) ..._pfeile])
          SingleActivator(t, includeRepeats: false): los,
    },
    child: child,
  );
}
