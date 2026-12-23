import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../l10n/lookup.dart';
import '../../netz/relay_einstellung.dart';
import '../../party/bildschirme/detektiv_karte.dart';
import '../../party/erzaehlerakte_ansicht.dart';
import '../../party/party_seite.dart';
import '../../party/party_stil.dart' show PartyFussHinweis;
import '../../party/sitzung.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/einstellungen.dart';
import '../rollen_uebersicht.dart';
import 'ansicht.dart';
import 'erzaehler_ablauf.dart';
import 'gastgeber_sitzung.dart';
import 'gastgeber_wartet.dart';
import 'online_fehler.dart';
import 'online_halter.dart';
import 'online_teile.dart';
import 'zettel_ansicht.dart';

/// Der Abend des Gastgebers: dieselben Bildschirme wie beim Spiel an einem Gerät
/// ([PartyAblauf]); nur die Rollenphase und die Gruppenwahl zeigen den
/// Fortschritt der Gäste statt der Geräteübergabe. Über allem steht eine
/// schmale Leiste mit dem Raumcode und dem Menü (Gäste, Abend beenden).
class GastgeberAblauf extends StatefulWidget {
  const GastgeberAblauf({super.key, required this.sitzung, this.onEnde});

  final GastgeberSitzung sitzung;

  /// Weg vom Ende des Abends (Belohnung).
  final VoidCallback? onEnde;

  @override
  State<GastgeberAblauf> createState() => _GastgeberAblaufState();
}

class _GastgeberAblaufState extends State<GastgeberAblauf> {
  GastgeberSitzung get s => widget.sitzung;

  @override
  void initState() {
    super.initState();
    s.addListener(_pruefeFehler);
  }

  @override
  void dispose() {
    s.removeListener(_pruefeFehler);
    super.dispose();
  }

  /// Eine Ablehnung des Raums (z. B. „noch nicht alle bereit“) einmal anzeigen.
  void _pruefeFehler() {
    final key = s.letzterFehler;
    if (key == null) return;
    s.fehlerQuittieren();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(befehlsFehlerText(L.of(context), key))));
    });
  }

  /// Rollen und Gruppenwahl zeigen den Fortschritt der Gäste; sitzt der
  /// Gastgeber auf dem Erzähler-Sitz, ersetzt sein Pult die Bildschirme, auf
  /// denen sonst der Detektiv handelt (`erzaehler_ablauf.dart`).
  Widget? _ersatz(PartySitzung p) => switch (p.phase) {
        PartyPhase.rollen => GastgeberRollenWarten(sitzung: s),
        PartyPhase.gruppenwahl => GastgeberGruppenwahl(sitzung: s),
        _ => erzaehlerErsatz(s),
      };

  /// Ist der Abschnitt fertig, führt aber ein anderes Gerät weiter (ein
  /// Gast-Erzähler), sagt der Fuß jedes Bildschirms, wer: Sonst ruht „Weiter“
  /// ohne Grund. Ist der Erzähler getrennt, steht dort die Frist. Die Karte
  /// der Ermittlung sagt es selbst (`KartenBildschirm`).
  String? _fuehrtWeiter(L l) {
    if (s.leitet || !s.abschnittFertig) return null;
    final name = s.vorleserName.trim();
    final wer = name.isEmpty ? l.vorleser_erzaehler : name;
    return s.uebernahmeFrist ? l.vorleser_frist(wer) : l.vorleser_fuehrt(wer);
  }

  @override
  Widget build(BuildContext context) => AkteThema(
        akte: s.daten.fall,
        child: Builder(
          builder: (context) => ColoredBox(
            color: MFarben.von(context).grund,
            child: Column(
              children: [
                _Leiste(sitzung: s),
                // Fällt der Gast-Detektiv aus, steht hier, wer ermittelt hat, und wie es weitergeht.
                ListenableBuilder(listenable: s, builder: (context, _) => s.detektivWeg ? DetektivWegBand(sitzung: s) : const SizedBox.shrink()),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: ZettelBereich(
                      hoerer: s.dienst,
                      lage: () => ZettelLage.gastgeber(s),
                      mitKnopf: false,
                      child: ListenableBuilder(
                        listenable: s,
                        builder: (context, ablauf) => PartyFussHinweis(text: _fuehrtWeiter(L.of(context)), child: ablauf!),
                        child: PartyAblauf(sitzung: s, onEnde: widget.onEnde, ersatz: _ersatz),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Schmale Leiste über dem Abend: ein Lederband mit Messingkante, darauf
/// Raumcode und wie viele Gäste verbunden sind, rechts das Menü.
class _Leiste extends StatelessWidget {
  const _Leiste({required this.sitzung});

  final GastgeberSitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final t = MSchrift.von(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(MRoh.lederHell, f.grund2, 0.35)!, Color.lerp(MRoh.leder, f.grund, 0.5)!],
        ),
        border: Border(bottom: BorderSide(color: MRoh.messingMitte.withValues(alpha: 0.6), width: 1.2)),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: sitzung.dienst,
          builder: (context, _) {
            final gaeste = sitzung.dienst.gaeste;
            final da = gaeste.where((g) => g.online).length;
            // Ohne Relais ist der Stand der Gäste veraltet: nur die Trennung zeigen.
            final getrennt = !sitzung.dienst.geschlossen && !sitzung.dienst.verbunden;
            final zettel = ZettelLage.gastgeber(sitzung);
            return Padding(
              padding: const EdgeInsets.only(left: MMass.s16, right: MMass.s4),
              child: Row(
                children: [
                  Icon(getrennt ? Icons.wifi_off_rounded : Icons.groups_2_outlined, size: 20, color: getrennt ? f.warnung : MRoh.messingHell),
                  const SizedBox(width: MMass.s8),
                  Expanded(
                    child: Text(
                      '${l.online_leiste_raum(raumCodeAnzeige(sitzung.dienst.raumCode))} · ${getrennt ? l.online_leiste_getrennt : l.online_leiste_online(da, gaeste.length)}',
                      key: const ValueKey('online-leiste'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.maschine.copyWith(fontSize: 13, color: getrennt ? f.warnung : f.papier),
                    ),
                  ),
                  if (zettel.da)
                    ZettelKnopf(
                      lage: zettel,
                      onTap: () => unawaited(zeigeZettel(context, hoerer: sitzung.dienst, lage: () => ZettelLage.gastgeber(sitzung))),
                    ),
                  IconButton(
                    tooltip: l.online_menue,
                    onPressed: () => unawaited(zeigeGastgeberMenue(context, sitzung)),
                    icon: const Icon(Icons.more_vert_rounded),
                    color: MRoh.messingHell,
                    constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Das Menü des Gastgebers: Raum, Gäste, Ton und „Abend beenden“. Öffnet sich über die Leiste,
/// die Zurück-Taste, Escape und Start am Controller.
Future<void> zeigeGastgeberMenue(BuildContext context, GastgeberSitzung sitzung) async {
  final beenden = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (c) => _Menue(sitzung: sitzung),
  );
  if (beenden != true || !context.mounted) return;
  final online = context.read<OnlineHalter>();
  final dienst = sitzung.dienst;
  // Endgültig beenden: Die Gäste erfahren es, der abgelegte Stand wird gelöscht.
  // Die Abendseite räumt die Sitzung danach selbst ab.
  await dienst.schliessen();
  online.vergissDienst(dienst);
  if (context.mounted) context.go(Routes.start);
}

/// Raum, Gäste und „Abend beenden“ als Karteikarte.
class _Menue extends StatelessWidget {
  const _Menue({required this.sitzung});

  final GastgeberSitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MKarteikartenDialog(
      titel: l.online_menue,
      // Raum und Gäste rollen, die Knöpfe bleiben darunter stehen (auch mit großer Schrift).
      aktionen: [
        MKnopf(text: l.common_close, art: MKnopfArt.zweit, onPressed: () => Navigator.of(context).pop(false)),
        MKnopf(text: l.online_beenden, art: MKnopfArt.gefahr, icon: Icons.stop_circle_outlined, onPressed: () => _bestaetigen(context)),
      ],
      inhalt: ListenableBuilder(
        listenable: sitzung.dienst,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Nur auf dem Detektiv-Sitz: seine Detektivkarte (M6.4), im rollenden Teil.
            if (sitzung.istDetektiv) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: MKnopf(text: l.detektiv_karte_oeffnen, art: MKnopfArt.zweit, icon: Icons.badge_outlined, onPressed: () => zeigeDetektivKarte(context, sitzung)),
              ),
              const SizedBox(height: MMass.s16),
            ],
            // Nur auf dem Erzähler-Sitz und nur bis zum Finale: die Erzählerakte (A-063).
            if (sitzung.erzaehlerakteSichtbar) ...[
              Align(alignment: Alignment.centerLeft, child: ErzaehlerakteKnopf(sitzung: sitzung)),
              const SizedBox(height: MMass.s16),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: RollenUebersichtKnopf(
                hervorheben: sitzung.sitz,
                art: MKnopfArt.zweit,
                mitErzaehler: sitzung.daten.mitErzaehlerSitz,
                detektivWort: detektivBezeichnung(l, sitzung.daten),
                mitEinstimmung: sitzung.mitEinstimmung,
                einfluss: sitzung.einfluss,
              ),
            ),
            const SizedBox(height: MMass.s16),
            Text(l.online_code_titel.toUpperCase(), style: MPapierSchrift.marke),
            const SizedBox(height: MMass.s4),
            // Der Code bleibt eine Zeile; bei wenig Platz wird er kleiner statt umzubrechen.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(raumCodeAnzeige(sitzung.dienst.raumCode), style: MPapierSchrift.maschine.copyWith(fontSize: 30, height: 1.2, letterSpacing: 4)),
            ),
            const SizedBox(height: MMass.s16),
            Text(l.online_tisch_titel.toUpperCase(), style: MPapierSchrift.marke),
            const SizedBox(height: MMass.s8),
            for (final p in sitzung.dienst.spieler) PlatzZeile(spieler: p, detektivWort: detektivBezeichnung(l, sitzung.daten)),
            const SizedBox(height: MMass.s16),
            const TonEinstellungen(),
          ],
        ),
      ),
    );
  }

  Future<void> _bestaetigen(BuildContext context) async {
    final l = L.of(context);
    final ja = await onlineRueckfrage(
      context,
      titel: l.online_beenden_titel,
      text: l.online_beenden_text,
      ja: l.online_beenden_ja,
      nein: l.online_beenden_nein,
      gefaehrlich: true,
    );
    if (ja && context.mounted) Navigator.of(context).pop(true);
  }
}

/// Der Gast auf dem Detektiv-Sitz ist getrennt oder hat aufgegeben
/// ([GastgeberSitzung.detektivWeg]): ohne ihn steht die Ermittlung. Kommt er
/// nicht zurück, gibt der Gastgeber den Sitz weiter, an sich selbst oder an
/// einen verbundenen Gast ([zeigeDetektivWahl]).
class DetektivWegBand extends StatelessWidget {
  const DetektivWegBand({super.key, required this.sitzung});

  final GastgeberSitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final name = sitzung.dienst.nameVon(sitzung.detektivGeraet);
    return Padding(
      padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s8, MMass.s16, 0),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: OnlineHinweisKarte(
          key: const ValueKey('detektiv-weg'),
          icon: Icons.person_search_outlined,
          text: l.online_detektiv_weg(name),
          farbe: onlineWarnTinte,
          aktion: MKnopf(
            key: const ValueKey('detektiv-weitergeben'),
            text: l.online_detektiv_weitergeben,
            art: MKnopfArt.zweit,
            icon: Icons.swap_horiz_rounded,
            onPressed: () => zeigeDetektivWahl(context, sitzung),
          ),
        ),
      ),
    );
  }
}

/// Karteikarte „Wer ermittelt weiter?“: der Gastgeber selbst und jeder
/// verbundene Platz ohne Figur ([GastgeberSitzung.detektivKandidaten]); wer
/// eine Figur spielt, behält sie (A-062). Wer übernimmt, tauscht den Platz mit
/// dem getrennten Detektiv (`detektivNeu`); eine Meldung sagt, wer jetzt ermittelt.
Future<void> zeigeDetektivWahl(BuildContext context, GastgeberSitzung sitzung) async {
  final l = L.of(context);
  final weg = sitzung.dienst.nameVon(sitzung.detektivGeraet);
  final ziel = await showDialog<SpielerInfo>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (c) => MKarteikartenDialog(
      titel: l.online_detektiv_wer,
      inhalt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.online_detektiv_wer_hinweis(weg), style: MPapierSchrift.leise),
          const SizedBox(height: MMass.s8),
          Text(l.online_detektiv_wer_figuren, style: MPapierSchrift.leise),
          const SizedBox(height: MMass.s12),
          for (final p in sitzung.detektivKandidaten)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s8),
              child: MKnopf(
                key: ValueKey('detektiv-an-${p.id}'),
                text: p.istGastgeber ? l.online_detektiv_ich : p.name,
                art: MKnopfArt.zweit,
                breit: true,
                onPressed: () => Navigator.of(c).pop(p),
              ),
            ),
        ],
      ),
      aktionen: [MKnopf(text: l.common_close, art: MKnopfArt.zweit, onPressed: () => Navigator.of(c).pop())],
    ),
  );
  if (ziel == null || !context.mounted) return;
  sitzung.detektivNeu(ziel.id);
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(ziel.istGastgeber ? l.online_platz_neu_detektiv : l.online_detektiv_neu(ziel.name))),
  );
}
