import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../stil/eingabe.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/widgets/m_fokus_fang.dart';

/// Tasten auf Bildschirmen mit einer Szene, in der jemand selbst läuft: L führt zu den Knöpfen,
/// N ins Notizbuch, Escape von den Knöpfen zurück in die Szene.
class SzenenTasten extends StatelessWidget {
  const SzenenTasten({super.key, required this.szene, required this.frei, this.liste, this.notizbuch, required this.child});

  /// Fokus der Szene.
  final FocusNode szene;

  /// Läuft gerade jemand in der Szene? Sonst bleiben L und N stumm, und Escape gilt der Seite.
  final bool frei;
  final VoidCallback? liste;
  final VoidCallback? notizbuch;
  final Widget child;

  /// L bei einer Liste, die offen neben der Szene liegt: erst ihr erster Eintrag, noch einmal (oder
  /// wenn sie leer ist) der Hauptknopf der Seite.
  static void waehleIn(FocusNode liste) {
    FokusRahmen.zeigen();
    final eintrag = liste.hasFocus ? null : MFokus.hauptknopf(liste, szene: false);
    final seite = liste.enclosingScope;
    (eintrag ?? (seite == null ? null : MFokus.hauptknopf(seite, szene: false)))?.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Actions(
        actions: {MZurueckIntent: _SzeneZurueck(szene, frei, context)},
        child: CallbackShortcuts(
          bindings: {
            if (liste case final l? when frei) const SingleActivator(LogicalKeyboardKey.keyL, includeRepeats: false): l,
            if (notizbuch case final n? when frei) const SingleActivator(LogicalKeyboardKey.keyN, includeRepeats: false): n,
          },
          child: child,
        ),
      );
}

/// Escape: Steht die Wahl auf einem Knopf, geht sie zurück an die Szene; sonst gilt das Zurück der Seite.
class _SzeneZurueck extends Action<MZurueckIntent> {
  _SzeneZurueck(this.szene, this.frei, this.seite);

  final FocusNode szene;
  final bool frei;
  final BuildContext seite;

  @override
  void invoke(MZurueckIntent intent) {
    // Am Handy gibt es keine Wahl mit Tasten: Dort ist Zurück gleich das der Seite.
    if (frei && (Eingabe.tastatur || FokusRahmen.sichtbar) && !szene.hasFocus && szene.context != null) {
      szene.requestFocus();
    } else {
      Actions.maybeInvoke(seite, intent);
    }
  }
}
