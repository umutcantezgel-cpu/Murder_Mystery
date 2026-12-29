import 'package:flutter/widgets.dart';

import '../bunterabend/ansagerin.dart';

/// Thora Mewes liest vor, was in ihren Worten auf der Seite steht. Aufnahmen: Band `passagiere`, Rolle `kapitaenin`
/// (`werkstatt/stimme.py passagiere`). Sätze mit Namen oder Zahlen darin gibt es nur zum Lesen.
class Kapitaensstimme extends StatefulWidget {
  const Kapitaensstimme({super.key, required this.child});
  final Widget child;

  static KapitaensstimmeState? von(BuildContext context) => context.getInheritedWidgetOfExactType<_Weitergabe>()?.stimme;

  @override
  State<Kapitaensstimme> createState() => KapitaensstimmeState();
}

class KapitaensstimmeState extends State<Kapitaensstimme> {
  final _sprecherin = Ansagerin(band: 'passagiere', stimme: 'kapitaenin');
  final _gesagt = <String>{};
  Object? _wer;

  /// Liest [saetze] für [wer] vor. Mit [einmal] schweigt sie, wenn sie den ersten Satz schon gesagt hat, seit die Seite offen ist.
  void sag(Object wer, List<String> saetze, {bool einmal = false, Duration warte = const Duration(milliseconds: 350)}) {
    _wer = wer;
    if (!_gesagt.add(saetze.first) && einmal) return _sprecherin.still();
    _sprecherin.sag(saetze, warte: warte);
  }

  /// [wer] ist von der Seite verschwunden. Hat inzwischen eine andere Karte das Wort, redet sie weiter.
  void fertig(Object wer) {
    if (identical(_wer, wer)) _sprecherin.still();
  }

  @override
  void dispose() {
    _sprecherin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Weitergabe(stimme: this, child: widget.child);
}

class _Weitergabe extends InheritedWidget {
  const _Weitergabe({required this.stimme, required super.child});
  final KapitaensstimmeState stimme;

  @override
  bool updateShouldNotify(_Weitergabe old) => false;
}
