import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../../handgriffe/befragen.dart';
import '../../app/rechner.dart';
import '../../game/game_view.dart';
import '../../game/szenen_erweiterung.dart';
import '../../karten/widgets/karten_ansicht.dart';
import '../../karten/widgets/karten_hand.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/schonung.dart';
import '../../stil/stil.dart';
import '../karte_session.dart';
import '../karten_figur.dart';
import '../karten_teile.dart';
import '../ersthinweis.dart';
import '../frage_teile.dart';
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
import 'selbst_suchen.dart' show selbstGeschafft;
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

  /// Eingesetzte Gründlich-Karte der Entscheidung, die gerade bestätigt wird.
  String? _gruendlichKarte;

  /// Abstecher, dessen Bestätigung gerade offen ist.
  AbstecherOrt? _abstecher;

  /// Steht der Ort schon? Im Browser entsteht er in Schritten, auf langsamen Rechnern dauert das ein paar Sekunden.
  final _ortDa = ValueNotifier(!Schonung.an);

  /// Der Zug, in dem man gerade selbst fragt, statt zu würfeln.
  int? _fragt;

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
    _ortDa.dispose();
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
                onBereit: (da) => _ortDa.value = da,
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
                  ? Positioned(left: 0, top: 0, bottom: 0, width: _dock + rand.left + 220, child: const KartenNacht(von: Alignment.centerLeft, bis: Alignment.centerRight))
                  : Positioned(left: 0, right: 0, top: 0, height: rand.top + _kopfHoehe + 56, child: const KartenNacht(von: Alignment.topCenter, bis: Alignment.bottomCenter)),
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
                        child: Misst(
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
              if (aktion && !breit) Positioned(left: 0, right: 0, bottom: 0, height: rand.bottom + _leisteHoehe + 72, child: const KartenNacht(von: Alignment.bottomCenter, bis: Alignment.topCenter)),
              if (aktion) Positioned(
                left: breit ? 32 : 20, right: breit ? null : 20, bottom: breit ? 28 : 16,
                width: breit ? _dock - 12 : null,
                child: SafeArea(top: false, child: Misst(
                  onSize: (g) {
                    if (mounted && (g.height - _leisteHoehe).abs() > 0.5) setState(() => _leisteHoehe = g.height);
                  },
                  child: ListenableBuilder(
                    listenable: Listenable.merge([_session.aktionsFortschritt, _ortDa]),
                    builder: (context, _) => MFokusFang(child: _aktionsLeiste(_session.aktionsFortschritt.value)),
                  ),
                )),
              ),
              // Solange der Vorleser die Folgen liest, wartet alles andere.
              if (!s.folgenOffen) ...[
                if (zug?.phase == RundenZugPhase.wurf)
                  if (_fragt == zug!.aktion && s.selbstFragen && s.handszenen.isNotEmpty)
                    _szeneDarueber('nachfragen-${zug.aktion}', Befragen(
                      szene: s.handszenen.first,
                      daten: s.daten,
                      ueberKarte: true,
                      umkehrbar: true,
                      onFertig: (e) {
                        setState(() => _fragt = null);
                        selbstGeschafft(s, e.guete);
                      },
                      onZurueck: () => setState(() => _fragt = null),
                    ), dunkel: 0.45)
                  else
                    _szeneDarueber('wurf', WuerfelTafel(key: ValueKey(zug.aktion), sitzung: s, onFragen: () => setState(() => _fragt = zug.aktion)), dunkel: 0.6),
                if (zug?.phase == RundenZugPhase.tischruf) _szeneDarueber('tischruf', TischrufTafel(sitzung: s), dunkel: 0.6),
                // Bei einer Person fragt man erst selbst, dann kommt ihre Aussage.
                if (s.gespraechsszene case final szene?)
                  _szeneDarueber('selbst-fragen-${zug!.aktion}', Befragen(
                    szene: szene,
                    daten: s.daten,
                    ueberKarte: true,
                    gewinn: s.gespraechGewinn,
                    onFertig: (e) => s.gespraechGefuehrt(gut: e.guete == 3),
                    onZurueck: () => s.gespraechGefuehrt(gut: false),
                  ), dunkel: 0.45)
                else if (fund != null) _szeneDarueber('fund', FundKarte(sitzung: s, ziel: fund.ziel, funde: fund.funde, onGelesen: s.fundGelesen, wurf: zug?.wurf), dunkel: fund.ziel.person == null ? 0.12 : 0.45),
                if (zug?.istAbstecher == true && zug?.phase == RundenZugPhase.fund)
                  _szeneDarueber('abstecher-fund', AbstecherFundKarte(sitzung: s, ort: s.abstecherLaufend!, text: zug!.nebenfund ?? '', onGelesen: s.fundGelesen, wurf: zug.wurf)),
                if (zug?.istAuftakt == true && zug?.phase == RundenZugPhase.fund) _szeneDarueber('auftakt-fund', ProbewurfSzene(sitzung: s, wurf: zug!.wurf!, onWeiter: s.fundGelesen), dunkel: 0.6),
                // Online führt vielleicht ein anderes Gerät weiter: Fertig ist die Runde trotzdem.
                if (s.abschnittFertig && e == null && fund == null && vorschlag == null && _abstecher == null) _szeneDarueber('fertig', _fertig()),
              ],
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
        frei: e != null && !s.folgenOffen && s.zug == null && s.gespraech == null && s.vorschlag == null && s.letzterFund == null && _abstecher == null && s.phase == PartyPhase.entscheidungen,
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
      Text(_ortDa.value ? s.ui(beschreibung) : L.of(context).abend_laedt, style: t.text.copyWith(color: context.farben.akzentHell)),
      const SizedBox(height: MMass.s12),
      // Eigene Ebene: Nur der Strich malt in jedem Bild neu.
      RepaintBoundary(child: Wegstrich(fortschritt: fortschritt, gestoert: fehler)),
      const SizedBox(height: MMass.s12),
      MKnopf(text: s.ui('ui.zug.kurz'), art: MKnopfArt.zweit, onPressed: fehler ? null : () => _session.aktionAbkuerzen(ohneBild: !_ortDa.value)),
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
        KartenSymbol(text: s.ui('ui.karte.liste'), icon: Icons.list_rounded, onPressed: () => _liste(e)),
        KartenSymbol(text: s.ui('ui.karte.notizbuch'), icon: Icons.menu_book_rounded, onPressed: _notizbuch),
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
          child: _frage(e, t, breit),
        ),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: MMass.s16,
          runSpacing: 2,
          children: [
            KartenStand(icon: Icons.schedule_rounded, text: s.ui('ui.allgemein.uhrzeit', {'uhrzeit': s.rundenUhrzeit})),
            if (s.mitWuerfel) ...[
              KartenStand(icon: Icons.hourglass_bottom_rounded, text: s.ui('ui.zug.nachtzeit', {'min': '${s.restMinuten}'})),
              KartenStand(icon: Icons.toll_rounded, text: s.ui('ui.zug.marken', {'zahl': '${s.marken}'})),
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
              KartenKnopf(text: s.ui('ui.karte.liste'), taste: 'L', pad: 'X', icon: Icons.list_rounded, onPressed: () => _liste(e)),
              KartenKnopf(text: s.ui('ui.karte.notizbuch'), taste: 'N', pad: 'Y', icon: Icons.menu_book_rounded, onPressed: _notizbuch),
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

  Widget _szeneDarueber(String name, Widget kind, {VoidCallback? onZurueck, double dunkel = 0.18}) =>
      SzeneUeberKarte(key: ValueKey('fenster-$name'), onZurueck: onZurueck, dunkel: dunkel, child: kind);

  /// Rückfrage vor der endgültigen Wahl: wer oder wo, die Handlung groß,
  /// „gründlich“ als Haken und die Gründlich-Karten der Hand.
  Widget _bestaetigung(KartenZiel z) {
    final e = s.spiel.ermittlung.entscheidung(z.entscheidung);
    final o = e.option(z.option);
    final suche = istSuche(e);
    // Steht an der Stelle etwas zum Selbermachen bereit, verspricht der Text nicht nur den Wurf.
    final szenen = suche ? s.handszenenBei(o.id) : const <Map<String, Object?>>[];
    final gespraech = szenen.any((x) => x['handgriff'] == 'befragen');
    final t = context.schrift;
    final breit = MRahmen.doppelseite(context);
    final gruendlichKarten = kartenDerArt(s.vorrat, const {KartenArt.gruendlich});
    final hand = !s.hatKarten || !suche
        ? null
        : KartenHand(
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
          );
    return MFilmszene(
      durchsichtig: true,
      marke: z.name,
      ueberKnoepfen: breit ? hand : null,
      figuren: z.person == null ? null : Gespraechsbuehne(sprecher: s.figurAussehen(z.person!), farbe: s.figurFarbe(z.person!)),
      aktionen: [
        MKnopf(text: s.ui(s.solo ? 'ui.solo.karte_ja' : 'ui.karte.ja'), onPressed: () {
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
          if (s.mitWuerfel && suche) ...[
            const SizedBox(height: MMass.s4),
            Text(s.ui(szenen.isEmpty ? 'ui.zug.wahl_bindung' : 'ui.zug.wahl_selbst'), style: t.leise),
          ],
          if (s.mitWuerfel && suche) MHaken(
            wert: _gruendlich,
            text: s.ui(szenen.isEmpty || gespraech ? 'ui.zug.gruendlich' : 'ui.zug.gruendlich_selbst'),
            onChanged: (wert) => setState(() {
              _gruendlich = wert;
              if (!_gruendlich) _gruendlichKarte = null;
            }),
          ),
          if (hand != null && !breit) ...[const SizedBox(height: MMass.s8), hand],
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

  /// Die Frage groß, was in ihrem Text davor oder danach steht, klein darüber und darunter.
  Widget _frage(Entscheidung e, MSchrift t, bool breit) {
    const schatten = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    final (:davor, :frage, :danach) = frageTeile(e.frage);
    final erzaehlt = t.text.copyWith(fontSize: breit ? 18 : 15, height: 1.32, shadows: schatten);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (davor.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(davor, style: erzaehlt)),
        MGanzwortText(frage, style: t.titel.copyWith(fontSize: breit ? 38 : 25, height: 1.06, shadows: schatten)),
        if (danach.isNotEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: Text(danach, style: erzaehlt)),
      ],
    );
  }

  /// Die Möglichkeiten der Entscheidung zum Antippen, jede mit Gesicht oder Ort;
  /// darunter die offenen Abstecher.
  Future<void> _liste(Entscheidung e) => showDialog<void>(
        context: context,
        builder: (c) {
          final optionen = s.optionen(e.id);
          final (:davor, :frage, :danach) = frageTeile(e.frage);
          final erzaehlt = [davor, danach].where((z) => z.isNotEmpty).join(' ');
          return MKarteiFenster(
            marke: s.ui('ui.karte.liste_titel'),
            titel: frage,
            inhalt: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (erzaehlt.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: Text(erzaehlt, style: context.schrift.text)),
                for (final o in optionen)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MMass.s8),
                    child: Wahlzeile(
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
