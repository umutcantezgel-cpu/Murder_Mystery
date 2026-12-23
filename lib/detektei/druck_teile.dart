import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../l10n/lookup.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import '../ui/widgets/einstellungen.dart' show EinstellungsKopf;

/// Die Anleitung aus dem Inhalt: Zeilen mit „1.“, „2.“ werden zu Schritten mit großer Nummer.
class DruckSchritte extends StatelessWidget {
  const DruckSchritte(this.text, {super.key});

  final String text;

  static final _nummer = RegExp(r'^(\d)\.\s+');

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final t = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final z in text.split('\n'))
          if (_nummer.firstMatch(z) case final m?)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 34 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6), child: Text(m[1]!, style: t.titel.copyWith(fontSize: 34, height: 1, color: f.akzent))),
                  Expanded(child: Padding(padding: const EdgeInsets.only(top: 6), child: Text(z.substring(m.end), style: t.text))),
                ],
              ),
            )
          else if (!z.trimRight().endsWith(':'))
            Text(z, style: t.leise),
      ],
    );
  }
}

/// Wer am Tisch sitzt: die Zahl groß, Knöpfe und Regler dazu, und darunter setzen sich die Leute
/// dazu oder stehen wieder auf.
class TischRegler extends StatelessWidget {
  const TischRegler({super.key, required this.anzahl, required this.wert, required this.min, required this.max, required this.zeile, required this.leute, required this.onWahl});

  /// Personen am Tisch, wie sie oben groß stehen; [wert] ist, was der Regler zählt.
  final int anzahl, wert, min, max;
  final String zeile;
  final List<({String id, LookDef? look, Color? farbe})> leute;
  final ValueChanged<int> onWahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final t = MSchrift.von(context);
    Widget knopf(String tipp, IconData bild, int? ziel) => IconButton(
          tooltip: tipp,
          onPressed: ziel == null ? null : () => onWahl(ziel),
          icon: Icon(bild),
          iconSize: 30,
          color: f.akzentAuf,
          disabledColor: f.papierLeise.withValues(alpha: 0.4),
          style: IconButton.styleFrom(
            backgroundColor: f.akzent,
            disabledBackgroundColor: f.flaecheHoch.withValues(alpha: 0.6),
            fixedSize: const Size(60, 52),
            shape: const MSchraege(schraege: 10, links: true),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EinstellungsKopf(l.detektei_druck_personen),
        Row(
          children: [
            knopf(l.detektei_druck_personen_weniger, Icons.remove_rounded, wert > min ? wert - 1 : null),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: MMass.s8),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(l.detektei_druck_personen_anzahl('$anzahl'), style: t.titel.copyWith(fontSize: 52, height: 1.1))),
              ),
            ),
            knopf(l.detektei_druck_personen_mehr, Icons.add_rounded, wert < max ? wert + 1 : null),
          ],
        ),
        MPapierRegler(
          child: Slider(
            value: wert.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) {
              if (v.round() != wert) onWahl(v.round());
            },
          ),
        ),
        const SizedBox(height: MMass.s4),
        MGanzeWorte(zeile, stil: t.leise),
        const SizedBox(height: MMass.s12),
        ExcludeSemantics(
          child: AnimatedSize(
            duration: MBewegung.normal(context),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in leute)
                  TweenAnimationBuilder<double>(
                    key: ValueKey('platz-${p.id}'),
                    duration: MBewegung.normal(context),
                    curve: Curves.easeOutBack,
                    tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0.4, end: 1),
                    builder: (context, a, bild) => Transform.scale(scale: a, child: bild),
                    child: p.look == null
                        ? DecoratedBox(
                            decoration: BoxDecoration(color: f.flaecheHoch, border: Border.all(color: f.linieStark)),
                            child: SizedBox.square(dimension: 52, child: Icon(Icons.record_voice_over_rounded, color: f.akzentHell)),
                          )
                        : MPortrait(look: p.look!, groesse: 52, akzent: p.farbe),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: MMass.s24),
      ],
    );
  }
}

/// Der Inhalt ließ sich nicht laden: ein Satz und der Knopf für den nächsten Versuch.
class DruckFehler extends StatelessWidget {
  const DruckFehler({super.key, required this.nochmal});

  final VoidCallback nochmal;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.abend_fehler, style: MSchrift.von(context).text),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.abend_nochmal, art: MKnopfArt.zweit, onPressed: nochmal),
      ],
    );
  }
}
