import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/mappe/assistent_formular.dart' show MKaestchen;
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
  const FragenBlatt({super.key, required this.frage, required this.geloest, required this.onRichtig, this.marke, this.samen = 80});

  final GeschichteFrage frage;

  /// Schon beantwortet: gleich die Auflösung zeigen.
  final bool geloest;
  final ValueChanged<bool> onRichtig;

  /// Kleine Zeile über der Frage, etwa „Schritt 2 von 3“.
  final String? marke;
  final int samen;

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
    return MBlatt(
      art: PapierArt.karteikarte,
      linien: false,
      kopfLinie: 7,
      samen: widget.samen,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.marke case final m?) Text(m, style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot, fontSize: 13)),
          Semantics(header: true, child: Text(f.frage, style: MPapierSchrift.ueberschrift)),
          const SizedBox(height: MMass.s8),
          for (final (i, a) in f.antworten.indexed) _antwort(i, a),
          if (widget.geloest) ...[
            const SizedBox(height: MMass.s12),
            Semantics(liveRegion: true, child: Text(f.erklaerung, key: const ValueKey('frage-erklaerung'), style: MPapierSchrift.text)),
          ] else ...[
            if (_falsch.isNotEmpty) ...[
              const SizedBox(height: MMass.s12),
              Semantics(liveRegion: true, child: Text(f.tipp, key: const ValueKey('frage-tipp'), style: MPapierSchrift.hand.copyWith(fontSize: 20))),
            ],
            const SizedBox(height: MMass.s16),
            MKnopf(
              text: _gewaehlt == null ? l.geschichte_antwort_waehlen : l.geschichte_antwort_pruefen,
              icon: Icons.search_rounded,
              breit: true,
              onPressed: _gewaehlt == null ? null : _pruefen,
            ),
          ],
        ],
      ),
    );
  }

  Widget _antwort(int i, String text) {
    final l = L.of(context);
    final richtig = widget.geloest && i == widget.frage.loesung;
    final falsch = _falsch.contains(i);
    final frei = !widget.geloest && !falsch;
    final gewaehlt = _gewaehlt == i;
    void nimm() => setState(() => _gewaehlt = i);
    return Semantics(
      button: frei,
      selected: gewaehlt || richtig,
      label: richtig ? '$text. ${l.geschichte_richtig}' : (falsch ? '$text. ${l.geschichte_falsch}' : text),
      excludeSemantics: true,
      onTap: frei ? nimm : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('antwort-$i'),
          onTap: frei ? nimm : null,
          splashFactory: NoSplash.splashFactory,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            margin: const EdgeInsets.only(top: MMass.s8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: gewaehlt || richtig ? MRoh.stempelRot.withValues(alpha: 0.07) : MRoh.tinte.withValues(alpha: 0.03),
              border: Border.all(
                color: gewaehlt || richtig ? MRoh.stempelRot : MRoh.tinte.withValues(alpha: 0.2),
                width: gewaehlt || richtig ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: falsch ? MPapierSchrift.text.copyWith(decoration: TextDecoration.lineThrough, color: MRoh.tinteLeise) : MPapierSchrift.text,
                  ),
                ),
                const SizedBox(width: MMass.s8),
                if (frei || richtig) MKaestchen(gewaehlt: gewaehlt || richtig, samen: 40 + i),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
