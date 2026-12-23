import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show WahlZeile;
import '../ermittlung/fenster.dart' show HilfeSatz;
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Eine Frage der großen Geschichte: Antworten, ein Tipp nach dem ersten Irrtum und die Auflösung.
typedef GeschichteFrage = ({String frage, List<String> antworten, int loesung, String tipp, String erklaerung});

GeschichteFrage frageAusJson(Map<String, Object?> j) => (
      frage: j['frage'] as String,
      antworten: (j['punkte'] as List).cast<String>(),
      loesung: j['loesung'] as int,
      tipp: j['tipp'] as String,
      erklaerung: j['erklaerung'] as String,
    );

/// Zeigt eine [GeschichteFrage]. Falsche Antworten werden durchgestrichen, der Tipp kommt dazu;
/// raten bis zum Ende geht, aber [onRichtig] sagt, ob es beim ersten Mal saß.
class FragenBlatt extends StatefulWidget {
  const FragenBlatt({super.key, required this.frage, required this.geloest, required this.onRichtig, this.marke});

  final GeschichteFrage frage;

  /// Schon beantwortet: gleich die Auflösung zeigen.
  final bool geloest;
  final ValueChanged<bool> onRichtig;

  /// Kleine Zeile über der Frage, etwa „Schritt 2 von 3“.
  final String? marke;

  @override
  State<FragenBlatt> createState() => _FragenBlattState();
}

class _FragenBlattState extends State<FragenBlatt> {
  int? _gewaehlt;
  final Set<int> _falsch = {};

  void _pruefen() {
    final w = _gewaehlt;
    if (w == null) return;
    if (w == widget.frage.loesung) {
      widget.onRichtig(_falsch.isEmpty);
    } else {
      setState(() {
        _falsch.add(w);
        _gewaehlt = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = widget.frage;
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.marke case final m?) Text(m, style: s.marke),
        Semantics(header: true, child: Text(f.frage, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.15))),
        const SizedBox(height: MMass.s4),
        for (final (i, a) in f.antworten.indexed) _antwort(l, s, i, a),
        if (widget.geloest)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s12),
            child: Semantics(liveRegion: true, child: Text(f.erklaerung, key: const ValueKey('frage-erklaerung'), style: s.erzaehler)),
          )
        else ...[
          if (_falsch.isNotEmpty) Semantics(liveRegion: true, child: HilfeSatz(f.tipp, key: const ValueKey('frage-tipp'))),
          const SizedBox(height: MMass.s16),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(text: _gewaehlt == null ? l.geschichte_antwort_waehlen : l.geschichte_antwort_pruefen, icon: Icons.search_rounded, breit: !breit, onPressed: _gewaehlt == null ? null : _pruefen),
          ),
        ],
      ],
    );
  }

  Widget _antwort(L l, MSchrift s, int i, String text) {
    final richtig = widget.geloest && i == widget.frage.loesung;
    final falsch = _falsch.contains(i);
    return WahlZeile(
      text,
      key: ValueKey('antwort-$i'),
      gewaehlt: _gewaehlt == i || richtig,
      icon: richtig ? Icons.check_rounded : (falsch ? Icons.close_rounded : Icons.radio_button_unchecked_rounded),
      unter: richtig ? l.geschichte_richtig : (falsch ? l.geschichte_falsch : null),
      stil: falsch || (widget.geloest && !richtig) ? s.text.copyWith(decoration: falsch ? TextDecoration.lineThrough : null) : null,
      onTap: widget.geloest || falsch ? null : () => setState(() => _gewaehlt = i),
    );
  }
}
