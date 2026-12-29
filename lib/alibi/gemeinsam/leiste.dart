import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../ermittlung/bausteine.dart' show Wortkarte;
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../auftritt.dart';
import '../zeichen.dart';

/// Was man den anderen zurufen kann, wenn man nicht nebenbei telefoniert.
enum Alibiruf {
  nie,
  verdacht,
  ich,
  gut,
  genau,
  was,
  aha,
  schnell;

  String text(L l) => switch (this) {
    nie => l.alibi_ruf_nie,
    verdacht => l.alibi_ruf_verdacht,
    ich => l.alibi_ruf_ich,
    gut => l.alibi_ruf_gut,
    genau => l.alibi_ruf_genau,
    was => l.alibi_ruf_was,
    aha => l.alibi_ruf_aha,
    schnell => l.alibi_ruf_schnell,
  };
}

/// Ein Tischruf: seine Kennung für die anderen Geräte und wie er hier heißt.
typedef Tischruf = ({String id, String text});

/// Alle am Tisch in einer Reihe: wer dran ist, wer schon fertig ist, wer gerade fehlt. Daneben die Zurufe.
class Tischleiste extends StatefulWidget {
  const Tischleiste({super.key, required this.leute, required this.da, required this.dran, required this.fertig, this.farben = stiftfarben, this.blase, required this.rufe, required this.onRuf});
  final List<Platz> leute;
  final List<bool> da;
  final Set<int> dran, fertig;

  /// Der Rand um jedes Gesicht, je Platz.
  final List<Color> farben;

  /// Der Tischruf von eben, wo in der Reihe Platz dafür ist.
  final Widget? blase;
  final List<Tischruf> rufe;
  final ValueChanged<String> onRuf;

  @override
  State<Tischleiste> createState() => _TischleisteState();
}

class _TischleisteState extends State<Tischleiste> {
  bool _offen = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), n = widget.leute.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              // Auch zu acht passen alle in eine Reihe.
              child: LayoutBuilder(
                builder: (context, box) {
                  final luecke = n > 6 && !breit ? 3.0 : 6.0, g = breit ? 44.0 : ((box.maxWidth + luecke) / n - luecke - 4).clamp(24.0, 36.0);
                  return Wrap(spacing: luecke, runSpacing: 6, children: [for (final (i, p) in widget.leute.indexed) _wer(f, l, i, p, g)]);
                },
              ),
            ),
            if (widget.blase case final b?) Flexible(child: Padding(padding: const EdgeInsets.only(right: 12), child: b)),
            // An einem gemeinsamen Gerät ruft man einfach laut.
            if (widget.rufe.isNotEmpty) IconButton(
              key: const ValueKey('alibi-rufen'),
              tooltip: l.gemeinsam_rufen,
              isSelected: _offen,
              style: IconButton.styleFrom(foregroundColor: f.papier, backgroundColor: _offen ? f.flaecheHoch : f.flaeche, minimumSize: const Size.square(MMass.tippflaeche)),
              icon: Icon(_offen ? Icons.close_rounded : Icons.chat_bubble_rounded, size: 22),
              onPressed: () => setState(() => _offen = !_offen),
            ),
          ],
        ),
        if (_offen)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in widget.rufe)
                  Wortkarte(r.text, key: ValueKey('ruf-${r.id}'), onTap: () {
                    setState(() => _offen = false);
                    widget.onRuf(r.id);
                  }),
              ],
            ),
          ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _wer(MFarben f, L l, int i, Platz p, double g) {
    final da = widget.da[i], dran = widget.dran.contains(i), fertig = widget.fertig.contains(i);
    return Semantics(
      label: '${p.name}${da ? '' : ', ${l.gemeinsam_weg}'}',
      selected: dran,
      checked: fertig ? true : null,
      excludeSemantics: true,
      child: Tooltip(
        message: p.name,
        excludeFromSemantics: true,
        child: SizedBox.square(
          dimension: g + 4,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (dran) Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: f.akzent))),
              Positioned(left: 2, top: 2, child: Kopf(p, widget.farben[i], groesse: g, name: false)),
              // Kein Opacity über dem Bild: Ein Schleier darüber kostet nichts.
              if (!da) Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: f.grund.withValues(alpha: 0.7)))),
              if (fertig || !da)
                Positioned(
                  right: -3,
                  bottom: -3,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: da ? f.akzent : f.flaecheHoch, border: Border.all(color: f.grund, width: 1.5)),
                    child: Icon(da ? Icons.check_rounded : Icons.cloud_off_rounded, size: 12, color: da ? f.akzentAuf : f.papier),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Jemand ruft etwas über den Tisch.
class Zurufblase extends StatelessWidget {
  const Zurufblase({super.key, required this.look, required this.farbe, required this.text, this.groesse = 52});
  final LookDef look;
  final Color farbe;
  final String text;
  final double groesse;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.6, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (context, g, kind) => Transform.scale(scale: g, alignment: Alignment.centerLeft, child: kind),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Kopf((look: look, name: ''), farbe, groesse: groesse, name: false),
          const SizedBox(width: 8),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: MDruck.karteikarte,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(14), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)),
                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 9, 16, 10),
                child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: 18, height: 1.2, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
