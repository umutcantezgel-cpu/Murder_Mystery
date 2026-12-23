import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show Sitz;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../geraet/wach_bleiben.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../meta/progression.dart' show AbendUmstand;
import '../party/bildschirme/detektiv_karte.dart';
import '../party/ersthinweis.dart';
import '../party/party_seite.dart';
import '../party/sitzung.dart';
import '../stil/stil.dart';
import 'abend_halter.dart';
import 'abend_speicher.dart';
import 'einrichtung/abend_neu_seite.dart' show Spielweise;
import 'pause.dart';
import 'rollen_uebersicht.dart';
import 'online/erzaehler_begleiter.dart';
import 'online/gastgeber_ablauf.dart';
import 'online/gastgeber_sitzung.dart';
import 'online/online_halter.dart';

/// Der laufende Abend (Route `/abend`): zeigt je Abschnitt dieselben
/// Bildschirme wie der alte Einstieg `/party`, teilt sich mit ihm den
/// Phasenwechsel ([PartyAblauf]), beginnt aber hinter dem Assistenten bei den
/// Rollen. Am Ende führt die Abschlusstafel zur Belohnung (`/abend/belohnung`),
/// von dort geht es in die Detektei zurück. Solo und reihum führen „Pause“, die
/// Zurück-Taste und Start am Controller in jeder Phase zur Pausenkarte
/// ([zeigePause]): weiterspielen, später weiterspielen oder abbrechen. Dieselbe
/// Karte kommt beim Verlassen der Route ([abendVerlassen]). Solo und reihum liegt
/// der Abend nach jedem Schritt auf dem Gerät ([AbendAblage]); nach dem Neuladen
/// oder „Später weiterspielen“ setzt ihn die Detektei fort („Abend fortsetzen“).
class AbendSeite extends StatefulWidget {
  const AbendSeite({super.key});

  @override
  State<AbendSeite> createState() => _AbendSeiteState();
}

class _AbendSeiteState extends State<AbendSeite> with WachBleiben {
  late final AbendHalter _halter = context.read<AbendHalter>();
  late final PartySitzung? _sitzung = _halter.sitzung;

  /// Legt Solo- und Reihum-Abende nach jedem Schritt ab.
  AbendAblage? _ablage;

  /// Online-Verbindung des Geräts (fehlt in Umgebungen ohne Online-Spiel).
  OnlineHalter? _online;

  /// Reihum mit Erzähler am Tisch: Der Erzähler kann am eigenen Handy lesen
  /// (Erzähler-Begleiter, öffnet sich erst auf Wunsch am Pult).
  ErzaehlerBegleiter? _begleiter;

  /// Die Pausenkarte ist offen: Rückblenden und Diaschau halten an.
  bool _pausiert = false;

  @override
  void initState() {
    super.initState();
    _online = context.read<OnlineHalter?>();
    final s = _sitzung;
    if (s == null) {
      // Ohne Abend zurück in die Detektei; einen abgelegten setzt sie fort.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Routes.start);
      });
    } else if (s is! GastgeberSitzung) {
      _ablage = AbendAblage(s);
      if (_online != null && s.erzaehlerAmPult) s.begleitung = _begleiter = ErzaehlerBegleiter(s);
    }
  }

  @override
  void dispose() {
    final s = _sitzung;
    // Wer die Seite verlässt, hat den Abend abgebrochen, unterbrochen oder geht
    // zur Belohnung. Unterbrochen bleibt der Stand liegen, wie nach einem Neuladen;
    // auf dem Weg zur Belohnung bleibt er, bis sie gebucht ist.
    _ablage?.beenden(loeschen: _halter.abschluss == null && !_halter.behaeltStand);
    _begleiter?.dispose();
    if (s != null) {
      _halter.freigeben(s);
      // Online-Abend: Die Sitzung hat den Raum schon geschlossen (siehe GastgeberSitzung.dispose).
      if (s is GastgeberSitzung) _online?.vergissDienst(s.dienst);
    }
    super.dispose();
  }

  /// Das Ende ist gelesen: Ergebnis für die Belohnung merken und dorthin wechseln.
  /// Die Rolle des Geräts ist die Detektivklasse (`klasse:<name>`), aber nur auf
  /// dem Gerät, das den Detektiv führt (M6.4); online die Klasse des Sitzes. Ein
  /// Erzähler-Gastgeber bekommt keine Klassenkarte.
  void _zurBelohnung() {
    final s = _sitzung;
    if (s == null) return;
    final klasse = s.detektivKlasse ?? context.read<MetaStore>().loadout.cls;
    _halter.beende(AbendAbschluss(
      abendId: s.abendId,
      ergebnis: s.abendErgebnis(rolle: s.detektivAmGeraet ? 'klasse:$klasse' : null),
      punkte: s.spiel.punkte,
      endeName: s.ende.name,
      umstand: AbendUmstand(solo: s.solo, online: s is GastgeberSitzung, lang: s.lang),
    ));
    context.go(Routes.abendBelohnung);
  }

  /// Zurück-Taste, Escape und Start: am eigenen Gerät die Pause, als Gastgeber online das Menü des Raums.
  void _halt() {
    final s = _sitzung;
    if (s is GastgeberSitzung) {
      unawaited(zeigeGastgeberMenue(context, s));
    } else {
      unawaited(_pause());
    }
  }

  /// Die Pausenkarte. Leiste und Zurück-Taste zeigen sie selbst: „Weiterspielen“
  /// löst so gar keine Navigation aus (im Web sonst ein zusätzlicher
  /// Verlaufseintrag), und [abendVerlassen] fragt danach nicht ein zweites Mal.
  Future<void> _pause() async {
    final s = _sitzung;
    if (s == null || _pausiert) return;
    setState(() => _pausiert = true);
    final wahl = await zeigePause(context, s);
    if (!mounted) return;
    setState(() => _pausiert = false);
    if (wahl == PauseWahl.weiter) return;
    final behalten = wahl == PauseWahl.spaeter;
    // Gleich löschen: Die Detektei liest die Ablage, bevor diese Seite abgebaut ist.
    _ablage?.beenden(loeschen: !behalten);
    _halter.bestaetigeAbbruch(behalten: behalten);
    context.go(Routes.start);
  }

  @override
  Widget build(BuildContext context) {
    final s = _sitzung;
    // Der ganze Abend steht im Stil seiner Akte (Akzent, Hintergrundton), auch
    // Rahmen und Hinweise des Gerüsts; PartyAblauf und GastgeberAblauf färben
    // ihre Bildschirme zusätzlich selbst.
    return AkteThema(
      akte: s?.daten.fall ?? '',
      // Die Zurück-Taste (Android) macht Pause, statt die App zu verlassen.
      child: PopScope(
        canPop: s == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _halt();
        },
        child: Actions(
          actions: {MPauseIntent: CallbackAction<MPauseIntent>(onInvoke: (_) => _halt())},
          child: Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: ErsthinweisBereich(
              stand: context.read<MetaStore>(),
              child: switch (s) {
              null => const PartyMeldung(fehler: false),
              GastgeberSitzung() => GastgeberAblauf(sitzung: s, onEnde: _zurBelohnung),
              _ => Column(
                  children: [
                    _AbendLeiste(
                      onPressed: _pause,
                      onDetektivKarte: () => zeigeDetektivKarte(context, s),
                      onUebersicht: () => zeigeRollenUebersicht(
                        context,
                        weise: s.solo ? Spielweise.solo : Spielweise.reihum,
                        hervorheben: Sitz.detektiv,
                        // Altakten kennen keinen Erzähler und nennen den Ermittler mit eigenem Wort.
                        mitErzaehler: s.daten.mitErzaehlerSitz,
                        detektivWort: s.hatText('ui.allgemein.detektiv') ? s.text('ui.allgemein.detektiv') : null,
                        mitEinstimmung: s.mitEinstimmung,
                        einfluss: s.einfluss,
                      ),
                    ),
                    Expanded(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: TickerMode(enabled: !_pausiert, child: PartyAblauf(sitzung: s, onEnde: _zurBelohnung)),
                      ),
                    ),
                  ],
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Rand eines leisen Knopfs der Leiste um den Text: Polster und Symbol.
const _knopfRand = 22.0 * 2 + 20 + MMass.s8;

/// Breite von [text] in der Schrift leiser Knöpfe, in einer Zeile.
double _breite(BuildContext context, String text) {
  final stil = MRohSchrift.schreibmaschine.copyWith(fontSize: 15, letterSpacing: 0.6);
  final tp = TextPainter(text: TextSpan(text: text, style: stil), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout();
  final breite = tp.width;
  tp.dispose();
  return breite;
}

/// Breite des längsten Worts von [text] in der Schrift leiser Knöpfe.
double _laengstesWort(BuildContext context, String text) => text.split(RegExp(r'\s+')).map((w) => _breite(context, w)).reduce(math.max);

/// Zeigt beim Verlassen des laufenden Abends (Route `/abend`) die Pausenkarte, etwa
/// bei der Zurück-Taste des Browsers. Ohne Rückfrage bleiben der Weg zur Belohnung
/// (der Abschluss ist dann gemerkt), Online-Abende des Gastgebers (eigene Ausgänge)
/// und die Seite ohne Abend.
FutureOr<bool> abendVerlassen(BuildContext context, AbendHalter halter) async {
  final s = halter.sitzung;
  if (s == null || s is GastgeberSitzung || halter.abschluss != null || halter.abbruchBestaetigt) return true;
  final wahl = await zeigePause(context, s);
  if (wahl == PauseWahl.weiter) return false;
  final behalten = wahl == PauseWahl.spaeter;
  halter.bestaetigeAbbruch(behalten: behalten);
  // Abgebrochen: den abgelegten Abend sofort löschen (siehe _pause).
  if (!behalten) unawaited(AbendSpeicher.loeschen());
  return true;
}

/// Schmale Leiste über dem Abend (Solo und reihum) mit der „Pause“
/// und der Detektivkarte: die Lederkante des Schreibtischs mit einer Messinglinie.
class _AbendLeiste extends StatelessWidget {
  const _AbendLeiste({required this.onPressed, required this.onDetektivKarte, required this.onUebersicht});

  final VoidCallback onPressed;

  /// Öffnet „Wer macht was“ (M3).
  final VoidCallback onUebersicht;

  /// Öffnet die Karte des Detektivs (Auftrag, Regeln, Klasse, Befragungen).
  final VoidCallback onDetektivKarte;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(MRoh.leder, f.grund, 0.35)!, f.grund2],
        ),
        border: Border(bottom: BorderSide(color: MRoh.messingMitte.withValues(alpha: 0.35))),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MMass.s4),
          child: LayoutBuilder(builder: (context, box) {
            final l = L.of(context);
            final karte = MKnopf(text: l.detektiv_karte_oeffnen, art: MKnopfArt.leise, icon: Icons.badge_outlined, onPressed: onDetektivKarte);
            if (MRahmen.doppelseite(context)) {
              // Am breiten Bildschirm ist Platz für Worte: „Wer macht was?“ statt nur des Zeichens.
              return Row(
                children: [
                  karte,
                  MNebensache(
                    child: MKnopf(
                      key: const ValueKey('wer-macht-was'),
                      text: l.rollen_uebersicht_oeffnen,
                      art: MKnopfArt.leise,
                      icon: Icons.groups_outlined,
                      onPressed: onUebersicht,
                    ),
                  ),
                  const Spacer(),
                  MKnopf(text: l.abend_pause, art: MKnopfArt.leise, icon: Icons.pause_rounded, onPressed: onPressed),
                ],
              );
            }
            final uebersicht = MNebensache(
              child: IconButton(
                key: const ValueKey('wer-macht-was'),
                tooltip: l.rollen_uebersicht_oeffnen,
                onPressed: onUebersicht,
                icon: const Icon(Icons.groups_outlined),
                color: MRoh.messingHell,
                constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
              ),
            );
            final pause = MKnopf(text: l.abend_pause, art: MKnopfArt.leise, icon: Icons.pause_rounded, onPressed: onPressed);
            // Passen beide Texte ganz neben das Zeichen, steht alles in einer Zeile.
            final texte = [l.detektiv_karte_oeffnen, l.abend_pause];
            final ganz = texte.fold(0.0, (b, t) => b + _breite(context, t) + _knopfRand);
            if (ganz <= box.maxWidth - MMass.tippflaeche) return Row(children: [karte, const Spacer(), uebersicht, pause]);
            // Am schmalen Handy bleibt die Leiste einzeilig, damit der Abend den Platz bekommt: „Pause“ steht dann nur als Zeichen da.
            if (_breite(context, l.detektiv_karte_oeffnen) + _knopfRand <= box.maxWidth - 2 * MMass.tippflaeche) {
              return Row(
                children: [
                  karte,
                  const Spacer(),
                  uebersicht,
                  IconButton(
                    key: const ValueKey('abend-pause'),
                    tooltip: l.abend_pause,
                    onPressed: onPressed,
                    icon: const Icon(Icons.pause_rounded),
                    color: MRoh.messingHell,
                    constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
                  ),
                ],
              );
            }
            // Schmal und mit großer Schrift bräche ein langes Wort mitten durch:
            // Dann steht die Detektivkarte allein in der ersten Zeile.
            final halb = (box.maxWidth - MMass.tippflaeche) / 2;
            final passt = texte.every((t) => _laengstesWort(context, t) + _knopfRand <= halb);
            if (!passt) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: Alignment.centerLeft, child: karte),
                  Row(children: [uebersicht, Expanded(child: Align(alignment: Alignment.centerRight, child: pause))]),
                ],
              );
            }
            // Je Knopf höchstens die halbe Breite: Mit großer Schrift brechen die Texte um, statt überzulaufen.
            return Row(
              children: [
                Flexible(child: Align(alignment: Alignment.centerLeft, child: karte)),
                uebersicht,
                Flexible(child: Align(alignment: Alignment.centerRight, child: pause)),
              ],
            );
          }),
        ),
      ),
    );
  }
}
