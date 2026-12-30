import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/mordakte_netz.dart' show AbendFehler, GruppenPlatz, RaumCode;

import '../abend/online/nacht_seite.dart';
import '../abend/online/online_teile.dart' show CodeFeld, raumCodeSchoen;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../ermittlung/gemeinsam/ablage.dart';
import '../ermittlung/gemeinsam/partyspiel.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../geraet/fernseher.dart';
import '../geraet/wach_bleiben.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../netz/relay_einstellung.dart';
import '../stil/stil.dart';
import 'foyer.dart';
import 'leinwand.dart' show Vomsofa;

/// „Große Bühne“ (Route `/buehne`): Dieses Gerät wird zum Bildschirm für alle. Es zeigt, was jeder sehen darf, und spielt
/// nicht mit. Mit [raum] klopft es gleich bei einer Runde an, die schon läuft.
class BuehneSeite extends StatefulWidget {
  const BuehneSeite({super.key, this.raum});
  final String? raum;

  @override
  State<BuehneSeite> createState() => _BuehneSeiteState();
}

class _BuehneSeiteState extends State<BuehneSeite> with Inhaltholer<BuehneSeite>, WachBleiben {
  late final _code = TextEditingController(text: raumCodeSchoen(widget.raum ?? ''));
  RundenAblage? _ablage;
  bool _verbindet = false;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    hole(() async {
      final a = await RundenAblage.laden();
      if (!mounted) return;
      setState(() => _ablage = a);
      if (widget.raum != null && Ermittlungsrunde.laufend.value == null) unawaited(_dazu());
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verbinde(Future<Ermittlungsrunde> Function(RundenAblage a, String name) los) async {
    final l = L.of(context), a = _ablage, weg = GoRouter.of(context);
    if (gescheitert) return nochmalHolen();
    if (_verbindet || a == null) return;
    MFokus.loslassen();
    setState(() {
      _verbindet = true;
      _fehler = null;
    });
    // Der Knopf gibt auch den Ton frei: Ohne einen Tipp bliebe der Browser stumm.
    Klang.instanz.spiele('vorhang', laut: 0.7);
    try {
      final r = await los(a, l.saal_titel);
      if (!mounted) return await r.verlassen();
      // Was nur auf den Handys gespielt wird, wartet die Bühne im Foyer ab.
      r
        ..beiKapitel = ((k) => weg.go(Partyspiel.von(k.id)?.aufBuehne ?? false ? Routes.rundeIn(k.id) : Routes.grosseBuehne))
        ..beiAufschlag = ((id) {
          if (Partyspiel.von(id)?.aufBuehne ?? false) r.beginne(RundenKapitel.spiel(id));
        });
      if (r.gastgeber) r.gruppe.maxLeute = r.plaetze(RundenKapitel.gesucht);
    } on AbendFehler {
      if (mounted) setState(() => _fehler = l.online_fehler_relay);
    } finally {
      if (mounted) setState(() => _verbindet = false);
    }
  }

  Future<void> _baue() => _verbinde((a, name) => a.oeffnen(name, const LookDef(), buehne: true));

  Future<void> _dazu() async {
    final code = RaumCode.lesen(_code.text);
    if (code == null) return setState(() => _fehler = L.of(context).online_fehler_code);
    await _verbinde((a, name) => a.anklopfen(code, name, const LookDef(), buehne: true));
  }

  /// Zurück an der Fernbedienung ist schnell gedrückt: Sind schon Leute da, fragt die Bühne nach.
  Future<void> _abbauen(Ermittlungsrunde r) async {
    final l = L.of(context);
    if (r.anwesend.isNotEmpty && !await frageKarteikarte(context, titel: l.saal_abbauen, text: r.gastgeber ? l.saal_abbauen_alle : l.saal_abbauen_weiter, ja: l.saal_abbauen_ja, nein: l.saal_abbauen_nein, gefaehrlich: true)) return;
    await r.verlassen();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Ermittlungsrunde.laufend,
    builder: (context, runde, _) => AkteThema(
      akte: 'grosse_buehne',
      child: Builder(
        builder: (context) => switch (runde) {
          final r? when r.buehne => ListenableBuilder(
            listenable: r,
            builder: (context, _) => switch (r.gruppe.platzJetzt) {
              GruppenPlatz.drin => MZurueck(onZurueck: () => unawaited(_abbauen(r)), child: Foyer(key: ValueKey(r.gruppe.code), runde: r, onZu: () => unawaited(_abbauen(r)))),
              final p => MZurueck(onZurueck: () => unawaited(_abbauen(r)), child: AnDerTuer(platz: p, onZu: () => unawaited(_abbauen(r)))),
            },
          ),
          _ => Vomsofa(faktor: (MediaQuery.sizeOf(context).shortestSide / 720).clamp(1.0, 1.6), child: MKulisse(bild: 1, offen: 0.6, child: Builder(builder: (context) => Scaffold(backgroundColor: MFarben.von(context).grund, body: runde == null ? _eingang(context) : _spieltSchon(context))))),
        },
      ),
    ),
  );

  /// Am Fernseher beginnt das Spiel hier. Von da geht es zu allen anderen Spielen, für Fernbedienung oder Controller.
  Widget _zurueck(L l) => Fernseher.ist ? MKnopf(key: const ValueKey('buehne-ohne-handys'), text: l.saal_ohne_handys, icon: Icons.settings_remote_rounded, art: MKnopfArt.zweit, onPressed: () => context.go(Routes.detektei)) : MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: () => context.canPop() ? context.pop() : context.go(Routes.detektei));

  Widget _eingang(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), adresse = buehnenAdresse();
    // Auf einem Handy will kaum jemand die Bühne aufbauen: Es soll ja die Hand sein.
    final handy = MediaQuery.sizeOf(context).shortestSide < 600;
    MKnopf aufbauen(MKnopfArt art) => MKnopf(key: const ValueKey('buehne-aufbauen'), text: handy ? l.saal_doch_handy : l.saal_aufbauen, icon: Icons.tv_rounded, art: art, onPressed: _verbindet || _ablage == null ? null : _baue);
    return NachtSeite(
      figur: _figur(context),
      hoehe: 0.32,
      marke: l.saal_marke,
      titel: l.saal_titel,
      untertitel: l.saal_worum,
      aktionen: [_zurueck(l), if (handy) MKnopf(key: const ValueKey('buehne-mitspielen'), text: l.saal_am_handy, icon: Icons.smartphone_rounded, onPressed: () => context.go(Routes.gemeinsam)) else aufbauen(MKnopfArt.haupt)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_fehler ?? (gescheitert ? l.warte_fehler : null) case final e?)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s20),
              child: Semantics(liveRegion: true, child: RundenZettel(text: e, icon: Icons.error_outline_rounded)),
            ),
          if (_verbindet) Padding(padding: const EdgeInsets.only(bottom: MMass.s20), child: LinearProgressIndicator(color: f.akzent, backgroundColor: f.flaeche)),
          if (handy && adresse != null) ...[
            Text(l.saal_handy_text, style: s.text),
            const SizedBox(height: MMass.s12),
            RundenZettel(text: adresse, icon: Icons.tv_rounded),
            const SizedBox(height: MMass.s20),
          ],
          Schritte([Fernseher.ist ? l.saal_tv_1 : l.saal_1, l.saal_2, l.saal_3]),
          if (handy) ...[
            const SizedBox(height: MMass.s32),
            Text(l.saal_doch_handy_text, style: s.leise),
            const SizedBox(height: MMass.s12),
            Align(alignment: Alignment.centerLeft, child: aufbauen(MKnopfArt.zweit)),
          ],
          const SizedBox(height: MMass.s32),
          Text(l.saal_dazukommen, style: s.marke),
          const SizedBox(height: MMass.s4),
          Text(l.saal_dazukommen_text, style: s.leise),
          const SizedBox(height: MMass.s12),
          CodeFeld(feldKey: const ValueKey('buehne-code'), controller: _code, enabled: !_verbindet, semantik: l.online_code_feld, onVoll: () => unawaited(_dazu())),
          const SizedBox(height: MMass.s16),
          Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('buehne-dazu'), text: l.gemeinsam_beitreten, icon: Icons.login_rounded, art: MKnopfArt.zweit, onPressed: _verbindet ? null : _dazu)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// Neben dem Text rückt das Bild nach rechts: Sonst greift eine der Hände in das Feld für den Code.
  Widget _figur(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: MRahmen.doppelseite(context) ? const EdgeInsets.only(left: 36, right: 36) : EdgeInsets.zero,
      child: Image.asset('assets/plakate/grosse_buehne.webp', fit: BoxFit.contain, alignment: MRahmen.doppelseite(context) ? Alignment.bottomRight : Alignment.center, errorBuilder: (_, _, _) => const SizedBox.shrink()),
    ),
  );

  Widget _spieltSchon(BuildContext context) {
    final l = L.of(context), adresse = buehnenAdresse();
    return NachtSeite(
      figur: _figur(context),
      hoehe: 0.36,
      marke: l.saal_marke,
      titel: l.saal_titel,
      untertitel: l.saal_schon,
      aktionen: [_zurueck(l), MKnopf(key: const ValueKey('buehne-zur-runde'), text: l.saal_zur_runde, icon: Icons.groups_rounded, onPressed: () => context.go(Routes.gemeinsam))],
      child: adresse == null ? const SizedBox.shrink() : RundenZettel(text: l.saal_dazuholen(adresse), icon: Icons.tv_rounded),
    );
  }
}
