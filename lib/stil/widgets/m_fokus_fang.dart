import 'dart:async';

import 'package:flutter/material.dart';

import '../fokus_rahmen.dart';
import '../tokens.dart';
import 'm_knopf.dart' show MKnopf, MKnopfArt;
import 'm_rahmen.dart' show RahmenKnopf, RahmenNebensache;

/// Zurück mit Escape oder der B-Taste des Controllers. Wer in seinem Bereich
/// selbst etwas zu schließen hat, fängt ihn mit `Actions` ab.
class MZurueckIntent extends Intent {
  const MZurueckIntent();
}

/// Pause mit Start am Controller oder der Pause-Taste. Der Abend fängt sie ab und zeigt seine
/// Pausenkarte; überall sonst gilt sie als [MZurueckIntent].
class MPauseIntent extends Intent {
  const MPauseIntent();
}

/// Sucht in einem Bereich den Knopf, der ohne Wahl am nächsten liegt.
abstract final class MFokus {
  static final _szenen = Expando<bool>('Szene');

  /// Legt die Wahl ab, etwa ein Textfeld, bevor die Seite wechselt. Ist nichts gewählt, bleibt es dabei: Mit `unfocus()`
  /// gäbe die ganze Seite die Tasten ab, und danach hörte sie auf keine mehr.
  static void loslassen() {
    final k = FocusManager.instance.primaryFocus;
    if (k is! FocusScopeNode) k?.unfocus();
  }

  /// Meldet [k] als Szene, in der jemand selbst läuft: Ist sie frei, gehören ihr die Tasten.
  static void alsSzene(FocusNode k) => _szenen[k] = true;

  /// Der erste freie Hauptknopf unter [bereich] oder, wenn [szene] gilt, die spielbare Szene. Ist keiner frei, fehlt noch eine
  /// Wahl: dann die erste Karte im Inhalt, sonst der erste freie Knopf. Fragt ein Fenster nach etwas Endgültigem
  /// ([MKnopfArt.gefahr]), liegt die Wahl nie schon auf dem Ja: Wer nur die eine Taste drückt, bleibt beim Nein.
  static FocusNode? hauptknopf(FocusNode bereich, {bool szene = true}) {
    FocusNode? karte;
    FocusNode? knopf;
    FocusNode? gefahr;
    for (final k in bereich.traversalDescendants) {
      if (k.context == null || k is FocusScopeNode) continue;
      if (inSzene(k)) {
        if (szene) return k;
        continue;
      }
      switch (_art(k)) {
        case RahmenKnopf(gesperrt: true) || RahmenNebensache():
          continue;
        case MKnopf(art: MKnopfArt.gefahr) when ModalRoute.of(k.context!) is PopupRoute:
          gefahr ??= k;
        case RahmenKnopf(hauptaktion: true):
          return k;
        case RahmenKnopf():
          knopf ??= k;
        default:
          karte ??= k;
      }
    }
    return karte ?? knopf ?? gefahr;
  }

  /// Der freie Knopf unter [bereich], der [mitte] am nächsten liegt. Ohne [nebensachen] zählen
  /// Vorleseknopf, Schalter und Schließen nicht mit.
  static FocusNode? naechster(FocusNode bereich, Offset mitte, {bool nebensachen = true}) {
    FocusNode? bester;
    var weite = double.infinity;
    for (final k in bereich.traversalDescendants) {
      if (k is FocusScopeNode || inSzene(k) || !(k.context?.mounted ?? false)) continue;
      final art = _art(k);
      if (art is RahmenKnopf && art.gesperrt || !nebensachen && art is RahmenNebensache) continue;
      final d = k.rect.center - mitte;
      // Untereinander liegt meist, was zusammengehört: quer zählt nur halb.
      final w = d.dy.abs() + d.dx.abs() / 2;
      if (w < weite) (bester, weite) = (k, w);
    }
    return bester;
  }

  /// Gehören die Tasten gerade der Szene?
  static bool inSzene(FocusNode k) => _szenen[k] ?? false;
  static bool get szeneVorn => switch (FocusManager.instance.primaryFocus) { final k? => inSzene(k), null => false };

  static final _zurueck = Expando<bool Function()>('Zurück der Fernbedienung');

  /// Solange die Tasten [k] gehören, fragt die Zurück-Taste der Fernbedienung zuerst [tu]. Damit kommt man aus einer Fläche,
  /// die alle Pfeile braucht, zu den Knöpfen daneben. Gibt es dort nichts, meldet [tu] `false`.
  static void beiZurueck(FocusNode k, bool Function() tu) => _zurueck[k] = tu;

  /// Hat eine Fläche um [k] die Zurück-Taste gebraucht?
  static bool zurueckIn(FocusNode k) => [k, ...k.ancestors].any((x) => _zurueck[x]?.call() ?? false);

  /// Ist das ein freier Hauptknopf?
  static bool istHaupt(FocusNode k) => switch (_art(k)) {
        RahmenKnopf(hauptaktion: true, :final gesperrt) => !gesperrt,
        _ => false,
      };

  /// Ist unter [bereich] der Hauptknopf noch gesperrt, weil eine Wahl fehlt? Er selbst nimmt dann keinen Fokus an.
  static bool wartetAufWahl(FocusNode bereich) => bereich.descendants.any((k) => k.context != null && k is! FocusScopeNode && switch (_art(k)) {
        RahmenKnopf(hauptaktion: true, :final gesperrt) => gesperrt,
        _ => false,
      });

  /// Gehört dieser Fokus zu etwas, womit niemand anfängt (Schließen, Schalter)?
  static bool nebensache(FocusNode k) => _art(k) is RahmenNebensache;

  /// Liegt der Fokus auf einem Knopf, der gerade nichts tut?
  static bool gesperrt(FocusNode k) => switch (_art(k)) {
        RahmenKnopf(:final gesperrt) => gesperrt,
        _ => false,
      };

  /// Der Knopf oder die Nebensache, zu der dieser Fokus gehört.
  static Object? _art(FocusNode k) {
    Object? art;
    // Knöpfe sind innen viele Ebenen tief; am eigenen Bereich ist Schluss.
    k.context?.visitAncestorElements((e) {
      if (e.widget is RahmenKnopf || e.widget is RahmenNebensache) art = e.widget;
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
      // Liegt gerade ein Dialog über der Seite, behält er die Tasten; dieses Fenster ist danach dran.
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
        _bereich.enclosingScope?.setFirstFocus(_bereich);
        return;
      }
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

/// Was Zurück auf dieser Seite tut: die Geste von Android, Escape und B am Controller. Je Seite nur eine davon,
/// sonst antworten alle zugleich. Fenster auf der Seite schließen sich über [MFokusFang.onZurueck] selbst.
class MZurueck extends StatelessWidget {
  const MZurueck({super.key, required this.onZurueck, required this.child});
  final VoidCallback onZurueck;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (weg, _) {
      if (!weg) onZurueck();
    },
    child: child,
  );
}

/// [MZurueck] für Karten, auf denen man läuft: Am Rand wischt man leicht aus Versehen. Der erste Griff zeigt darum nur
/// [hinweis], erst der zweite verlässt die Seite.
class MZweimalZurueck extends StatefulWidget {
  const MZweimalZurueck({super.key, required this.vorher, required this.onRaus, required this.hinweis, required this.child});

  /// Erledigt den Griff auf der Seite selbst und meldet dann `true`.
  final bool Function() vorher;
  final VoidCallback onRaus;
  final String hinweis;
  final Widget child;

  @override
  State<MZweimalZurueck> createState() => _MZweimalZurueckState();
}

class _MZweimalZurueckState extends State<MZweimalZurueck> {
  Timer? _wartet;

  @override
  void dispose() {
    _wartet?.cancel();
    super.dispose();
  }

  void _zurueck() {
    if (widget.vorher()) return;
    if (_wartet != null) return widget.onRaus();
    setState(() => _wartet = Timer(const Duration(seconds: 3), () => setState(() => _wartet = null)));
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: _zurueck,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_wartet != null)
          Positioned(
            left: MMass.s24,
            right: MMass.s24,
            bottom: MediaQuery.paddingOf(context).bottom + MMass.s32,
            child: IgnorePointer(
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(color: Color(0xF20B0A0F), borderRadius: BorderRadius.all(Radius.circular(6))),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: MMass.s20, vertical: MMass.s12),
                      child: Text(widget.hinweis, textAlign: TextAlign.center, style: MSchrift.von(context).text),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
