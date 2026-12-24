import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import 'frage_spiel.dart';
import 'vorleser.dart';

/// Die Schlussfrage eines Rätsels zum Hören: oben, was man mitgeschrieben hat,
/// darunter die Antworten. Eine falsche wird gestrichen und sagt, warum.
class FrageAuflage extends StatefulWidget {
  const FrageAuflage({super.key, required this.frage, required this.notizen, required this.onAntwort, required this.onTipp, required this.onZurueck});

  final SchlussFrage frage;

  /// Mitgeschriebenes: wer es war und was zu hören war.
  final List<(String name, String text)> notizen;
  final ValueChanged<int> onAntwort;
  final VoidCallback onTipp, onZurueck;

  @override
  State<FrageAuflage> createState() => _FrageAuflageState();
}

class _FrageAuflageState extends State<FrageAuflage> {
  late final _fokus = FocusScopeNode(debugLabel: 'handgriff-frage');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _fokus.requestFocus() : null);
  }

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  void _antworte(int i) {
    widget.onAntwort(i);
    if (mounted && widget.frage.gestrichen.contains(i)) Vorleser.lies(context, widget.frage.antworten[i].warum);
  }

  @override
  Widget build(BuildContext context) {
    final schrift = MSchrift.von(context), farben = MFarben.von(context), l = L.of(context), f = widget.frage;
    final breit = MediaQuery.sizeOf(context).width >= 900;
    final notizen = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, text) in widget.notizen)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: Text.rich(TextSpan(children: [
              if (name.isNotEmpty) TextSpan(text: '$name: ', style: schrift.text.copyWith(color: farben.akzentHell, fontWeight: FontWeight.w600)),
              TextSpan(text: text, style: schrift.text),
            ])),
          ),
      ],
    );
    final antworten = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, a) in f.antworten.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MKnopf(key: Key('antwort-$i'), text: a.text, art: MKnopfArt.zweit, breit: true, onPressed: f.gestrichen.contains(i) ? null : () => _antworte(i)),
                if (f.gestrichen.contains(i) && a.warum.isNotEmpty)
                  Padding(padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s4, MMass.s12, 0), child: Text(a.warum, style: schrift.leise.copyWith(color: farben.papier))),
              ],
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: MMass.s12,
          children: [
            MKnopf(key: const Key('frage-tipp'), text: l.handgriff_tipp, art: MKnopfArt.leise, onPressed: f.antworten.length - f.gestrichen.length > 2 ? widget.onTipp : null),
            MKnopf(key: const Key('frage-zurueck'), text: l.handgriff_zurueck, art: MKnopfArt.leise, onPressed: widget.onZurueck),
          ],
        ),
      ],
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MBewegung.normal(context),
      curve: Curves.easeOutCubic,
      builder: (context, t, kind) => ColoredBox(color: Color.fromRGBO(7, 6, 10, 0.95 * t), child: Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: kind))),
      child: FocusScope(
        node: _fokus,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(MMass.s24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: breit ? 1040 : 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(f.frage, textAlign: TextAlign.center, style: schrift.titel),
                    const SizedBox(height: MMass.s24),
                    if (breit && widget.notizen.isNotEmpty)
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: notizen), const SizedBox(width: MMass.s24 * 2), Expanded(child: antworten)])
                    else ...[notizen, const SizedBox(height: MMass.s8), antworten],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
