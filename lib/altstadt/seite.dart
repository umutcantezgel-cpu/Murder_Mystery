import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../beschattung/auftrag.dart' show Beschattungen, Zeile;
import '../beschattung/kamera.dart';
import '../beschattung/strassenszene.dart';
import '../einsatz/bausteine.dart';
import '../einsatz/kopf.dart';
import '../game/game_view.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../handgriffe/handgriff_szene.dart';
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'faelle.dart';
import 'fallblatt.dart';
import 'gespraechsbuehne.dart';
import 'jpeg.dart';
import 'karte.dart';
import 'boulespiel.dart';
import 'kanal.dart';
import 'leben.dart';
import 'notizbuch.dart';
import 'schach.dart';
import 'schachspiel.dart';
import 'stadt.dart';
import 'stand.dart';

/// Die Altstadt zum freien Herumlaufen (Route `/altstadt`): Leute kennenlernen,
/// ihnen kleine Gefallen tun, Verlorenes zurückbringen, Bilder sammeln.
class AltstadtSeite extends StatefulWidget {
  const AltstadtSeite({super.key});

  @override
  State<AltstadtSeite> createState() => AltstadtSeiteState();
}

/// Was gerade über der Straße liegt.
/// Was man an einem Ding der Stadt noch tun kann.
typedef Mehr = ({String text, IconData icon, VoidCallback tun, bool haupt});

enum Auflagenart { keine, blende, gespraech, ansehen, buero, notizbuch, handgriff, schach, boule, angeln, fang, gehen }

class AltstadtSeiteState extends State<AltstadtSeite> with WidgetsBindingObserver, MitKamera {
  Stadtleben? leben;
  StadtKarte? _karte;
  Object? _fehler;

  /// Für Tests und die Bildwerkstatt.
  StadtKarte? get karte => _karte;

  Auflagenart auflage = Auflagenart.blende;
  final _fokus = FocusNode(debugLabel: 'Altstadt');

  Gespraech? _gespraech;
  int _zeile = 0;

  /// Die Leute der Altstadt reden (`werkstatt/stimme.py stadt`).
  final _stimmen = Szenenstimmen(const ['altstadt']);

  ({String titel, String text, bool sitz, Mehr? mehr})? _tafel;

  /// Der Handgriff, der gerade offen ist, und was danach zu sagen ist.
  ({Map<String, Object?> szene, Gespraech? Function() danach})? _griff;

  /// Womit das Notizbuch aufgeht.
  int _blatt = 0;

  String? _zettel;
  Timer? _zettelZeit;
  Neuigkeit? _neu;
  Timer? _neuZeit;

  @override
  Strassenszene get szene => _karte!;
  @override
  bool get kameraFrei => _frei;
  bool get _frei => _karte != null && auflage == Auflagenart.keine;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_lade());
  }

  bool _geladen = false, _warDraussen = false;

  Future<void> _lade() async {
    try {
      final stadt = await Stadt.laden(), kanal = await Kanal.laden();
      if (!mounted) return;
      final meta = context.read<MetaStore>(), l = L.of(context), alt = meta.altstadt;
      leben = Stadtleben(
        stadt,
        alt == null ? Stadtstand() : Stadtstand.ausJson(alt),
        kanal: kanal,
        auftragsMerker: meta.beschattungMerker,
        auftraege: {for (final id in await Beschattungen.kennungen()) if (meta.beschattungErledigt(id)) id},
        sprueche: Stadtsprueche(
          helfen: l.altstadt_helfen,
          zeigen: l.altstadt_zeigen,
          gehen: l.altstadt_gehen,
          annehmen: l.altstadt_annehmen,
          spaeter: l.altstadt_spaeter,
          gehoertIhnen: l.altstadt_gehoert_ihnen,
          keineZeit: l.altstadt_keine_zeit,
          schach: l.schach_frage,
          schachWeiter: l.schach_frage_weiter,
          schachheft: l.schach_frage_heft,
          boule: l.boule_frage,
          bouleWeiter: l.boule_frage_weiter,
          abwinken: [l.altstadt_abwinken_1, l.altstadt_abwinken_2, l.altstadt_abwinken_3],
          fallAnnehmen: l.altstadt_fall_annehmen,
          fallFangAn: l.altstadt_fall_fang_an,
          fallGesehen: (du) => du ? l.altstadt_fall_gesehen_du('{zeit}') : l.altstadt_fall_gesehen('{zeit}'),
          fallWoWaren: (du) => du ? l.altstadt_fall_wo_du('{zeit}') : l.altstadt_fall_wo('{zeit}'),
          fallSieWaren: (du) => du ? l.altstadt_fall_sie_du : l.altstadt_fall_sie,
          fallSicher: (alles) => alles ? l.altstadt_fall_sicher : l.altstadt_fall_sicher_offen,
          fallJa: (du) => du ? l.altstadt_fall_ja_du : l.altstadt_fall_ja,
          fallNochNicht: l.altstadt_fall_nicht,
          fallSpurAuftrag: l.altstadt_fall_spur,
          fallZuHause: l.altstadt_fall_zuhause,
          fallWartet: l.altstadt_fall_wartet,
          und: l.altstadt_und,
        ),
        sichern: (s) => meta.sichereAltstadt(s.toJson()),
      );
      _stimmen.sprich('', _tagessatz(l, leben!));
      await _neueKarte();
    } catch (e, s) {
      debugPrint('Altstadt: $e\n$s');
      if (mounted) setState(() => _fehler = e);
    }
  }

  /// Baut die Straße für das Licht und das Wetter, die jetzt gelten.
  Future<void> _neueKarte({Object? bei, double? blick}) async {
    final PartyDaten daten = await Beschattungen.stadt(wetter: leben!.wetter, zeit: leben!.zeit);
    if (!mounted) return;
    final alt = _karte;
    setState(() {
      _karte = StadtKarte(daten, leben!, onTat: _tat, bei: bei, blick: blick)
        ..eigenesAussehen = detektivAussehen(context.read<MetaStore>())
        ..bewegungReduziert = MBewegung.ruhig(context)
        ..halte(true);
      _geladen = true;
    });
    if (alt != null) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(alt.dispose()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _frei) notizbuch();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte?.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _steht?.cancel();
    _zettelZeit?.cancel();
    _neuZeit?.cancel();
    _fokus.dispose();
    unawaited(_karte?.dispose());
    leben?.dispose();
    _stimmen.dispose();
    _losgehen.dispose();
    super.dispose();
  }

  /// Das Notizbuch, aufgeschlagen bei dem, was gerade verfolgt wird.
  void notizbuch() {
    _blatt = leben!.faelle.verfolgt ? Notizbuch.fallblatt : 0;
    auf(Auflagenart.notizbuch);
  }

  final _losgehen = ValueNotifier(0);

  /// Notizbuch zu und hin zu [wer].
  void _besuche(String wer) {
    leben!.besuche(wer);
    auf(Auflagenart.keine);
    WidgetsBinding.instance.addPostFrameCallback((_) => _losgehen.value++);
  }

  void auf(Auflagenart a) {
    if (!mounted) return;
    setState(() => auflage = a);
    if (a == Auflagenart.keine) _stimmen.still();
    _steht?.cancel();
    _steht = Timer(const Duration(milliseconds: 500), () => _steht = null);
    if (a != Auflagenart.keine) _karte?.hebeKamera(false);
    _karte?.halte(a != Auflagenart.keine);
    if (a == Auflagenart.keine) {
      _warDraussen = true;
      _karte?.enttarne();
      _fokus.requestFocus();
      _zeigeNeues();
    }
  }

  @override
  void sage(String text, {int sekunden = 6}) {
    if (!mounted) return;
    _zettelZeit?.cancel();
    setState(() => _zettel = text);
    _zettelZeit = Timer(Duration(seconds: sekunden), () {
      if (mounted) setState(() => _zettel = null);
    });
  }

  /// Eine Neuigkeit nach der anderen, jede ein paar Sekunden.
  void _zeigeNeues() {
    if (_neu != null || leben!.neuigkeiten.isEmpty || !_frei) return;
    setState(() => _neu = leben!.neuigkeiten.removeAt(0));
    Klang.instanz.spiele(_neu!.art == NeuigkeitArt.motiv ? 'karte' : 'erfolg', laut: 0.55);
    _neuZeit = Timer(const Duration(milliseconds: 3400), () {
      if (!mounted) return;
      setState(() => _neu = null);
      _zeigeNeues();
    });
  }

  // --- Was der Detektiv tut ------------------------------------------------------------

  void _tat(Stadttat t) {
    if (!_frei) return;
    switch (t) {
      case Anreden(:final wer):
        if (_karte!.istPassant(wer)) {
          final s = leben!.stadt.passanten;
          return rede(Gespraech([(wer: wer, text: s[(wer.hashCode + leben!.stand.tag * 5 + leben!.stand.zeit) % s.length], wenn: null)]));
        }
        if (leben!.besuch == wer) leben!.besuche(null);
        rede(leben!.sprich(wer));
      case Ansehen(:final was):
        _betrachte(was.name, leben!.ansehen(was), sitz: was.sitz, mehr: _mehrMit(was));
      case TierAnsehen(:final tier):
        final n = _tierBlick[tier.id] = (_tierBlick[tier.id] ?? leben!.stand.tag) + 1;
        _betrachte(tier.name, tier.texte[n % tier.texte.length]);
      case Aufheben(:final id):
        final f = leben!.hebAuf(id);
        Klang.instanz.spiele('blatt', laut: 0.6);
        _betrachte(f.name, f.text, dazu: L.of(context).altstadt_wem);
      case Nachsehen(:final gefallen, :final schritt, :final ort):
        Klang.instanz.spiele('schublade', laut: 0.4);
        rede(leben!.sieheNach(gefallen, schritt, ort));
      case Erledigen(:final gefallen, :final schritt):
        if (schritt.szene != null) {
          _griff = (szene: schritt.szene!, danach: () => leben!.weiter(gefallen));
          return auf(Auflagenart.handgriff);
        }
        rede(leben!.weiter(gefallen));
      case Spurensuche():
        _griff = (szene: leben!.faelle.spurSzene(), danach: leben!.faelle.spurGefunden);
        auf(Auflagenart.handgriff);
      case Magnetangeln(:final stelle):
        angle(stelle);
      case Boulekiste():
        spieleBoule();
      case Laternenblick():
        final k = leben!.kanal!, l = L.of(context), stufe = leben!.laternenstufe;
        _betrachte(l.kanal_laterne, k.laterne[stufe].text, dazu: stufe < k.laterne.length - 1 ? l.kanal_schrott_laterne(leben!.stand.kanal.schrott, k.laterne.last.ab) : null);
      case Heimgehen():
        auf(Auflagenart.buero);
    }
  }

  final Map<String, int> _tierBlick = {};

  void rede(Gespraech? g) {
    if (g == null) {
      _gespraech = null;
      _stimmen.still();
      return auf(Auflagenart.keine);
    }
    if (g.schach case final wer?) return spieleSchach(wer);
    if (g.boule case final wer?) return spieleBoule(wer);
    if (g.zeilen.isEmpty && g.antworten.isEmpty) return rede(g.danach?.call());
    _gespraech = g;
    _zeile = 0;
    _sprich();
    auf(Auflagenart.gespraech);
  }

  void _sprich() {
    final z = _gespraech!.zeilen.elementAtOrNull(_zeile);
    z == null ? _stimmen.still() : _stimmen.sprich(_wessen(z.wer), z.text);
  }

  /// Wer nur vorbeigeht, hat eine von vier Stimmen.
  String _wessen(String wer) => _karte?.istPassant(wer) ?? false ? 'passant_${_person(wer)?.$2.gender == 'w' ? 'w' : 'm'}${wer.hashCode % 2}' : wer;

  /// Zeigt, was man sich ansieht. Der Erzähler liest es vor.
  void _betrachte(String titel, String text, {String? dazu, bool sitz = false, Mehr? mehr}) {
    _tafel = (titel: titel, text: dazu == null ? text : '$text\n$dazu', sitz: sitz, mehr: mehr);
    _stimmen.sprich('', text);
    auf(Auflagenart.ansehen);
  }

  /// Manches kann man nicht nur ansehen.
  Mehr? _mehrMit(Sehenswertes was) => switch (was.id) {
    'kiosk' when leben!.planVon(Schachheft.kiosk) != null => (text: L.of(context).schach_ecke, icon: Icons.extension_rounded, tun: () => spieleSchach(Schachheft.kiosk), haupt: false),
    _ => null,
  };

  // --- Am Kanal ------------------------------------------------------------------------------

  Wurf? _wurf;
  Set<int> _oben = {};
  Fang? _fang;

  /// An der Leine: ein Blick ins Wasser, und wenn dort etwas liegt, geht der Magnet hinunter.
  void angle(int stelle) {
    final b = leben!, k = b.kanal!, l = L.of(context);
    if (b.ruhtStelle(stelle)) return _betrachte(l.kanal_leine, k.satz('leer'));
    _betrachte(
      l.kanal_leine,
      k.satz(b.stand.kanal.gefunden.isEmpty ? 'schild' : (b.kanalLeer ? 'fertig' : 'wieder')),
      mehr: (
        text: l.kanal_hinunter,
        icon: Icons.phishing_rounded,
        haupt: true,
        tun: () {
          _wurf = b.wirf(stelle, titel: l.kanal_titel, auftrag: l.kanal_auftrag);
          _oben = {};
          auf(Auflagenart.angeln);
        },
      ),
    );
  }

  /// Als wären die Funde [oben] schon heraufgeholt (Tests, Bilder).
  void fange(Set<int> oben) {
    _oben = oben;
    _holEin();
  }

  /// Schluss für diesmal; auch wer früher geht, behält, was schon oben ist.
  void _holEin() {
    if (_oben.isEmpty) return auf(Auflagenart.keine);
    final fang = _fang = leben!.verbuche(_wurf!, _oben);
    auf(Auflagenart.fang);
    unawaited(_stimmen.lies([for (final x in fang.funde) ('', x.text), if (fang.stufe case final s?) ('', s), if (fang.post case final p?) ('', p)]));
  }

  Widget _fangTafel(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), fang = _fang!, b = leben!;
    return _tafelRahmen(key: const ValueKey('fang'), breite: 640, [
      Text(l.kanal_fang, style: t.titel),
      const SizedBox(height: MMass.s12),
      for (final x in fang.funde)
        Padding(
          padding: const EdgeInsets.only(bottom: MMass.s16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImLicht(x.was, farbe: x.sache?.farbe, hoehe: 84),
              const SizedBox(width: MMass.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(x.name, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                    Text(x.text, style: t.text.copyWith(fontSize: 18, height: 1.4)),
                    if (x.sache != null) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: Text(l.kanal_fehlt_jemandem, style: t.text.copyWith(fontSize: 16, color: f.akzentHell))),
                  ],
                ),
              ),
            ],
          ),
        ),
      if (fang.schrott.isNotEmpty) ...[
        Row(
          children: [
            for (final s in fang.schrott) Padding(padding: const EdgeInsets.only(right: MMass.s8), child: ImLicht(s.was, hoehe: 44)),
            Expanded(
              child: Text(
                b.laternenstufe < 0 ? l.kanal_schrott(fang.schrott.length) : l.kanal_schrott_laterne(b.stand.kanal.schrott, b.kanal!.laterne.last.ab),
                style: t.text.copyWith(fontSize: 17),
              ),
            ),
          ],
        ),
        const SizedBox(height: MMass.s12),
      ],
      if (fang.stufe case final s?) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: Text(s, style: t.text.copyWith(fontSize: 18, height: 1.4, color: f.akzentHell))),
      if (fang.post case final p?) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: Vereinspost(titel: l.kanal_post, text: p)),
      MKnopf(
        key: const ValueKey('fang-weiter'),
        text: fang.kassette ? l.kanal_aufmachen : l.beschattung_weiter,
        breit: true,
        taste: 'E',
        onPressed: () => fang.kassette ? rede(b.kassettenblatt) : auf(Auflagenart.keine),
      ),
    ]);
  }

  String _amBrett = '';

  /// Setzt sich mit [wer] ans Schachbrett, bei Berta vor ihr Rätselheft.
  void spieleSchach(String wer) {
    _amBrett = wer;
    auf(Auflagenart.schach);
  }

  String? _aufDemKies;

  /// Auf den Bouleplatz, mit [wer] oder erst einmal zur Kiste mit den Kugeln.
  void spieleBoule([String? wer]) {
    _aufDemKies = wer;
    auf(Auflagenart.boule);
  }

  void _weiterReden() {
    final g = _gespraech!;
    if (_zeile + 1 < g.zeilen.length) {
      setState(() => _zeile++);
      return _sprich();
    }
    if (g.antworten.isEmpty) rede(g.danach?.call());
  }

  Future<void> _wechsle(VoidCallback was, {Object? bei}) async {
    final ort = _karte!.standort;
    auf(Auflagenart.blende);
    setState(() => _geladen = false);
    was();
    _stimmen.sprich('', _tagessatz(L.of(context), leben!));
    try {
      await _neueKarte(bei: bei ?? [ort.$1, ort.$2], blick: bei == null ? ort.$3 : null);
    } catch (e, s) {
      debugPrint('Altstadt: $e\n$s');
      if (mounted) setState(() => _fehler = e);
    }
  }

  void bleibSitzen() => unawaited(_wechsle(leben!.bleibSitzen));
  void schlafe() => unawaited(_wechsle(leben!.schlafe, bei: StadtKarte.tuer));

  @override
  void entwickelt(Aufnahme a) {
    final (:motive, :gefallen) = _karte!.letztes;
    if (motive.isNotEmpty) unawaited(_insAlbum(a, motive));
    if (gefallen.isNotEmpty) {
      unawaited(Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted || !_frei) return;
        final g = gefallen.first;
        if (leben!.stand.offen.containsKey(g.id)) rede(leben!.weiter(g));
      }));
    } else if (motive.isNotEmpty) {
      _zeigeNeues();
    }
  }

  static const _albumBreite = 280, _albumHoehe = 210;

  Future<void> _insAlbum(Aufnahme a, List<Motiv> motive) async {
    final bild = a.bild, meta = context.read<MetaStore>();
    if (bild == null) return;
    final auf = ui.PictureRecorder();
    Canvas(auf).drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      const Rect.fromLTWH(0, 0, 280, 210),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final klein = await auf.endRecording().toImage(_albumBreite, _albumHoehe);
    final roh = await klein.toByteData();
    klein.dispose();
    if (roh == null) return;
    final jpeg = base64Encode(alsJpeg(roh.buffer.asUint8List(), _albumBreite, _albumHoehe));
    for (final m in motive) {
      meta.altstadtbild(m.id, jpeg);
    }
  }

  void _verlasse() => context.canPop() ? context.pop() : context.go(Routes.beschattungen);

  void _zurueck() {
    if (_karte?.sucher ?? false) return _karte!.hebeKamera(false);
    switch (auflage) {
      case Auflagenart.keine:
        auf(Auflagenart.gehen);
      case Auflagenart.gespraech:
        // Mitten im Gespräch geht es weiter, sonst ginge ein Schritt verloren.
        if (_gespraech!.antworten.isEmpty || _zeile + 1 < _gespraech!.zeilen.length) _weiterReden();
      case Auflagenart.blende:
        // Vor dem ersten Schritt hinaus führt Zurück wieder weg, auch solange noch geladen wird.
        if (_fehler != null || !_warDraussen) {
          _verlasse();
        } else if (_geladen) {
          auf(Auflagenart.keine);
        }
      default:
        auf(Auflagenart.keine);
    }
  }

  static final _laufen = {LogicalKeyboardKey.keyW, LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyS, LogicalKeyboardKey.keyD};

  /// Läuft, solange die Auflage eben erst aufgegangen ist: Wer beim Laufen etwas anklickt und noch die Richtung wechselt,
  /// soll sie auch sehen.
  Timer? _steht;

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    // Von einem Schild oder einem Blumenkübel geht man einfach weiter, dafür braucht es keinen Knopf.
    if (auflage == Auflagenart.ansehen && e is KeyDownEvent && _laufen.contains(e.logicalKey) && _steht == null) {
      auf(Auflagenart.keine);
      return KeyEventResult.handled;
    }
    if (auflage == Auflagenart.gespraech && e is KeyDownEvent) {
      final nr = (e.character?.codeUnitAt(0) ?? 0) - 0x31, g = _gespraech!;
      if (nr < 0 || nr >= g.antworten.length || _zeile + 1 < g.zeilen.length) return KeyEventResult.ignored;
      rede(g.antworten[nr].wahl());
      return KeyEventResult.handled;
    }
    if (!_frei || e is KeyUpEvent) return KeyEventResult.ignored;
    if (_karte!.sucher) return sucherTaste(e);
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.keyL when Eingabe.fernbedienung.value && Weltkopf.zuDenKnoepfen():
        break;
      case LogicalKeyboardKey.keyC || LogicalKeyboardKey.keyL:
        kamera();
      case LogicalKeyboardKey.keyM || LogicalKeyboardKey.keyN || LogicalKeyboardKey.tab:
        notizbuch();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Aufbau ----------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'strasse',
    child: PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _zurueck();
      },
      child: KapitelMusik(
        akte: 'altstadt',
        szene: auflage == Auflagenart.gespraech ? Kapitelszene.gespraech : Kapitelszene.erkunden,
        kapitel: leben?.lage,
        tag: leben?.zeit == 'tag',
        child: Builder(builder: _seite),
      ),
    ),
  );

  Widget _seite(BuildContext context) {
    final f = MFarben.von(context), k = _karte;
    final rand = MediaQuery.paddingOf(context), quer = MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      backgroundColor: f.grund,
      body: Focus(
        onKeyEvent: _taste,
        canRequestFocus: false,
        child: Stack(
          children: [
            if (k != null) ...[
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: k.anzeige,
                  builder: (context, _, _) => RepaintBoundary(
                    key: bildRand,
                    child: GameView(
                      key: ObjectKey(k),
                      session: k,
                      fokus: _fokus,
                      steuerung: _frei && !k.sucher,
                      verdeckt: !_frei,
                      sichtRand: quer
                          ? SzenenRand(oben: rand.top + Weltkopf.hoehe(context), unten: rand.bottom + 16, links: rand.left + 24, rechts: rand.right + (Weltkopf.amPc(context) ? 24 : 120))
                          : SzenenRand(oben: rand.top + 72, unten: rand.bottom + 200),
                      umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                      ersteSchritte: true,
                      losgehen: _losgehen,
                      vorhang: MLadevorhang(akte: _stadtbild.$1, bild: _stadtbild.$2, text: _frei ? L.of(context).beschattung_laedt : null),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: ListenableBuilder(
                  listenable: Listenable.merge([k.anzeige, leben]),
                  builder: (context, _) => !_frei ? const SizedBox.shrink() : (k.sucher ? sucherBild(context) : _leiste(context)),
                ),
              ),
              if (_frei) untertitel(context),
              abzug(context),
              blitz,
            ],
            if (_neu case final n? when _frei) _neuigkeit(context, n),
            if (auflage != Auflagenart.keine) Positioned.fill(child: _auflage(context)),
          ],
        ),
      ),
    );
  }

  Widget _leiste(BuildContext context) {
    final l = L.of(context), amPc = Weltkopf.amPc(context), b = leben!;
    final offen = b.offene.length + (b.faelle.fall == null ? 0 : 1), zahl = offen == 0 ? null : offen;
    return Stack(
      children: [
        Weltkopf(
          hinaus: l.altstadt_verlassen,
          onHinaus: _zurueck,
          zettel: _zettel != null
              ? KopfZettel([_zettel!], key: ValueKey(_zettel))
              : b.besuch != null
              ? KopfZettel([l.altstadt_besuch(Fallbuch.gebeugt(b.stadt.leute[b.besuch]!.name))], key: const ValueKey('besuch'), onTap: notizbuch)
              : b.faelle.verfolgt
              ? _Fallzeile(b, onTap: notizbuch)
              : b.verfolgt == null
              ? null
              : _Auftragszeile(b, onTap: notizbuch),
          rechts: [
            TagSchild(b),
            if (amPc) ...[
              KopfKnopf(key: const ValueKey('kamera'), icon: Icons.photo_camera_rounded, text: l.beschattung_kamera, taste: 'C', pad: 'X', onTap: kamera),
              KopfKnopf(key: const ValueKey('notizbuch'), icon: Icons.menu_book_rounded, text: l.altstadt_notizbuch, zahl: zahl, taste: 'N', pad: 'Y', onTap: notizbuch),
            ],
          ],
        ),
        if (!amPc) ...[
          Positioned(
            right: 24 + 10,
            bottom: 24 + 88 + MMass.s16,
            child: SafeArea(child: RundKnopf(key: const ValueKey('kamera'), icon: Icons.photo_camera_rounded, text: l.beschattung_kamera, gross: true, onTap: kamera)),
          ),
          Positioned(
            right: 24 + 88 + MMass.s16,
            bottom: 24 + 10,
            child: SafeArea(child: RundKnopf(key: const ValueKey('notizbuch'), icon: Icons.menu_book_rounded, text: l.altstadt_notizbuch, gross: true, zahl: zahl, onTap: notizbuch)),
          ),
        ],
      ],
    );
  }

  Widget _neuigkeit(BuildContext context, Neuigkeit n) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final (icon, kopf) = switch (n.art) {
      NeuigkeitArt.motiv => (Icons.photo_library_rounded, l.altstadt_neu_motiv),
      NeuigkeitArt.gefallen => (Icons.volunteer_activism_rounded, l.altstadt_neu_gefallen),
      NeuigkeitArt.sache => (Icons.assignment_return_rounded, l.altstadt_neu_sache),
      NeuigkeitArt.kleid => (Icons.checkroom_rounded, l.altstadt_neu_kleid),
      NeuigkeitArt.bekannt => (Icons.favorite_rounded, l.altstadt_neu_bekannt),
      NeuigkeitArt.klient => (Icons.door_front_door_rounded, l.altstadt_fall_neu),
      NeuigkeitArt.fall => (Icons.verified_rounded, l.altstadt_fall_geloest),
      NeuigkeitArt.ruf => (Icons.military_tech_rounded, l.altstadt_fall_ruf),
    };
    return Positioned(
      top: MediaQuery.paddingOf(context).top + Weltkopf.hoehe(context) + 8,
      left: MMass.s16,
      right: MMass.s16,
      child: IgnorePointer(
        child: Center(
          child: TweenAnimationBuilder<double>(
            key: ValueKey(n),
            tween: Tween(begin: 0, end: 1),
            duration: MBewegung.normal(context),
            curve: Curves.easeOutBack,
            builder: (context, k, kind) => Opacity(
              opacity: k.clamp(0, 1),
              child: Transform.scale(scale: 0.9 + 0.1 * k, child: kind),
            ),
            child: Semantics(
              liveRegion: true,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 460),
                padding: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: MMass.s12),
                decoration: BoxDecoration(color: Color.alphaBlend(f.flaeche.withValues(alpha: 0.96), f.grund), borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: f.akzent, width: 2)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: f.akzentHell, size: 30),
                    const SizedBox(width: MMass.s12),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(kopf, style: t.leise),
                          Text(n.titel, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                          if (n.text.isNotEmpty) Text(n.text, style: t.text.copyWith(fontSize: 16, height: 1.35)),
                          if (n.art == NeuigkeitArt.fall) Fallsterne(leben!.stand.geloest.last.sterne),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Auflagen ----------------------------------------------------------------------------

  Widget _auflage(BuildContext context) => switch (auflage) {
    Auflagenart.blende => _blende(context),
    Auflagenart.gespraech => _gespraechsTafel(context),
    Auflagenart.ansehen => _ansehTafel(context),
    Auflagenart.buero => _buero(context),
    Auflagenart.gehen => _gehen(context),
    Auflagenart.notizbuch => Notizbuch(leben: leben!, blatt: _blatt, onZu: () => auf(Auflagenart.keine), onHin: _besuche),
    Auflagenart.handgriff => ColoredBox(
      color: MFarben.von(context).grund,
      child: HandgriffSzene(
        szene: _griff!.szene,
        onFertig: (e) => e.geschafft ? rede(_griff!.danach()) : auf(Auflagenart.keine),
        onAbgeben: () => rede(_griff!.danach()),
        onZurueck: () => auf(Auflagenart.keine),
      ),
    ),
    Auflagenart.schach => Schachspiel(leben: leben!, wer: _amBrett, stimmen: _stimmen, onZu: () => auf(Auflagenart.keine)),
    Auflagenart.boule => Boulespiel(leben: leben!, wer: _aufDemKies, stimmen: _stimmen, ich: _karte!.detektivAussehen ?? const LookDef(), onZu: () => auf(Auflagenart.keine)),
    Auflagenart.angeln => ColoredBox(
      color: MFarben.von(context).grund,
      child: HandgriffSzene(szene: _wurf!.szene, onStand: (s) => _oben = {...(s as List).cast<int>()}, onFertig: (_) => _holEin(), onZurueck: _holEin),
    ),
    Auflagenart.fang => _fangTafel(context),
    Auflagenart.keine => const SizedBox.shrink(),
  };

  Widget _tafelRahmen(List<Widget> inhalt, {required Key key, bool unten = false, double breite = 560}) => ColoredBox(
    color: const Color(0x4D000000),
    child: Auflage(
      key: key,
      unten: unten,
      breite: breite,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: inhalt),
    ),
  );

  /// Akte und Nummer des Szenenbilds zur Tageszeit, für das Titelbild und bis die Straße steht.
  (String, int) get _stadtbild => switch (leben?.stand.zeit ?? 0) {
    0 => ('altstadt', 1),
    2 => ('strasse', 4),
    _ => ('strasse', 1),
  };

  String _tagessatz(L l, Stadtleben b) => switch (b.stand.zeit) {
    0 when b.stand.tag == 0 && b.stand.erledigt.isEmpty && b.stand.gehoert.isEmpty => l.altstadt_willkommen,
    0 => b.heute.satz,
    1 => l.altstadt_es_daemmert,
    _ => l.altstadt_es_wird_nacht,
  };

  /// Morgens und wenn sich das Licht ändert: der Tag groß wie ein Filmtitel vor der Stadt, das Wetter, ein Satz.
  Widget _blende(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = leben;
    final groesse = MediaQuery.sizeOf(context), breit = groesse.width >= 700 && groesse.height >= 420;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: f.grund, child: Kulissenbild(akte: _stadtbild.$1, bild: _stadtbild.$2)),
        // Links und unten liegt die Schrift, dort ist es dunkel. Rechts oben bleibt die Stadt zu sehen.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: breit ? Alignment.centerLeft : Alignment.bottomCenter,
              end: breit ? Alignment.centerRight : Alignment.topCenter,
              colors: [f.grund.withValues(alpha: 0.96), f.grund.withValues(alpha: 0.82), f.grund.withValues(alpha: 0.22)],
              stops: const [0, 0.42, 1],
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomLeft,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(breit ? 54 : MMass.s24, MMass.s24, MMass.s24, breit ? 54 : MMass.s32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_fehler != null) ...[
                      Text(l.beschattung_fehler, style: t.text),
                      const SizedBox(height: MMass.s16),
                      MKnopf(text: l.common_back, onPressed: _verlasse),
                    ] else if (b == null)
                      Text(l.beschattung_laedt, style: t.leise)
                    else ...[
                      const MSignalstrich(),
                      const SizedBox(height: MMass.s12),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(wetterbild(b.wetter, b.zeit), size: 30, color: f.akzentHell),
                          const SizedBox(width: MMass.s8),
                          Flexible(child: Text(zeitname(l, b.stand.zeit), style: t.zwischentitel.copyWith(color: f.akzentHell))),
                        ],
                      ),
                      Semantics(header: true, child: MGanzeWorte(b.heute.name, minimum: 34, stil: t.titel.copyWith(fontSize: breit ? 104 : 60, height: 1.02))),
                      const SizedBox(height: MMass.s12),
                      Text(
                        _tagessatz(l, b),
                        style: t.text.copyWith(fontSize: breit ? 21 : 19, height: 1.45),
                      ),
                      const SizedBox(height: MMass.s24),
                      _geladen
                          ? MLaufstart(
                              onLos: () => auf(Auflagenart.keine),
                              child: MFokusFang(child: MKnopf(key: const ValueKey('los'), text: l.altstadt_hinaus, icon: Icons.directions_walk_rounded, taste: 'E', onPressed: () => auf(Auflagenart.keine))),
                            )
                          : Text(l.beschattung_laedt, style: t.leise),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Aussehen und Name von jemandem im Gespräch.
  (String, LookDef)? _person(String wer) {
    final m = leben!.stadt.leute[wer];
    if (m != null) return (leben!.kennt(wer) ? m.name : m.beruf, m.look);
    final s = _karte!.welt.suspectById[wer];
    return s == null ? null : (s.name.resolve(), s.look);
  }

  Widget _gespraechsTafel(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), g = _gespraech!;
    final Zeile? z = g.zeilen.isEmpty ? null : g.zeilen[_zeile];
    final fertig = _zeile + 1 >= g.zeilen.length;
    // Im Bild bleibt, wer zuletzt sprach, auch wenn der Detektiv antwortet.
    String? wer;
    for (final x in g.zeilen.take(_zeile + 1)) {
      if (_person(x.wer) != null) wer = x.wer;
    }
    wer ??= g.zeilen.map((x) => x.wer).where((w) => _person(w) != null).firstOrNull ?? _letzter;
    _letzter = wer;
    final person = wer == null ? null : _person(wer);
    final name = z == null || z.wer.isEmpty ? null : (z.wer == 'ich' ? l.beschattung_du : _person(z.wer)?.$1);
    final groesse = MediaQuery.sizeOf(context), schmal = groesse.width < 560, flach = groesse.height < 480, waehlt = fertig && g.antworten.isNotEmpty;
    final zeile = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (name != null) Text(name, style: t.zwischentitel.copyWith(color: z!.wer == 'ich' ? f.papier : f.akzentHell)),
        const SizedBox(height: MMass.s4),
        if (z != null)
          Semantics(
            liveRegion: true,
            child: Text(
              z.text,
              key: ValueKey(z),
              style: MRohSchrift.erzaehler.copyWith(
                color: name == null ? f.papierLeise : f.papier,
                fontSize: schmal ? 18 : 22,
                height: 1.38,
                fontStyle: name == null ? MKlareSchrift.kursive : FontStyle.normal,
              ),
            ),
          ),
        if (fertig && g.schatten != null) ...[const SizedBox(height: MMass.s12), Align(alignment: Alignment.centerLeft, child: Schattenriss(g.schatten!, groesse: schmal ? 132 : 170, leben: leben!))],
      ],
    );
    return Gespraechsbuehne(
      gegenueber: person?.$2,
      wer: wer,
      ich: _karte!.detektivAussehen ?? const LookDef(),
      dran: z?.wer == 'ich' ? Redner.ich : (z != null && z.wer.isNotEmpty ? Redner.er : Redner.niemand),
      waehlt: waehlt,
      spricht: (_stimmen, () => z != null && _stimmen.redet(_wessen(z.wer), z.text)),
      fokus: (identityHashCode(g), fertig),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: waehlt ? null : _weiterReden,
            child: ConstrainedBox(constraints: BoxConstraints(minHeight: flach ? 58 : (schmal ? 104 : 124)), child: zeile),
          ),
          const SizedBox(height: MMass.s16),
          if (!fertig || g.antworten.isEmpty)
            MKnopf(key: const ValueKey('gespraech-weiter'), text: l.beschattung_weiter, icon: Icons.chevron_right_rounded, taste: 'E', onPressed: _weiterReden)
          else
            // Quer auf dem Handy stehen je zwei Antworten nebeneinander, sonst bliebe kein Platz für die Gesichter.
            for (var i = 0; i < g.antworten.length; i += flach ? 2 : 1)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : MMass.s8),
                child: Row(
                  children: [
                    Expanded(child: _antwort(g.antworten[i], i)),
                    if (flach && i + 1 < g.antworten.length) ...[const SizedBox(width: MMass.s8), Expanded(child: _antwort(g.antworten[i + 1], i + 1))],
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _antwort(Antwort a, int i) => Row(
    children: [
      if (a.sache case final s?) Padding(padding: const EdgeInsets.only(right: MMass.s8), child: ImLicht(s.was, farbe: s.farbe, hoehe: 46)),
      Expanded(
        child: MKnopf(key: ValueKey('antwort-$i'), text: a.text, breit: true, ganzeWorte: true, art: a.leise ? MKnopfArt.zweit : MKnopfArt.haupt, taste: Eingabe.pad.value ? null : '${i + 1}', onPressed: () => rede(a.wahl())),
      ),
    ],
  );

  String? _letzter;

  Widget _ansehTafel(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context);
    final (:titel, :text, :sitz, :mehr) = _tafel!;
    return _tafelRahmen(key: ValueKey(('ansehen', titel, text)), unten: true, [
      Text(titel, style: t.zwischentitel.copyWith(color: MFarben.von(context).akzentHell)),
      const SizedBox(height: MMass.s8),
      Text(text, style: t.text.copyWith(fontSize: 19, height: 1.45)),
      const SizedBox(height: MMass.s16),
      if (sitz) ...[
        MKnopf(key: const ValueKey('aufstehen'), text: l.altstadt_aufstehen, breit: true, onPressed: () => auf(Auflagenart.keine)),
        const SizedBox(height: MMass.s8),
        MKnopf(
          key: const ValueKey('sitzen'),
          text: [l.altstadt_bis_daemmerung, l.altstadt_bis_abend, l.altstadt_bis_morgen][leben!.stand.zeit],
          icon: Icons.hourglass_bottom_rounded,
          art: MKnopfArt.zweit,
          breit: true,
          onPressed: leben!.stand.zeit == 2 ? schlafe : bleibSitzen,
        ),
      ] else ...[
        if (mehr != null) ...[
          MKnopf(key: const ValueKey('ansehen-mehr'), text: mehr.text, icon: mehr.icon, breit: true, art: mehr.haupt ? MKnopfArt.haupt : MKnopfArt.zweit, taste: mehr.haupt ? 'E' : null, onPressed: mehr.tun),
          const SizedBox(height: MMass.s8),
        ],
        MKnopf(text: l.beschattung_weiter, breit: true, art: mehr?.haupt ?? false ? MKnopfArt.leise : MKnopfArt.haupt, taste: mehr?.haupt ?? false ? null : 'E', onPressed: () => auf(Auflagenart.keine)),
      ],
    ]);
  }

  Widget _buero(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), b = leben!;
    return _tafelRahmen(key: const ValueKey('buero'), [
      Text(l.altstadt_detektei, style: t.titel),
      const SizedBox(height: MMass.s8),
      Text(l.altstadt_buero_text, style: t.text.copyWith(fontSize: 18, height: 1.45)),
      const SizedBox(height: MMass.s16),
      if (b.faelle.wartetJemand) ...[_klient(context), const SizedBox(height: MMass.s16)],
      for (final (i, k) in [
        // Tagsüber steht das Weitergehen vorn: Wer nur kurz hineinschaut, soll
        // mit der Eingabetaste nicht den ganzen Tag verschlafen.
        if (b.stand.zeit < 2) ...[
          MKnopf(key: const ValueKey('weiterbummeln'), text: l.altstadt_weiterbummeln, icon: Icons.directions_walk_rounded, art: b.faelle.wartetJemand ? MKnopfArt.zweit : MKnopfArt.haupt, breit: true, onPressed: () => auf(Auflagenart.keine)),
          MKnopf(text: b.stand.zeit == 0 ? l.altstadt_bis_daemmerung : l.altstadt_bis_abend, icon: Icons.hourglass_bottom_rounded, art: MKnopfArt.zweit, breit: true, onPressed: () => unawaited(_wechsle(leben!.bleibSitzen, bei: StadtKarte.tuer))),
        ],
        MKnopf(key: const ValueKey('schlafen'), text: l.altstadt_bis_morgen, icon: Icons.bedtime_rounded, art: b.stand.zeit < 2 || b.faelle.wartetJemand ? MKnopfArt.zweit : MKnopfArt.haupt, breit: true, onPressed: schlafe),
        if (b.stand.zeit >= 2) MKnopf(key: const ValueKey('weiterbummeln'), text: l.altstadt_weiterbummeln, art: MKnopfArt.leise, breit: true, onPressed: () => auf(Auflagenart.keine)),
      ].indexed) ...[if (i > 0) const SizedBox(height: MMass.s8), k],
      if (b.stand.kleider.isNotEmpty) ...[
        const SizedBox(height: MMass.s20),
        Text(l.altstadt_garderobe, style: t.zwischentitel),
        const SizedBox(height: MMass.s8),
        Garderobe(leben: b),
      ],
    ]);
  }

  /// Wer in der Detektei mit einem kleinen Fall wartet.
  Widget _klient(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), a = leben!.faelle.angebot, m = leben!.stadt.leute[a.klient]!;
    return Container(
      padding: const EdgeInsets.all(MMass.s12),
      decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: f.akzent, width: 2)),
      child: Row(
        children: [
          ExcludeSemantics(child: Portrait(look: m.look, size: 76, circle: true)),
          const SizedBox(width: MMass.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(leben!.stadt.vorfaelle[a.vorfall]!.titel, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                Text(l.altstadt_fall_klient(m.name), style: t.text.copyWith(fontSize: 17, height: 1.35)),
                const SizedBox(height: MMass.s8),
                MKnopf(key: const ValueKey('fall-anhoeren'), text: l.altstadt_fall_anhoeren, icon: Icons.hearing_rounded, onPressed: () => rede(leben!.faelle.hoereAn())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gehen(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context);
    return _tafelRahmen(key: const ValueKey('gehen'), [
      Text(l.altstadt_gehen_frage, style: t.text.copyWith(fontSize: 18, height: 1.45)),
      const SizedBox(height: MMass.s16),
      MKnopf(text: l.altstadt_weiterbummeln, breit: true, onPressed: () => auf(Auflagenart.keine)),
      const SizedBox(height: MMass.s12),
      MKnopf(key: const ValueKey('verlassen'), text: l.altstadt_verlassen, art: MKnopfArt.zweit, breit: true, onPressed: _verlasse),
    ]);
  }
}

/// Der verfolgte Gefallen: was zu tun ist, und wann, wenn es jetzt nicht geht.
class _Auftragszeile extends StatelessWidget {
  const _Auftragszeile(this.leben, {required this.onTap});
  final Stadtleben leben;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = leben.schrittVon(leben.verfolgt!)!;
    return _Kopfzeile(leben, text: s.text, wann: leben.wannGeht(s), onTap: onTap);
  }
}

/// Der kleine Fall: wen man als Nächstes fragt oder wo man sucht.
class _Fallzeile extends StatelessWidget {
  const _Fallzeile(this.leben, {required this.onTap});
  final Stadtleben leben;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), n = leben.faelle.naechster, von = n?.hinweis.von;
    return _Kopfzeile(
      leben,
      text: n == null
          ? l.altstadt_fall_wer
          : von == null
          ? l.altstadt_fall_suche(leben.faelle.vorfall.ortsname)
          : l.altstadt_fall_frag(Fallbuch.gebeugt(leben.stadt.leute[von]!.name)),
      wann: n?.wann,
      onTap: onTap,
    );
  }
}

class _Kopfzeile extends StatelessWidget {
  const _Kopfzeile(this.leben, {required this.text, required this.wann, required this.onTap});
  final Stadtleben leben;
  final String text;
  final ({int tage, int zeit})? wann;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final w = wann;
    return KopfZettel(
      [text],
      key: const ValueKey('auftragszeile'),
      dazu: w != null && (w.tage > 0 || w.zeit != leben.stand.zeit) ? L.of(context).altstadt_wieder(wannText(L.of(context), leben, w)) : null,
      onTap: onTap,
    );
  }
}
