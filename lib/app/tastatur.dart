import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../stil/fokus_rahmen.dart';
import '../stil/widgets/roll_flaeche.dart';
import 'rechner.dart';

/// Bedienung mit Tastatur und Controller für alle Bildschirme.
///
/// - Pfeile wandern zum nächsten Knopf in dieser Richtung. Liegt dazwischen noch
///   ungelesener Text, rollt die Seite zuerst weiter.
/// - Eingabe und Leertaste drücken, Escape geht zurück (wie die Zurück-Taste von Android).
/// - Bild auf und Bild ab rollen, F11 und Alt+Eingabe schalten das Vollbild.
///
/// Der Controller kommt über Steam Input: Die mitgelieferte Belegung
/// (`steam/controller/`) legt Kreuz, Stick und Tasten auf genau diese Tasten.
class Tastatur extends StatefulWidget {
  const Tastatur({super.key, required this.child, required this.zurueck});

  final Widget child;

  /// Zurück; `false`, wenn es nichts gibt, wohin man zurück könnte.
  final Future<bool> Function() zurueck;

  @override
  State<Tastatur> createState() => _TastaturState();
}

class _ZurueckIntent extends Intent {
  const _ZurueckIntent();
}

class _SeiteIntent extends Intent {
  const _SeiteIntent(this.anteil);

  /// Anteil der sichtbaren Höhe, negativ nach oben.
  final double anteil;
}

class _TastaturState extends State<Tastatur> {
  static const _tasten = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(TraversalDirection.up),
    SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(TraversalDirection.down),
    SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(TraversalDirection.left),
    SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(TraversalDirection.right),
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.escape): _ZurueckIntent(),
    SingleActivator(LogicalKeyboardKey.pageUp): _SeiteIntent(-0.8),
    SingleActivator(LogicalKeyboardKey.pageDown): _SeiteIntent(0.8),
  };

  late final _regel = ReadingOrderTraversalPolicy(requestFocusCallback: _waehle);
  TraversalDirection? _richtung;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_vollbildTaste);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_vollbildTaste);
    super.dispose();
  }

  bool _vollbildTaste(KeyEvent e) {
    if (e is! KeyDownEvent || !Rechner.aktiv) return false;
    final alt = HardwareKeyboard.instance.isAltPressed;
    if (e.logicalKey == LogicalKeyboardKey.f11 || (alt && e.logicalKey == LogicalKeyboardKey.enter)) {
      unawaited(Rechner.instanz.vollbildUmschalten());
      return true;
    }
    return false;
  }

  /// Schreibt die Person gerade? Dann gehören Pfeile und Eingabe dem Textfeld.
  static bool get _imTextfeld => primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;

  /// Bekommt den gefundenen Knopf, bevor er den Fokus erhält. Liegt er weit
  /// außerhalb des Sichtbaren oder in der Fußleiste, obwohl der Text noch
  /// weitergeht, rollt die Seite erst ein Stück.
  void _waehle(FocusNode knoten, {ScrollPositionAlignmentPolicy? alignmentPolicy, double? alignment, Duration? duration, Curve? curve}) {
    final r = _richtung;
    final ziel = knoten.context;
    if (r != null && ziel != null && (r == TraversalDirection.down || r == TraversalDirection.up)) {
      final runter = r == TraversalDirection.down;
      final rolle = RollFlaeche.aktive(ziel);
      if (rolle != null && rolle.rest(unten: runter) > 8) {
        final sicht = rolle.sichtbar;
        final feld = knoten.rect;
        final fern = !rolle.enthaelt(ziel) || (runter ? feld.top > sicht.bottom + sicht.height * 0.15 : feld.bottom < sicht.top - sicht.height * 0.15);
        if (fern) {
          rolle.rolle(runter ? 0.55 : -0.55);
          return;
        }
      }
    }
    knoten.requestFocus();
    if (ziel == null || Scrollable.maybeOf(ziel) == null) return;
    final ruhig = MediaQuery.disableAnimationsOf(ziel);
    final dauer = ruhig ? Duration.zero : const Duration(milliseconds: 180);
    unawaited(Scrollable.ensureVisible(ziel, alignment: 0.5, duration: dauer, curve: Curves.easeOutCubic));
  }

  void _gehe(TraversalDirection r) {
    FokusRahmen.zeigen();
    final jetzt = primaryFocus;
    if (jetzt == null) return;
    _richtung = r;
    try {
      if (!jetzt.focusInDirection(r)) {
        final ort = jetzt.context;
        if (ort != null && (r == TraversalDirection.up || r == TraversalDirection.down)) {
          RollFlaeche.aktive(ort)?.rolle(r == TraversalDirection.down ? 0.55 : -0.55);
        }
      }
    } finally {
      _richtung = null;
    }
  }

  @override
  Widget build(BuildContext context) => Shortcuts(
        shortcuts: _tasten,
        child: Actions(
          actions: {
            DirectionalFocusIntent: _Pfeil(_gehe),
            _ZurueckIntent: CallbackAction<_ZurueckIntent>(
              onInvoke: (_) {
                if (_imTextfeld) {
                  primaryFocus?.unfocus();
                } else {
                  unawaited(widget.zurueck());
                }
                return null;
              },
            ),
            _SeiteIntent: CallbackAction<_SeiteIntent>(
              onInvoke: (i) {
                final ort = primaryFocus?.context;
                if (ort != null) RollFlaeche.aktive(ort)?.rolle(i.anteil);
                return null;
              },
            ),
          },
          child: FocusTraversalGroup(policy: _regel, child: FokusRahmen(child: widget.child)),
        ),
      );
}

class _Pfeil extends Action<DirectionalFocusIntent> {
  _Pfeil(this.gehe);

  final void Function(TraversalDirection) gehe;

  @override
  bool isEnabled(DirectionalFocusIntent intent) => !_TastaturState._imTextfeld && SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle;

  @override
  void invoke(DirectionalFocusIntent intent) => gehe(intent.direction);
}
