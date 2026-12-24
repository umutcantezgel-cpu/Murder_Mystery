import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../stil/eingabe.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/widgets/m_abschnitt.dart';
import '../stil/widgets/m_fokus_fang.dart';
import '../stil/widgets/roll_flaeche.dart';
import 'rechner.dart';
import 'schreibmaschine.dart';
import 'steuergeraet.dart';

/// Bedienung mit Tastatur und Controller für alle Bildschirme.
///
/// - Pfeile wandern zum nächsten Knopf in dieser Richtung. Liegt dazwischen noch
///   ungelesener Text, rollt die Seite zuerst weiter.
/// - Eingabe und Leertaste drücken; ist noch nichts gewählt, wählt Eingabe den Hauptknopf. Escape geht zurück (wie die Zurück-Taste von Android).
/// - Bild auf und Bild ab rollen, F11 und Alt+Eingabe schalten das Vollbild.
///
/// Der Controller drückt dieselben Tasten ([Steuergeraet]).
class Tastatur extends StatefulWidget {
  const Tastatur({super.key, required this.child, required this.zurueck});

  final Widget child;

  /// Zurück; `false`, wenn es nichts gibt, wohin man zurück könnte.
  final Future<bool> Function() zurueck;

  @override
  State<Tastatur> createState() => _TastaturState();
}

/// Eigene Absicht statt [DirectionalFocusIntent]: Die nimmt sonst jedes Textfeld an sich.
class _PfeilIntent extends Intent {
  const _PfeilIntent(this.richtung);

  final TraversalDirection richtung;
}

class _DrueckenIntent extends Intent {
  const _DrueckenIntent();
}

class _SeiteIntent extends Intent {
  const _SeiteIntent(this.anteil);

  /// Anteil der sichtbaren Höhe, negativ nach oben.
  final double anteil;
}

class _TastaturState extends State<Tastatur> with WidgetsBindingObserver {
  static const _tasten = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.arrowUp): _PfeilIntent(TraversalDirection.up),
    SingleActivator(LogicalKeyboardKey.arrowDown): _PfeilIntent(TraversalDirection.down),
    SingleActivator(LogicalKeyboardKey.arrowLeft): _PfeilIntent(TraversalDirection.left),
    SingleActivator(LogicalKeyboardKey.arrowRight): _PfeilIntent(TraversalDirection.right),
    SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false): _DrueckenIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false): _DrueckenIntent(),
    SingleActivator(LogicalKeyboardKey.escape, includeRepeats: false): MZurueckIntent(),
    SingleActivator(LogicalKeyboardKey.pause, includeRepeats: false): MPauseIntent(),
    SingleActivator(LogicalKeyboardKey.pageUp): _SeiteIntent(-0.8),
    SingleActivator(LogicalKeyboardKey.pageDown): _SeiteIntent(0.8),
  };

  late final _regel = ReadingOrderTraversalPolicy(requestFocusCallback: _waehle);
  TraversalDirection? _richtung;
  bool _gerollt = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_vollbildTaste);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_vollbildTaste);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  late final _zurueckAction = CallbackAction<MZurueckIntent>(onInvoke: (_) => _zurueck());

  /// Die Zurück-Geste von Android tut dasselbe wie Escape: Erst schließt sich das Fenster, das obenauf liegt. Nur wenn
  /// keins offen ist, entscheidet die Seite (`MZurueck`) oder der Router.
  @override
  Future<bool> didPopRoute() async {
    final ort = primaryFocus?.context;
    if (ort == null || !ort.mounted) return false;
    final fenster = Actions.maybeFind<MZurueckIntent>(ort);
    if (fenster == null || identical(fenster, _zurueckAction)) return false;
    return Actions.of(ort).invokeActionIfEnabled(fenster, const MZurueckIntent(), ort).$1;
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
  static EditableText? get _textfeld => primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>();
  static bool get _imTextfeld => _textfeld != null;

  /// Bekommt den gefundenen Knopf, bevor er den Fokus erhält. Liegt er weit
  /// außerhalb des Sichtbaren oder in der Fußleiste, obwohl der Text noch
  /// weitergeht, rollt die Seite erst ein Stück.
  void _waehle(FocusNode gefunden, {ScrollPositionAlignmentPolicy? alignmentPolicy, double? alignment, Duration? duration, Curve? curve}) {
    final r = _richtung;
    // Ist noch nichts gewählt, beginnt man beim ersten Eintrag, nicht beim Schließen oben in der Ecke.
    final beginn = r != null && primaryFocus is FocusScopeNode && MFokus.nebensache(gefunden);
    final knoten = beginn ? MFokus.hauptknopf(primaryFocus!, szene: false) ?? gefunden : gefunden;
    final ziel = knoten.context;
    if (r != null && ziel != null && (r == TraversalDirection.down || r == TraversalDirection.up)) {
      final runter = r == TraversalDirection.down;
      final rolle = RollFlaeche.aktive(ziel);
      if (rolle != null && rolle.rest(unten: runter) > 8) {
        final sicht = rolle.sichtbar;
        final feld = knoten.rect;
        final jetzt = primaryFocus;
        // Von einem Knopf der Fußleiste zum nächsten geht es ohne Umweg über den Text.
        final imFuss = jetzt is! FocusScopeNode && jetzt?.context != null && !rolle.enthaelt(jetzt!.context!);
        final fern = !rolle.enthaelt(ziel) ? !imFuss : (runter ? feld.top > sicht.bottom + sicht.height * 0.15 : feld.bottom < sicht.top - sicht.height * 0.15);
        if (fern) {
          rolle.rolle(runter ? 0.55 : -0.55);
          _gerollt = true;
          return;
        }
      }
    }
    FokusRahmen.waehle(knoten);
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
    _gerollt = false;
    // Eine Fläche, die ringsherum selbst auf Tasten hört, liegt nie „darüber“: Sonst landet die Wahl auf ihr statt auf dem
    // nächsten Knopf.
    final huellen = [for (final k in jetzt.ancestors) if (k is! FocusScopeNode && !k.skipTraversal) k];
    for (final k in huellen) {
      k.skipTraversal = true;
    }
    try {
      var weiter = jetzt.focusInDirection(r);
      final bereich = jetzt.enclosingScope;
      final ort = jetzt.context;
      // Flutter merkt sich den Rückweg je Spalte. War der Fokus dazwischen woanders, führt er
      // auf denselben Knopf zurück und der Druck verpufft: dann ohne Gedächtnis noch einmal.
      if (weiter && !_gerollt && ort != null && jetzt is! FocusScopeNode && bereich?.focusedChild == jetzt) {
        if (FocusTraversalGroup.maybeOf(ort) case final DirectionalFocusTraversalPolicyMixin regel) {
          regel.invalidateScopeData(bereich!);
          weiter = jetzt.focusInDirection(r);
        }
      }
      if (!weiter) {
        if (_hinein(jetzt) case final innen?) {
          innen.requestFocus();
        } else if (ort != null && (r == TraversalDirection.up || r == TraversalDirection.down)) {
          RollFlaeche.aktive(ort)?.rolle(r == TraversalDirection.down ? 0.55 : -0.55);
        }
      }
    } finally {
      for (final k in huellen) {
        k.skipTraversal = false;
      }
      _richtung = null;
    }
  }

  /// Hält eine ganze Fläche den Fokus, weil sie selbst auf Tasten hört (ein Gespräch, ein Spiel), liegt von ihr aus in
  /// keiner Richtung etwas. Dann geht es hinein, zu ihrem ersten Knopf.
  static FocusNode? _hinein(FocusNode k) => k is FocusScopeNode || MFokus.inSzene(k) ? null : MFokus.hauptknopf(k, szene: false);

  /// Eingabe: drückt den gewählten Knopf. Ohne Wahl rückt erst der Hauptknopf in
  /// den Rahmen, damit ein zweiter Druck keine Seite ungelesen überspringt.
  void _druecke() {
    final jetzt = primaryFocus;
    final ort = jetzt?.context;
    if (jetzt == null || ort == null || MAbschnittswechsel.ruht(ort)) return;
    // Aus einem Textfeld, in das die Schreibmaschine nicht schreiben kann, führt A am Controller zum Hauptknopf.
    if (_imTextfeld) {
      final bereich = jetzt.enclosingScope;
      if (bereich != null) MFokus.hauptknopf(bereich)?.requestFocus();
      return;
    }
    // Ein gesperrter Knopf („Weiter“ vor der Wahl) führt zum ersten, der etwas tut.
    if (jetzt is! FocusScopeNode && !MFokus.gesperrt(jetzt)) {
      Actions.maybeInvoke(ort, const ActivateIntent());
      return;
    }
    FokusRahmen.zeigen();
    MFokus.hauptknopf(jetzt is FocusScopeNode ? jetzt : jetzt.enclosingScope ?? jetzt)?.requestFocus();
  }

  void _zurueck() {
    if (_imTextfeld && !Eingabe.pad.value) {
      primaryFocus?.unfocus();
    } else {
      unawaited(widget.zurueck());
    }
  }

  @override
  Widget build(BuildContext context) => Shortcuts(
        shortcuts: _tasten,
        child: Actions(
          actions: {
            _PfeilIntent: _Pfeil(_gehe),
            _DrueckenIntent: _Druecken(_druecke),
            MZurueckIntent: _zurueckAction,
            MPauseIntent: CallbackAction<MPauseIntent>(onInvoke: (_) => _zurueck()),
            _SeiteIntent: CallbackAction<_SeiteIntent>(
              onInvoke: (i) {
                final ort = primaryFocus?.context;
                if (ort != null) RollFlaeche.aktive(ort)?.rolle(i.anteil);
                return null;
              },
            ),
          },
          child: FocusTraversalGroup(policy: _regel, child: SchreibmaschinenTisch(child: FokusRahmen(child: widget.child))),
        ),
      );
}

class _Pfeil extends Action<_PfeilIntent> {
  _Pfeil(this.gehe);

  final void Function(TraversalDirection) gehe;

  /// Im Textfeld bewegen links und rechts die Schreibmarke, hoch und runter
  /// verlassen ein einzeiliges Feld. Der Controller verlässt es in jede Richtung.
  @override
  bool isEnabled(_PfeilIntent intent) {
    if (SchedulerBinding.instance.schedulerPhase != SchedulerPhase.idle) return false;
    final feld = _TastaturState._textfeld;
    if (feld == null || Eingabe.pad.value) return true;
    final senkrecht = intent.richtung == TraversalDirection.up || intent.richtung == TraversalDirection.down;
    return senkrecht && feld.maxLines == 1;
  }

  @override
  void invoke(_PfeilIntent intent) => gehe(intent.richtung);
}

class _Druecken extends Action<_DrueckenIntent> {
  _Druecken(this.druecke);

  final VoidCallback druecke;

  @override
  bool isEnabled(_DrueckenIntent intent) => Eingabe.pad.value || !_TastaturState._imTextfeld;

  @override
  void invoke(_DrueckenIntent intent) => druecke();
}
