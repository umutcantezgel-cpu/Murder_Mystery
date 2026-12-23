import 'package:flutter/material.dart';

import '../fokus_rahmen.dart';
import '../kino.dart';
import '../tokens.dart';
import 'm_fokus_fang.dart';

/// Blendet von einem Abschnitt des Abends in den nächsten; [child] braucht einen Schlüssel je Abschnitt.
///
/// Der gehende Abschnitt nimmt vom ersten Bild an nichts mehr an, der kommende erst, wenn er halb zu
/// sehen ist: Ein Doppelklick auf „Weiter“ träfe sonst schon den nächsten Abschnitt und übersprünge
/// ihn ungelesen. Wer mit Tasten oder Controller
/// spielt, steht im neuen Abschnitt gleich auf dem Hauptknopf (auf der Karte in der Szene).
class MAbschnittswechsel extends StatelessWidget {
  const MAbschnittswechsel({super.key, required this.child});

  final Widget child;

  /// Blendet der Abschnitt um [ort] gerade erst auf (oder schon ab)?
  static bool ruht(BuildContext ort) => ort.findAncestorStateOfType<_AbschnittState>()?._ruht ?? false;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 350),
    layoutBuilder: mBlendstapel,
    transitionBuilder: (kind, blende) => _Abschnitt(key: ValueKey<Key?>(kind.key), blende: blende, child: kind),
    child: child,
  );
}

class _Abschnitt extends StatefulWidget {
  const _Abschnitt({super.key, required this.blende, required this.child});

  final Animation<double> blende;
  final Widget child;

  @override
  State<_Abschnitt> createState() => _AbschnittState();
}

class _AbschnittState extends State<_Abschnitt> {
  final _bereich = FocusNode(debugLabel: 'MAbschnitt', canRequestFocus: false, skipTraversal: true);
  late bool _geht = _gehend;
  late bool _ruht = _ruhend;

  bool get _gehend => widget.blende.status == AnimationStatus.reverse || widget.blende.status == AnimationStatus.dismissed;
  bool get _ruhend => _gehend || widget.blende.value < 0.5;

  @override
  void initState() {
    super.initState();
    widget.blende.addStatusListener(_status);
    widget.blende.addListener(_stand);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _geht || !FokusRahmen.sichtbar || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      final jetzt = FocusManager.instance.primaryFocus;
      // Hat der Abschnitt schon selbst gewählt (die Szene, ein Fenster), bleibt es dabei.
      if (jetzt != null && _bereich.hasFocus && (MFokus.inSzene(jetzt) || jetzt.enclosingScope != _bereich.enclosingScope)) return;
      MFokus.hauptknopf(_bereich)?.requestFocus();
    });
  }

  @override
  void didUpdateWidget(_Abschnitt alt) {
    super.didUpdateWidget(alt);
    if (identical(alt.blende, widget.blende)) return;
    alt.blende.removeStatusListener(_status);
    alt.blende.removeListener(_stand);
    widget.blende.addStatusListener(_status);
    widget.blende.addListener(_stand);
    _geht = _gehend;
    _ruht = _ruhend;
  }

  @override
  void dispose() {
    widget.blende.removeStatusListener(_status);
    widget.blende.removeListener(_stand);
    _bereich.dispose();
    super.dispose();
  }

  void _status(AnimationStatus _) => _stand();

  void _stand() {
    if (!mounted || (_gehend == _geht && _ruhend == _ruht)) return;
    setState(() {
      _geht = _gehend;
      _ruht = _ruhend;
    });
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: _ruht,
    child: Focus(
      focusNode: _bereich,
      descendantsAreFocusable: !_geht,
      child: FadeTransition(opacity: widget.blende, child: widget.child),
    ),
  );
}
