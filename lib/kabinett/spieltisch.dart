import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../ermittlung/bausteine.dart' show Sprecher, sprecherAus;
import '../handgriffe/handgriff_szene.dart';
import '../handgriffe/raetsel_szene.dart';
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'raetselbuch.dart';
import 'runde.dart';
import 'schrank.dart';
import 'stand.dart';
import 'verschicken.dart';
import 'werkstatt.dart';

/// Eine Aufgabe, die auf dem Tisch liegt.
sealed class Karte {
  const Karte(this.art);
  final String art;
}

/// Aus der Werkstatt, auch die Aufgaben der Tagesrunde ([tag] und [stelle]).
class FrischeKarte extends Karte {
  FrischeKarte(this.aufgabe, {this.tag, this.stelle = 0}) : super(aufgabe.art);
  final Aufgabe aufgabe;
  final DateTime? tag;
  final int stelle;
}

/// Ein Rätsel aus einem Kapitel der Geschichte.
class Geschichtskarte extends Karte {
  const Geschichtskarte(this.kapitel, this.raetsel, super.art, this.titel);
  final String kapitel, raetsel, titel;
  String get kennung => '$kapitel.$raetsel';
}

/// Alles, was eine Aufgabe zum Spielen braucht.
typedef _Aufbau = ({Json szene, PartyDaten? daten, Sprecher? Function(String id) leute, Kapitelstimme? stimme});

/// Spielt eine Karte und zeigt danach den Stempel.
class Spieltisch extends StatefulWidget {
  const Spieltisch({super.key, required this.karte, required this.werkstatt, required this.buch, required this.onZu, this.onWeiter, required this.onNochmal});

  final Karte karte;
  final Werkstatt werkstatt;
  final Raetselbuch buch;
  final VoidCallback onZu, onNochmal;

  /// Die nächste Aufgabe; `null`, wenn keine mehr kommt.
  final VoidCallback? onWeiter;

  @override
  State<Spieltisch> createState() => _SpieltischState();
}

class _SpieltischState extends State<Spieltisch> {
  _Aufbau? _da;
  Object? _stand;
  final _uhr = Stopwatch();

  /// Nach dem Lösen: der Stempel, und ob dabei ein neuer Rang herauskam.
  ({int guete, int? rang})? _fertig;

  @override
  void initState() {
    super.initState();
    unawaited(_baue());
  }

  Future<void> _baue() async {
    final aussehen = detektivAussehen(context.read<MetaStore>());
    final _Aufbau da;
    switch (widget.karte) {
      case FrischeKarte(:final aufgabe):
        final w = widget.werkstatt;
        da = (
          szene: w.baue(aufgabe.art, aufgabe.saat, aufgabe.stufe),
          daten: null,
          leute: (id) => switch (w.leute[id]) { null => null, final p => (name: p.name, rolle: p.text, look: p.look) },
          stimme: null,
        );
      case Geschichtskarte(:final kapitel, :final raetsel):
        final (g, stimme) = await (widget.buch.kapitel.lade(kapitel, mitgenommen: const {}), Kapitelstimme.laden(kapitel)).wait;
        if (!mounted) return;
        final r = g.kapitel.raetselVon[raetsel]!;
        final neue = {for (final n in g.kapitel.neue) n.id: sprecherAus(n)};
        final Sprecher ich = (name: L.of(context).ermittlung_du, rolle: '', look: aussehen);
        da = (
          szene: raetselSzene(r.art.name, r.daten) ?? r.daten['szene']! as Json,
          daten: g.daten,
          leute: (id) {
            if (id == 'du') return ich;
            final s = g.daten.szenario.suspectById[g.daten.npcKennung[id] ?? id];
            return neue[id] ?? (s == null ? null : (name: s.name.resolve(), rolle: s.role.resolve(), look: s.look));
          },
          stimme: stimme,
        );
    }
    if (mounted) setState(() => _da = da);
    _uhr.start();
  }

  @override
  void dispose() {
    _da?.stimme?.stopp();
    super.dispose();
  }

  void _geloest(int guete) {
    _uhr.stop();
    final g = guete.clamp(1, 3), stand = context.read<MetaStore>().kabinett, karte = widget.karte;
    int rang() => stand.rang(karte.art, widget.buch.gestempelt(stand, karte.art));
    final davor = rang();
    switch (karte) {
      case Geschichtskarte(:final kennung):
        stand.merkeStempel(kennung, g);
      case FrischeKarte(:final aufgabe, :final tag, :final stelle):
        // Eine Tagesaufgabe zählt nur beim ersten Mal, eine geschickte zählt wie jede frische.
        final schonDa = tag != null && stand.tag(Nachtkalender.schreibe(tag))[stelle] > 0;
        if (!schonDa) stand.merkeFrisch(aufgabe.art, aufgabe.stufe, g);
        if (tag != null) stand.merkeTag(Nachtkalender.schreibe(tag), stelle, g, _uhr.elapsed.inSeconds);
    }
    final danach = rang();
    Klang.instanz.spiele('stempel', laut: 0.9);
    setState(() => _fertig = (guete: g, rang: danach > davor ? danach : null));
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), da = _da, karte = widget.karte;
    if (_fertig case final e?) {
      return _Abschluss(
        karte: karte,
        titel: da!.szene['titel'] as String? ?? '',
        guete: e.guete,
        rang: e.rang,
        zeit: _uhr.elapsed.inSeconds,
        werkstatt: widget.werkstatt,
        buch: widget.buch,
        onZu: widget.onZu,
        onWeiter: widget.onWeiter,
        onNochmal: widget.onNochmal,
      );
    }
    if (da == null) return Scaffold(backgroundColor: f.grund, body: const Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: f.grund,
      body: HandgriffSzene(
        key: const ValueKey('kabinett-spiel'),
        szene: da.szene,
        daten: da.daten,
        wer: switch (da.szene['person']) { final String p => da.leute(p), _ => null },
        leute: da.leute,
        stimme: da.stimme,
        stand: _stand,
        onStand: (s) => _stand = s,
        onZurueck: widget.onZu,
        onFertig: (e) => _geloest(e.guete),
      ),
    );
  }
}

/// Der Stempel und wie es weitergeht.
class _Abschluss extends StatelessWidget {
  const _Abschluss({required this.karte, required this.titel, required this.guete, required this.rang, required this.zeit, required this.werkstatt, required this.buch, required this.onZu, required this.onWeiter, required this.onNochmal});
  final Karte karte;
  final String titel;
  final int guete, zeit;
  final int? rang;
  final Werkstatt werkstatt;
  final Raetselbuch buch;
  final VoidCallback onZu, onNochmal;
  final VoidCallback? onWeiter;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    final stand = context.watch<MetaStore>().kabinett;
    final frisch = switch (karte) { final FrischeKarte k => k, _ => null }, tag = frisch?.tag;
    final t = tag == null ? null : Nachtkalender.schreibe(tag), runde = t == null ? null : stand.tag(t);
    final rundeFertig = t != null && stand.tagFertig(t);
    final text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.35);
    final serie = rundeFertig ? Tagesrunde.serie(stand.tagFertig) : 0;
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: SafeArea(
          child: Center(
            child: RollFlaeche(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: breit ? 760 : 620),
                  child: Column(
                    children: [
                      if (rundeFertig) Semantics(header: true, child: Text(l.kab_tag_ende, textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: breit ? 52 : 36, height: 1.05))),
                      if (t != null && !rundeFertig) Text(l.kab_tag_nr(runde!.where((g) => g > 0).length, runde.length), style: s.marke.copyWith(fontSize: breit ? 20 : 17)),
                      const SizedBox(height: MMass.s16),
                      if (runde != null)
                        LayoutBuilder(builder: (context, box) => Tablett(dinge: [for (final a in Tagesrunde.vom(tag!)) werkstatt.fach(a.art)], stempel: runde, breite: box.maxWidth))
                      else
                        _Stempelblatt(lade: breit ? 210 : 132, fach: werkstatt.fach(karte.art), stand: stand, buch: buch, titel: titel, guete: guete, zeit: zeit, daneben: breit),
                      const SizedBox(height: MMass.s24),
                      if (runde != null && !rundeFertig) Text('${stempelWort(l, guete)} · ${l.kab_zeit(uhrzeit(zeit))}', style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, color: stempelTon(guete))),
                      if (rundeFertig) ...[
                        Text(l.kab_zeit(uhrzeit(stand.sekunden(t))), style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 26, color: f.akzentHell)),
                        const SizedBox(height: 6),
                        Text(runde!.every((g) => g == 3) ? l.kab_tag_sauber : l.kab_tag_gut, textAlign: TextAlign.center, style: text),
                        if (serie > 1) Text(l.kab_tag_serie(serie), textAlign: TextAlign.center, style: text.copyWith(color: f.akzentHell)),
                      ],
                      if (rang case final r?) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.kab_rang_neu(rangWort(l, r)), textAlign: TextAlign.center, style: text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700))),
                      if (runde == null && guete < 3) Text(l.kab_stempel_besser, textAlign: TextAlign.center, style: text),
                      const SizedBox(height: MMass.s24),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: MMass.s8,
                        runSpacing: MMass.s8,
                        children: [
                          if (onWeiter != null && !rundeFertig) MKnopf(key: const ValueKey('kab-weiter'), text: l.kab_naechste, icon: Icons.arrow_forward_rounded, onPressed: onWeiter),
                          if (rundeFertig)
                            Builder(
                              builder: (knopf) => MKnopf(key: const ValueKey('kab-runde-teilen'), text: l.kab_tag_teilen, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschickeRunde(knopf, tag!, runde!, stand.sekunden(t)))),
                            ),
                          if (runde == null) MKnopf(key: const ValueKey('kab-nochmal'), text: l.kab_noch_einmal, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: onNochmal),
                          if (frisch != null && tag == null)
                            Builder(
                              builder: (knopf) => MKnopf(key: const ValueKey('kab-teilen'), text: l.kab_verschicken, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschickeAufgabe(knopf, frisch.aufgabe, titel))),
                            ),
                          MKnopf(key: const ValueKey('kab-zu'), text: tag == null ? l.kab_zur_lade : l.kab_zum_schrank, art: MKnopfArt.leise, onPressed: onZu),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Schublade mit ihrem neuen Stand und das gestempelte Blatt.
class _Stempelblatt extends StatelessWidget {
  const _Stempelblatt({required this.lade, required this.fach, required this.stand, required this.buch, required this.titel, required this.guete, required this.zeit, required this.daneben});
  final double lade;
  final Fach fach;
  final Kabinettstand stand;
  final Raetselbuch buch;
  final String titel;
  final int guete, zeit;
  final bool daneben;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = buch.gestempelt(stand, fach.art);
    final blatt = MBlatt(
      echt: true,
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
      neigung: -0.012,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(titel, textAlign: TextAlign.center, style: MDruckSchrift.titel.copyWith(fontSize: daneben ? 36 : 28, height: 1.1)),
            const SizedBox(height: 26),
            MStempel(text: stempelWort(l, guete), farbe: stempelTinte(guete), groesse: daneben ? 34 : 28, aufschlagen: true),
            const SizedBox(height: 22),
            Text(l.kab_zeit(uhrzeit(zeit)), style: MDruckSchrift.text),
          ],
        ),
      ),
    );
    final bild = Lade(name: fach.name, stand: l.kab_fach_stand(g, buch.von(fach.art).length), dinge: [(fach.was, hexFarbe(fach.farbe))], rang: stand.rang(fach.art, g), breite: lade);
    return daneben ? Row(children: [bild, const SizedBox(width: 32), Expanded(child: blatt)]) : Column(children: [bild, const SizedBox(height: 18), blatt]);
  }
}

String stempelWort(L l, int guete) => switch (guete) { 3 => l.kab_sauber, 2 => l.kab_gut, _ => l.kab_hilfe };

/// Stempelfarben auf Papier.
Color stempelTinte(int guete) => switch (guete) { 3 => const Color(0xFFA06A00), 2 => const Color(0xFF2F6B3C), _ => const Color(0xFF4A5A78) };
String rangWort(L l, int rang) => [l.kab_rang_0, l.kab_rang_1, l.kab_rang_2, l.kab_rang_3][rang];
