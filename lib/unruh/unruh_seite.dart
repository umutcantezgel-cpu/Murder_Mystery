import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../abend/online/qr_bild.dart';
import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/augenzeuge_seite.dart' show Fahrplanzeile;
import '../geraet/wach_bleiben.dart';
import '../kabinett/verschicken.dart' show spielAdresse;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'briefe.dart';
import 'druck.dart';
import 'ergebnis.dart';
import 'haus.dart';
import 'hausplan.dart';
import 'hausspiel.dart';
import 'hausstimmen.dart';
import 'stand.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'vorrat.dart';
import 'werk.dart' show Seite;

/// „Das Haus Unruh“ (Route `/unruh`): vierundzwanzig verschlossene Schränke, und das Handbuch dazu liegt immer im anderen
/// Zimmer. Hier sucht man sich einen aus und spielt allein oder mit dem Handbuch auf einem zweiten Gerät; wer verbunden
/// spielt, trifft sich unter `/gemeinsam` (`runde.dart`).
class UnruhSeite extends StatefulWidget {
  const UnruhSeite({super.key, required this.zurueck, this.heute = false, this.vorrat, this.saat});
  final String zurueck;

  /// Gleich vor den Schrank des Tages.
  final bool heute;

  /// Nur für Tests und Bilder.
  final Unruhvorrat? vorrat;
  final int? saat;

  @override
  State<UnruhSeite> createState() => UnruhSeiteState();
}

enum _Wo { haus, briefe, schrank }

class UnruhSeiteState extends State<UnruhSeite> with Inhaltholer<UnruhSeite>, WachBleiben {
  static const _ich = 'ich';

  Unruhvorrat? _v;
  late _Wo _wo = widget.heute ? _Wo.schrank : _Wo.haus;
  late Bauplan? _plan = widget.heute ? Bauplan.des(Nachtkalender.schreibe(Nachtkalender.heute)) : null;

  /// Erst mit der Spielweise wird der Schrank gebaut.
  Haustisch? tisch;
  final uhr = Schrankuhr();

  Unruhstand get _stand => context.read<MetaStore>().unruh;

  @override
  void initState() {
    super.initState();
    Hausstimmen.instanz.bereite();
    uhr.beiNull = () {
      if (mounted && tisch?.phase == Hausphase.spielt) _zieh(['aus', tisch!.schritt]);
    };
    if (widget.vorrat case final v?) {
      _v = v;
    } else {
      hole(() async {
        final v = await Unruhvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
      });
    }
  }

  @override
  void dispose() {
    Hausstimmen.instanz.still();
    uhr.dispose();
    super.dispose();
  }

  void waehle(Bauplan plan) {
    Klang.instanz.spiele('schublade', laut: 0.7);
    setState(() {
      _plan = plan;
      tisch = null;
      _wo = _Wo.schrank;
    });
  }

  void spiele({required bool allein}) {
    Klang.instanz.spiele('tuer', laut: 0.8);
    tisch = Haustisch(allein: allein, ohneNetz: !allein)..wende((von: _ich, was: ['sitz', [_ich, '']]));
    _baue();
  }

  void _baue() {
    Hausstimmen.instanz.still();
    final plan = _plan!, saat = plan.saat ?? widget.saat ?? math.Random().nextInt(1 << 30);
    _zieh(['plan', tisch!.schritt, plan.kennung, saat, sprache.value, Haustisch.fassung, _ich]);
  }

  void _zieh(List<Object?> was) {
    final t = tisch!, vorher = t.phase;
    if (!t.wende((von: _ich, was: was))) return;
    if (t.phase != vorher) {
      if (t.phase == Hausphase.spielt) {
        Klang.instanz.spiele('glocke', laut: 0.7);
        uhr.starte(t.rest);
      } else if (t.phase == Hausphase.danach) {
        uhr.halt();
        _fertig(t);
      }
    } else if (t.phase == Hausphase.spielt) {
      uhr.tempo = t.schrank!.tempo;
    }
    setState(() {});
  }

  void _fertig(Haustisch t) {
    Klang.instanz.spiele(t.geschafft ? 'tresorauf' : 'riegel');
    if (!t.geschafft) return Klang.instanz.spiele('pech', laut: 0.6, nach: const Duration(milliseconds: 400));
    Klang.instanz.spiele('erfolg', laut: 0.8, nach: const Duration(milliseconds: 500));
    final plan = t.schrank!.plan;
    _stand.merke(plan.kennung, t.sterne);
    if (plan.nummer case final n?) {
      _stand.lies(n, t.allein ? Seite.values : const [Seite.schrank]);
      // Frisch aus dem Schrank lesen die beiden ihren Brief selbst vor.
      Hausstimmen.instanz.sag([(Hausstimmen.anselm, _v!.anselm(n)), if (t.allein) (Hausstimmen.wilhelmine, _v!.wilhelmine(n))], warte: const Duration(milliseconds: 2600));
    }
  }

  void _tu(int fach, Seite seite, List<int> was) => _zieh(['tu', tisch!.schritt, tisch!.taten(_ich), fach, seite.index, uhr.rest.value, was]);

  Future<void> _zurueck() async {
    if (_wo == _Wo.haus || widget.heute && _wo == _Wo.schrank && tisch == null) return context.go(widget.zurueck);
    if (tisch?.phase == Hausphase.spielt) {
      final l = L.of(context);
      final ja = await frageKarteikarte(context, titel: l.unruh_weg, text: l.unruh_weg_text, ja: l.unruh_weg_ja, nein: l.unruh_weg_nein, gefaehrlich: true);
      if (!ja || !mounted) return;
    }
    uhr.halt();
    Hausstimmen.instanz.still();
    setState(() {
      // Vor dem ersten Handgriff nur zurück zur Frage, mit wem man spielt.
      if (tisch?.phase != Hausphase.vorher) _wo = _Wo.haus;
      tisch = null;
    });
  }

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => unawaited(_zurueck()),
    child: AkteThema(akte: 'unruh', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    return switch (_wo) {
      _Wo.haus => _haus(context, v),
      _Wo.briefe => _briefe(context, v),
      _Wo.schrank => switch (tisch?.phase) {
        null || Hausphase.leer => _wahl(context, v),
        Hausphase.vorher => _vorher(context, v),
        Hausphase.spielt => Hausspiel(key: ValueKey('spiel-${tisch!.schritt}'), tisch: tisch!, vorrat: v, uhr: uhr, ich: _ich, onTu: _tu, onZu: () => unawaited(_zurueck())),
        Hausphase.danach => _danach(context, v),
      },
    };
  }

  Widget _haus(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().unruh, naechster = Bauplan.haus[stand.naechster], neu = stand.geschafft == 0;
    return Tischseite(
      key: const ValueKey('unruh-haus'),
      titel: l.unruh_titel,
      text: l.unruh_unter,
      onZu: () => unawaited(_zurueck()),
      knoepfe: [
        MKnopf(key: const ValueKey('unruh-weiter'), text: neu ? l.unruh_erster : l.unruh_weiter(naechster.nummer! + 1), icon: Icons.key_rounded, gross: true, onPressed: () => waehle(naechster)),
        MKnopf(key: const ValueKey('unruh-buch'), text: l.unruh_buch_auf, art: MKnopfArt.zweit, icon: Icons.menu_book_rounded, onPressed: () => context.go(Routes.unruhBuch)),
        if (stand.briefhaelften > 0) MKnopf(key: const ValueKey('unruh-briefe'), text: l.unruh_briefe, art: MKnopfArt.zweit, icon: Icons.mail_rounded, onPressed: () => setState(() => _wo = _Wo.briefe)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (neu) ...[
            for (final (i, t) in v.stimmen('auftrag').indexed) Padding(padding: const EdgeInsets.only(bottom: 10), child: Briefhaelfte(seite: Seite.values[i], text: t)),
            const SizedBox(height: 10),
          ],
          Hausplan(vorrat: v, stand: stand, onWahl: waehle),
        ],
      ),
    );
  }

  Widget _briefe(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().unruh;
    return Tischseite(
      key: const ValueKey('unruh-briefwand'),
      titel: l.unruh_briefe,
      text: l.unruh_briefe_text(stand.briefhaelften, Bauplan.haus.length * 2),
      onZu: () => unawaited(_zurueck()),
      knoepfe: [MKnopf(text: l.unruh_zum_haus, art: MKnopfArt.zweit, icon: Icons.house_rounded, onPressed: () => unawaited(_zurueck()))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (stand.sterne('h${Pflaumenfrage.abSchrank + 1}') > 0 && !stand.pflaume) ...[Pflaumenfrage(vorrat: v), const SizedBox(height: 20)],
          Briefwand(vorrat: v),
        ],
      ),
    );
  }

  /// Der Schrank ist ausgesucht, jetzt fehlt noch, mit wem.
  Widget _wahl(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), plan = _plan!;
    return Tischseite(
      key: const ValueKey('unruh-wahl'),
      titel: schranktitel(l, v, plan),
      text: l.unruh_wahl_text,
      onZu: () => unawaited(_zurueck()),
      knoepfe: [MKnopf(text: l.unruh_zum_haus, art: MKnopfArt.leise, icon: Icons.house_rounded, onPressed: () => unawaited(_zurueck()))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Fahrplanzeile(key: const ValueKey('weg-runde'), zeichen: Icons.groups_rounded, titel: l.unruh_weg_runde, text: l.unruh_weg_runde_text, onTap: () => context.go(Routes.unruhTreffen)),
          Fahrplanzeile(key: const ValueKey('weg-zweites'), zeichen: Icons.devices_rounded, titel: l.unruh_weg_zweites, text: l.unruh_weg_zweites_text, onTap: () => spiele(allein: false)),
          Fahrplanzeile(key: const ValueKey('weg-allein'), zeichen: Icons.directions_run_rounded, titel: l.unruh_weg_allein, text: l.unruh_weg_allein_text, onTap: () => spiele(allein: true)),
        ],
      ),
    );
  }

  Widget _vorher(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch!, schrank = t.schrank!, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), text = s.text.copyWith(fontSize: breit ? 21 : 18, height: 1.35);
    return Tischseite(
      key: const ValueKey('unruh-vorher'),
      titel: schranktitel(l, v, schrank.plan),
      text: schrankzeile(l, schrank.faecher.length, schrank.sekunden, schrank.plan.fehler),
      onZu: () => unawaited(_zurueck()),
      knoepfe: [MKnopf(key: const ValueKey('unruh-los'), text: l.unruh_los, icon: Icons.timer_rounded, gross: true, onPressed: () => _zieh(['bereit', t.schritt]))],
      child: t.allein
          ? Hausregeln(schritte: [l.unruh_allein_1, l.unruh_allein_2, l.unruh_allein_3])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.unruh_zweites_text, style: text),
                const SizedBox(height: 16),
                Center(
                  child: Column(
                    children: [
                      Text(l.unruh_auflage, style: s.ueberschrift.copyWith(fontSize: 22)),
                      Text('${schrank.buch.auflage}', key: const ValueKey('unruh-auflage'), style: MRohSchrift.titel.copyWith(fontSize: breit ? 92 : 72, height: 1.1, color: MFarben.von(context).akzent)),
                      const SizedBox(height: 10),
                      QrBild(daten: spielAdresse('${Routes.unruhBuch}?auflage=${schrank.buch.auflage}&papagei=${t.sprache}'), semantik: l.unruh_qr(schrank.buch.auflage), groesse: breit ? 230 : 190),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Druckknopf(auflage: schrank.buch.auflage, vorrat: v, papagei: t.sprache),
              ],
            ),
    );
  }

  Widget _danach(BuildContext context, Unruhvorrat v) {
    final l = L.of(context), t = tisch!, plan = t.schrank!.plan, nr = plan.nummer;
    return Tischseite(
      key: const ValueKey('unruh-danach'),
      marke: schranktitel(l, v, plan),
      titel: Hausergebnis.titel(l, t),
      text: Hausergebnis.text(t, v),
      onZu: () => unawaited(_zurueck()),
      knoepfe: [
        if (t.geschafft && nr != null && nr + 1 < Bauplan.haus.length)
          MKnopf(
            key: const ValueKey('unruh-naechster'),
            text: l.unruh_naechster,
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              _plan = Bauplan.haus[nr + 1];
              _baue();
            },
          ),
        if (plan.tag == null || !t.geschafft) MKnopf(key: const ValueKey('unruh-nochmal'), text: l.unruh_nochmal, art: t.geschafft && nr != null ? MKnopfArt.zweit : MKnopfArt.haupt, icon: Icons.replay_rounded, onPressed: _baue),
        MKnopf(key: const ValueKey('unruh-zumhaus'), text: l.unruh_zum_haus, art: MKnopfArt.zweit, icon: Icons.house_rounded, onPressed: () => unawaited(_zurueck())),
      ],
      child: Hausergebnis(key: ValueKey('ergebnis-${t.schritt}'), tisch: t, vorrat: v, seiten: t.allein ? Seite.values.toSet() : const {Seite.schrank}),
    );
  }
}

String schranktitel(L l, Unruhvorrat v, Bauplan p) => switch (p) {
  Bauplan(:final nummer?) => '${nummer + 1}. ${v.schrankname(nummer)}',
  Bauplan(:final frei?) => l.unruh_frisch(switch (frei) { 1 => l.unruh_stufe1, 2 => l.unruh_stufe2, 3 => l.unruh_stufe3, _ => l.unruh_stufe4 }),
  _ => l.unruh_tag,
};

String schrankzeile(L l, int faecher, int sekunden, int fehler) => l.unruh_zeile(faecher, Schrankuhr.zeige(sekunden), fehler);

/// Drei Sätze, wie es geht.
class Hausregeln extends StatelessWidget {
  const Hausregeln({super.key, required this.schritte});
  final List<String> schritte;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 23 : 18.5, height: 1.35);
    return Column(
      children: [
        for (final (i, t) in schritte.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 38, height: 38, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: f.akzent), child: Text('${i + 1}', style: MRohSchrift.titel.copyWith(fontSize: 22, height: 1, color: f.akzentAuf))),
                const SizedBox(width: 14),
                Expanded(child: Text(t, style: text)),
              ],
            ),
          ),
      ],
    );
  }
}
