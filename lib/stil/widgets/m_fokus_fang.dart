import 'dart:async';

import 'package:flutter/material.dart';

import '../fokus_rahmen.dart';
import 'm_rahmen.dart' show RahmenKnopf, RahmenNebensache, RahmenSzene;

/// Zurück mit Escape oder der B-Taste des Controllers. Wer in seinem Bereich
/// selbst etwas zu schließen hat, fängt ihn mit `Actions` ab.
class MZurueckIntent extends Intent {
  const MZurueckIntent();
}

/// Sucht in einem Bereich den Knopf, der ohne Wahl am nächsten liegt.
abstract final class MFokus {
  /// Der erste freie Hauptknopf unter [bereich] oder die spielbare Szene. Ist keiner frei, fehlt noch eine
  /// Wahl: dann die erste Karte im Inhalt, sonst der erste freie Knopf.
  static FocusNode? hauptknopf(FocusNode bereich) {
    FocusNode? karte;
    FocusNode? knopf;
    for (final k in bereich.traversalDescendants) {
      if (k.context == null || k is FocusScopeNode) continue;
      switch (_art(k)) {
        case RahmenKnopf(gesperrt: true) || RahmenNebensache():
          continue;
        case RahmenKnopf(hauptaktion: true) || RahmenSzene():
          return k;
        case RahmenKnopf():
          knopf ??= k;
        default:
          karte ??= k;
      }
    }
    return karte ?? knopf;
  }

  /// Der freie Knopf unter [bereich], der [mitte] am nächsten liegt.
  static FocusNode? naechster(FocusNode bereich, Offset mitte) {
    FocusNode? bester;
    var weite = double.infinity;
    for (final k in bereich.traversalDescendants) {
      if (k is FocusScopeNode || !(k.context?.mounted ?? false)) continue;
      final art = _art(k);
      if (art is RahmenSzene || (art is RahmenKnopf && art.gesperrt)) continue;
      final d = k.rect.center - mitte;
      // Untereinander liegt meist, was zusammengehört: quer zählt nur halb.
      final w = d.dy.abs() + d.dx.abs() / 2;
      if (w < weite) (bester, weite) = (k, w);
    }
    return bester;
  }

  /// Gehören die Tasten gerade der Szene?
  static bool inSzene(FocusNode k) => _art(k) is RahmenSzene;

  /// Liegt der Fokus auf einem Knopf, der gerade nichts tut?
  static bool gesperrt(FocusNode k) => switch (_art(k)) {
        RahmenKnopf(:final gesperrt) => gesperrt,
        _ => false,
      };

  /// Der Knopf, die Nebensache oder die Szene, zu der dieser Fokus gehört.
  static Object? _art(FocusNode k) {
    Object? art;
    // Knöpfe sind innen viele Ebenen tief; am eigenen Bereich ist Schluss.
    k.context?.visitAncestorElements((e) {
      if (e.widget is RahmenKnopf || e.widget is RahmenNebensache || e.widget is RahmenSzene) art = e.widget;
      return art == null && e.widget is! FocusScope;
    });
    return art;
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
    final vorher = _vorher, aussen = _bereich.enclosingScope;
    // Erst wenn feststeht, wer den Fokus hat: Geht im selben Bild schon das nächste Fenster auf, behält es ihn.
    WidgetsBinding.instance.addPostFrameCallback((_) => scheduleMicrotask(() {
          final jetzt = FocusManager.instance.primaryFocus;
          if (jetzt != null && jetzt != aussen) return;
          if (vorher != null && vorher.canRequestFocus && (vorher.context?.mounted ?? false)) {
            vorher.requestFocus();
          } else if (aussen != null && FokusRahmen.sichtbar) {
            // Der Knopf von damals ist weg (er lag im Fenster davor): zurück in die Szene oder auf den Hauptknopf.
            MFokus.hauptknopf(aussen)?.requestFocus();
          }
        }));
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
