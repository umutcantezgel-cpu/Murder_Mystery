import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import 'jagd.dart';
import 'karte.dart';
import 'notizen.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Eine Seite aus dem Reiseführer.
class Fuehrerblatt extends StatelessWidget {
  const Fuehrerblatt(this.stadt, {super.key, this.weg, this.gestrichen = false});
  final Stadt stadt;

  /// Wie man von hier dorthin kommt.
  final String? weg;
  final bool gestrichen;

  @override
  Widget build(BuildContext context) {
    final s = papierschrift(context), l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stadtkopf(stadt: stadt, zeit: 1440 + 13 * 60, hoehe: MRahmen.doppelseite(context) ? 230 : 150, mitName: false, uhr: false),
        const SizedBox(height: 8),
        Blatt(
          rand: gestrichen ? const Color(0xFF8A8FA3) : Bahn.gold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(stadt.name, style: s.copyWith(fontSize: s.fontSize! + 7, height: 1.1, fontWeight: FontWeight.w800, decoration: gestrichen ? TextDecoration.lineThrough : null)),
              if (weg case final w?) Text(w, style: s.copyWith(fontSize: s.fontSize! - 1.5, color: const Color(0xFF8A6A2E), fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final f in stadt.fakten)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: EdgeInsets.only(top: s.fontSize! * 0.42, right: 9), child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: Bahn.rot, shape: BoxShape.circle))), Expanded(child: Text(f.buch, style: s))]),
                ),
              Text(l.els_danke(stadt.danke), style: s.copyWith(fontStyle: MKlareSchrift.kursive, color: const Color(0xFF5B5140))),
            ],
          ),
        ),
      ],
    );
  }
}

/// Der Reiseführer unterwegs: oben, was man gehört hat, darunter alle Städte, in die man von hier aus kommt.
class Reisefuehrer extends StatefulWidget {
  const Reisefuehrer({super.key, required this.jagd, required this.vorrat, required this.onStand, required this.onZurueck});
  final Jagd jagd;
  final Elsternvorrat vorrat;
  final VoidCallback onStand, onZurueck;

  @override
  State<Reisefuehrer> createState() => _ReisefuehrerState();
}

class _ReisefuehrerState extends State<Reisefuehrer> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), j = widget.jagd, v = widget.vorrat, ziele = j.netz.nachbarn(j.stadt)..sort((a, b) => j.netz.richtung(j.stadt, a).index.compareTo(j.netz.richtung(j.stadt, b).index)), z = ziele[_i % ziele.length], weg = j.gestrichen(z);
    final gehoert = [for (final n in j.notizen) if (n.stadt == j.stadt && const {Notizart.satz, Notizart.richtung, Notizart.abteil}.contains(n.art)) n];
    return Tischseite(
      key: const ValueKey('els-fuehrer-seite'),
      marke: v.staedte[j.stadt]!.name,
      titel: l.els_fuehrer,
      text: l.els_fuehrer_text,
      onZu: widget.onZurueck,
      knoepfe: [
        MKnopf(key: const ValueKey('els-streichen'), text: weg ? l.els_doch : l.els_streichen, art: MKnopfArt.zweit, icon: weg ? Icons.undo_rounded : Icons.close_rounded, onPressed: () {
          Klang.instanz.spiele('hand_feder');
          setState(() => j.streiche(z));
          widget.onStand();
        }),
        MKnopf(key: const ValueKey('els-fuehrer-zu'), text: l.els_in_die_stadt, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final n in gehoert) Padding(padding: const EdgeInsets.only(bottom: 8), child: Notizzettel(n, vorrat: v, gelogen: j.gelogen(n))),
          if (gehoert.isEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.els_nichts_gehoert, style: MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 18 : 16))),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, x) in ziele.indexed)
                _Reiter(key: ValueKey('els-reiter-$i'), text: v.staedte[x]!.name, an: x == z, weg: j.gestrichen(x), onTap: () {
                  Klang.instanz.spiele('blatt', varianten: 4, laut: 0.6);
                  setState(() => _i = i);
                }),
            ],
          ),
          const SizedBox(height: 10),
          Fuehrerblatt(v.staedte[z]!, key: ValueKey(z), gestrichen: weg, weg: '${l.els_richtung(richtungsname(l, j.netz.richtung(j.stadt, z).index))}, ${j.netz.uebersWasser(j.stadt, z) ? l.els_mit_schiff(dauer(l, j.netz.dauer(j.stadt, z))) : l.els_mit_zug(dauer(l, j.netz.dauer(j.stadt, z)))}'),
        ],
      ),
    );
  }
}

class _Reiter extends StatelessWidget {
  const _Reiter({super.key, required this.text, required this.an, required this.weg, required this.onTap});
  final String text;
  final bool an, weg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: an,
    label: text,
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(color: an ? Bahn.gold : (weg ? const Color(0xFF4A5170) : Bahn.blau), borderRadius: BorderRadius.circular(6), border: Border.all(color: an ? Bahn.papier : const Color(0x55FFFFFF), width: an ? 2 : 1)),
        child: Text(text, style: MRohSchrift.titel.copyWith(fontSize: 17, height: 1.1, color: an ? Bahn.tinte : Bahn.papier, decoration: weg ? TextDecoration.lineThrough : null, decorationThickness: 3)),
      ),
    ),
  );
}

/// Die Karte, groß. Wer eine Stadt antippt, liest darunter, was es dort gibt.
class Kartenseite extends StatefulWidget {
  const Kartenseite({super.key, required this.vorrat, this.jagd, required this.onZurueck, this.beute = const {}, this.neu = false, this.zurueckText});
  final Elsternvorrat vorrat;
  final Jagd? jagd;
  final VoidCallback onZurueck;
  final Set<String> beute;
  final bool neu;
  final String? zurueckText;

  @override
  State<Kartenseite> createState() => _KartenseiteState();
}

class _KartenseiteState extends State<Kartenseite> {
  late String? _wahl = widget.jagd?.stadt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), j = widget.jagd, v = widget.vorrat, breit = MRahmen.doppelseite(context), ziele = j == null ? const <String>{} : j.netz.nachbarn(j.stadt).toSet();
    final netz = v.netz, w = _wahl;
    return Tischseite(
      key: const ValueKey('els-karte-seite'),
      marke: j == null ? null : v.staedte[j.stadt]!.name,
      titel: l.els_karte,
      text: l.els_karte_text,
      onZu: widget.onZurueck,
      knoepfe: [MKnopf(key: const ValueKey('els-karte-zu'), text: widget.zurueckText ?? l.els_in_die_stadt, icon: Icons.arrow_back_rounded, onPressed: widget.onZurueck)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: breit ? (MediaQuery.sizeOf(context).height * 0.62).clamp(320, 760) : 380,
            child: Europakarte(vorrat: v, hier: j?.stadt, route: j?.route ?? const [], ziele: ziele, gestrichen: j == null ? const {} : {for (final z in ziele) if (j.gestrichen(z)) z}, wahl: w == j?.stadt ? null : w, kraehen: widget.beute, neu: widget.neu, onStadt: (s) {
              Klang.instanz.spiele('rasten', varianten: 3, laut: 0.6);
              setState(() => _wahl = s);
            }),
          ),
          const SizedBox(height: 12),
          if (w != null) ...[
            Fuehrerblatt(v.staedte[w]!, key: ValueKey(w), weg: j != null && netz.verbunden(j.stadt, w) ? '${l.els_richtung(richtungsname(l, netz.richtung(j.stadt, w).index))}, ${netz.uebersWasser(j.stadt, w) ? l.els_mit_schiff(dauer(l, netz.dauer(j.stadt, w))) : l.els_mit_zug(dauer(l, netz.dauer(j.stadt, w)))}' : null),
            const SizedBox(height: 10),
            Text(l.els_von_hier, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 24 : 20, height: 1.15)),
            const SizedBox(height: 8),
            // Auch ohne Finger und Maus kommt man so von Stadt zu Stadt.
            Wrap(spacing: 8, runSpacing: 8, children: [for (final n in netz.nachbarn(w)) _Reiter(key: ValueKey('els-nachbar-$n'), text: v.staedte[n]!.name, an: false, weg: false, onTap: () => setState(() => _wahl = n))]),
          ] else
            Wrap(spacing: 8, runSpacing: 8, children: [for (final n in v.staedte.values) _Reiter(key: ValueKey('els-nachbar-${n.id}'), text: n.name, an: false, weg: false, onTap: () => setState(() => _wahl = n.id))]),
        ],
      ),
    );
  }
}
