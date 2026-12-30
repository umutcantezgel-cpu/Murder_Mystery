import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../geraet/fernseher.dart';
import '../stil/eingabe.dart';
import 'rechner.dart';

/// Vergrößert die ganze Oberfläche auf großen Fenstern, wie es ein PC-Spiel tut:
/// Gestaltet ist für 1280 × 800 (Steam Deck). Ein Bildschirm mit 1920 × 1080 zeigt
/// dasselbe Bild 1,35-fach statt einer schmalen Spalte in winziger Schrift.
///
/// Am Fernseher ist das Bild immer [Fernseher.hoehe] Einheiten hoch, der Rand bleibt frei.
/// Kleinere Fenster bleiben, wie sie sind; dort greifen die schmalen Layouts.
/// Der Faktor aus den Einstellungen ([Rechner.groesse]) kommt dazu.
class AnzeigeSkala extends StatelessWidget {
  const AnzeigeSkala({super.key, required this.child});

  final Widget child;

  /// Gestaltungsgröße eines großen Fensters.
  static const entwurf = Size(1280, 800);

  /// Faktor für ein Fenster von [groesse] mit dem Wunsch [wunsch] der Person.
  static double faktor(Size groesse, double wunsch) {
    if (Fernseher.ist) return groesse.height / Fernseher.hoehe * wunsch;
    if (groesse.width < entwurf.width || groesse.height < 600) return 1;
    final passend = math.min(groesse.width / entwurf.width, groesse.height / entwurf.height);
    return (math.max(1.0, passend) * wunsch).clamp(0.85, 4.0);
  }

  @override
  Widget build(BuildContext context) {
    if (!Rechner.skaliert) return child;
    final r = Rechner.instanz;
    return ListenableBuilder(
      listenable: Listenable.merge([r.groesse, r.ruhig]),
      builder: (context, _) {
        final mq = MediaQuery.of(context);
        final f = faktor(mq.size, r.groesse.value);
        final innen = mq.size / f, rand = Fernseher.ist ? Fernseher.rand : EdgeInsets.zero;
        // Immer derselbe Baum, auch beim Faktor 1: Beim Ziehen am Fenster darf kein
        // Zustand verloren gehen.
        return FittedBox(
          fit: BoxFit.fill,
          child: SizedBox.fromSize(
            size: innen,
            child: MediaQuery(
              data: mq.copyWith(
                size: innen,
                devicePixelRatio: mq.devicePixelRatio * f,
                padding: mq.padding / f + rand,
                viewPadding: mq.viewPadding / f + rand,
                viewInsets: mq.viewInsets / f,
                disableAnimations: mq.disableAnimations || r.ruhig.value,
                // Ein gesperrter Knopf behält die Wahl, auch im Browser. Sonst spränge sie auf „Zurück“ daneben.
                navigationMode: Eingabe.tastatur || Fernseher.ist ? NavigationMode.directional : null,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
