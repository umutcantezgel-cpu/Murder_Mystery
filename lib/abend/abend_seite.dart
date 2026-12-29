import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart' show Sitz;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../game/ortslager.dart';
import '../game/ortsvorbau.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../meta/progression.dart' show AbendUmstand;
import '../party/bildschirme/detektiv_karte.dart';
import '../party/ersthinweis.dart';
import '../party/ort_des_abends.dart';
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

class _AbendSeiteState extends State<AbendSeite> {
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
    Ortslager.oeffne();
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
    Ortslager.schliesse();
  }

  /// Das Ende ist gelesen: Ergebnis für die Belohnung merken und dorthin wechseln.
  /// Die Rolle des Geräts ist die Detektivklasse (`klasse:<name>`), aber nur auf
  /// dem Gerät, das den Detektiv führt (M6.4); online die Klasse des Sitzes. Ein
  /// Erzähler-Gastgeber bekommt keine Klassenkarte.
  void _zurBelohnung() {
    final s = _sitzung;
    if (s == null) return;
    final klasse = s.detektivKlasse ?? context.read<MetaStore>().loadout.cls;
    _halter.beende(
      AbendAbschluss(
        abendId: s.abendId,
        ergebnis: s.abendErgebnis(rolle: s.detektivAmGeraet ? 'klasse:$klasse' : null),
        punkte: s.spiel.punkte,
        endeName: s.ende.name,
        umstand: AbendUmstand(solo: s.solo, online: s is GastgeberSitzung, lang: s.lang),
      ),
    );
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
                        child: TickerMode(
                          enabled: !_pausiert,
                          child: Ortsvorbau(
                            anlass: s,
                            szene: () => OrtDesAbends.zu(s),
                            ansicht: OrtDesAbends.ansicht,
                            child: PartyAblauf(sitzung: s, onEnde: _zurBelohnung),
                          ),
                        ),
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

/// Rand eines Knopfs der Leiste um den Text: Polster und Symbol.
const _knopfRand = 12.0 * 2 + 21 + MMass.s8;

TextStyle get _leistenSchrift => MRohSchrift.knopf.copyWith(fontSize: 16, letterSpacing: 0.6);

/// Breite von [text] in der Schrift leiser Knöpfe, in einer Zeile.
double _breite(BuildContext context, String text) {
  final tp = TextPainter(
    text: TextSpan(text: text.toUpperCase(), style: _leistenSchrift),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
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
/// und der Detektivkarte, in der Nachtfarbe der Akte: Die Szene darunter beginnt ohne Kante.
class _AbendLeiste extends StatelessWidget {
  const _AbendLeiste({required this.onPressed, required this.onDetektivKarte, required this.onUebersicht});

  final VoidCallback onPressed;

  /// Öffnet „Wer macht was“ (M3).
  final VoidCallback onUebersicht;

  /// Öffnet die Karte des Detektivs (Auftrag, Regeln, Klasse, Befragungen).
  final VoidCallback onDetektivKarte;

  @override
  Widget build(BuildContext context) {
    // Die Eingabetaste führt durch den Abend und springt nie von selbst hier herauf.
    return MNebensache(
      child: ColoredBox(
        color: MFarben.von(context).grund,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: MMass.s4),
            child: LayoutBuilder(
              builder: (context, box) {
                final l = L.of(context);
                final karte = _LeistenKnopf(text: l.detektiv_karte_oeffnen, icon: Icons.badge_rounded, onPressed: onDetektivKarte);
                if (MRahmen.doppelseite(context)) {
                  // Am breiten Bildschirm ist Platz für Worte: „Wer macht was?“ statt nur des Zeichens.
                  return Row(
                    children: [
                      karte,
                      _LeistenKnopf(key: const ValueKey('wer-macht-was'), text: l.rollen_uebersicht_oeffnen, icon: Icons.groups_rounded, onPressed: onUebersicht),
                      const Spacer(),
                      _LeistenKnopf(key: const ValueKey('abend-pause'), text: l.abend_pause, icon: Icons.pause_rounded, onPressed: onPressed),
                    ],
                  );
                }
                final uebersicht = IconButton(
                  key: const ValueKey('wer-macht-was'),
                  tooltip: l.rollen_uebersicht_oeffnen,
                  onPressed: onUebersicht,
                  icon: const Icon(Icons.groups_rounded),
                  color: MRoh.papier,
                  constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
                );
                final pause = _LeistenKnopf(key: const ValueKey('abend-pause'), text: l.abend_pause, icon: Icons.pause_rounded, onPressed: onPressed);
                // Passen beide Texte ganz neben das Zeichen, steht alles in einer Zeile.
                final texte = [l.detektiv_karte_oeffnen, l.abend_pause];
                final ganz = texte.fold(0.0, (b, t) => b + _breite(context, t) + _knopfRand);
                if (ganz <= box.maxWidth - MMass.tippflaeche) return Row(children: [karte, const Spacer(), uebersicht, pause]);
                // Sonst steht die Pause nur als Zeichen da: Eine Zeile lässt dem Abend den Platz.
                final zeichen = IconButton(
                  key: const ValueKey('abend-pause'),
                  tooltip: l.abend_pause,
                  onPressed: onPressed,
                  icon: const Icon(Icons.pause_rounded),
                  color: MRoh.papier,
                  constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
                );
                final links = Align(alignment: Alignment.centerLeft, child: karte);
                if (_laengstesWort(context, l.detektiv_karte_oeffnen) + _knopfRand <= box.maxWidth - 2 * MMass.tippflaeche) {
                  return Row(
                    children: [
                      Expanded(child: links),
                      uebersicht,
                      zeichen,
                    ],
                  );
                }
                // Sehr schmal und mit großer Schrift bräche ihr langes Wort mitten durch:
                // Dann steht die Detektivkarte allein in der ersten Zeile.
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    links,
                    Row(children: [uebersicht, const Spacer(), zeichen]),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Knopf der Leiste: Zeichen und Wort ohne Fläche, beim Zeigen im Signalton.
class _LeistenKnopf extends StatelessWidget {
  const _LeistenKnopf({super.key, required this.text, required this.icon, required this.onPressed});

  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: MRoh.papier,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(MMass.tippflaeche, MMass.tippflaeche),
        shape: const RoundedRectangleBorder(),
        textStyle: _leistenSchrift,
      ).copyWith(foregroundColor: WidgetStateProperty.resolveWith((z) => z.contains(WidgetState.hovered) || z.contains(WidgetState.focused) ? f.akzentHell : MRoh.papier)),
      icon: Icon(icon, size: 21, color: f.akzent),
      label: Text(text),
    );
  }
}
