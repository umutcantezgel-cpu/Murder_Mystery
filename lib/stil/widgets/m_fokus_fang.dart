import 'package:flutter/material.dart';

import '../fokus_rahmen.dart';
import 'm_rahmen.dart' show RahmenKnopf;

/// Zurück mit Escape oder der B-Taste des Controllers. Wer in seinem Bereich
/// selbst etwas zu schließen hat, fängt ihn mit `Actions` ab.
class MZurueckIntent extends Intent {
  const MZurueckIntent();
}

/// Sucht in einem Bereich den Knopf, der ohne Wahl am nächsten liegt.
abstract final class MFokus {
  /// Der erste freie Hauptknopf unter [bereich], sonst der erste Knopf.
  static FocusNode? hauptknopf(FocusNode bereich) {
    final knoten = [for (final k in bereich.traversalDescendants) if (k.context != null) k];
    return knoten.where(_istHaupt).firstOrNull ?? knoten.firstOrNull;
  }

  static bool _istHaupt(FocusNode k) {
    var haupt = false;
    var schritte = 0;
    k.context!.visitAncestorElements((e) {
      if (e.widget case final RahmenKnopf knopf) {
        haupt = knopf.hauptaktion;
        return false;
      }
      return ++schritte < 60;
    });
    return haupt;
  }
}

/// Nimmt den Fokus, solange dieses Fenster offen ist, und gibt ihn danach
/// zurück. Für Karten, die ohne eigene Seite über der Szene liegen: Sonst
/// steuern die Pfeile weiter den Detektiv statt der Knöpfe.
class MFokusFang extends StatefulWidget {
  const MFokusFang({super.key, required this.child, this.onZurueck});

  final Widget child;

  /// Escape in diesem Fenster; ohne Angabe gilt das Zurück der Seite.
  final VoidCallback? onZurueck;

  @override
  State<MFokusFang> createState() => _MFokusFangState();
}

class _MFokusFangState extends State<MFokusFang> {
  final _bereich = FocusScopeNode(debugLabel: 'MFokusFang');
  FocusNode? _vorher;

  @override
  void initState() {
    super.initState();
    _vorher = FocusManager.instance.primaryFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ziel = FokusRahmen.sichtbar ? MFokus.hauptknopf(_bereich) : null;
      if (ziel == null) {
        _bereich.requestFocus();
      } else {
        ziel.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    final vorher = _vorher;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final jetzt = FocusManager.instance.primaryFocus;
      // Hat schon etwas anderes den Fokus (die nächste Karte), bleibt es dabei.
      if ((jetzt == null || jetzt is FocusScopeNode) && vorher != null && vorher.context != null && vorher.canRequestFocus) vorher.requestFocus();
    });
    _bereich.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fang = FocusScope(node: _bereich, child: widget.child);
    final zurueck = widget.onZurueck;
    if (zurueck == null) return fang;
    return Actions(
      actions: {MZurueckIntent: CallbackAction<MZurueckIntent>(onInvoke: (_) => zurueck())},
      child: fang,
    );
  }
}
