// Gemeinsames für die Store-Bilder (store_bild_test.dart) und den Film (store_film_test.dart): baut die
// App oder eins ihrer Fenster in der Größe eines Geräts auf und führt sie bis zu einem Motiv.
// Nie den Täter zeigen: keine Auflösung, kein Finale, kein letztes Kapitel.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/fenster.dart' show NotizbuchFenster;
import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/verhoer.dart';
import 'package:mordakte/ermittlung/wand.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/geschichte/kartei.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/raetsel_szene.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/party/skript.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/ermittlung/kapitel_test.dart' show spiele;
import '../../test/schriften.dart';

/// Karten fürs erste Verhör in Ravensmoor, die nichts verraten; die Stiefel widerlegen den gelogenen Satz.
const verhoerHand = ['f_buch', 'f_kopfweh', 'f_glaeser', 'f_ahnen', 'f_tagesplan', 'f_senftoepfe', 'f_soldaten', 'f_stiefel', 'f_uhr_nach'];

class StoreKapitel {
  StoreKapitel(this.geladen);
  final GeladenesKapitel geladen;

  Kapitel get kapitel => geladen.kapitel;
  PartyDaten get daten => geladen.daten;
  ErmittlungsStand stand() => ErmittlungsStand(kapitel, mitgebracht: geladen.mitgebracht);

  Sprecher sprecher(String wer) {
    for (final n in kapitel.neue) {
      if (n.id == wer) return (name: n.name, rolle: n.titel, look: LookDef.fromJson(n.look));
    }
    final s = daten.szenario.suspectById[daten.npcKennung[wer] ?? wer]!;
    return (name: s.name.resolve(), rolle: s.role.resolve(), look: s.look);
  }
}

/// Schriften, Sprache und Symbole; einmal vor allen Motiven.
Future<void> werkbankEinrichten(String sprache) async {
  SharedPreferences.setMockInitialValues({});
  app.sprache.value = sprache;
  await ladeSchriften();
  final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
}

/// Ein Gerät mit [faktor] Pixeln je Punkt, das die App in einem Motiv zeigt.
class Werkbank {
  Werkbank(this.t, this.sprache, {required Size groesse, required this.faktor, double oben = 0, double unten = 0, this.huelle}) {
    // Was ein früheres Motiv noch lud, kommt in dessen Zeit nie mehr an.
    rootBundle.clear();
    t.view
      ..physicalSize = groesse * faktor
      ..devicePixelRatio = faktor
      ..padding = FakeViewPadding(top: oben * faktor, bottom: unten * faktor)
      ..viewPadding = FakeViewPadding(top: oben * faktor, bottom: unten * faktor);
    addTearDown(t.view.reset);
  }
  final WidgetTester t;
  final double faktor;
  final String sprache;
  final rahmen = GlobalKey();

  /// Was noch über das Bild gehört, etwa die Zeilen im Steam-Trailer.
  final Widget Function(Widget kind)? huelle;
  Widget _eingerahmt(Widget kind) => RepaintBoundary(key: rahmen, child: huelle?.call(kind) ?? kind);
  final meta = MetaStore.memory()..name = 'Ben';

  Future<ui.Image> foto() => (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: faktor);

  /// Räumt ab und meldet, was unterwegs schiefging.
  Future<void> fertig(String name) async {
    for (Object? f = t.takeException(); f != null; f = t.takeException()) {
      debugPrint('$name: $f ${f is Error ? f.stackTrace : ''}');
    }
    await t.pumpWidget(const SizedBox.shrink());
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(seconds: 1));
    }
  }

  Future<StoreKapitel> kapitel(String id) async => StoreKapitel((await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(id, mitgenommen: const {})))!);

  /// Lässt echte Zeit (Laden) und Spielzeit laufen.
  Future<void> warte([int mal = 8]) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 250));
    }
  }

  /// Wartet auf langsamen Rechnern, bis etwas geladen ist.
  Future<void> bis(Finder f) async {
    for (var i = 0; i < 200 && f.evaluate().isEmpty; i++) {
      await warte(1);
    }
  }

  Future<void> laufe(Duration dauer) async {
    for (var ms = 0; ms < dauer.inMilliseconds; ms += 25) {
      await t.pump(const Duration(milliseconds: 25));
    }
  }

  /// Die ganze App auf einer ihrer Seiten.
  Future<void> seite(String ort, {Future<void> Function(MetaStore meta)? vorher}) async {
    final state = AppState(meta: meta, scenarios: const {});
    addTearDown(state.dispose);
    await t.runAsync(() async {
      await AktenKatalog.laden();
      await Geschichte.laden();
      await kartenBereit(meta);
      await vorher?.call(meta);
      await t.pumpWidget(_eingerahmt(MordakteApp(app: state, initialLocation: ort)));
    });
    await warte(14);
  }

  Future<void> zeige(Widget kind, {int dauer = 8}) async {
    await t.pumpWidget(_eingerahmt(
      ChangeNotifierProvider<MetaStore>.value(
        value: meta,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: kind),
      ),
    ));
    await warte(dauer);
  }

  /// Ein Fenster der Ermittlung vor dem Raum seiner Akte.
  Future<void> fenster(StoreKapitel k, WidgetBuilder bauer) => zeige(AkteThema(
        akte: k.kapitel.akte,
        child: Builder(
          builder: (context) => Scaffold(body: Stack(fit: StackFit.expand, children: [Kulissenbild(akte: k.kapitel.akte, bild: 2), bauer(context)])),
        ),
      ));

  /// Das erste Verhör eines Kapitels mit diesen Karten in der [hand], die letzte liegt vorn. Zurück kommt, wie lange der gelogene Satz dauert.
  Future<Duration> verhoer(String id, {List<String> hand = const []}) async {
    final k = await kapitel(id);
    final v = k.kapitel.verhoere.first, stand = k.stand()..uebernimm(hand);
    for (final f in hand) {
      stand.gelesen(f);
    }
    await fenster(k, (_) => VerhoerFenster(stand: stand, leute: k.sprecher, onBeleg: (_, _) {}, verhoer: v, sprecher: k.sprecher(v.person), onNachhaken: (_) {}, onWidersprechen: (_) {}, onZu: () {}));
    final b = v.runden.first.behauptungen;
    return Kapitelstimme.lesezeit(b.firstWhere((x) => x.bricht.isNotEmpty).text);
  }

  /// Dasselbe Verhör mit Karten in der Hand ([fakten], die erste liegt links). Schlägt eine auf den Satz, folgt der Moment, in dem er kippt.
  Future<void> verhoerSpiel(String id, List<String> fakten) async {
    final k = await kapitel(id);
    final v = k.kapitel.verhoere.first;
    final stand = k.stand()..uebernimm(fakten.reversed);
    final beleg = ValueNotifier<String?>(null);
    await fenster(
      k,
      (_) => ValueListenableBuilder(
        valueListenable: beleg,
        builder: (_, id, _) => Stack(
          fit: StackFit.expand,
          children: [
            VerhoerFenster(stand: stand, leute: k.sprecher, onBeleg: (_, id) => beleg.value = id, verhoer: v, sprecher: k.sprecher(v.person), onNachhaken: (_) {}, onWidersprechen: (_) {}, onZu: () {}),
            if (id != null)
              WiderlegtMoment(satz: v.runden.first.behauptungen.firstWhere((x) => x.bricht.isNotEmpty).text, beleg: stand.fakt(id)!, sprecher: k.sprecher(v.person), onFertig: () {}),
          ],
        ),
      ),
    );
  }

  Finder get gelogen => find.byKey(const ValueKey('satz-1'));

  TestGesture? _karte;
  Offset _von = Offset.zero;

  /// Zieht eine Karte aus der Hand auf den gelogenen Satz: bei [weit] 0 greift der Finger zu, bei 1 schwebt sie über ihm.
  Future<void> zieheBeweis(String fakt, double weit) async {
    if (_karte == null) {
      _von = t.getTopLeft(find.byKey(ValueKey('karte-$fakt'))) + const Offset(64, 3);
      _karte = await t.startGesture(_von);
    }
    // Erst nach oben, sonst blättert der Finger die Hand zur Seite.
    final satz = t.getRect(gelogen), nach = Offset(math.min(satz.right - 92, satz.center.dx + 120), satz.bottom + 5);
    await _karte!.moveTo(Offset(_von.dx + (nach.dx - _von.dx) * weit * weit, _von.dy + (nach.dy - _von.dy) * weit));
  }

  Future<void> lasseBeweisLos() async => _karte?.up();

  /// Der Augenblick, in dem ein Beweisstück den Satz widerlegt; beginnt, wenn das Ergebnis auf `true` steht.
  Future<ValueNotifier<bool>> widerlegt(String id) async {
    final k = await kapitel(id);
    final v = k.kapitel.verhoere.first;
    final b = v.runden.first.behauptungen.firstWhere((x) => x.bricht.isNotEmpty);
    final los = ValueNotifier(false);
    await fenster(
      k,
      (_) => ValueListenableBuilder(
        valueListenable: los,
        builder: (_, an, _) => an ? WiderlegtMoment(satz: b.text, beleg: k.stand().fakt(b.bricht.first)!, sprecher: k.sprecher(v.person), onFertig: () {}) : const SizedBox.shrink(),
      ),
    );
    return los;
  }

  /// Der Finger, der an der Fallwand den Faden hält; losgelassen rastet er ein.
  TestGesture? faden;

  /// Die Fallwand eines Kapitels, kurz bevor der Faden von [von] nach [bis] einrastet. Im Bild steht [mitte], [ohne] lässt weg, was zu viel verrät.
  Future<void> wand(String id, String von, String bis, {required String mitte, double blick = 0.8, Set<String> ohne = const {}}) async {
    final k = await kapitel(id);
    final ganz = k.stand();
    spiele(ganz);
    final offen = k.kapitel.schluesse.firstWhere((x) => x.aus.containsAll({von, bis}));
    final s = k.stand()..uebernimm([for (final f in ganz.notizbuch) if (!offen.gibt.contains(f.id) && !ohne.contains(f.id)) f.id]);
    for (final x in k.kapitel.schluesse) {
      if (!x.gibt.any(offen.gibt.contains)) s.verbinde(x.aus);
    }
    for (final f in s.notizbuch) {
      s.gelesen(f.id);
    }
    await fenster(k, (_) => NotizbuchFenster(stand: s, sprecher: k.sprecher, merk: WandMerk()..blick = (Matrix4.identity()..scaleByDouble(blick, blick, blick, 1)), onZu: () {}, onErtrag: (_) {}));
    await warte(4);
    final wand = t.state<FallwandState>(find.byType(Fallwand));
    wand.zeige(mitte);
    await laufe(const Duration(milliseconds: 700));
    final finger = faden = await t.startGesture(wand.nadel(von));
    await finger.moveTo(wand.nadel(bis) + const Offset(30, 40));
    await finger.moveTo(wand.nadel(bis) + const Offset(6, 10));
    await laufe(const Duration(milliseconds: 600));
  }

  /// Das Rätsel [art] eines Kapitels, das [nr]-te davon.
  Future<void> raetsel(String id, RaetselArt art, [int nr = 0]) async {
    final k = await kapitel(id);
    final r = k.kapitel.raetselVon.values.where((r) => r.art == art).elementAt(nr);
    await fenster(k, (_) => HandgriffSzene(szene: raetselSzene(r.art.name, r.daten) ?? r.daten['szene']! as Map<String, Object?>, daten: k.daten, onZurueck: () {}, onFertig: (_) {}));
  }

  /// Die Karte eines Kapitels, sobald der Vorspann vorbei ist.
  Future<void> karte(String id, {double zoom = 1}) async {
    MordakteGame.debugInitialZoom = zoom;
    await seite(Routes.ermittlungVon(id));
    await weiter();
  }

  /// Ein Krimi-Abend, vorgespielt bis zu einem Abschnitt.
  Future<void> abend(PartyDev dev) async {
    await t.runAsync(() => PartyDaten.laden(rootBundle, fall: dev.fall));
    await zeige(PartySeite(dev: dev));
    await bis(find.byType(PartyAblauf));
    await warte(12);
  }

  /// Die Übersicht der langen Geschichte, gelöst bis vor das Kapitel [bis].
  Future<void> geschichte(String teil, {required String bis}) => _mitten(Routes.geschichteTeil(teil), bis);

  /// Die Karteikarte von [person] aus der Akte [reihe], mit den Gesprächen vor dem Kapitel [bis].
  Future<void> kartei(String reihe, String person, {required String bis}) async {
    // Vorab geladen: Was die Uhr eines Motivs holt, käme im nächsten nie an.
    await _mitten('${Routes.geschichteKartei}?reihe=$reihe', bis, dazu: (meta) => Kartei.laden(meta, reihe));
    final karte = find.byKey(ValueKey('person-$person'));
    for (var i = 0; i < 20 && karte.evaluate().isEmpty; i++) {
      await warte(4);
    }
    await t.ensureVisible(karte);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(karte);
    await warte(12);
  }

  Future<void> _mitten(String ort, String bis, {Future<void> Function(MetaStore meta)? dazu}) => seite(ort, vorher: (meta) async {
    final v = await Ermittlungen.verzeichnis();
    for (final k in v.kapitel.takeWhile((k) => k != bis)) {
      meta.schliesseErmittlung(k, sterne: 1 + k.length % 3, minuten: 48);
    }
    await dazu?.call(meta);
  });

  /// Tippt sich durch laufende Szenen, bis die Karte frei liegt.
  Future<void> weiter() async {
    final tippen = find.byKey(const ValueKey('szene-tippen'));
    for (var i = 0; i < 60 && tippen.evaluate().isNotEmpty; i++) {
      await t.tap(tippen.last, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 400));
    }
    await warte(12);
  }
}

/// Drei Leute im selben Kapitel; zwei davon spielen ohne Oberfläche mit.
/// Zurück kommen die beiden und der Platz, an dem der Detektiv steht.
Future<({Ermittlungsrunde mira, Ermittlungsrunde ole, double x, double y, String? raum})> zuDritt(Werkbank w, String id) async {
  final t = w.t;
  final mira = const Gesicht(weich: true, haut: 3, haar: 1, frisur: 'lang', schal: false).look(mantel: '#7A3B4E', hut: 'none');
  final ole = const Gesicht(haut: 1, haar: 4, frisur: 'locken', brille: true, schal: false).look(mantel: '#3F6B4E', hut: 'none');
  final k = await w.kapitel(id);
  late final PhoenixAttrappe relais;
  late final Ermittlungsrunde ben, m, o;
  await t.runAsync(() async {
    relais = await PhoenixAttrappe.starten();
    final relay = RundenAblage.relayZumPruefen = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    await (await RundenAblage.laden()).oeffnen('Ben', detektivAussehen(w.meta));
    ben = Ermittlungsrunde.laufend.value!;
    Future<Ermittlungsrunde> dazu(String name, LookDef look) async {
      final runde = Ermittlungsrunde(await Gruppe.beitreten(ben.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, look)), name: name, look: look);
      for (var i = 0; i < 50 && ben.gruppe.klopfendeJetzt.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      ben.gruppe.aufnehmen(ben.gruppe.klopfendeJetzt.first.id);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      return runde;
    }

    m = await dazu('Mira', mira);
    o = await dazu('Ole', ole);
  });
  ben.beginne(RundenKapitel(id: id, lauf: 'store', mitgenommen: const {}, merker: const {}));
  await w.warte();
  final staende = [
    for (final r in [m, o])
      () {
        final s = k.stand()..merke('m_vorspann');
        r.verbinde(s);
        return s;
      }(),
  ];
  await w.zeige(ErmittlungSeite(kapitel: id));
  await w.weiter();
  final graph = k.daten.kanon.graph;
  final (wx, wy) = (switch (graph.orte[k.kapitel.start.ort]) { final o? => (o.x, o.y), null => (k.kapitel.start.x, k.kapitel.start.y) });
  final raum = graph.raumAn(wx, wy)?.id;
  m.bewegt(wx - 1.8, wy + 1.2, 1, raum);
  o
    ..bewegt(wx + 1.6, wy + 0.4, 3, raum)
    ..tut('notizbuch');
  await w.warte(10);
  staende.last.untersuche(staende.last.stellen.first);
  await w.warte(3);
  m.rufe(Zuruf.luegt);
  await w.warte(3);
  addTearDown(() async {
    for (final r in [ben, m, o]) {
      await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
    }
    await relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
  });
  return (mira: m, ole: o, x: wx, y: wy, raum: raum);
}
