import 'dart:async';

import 'package:flutter/material.dart';

import '../geraet/stimmlager.dart' show WartetAufStimmen;
import '../l10n/lookup.dart';
import '../party/stimme.dart';
import '../stil/stil.dart';
import 'aufnahmen.dart';
import 'klang.dart';
import 'regie.dart';

/// Hörknopf für den „Fall des Tages“: Der Erzähler liest den Absatz und die
/// Frage, dann stellt er die drei Befragten vor, und jeder sagt selbst, was er
/// zu sagen hat. Hinweis und Auflösung liest er nur, wenn vorher schon jemand
/// zugehört hat ([gleich]). Ohne Aufnahmen gibt es keinen Knopf. Solange der
/// Fall aufliegt, klingt dahinter sein Ort ([kurzfallOrt]).
class TagesfallStimme extends StatefulWidget {
  const TagesfallStimme({super.key, required this.folge, this.gleich = false, this.knopf = true, this.onSpricht, this.onSchalten});

  /// Kennung und Wortlaut der Aufnahmen, der Reihe nach.
  final List<(String, String)> folge;

  /// Liest von selbst los.
  final bool gleich;

  /// Mit Knopf; ohne ihn liest das Feld nur, wenn es [gleich] soll.
  final bool knopf;

  /// Welcher Teil von [folge] gerade klingt, `null` für Stille.
  final ValueChanged<int?>? onSpricht;

  /// Jemand hat den Knopf gedrückt: vorlesen oder schweigen.
  final ValueChanged<bool>? onSchalten;

  /// Der ganze Fall. Teil 0 ist der Absatz, Teil 1 bis 3 sind die Befragten
  /// (Name, Beschreibung, Aussage).
  static List<(String, String)> fall(String id, {required String titel, required String text, required String frage, required Iterable<(String, String, String)> leute}) => [
    (id, '$titel. $text $frage'),
    for (final (i, (name, beschreibung, aussage)) in leute.indexed) ('$id.$i', '$name: $beschreibung. $aussage'),
  ];

  static List<(String, String)> tipp(String id, String text) => [('$id.tipp', text)];

  static List<(String, String)> loesung(String id, String text) => [('$id.loesung', text)];

  @override
  State<TagesfallStimme> createState() => _TagesfallStimmeState();
}

class _TagesfallStimmeState extends State<TagesfallStimme> with WartetAufStimmen {
  static const _akte = 'tagesfall';

  /// Wer gerade liest. Fällt der Verdacht mitten im Vorlesen, hört der Fall auf und die Auflösung beginnt.
  static _TagesfallStimmeState? _amWort;

  late final Stimme _stimme = Stimme.erzeugen();
  bool _spricht = false;

  @override
  bool get stimmenDa => widget.folge.every((t) => Aufnahmen.instanz.datei(_akte, t.$1, t.$2) != null);

  @override
  void initState() {
    super.initState();
    _ort();
    if (!widget.gleich) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && stimmenDa) unawaited(_sprich());
    });
  }

  /// Zum ganzen Fall gehört auch der Klang seines Orts.
  void _ort() {
    if (widget.folge.length > 1) Musikregie.instanz.kurzfall(this, widget.folge.first.$1);
  }

  @override
  void didUpdateWidget(TagesfallStimme alt) {
    super.didUpdateWidget(alt);
    if (alt.folge.first.$1 == widget.folge.first.$1) return;
    // Ein anderer Tag ist aufgeschlagen.
    if (_spricht) _stimme.stopp();
    _ort();
  }

  Future<void> _sprich() async {
    _amWort?._stimme.stopp();
    _amWort = this;
    setState(() => _spricht = true);
    Klang.instanz.trotzStumm(this, true);
    for (final (i, (kennung, text)) in widget.folge.indexed) {
      widget.onSpricht?.call(i);
      if (!await _stimme.sprichAussage(_akte, kennung, text) || !mounted) break;
    }
    Klang.instanz.trotzStumm(this, false);
    if (_amWort == this) _amWort = null;
    if (!mounted) return;
    widget.onSpricht?.call(null);
    setState(() => _spricht = false);
  }

  void _druecken() {
    widget.onSchalten?.call(!_spricht);
    _spricht ? _stimme.stopp() : unawaited(_sprich());
  }

  @override
  void dispose() {
    if (_spricht) _stimme.stopp();
    Musikregie.instanz.verlassen(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.knopf || !stimmenDa) return const SizedBox.shrink();
    final l = L.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: _druecken,
        style: TextButton.styleFrom(foregroundColor: MFarben.von(context).akzentHell, padding: const EdgeInsets.symmetric(horizontal: MMass.s8), minimumSize: const Size(48, 48)),
        icon: Icon(_spricht ? Icons.stop_rounded : Icons.volume_up_rounded),
        label: Text(_spricht ? l.aussage_halt : l.vorleser_titel, style: MSchrift.von(context).marke),
      ),
    );
  }
}
