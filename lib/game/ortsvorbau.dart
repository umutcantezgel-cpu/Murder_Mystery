import 'dart:async';

import 'package:flutter/material.dart';

import '../stil/schonung.dart';
import 'game_view.dart';
import 'ortslager.dart';
import 'welt_szene.dart';

/// Baut den Ort des Abends im Browser schon, während noch gelesen wird. Wer einen Abend fortsetzt, kommt sonst zum ersten
/// Mal auf die Karte, bevor es ein Haus gibt, und sieht sekundenlang ein stehendes Bild.
///
/// [child] liegt darüber und behält seinen Platz. Der Vorbau räumt das Feld, sobald der Ort steht oder eine andere Seite
/// etwas zeigen will; das [Ortslager] reicht ihn weiter, auch halb fertig.
class Ortsvorbau extends StatefulWidget {
  const Ortsvorbau({super.key, required this.anlass, required this.szene, required this.child});

  /// Meldet er sich, hat sich am Abend etwas geändert: Vielleicht fehlt der Ort jetzt.
  final Listenable anlass;

  /// Die Welt, deren Ort gebaut wird; `null`, wenn gerade keiner gebraucht wird. Sie bleibt unsichtbar und stumm.
  final WeltSzene? Function() szene;
  final Widget child;

  @override
  State<Ortsvorbau> createState() => _OrtsvorbauState();
}

class _OrtsvorbauState extends State<Ortsvorbau> {
  /// Erst blendet die neue Seite in Ruhe ein, dann wird gebaut.
  static const _ruhe = Duration(milliseconds: 900);

  WeltSzene? _szene;
  Timer? _beginn;

  @override
  void initState() {
    super.initState();
    widget.anlass.addListener(_plane);
    _plane();
  }

  @override
  void didUpdateWidget(Ortsvorbau old) {
    super.didUpdateWidget(old);
    if (identical(old.anlass, widget.anlass)) return;
    old.anlass.removeListener(_plane);
    widget.anlass.addListener(_plane);
  }

  void _plane() {
    if (!Schonung.an || _szene != null) return;
    _beginn?.cancel();
    _beginn = Timer(_ruhe, _beginne);
  }

  void _beginne() {
    final s = widget.szene();
    if (s == null) return;
    if (!Ortslager.fehlt(s.daten.szenario)) return unawaited(s.dispose());
    Ortslager.vorbau = _raeume;
    setState(() => _szene = s);
  }

  /// Kommt mitten aus dem Bild einer anderen Seite, deshalb erst danach.
  void _raeume() {
    Ortslager.vorbau = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = _szene;
      setState(() => _szene = null);
      WidgetsBinding.instance.addPostFrameCallback((_) => s?.dispose());
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    widget.anlass.removeListener(_plane);
    _beginn?.cancel();
    if (_szene case final s?) {
      if (Ortslager.vorbau == _raeume) Ortslager.vorbau = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => s.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Ganz zugedeckt, aber wirklich gemalt: Nur so entstehen die Bilder des Orts.
      if (_szene case final s?)
        ExcludeFocus(
          key: ObjectKey(s),
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GameView(session: s, steuerung: false, stumm: true, onBereit: (da) => da ? _raeume() : null),
                  ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
                ],
              ),
            ),
          ),
        ),
      KeyedSubtree(key: const ValueKey('seite'), child: widget.child),
    ],
  );
}
