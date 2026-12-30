import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../ermittlung/zitat.dart';
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'bande.dart';
import 'jagd.dart';
import 'notizen.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichenbild.dart';

/// Welche der acht Stimmen der Bande spricht (`ELSTERN` in `werkstatt/stimme.py`).
String elsternstimme(Elster wer) => 'elster${wer.nr % 4 + (wer.weiblich ? 0 : 4)}';

/// Ein Kopf aus der Kartei.
class Elsternkopf extends StatelessWidget {
  const Elsternkopf(this.wer, {super.key, this.groesse = 72, this.miene = PortraitStimmung.ruhig, this.rund = false});
  final Elster wer;
  final double groesse;
  final PortraitStimmung miene;
  final bool rund;

  @override
  Widget build(BuildContext context) => AlsBild(child: Portrait(look: aussehen(wer.zeichen, weiblich: wer.weiblich, haut: hautVon(wer), kleidung: wer.nr * 37), size: groesse, circle: rund, stimmung: miene));
}

int hautVon(Elster e) => const [1, 0, 2, 1, 0, 4, 1, 0, 0, 3, 5, 1, 4, 0, 2, 1, 5, 2, 1, 3, 1, 0, 2][e.nr % 23];

/// Der Steckbrief: sechs Zeichen zum Ankreuzen, daneben alle aus der Kartei, auf die es passt.
class Steckbriefseite extends StatefulWidget {
  const Steckbriefseite({super.key, required this.jagd, required this.vorrat, required this.onStand, required this.onZurueck});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final VoidCallback onStand, onZurueck;

  @override
  State<Steckbriefseite> createState() => _SteckbriefseiteState();
}

class _SteckbriefseiteState extends State<Steckbriefseite> {
  int? _wer;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), j = widget.jagd, v = widget.vorrat, breit = MRahmen.doppelseite(context), passt = [for (final e in v.bande) if (j.brief.passt(e.zeichen)) e], s = papierschrift(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.28);
    final gesagt = [for (final n in j.notizen) if (n.art == Notizart.zeichen) n], wer = passt.where((e) => e.nr == _wer).firstOrNull ?? (passt.length == 1 ? passt.first : null);
    return Tischseite(
      key: const ValueKey('els-brief-seite'),
      titel: l.els_steckbrief,
      text: j.fall.regeln.verkleidet > 0 ? l.els_brief_verkleidet : l.els_brief_text,
      onZu: widget.onZurueck,
      knoepfe: [MKnopf(key: const ValueKey('els-brief-zu'), text: l.els_zurueck, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Blatt(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final z in Zeichen.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(zeichenfrage(l, z), style: s.copyWith(fontWeight: FontWeight.w800, height: 1.1)),
                              Text(j.brief[z] == null ? '?' : zeichenname(l, z, j.brief[z]!), style: s.copyWith(fontSize: s.fontSize! - 2, height: 1.15, color: j.strittig(z) ? Bahn.rot : const Color(0xFF6B5A35))),
                              if (j.strittig(z)) Text(l.els_strittig, style: s.copyWith(fontSize: s.fontSize! - 3, height: 1.1, color: Bahn.rot, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        for (var w = 0; w < 4; w++) _marke(context, z, w, breit ? 54 : 41),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(l.els_passt(passt.length), style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)),
          const SizedBox(height: 8),
          if (passt.isEmpty) Text(l.els_passt_niemand, style: text),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in passt)
                Semantics(
                  button: true,
                  selected: wer == e,
                  label: e.name,
                  excludeSemantics: true,
                  onTap: () => setState(() => _wer = e.nr),
                  child: MTipp(
                    key: ValueKey('els-kopf-${e.nr}'),
                    onTap: () {
                      Klang.instanz.spiele('karte', varianten: 3);
                      setState(() => _wer = e.nr);
                    },
                    child: Container(
                      width: breit ? 104 : 78,
                      decoration: BoxDecoration(color: wer == e ? Bahn.gold : Bahn.papier, borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 5),
                      child: Column(
                        children: [
                          ClipRRect(borderRadius: BorderRadius.circular(4), child: ColoredBox(color: const Color(0xFFB9CBE4), child: Elsternkopf(e, groesse: breit ? 96 : 70))),
                          const SizedBox(height: 3),
                          FittedBox(child: Text(e.name.split(' ').last, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: 15, height: 1.1, fontWeight: FontWeight.w800, color: Bahn.tinte))),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (wer != null) ...[const SizedBox(height: 12), Karteiblatt(wer)],
          if (gesagt.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(l.els_gesagt, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)),
            const SizedBox(height: 8),
            for (final n in gesagt.reversed) Padding(padding: const EdgeInsets.only(bottom: 8), child: Notizzettel(n, vorrat: v, gelogen: j.gelogen(n), mitOrt: true)),
          ],
        ],
      ),
    );
  }

  Widget _marke(BuildContext context, Zeichen z, int w, double g) {
    final l = L.of(context), j = widget.jagd, an = j.brief[z] == w;
    void tu() {
      Klang.instanz.spiele('rasten', varianten: 3, laut: 0.6);
      setState(() => j.brief = j.brief.mit(z, an ? null : w));
      widget.onStand();
    }

    return Padding(
      padding: const EdgeInsets.only(left: 5),
      child: Semantics(
        button: true,
        selected: an,
        label: '${zeichenfrage(l, z)}: ${zeichenname(l, z, w)}',
        excludeSemantics: true,
        onTap: tu,
        child: MTipp(
          key: ValueKey('els-marke-${z.name}-$w'),
          onTap: tu,
          child: Container(
            width: g + 6,
            height: g + 6,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: an ? Bahn.gold : const Color(0xFFEFE3C4), borderRadius: BorderRadius.circular(6), border: Border.all(color: an ? Bahn.tinte : const Color(0xFFCDBB8E), width: an ? 2.4 : 1.2)),
            child: Opacity(opacity: an || j.brief[z] == null ? 1 : 0.4, child: Zeichenbild(z, w, groesse: g - 4)),
          ),
        ),
      ),
    );
  }
}

/// Die Karteikarte: wer es ist, woran man die Person erkennt und, wenn man sie schon hatte, was sie gestanden hat.
class Karteiblatt extends StatelessWidget {
  const Karteiblatt(this.wer, {super.key, this.gestaendnis = false, this.stumm = false});
  final Elster wer;
  final bool gestaendnis, stumm;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = papierschrift(context), breit = MRahmen.doppelseite(context);
    return Blatt(
      rand: Bahn.rot,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(5), child: ColoredBox(color: const Color(0xFFB9CBE4), child: Elsternkopf(wer, groesse: breit ? 128 : 92))),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(wer.name, style: s.copyWith(fontSize: s.fontSize! + 5, height: 1.1, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(wer.karte, style: s)],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (final z in Zeichen.values) Tooltip(message: zeichenname(l, z, wer.zeichen[z.index]), child: Zeichenbild(z, wer.zeichen[z.index], groesse: breit ? 56 : 42))],
          ),
          if (gestaendnis) ...[
            const SizedBox(height: 10),
            Durchsage(zeilen: [if (!stumm) (elsternstimme(wer), wer.gestaendnis)], nach: const Duration(milliseconds: 500), child: Text(zitat(l, wer.gestaendnis), style: s.copyWith(fontStyle: MKlareSchrift.kursive))),
          ],
        ],
      ),
    );
  }
}
