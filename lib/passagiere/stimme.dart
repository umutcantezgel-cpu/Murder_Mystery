import 'package:flutter/material.dart';

import '../bunterabend/ansagerin.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Thora Mewes liest vor, was in ihren Worten auf der Seite steht, und ihre Gäste reden für sich selbst. Aufnahmen: Band
/// `passagiere`, Rolle `kapitaenin` oder die Stimme aus der Kartei (`werkstatt/stimme.py passagiere`). Sätze mit Namen oder Zahlen darin gibt es nur zum Lesen.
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

  /// Ob es alles aus [zeilen] zu hören gibt.
  bool hat(Iterable<Zeile> zeilen) => zeilen.every((z) => _sprecherin.hat(z.text, wer: z.wer));

  /// Meldet, wer anfängt oder aufhört zu reden.
  Listenable get wechsel => _sprecherin;

  /// Die Karte, die gerade das Wort hat.
  Object? get dran => _sprecherin.redet ? _wer : null;

  /// Lässt einen oder mehrere Leute der Reihe nach reden.
  void reden(Object wer, List<Zeile> zeilen, {Duration warte = const Duration(milliseconds: 350)}) {
    _wer = wer;
    _sprecherin.sprecht(zeilen, warte: warte);
  }

  void still() => _sprecherin.still();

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

/// Was jemand vom Tisch sagt. Fängt von selbst an, wenn es auf der Seite erscheint, oder mit [leise] erst auf Tippen.
class Gastwort extends StatefulWidget {
  const Gastwort(this.stimme, this.saetze, {super.key, this.leise = false, this.warte = const Duration(milliseconds: 700), required this.child});

  /// Aus der Kartei (`Person.stimme`).
  final String stimme;
  final List<String> saetze;
  final bool leise;
  final Duration warte;
  final Widget child;

  @override
  State<Gastwort> createState() => _GastwortState();
}

class _GastwortState extends State<Gastwort> {
  KapitaensstimmeState? _stimme;

  List<Zeile> get _zeilen => [for (final s in widget.saetze) (wer: widget.stimme, text: s)];

  @override
  void initState() {
    super.initState();
    _stimme = Kapitaensstimme.von(context);
    if (!widget.leise) _stimme?.reden(this, _zeilen, warte: widget.warte);
  }

  @override
  void dispose() {
    _stimme?.fertig(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stimme = _stimme;
    if (!widget.leise || stimme == null) return widget.child;
    return ListenableBuilder(
      listenable: Listenable.merge([stimme.wechsel, Klang.instanz.an]),
      builder: (context, kind) {
        if (!Klang.instanz.an.value || !stimme.hat(_zeilen)) return kind!;
        final an = identical(stimme.dran, this);
        return Stack(
          children: [
            kind!,
            Positioned(
              right: 0,
              top: 0,
              child: MNebensache(
                child: IconButton(
                  onPressed: an ? stimme.still : () => stimme.reden(this, _zeilen, warte: Duration.zero),
                  tooltip: an ? L.of(context).aussage_halt : L.of(context).vorleser_titel,
                  icon: Icon(an ? Icons.stop_rounded : Icons.volume_up_rounded, size: 24),
                  style: IconButton.styleFrom(foregroundColor: const Color(0xFF2C7F8C), minimumSize: const Size.square(48)),
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _Weitergabe extends InheritedWidget {
  const _Weitergabe({required this.stimme, required super.child});
  final KapitaensstimmeState stimme;

  @override
  bool updateShouldNotify(_Weitergabe old) => false;
}
