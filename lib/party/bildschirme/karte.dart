import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../../app/rechner.dart';
import '../../game/game_view.dart';
import '../../game/szenen_erweiterung.dart';
import '../../karten/widgets/karten_ansicht.dart';
import '../../karten/widgets/karten_hand.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/stil.dart';
import '../karte_session.dart';
import '../karten_figur.dart';
import '../ersthinweis.dart';
import '../gespraechsbuehne.dart';
import '../klasse_wirkung.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import '../szenen_tasten.dart';
import 'abstecher.dart';
import 'einfluss_teile.dart';
import 'gespraech_szene.dart';
import 'moment.dart' show EinflussDarstellung;
import 'notizbuch.dart';
import 'npc_karte.dart';
import 'zug_tafel.dart';

L get _de => oberflaeche;

/// Die Entscheidungen des Detektivs auf der Karte (F4-ORCH-01, Master 7.7):
/// Frage oben, die Ziele der laufenden Entscheidung leuchten auf der Karte.
/// Eine Handlung macht einen Vorschlag; erst „Das ist endgültig“ wählt.
///
/// Der Ort füllt die ganze Seite. Der Auftrag steht darüber wie ein Untertitel;
/// Rückfrage, Würfel, Funde und Abstecher sind Filmszenen über der Karte.
class KartenBildschirm extends StatefulWidget {
  const KartenBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<KartenBildschirm> createState() => _KartenBildschirmState();
}

class _KartenBildschirmState extends State<KartenBildschirm> {
  late final PartyKartenSession _session;
  late final TileGrid _raster;
  /// Der Kopf ist zunächst kompakt: Frage und eine Zeile Stand. Der Pfeil klappt
  /// den Hinweis zur Steuerung auf.
  bool _hinweisOffen = false;
  bool _gruendlich = false;

  /// Gemessene Höhen der Bedienfelder über der Karte; die Kamera legt den
  /// Ausschnitt in den freien Rest dazwischen.
  double _kopfHoehe = 170;
  double _leisteHoehe = 150;
  /// Fokus der Szene. Fenster über der Karte nehmen ihn und geben ihn zurück.
  final _szene = FocusNode(debugLabel: 'MordakteScene');

  /// Breite der Papiere am linken Rand auf dem PC, samt Rand.
  static const _dock = 440.0;

  /// Gemessene Höhe des Gesprächsprotokolls (Randgespräch), für die Kamera.

  /// Eingesetzte Gründlich-Karte der Entscheidung, die gerade bestätigt wird.
  String? _gruendlichKarte;

  /// Abstecher, dessen Bestätigung gerade offen ist.
  AbstecherOrt? _abstecher;

  PartySitzung get s => widget.sitzung;

  @override
  void initState() {
    super.initState();
    _session = PartyKartenSession(s, klasse: KlasseWirkung.diesesGeraets(context, s));
    _raster = TileGrid(s.daten.szenario.map);
    // Ein Abstecher lässt sich auch auf der Karte antippen.
    _session.onAbstecher = (id) {
      final ort = s.abstecherOffen.where((a) => a.id == id).firstOrNull;
      if (mounted && ort != null) setState(() => _abstecher = ort);
    };
    s.detektivSetzen.addListener(_setzeDetektiv);
    s.detektivAn.addListener(_detektivAn);
    _detektivAn();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ein Bildschirmleser ist kein Wunsch nach weniger Bewegung. Nur die
    // ausdrückliche Systemeinstellung kürzt den sichtbaren Lauf ab.
    _session.bewegungReduziert = MediaQuery.disableAnimationsOf(context);
    if (_session.bewegungReduziert) _session.aktionAbkuerzen();
  }

  /// Entwickler-Einstieg `at=x,y`: Detektiv an eine feste Stelle.
  void _detektivAn() {
    final p = s.detektivAn.value;
    if (p != null) _session.setzeDetektiv(p.$1, p.$2);
  }

  @override
  void dispose() {
    s.detektivSetzen.removeListener(_setzeDetektiv);
    s.detektivAn.removeListener(_detektivAn);
    _szene.dispose();
    _session.dispose();
    super.dispose();
  }

  /// Entwickler-Skript: Detektiv neben ein Ziel stellen.
  void _setzeDetektiv() {
    final z = s.detektivSetzen.value;
    if (z == null) return;
    final (x, y) = _nebenZiel(z);
    _session.setzeDetektiv(x, y, facing: 0.8);
  }

  (double, double) _nebenZiel(KartenZiel z) {
    double zx, zy;
    if (z.person != null) {
      final f = s.karte.figuren.firstWhere((f) => f.id == z.person);
      (zx, zy) = (f.x, f.y);
    } else {
      (zx, zy) = (z.x! + 0.5, z.y! + 0.5);
    }
    const nachbarn = [(1, 0), (0, 1), (-1, 0), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)];
    for (final (dx, dy) in nachbarn) {
      final tx = zx.floor() + dx, ty = zy.floor() + dy;
      if (_raster.walkable(tx, ty) && s.kanon.graph.raumAn(tx + 0.5, ty + 0.5)?.id == z.raum) return (tx + 0.5, ty + 0.5);
    }
    return (zx, zy);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final e = s.laufendeEntscheidung;
          final fund = s.letzterFund;
          final vorschlag = s.vorschlag;
          final zug = s.zug;
          final aktiveFrage = zug != null && !zug.istAuftakt && !zug.istAbstecher ? s.spiel.ermittlung.entscheidung(zug.id) : e;
          final f = MFarben.von(context);
          final rand = MediaQuery.paddingOf(context);
          final aktion = zug?.phase == RundenZugPhase.aktion;
          // Auf dem PC liegen Auftrag und Weg links; die Szene bekommt die ganze Höhe.
          final breit = MRahmen.doppelseite(context);
          // Eine Filmszene über der Karte: Der Ort steht dann in der oberen Hälfte, der Text darunter.
          final szene = vorschlag != null || fund != null || _abstecher != null || (zug != null && !aktion) || s.folgenOffen || (s.abschnittFertig && e == null);
          return _tasten(aktiveFrage, LayoutBuilder(builder: (context, box) => Stack(
            children: [
              Positioned.fill(child: GameView(
                session: _session,
                fokus: _szene,
                steuerung: !_session.eingabeGesperrt,
                kameraPassend: true,
                // Kopf oben, in der Aktion die Leiste unten; sonst Platz für Joystick und Knopf.
                // Im Randgespräch ruht der Auftrag: die Szene bekommt den Platz oben.
                sichtRand: szene
                    ? SzenenRand(oben: rand.top + (breit ? 90 : 48), unten: rand.bottom + box.maxHeight * 0.45)
                    : breit
                        ? SzenenRand(links: (s.gespraech != null ? box.maxWidth * 0.4 : _dock) + rand.left, oben: rand.top + 24, unten: rand.bottom + (s.gespraech != null ? box.maxHeight * 0.4 : 40))
                        : SzenenRand(
                            oben: rand.top + (s.gespraech != null ? 12 : _kopfHoehe),
                            // Im Randgespräch liegt der Text über der unteren Hälfte.
                            unten: rand.bottom + (s.gespraech != null ? box.maxHeight * 0.45 : aktion ? _leisteHoehe + 12 : 56),
                          ),
                umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
              )),
              // Der Auftrag steht wie ein Untertitel auf der Nacht der Akte: links am PC, sonst oben.
              if (s.gespraech == null && !szene) breit
                  ? Positioned(left: 0, top: 0, bottom: 0, width: _dock + rand.left + 220, child: const _Nacht(von: Alignment.centerLeft, bis: Alignment.centerRight))
                  : Positioned(left: 0, right: 0, top: 0, height: rand.top + _kopfHoehe + 56, child: const _Nacht(von: Alignment.topCenter, bis: Alignment.bottomCenter)),
              if (s.gespraech == null && !szene) Positioned(
                left: breit ? 20 : 0,
                right: breit ? null : 0,
                width: breit ? _dock : null,
                top: breit ? 8 : 0,
                child: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: MMass.breite),
                      // Auch bei 200-%-Schrift bleibt eine sichtbare Kartenbühne.
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: box.maxHeight * (breit ? 0.7 : (_hinweisDa ? 0.68 : 0.44))),
                        child: _Misst(
                          onSize: (g) {
                            if (mounted && (g.height - _kopfHoehe).abs() > 0.5) setState(() => _kopfHoehe = g.height);
                          },
                          child: SingleChildScrollView(child: Padding(
                            padding: EdgeInsets.fromLTRB(breit ? 12 : 20, breit ? 24 : 12, 12, 8),
                            // Ab 150 % wächst die Schrift hier nicht weiter, sonst rutschen Liste und Notizbuch aus dem Bild.
                            child: MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.5,
                              child: _kopf(fund != null ? s.spiel.ermittlung.entscheidung(fund.entscheidung) : aktiveFrage),
                            ),
                          )),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Randgespräch mit einem Zeugen: groß im Bild, dahinter der Ort.
              if (s.gespraech != null) Positioned.fill(child: MFokusFang(child: GespraechsSzene(sitzung: s))),
              if (vorschlag != null) _szeneDarueber('vorschlag', _bestaetigung(vorschlag), onZurueck: _verwerfen),
              if (_abstecher != null && zug == null && vorschlag == null && fund == null) _szeneDarueber('abstecher', AbstecherBestaetigung(
                key: ValueKey('abstecher-${_abstecher!.id}'),
                sitzung: s,
                ort: _abstecher!,
                onAbbruch: () => setState(() => _abstecher = null),
                onLos: (karte) {
                  final ort = _abstecher!;
                  setState(() => _abstecher = null);
                  s.starteAbstecher(ort.id, karte: karte);
                },
              ), onZurueck: () => setState(() => _abstecher = null)),
              if (aktion && !breit) Positioned(left: 0, right: 0, bottom: 0, height: rand.bottom + _leisteHoehe + 72, child: const _Nacht(von: Alignment.bottomCenter, bis: Alignment.topCenter)),
              if (aktion) Positioned(
                left: breit ? 32 : 20, right: breit ? null : 20, bottom: breit ? 28 : 16,
                width: breit ? _dock - 12 : null,
                child: SafeArea(top: false, child: _Misst(
                  onSize: (g) {
                    if (mounted && (g.height - _leisteHoehe).abs() > 0.5) setState(() => _leisteHoehe = g.height);
                  },
                  child: ValueListenableBuilder<double>(
                    valueListenable: _session.aktionsFortschritt,
                    builder: (context, fortschritt, _) => MFokusFang(child: _aktionsLeiste(fortschritt)),
                  ),
                )),
              ),
              if (zug?.phase == RundenZugPhase.wurf) _szeneDarueber('wurf', WuerfelTafel(key: ValueKey(zug!.aktion), sitzung: s), dunkel: 0.6),
              if (zug?.phase == RundenZugPhase.tischruf) _szeneDarueber('tischruf', TischrufTafel(sitzung: s), dunkel: 0.6),
              if (fund != null) _szeneDarueber('fund', FundKarte(sitzung: s, ziel: fund.ziel, funde: fund.funde, onGelesen: s.fundGelesen, wurf: zug?.wurf), dunkel: fund.ziel.person == null ? 0.12 : 0.45),
              if (zug?.istAbstecher == true && zug?.phase == RundenZugPhase.fund)
                _szeneDarueber('abstecher-fund', AbstecherFundKarte(sitzung: s, ort: s.abstecherLaufend!, text: zug!.nebenfund ?? '', onGelesen: s.fundGelesen, wurf: zug.wurf)),
              if (zug?.istAuftakt == true && zug?.phase == RundenZugPhase.fund) _szeneDarueber('auftakt-fund', ProbewurfSzene(sitzung: s, wurf: zug!.wurf!, onWeiter: s.fundGelesen), dunkel: 0.6),
              // Online führt vielleicht ein anderes Gerät weiter: Fertig ist die Runde trotzdem.
              if (s.abschnittFertig && e == null && fund == null && vorschlag == null && _abstecher == null) _szeneDarueber('fertig', _fertig()),
              // „Dein Moment“ (Finale §3.1): Zu Beginn der Ermittlung liest der Vorleser die Folgen.
              if (s.folgenOffen) _szeneDarueber('folgen', FolgenTafel(sitzung: s), dunkel: 0.5),
            ],
          )));
        },
      );

  /// Tasten über der Szene: L öffnet die Liste, N das Notizbuch, Escape gibt von
  /// den Knöpfen zurück an die Szene.
  Widget _tasten(Entscheidung? e, Widget kind) => SzenenTasten(
        szene: _szene,
        frei: e != null && s.zug == null && s.gespraech == null && s.vorschlag == null && s.letzterFund == null && _abstecher == null && s.phase == PartyPhase.entscheidungen,
        liste: e == null ? null : () => _liste(e),
        notizbuch: _notizbuch,
        child: kind,
      );

  /// Der Weg zum Ziel: das Ziel groß, was gerade geschieht, der Fortschritt als
  /// Signalstrich und „Kurz“.
  Widget _aktionsLeiste(double fortschritt) {
    final fehler = _session.aktionsFehler.value;
    final zug = s.zug!;
    final t = context.schrift;
    final breit = MRahmen.doppelseite(context);
    final beschreibung = fehler ? 'ui.zug.blockiert' : switch (_session.figurenPose) {
      SzenenPose.gehen => zug.ruf == Tischruf.umweg ? 'ui.zug.umweg' : 'ui.zug.weg',
      SzenenPose.befragen => 'ui.zug.befragen',
      _ => 'ui.zug.suchen',
    };
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MGanzwortText(
        zug.istAuftakt ? s.ui('ui.zug.auftakt') : zug.istAbstecher ? s.abstecherLaufend!.name : s.karte.ziele[zug.option]!.name,
        style: t.ueberschrift.copyWith(fontSize: breit ? 34 : 25),
      ),
      const SizedBox(height: MMass.s4),
      Text(s.ui(beschreibung), style: t.text.copyWith(color: context.farben.akzentHell)),
      const SizedBox(height: MMass.s12),
      // Eigene Ebene: Nur der Strich malt in jedem Bild neu.
      RepaintBoundary(child: _Wegstrich(fortschritt: fortschritt, gestoert: fehler)),
      const SizedBox(height: MMass.s12),
      MKnopf(text: s.ui('ui.zug.kurz'), art: MKnopfArt.zweit, onPressed: fehler ? null : _session.aktionAbkuerzen),
    ]);
  }

  /// Liegt unter dem Auftrag noch der Zettel für den ersten Abend? Dann darf der Kopf höher werden.
  bool get _hinweisDa => s.zug == null && (ErsthinweisBereich.von(context)?.hinweisOffen(Ersthinweis.karte.name) ?? false);

  /// Der Ermittlungsauftrag: die Frage groß über der Szene, darunter Uhrzeit, Nachtminuten und
  /// Marken, Liste und Notizbuch; der Hinweis auf Wunsch, die Hand darunter.
  Widget _kopf(Entscheidung? e) {
    if (e == null) return const SizedBox.shrink();
    final nr = (e.runde - 1) * 3 + e.nr;
    final entscheidung = s.zug == null;
    final breit = MRahmen.doppelseite(context);
    final t = context.schrift;
    // Auf dem Handy stehen Liste und Notizbuch als Symbole neben der Nummer: Die Szene behält den Platz.
    final symbole = [
      if (!breit && entscheidung) ...[
        _Kopfsymbol(text: s.ui('ui.karte.liste'), icon: Icons.list_rounded, onPressed: () => _liste(e)),
        _Kopfsymbol(text: s.ui('ui.karte.notizbuch'), icon: Icons.menu_book_rounded, onPressed: _notizbuch),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: MMass.s12,
                runSpacing: MMass.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const MSignalstrich(),
                  Text(s.ui('ui.karte.entscheidung', {'nr': '$nr'}), style: t.marke),
                ],
              ),
            ),
            ...symbole,
            if (entscheidung) IconButton(
              tooltip: _hinweisOffen ? oberflaeche.karte_hinweis_zu : oberflaeche.karte_hinweis_auf,
              onPressed: () => setState(() => _hinweisOffen = !_hinweisOffen),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              icon: Icon(_hinweisOffen ? Icons.expand_less : Icons.help_outline_rounded, size: 21, color: context.farben.papierLeise),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: MMass.s4, right: 8),
          child: MGanzwortText(e.frage, style: t.titel.copyWith(fontSize: breit ? 38 : 25, height: 1.06, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 12)])),
        ),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: MMass.s16,
          runSpacing: 2,
          children: [
            _Stand(icon: Icons.schedule_rounded, text: s.ui('ui.allgemein.uhrzeit', {'uhrzeit': s.rundenUhrzeit})),
            if (s.mitWuerfel) ...[
              _Stand(icon: Icons.hourglass_bottom_rounded, text: s.ui('ui.zug.nachtzeit', {'min': '${s.restMinuten}'})),
              _Stand(icon: Icons.toll_rounded, text: s.ui('ui.zug.marken', {'zahl': '${s.marken}'})),
            ],
          ],
        ),
        if (_hinweisOffen && entscheidung) ...[
          const SizedBox(height: MMass.s8),
          Text(Rechner.aktiv ? _de.rechner_karte_hinweis : s.ui('ui.karte.hinweis'), style: t.leise),
        ],
        if (breit && entscheidung) ...[
          const SizedBox(height: MMass.s16),
          Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              _Kopfknopf(text: s.ui('ui.karte.liste'), taste: 'L', pad: 'X', icon: Icons.list_rounded, onPressed: () => _liste(e)),
              _Kopfknopf(text: s.ui('ui.karte.notizbuch'), taste: 'N', pad: 'Y', icon: Icons.menu_book_rounded, onPressed: _notizbuch),
            ],
          ),
        ],
        if (entscheidung) ErstHinweis(Ersthinweis.karte, solo: s.solo, rand: const EdgeInsets.only(top: 14), onVerstanden: () => setState(() {})),
        if (s.hatKarten && entscheidung) ...[
          SizedBox(height: breit ? MMass.s16 : MMass.s4),
          Align(
            alignment: Alignment.centerLeft,
            child: KartenHand(
              vorrat: s.vorrat,
              aktiv: {for (final k in s.vorrat.karten) if (_sofortSpielbar(k)) k.id},
              kompakt: true,
              figurVon: s.kartenFigur,
              onTipp: _karteDialog,
            ),
          ),
        ],
      ],
    );
  }

  /// Sofortkarten (Zeit, Marke, Erinnerung), die jetzt gespielt werden dürfen.
  bool _sofortSpielbar(KartenDef k) {
    if (s.zug != null || s.vorschlag != null || s.letzterFund != null) return false;
    try {
      s.vorrat.pruefe(k.id, const {KartenArt.zeit, KartenArt.marke, KartenArt.erinnerung}, runde: s.runde);
      return true;
    } on KartenFehler {
      return false;
    }
  }

  /// Große Ansicht einer Handkarte mit „Spielen“. Eine Erinnerung öffnet danach
  /// das Notizbuch mit den bereits öffentlichen Sprechblasen.
  Future<void> _karteDialog(KartenDef k) => showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        builder: (c) {
          final spielbar = _sofortSpielbar(k);
          final sofort = k.art == KartenArt.zeit || k.art == KartenArt.marke || k.art == KartenArt.erinnerung;
          return MKarteiFenster(
            titel: k.titel,
            inhalt: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Die Karte selbst ist ein Gegenstand vom Schreibtisch: hell auf dunklem Grund.
                Center(child: MFlaeche.dunkel(child: KartenKarte(def: k, figur: s.kartenFigur(k), breite: 150))),
                const SizedBox(height: 14),
                Text(k.text, style: MPapierSchrift.text, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  spielbar ? KartenTexte.handSpielbar : sofort ? KartenTexte.handGesperrt : KartenTexte.handImZug,
                  style: MPapierSchrift.leise, textAlign: TextAlign.center,
                ),
              ],
            ),
            aktionen: [
              MKnopf(text: KartenTexte.handSchliessen, art: MKnopfArt.zweit, onPressed: () => Navigator.of(c).pop()),
              MKnopf(text: KartenTexte.handSpielen, onPressed: spielbar ? () {
                Navigator.of(c).pop();
                s.karteSpielen(k.id);
                if (k.art == KartenArt.erinnerung) _notizbuch();
              } : null),
            ],
          );
        },
      );

  /// Einträge „Erkunden: Name“ der offenen Abstecher (leer, wenn keiner offen ist).
  List<Widget> _erkunden({VoidCallback? vorher}) => [
        if (s.abstecherOffen.isNotEmpty) ...[
          Text(KartenTexte.erkundenListe, style: MSchrift.von(context).marke),
          const SizedBox(height: 8),
          for (final a in s.abstecherOffen)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MKnopf(
                text: KartenTexte.erkunden(a.name),
                art: MKnopfArt.zweit,
                // Bei großer Schrift ohne Kompass: Der Ortsname braucht die Breite.
                icon: MediaQuery.textScalerOf(context).scale(10) > 15 ? null : Icons.explore_rounded,
                onPressed: () {
                  vorher?.call();
                  setState(() => _abstecher = a);
                },
              ),
            ),
        ],
      ];

  /// Eine Filmszene über der Karte. [dunkel] legt die Farbe der Akte über den Ort: viel,
  /// wo Würfel oder eine Person im Bild stehen, wenig, wo der Ort selbst das Bild ist.
  Widget _szeneDarueber(String name, Widget kind, {VoidCallback? onZurueck, double dunkel = 0.18}) => Positioned.fill(
        // Jede Szene nimmt den Fokus für sich, auch wenn sie die vorige ohne Pause ablöst.
        key: ValueKey('fenster-$name'),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: dunkel),
          duration: MBewegung.schnell(context) * 2,
          builder: (context, wert, kind) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.1,
                colors: [context.farben.grund.withValues(alpha: wert), context.farben.grund.withValues(alpha: (wert + 0.45).clamp(0, 0.94))],
              ),
            ),
            child: kind,
          ),
          // Tipps neben den Knöpfen gehen nicht auf die Karte dahinter.
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}, excludeFromSemantics: true, child: MFokusFang(onZurueck: onZurueck, child: kind)),
        ),
      );

  /// Rückfrage vor der endgültigen Wahl: wer oder wo, die Handlung groß,
  /// „gründlich“ als Haken und die Gründlich-Karten der Hand.
  Widget _bestaetigung(KartenZiel z) {
    final e = s.spiel.ermittlung.entscheidung(z.entscheidung);
    final o = e.option(z.option);
    final suche = istSuche(e);
    final t = context.schrift;
    final breit = MRahmen.doppelseite(context);
    final gruendlichKarten = kartenDerArt(s.vorrat, const {KartenArt.gruendlich});
    return MFilmszene(
      durchsichtig: true,
      marke: z.name,
      figuren: z.person == null ? null : Gespraechsbuehne(sprecher: s.figurAussehen(z.person!), farbe: s.figurFarbe(z.person!)),
      aktionen: [
        MKnopf(text: s.ui('ui.karte.ja'), onPressed: () {
          final gruendlich = _gruendlich && istSuche(s.spiel.ermittlung.entscheidung(z.entscheidung));
          final karte = gruendlich ? _gruendlichKarte : null;
          _gruendlich = false;
          _gruendlichKarte = null;
          s.bestaetigen(gruendlich: gruendlich, karte: karte);
        }),
        MKnopf(text: s.ui('ui.karte.nein'), art: MKnopfArt.zweit, onPressed: _verwerfen),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MGanzwortText(o.text, style: t.titel.copyWith(fontSize: breit ? 42 : 27, height: 1.08)),
          // Tischwert der Option als Abzeichen (Finale §3.3).
          if (s.tischwert(o.id) case final wert? when wert != 0) ...[
            const SizedBox(height: MMass.s8),
            Align(alignment: Alignment.centerLeft, child: TischAbzeichen(tisch: wert, darstellung: EinflussDarstellung.sitzung(s))),
          ],
          const SizedBox(height: MMass.s12),
          Text(s.ui('ui.karte.endgueltig'), style: t.text),
          if (s.mitWuerfel) ...[
            const SizedBox(height: MMass.s4),
            Text(s.ui('ui.zug.wahl_bindung'), style: t.leise),
          ],
          if (s.mitWuerfel && suche) MHaken(
            wert: _gruendlich,
            text: s.ui('ui.zug.gruendlich'),
            onChanged: (wert) => setState(() {
              _gruendlich = wert;
              if (!_gruendlich) _gruendlichKarte = null;
            }),
          ),
          if (s.hatKarten && suche) ...[
            const SizedBox(height: MMass.s8),
            KartenHand(
              vorrat: s.vorrat,
              aktiv: gruendlichKarten,
              gewaehlt: {?_gruendlichKarte},
              hinweis: gruendlichKarten.isEmpty ? null : KartenTexte.handGruendlich,
              figurVon: s.kartenFigur,
              onTipp: (k) {
                if (k.art != KartenArt.gruendlich || !s.vorrat.verfuegbar(k.id)) return;
                setState(() {
                  _gruendlichKarte = _gruendlichKarte == k.id ? null : k.id;
                  _gruendlich = _gruendlichKarte != null;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  void _verwerfen() {
    _gruendlich = false;
    _gruendlichKarte = null;
    s.verwerfen();
  }

  /// Runde abgeschlossen: die offenen Abstecher und der Weg zur Gruppenwahl.
  Widget _fertig() {
    final t = context.schrift;
    return MFilmszene(
      durchsichtig: true,
      aktionen: [
        // Mit „Dein Moment“ gibt es keine Gruppenwahl: Es geht zum Flüstern weiter.
        MKnopf(text: s.ui(s.einfluss ? 'ui.allgemein.weiter' : 'ui.karte.zur_gruppenwahl'), onPressed: s.kannWeiter ? s.weiter : null),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MGanzwortText(s.ui('ui.karte.fertig'), style: t.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 42 : 28, height: 1.08)),
          const SizedBox(height: MMass.s16),
          ..._erkunden(),
          // Online führt der Erzähler weiter, solange er da ist (Vorleser-Sitz, M3).
          if (!s.leitet) MGanzwortText(_de.vorleser_fuehrt(s.vorleserName.trim().isEmpty ? _de.vorleser_erzaehler : s.vorleserName.trim()), style: t.leise),
        ],
      ),
    );
  }

  /// Die Möglichkeiten der Entscheidung zum Antippen, jede mit Gesicht oder Ort;
  /// darunter die offenen Abstecher.
  Future<void> _liste(Entscheidung e) => showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        builder: (c) {
          final optionen = s.optionen(e.id);
          return MKarteiFenster(
            marke: s.ui('ui.karte.liste_titel'),
            titel: e.frage,
            inhalt: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final o in optionen)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MMass.s8),
                    child: _Wahlzeile(
                      text: o.text,
                      look: switch (s.karte.ziele[o.id]?.person) { final p? => s.figurAussehen(p), null => null },
                      farbe: switch (s.karte.ziele[o.id]?.person) { final p? => s.figurFarbe(p), null => null },
                      // Tischwert der Option als Abzeichen (Finale §3.3).
                      abzeichen: switch (s.tischwert(o.id)) { final wert? when wert != 0 => TischAbzeichen(tisch: wert, darstellung: EinflussDarstellung.sitzung(s)), _ => null },
                      onTap: () {
                        Navigator.of(c).pop();
                        s.schlageVor(o.id);
                      },
                    ),
                  ),
                ..._erkunden(vorher: () => Navigator.of(c).pop()),
              ],
            ),
          );
        },
      );

  Future<void> _notizbuch() => zeigeNotizbuch(context, s);
}

/// Verlauf in die Farbe der Akte, auf dem der Auftrag und der Weg stehen.
class _Nacht extends StatelessWidget {
  const _Nacht({required this.von, required this.bis});

  final Alignment von, bis;

  @override
  Widget build(BuildContext context) {
    final g = context.farben.grund;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: von, end: bis, colors: [g.withValues(alpha: 0.94), g.withValues(alpha: 0.82), g.withValues(alpha: 0)], stops: const [0, 0.58, 1]),
        ),
      ),
    );
  }
}

/// Ein Wert des Abends mit seinem Zeichen: Uhrzeit, Nachtminuten, Marken.
class _Stand extends StatelessWidget {
  const _Stand({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: context.farben.akzent),
          const SizedBox(width: 5),
          Flexible(child: Text(text, style: context.schrift.maschine.copyWith(fontSize: 15))),
        ],
      );
}

/// Eine Möglichkeit der Liste: links das Gesicht oder eine Lupe, daneben die Handlung.
class _Wahlzeile extends StatefulWidget {
  const _Wahlzeile({required this.text, required this.look, required this.farbe, required this.abzeichen, required this.onTap});

  final String text;
  final LookDef? look;
  final Color? farbe;
  final Widget? abzeichen;
  final VoidCallback onTap;

  @override
  State<_Wahlzeile> createState() => _WahlzeileState();
}

class _WahlzeileState extends State<_Wahlzeile> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    return Semantics(
      container: true,
      button: true,
      label: widget.text,
      onTap: widget.onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          excludeFromSemantics: true,
          onHover: (an) => setState(() => _nah = an),
          onFocusChange: (an) => setState(() => _nah = an),
          splashFactory: NoSplash.splashFactory,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: AnimatedContainer(
            duration: MBewegung.schnell(context),
            constraints: const BoxConstraints(minHeight: 68),
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(
              color: _nah ? f.signal : f.flaecheHoch.withValues(alpha: 0.9),
              shape: MSchraege(schraege: 18, side: BorderSide(color: _nah ? f.signal : Colors.white.withValues(alpha: 0.22))),
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: 72,
                    height: 68,
                    child: widget.look == null
                        ? Icon(Icons.search_rounded, size: 30, color: _nah ? f.signalAuf : f.akzent)
                        : ClipRect(
                            child: OverflowBox(
                              minHeight: 0,
                              minWidth: 0,
                              maxHeight: 96,
                              maxWidth: 96,
                              alignment: Alignment.topCenter,
                              child: MPortrait(look: widget.look!, groesse: 88, akzent: widget.farbe),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: MMass.s8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 28, 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.text, style: context.schrift.text.copyWith(fontSize: 18, height: 1.25, color: _nah ? f.signalAuf : f.papier)),
                        if (widget.abzeichen case final a?) Padding(padding: const EdgeInsets.only(top: 4), child: a),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kleiner Knopf am Ermittlungsauftrag, schmaler als ein [MKnopf], damit über der Szene Platz
/// bleibt. Die Tippfläche bleibt mindestens 48 Pixel hoch.
class _Kopfknopf extends StatelessWidget {
  const _Kopfknopf({required this.text, required this.taste, required this.pad, required this.icon, required this.onPressed});

  final String text;

  /// Taste mit derselben Wirkung; steht auf dem PC im Knopf.
  final String taste;

  /// Dasselbe am Controller.
  final String pad;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: MRoh.papier,
          backgroundColor: context.farben.flaeche.withValues(alpha: 0.86),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
          shape: const MSchraege(schraege: 11),
          padding: const EdgeInsets.fromLTRB(14, 12, 22, 12),
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.padded,
          textStyle: MRohSchrift.schreibmaschine.copyWith(fontSize: 16),
        ),
        icon: Icon(icon, size: 17),
        label: Rechner.aktiv
            ? Row(mainAxisSize: MainAxisSize.min, children: [Text(text), const SizedBox(width: 8), MTaste(taste, pad: pad, hell: true)])
            : Text(text),
      );
}

/// [_Kopfknopf] ohne Text für kleine Bildschirme; der Text bleibt als Hinweis und für Bildschirmleser.
class _Kopfsymbol extends StatelessWidget {
  const _Kopfsymbol({required this.text, required this.icon, required this.onPressed});

  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: text,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        icon: Icon(icon, size: 25, color: MRoh.papier),
      );
}

/// Fortschritt des Wegs: ein schräger Balken, der sich im Signalton füllt.
/// Für den Bildschirmleser ein Prozentwert.
class _Wegstrich extends StatelessWidget {
  const _Wegstrich({required this.fortschritt, required this.gestoert});

  final double fortschritt;
  final bool gestoert;

  @override
  Widget build(BuildContext context) => Semantics(
        value: '${(fortschritt.clamp(0.0, 1.0) * 100).round()}%',
        child: SizedBox(height: 10, child: CustomPaint(painter: _WegMaler(fortschritt.clamp(0.0, 1.0), gestoert ? context.farben.papierLeise : context.farben.signal))),
      );
}

class _WegMaler extends CustomPainter {
  _WegMaler(this.wert, this.farbe);

  final double wert;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    Path balken(double breite) => Path()
      ..moveTo(size.height * 0.8, 0)
      ..lineTo(breite, 0)
      ..lineTo(breite - size.height * 0.8, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(balken(size.width), Paint()..color = Colors.white.withValues(alpha: 0.18));
    if (wert > 0) canvas.drawPath(balken(size.height * 1.6 + (size.width - size.height * 1.6) * wert), Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(covariant _WegMaler alt) => alt.wert != wert || alt.farbe != farbe;
}

/// Meldet die Größe des Kindes nach jedem Layout, damit die Kamera den
/// Ausschnitt in den freien Rest des Bildes legen kann.
class _Misst extends SingleChildRenderObjectWidget {
  const _Misst({required this.onSize, required Widget super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMisst(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderMisst renderObject) => renderObject.onSize = onSize;
}

class _RenderMisst extends RenderProxyBox {
  _RenderMisst(this.onSize);

  ValueChanged<Size> onSize;
  Size? _gemeldet;

  @override
  void performLayout() {
    super.performLayout();
    if (_gemeldet == size) return;
    final g = _gemeldet = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onSize(g);
    });
  }
}
