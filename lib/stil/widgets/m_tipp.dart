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
  Widget build(BuildContext context) => Actions(
        // Kein FocusableActionDetector: Der hält auf dem PC auch bei gesperrten Flächen mit den Pfeilen an.
        actions: {
          if (onTap case final tippen?)
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                tippen();
                return null;
              },
            ),
        },
        child: Focus(
          canRequestFocus: onTap != null,
          includeSemantics: false,
          child: MouseRegion(
            cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
          ),
        ),
      );
}
