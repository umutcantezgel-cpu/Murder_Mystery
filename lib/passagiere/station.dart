import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'orte.dart';
import 'reise.dart';
import 'stimme.dart';
import 'tafel.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichen.dart';

/// Was an der Stelle geschieht, die man für den Tag angesteuert hat. Danach geht es zu Tisch.
class Stationsseite extends StatefulWidget {
  const Stationsseite({super.key, required this.reise, required this.vorrat, required this.kartei, required this.onStand, required this.onKaffee, required this.onTisch, required this.onZu});
  final Reise reise;
  final Passagiervorrat vorrat;

  /// Wen man schon kennt: Von denen kommt Post.
  final Set<int> kartei;
  final VoidCallback onStand, onKaffee, onTisch, onZu;

  @override
  State<Stationsseite> createState() => StationsseiteState();
}

class StationsseiteState extends State<Stationsseite> {
  Reise get r => widget.reise;
  Passagiervorrat get v => widget.vorrat;

  void _tu(int was, VoidCallback folge, {String klang = 'erfolg'}) {
    Klang.instanz.spiele(klang, laut: 0.75);
    if (klang == 'pass_kartoffel') {
      for (final ms in const [420, 760, 1240]) {
        Klang.instanz.spiele(klang, laut: 0.6, nach: Duration(milliseconds: ms));
      }
    }
    setState(() {
      folge();
      r.getan = was;
    });
    widget.onStand();
  }

  void waehle(Begegnung b, int i) {
    final w = b.wahl[i];
    _tu(i, () {
      r
        ..knoepfe += w.knoepfe
        ..geduld = (r.geduld + w.geduld).clamp(1, Reise.meisteGeduld);
      if (w.sache case final h?) r.nimm(h);
    }, klang: w.sache != null ? 'schublade' : (w.knoepfe > 0 ? 'muenze' : 'tisch_glocke'));
  }

  void kaufe(Hilfe h) {
    final preis = r.preis(h);
    if (r.knoepfe < preis || (h != Hilfe.geduld && r.sachen.length >= Reise.meisteSachen)) return;
    Klang.instanz.spiele('eigen_kleingeld', laut: 0.8);
    setState(() {
      r
        ..knoepfe -= preis
        ..nimm(h);
      // Jede Sache gibt es nur einmal, darum steht hier, was schon weg ist.
      r.getan = (r.getan ?? 0) | 1 << h.index;
    });
    widget.onStand();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), art = r.halt.art, wort = v.stationen[art]!, breit = MRahmen.doppelseite(context);
    final begegnung = art == Stationsart.begegnung ? v.begegnungen[r.los('begegnung', v.begegnungen.length)] : null;
    // Ohne Wahl bleibt die Stelle offen, aber niemand muss etwas nehmen.
    final offen = art == Stationsart.begegnung && r.getan == null;
    return Tischseite(
      key: ValueKey('pass-station-${art.name}'),
      marke: l.pass_tag(r.tag + 1, r.route.abende),
      titel: begegnung?.titel ?? wort.name,
      text: begegnung == null ? wort.regel : null,
      onZu: widget.onZu,
      knoepfe: [
        if (!offen)
          MKnopf(key: const ValueKey('pass-zu-tisch'), text: l.pass_zu_tisch, gross: art != Stationsart.kaffee || r.getan != null, art: art == Stationsart.kaffee && r.getan == null ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.dinner_dining_rounded, onPressed: widget.onTisch),
        if (art == Stationsart.kaffee && r.getan == null)
          MKnopf(key: const ValueKey('pass-kaffee'), text: l.pass_kaffee_los, gross: true, icon: Icons.coffee_rounded, onPressed: widget.onKaffee),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(height: breit ? 210 : 136, child: CustomPaint(painter: Ortsbild(art)))),
          const SizedBox(height: 12),
          Row(
            children: [
              Knopfgeld(r.knoepfe, groesse: 24),
              const SizedBox(width: 18),
              Geduldsanker(r.geduld, groesse: 24),
              const Spacer(),
              for (final h in r.sachen) Padding(padding: const EdgeInsets.only(left: 6), child: Tooltip(message: v.sachen[h]!, child: Icon(hilfebild(h), size: 24, color: MFarben.von(context).akzentHell))),
            ],
          ),
          const SizedBox(height: 14),
          ...switch (art) {
            Stationsart.begegnung => _begegnung(context, begegnung!),
            Stationsart.kiosk => _kiosk(context),
            Stationsart.kombuese => _kombuese(context),
            Stationsart.insel => _insel(context),
            Stationsart.kaffee => [Text(r.getan == null ? l.pass_kaffee_text : (r.getan == 1 ? l.pass_kaffee_gut : l.pass_kaffee_schlecht), style: _text(context))],
            Stationsart.post => _post(context),
          },
        ],
      ),
    );
  }

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.32);

  List<Widget> _begegnung(BuildContext context, Begegnung b) {
    final l = L.of(context), getan = r.getan;
    return [
      Blatt(child: Text(b.text, style: papierschrift(context, plus: 1))),
      const SizedBox(height: 14),
      if (getan == null)
        for (final (i, w) in b.wahl.indexed) Padding(padding: const EdgeInsets.only(bottom: 9), child: MKnopf(key: ValueKey('pass-wahl-$i'), text: w.text, art: MKnopfArt.zweit, ganzeWorte: true, breit: true, onPressed: r.knoepfe + w.knoepfe < 0 ? null : () => waehle(b, i)))
      else ...[
        Blatt(rand: Saal.mit, child: Text(b.wahl[getan].folge, style: papierschrift(context, plus: 1))),
        const SizedBox(height: 12),
        _wirkung(context, l, b.wahl[getan]),
      ],
    ];
  }

  Widget _wirkung(BuildContext context, L l, Wahl w) => Wrap(
    spacing: 16,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (w.knoepfe != 0) Row(mainAxisSize: MainAxisSize.min, children: [Text(w.knoepfe > 0 ? '+' : '−', style: _text(context)), Knopfgeld(w.knoepfe.abs(), groesse: 24)]),
      if (w.geduld != 0) Row(mainAxisSize: MainAxisSize.min, children: [Text(w.geduld > 0 ? '+' : '−', style: _text(context)), Geduldsanker(w.geduld.abs(), groesse: 24)]),
      if (w.sache case final h?) Bildzeile.icon(hilfebild(h), v.sachen[h]!, v.hilfen[h]!.regel),
    ],
  );

  List<Widget> _kiosk(BuildContext context) {
    final l = L.of(context), voll = r.sachen.length >= Reise.meisteSachen;
    return [
      for (final h in r.auslage('kiosk', 4))
        () {
          final weg = (r.getan ?? 0) >> h.index & 1 == 1, geht = !weg && r.knoepfe >= r.preis(h) && (h == Hilfe.geduld || !voll);
          return Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Bildzeile.icon(
              hilfebild(h),
              v.sachen[h]!,
              h == Hilfe.geduld ? l.pass_blumen : v.hilfen[h]!.regel,
              key: ValueKey('pass-kauf-${h.name}'),
              leise: !geht,
              onTap: geht ? () => kaufe(h) : null,
              hinten: weg ? Icon(Icons.check_rounded, size: 28, semanticLabel: l.pass_gekauft, color: MFarben.von(context).akzentHell) : Knopfgeld(r.preis(h), groesse: 24),
            ),
          );
        }(),
      if (voll) Text(l.pass_sack_voll, style: _text(context)),
    ];
  }

  List<Widget> _kombuese(BuildContext context) {
    final l = L.of(context), getan = r.getan, muede = r.mannschaft.any((p) => !r.bereit(p, v.leute[p].kann));
    if (getan != null) return [Kapitaenswort([l.pass_schaelen_danach, l.pass_schlafen_danach, l.pass_suppe_danach][getan])];
    return [
      Kapitaenswort(l.pass_kombuese_text),
      const SizedBox(height: 14),
      if (r.wind < 10)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Bildzeile.icon(Icons.soup_kitchen_rounded, l.pass_schaelen, l.pass_schaelen_text, key: const ValueKey('pass-kombuese-0'), onTap: () => _tu(0, () => r.nimm(Hilfe.geduld), klang: 'pass_kartoffel')),
        ),
      if (r.mannschaft.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Bildzeile.icon(Icons.bedtime_rounded, l.pass_schlafen, l.pass_schlafen_text, key: const ValueKey('pass-kombuese-1'), leise: !muede, onTap: () => _tu(1, r.zuletzt.clear, klang: 'regung_stoff')),
        ),
      Bildzeile.icon(Icons.ramen_dining_rounded, l.pass_suppe, l.pass_suppe_text, key: const ValueKey('pass-kombuese-2'), onTap: () => _tu(2, () => r.knoepfe += 3, klang: 'regung_geschirr')),
    ];
  }

  List<Widget> _insel(BuildContext context) {
    final l = L.of(context), was = r.auslage('insel', 3), getan = r.getan;
    if (getan != null) return [Blatt(rand: Saal.mit, child: Text(l.pass_insel_danach(v.sachen[Hilfe.values[getan]]!), style: papierschrift(context, plus: 1)))];
    if (r.sachen.length >= Reise.meisteSachen) return [Text(l.pass_sack_voll, style: _text(context))];
    return [
      for (final h in was) Padding(padding: const EdgeInsets.only(bottom: 9), child: Bildzeile.icon(hilfebild(h), v.sachen[h]!, h == Hilfe.geduld ? l.pass_blumen : v.hilfen[h]!.regel, key: ValueKey('pass-insel-${h.name}'), onTap: () => _tu(h.index, () => r.nimm(h), klang: 'schublade'))),
    ];
  }

  List<Widget> _post(BuildContext context) {
    final l = L.of(context), bekannt = widget.kartei.toList()..sort(), von = bekannt.isEmpty ? null : v.leute[bekannt[r.los('post', bekannt.length)]], kann = von?.kann;
    final gabe = kann == null || kann.preis == 0 || r.sachen.length >= Reise.meisteSachen && r.getan == null ? null : kann;
    return [
      if (von == null)
        Blatt(child: Text(v.keinePost, style: papierschrift(context, plus: 1)))
      else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Kopf(von, groesse: 72),
            const SizedBox(width: 12),
            Expanded(child: Gastwort(von.stimme, [von.karte], child: Blatt(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(von.karte, style: papierschrift(context, plus: 1)), const SizedBox(height: 4), Text(von.name, style: papierschrift(context).copyWith(fontWeight: FontWeight.w800))])))),
          ],
        ),
      const SizedBox(height: 14),
      if (r.getan == null)
        Bildzeile.icon(gabe == null ? Icons.savings_rounded : hilfebild(gabe), gabe == null ? l.pass_post_knoepfe : v.sachen[gabe]!, gabe == null ? '' : v.hilfen[gabe]!.regel, key: const ValueKey('pass-post'), onTap: () => _tu(0, () => gabe == null ? r.knoepfe += 4 : r.nimm(gabe), klang: gabe == null ? 'muenze' : 'schublade'))
      else
        Text(l.pass_post_danach, style: _text(context)),
    ];
  }
}
