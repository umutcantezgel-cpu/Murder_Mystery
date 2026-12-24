import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show Sitz;
import 'package:mordakte_netz/mordakte_netz.dart' show AbendFehler;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../detektei/filmplakat.dart' show MAktentitel;
import '../../geraet/wach_bleiben.dart';
import '../../karten/widgets/deck_zeile.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../netz/relay_einstellung.dart';
import '../../party/kopieren.dart';
import '../../stil/stil.dart';
import '../abend_halter.dart';
import '../einrichtung/abschnitte.dart' show FesteLoesungHinweis;
import '../rollen_uebersicht.dart';
import 'ansicht.dart';
import 'einladung.dart';
import 'gast_lobby.dart' show Plakatleute;
import 'gastgeber_dienst.dart';
import 'gastgeber_sitzung.dart';
import 'lobby_besetzung.dart';
import 'nacht_seite.dart';
import 'online_fehler.dart';
import 'online_halter.dart';
import 'online_teile.dart';
import 'qr_bild.dart';

/// Die Lobby des Gastgebers (Route `/abend/lobby`): das Plakat des Abends, der Raumcode groß und
/// als QR-Code (ein Tipp zeigt ihn bildschirmfüllend), alle am Tisch als Figuren. Sie lässt die
/// Sitze (wer ermittelt, wer vorliest), die Zahl der Rollen, die Figuren und
/// den Tischvorrat festlegen (Langer Abend M3, [LobbyTisch]). Rollenzahl und
/// Zuteilung liegen im Raum, alle sehen sie. „Abend starten“ meldet den
/// Gastgeber bereit und startet den Abend; danach führt er auf seinem Sitz
/// weiter (`/abend`). Das Relais wird erst hier verbunden, nicht schon beim
/// Wählen der Spielweise.
class GastgeberLobbySeite extends StatefulWidget {
  const GastgeberLobbySeite({super.key});

  @override
  State<GastgeberLobbySeite> createState() => _GastgeberLobbySeiteState();
}

class _GastgeberLobbySeiteState extends State<GastgeberLobbySeite> with WachBleiben {
  late final OnlineHalter _halter = context.read<OnlineHalter>();
  late final AbendHalter _abendHalter = context.read<AbendHalter>();
  late final GastgeberDienst? _dienst = _halter.dienst;

  bool _verbindet = true;
  bool _verbindungsFehler = false;
  bool _startet = false;
  bool _uebergeben = false;

  /// Zuletzt an den Raum gesandte Rollenzahl (nachgezogen, wenn Gäste dazukommen).
  int? _gesandt;

  GastgeberDienst get _d => _dienst!;

  @override
  void initState() {
    super.initState();
    final d = _dienst;
    if (d == null) {
      // Ohne Raum (z. B. nach dem Neuladen) zurück in die Detektei.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.start);
      });
      return;
    }
    d.addListener(_geaendert);
    unawaited(_verbinde());
  }

  @override
  void dispose() {
    final d = _dienst;
    if (d != null) {
      d.removeListener(_geaendert);
      // Verlässt der Gastgeber die Lobby, ohne zu starten, ist der Raum zu; ein
      // wiederhergestellter, schon laufender Abend bleibt in der Ablage liegen.
      if (!_uebergeben) {
        _halter.vergissDienst(d);
        unawaited(d.schliessen(endgueltig: !d.gestartet));
      }
    }
    super.dispose();
  }

  /// Zahl der Gäste beim letzten Blick: Kommt einer dazu, klopft es.
  int _gaesteVorher = 0;

  void _geaendert() {
    if (!mounted) return;
    setState(() {});
    final gaeste = _dienst?.gaeste.length ?? 0;
    if (gaeste > _gaesteVorher && _inLobby) Klang.instanz.spiele('klopfen');
    _gaesteVorher = gaeste;
    _rollenNachziehen();
    _vorbelegen();
  }

  /// Steht der Raum in der Lobby und lässt sich gestalten?
  bool get _inLobby {
    final d = _dienst;
    return d != null && d.offen && !d.gestartet && d.ansicht['phase'] == 'lobby';
  }

  /// Die Rollenzahl liegt im Raum (`besetzung`): beim Öffnen die Vorgabe (aus
  /// der Gästeliste, sonst sieben), und kommen mehr Gäste ohne Sitz als Rollen,
  /// die neue Mindestzahl.
  void _rollenNachziehen() {
    if (!_inLobby) return;
    final stand = _stand(_d);
    if (!stand.rollenNachziehen || _gesandt == stand.anzahl) return;
    _gesandt = stand.anzahl;
    unawaited(_befehl({'typ': 'besetzung', 'rollen': stand.anzahl}));
  }

  /// Die Gästeliste dieses Geräts für die Akte des Raums (M5).
  GaesteListe _liste(GastgeberDienst d) => gaestelisteFuer(context, d.akteId);

  LobbyStand _stand(GastgeberDienst d) =>
      LobbyStand.aus(d.ansicht, d.daten, d.verb.spielerId ?? gastgeberPlatz, vorgabe: _liste(d).personen);

  /// Geräte, die die Gästeliste schon vorbelegt hat: je Gerät einmal, damit eine
  /// Änderung von Hand danach gilt.
  final Set<String> _vorbelegt = {};

  /// Vorbelegung aus der Gästeliste (M5): Tritt ein Gast bei, dessen Name dort
  /// mit einer besetzten Figur steht, bekommt er sie; führt die Liste ihn als
  /// Detektiv und ist der Sitz frei, bekommt er den Detektiv-Sitz. Erst, wenn
  /// die Rollenzahl im Raum liegt (vorher lehnt der Raum die Zuteilung ab).
  void _vorbelegen() {
    if (!_inLobby) return;
    final stand = _stand(_d);
    final figurJeName = _liste(_d).figurJeName;
    if (stand.rollen == null || stand.rollenNachziehen || figurJeName.isEmpty) return;
    final nachrichten = [
      if (stand.detektivAus(figurJeName) case final d? when _vorbelegt.add(d.id)) {'typ': 'sitz', 'spieler': d.id, 'sitz': Sitz.detektiv.name},
      for (final e in stand.vorschlagAus(figurJeName).entries)
        if (_vorbelegt.add(e.key)) {'typ': 'zuteilen', 'spieler': e.key, 'rolle': e.value},
    ];
    if (nachrichten.isEmpty) return;
    unawaited(() async {
      for (final n in nachrichten) {
        await _befehl(n);
      }
    }());
  }

  /// Lobby-Nachricht an den Raum; eine Ablehnung steht kurz als Meldung da.
  Future<void> _befehl(Map<String, Object?> nachricht) async {
    final l = L.of(context);
    try {
      await _d.verb.befehl(nachricht);
    } on AbendFehler catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(befehlsFehlerText(l, e.key))));
    }
  }

  /// Gäste aus der Gästeliste (M5), deren Name dort mit einer Figur steht, bekommen sie.
  Future<void> _ausGaesteliste(Map<String, String> vorschlag) async {
    for (final e in vorschlag.entries) {
      await _befehl({'typ': 'zuteilen', 'spieler': e.key, 'rolle': e.value});
    }
  }

  Future<void> _verbinde() async {
    final d = _d;
    if (mounted) {
      setState(() {
        _verbindet = true;
        _verbindungsFehler = false;
      });
    }
    try {
      await d.oeffnen();
    } catch (e) {
      debugPrint('ONLINE lobby fehler $e');
      if (mounted) {
        setState(() {
          _verbindet = false;
          _verbindungsFehler = true;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _verbindet = false);
    // Ein wiederhergestellter Abend läuft schon: gleich weiter zum Abend.
    if (d.gestartet) {
      _zumAbend();
    } else {
      _rollenNachziehen();
    }
  }

  void _zumAbend() {
    if (_uebergeben || !mounted) return;
    _uebergeben = true;
    _abendHalter.uebernehmen(GastgeberSitzung(_d));
    context.go(Routes.abend);
  }

  bool get _alleBereit => _d.gaeste.every((g) => g.bereit && g.online);

  Future<void> _starten() async {
    if (_startet) return;
    final l = L.of(context);
    final deck = context.read<MetaStore>().deck;
    setState(() => _startet = true);
    try {
      await _d.abendStarten(rollen: _stand(_d).anzahl, vorrat: deck);
    } on AbendFehler catch (e) {
      if (mounted) {
        setState(() => _startet = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(befehlsFehlerText(l, e.key))));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _startet = false);
    _zumAbend();
  }

  Future<void> _abbrechen() async {
    final l = L.of(context);
    final ja = await onlineRueckfrage(
      context,
      titel: l.online_schliessen_titel,
      text: l.online_schliessen_text,
      ja: l.online_schliessen_ja,
      nein: l.online_schliessen_nein,
      gefaehrlich: true,
    );
    if (!ja || !mounted) return;
    await _d.schliessen(endgueltig: !_d.gestartet);
    _halter.vergissDienst(_d);
    if (mounted) context.go(Routes.start);
  }

  @override
  Widget build(BuildContext context) => MZurueck(onZurueck: () => unawaited(_abbrechen()), child: _seite(context));

  Widget _seite(BuildContext context) {
    final l = L.of(context);
    final d = _dienst;
    final f = MFarben.von(context);
    if (d == null) return Scaffold(backgroundColor: f.grund);
    return AkteThema(
      akte: d.akteId,
      child: MKulisse(
        akte: d.akteId,
        bild: 2,
        offen: 0.7,
        child: Builder(
          builder: (context) {
            final breit = MRahmen.doppelseite(context);
            final titel = d.daten.kanon.fall['titel'];
            return Scaffold(
              backgroundColor: MFarben.von(context).grund,
              body: NachtSeite(
                marke: l.online_lobby_marke,
                titel: l.online_lobby_titel,
                schriftzug: titel is String ? MAktentitel(akte: d.akteId, titel: titel, groesse: breit ? 66 : 50, fugen: false) : null,
                figur: Plakatleute(akte: d.akteId),
                figurAmPc: false,
                hoehe: 0.3,
                aktionen: [
                  MKnopf(text: l.common_cancel, art: MKnopfArt.zweit, onPressed: _abbrechen),
                  MKnopf(
                    text: l.online_abend_starten,
                    icon: Icons.play_arrow_rounded,
                    onPressed: d.offen && d.verbunden && !_startet && _alleBereit && _stand(d).sitzeKlar && !_stand(d).rollenNachziehen ? _starten : null,
                  ),
                ],
                // Am PC und Fernseher bleibt der QR-Code links stehen, während sich rechts der Tisch füllt.
                linkeSpalte: breit && _raumOffen(d) ? OnlineQrKarte(code: d.raumCode, link: beitrittsLink(d.raumCode), groesse: 250, mitText: true) : null,
                child: _inhalt(context, d),
              ),
            );
          },
        ),
      ),
    );
  }

  bool _raumOffen(GastgeberDienst d) => !_verbindungsFehler && !_verbindet && d.offen;

  Widget _inhalt(BuildContext context, GastgeberDienst d) {
    final l = L.of(context);
    if (_verbindungsFehler) {
      return OnlineHinweisKarte(
        icon: Icons.cloud_off_rounded,
        text: l.online_lobby_fehler,
        aktion: MKnopf(text: l.abend_nochmal, art: MKnopfArt.zweit, onPressed: _verbinde),
      );
    }
    if (_verbindet || !d.offen) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: MMass.s24),
        child: OnlineWarteNotiz(text: l.online_lobby_verbinde),
      );
    }
    final code = d.raumCode;
    final link = beitrittsLink(code);
    final stand = _stand(d);
    final liste = _liste(d);
    final vorschlag = stand.vorschlagAus(liste.figurJeName);
    // Figuren der Gästeliste, die bei dieser Rollenzahl nicht dabei sind (M5).
    final weg = stand.wegfallendAus(liste);
    final ich = stand.ich;
    final sitzeFehlen = stand.sitzHinweis(l);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!d.verbunden) ...[
          const _GetrenntHinweis(),
          const SizedBox(height: MMass.s16),
        ],
        OnlineCodeTafel(code: code, link: link, mitQr: !MRahmen.doppelseite(context)),
        const SizedBox(height: MMass.s32),
        LobbyTisch(
          stand: stand,
          befehl: _befehl,
          fuss: d.gaeste.isEmpty
              ? OnlineWarteNotiz(text: l.online_tisch_leer)
              : sitzeFehlen != null
                  ? OnlineWarteNotiz(key: const ValueKey('lobby-sitze'), text: sitzeFehlen, uhr: false)
                  : _alleBereit
                      ? OnlineWarteNotiz(text: l.online_alle_bereit, uhr: false, stempel: l.online_bereit)
                      : OnlineWarteNotiz(text: l.online_warten_bereit),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: RollenUebersichtKnopf(
            hervorheben: ich?.sitz,
            mitErzaehler: d.daten.mitErzaehlerSitz,
            detektivWort: detektivBezeichnung(l, d.daten),
            mitEinstimmung: d.raum.einstimmung != null,
            einfluss: d.raum.einfluss != null,
          ),
        ),
        if (vorschlag.isNotEmpty) ...[
          const SizedBox(height: MMass.s8),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(
              key: const ValueKey('lobby-gaesteliste'),
              text: l.online_lobby_gaesteliste,
              art: MKnopfArt.zweit,
              icon: Icons.people_alt_outlined,
              onPressed: () => _ausGaesteliste(vorschlag),
            ),
          ),
        ],
        const SizedBox(height: MMass.s16),
        LobbyRollenTafel(stand: stand, onAendern: (n) => unawaited(_befehl({'typ': 'besetzung', 'rollen': n}))),
        if (weg.isNotEmpty) ...[
          const SizedBox(height: MMass.s12),
          OnlineHinweisKarte(
            key: const ValueKey('lobby-gaesteliste-weg'),
            icon: Icons.person_off_outlined,
            text: l.online_lobby_gaesteliste_weg(stand.anzahl, [for (final e in weg.entries) '${figurName(d.daten, e.key)} (${e.value})'].join(', ')),
            farbe: onlineWarnTinte,
          ),
        ],
        const SizedBox(height: MMass.s24),
        // Eine Akte mit fester Lösung kennt keinen Fall-Code; eine Druckfassung gibt es online nie.
        if (d.daten.kanon.festeLoesung) const FesteLoesungHinweis(online: true),
        // Die Klasse reist mit dem Detektiv-Sitz (M6.4): nur, wenn der Gastgeber ermittelt.
        if (ich?.sitz == Sitz.detektiv) ...[
          LobbyKlasse(
            ichId: ich!.id,
            klasseImRaum: jMap(d.ansicht['privat'])['klasse'] as String?,
            befehl: _befehl,
            karte: d.daten.hat('klassen'),
            katalog: d.katalog,
          ),
          const SizedBox(height: MMass.s16),
        ],
        DeckZeile(katalog: d.katalog, onAendern: () => context.push(Routes.sammlungDeck)),
      ],
    );
  }
}

/// Die Verbindung zum Relais ist weg: Gäste erfahren nichts, der Abend startet nicht.
class _GetrenntHinweis extends StatelessWidget {
  const _GetrenntHinweis();

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        container: true,
        child: OnlineHinweisKarte(
          key: const ValueKey('online-getrennt'),
          icon: Icons.wifi_off_rounded,
          text: L.of(context).online_lobby_getrennt,
          farbe: onlineWarnTinte,
        ),
      );
}

/// Der Raumcode als sechs große Kacheln, darunter der QR-Code und die Knöpfe zum Weitergeben.
class OnlineCodeTafel extends StatelessWidget {
  const OnlineCodeTafel({super.key, required this.code, required this.link, this.mitQr = true});

  final String code;

  /// Beitrittsadresse oder `null` (dann enthält der QR-Code nur den Code).
  final String? link;

  /// `false`, wenn die [OnlineQrKarte] schon woanders auf der Seite steht.
  final bool mitQr;

  void _kopieren(BuildContext context, String text) => unawaited(kopiereMitMeldung(context, text, L.of(context).online_kopiert));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final anzeige = raumCodeAnzeige(code);
    final adresse = link;
    final hinweis = Text(adresse == null ? l.online_qr_hinweis : l.online_qr_hinweis_web, style: MPapierSchrift.leise);
    final art = mitQr ? MKnopfArt.leise : MKnopfArt.zweit;
    final knoepfe = [
      MKnopf(text: l.online_code_kopieren, art: art, icon: Icons.copy_rounded, onPressed: () => _kopieren(context, anzeige)),
      if (adresse != null) MKnopf(text: l.online_link_kopieren, art: art, icon: Icons.link_rounded, onPressed: () => _kopieren(context, adresse)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.online_code_titel, style: MPapierSchrift.marke),
        const SizedBox(height: MMass.s8),
        Semantics(
          key: const ValueKey('raumcode'),
          label: l.online_code_semantik(anzeige),
          child: CodeKacheln(zeichen: code.replaceAll('-', '').toUpperCase(), groesste: mitQr ? 84 : 104),
        ),
        const SizedBox(height: MMass.s16),
        if (!mitQr)
          Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: knoepfe)
        else
          LayoutBuilder(
            builder: (context, box) {
              final karte = OnlineQrKarte(code: code, link: adresse, groesse: 148);
              final daneben = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  hinweis,
                  if (adresse != null && einladungTeilbar) EinladungKnopf(link: adresse, code: anzeige),
                ],
              );
              // Mit großer Schrift bricht der Hinweis neben dem Bild zu oft um.
              if (box.maxWidth < 320 * MediaQuery.textScalerOf(context).scale(1)) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [karte, const SizedBox(height: MMass.s12), daneben]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [karte, const SizedBox(width: MMass.s16), Expanded(child: daneben)],
              );
            },
          ),
        if (mitQr) Wrap(children: knoepfe),
      ],
    );
  }
}

/// Der QR-Code auf weißem Grund. Ein Tipp zeigt ihn bildschirmfüllend, damit ihn alle am Tisch scannen können.
class OnlineQrKarte extends StatelessWidget {
  const OnlineQrKarte({super.key, required this.code, required this.link, this.groesse = 200, this.mitText = false});

  final String code;

  /// Beitrittsadresse oder `null` (dann enthält der QR-Code nur den Code).
  final String? link;
  final double groesse;

  /// Mit dem Satz, wie man beitritt, darunter.
  final bool mitText;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final adresse = link;
    final bild = MTipp(
      onTap: () => _gross(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: QrBild(daten: adresse ?? code, semantik: l.online_qr_semantik, groesse: groesse),
      ),
    );
    if (!mitText) return SizedBox(width: groesse, child: bild);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: groesse, child: bild),
        const SizedBox(height: MMass.s12),
        Text(adresse == null ? l.online_qr_hinweis : l.online_qr_hinweis_web, style: MPapierSchrift.leise),
      ],
    );
  }

  Future<void> _gross(BuildContext context) {
    final l = L.of(context);
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (c) => Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: l.online_qr_semantik,
        child: GestureDetector(
          key: const ValueKey('qr-gross'),
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(c).pop(),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final seite = math.min(box.maxWidth - 2 * MMass.s24, box.maxHeight * 0.72).clamp(120.0, 900.0);
                return Center(
                  child: SizedBox(
                    width: seite,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(borderRadius: BorderRadius.circular(6), child: QrBild(daten: link ?? code, semantik: l.online_qr_semantik, groesse: seite)),
                        const SizedBox(height: MMass.s24),
                        CodeKacheln(zeichen: code.replaceAll('-', '').toUpperCase(), groesste: 140),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
