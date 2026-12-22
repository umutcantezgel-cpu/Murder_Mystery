import 'package:flutter/material.dart';

/// Antippbare Fläche ohne eigenes Aussehen: wie ein [GestureDetector] mit
/// [onTap], dazu mit Tastatur und Controller erreichbar (Fokus, Eingabe) und mit
/// Handzeiger unter der Maus. Den Rahmen im Fokus zeichnet `FokusRahmen`.
class MTipp extends StatelessWidget {
  const MTipp({super.key, required this.onTap, required this.child});

  /// Ohne Aktion ist die Fläche gesperrt und nimmt keinen Fokus an.
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
        enabled: onTap != null,
        includeFocusSemantics: false,
        mouseCursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
      );
}
