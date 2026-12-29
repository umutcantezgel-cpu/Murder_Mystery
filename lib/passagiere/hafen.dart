import 'package:flutter/material.dart' hide Route;

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'fahrkarte.dart';
import 'reise.dart';
import 'stand.dart';
import 'stimme.dart';
import 'tafel.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Wohin es geht und bei welcher Windstärke.
class Routenwahl extends StatelessWidget {
  const Routenwahl({super.key, required this.vorrat, required this.stand, required this.route, required this.wind, required this.onRoute, required this.onWind});
  final Passagiervorrat vorrat;
  final Passagierstand stand;
  final Route route;
  final int wind;
  final ValueChanged<Route> onRoute;
  final ValueChanged<int> onWind;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), v = vorrat, f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), hoechster = stand.hoechsterWind(route), text = s.text.copyWith(fontSize: breit ? 18.5 : 16.5, height: 1.28);
    Widget dreh(Key key, IconData icon, String wort, VoidCallback? tun) => IconButton(
      key: key,
      tooltip: wort,
      onPressed: tun,
      icon: Icon(icon, size: 28),
      style: IconButton.styleFrom(foregroundColor: f.papier, disabledForegroundColor: f.linieStark, backgroundColor: f.flaecheHoch, minimumSize: const Size.square(MMass.tippflaeche)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in Route.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Bildzeile.icon(
              stand.offen(r) ? const [Icons.houseboat_rounded, Icons.sailing_rounded, Icons.directions_boat_filled_rounded, Icons.public_rounded][r.index] : Icons.lock_rounded,
              v.routen[r]!.name,
              stand.offen(r) ? v.routen[r]!.regel : l.pass_route_zu(v.routen[Route.values[r.index - 1]]!.name),
              key: ValueKey('pass-route-${r.name}'),
              leise: !stand.offen(r),
              gewaehlt: r == route,
              onTap: stand.offen(r) ? () => onRoute(r) : null,
              hinten: stand.angekommen(r) ? Column(children: [const Icon(Icons.air_rounded, size: 22, color: Saal.gold), Text('${stand.wind(r)}', style: MRohSchrift.titel.copyWith(fontSize: 22, height: 1, color: f.akzentHell))]) : null,
            ),
          ),
        if (hoechster > 0) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 9, 10, 11),
            decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    dreh(const ValueKey('pass-wind-weniger'), Icons.remove_rounded, l.pass_wind_weniger, wind > 0 ? () => onWind(wind - 1) : null),
                    Expanded(
                      child: Column(
                        children: [
                          Text(l.pass_wind(wind), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: breit ? 27 : 22, height: 1.1)),
                          Text(wind == 0 ? l.pass_windstille : v.wind[wind - 1].name, textAlign: TextAlign.center, style: text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    dreh(const ValueKey('pass-wind-mehr'), Icons.add_rounded, l.pass_wind_mehr, wind < hoechster ? () => onWind(wind + 1) : null),
                  ],
                ),
                const SizedBox(height: 8),
                if (wind == 0) Text(l.pass_windstille_text, style: text) else for (var i = wind - 1; i >= 0; i--) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('${i + 1}  ${v.wind[i].regel}', style: text.copyWith(color: i == wind - 1 ? f.papier : f.papier.withValues(alpha: 0.68), fontWeight: i == wind - 1 ? FontWeight.w700 : null))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Alle Leute, die man schon einmal ohne Karte gefunden hat. Antippen zeigt ihre Geschichte.
class Kartei extends StatelessWidget {
  const Kartei({super.key, required this.vorrat, required this.gefunden, required this.onWahl});
  final Passagiervorrat vorrat;
  final Set<int> gefunden;
  final ValueChanged<Person> onWahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), g = breit ? 92.0 : 70.0;
    return Wrap(
      spacing: breit ? 14 : 9,
      runSpacing: 14,
      children: [
        for (final p in vorrat.leute)
          SizedBox(
            width: g + 6,
            child: gefunden.contains(p.nr)
                ? Semantics(
                    button: true,
                    label: '${p.name}. ${p.wer}',
                    excludeSemantics: true,
                    onTap: () => onWahl(p),
                    child: MTipp(
                      key: ValueKey('pass-person-${p.nr}'),
                      onTap: () => onWahl(p),
                      child: Column(children: [Kopf(p, groesse: g), const SizedBox(height: 4), FittedBox(fit: BoxFit.scaleDown, child: Text(p.vorname, style: MRohSchrift.titel.copyWith(fontSize: 18, height: 1.1, color: f.papier)))]),
                    ),
                  )
                : Semantics(
                    label: l.pass_kartei_leer,
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          Container(width: g, height: g, decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche, border: Border.all(color: f.linieStark)), child: Icon(Icons.question_mark_rounded, size: g * 0.42, color: f.linieStark)),
                          const SizedBox(height: 4),
                          Text('…', style: MRohSchrift.titel.copyWith(fontSize: 18, height: 1.1, color: f.linieStark)),
                        ],
                      ),
                    ),
                  ),
          ),
      ],
    );
  }
}

/// Eine Person aus der Kartei: Karte, Geständnis, Postkarte und was sie kann.
class Personenblatt extends StatelessWidget {
  const Personenblatt({super.key, required this.person, required this.vorrat});
  final Person person;
  final Passagiervorrat vorrat;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), p = person, kann = vorrat.hilfen[p.kann]!, klein = papierschrift(context, plus: -1).copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF2C7F8C));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Fahrkarte(person: p, beruf: p.wer, ohne: false, hafen: l.pass_schiff, stempel: l.pass_stempel_nach),
        const SizedBox(height: 16),
        Gastwort(p.stimme, [p.grund], leise: true, child: Blatt(rand: Saal.ohne, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(l.pass_kartei_grund, style: klein), Text(p.grund, style: papierschrift(context, plus: 1))]))),
        const SizedBox(height: 10),
        Gastwort(p.stimme, [p.karte], leise: true, child: Blatt(rand: Saal.mit, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(l.pass_kartei_karte, style: klein), Text(p.karte, style: papierschrift(context, plus: 1))]))),
        const SizedBox(height: 12),
        Bildzeile(bild: Kopf(p), titel: kann.name, text: kann.regel),
      ],
    );
  }
}
