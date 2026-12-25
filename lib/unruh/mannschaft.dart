import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/zeichen.dart' show stiftfarben;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'am_schrank/teile.dart' show Lampenreihe;
import 'hausabend.dart';
import 'hausplan.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'zwillinge.dart';

/// Um die Wette spielt immer die eine Hälfte für Anselm und die andere für Wilhelmine.
abstract final class Mannschaft {
  static const farben = [Color(0xFFE3A857), Color(0xFFB99BE6)], bilder = [anselmUnruh, wilhelmineUnruh];
  static String name(L l, int m) => m == 0 ? l.unruh_leute_anselm : l.unruh_leute_wilhelmine;
}

typedef Kartenplatz = ({String id, Platz platz, Color farbe});

/// Jede Person hat den ganzen Abend dieselbe Farbe, egal in welcher Mannschaft.
Color abendstift(Hausabend abend, String id) => stiftfarben[(abend.platz(id) ?? 0) % stiftfarben.length];

/// Eine Mannschaft auf einer Karte: für wen sie antritt, wer dabei ist, und darunter, wie es um ihren Schrank steht.
class Mannschaftskarte extends StatelessWidget {
  const Mannschaftskarte(this.m, {super.key, this.titel, required this.leute, this.vorn, this.gewaehlt, this.onTipp, this.hell = false, this.unten});
  final int m;

  /// Statt des Namens der Mannschaft.
  final String? titel;
  final List<Kartenplatz> leute;

  /// Wer am Schrank steht.
  final String? vorn;
  final String? gewaehlt;
  final ValueChanged<String>? onTipp;

  /// Umrandet in der Farbe der Mannschaft.
  final bool hell;
  final Widget? unten;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), farbe = Mannschaft.farben[m], g = breit ? 68.0 : 45.0;
    return Container(
      padding: EdgeInsets.fromLTRB(breit ? 16 : 10, 12, breit ? 16 : 10, 12),
      decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: hell ? farbe : f.linieStark, width: hell ? 2.4 : 1.2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(child: Kopf((look: Mannschaft.bilder[m], name: ''), farbe, groesse: breit ? 50 : 38, name: false)),
              SizedBox(width: breit ? 12 : 8),
              Expanded(child: Text(titel ?? Mannschaft.name(l, m), style: s.ueberschrift.copyWith(fontSize: breit ? 24 : 18.5, height: 1.1, color: farbe))),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: breit ? 10 : 6,
            runSpacing: 6,
            children: [
              for (final p in leute)
                _tippbar(
                  p.id,
                  p.platz.name,
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Kopf(p.platz, p.id == gewaehlt ? f.akzentHell : p.farbe, groesse: g),
                      if (vorn != null) SizedBox(width: g * 1.35, child: Text(p.id == vorn ? l.unruh_steht_vorn : '', textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.visible, softWrap: false, style: s.text.copyWith(fontSize: breit ? 15 : 13, height: 1.1, color: farbe))),
                    ],
                  ),
                ),
            ],
          ),
          if (unten case final u?) ...[const SizedBox(height: 8), u],
        ],
      ),
    );
  }

  Widget _tippbar(String id, String name, Widget kopf) => onTipp == null
      ? kopf
      : Semantics(
          button: true,
          selected: id == gewaehlt,
          label: name,
          excludeSemantics: true,
          onTap: () => onTipp!(id),
          child: MTipp(key: ValueKey('kopf-$id'), onTap: () => onTipp!(id), child: kopf),
        );
}

/// Beide Mannschaften nebeneinander und was ihre Schränke machen, während noch gespielt wird oder am Ende.
class Mannschaftsstand extends StatelessWidget {
  const Mannschaftsstand(this.abend, {super.key, required this.leute});
  final Hausabend abend;
  final List<Kartenplatz> Function(Haustisch t) leute;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (m, t) in abend.tische.indexed) ...[
        if (m > 0) SizedBox(width: MRahmen.doppelseite(context) ? 16 : 8),
        Expanded(child: Mannschaftskarte(m, leute: leute(t), hell: m == abend.sieger, unten: Schrankstand(t))),
      ],
    ],
  );
}

/// Ein kleiner Schrank, seine offenen Fächer als Lampen, und ob er noch aufgehen kann.
class Schrankstand extends StatelessWidget {
  const Schrankstand(this.tisch, {super.key});
  final Haustisch tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = tisch, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), n = t.schrank!.faecher.length;
    final text = switch (t.phase) {
      Hausphase.vorher => l.unruh_noch_nicht_da,
      Hausphase.danach when t.geschafft => l.unruh_rest(Schrankuhr.zeige(t.rest)),
      Hausphase.danach when t.schrank!.zu => l.unruh_klemmt_kurz,
      _ => l.unruh_offene_faecher(t.faecherOffen, n),
    };
    return Row(
      children: [
        SizedBox(width: breit ? 62 : 40, height: breit ? 76 : 50, child: CustomPaint(painter: Schrankbild(t.schrank!.plan.nummer ?? 3, offen: t.geschafft))),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Lampenreihe(an: t.faecherOffen, von: n)),
              Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 15, height: 1.2)),
            ],
          ),
        ),
      ],
    );
  }
}
