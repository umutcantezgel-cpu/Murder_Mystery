import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Kopf;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart' show Tischruf;
import '../alibi/teile.dart' show Tischseite;
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import 'nacht.dart';
import 'nachtspiel.dart';
import 'teile.dart';
import 'vorrat.dart';

/// „Einbruch rückwärts“ mit einem Gerät für jeden (Route `/rueckwaerts/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class NachtrundeSeite extends StatefulWidget {
  const NachtrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Nachtvorrat? vorrat;

  @override
  State<NachtrundeSeite> createState() => _NachtrundeSeiteState();
}

class _NachtrundeSeiteState extends State<NachtrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.rueckwaerts;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'rueckwaerts', child: Nachtrunde(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.rueckwaertsTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class Nachtrunde extends StatefulWidget {
  const Nachtrunde({super.key, required this.runde, this.vorrat, this.saat});
  final Ermittlungsrunde runde;
  final Nachtvorrat? vorrat;

  /// Nur für Tests und Bilder.
  final int? saat;

  @override
  State<Nachtrunde> createState() => NachtrundeState();
}

class NachtrundeState extends State<Nachtrunde> with Inhaltholer<Nachtrunde>, AmTisch<Nachtrunde, Nachttisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.rueckwaerts;
  @override
  Nachttisch neuerTisch() => Nachttisch(_v!.gespraech);

  /// Gerufen wird hier im Zimmer, und das heißt überall etwas anderes.
  @override
  List<Tischruf> zurufe(L l) => const [];

  final _nacht = GlobalKey<NachtspielState>();
  Nachtvorrat? _v;
  late final _z = math.Random(widget.saat);
  Nachtwahl? _wahl;
  bool _stelltAuf = false;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      setzDich();
    } else {
      hole(() async {
        final v = await Nachtvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        setzDich();
      });
    }
  }

  @override
  Object? stelle() => (tisch.spiel, tisch.phase);

  @override
  void geaendert(Object? vorher) {
    final (int spiel, Nachtphase phase) = vorher! as (int, Nachtphase);
    if (spiel != tisch.spiel) {
      _stelltAuf = false;
      Klang.instanz.spiele('karte', laut: 0.7);
    }
    if (tisch.phase == Nachtphase.morgen && phase != Nachtphase.morgen && !tisch.andereFassung && tisch.platz(meineId) != null) {
      final t = tisch;
      // Ein Zug kann mitten im Bild ankommen, und das Buch weckt andere Seiten auf.
      scheduleMicrotask(() {
        if (!mounted) return;
        meta.rueckwaerts.merke(t);
        if (!Nachtvorrat.istUebung(t.plan.kennung)) insBuch(t.leute, geschafft: true);
      });
    }
    // Erst nach allen Zügen, sonst sähe die Bühne einen halben Tisch.
    scheduleMicrotask(() => _nacht.currentState?.neu());
  }

  @override
  void neuerSchritt() {}

  @override
  void wink(String von, List<Object?> was) {
    if (tisch.platz(von) case final p?) _nacht.currentState?.wink(p, was);
  }

  void _los(Nachtplan p) => ziehFrei(['los', p.kennung, p.saat, Nachtvorrat.fassung, p.stationen]);

  Nachtwahl get wahl => _wahl ??= switch (meta.rueckwaerts.naechste) { final n when n < Nachtvorrat.naechte => (art: Nachtart.nacht, nr: n, stufe: 1), _ => (art: Nachtart.tag, nr: 0, stufe: 1) };

  void _beginne() => _los(switch (wahl) {
    (art: Nachtart.nacht, :final nr, stufe: _) => _v!.nacht(nr, _z.nextInt(1 << 30)),
    (art: Nachtart.tag, nr: _, stufe: _) => _v!.tag(Nachtkalender.heute),
    (art: _, nr: _, :final stufe) => _v!.frei(_z.nextInt(1 << 30), stufe),
  });

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    final t = tisch, l = L.of(context);
    if (t.phase == Nachtphase.aufbau || _stelltAuf) return MZurueck(onZurueck: raus, child: _aufstellung(context));
    if (t.andereFassung) return MZurueck(onZurueck: raus, child: meldung(context, titel: l.ein_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded));
    final ich = t.platz(meineId);
    if (ich == null) return MZurueck(onZurueck: raus, child: meldung(context, titel: l.ein_titel, text: l.ein_laeuft, zeichen: Icons.night_shelter_rounded));
    final spiel = Nachtspiel(
      key: _nacht,
      vorrat: _v!,
      tisch: () => tisch,
      platz: ich,
      looks: [for (final m in t.leute) lookVon(m.$1)],
      zieh: (_, was) => ziehFrei(was),
      winke: (was) => runde.winke(was),
      onRaus: raus,
      ungeduldig: ungeduldig,
      kopf: tischkopf(context),
      gefunden: (nr) => meta.rueckwaerts.gefunden(nr),
      onFund: (nr) => meta.rueckwaerts.finde(nr),
      spricht: () => runde.gastgeber || Musikregie.instanz.gastHoert.value,
      schluss: pokalzeile,
      schlussknoepfe: _weiter,
    );
    if (!t.ruht) return MZurueck(onZurueck: raus, child: spiel);
    return MZurueck(
      onZurueck: raus,
      child: Stack(
        fit: StackFit.expand,
        children: [
          spiel,
          meldung(context, titel: l.ein_ruht, text: l.ein_ruht_text([for (final m in t.leute) if (!t.sitzt(m.$1)) m.$2].join(', ')), zeichen: Icons.event_seat_rounded),
        ],
      ),
    );
  }

  List<Widget> _weiter(BuildContext context) {
    final l = L.of(context), nr = Nachtvorrat.nrAus(tisch.plan.kennung);
    if (!fuehrt) return [MKnopf(key: const ValueKey('nacht-treffpunkt'), text: l.gemeinsam_runde, art: MKnopfArt.zweit, icon: Icons.groups_rounded, onPressed: raus)];
    return [
      MKnopf(key: const ValueKey('nacht-andere'), text: l.ein_wahl_nacht, art: MKnopfArt.zweit, icon: Icons.tune_rounded, onPressed: () => setState(() => _stelltAuf = true)),
      if (nr != null && nr + 1 < Nachtvorrat.naechte)
        MKnopf(key: const ValueKey('nacht-naechste'), text: l.ein_naechste(_v!.titel(nr + 1)), icon: Icons.nightlight_round, gross: true, onPressed: () => _los(_v!.nacht(nr + 1, _z.nextInt(1 << 30))))
      else
        MKnopf(key: const ValueKey('nacht-nochmal'), text: l.ein_neues_haus, icon: Icons.casino_rounded, gross: true, onPressed: () => _los(_v!.frei(_z.nextInt(1 << 30), wahl.stufe))),
    ];
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), n = tisch.sitze.length;
    return Tischseite(
      key: const ValueKey('nacht-aufstellung'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.ein_titel,
      text: fuehrt ? l.ein_unter : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('nacht-start'), text: l.ein_hin, icon: Icons.back_hand_rounded, gross: true, onPressed: n < 2 ? null : _beginne)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 104 : 70)],
          ),
          const SizedBox(height: MMass.s16),
          if (fuehrt) Nachtauswahl(vorrat: _v!, stand: meta.rueckwaerts, wahl: wahl, onWahl: (w) => setState(() => _wahl = w)) else Schritte([l.ein_1, l.ein_2, l.ein_3]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}
