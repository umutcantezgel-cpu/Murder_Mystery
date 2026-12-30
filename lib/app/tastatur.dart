import 'dart:async';
import 'dart:math' as math;


import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../geraet/fernseher.dart';
import '../stil/eingabe.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/widgets/m_abschnitt.dart';
import '../stil/widgets/m_fokus_fang.dart';
import '../stil/widgets/m_knopf.dart';
import '../stil/widgets/m_haupttaste.dart';
import '../stil/widgets/roll_flaeche.dart';
import 'rechner.dart';
import 'schreibmaschine.dart';
import 'steuergeraet.dart';

/// Bedienung mit Tastatur und Controller für alle Bildschirme.
///
/// - Pfeile wandern zum nächsten Knopf in dieser Richtung. Liegt dazwischen noch
///   ungelesener Text, rollt die Seite zuerst weiter.
/// - Eingabe, E und Leertaste drücken; ist noch nichts gewählt, wählt Eingabe den Hauptknopf. Escape geht zurück (wie die Zurück-Taste von Android).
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
    // Mit E spricht man in der Welt Leute an und öffnet Dinge. Dieselbe Taste führt durch das Gespräch und wieder hinaus.
    SingleActivator(LogicalKeyboardKey.keyE, includeRepeats: false): _DrueckenIntent(),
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
    if (Fernseher.ist) FocusManager.instance.addListener(_waehleVor);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_waehleVor);
    _vorwahl?.cancel();
    HardwareKeyboard.instance.removeHandler(_vollbildTaste);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Timer? _vorwahl;

  /// Am Fernseher ist immer etwas gewählt: Sonst sieht man einer neuen Seite nicht an, dass sie auf OK wartet. Lädt sie
  /// noch, sieht er ein paarmal nach.
  void _waehleVor([int mal = 0]) {
    _vorwahl?.cancel();
    if (mal > 12 || primaryFocus is! FocusScopeNode) return;
    _vorwahl = Timer(const Duration(milliseconds: 350), () {
      final bereich = primaryFocus, ort = bereich?.context;
      if (!mounted || bereich is! FocusScopeNode || ort == null || !ort.mounted) return;
      final wahl = (ModalRoute.of(ort)?.isCurrent ?? true) ? MFokus.hauptknopf(bereich) : null;
      if (wahl == null) return _waehleVor(mal + 1);
      FokusRahmen.zeigen();
      FokusRahmen.waehle(wahl);
    });
  }

  late final _zurueckAction = CallbackAction<MZurueckIntent>(onInvoke: (_) => _zurueck());

  /// Die Zurück-Geste von Android tut dasselbe wie Escape: Erst schließt sich das Fenster, das obenauf liegt. Nur wenn
  /// keins offen ist, entscheidet die Seite (`MZurueck`) oder der Router.
  @override
  Future<bool> didPopRoute() async {
    if (Schreibmaschine.instanz.offen && Eingabe.pad.value) {
      Schreibmaschine.instanz.schliesse();
      return true;
    }
    if (await _zuDenKnoepfen()) return true;
    final ort = primaryFocus?.context;
    if (ort == null || !ort.mounted) return false;
    final fenster = Actions.maybeFind<MZurueckIntent>(ort);
    if (fenster == null || identical(fenster, _zurueckAction)) return false;
    return Actions.of(ort).invokeActionIfEnabled(fenster, const MZurueckIntent(), ort).$1;
  }

  DateTime _letztesZurueck = DateTime(0);

  /// Eine Fläche, die alle Pfeile für sich braucht (eine Aufgabe, ein Schachbrett), gibt sie der Fernbedienung nur mit
  /// Zurück wieder her. Erst ein zweiter Druck gleich darauf verlässt die Seite.
  Future<bool> _zuDenKnoepfen() async {
    final jetzt = primaryFocus;
    if (!Eingabe.fernbedienung.value || jetzt == null) return false;
    if (DateTime.now().difference(_letztesZurueck) < const Duration(milliseconds: 900)) {
      _letztesZurueck = DateTime(0);
      return widget.zurueck();
    }
    if (!MFokus.zurueckIn(jetzt)) return false;
    _letztesZurueck = DateTime.now();
    return true;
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
    // Ist der Eintrag höher als sein Ausschnitt, beginnt man an seiner Kante zu lesen.
    final platz = r == null || _zuHoch(knoten) == null ? 0.5 : (r == TraversalDirection.up ? 1.0 : 0.0);
    unawaited(Scrollable.ensureVisible(ziel, alignment: platz, duration: dauer, curve: Curves.easeOutCubic));
  }

  /// Die Liste um einen Knopf, der höher ist als ihr sichtbarer Ausschnitt (eine aufgeklappte Karte); sonst nichts.
  static RollGriff? _zuHoch(FocusNode k) {
    final ort = k.context;
    if (ort == null || k is FocusScopeNode || MFokus.inSzene(k) || Actions.maybeFind<ActivateIntent>(ort) == null) return null;
    final liste = RollFlaeche.aktive(ort);
    return liste != null && liste.enthaelt(ort) && k.rect.height > liste.sichtbar.height ? liste : null;
  }

  /// Eine Karte, die nicht ins Bild passt, liest man erst zu Ende, dann geht es zum nächsten Knopf.
  static bool _liestWeiter(FocusNode k, TraversalDirection r) {
    if (r != TraversalDirection.down && r != TraversalDirection.up) return false;
    final liste = _zuHoch(k);
    if (liste == null) return false;
    final runter = r == TraversalDirection.down, sicht = liste.sichtbar;
    final fehlt = math.min(runter ? k.rect.bottom - sicht.bottom : sicht.top - k.rect.top, liste.rest(unten: runter));
    if (fehlt <= 8) return false;
    final anteil = math.min((fehlt + 16) / sicht.height, 0.55);
    liste.rolle(runter ? anteil : -anteil);
    return true;
  }

  /// Wer den gewählten Knopf beim Lesen aus dem Bild gerollt hat, macht beim nächsten Knopf weiter, der zu sehen ist.
  static FocusNode? _imBild(FocusNode k, TraversalDirection r) {
    final ort = k.context;
    if (ort == null || k is FocusScopeNode || (r != TraversalDirection.down && r != TraversalDirection.up)) return null;
    final liste = RollFlaeche.aktive(ort);
    if (liste == null || !liste.enthaelt(ort)) return null;
    final sicht = liste.sichtbar, runter = r == TraversalDirection.down;
    if (k.rect.isFinite && (runter ? k.rect.bottom > sicht.top : k.rect.top < sicht.bottom)) return null;
    FocusNode? bester;
    for (final x in k.enclosingScope?.traversalDescendants ?? const <FocusNode>[]) {
      if (x == k || x is FocusScopeNode || x.context == null || !liste.enthaelt(x.context!)) continue;
      if (!x.rect.isFinite || x.rect.top < sicht.top || x.rect.bottom > sicht.bottom) continue;
      if (bester == null || (runter ? x.rect.top < bester.rect.top : x.rect.bottom > bester.rect.bottom)) bester = x;
    }
    return bester;
  }

  /// Hat sich die Seite hinter einem offenen Dialog die Wahl geholt, holt der nächste Druck sie nach vorn. Sonst
  /// bewegten die Pfeile etwas, das niemand sieht, und kein Knopf des Dialogs wäre zu erreichen.
  static bool _nachVorn() {
    final ort = primaryFocus?.context;
    if (ort == null || !ort.mounted || (ModalRoute.of(ort)?.isCurrent ?? true)) return false;
    Route<dynamic>? oben;
    Navigator.of(ort).popUntil((seite) {
      oben = seite;
      return true;
    });
    final vorn = oben is ModalRoute<dynamic> ? (oben! as ModalRoute<dynamic>).subtreeContext : null;
    if (vorn == null) return false;
    final bereich = FocusScope.of(vorn);
    FokusRahmen.waehle(MFokus.hauptknopf(bereich) ?? bereich);
    return true;
  }

  void _gehe(TraversalDirection r) {
    FokusRahmen.zeigen();
    final jetzt = primaryFocus;
    if (jetzt == null || _nachVorn()) return;
    if (_imBild(jetzt, r) case final naechster?) {
      FokusRahmen.waehle(naechster);
      return;
    }
    if (_liestWeiter(jetzt, r)) return;
    _richtung = r;
    _gerollt = false;
    // Eine Fläche, die ringsherum selbst auf Tasten hört, liegt nie „darüber“: Sonst landet die Wahl auf ihr statt auf dem
    // nächsten Knopf.
    final huellen = [for (final k in jetzt.ancestors) if (k is! FocusScopeNode && !k.skipTraversal) k];
    // Die Szene liegt hinter allen Knöpfen: „Hoch“ führte vom Fuß auf die Karte statt zur Uhr und zur Kopfzeile darüber.
    // Sie kommt senkrecht erst dran, wenn dort kein Knopf mehr ist.
    final senkrecht = r == TraversalDirection.up || r == TraversalDirection.down;
    final szenen = [
      if (senkrecht)
        for (final k in jetzt.nearestScope?.descendants ?? const <FocusNode>[])
          if (!k.skipTraversal && (MFokus.inSzene(k) || k is FocusScopeNode && k.children.any(MFokus.inSzene))) k,
    ];
    for (final k in [...huellen, ...szenen]) {
      k.skipTraversal = true;
    }
    try {
      var weiter = jetzt.focusInDirection(r);
      if (!weiter && szenen.isNotEmpty) {
        for (final k in szenen) {
          k.skipTraversal = false;
        }
        weiter = jetzt.focusInDirection(r);
      }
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
      // Ohne einen einzigen Knopf im Bild meldet Flutter trotzdem „gefunden“, nämlich die Seite selbst.
      if (jetzt is FocusScopeNode && jetzt.focusedChild == null && !_gerollt) weiter = false;
      if (!weiter) {
        if (_hinein(jetzt) case final innen?) {
          innen.requestFocus();
        } else if (ort != null && (r == TraversalDirection.up || r == TraversalDirection.down)) {
          final runter = r == TraversalDirection.down;
          RollFlaeche.naechste(ort, jetzt.nearestScope?.context, unten: runter)?.rolle(runter ? 0.55 : -0.55);
        }
      }
    } finally {
      for (final k in [...huellen, ...szenen]) {
        k.skipTraversal = false;
      }
      _richtung = null;
    }
  }

  /// Hält eine ganze Fläche den Fokus, weil sie selbst auf Tasten hört (ein Gespräch, ein Spiel), liegt von ihr aus in
  /// keiner Richtung etwas. Dann geht es hinein, zu ihrem ersten Knopf. Eine Szene, in der gerade niemand läuft, lässt die
  /// Tasten durch: Aus ihr geht es zu den Knöpfen davor, sonst hinge die Wahl hinter ihnen fest.
  static FocusNode? _hinein(FocusNode k) => switch (k) {
        FocusScopeNode() => null,
        _ when MFokus.inSzene(k) => switch (k.enclosingScope) { final bereich? => MFokus.hauptknopf(bereich, szene: false), null => null },
        _ => MFokus.hauptknopf(k, szene: false),
      };

  /// Eingabe: drückt den gewählten Knopf. Ohne Wahl rückt erst der Hauptknopf in
  /// den Rahmen, damit ein zweiter Druck keine Seite ungelesen überspringt.
  void _druecke() {
    final jetzt = primaryFocus;
    final ort = jetzt?.context;
    if (jetzt == null || ort == null || _nachVorn() || MAbschnittswechsel.ruht(ort)) return;
    // Aus einem Textfeld, in das die Schreibmaschine nicht schreiben kann, führt A am Controller zum Hauptknopf.
    if (_imTextfeld) {
      final bereich = jetzt.enclosingScope;
      if (bereich != null) MFokus.hauptknopf(bereich)?.requestFocus();
      return;
    }
    // Ein gesperrter Knopf („Weiter“ vor der Wahl) führt zum ersten, der etwas tut.
    if (jetzt is! FocusScopeNode && !MFokus.gesperrt(jetzt)) {
      // Hält eine ganze Fläche die Tasten (das Studio mit seinen Ziffern), ist noch kein Knopf gewählt.
      if (Actions.maybeFind<ActivateIntent>(ort) == null) {
        _nimm(_hinein(jetzt));
      } else {
        Actions.maybeInvoke(ort, const ActivateIntent());
      }
      return;
    }
    _nimm(MFokus.hauptknopf(jetzt is FocusScopeNode ? jetzt : jetzt.enclosingScope ?? jetzt));
  }

  /// Rückt den Hauptknopf in den Rahmen. Steht die Taste schon auf ihm, gilt gleich der erste Druck.
  static void _nimm(FocusNode? haupt) {
    FokusRahmen.zeigen();
    haupt?.requestFocus();
    final ziel = haupt?.context;
    if (ziel != null && (ziel.findAncestorWidgetOfExactType<MKnopf>()?.taste == 'E' || MHaupttaste.um(ziel))) Actions.maybeInvoke(ziel, const ActivateIntent());
  }

  void _zurueck() {
    if (_imTextfeld && !Eingabe.pad.value) {
      MFokus.loslassen();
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
                if (ort != null) RollFlaeche.naechste(ort, primaryFocus?.nearestScope?.context, unten: i.anteil > 0)?.rolle(i.anteil);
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
