import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show Abendfassung, Enden, PartyPhase, RundgangTeil;
import 'package:mordakte_core/runden.dart' show AbendErgebnis, EinflussErfahrung, Sitz;
import 'package:mordakte_netz/mordakte_netz.dart' show VerbindungsStatus;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../klang/regie.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../meta/progression.dart' show AbendUmstand;
import '../../party/bildschirme/detektiv_karte.dart' show zeigeDetektivKarte;
import '../../party/einfluss_sicht.dart' show AufloesungSicht;
import '../../party/ersthinweis.dart' show ErsthinweisBereich;
import '../../stil/stil.dart';
import '../../geraet/wach_bleiben.dart';
import '../abend_halter.dart';
import '../rollen_uebersicht.dart';
import 'ansicht.dart';
import 'gast_ansicht.dart';
import 'gast_dienst.dart';
import 'gast_lese_sitzung.dart';
import 'nacht_seite.dart';
import 'online_fehler.dart';
import 'online_halter.dart';
import 'online_teile.dart';
import 'zettel_ansicht.dart';

/// Der Abend auf dem Gerät eines Gastes (Route `/gast`). Alles, was hier steht,
/// kommt aus der Ansicht des Gastgebers für dieses Gerät: die Lobby mit der
/// Bereit-Taste, die eigene Rolle zum Lesen, Gespräche, Gruppenwahl, der
/// öffentliche Verlauf der Ermittlung mit dem Würfel, Anklage und Auflösung.
/// Am Ende rechnet das Gerät seine Kartenbelohnung selbst und zeigt die
/// vorhandene Belohnungsseite.
class GastSeite extends StatefulWidget {
  const GastSeite({super.key});

  @override
  State<GastSeite> createState() => _GastSeiteState();
}

class _GastSeiteState extends State<GastSeite> with WachBleiben {
  late final OnlineHalter _halter = context.read<OnlineHalter>();
  late final AbendHalter _abendHalter = context.read<AbendHalter>();
  late final GastDienst? _dienst = _halter.gast;

  /// Der Platz wird aufgegeben (Abend verlassen oder zu Ende), nicht nur getrennt.
  bool _aufgeben = false;

  /// Sitz dieses Geräts in der letzten Ansicht nach dem Start (`null` davor).
  Sitz? _sitz;
  bool _sitzBekannt = false;

  @override
  void initState() {
    super.initState();
    final d = _dienst;
    if (d == null) {
      // Ohne Verbindung (z. B. nach dem Neuladen) zurück in die Detektei.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.start);
      });
    } else {
      d.addListener(_sitzPruefen);
      _sitzPruefen();
      d.addListener(_musik);
      Musikregie.instanz.gastHoert.addListener(_musik);
      _musik();
    }
  }

  Augenblick? _vorher;

  /// Die Musik des Abends spielt das Gerät des Gastgebers. Wer nicht mit am
  /// Tisch sitzt, lässt sie hier laufen, nach dem, was der Raum allen zeigt.
  void _musik() {
    final d = _dienst;
    if (d == null || !mounted) return;
    final v = d.ansicht;
    final phase = PartyPhase.values.asNameMap()[jText(v['phase'])] ?? PartyPhase.einrichtung;
    final runde = jZahl(v['runde']);
    final teil = RundgangTeil.lesen(jMap(v['rundgang'])['teil']);
    final ende = phase.index >= PartyPhase.aufloesung.index ? jText(jMap(v['aufloesung'])['ende']) : '';
    final r = Musikregie.instanz;
    r.gast(this, AbendLage(akte: jText(v['akte']), phase: phase, runde: runde, teil: teil, ende: ende.isEmpty ? null : ende));
    final jetzt = Augenblick(phase: phase, runde: runde, teil: teil);
    if (r.gastHoert.value && _vorher != null) r.augenblick(_vorher, jetzt);
    _vorher = jetzt;
  }

  /// Vergibt der Gastgeber den Detektiv-Sitz neu (Nachschliff M3), wechselt
  /// mitten im Abend der Platz dieses Geräts: Eine Meldung sagt, was es jetzt
  /// tut. Der Start selbst (Lobby → Rolle) meldet nichts.
  void _sitzPruefen() {
    final d = _dienst;
    if (d == null || !mounted) return;
    final v = d.ansicht;
    if (jText(v['phase'], 'lobby') == 'lobby') {
      _sitzBekannt = false;
      return;
    }
    final ich = spielerAusAnsicht(v).where((s) => s.id == d.spielerId).firstOrNull;
    final sitz = ich?.sitz;
    if (_sitzBekannt && sitz != null && sitz != _sitz) {
      final l = L.of(context);
      final figur = d.daten?.kanon.figur(ich?.rolle ?? '')?['name'];
      final text = switch (sitz) {
        Sitz.detektiv => l.online_platz_neu_detektiv,
        Sitz.erzaehler => l.online_platz_neu_erzaehler,
        Sitz.rolle => l.online_platz_neu_rolle(figur is String ? figur : (ich?.rolle ?? '')),
        Sitz.assistenz => l.online_platz_neu_assistenz,
      };
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(key: const ValueKey('platz-neu'), content: Text(text)));
      });
    }
    _sitz = sitz;
    _sitzBekannt = true;
  }

  @override
  void dispose() {
    Musikregie.instanz.gastHoert.removeListener(_musik);
    Musikregie.instanz.verlassen(this);
    final d = _dienst;
    if (d != null) {
      d.removeListener(_sitzPruefen);
      d.removeListener(_musik);
      _halter.vergissGast(d);
      // Wer die Seite nur verlässt, behält seinen Platz und kann zurückkehren.
      unawaited(_aufgeben || d.geschlossen ? d.verlassen() : d.trennen());
      d.dispose();
    }
    super.dispose();
  }

  Future<void> _befehl(Map<String, Object?> nachricht) async {
    final d = _dienst;
    if (d == null) return;
    final vorher = d.ansicht;
    final fehler = await d.befehl(nachricht);
    if (fehler == null || await d.ueberholt(fehler, vorher)) return;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(befehlsFehlerText(L.of(context), fehler))));
    }
  }

  /// Das Ende ist gelesen: Ergebnis für die Belohnung merken und dorthin wechseln.
  /// Die Karten rechnet [belohnungFuer] später aus Salz, Pfad, Ende und
  /// Abstecher-Funden und der eigenen Rolle; die Belohnungsseite bucht sie genau einmal.
  void _belohnung() {
    final d = _dienst;
    final daten = d?.daten;
    if (d == null || daten == null) return;
    final v = d.ansicht;
    final a = jMap(v['aufloesung']);
    final endeId = jText(a['ende']);
    final regel = Enden(daten.kanon).regeln.where((r) => r.id == endeId).firstOrNull;
    if (regel == null) return;
    final privat = jMap(v['privat']);
    final rolle = jText(privat['rolle']);
    // Der Detektiv-Sitz bekommt die Karte seiner Klasse (M6.4): die des Sitzes, sonst die eigene.
    final klasse = privat['detektiv'] == true ? jText(privat['klasse'], context.read<MetaStore?>()?.loadout.cls ?? '') : '';
    final zusage = jText(v['wuerfelZusage']);
    // „Dein Moment“ (Finale §3.10): Sterne, Stern des Abends und Spürnase zählen für Gäste mit Figur.
    final ein = AufloesungSicht.ausJson(a['einfluss']);
    final ergebnis = AbendErgebnis(
      akte: jText(v['akte'], daten.fall),
      salz: jText(a['salz']),
      spielerId: d.spielerId,
      rolle: rolle.isNotEmpty ? rolle : (klasse.isNotEmpty ? 'klasse:$klasse' : null),
      pfad: jText(a['pfad']),
      anklageRichtig: regel.richtig,
      ende: regel.id,
      abstecherFunde: jTexte(a['abstecherFunde']).toSet(),
      einfluss: ein == null || rolle.isEmpty
          ? null
          : EinflussErfahrung(sterne: ein.sterne[rolle] ?? 0, sternDesAbends: ein.stern == rolle, spuernase: ein.spuernasen.contains(rolle)),
    );
    _aufgeben = true;
    _abendHalter.beende(AbendAbschluss(
      abendId: 'online-${d.raumCode}-${zusage.length > 16 ? zusage.substring(0, 16) : zusage}',
      ergebnis: ergebnis,
      punkte: jZahl(a['punkte']),
      endeName: regel.name,
      umstand: AbendUmstand(online: true, lang: Abendfassung.lesen(v['fassung']).istLang),
    ));
    context.go(Routes.abendBelohnung);
  }

  Future<void> _verlassen() async {
    final d = _dienst;
    if (d == null) return;
    final l = L.of(context);
    final ja = await onlineRueckfrage(
      context,
      titel: l.online_verlassen_titel,
      text: l.online_verlassen_text,
      ja: l.online_verlassen_ja,
      nein: l.online_verlassen_nein,
      gefaehrlich: true,
    );
    if (!ja || !mounted) return;
    _aufgeben = true;
    await d.verlassen();
    if (mounted) context.go(Routes.start);
  }

  void _zurDetektei() {
    _aufgeben = true;
    context.go(Routes.start);
  }

  @override
  Widget build(BuildContext context) {
    final d = _dienst;
    if (d == null) return Scaffold(backgroundColor: MFarben.von(context).grund);
    final stand = context.read<MetaStore?>();
    final seite = ListenableBuilder(
      listenable: d,
      builder: (context, _) => AkteThema(
        akte: jText(d.ansicht['akte']),
        child: Builder(
          builder: (context) {
            final kontext = GastKontext(
              context: context,
              dienst: d,
              befehl: _befehl,
              belohnung: d.daten == null || d.ansicht['aufloesung'] is! Map ? null : _belohnung,
            );
            final inhalt = baueGastSeite(kontext);
            final rand = MRahmen.doppelseite(context) ? inhalt.kinder.whereType<GastRand>().toList() : const <GastRand>[];
            final auftritt = inhalt.auftritt;
            final (bild, offen) = switch (kontext.phase) {
              'entscheidungen' || 'bonus' || 'resuemee' => (3, 0.5),
              'anklage' || 'gruppenwahl' => (4, 0.6),
              'finale' || 'aufloesung' || 'ende' => (1, 0.7),
              _ => (2, 0.7),
            };
            return MKulisse(
              bild: bild,
              offen: offen,
              child: Scaffold(
                backgroundColor: MFarben.von(context).grund,
                body: ZettelBereich(
                  hoerer: d,
                  lage: () => ZettelLage.gast(d),
                  child: NachtSeite(
                    figur: auftritt?.figur,
                    hoehe: auftritt?.hoehe ?? 0,
                    figurAmPc: auftritt?.amPc ?? false,
                    marke: inhalt.marke,
                    titel: inhalt.titel,
                    schriftzug: inhalt.schriftzug,
                    untertitel: inhalt.untertitel,
                    kopf: d.status == VerbindungsStatus.verbunden ? null : _StatusBand(dienst: d, onDetektei: _zurDetektei),
                    aktionen: inhalt.aktionen,
                    linkeSpalte: rand.isEmpty ? null : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rand),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final k in inhalt.kinder) if (!rand.contains(k)) k,
                        GastFuss(kontext: kontext, onVerlassen: _verlassen),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    // Wer zum ersten Mal mitspielt, findet an seinem Handy kurze Hinweiszettel.
    return MZurueck(
      onZurueck: () => d.geschlossen ? _zurDetektei() : unawaited(_verlassen()),
      child: stand == null ? seite : ErsthinweisBereich(stand: stand, child: seite),
    );
  }
}

/// Fuß der Gastseite, nebeneinander oder untereinander: auf dem Detektiv-Sitz
/// die Detektivkarte (Auftrag, Regeln, Klasse; in der Rollenphase steht sie
/// schon im Inhalt), „Wer macht was?“ (M3, in Akten ohne Erzähler-Sitz ohne
/// ihn) und der Ausgang.
class GastFuss extends StatelessWidget {
  const GastFuss({super.key, required this.kontext, required this.onVerlassen});

  final GastKontext kontext;
  final VoidCallback onVerlassen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final c = kontext;
    final karte = c.ermittelt && c.phase != 'lobby' && c.phase != 'rollen' ? GastLeseSitzung.fuer(c) : null;
    return Wrap(
      spacing: MMass.s8,
      children: [
        if (karte != null)
          MKnopf(
            key: const ValueKey('gast-detektivkarte'),
            text: l.detektiv_karte_oeffnen,
            art: MKnopfArt.leise,
            icon: Icons.badge_outlined,
            onPressed: () => zeigeDetektivKarte(context, karte),
          ),
        // In der Lobby steht er schon unter dem Tisch.
        if (c.phase != 'lobby' || c.daten == null) RollenUebersichtKnopf(hervorheben: c.ich?.sitz, mitErzaehler: c.mitErzaehlerSitz, detektivWort: c.detektivWort, einfluss: c.v['einfluss'] is Map),
        const _MusikKnopf(),
        MKnopf(text: l.online_verlassen, art: MKnopfArt.leise, icon: Icons.logout_rounded, onPressed: onVerlassen),
      ],
    );
  }
}

/// Musik auf diesem Gerät, für Gäste, die nicht mit am Tisch sitzen.
class _MusikKnopf extends StatelessWidget {
  const _MusikKnopf();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final hoert = Musikregie.instanz.gastHoert;
    return ValueListenableBuilder(
      valueListenable: hoert,
      builder: (context, an, _) => MKnopf(
        key: const ValueKey('gast-musik'),
        text: an ? l.online_musik_aus : l.online_musik_an,
        art: MKnopfArt.leise,
        icon: an ? Icons.music_off_rounded : Icons.music_note_rounded,
        onPressed: () {
          hoert.value = !an;
          if (!an) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.online_musik_hinweis)));
        },
      ),
    );
  }
}

/// Hinweis zum Zustand der Verbindung: Aufbau, eigene Verbindung
/// weg, Gastgeber getrennt, Abend beendet.
class _StatusBand extends StatelessWidget {
  const _StatusBand({required this.dienst, required this.onDetektei});

  final GastDienst dienst;
  final VoidCallback onDetektei;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final (icon, text, farbe) = switch (dienst.status) {
      VerbindungsStatus.verbinde => (Icons.sync_rounded, l.online_status_verbinde, MRoh.geist),
      VerbindungsStatus.verbunden => (Icons.wifi_rounded, '', MRoh.erfolg),
      VerbindungsStatus.getrennt => (Icons.wifi_off_rounded, l.online_status_getrennt, onlineWarnTinte),
      VerbindungsStatus.pausiert => (Icons.pause_circle_outline_rounded, l.online_status_pausiert, onlineWarnTinte),
      VerbindungsStatus.geschlossen => (Icons.info_outline_rounded, l.online_status_geschlossen, MRoh.stempelRot),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s4),
        child: OnlineHinweisKarte(
          key: const ValueKey('online-status'),
          icon: icon,
          text: text,
          farbe: farbe,
          aktion: dienst.status == VerbindungsStatus.geschlossen
              ? MKnopf(text: l.online_zur_detektei, art: MKnopfArt.zweit, onPressed: onDetektei)
              : null,
        ),
      ),
    );
  }
}
