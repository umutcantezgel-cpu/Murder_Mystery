import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'briefe.dart';
import 'haus.dart';
import 'hausplan.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'vorrat.dart';
import 'werk.dart' show Seite;

/// Wie es ausging: der Schrank offen oder zu, die Sterne, und was darin lag.
class Hausergebnis extends StatefulWidget {
  const Hausergebnis({super.key, required this.tisch, required this.vorrat, required this.seiten, this.andere, this.nurBrief = false});
  final Haustisch tisch;
  final Unruhvorrat vorrat;

  /// Welche Hälften des Briefs hier gelesen werden.
  final Set<Seite> seiten;

  /// Wer die andere Hälfte hat; ohne Namen liegt sie zum Umdrehen daneben.
  final String? andere;

  /// Wie es ausging, steht schon daneben.
  final bool nurBrief;

  static String titel(L l, Haustisch t) => t.geschafft ? l.unruh_offen : (t.schrank!.zu ? l.unruh_klemmt : l.unruh_zeit_um);
  static String text(Haustisch t, Unruhvorrat v) => v.stimme(t.geschafft ? 'offen' : (t.schrank!.zu ? 'zu' : 'zeit'), t.schrank!.saat);

  @override
  State<Hausergebnis> createState() => _HausergebnisState();
}

class _HausergebnisState extends State<Hausergebnis> {
  bool _umgedreht = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = widget.tisch, v = widget.vorrat, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), nr = t.schrank!.plan.nummer, stand = context.watch<MetaStore>().unruh;
    final text = s.text.copyWith(fontSize: breit ? 21 : 18, height: 1.35);
    Widget brief(Seite seite) => Briefhaelfte(key: ValueKey('brief-${seite.name}'), seite: seite, text: seite == Seite.schrank ? v.anselm(nr!) : v.wilhelmine(nr!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.nurBrief) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: breit ? 190 : 124,
                height: breit ? 230 : 150,
                child: CustomPaint(painter: Schrankbild(nr ?? 3, offen: t.geschafft)),
              ),
              const SizedBox(width: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (t.geschafft)
                    Semantics(
                      label: '${t.sterne}/3',
                      child: Sterne(t.sterne, groesse: breit ? 60 : 44),
                    ),
                  const SizedBox(height: 4),
                  Text(t.geschafft ? l.unruh_rest(Uhrzeile.von(t.rest)) : l.unruh_offene_faecher(t.faecherOffen, t.schrank!.faecher.length), style: text.copyWith(fontWeight: FontWeight.w700)),
                  Text(l.unruh_fehlerzahl(t.schrank!.fehler), style: text),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],
        if (t.geschafft && nr != null) ...[
          Text('${nr + 1}. ${v.schrankname(nr)}', style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
          const SizedBox(height: 8),
          for (final seite in Seite.values)
            if (widget.seiten.contains(seite) || _umgedreht) Padding(padding: const EdgeInsets.only(bottom: 8), child: brief(seite)),
          if (widget.seiten.length < 2 && !_umgedreht)
            widget.andere == null
                ? MKnopf(
                    key: const ValueKey('brief-umdrehen'),
                    text: l.unruh_umdrehen,
                    art: MKnopfArt.zweit,
                    icon: Icons.flip_rounded,
                    onPressed: () {
                      Klang.instanz.spiele('blatt');
                      context.read<MetaStore>().unruh.lies(nr, Seite.values);
                      setState(() => _umgedreht = true);
                    },
                  )
                : (widget.andere == '' ? const SizedBox.shrink() : Text(l.unruh_erzaehlt(widget.andere!), style: text)),
          if (nr == Bauplan.haus.length - 1) ...[
            const SizedBox(height: 16),
            Text(
              v.stimme('schluss', 0),
              style: s.text.copyWith(fontSize: breit ? 23 : 19.5, height: 1.35, color: MFarben.von(context).akzentHell),
            ),
          ],
          if (nr >= Pflaumenfrage.abSchrank && !stand.pflaume) ...[const SizedBox(height: 22), Pflaumenfrage(vorrat: v)],
        ] else if (!t.geschafft)
          Text(l.unruh_tipp, style: text),
      ],
    );
  }
}

/// Restzeit in Worten für kleine Zeilen.
abstract final class Uhrzeile {
  static String von(int sekunden) => Schrankuhr.zeige(sekunden);
}
