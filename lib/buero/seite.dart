import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../einsatz/bausteine.dart';
import '../einsatz/kopf.dart';
import '../ermittlung/laden.dart';
import '../game/game_view.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../geschichte/ablage.dart';
import '../geschichte/abzeichen.dart';
import '../geschichte/asservate.dart' show Asservate;
import '../geschichte/kartei.dart';
import '../geschichte/phantombild.dart';
import '../handgriffe/handgriff_szene.dart';
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../klang/plattenkiste.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'besuch.dart';
import 'buch.dart';
import 'einrichten.dart';
import 'gespraech.dart';
import 'karte.dart';
import 'leben.dart';
import 'moebel.dart';
import 'rueckweg.dart';
import 'stand.dart';
import 'taten.dart';

/// Dein Büro (Route `/buero`): die Detektei zum Herumlaufen, Einrichten und Besuchtwerden. Jede
/// Spielart hat hier ein Möbel, das zu ihr führt.
class BueroSeite extends StatefulWidget {
  const BueroSeite({super.key, this.jetzt});

  /// Uhrzeit für Tests und Bilder.
  final DateTime? jetzt;

  /// Ab wann man einziehen darf.
  static const ab = 'geschichte_01';

  @override
  State<BueroSeite> createState() => BueroSeiteState();
}

enum Bueroblatt { keines, gespraech, ansehen, platten, himmel, buch, einrichten }

class BueroSeiteState extends State<BueroSeite> {
  late final _meta = context.read<MetaStore>();
  final _fokus = FocusNode(debugLabel: 'Büro');

  PartyDaten? _daten;
  Bueroleben? leben;
  Aktenlage? _lage;
  BueroKarte? karte;
  Object? _fehler;

  Bueroblatt blatt = Bueroblatt.keines;
  Stueck? _stueck;
  ({Key key, List<Satz> saetze, List<Antwortweg> antworten, void Function(int? antwort) danach})? _gespraech;

  String? _zettel;
  Timer? _zettelZeit, _klopfZeit, _klingelZeit;

  /// Wo man zuletzt stand: Wer aus dem Archiv zurückkommt, steht wieder vor dem Regal.
  static (double, double)? _zuletzt;

  /// Wer in dieser Sitzung schon um etwas gebeten hat.
  static final Set<String> _gebeten = {};

  @override
  void initState() {
    super.initState();
    if (_meta.ermittlungFertig(BueroSeite.ab) != null) unawaited(_lade());
  }

  /// Die Hausleute reden aus dem einen Band, wer klopft, aus dem anderen (`werkstatt/stimme.py buero`).
  Szenenstimmen? _stimmen;

  Future<void> _lade() async {
    _stimmen = Szenenstimmen(const ['buero', 'buero_besuch']);
    try {
      final (daten, buch, lage) = await (Ermittlungen.ort('detektei'), Besuchsbuch.laden(), Aktenlage.laden()).wait;
      final katalog = await Moebelkatalog.laden(daten);
      if (!mounted) return;
      _daten = daten;
      _lage = lage;
      final buero = Buero(katalog, Grundriss.von(daten), _meta.buero, sterne: () => _meta.sterneGesamt, geloest: (k) => _meta.ermittlungFertig(k) != null, sichern: _meta.sichereBuero);
      leben = Bueroleben(buero, buch, _meta, offen: lage.offen(_meta), jetzt: widget.jetzt);
      _neueKarte(bei: _zuletzt);
      _klopfeSpaeter(4);
      _klingelZeit = Timer.periodic(const Duration(seconds: 24), (_) => _klingelt());
    } catch (e, s) {
      debugPrint('Büro: $e\n$s');
      if (mounted) setState(() => _fehler = e);
    }
  }

  void _neueKarte({(double, double)? bei}) {
    final alt = karte;
    setState(() {
      karte = BueroKarte(_daten!, leben!, onStueck: _benutze, onPerson: _sprich, bei: bei)
        ..eigenesAussehen = detektivAussehen(_meta)
        ..bewegungReduziert = MBewegung.ruhig(context);
    });
    if (alt != null) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(alt.dispose()));
  }

  @override
  void dispose() {
    _zettelZeit?.cancel();
    _klopfZeit?.cancel();
    _klingelZeit?.cancel();
    _zuletzt = karte?.wo ?? _zuletzt;
    _fokus.dispose();
    unawaited(karte?.dispose());
    leben?.buero.dispose();
    _stimmen?.dispose();
    super.dispose();
  }

  bool get _frei => karte != null && blatt == Bueroblatt.keines;

  void auf(Bueroblatt b) {
    if (!mounted) return;
    if (b == Bueroblatt.einrichten) _vorher = jsonEncode(leben!.buero.toJson());
    setState(() => blatt = b);
    karte?.halte(still: b != Bueroblatt.keines, stueck: b == Bueroblatt.ansehen ? _stueck : null);
    if (b == Bueroblatt.keines) _fokus.requestFocus();
  }

  void sage(String text) {
    _zettelZeit?.cancel();
    setState(() => _zettel = text);
    _zettelZeit = Timer(const Duration(seconds: 6), () => mounted ? setState(() => _zettel = null) : null);
  }

  // --- Besuch und Telefon ----------------------------------------------------------------

  Besuch? _besuch;

  void _klopft() {
    if (!mounted) return;
    final b = _besuch == null ? leben!.besuch : null;
    if (b == null) return;
    if (!_frei) return _klopfeSpaeter(8);
    // Erst ankommen lassen: Im Browser liegt am Anfang noch der Vorhang davor.
    if (karte!.seit < 3) return _klopfeSpaeter(1);
    _besuch = b;
    final l = L.of(context), leute = leben!.buch.leute, da = {for (final p in leben!.hausleute) p.id};
    karte!.klopfe(b);
    // Wer noch nicht im Haus ist, klopft. Die anderen kommen einfach herüber.
    if (b.wer.where((w) => !da.contains(w)).firstOrNull case final w?) {
      Klang.instanz.spiele('klopfen', laut: 0.7);
      sage(l.buero_es_klopft(leute[w]!.name));
    } else {
      sage(l.buero_will_reden(leute[b.wer.first]!.name));
    }
  }

  void _klopfeSpaeter(int sekunden) {
    _klopfZeit?.cancel();
    _klopfZeit = Timer(Duration(seconds: sekunden), _klopft);
  }

  int _geklingelt = 0;

  void _klingelt() {
    if (!mounted || !_frei || !leben!.offen.contains('tagesfall') || _geklingelt > 3) return;
    _geklingelt++;
    Klang.instanz.spiele('telefon', laut: 0.35);
    if (_geklingelt == 1 && _zettel == null) sage(L.of(context).buero_telefon_klingelt);
  }

  // --- Was man tut --------------------------------------------------------------------------

  void _benutze(Stueck s) {
    if (!_frei) return;
    final m = s.moebel;
    _toene(m);
    if (m.tut == 'licht' || m.tut == null && m.leuchtet) {
      leben!.buero.schalte(s);
      Klang.instanz.spiele('schalter', laut: 0.5);
      return karte!.zeigeWelt();
    }
    if (m.tut == 'sitzen') {
      final steht = karte!.sitztAuf(s);
      if (karte!.setzeDich(s) && steht) return;
    }
    _stueck = s;
    switch (m.tut) {
      case 'platten':
        auf(Bueroblatt.platten);
      case 'ablage':
        unawaited(_ablage());
      case 'phantom':
        unawaited(_phantombild());
      case 'sterne':
        unawaited(_sterne());
      default:
        auf(Bueroblatt.ansehen);
    }
  }

  void _toene(Moebel m) {
    if (m.klang case final k?) {
      switch (k) {
        case 'klavier' || 'taste_rohr' || 'spieluhr':
          // Ein paar Töne, jedes Mal von einer anderen Stelle aus.
          final von = const {'klavier': 60, 'spieluhr': 72}[k] ?? 45, hoch = math.Random().nextInt(8);
          for (final (i, t) in (k == 'spieluhr' ? const [0, 4, 7, 12, 7, 9] : const [0, 4, 7]).indexed) {
            Klang.instanz.taste(von + hoch + t, art: k == 'taste_rohr' ? 'rohr' : k, laut: 0.6, nach: Duration(milliseconds: 190 * i));
          }
        case 'telefon' || 'glocke' || 'ticken':
          Klang.instanz.spiele(k, laut: 0.35);
        default:
          Klang.instanz.spiele(k, laut: 0.6);
      }
    }
  }

  Future<void> _ablage() async {
    final bestand = Asservate.bestand(await Ermittlungen.verzeichnis());
    if (!mounted) return;
    if (!Sortierspiel.moeglich(_meta, bestand, nachAkten: true)) return auf(Bueroblatt.ansehen);
    await _davor(() => zeigeAblage(context, _meta, nachAkten: true));
  }

  Future<void> _phantombild() async {
    final reihen = {for (final k in Kartei.gespielt(_meta, _lage!.geschichte.kapitel.map((k) => k.id))) Kartei.reiheVon(k)}.toList()..shuffle();
    for (final r in reihen) {
      if ((await Kartei.laden(_meta, r)).length < 3) continue;
      if (!mounted) return;
      return _davor(() => zeigePhantombild(context, _meta, r));
    }
    if (mounted) auf(Bueroblatt.ansehen);
  }

  /// Durch das Fernrohr: jede Nacht drei andere Sternbilder, jedes Mal anders gedreht.
  Future<void> _sterne() async {
    final j = jsonDecode(await rootBundle.loadString('content/buero/himmel.json')) as Map;
    if (!mounted || !_frei) return;
    String wort(Object? paar) => (paar! as List)[sprache.value == 'de' ? 0 : 1] as String;
    final wuerfel = math.Random(), bilder = (j['bilder'] as List).cast<Map<String, Object?>>().toList()..shuffle(wuerfel);
    final heute = {for (final b in bilder) b['bild']: b}.values.take(3);
    _himmel = {
      'handgriff': 'sterne',
      for (final k in const ['titel', 'auftrag', 'ende']) k: wort(j[k]),
      'nord': wuerfel.nextInt(8) * 45,
      'schritte': [for (final b in heute) {'bild': b['bild'], 'name': wort(b['name']), 'text': wort(b['text'])}],
    };
    auf(Bueroblatt.himmel);
  }

  Map<String, Object?>? _himmel;

  Future<void> _davor(Future<void> Function() spiel) async {
    karte?.halte(still: true);
    await spiel();
    if (!mounted) return;
    karte?.halte(still: false);
    _fokus.requestFocus();
  }

  void _gehe(String ziel) {
    Rueckweg.merke(ziel);
    context.go(ziel);
  }

  void _verlasse() {
    Rueckweg.vergiss();
    context.canPop() ? context.pop() : context.go(Routes.detektei);
  }

  // --- Gespräche ----------------------------------------------------------------------------

  void _rede(List<Satz> saetze, {List<Antwortweg> antworten = const [], void Function(int?)? danach, required String wer}) {
    if (saetze.isEmpty) return;
    karte!.halte(still: true, spricht: wer);
    setState(() {
      _gespraech = (key: UniqueKey(), saetze: saetze, antworten: antworten, danach: danach ?? (_) => auf(Bueroblatt.keines));
      blatt = Bueroblatt.gespraech;
    });
  }

  void _sprich(String wer) {
    if (!_frei) return;
    final b = _besuch;
    if (b != null && b.wer.contains(wer)) {
      return _rede(b.saetze, antworten: b.antworten, wer: wer, danach: (a) {
        final neu = neueAbzeichen(_meta, () => leben!.buero.war(b.id, a ?? 0));
        karte!.verabschiede(b);
        _besuch = null;
        auf(Bueroblatt.keines);
        _verleihe(neu);
        _klopfeSpaeter(90);
      });
    }
    final p = leben!.buch.leute[wer];
    if (p == null) return;
    // Wer sich etwas wünscht, sagt es zuerst.
    final w = leben!.wuensche.where((w) => w.wer == wer && !_gebeten.contains(w.id)).firstOrNull;
    if (w != null) {
      _gebeten.add(w.id);
      return _rede([(wer: wer, text: w.bitte)], wer: wer);
    }
    _rede(leben!.sagt(p), wer: wer);
  }

  (String, LookDef)? _person(String wer) => switch (leben!.buch.leute[wer]) { null => null, final p => (p.name, p.look) };

  String _vorher = '';

  /// Nach dem Einrichten: neue Karte, und wer sich freut, sagt es.
  void _eingerichtet() {
    if (jsonEncode(leben!.buero.toJson()) == _vorher) return auf(Bueroblatt.keines);
    var danke = const <Wunsch>[];
    final neu = neueAbzeichen(_meta, () => danke = leben!.erfuelle());
    leben = Bueroleben(leben!.buero, leben!.buch, _meta, offen: leben!.offen, jetzt: widget.jetzt);
    final b = _besuch;
    _neueKarte(bei: karte!.wo);
    if (b != null) karte!.klopfe(b);
    auf(Bueroblatt.keines);
    if (danke.isNotEmpty) {
      final l = L.of(context), w = danke.first;
      Klang.instanz.spiele('erfolg', laut: 0.55);
      _rede([for (final w in danke) (wer: w.wer, text: w.dank), (wer: null, text: '${l.buero_wunsch_erfuellt}: ${l.buero_wunsch_lohn(danke.length * Buero.wunschlohn)}.')], wer: w.wer, danach: (_) {
        auf(Bueroblatt.keines);
        _verleihe(neu);
      });
    }
  }

  void _verleihe(Set<Abzeichen> neu) {
    if (neu.isEmpty || !mounted) return;
    final l = L.of(context);
    Klang.instanz.spiele('erfolg', laut: 0.55);
    sage('${l.abzeichen_neu}: ${neu.map((a) => a.titel(l)).join(', ')}');
  }

  // --- Eingabe ------------------------------------------------------------------------------

  void _zurueck() {
    switch (blatt) {
      case Bueroblatt.keines:
        _verlasse();
      case Bueroblatt.gespraech:
        _blattZustand.currentState?.weiter();
      case Bueroblatt.einrichten:
        _eingerichtet();
      default:
        auf(Bueroblatt.keines);
    }
  }

  final _blattZustand = GlobalKey<GespraechsblattState>();

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (!_frei || e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.keyM || LogicalKeyboardKey.keyN || LogicalKeyboardKey.tab:
        auf(Bueroblatt.buch);
      case LogicalKeyboardKey.keyL when Eingabe.fernbedienung.value && Weltkopf.zuDenKnoepfen():
        break;
      case LogicalKeyboardKey.keyC || LogicalKeyboardKey.keyL:
        auf(Bueroblatt.einrichten);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Aufbau -------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'buero',
    child: PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _zurueck(),
      child: KapitelMusik(
        akte: 'buero',
        druck: math.min(1, (leben?.fuelle ?? 0) + (_besuch == null ? 0 : 0.25)),
        szene: blatt == Bueroblatt.gespraech ? Kapitelszene.gespraech : Kapitelszene.erkunden,
        tag: (leben?.zeit ?? 'tag') == 'tag',
        child: Builder(builder: _seite),
      ),
    ),
  );

  Widget _seite(BuildContext context) {
    final f = MFarben.von(context), l = L.of(context), k = karte;
    final rand = MediaQuery.paddingOf(context), quer = MediaQuery.orientationOf(context) == Orientation.landscape;
    if (_meta.ermittlungFertig(BueroSeite.ab) == null || _fehler != null) return _vorDerTuer(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        onKeyEvent: _taste,
        canRequestFocus: false,
        child: Stack(
          children: [
            if (k == null)
              Positioned.fill(child: MLadevorhang(akte: 'buero', bild: 1, text: l.buero_laedt))
            else ...[
              if (blatt != Bueroblatt.einrichten)
                Positioned.fill(
                  child: GameView(
                    key: ObjectKey(k),
                    session: k,
                    fokus: _fokus,
                    steuerung: _frei,
                    verdeckt: !_frei,
                    sichtRand: quer
                        ? SzenenRand(oben: rand.top + Weltkopf.hoehe(context), unten: rand.bottom + 16, links: rand.left + 24, rechts: rand.right + 24)
                        : SzenenRand(oben: rand.top + 72, unten: rand.bottom + 170),
                    umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                    ersteSchritte: true,
                    vorhang: MLadevorhang(akte: 'buero', bild: 1, text: l.buero_laedt),
                  ),
                ),
              if (_frei) _leiste(context),
              if (blatt != Bueroblatt.keines) Positioned.fill(child: _auflage(context)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _vorDerTuer(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context), zu = _fehler == null;
    return Scaffold(
      backgroundColor: f.grund,
      body: MFokusFang(
        onZurueck: _verlasse,
        // Das leere Büro steht schon da; wer hineinwill, spielt zuerst das Kapitel mit dem Schrank.
        child: MKulisse(
          offen: 0.75,
          child: MFilmszene(
            marke: l.buero_marke,
            titel: l.buero_titel,
            text: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(zu ? l.buero_gesperrt : l.beschattung_fehler, style: t.erzaehler),
                if (zu) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.buero_unter, style: t.text.copyWith(color: f.papierLeise))),
              ],
            ),
            aktionen: [
              if (zu) MKnopf(text: l.geschichte_beginnen, icon: Icons.play_arrow_rounded, onPressed: () => context.go(Routes.ermittlungVon(BueroSeite.ab))),
              MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _verlasse),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leiste(BuildContext context) {
    final l = L.of(context), amPc = Weltkopf.amPc(context), b = leben!.buero;
    final wuensche = leben!.wuensche.length;
    return Stack(
      children: [
        Weltkopf(
          hinaus: l.buero_verlassen,
          onHinaus: _verlasse,
          zettel: _zettel == null ? null : KopfZettel([_zettel!], key: ValueKey(_zettel)),
          rechts: [
            Sternschild(b.uebrig),
            if (amPc) ...[
              KopfKnopf(key: const ValueKey('einrichten'), icon: Icons.chair_rounded, text: l.buero_einrichten, taste: 'C', pad: 'X', onTap: () => auf(Bueroblatt.einrichten)),
              KopfKnopf(key: const ValueKey('buch'), icon: Icons.menu_book_rounded, text: l.buero_gaestebuch, zahl: wuensche == 0 ? null : wuensche, taste: 'N', pad: 'Y', onTap: () => auf(Bueroblatt.buch)),
            ],
          ],
        ),
        if (!amPc) ...[
          Positioned(
            right: 24 + 10,
            bottom: 24 + 88 + MMass.s16,
            child: SafeArea(child: RundKnopf(key: const ValueKey('einrichten'), icon: Icons.chair_rounded, text: l.buero_einrichten, gross: true, onTap: () => auf(Bueroblatt.einrichten))),
          ),
          Positioned(
            right: 24 + 88 + MMass.s16,
            bottom: 24 + 10,
            child: SafeArea(child: RundKnopf(key: const ValueKey('buch'), icon: Icons.menu_book_rounded, text: l.buero_gaestebuch, gross: true, zahl: wuensche == 0 ? null : wuensche, onTap: () => auf(Bueroblatt.buch))),
          ),
        ],
      ],
    );
  }

  Widget _auflage(BuildContext context) => switch (blatt) {
    Bueroblatt.keines => const SizedBox.shrink(),
    Bueroblatt.gespraech => KeyedSubtree(
      key: _gespraech!.key,
      child: Gespraechsblatt(key: _blattZustand, saetze: _gespraech!.saetze, person: _person, antworten: _gespraech!.antworten, stimmen: _stimmen, onEnde: _gespraech!.danach),
    ),
    Bueroblatt.ansehen => _ansehen(context),
    Bueroblatt.platten => _tafel(breite: 760, [
      Plattenkiste(akten: _meta.akten, fertig: (was) => geschafft(_meta, was)),
      const SizedBox(height: MMass.s16),
      MKnopf(text: L.of(context).beschattung_weiter, breit: true, onPressed: () => auf(Bueroblatt.keines)),
    ]),
    Bueroblatt.himmel => ColoredBox(
      color: MFarben.von(context).grund,
      child: HandgriffSzene(szene: _himmel!, onFertig: (_) => auf(Bueroblatt.keines), onZurueck: () => auf(Bueroblatt.keines)),
    ),
    Bueroblatt.buch => Gaestebuch(leben: leben!, onZu: () => auf(Bueroblatt.keines)),
    Bueroblatt.einrichten => EinrichtenSeite(daten: _daten!, leben: leben!, titelVon: (k) => _lage!.titel(k) ?? '', blick: karte!.wo, onFertig: _eingerichtet),
  };

  Widget _tafel(List<Widget> inhalt, {double breite = 560}) => ColoredBox(
    color: const Color(0x4D000000),
    child: Auflage(
      unten: true,
      breite: breite,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: inhalt),
    ),
  );

  Widget _ansehen(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), m = _stueck!.moebel;
    final wege = _lage!.wege(l, _meta, m.tut);
    return _tafel([
      Text(m.name, style: t.zwischentitel.copyWith(color: MFarben.von(context).akzentHell)),
      const SizedBox(height: MMass.s8),
      Text(m.tut == 'weiter' && wege.isEmpty ? l.buero_alles_geloest : m.text, style: t.text.copyWith(fontSize: 19, height: 1.45)),
      const SizedBox(height: MMass.s16),
      for (final w in wege) ...[
        MKnopf(key: ValueKey('weg-${w.ziel}'), text: w.text, icon: w.icon, breit: true, ganzeWorte: true, onPressed: () => _gehe(w.ziel)),
        const SizedBox(height: MMass.s8),
      ],
      MKnopf(key: const ValueKey('bleiben'), text: wege.isEmpty ? l.beschattung_weiter : l.common_back, art: wege.isEmpty ? MKnopfArt.haupt : MKnopfArt.zweit, breit: true, onPressed: () => auf(Bueroblatt.keines)),
    ]);
  }
}

/// Wie viele Sterne noch für Möbel da sind.
class Sternschild extends StatelessWidget {
  const Sternschild(this.zahl, {super.key});
  final int zahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), t = MSchrift.von(context);
    return Semantics(
      label: L.of(context).buero_sterne(zahl),
      excludeSemantics: true,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
        decoration: BoxDecoration(color: f.grund.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(24), border: Border.all(color: f.linieStark)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, color: f.akzentHell, size: 26),
            const SizedBox(width: 6),
            Text('$zahl', style: t.zwischentitel.copyWith(color: f.akzentHell, fontSize: 22)),
          ],
        ),
      ),
    );
  }
}
