import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'pokal.dart';
import 'stand.dart';

/// Jemand am Tisch, so wie ein Spiel ihn kennt.
typedef Tischgast = ({String name, LookDef look});

/// Die Uhr im Hinterzimmer. Nur Tests stellen sie.
DateTime Function() rundenuhr = DateTime.now;

/// Der heutige Abend, so wie er im Buch steht.
String get rundentag => Nachtkalender.schreibe(spieltag(rundenuhr()));

/// Trägt ein zu Ende gespieltes Spiel ins Buch der Stammrunde ein. [sieger] und [glanz] nennen Plätze in [leute];
/// [geschafft] gehört zu Spielen, die alle zusammen gewinnen oder verlieren. Zweimal dieselbe [kennung] zählt einmal.
void meldeRunde(MetaStore meta, {required String spiel, required List<Tischgast> leute, Iterable<int> sieger = const [], bool? geschafft, bool jeder = false, Map<Glanz, Iterable<int>> glanz = const {}, String? titel, String? kennung}) =>
    // Spiele melden sich mitten im Umblättern: erst wenn das fertig ist, ändert sich der Spielstand.
    scheduleMicrotask(() => meta.stammrunde.trageEin(tag: rundentag, stunde: rundenuhr().hour, spiel: spiel, leute: leute, sieger: sieger, geschafft: geschafft, jeder: jeder, glanz: glanz, titel: titel, kennung: kennung));

/// Die Plätze mit dem höchsten Wert. Niemand, wenn alle leer ausgingen oder mehr als die Hälfte gleichauf liegt.
List<int> spitze<T>(List<T> leute, int Function(T) wert) {
  final hoch = leute.fold(0, (m, p) => wert(p) > m ? wert(p) : m), wer = [for (final (i, p) in leute.indexed) if (hoch > 0 && wert(p) == hoch) i];
  return wer.length * 2 > leute.length ? const [] : wer;
}

/// Meldet ein Spiel, das keine Namen kennt, für alle, die heute im Hinterzimmer sitzen. Sitzt dort niemand, geschieht nichts.
void meldeHeutige(MetaStore meta, {required String spiel, required bool geschafft, bool jeder = false, String? kennung}) {
  final da = meta.stammrunde.heute(rundentag);
  if (da.length >= 2) meldeRunde(meta, spiel: spiel, leute: [for (final m in da) (name: m.name, look: m.look)], geschafft: geschafft, jeder: jeder, kennung: kennung);
}

/// Spiele, bei denen erst im Hinterzimmer gesagt wird, wer gewonnen hat (`/stammrunde?spiel=…`).
const nachgefragt = {'gesucht'};

/// Steht am Ende jedes Partyspiels: wohin der Pokal geht. Führt ins Hinterzimmer, wenn [hin] gilt; wer am eigenen Gerät in
/// einer Runde sitzt, bleibt dort.
class Pokalzeile extends StatelessWidget {
  const Pokalzeile({super.key, this.hin = true, this.spiel});
  final bool hin;

  /// Nur zeigen, wenn dieses Spiel zuletzt eingetragen wurde.
  final String? spiel;

  @override
  Widget build(BuildContext context) {
    final stand = context.watch<MetaStore>().stammrunde, r = stand.runden.lastOrNull;
    if (r == null || r.tag != rundentag || spiel != null && spiel != r.spiel) return const SizedBox.shrink();
    final l = L.of(context);
    final g = stand.lauf.gangVon(stand.runden.length - 1), name = g == null ? '' : stand.nameVon(g.wer);
    final satz = g == null ? (r.geschafft == null ? null : (r.geschafft! ? l.stamm_zusammen_ja : l.stamm_zusammen_nein)) : (g.verteidigt ? l.stamm_bleibt_bei(name) : l.stamm_geht_an(name));
    return _Karte(dinge: stand.lauf.dinge, titel: satz, text: l.stamm_steht, wohin: hin ? Routes.stammrunde : null);
  }
}

/// Nach einem Spiel in Banden: Wer dabei war, wird im Hinterzimmer angetippt.
class Siegerfrage extends StatelessWidget {
  const Siegerfrage(this.spiel, {super.key});

  /// Eines aus [nachgefragt].
  final String spiel;

  @override
  Widget build(BuildContext context) => _Karte(dinge: context.watch<MetaStore>().stammrunde.lauf.dinge, titel: L.of(context).stamm_wer_gewann, text: L.of(context).stamm_wer_gewann_text, wohin: '${Routes.stammrunde}?spiel=$spiel');
}

class _Karte extends StatelessWidget {
  const _Karte({required this.dinge, required this.titel, required this.text, required this.wohin});
  final int dinge;
  final String? titel, wohin;
  final String text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), schrift = MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.25);
    void geh() => context.go(wohin!);
    final karte = Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
      decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.akzent.withValues(alpha: 0.6), width: 1.5)),
      child: Row(
        children: [
          Pokalbild(dinge: dinge, breite: breit ? 58 : 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (titel != null) Text(titel!, style: schrift.copyWith(fontWeight: FontWeight.w700, fontSize: schrift.fontSize! + 1.5)),
                Text(text, style: schrift),
              ],
            ),
          ),
          if (wohin != null) Icon(Icons.arrow_forward_rounded, color: f.akzentHell),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s20),
      child: wohin == null
          ? karte
          : Semantics(
              button: true,
              label: [?titel, L.of(context).stamm_zur_runde].join('. '),
              excludeSemantics: true,
              onTap: geh,
              child: MTipp(key: const ValueKey('zur-stammrunde'), onTap: geh, child: karte),
            ),
    );
  }
}
