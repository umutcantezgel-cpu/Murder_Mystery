// Bildwerkstatt: „Gemeinsam ermitteln“ auf Handy und PC, mit einem echten zweiten
// Gerät an einem Relais auf diesem Rechner. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   GERAET=handy SPRACHE=en flutter test tool/bild/gemeinsam_bogen_test.dart  →  build/bild/gemeinsam/
// Mit VERHOER=1 geht es gleich ins erste Verhör, in dem die anderen Karten hochhalten.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/teile.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'pc': Size(1600, 900)};

void main() {
  final geraet = Platform.environment['GERAET']?.split(',');
  final sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    HttpOverrides.global = null;
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (geraet != null && !geraet.contains(name)) continue;
    testWidgets(name, (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      final rahmen = GlobalKey();
      final meta = MetaStore.memory()..name = 'Ben';
      var nr = 0;

      Future<void> warte([int mal = 6]) async {
        for (var i = 0; i < mal; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 250));
        }
      }

      Future<void> zeige(Widget seite) async {
        await t.pumpWidget(RepaintBoundary(
          key: rahmen,
          child: ChangeNotifierProvider<MetaStore>.value(
            value: meta,
            child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
          ),
        ));
        await warte();
      }

      Future<void> bild(String seite) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/gemeinsam/${name}_${sprache}_${(++nr).toString().padLeft(2, '0')}_$seite.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
        for (Object? f = t.takeException(); f != null; f = t.takeException()) {
          debugPrint('$name $seite: $f');
        }
      }

      const mira = LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'female');
      const ole = LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'male');
      late PhoenixAttrappe relais;
      late RelayParameter relay;
      late RundenAblage ablage;
      late GeladenesKapitel g;
      await t.runAsync(() async {
        relais = await PhoenixAttrappe.starten();
        relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
        RundenAblage.relayZumPruefen = relay;
        ablage = await RundenAblage.laden();
        g = await (await Ermittlungen.verzeichnis()).lade('geschichte_03', mitgenommen: const {});
      });

      await zeige(const GemeinsamSeite());
      await bild('eingang');

      await t.runAsync(() => ablage.oeffnen('Ben', const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'male')));
      final ben = Ermittlungsrunde.laufend.value!;
      await warte();
      await bild('allein');
      late Ermittlungsrunde m, o;
      await t.runAsync(() async {
        m = Ermittlungsrunde(await Gruppe.beitreten(ben.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Mira', mira)), name: 'Mira', look: mira);
        for (var i = 0; i < 50 && ben.gruppe.klopfendeJetzt.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
      });
      await warte();
      await bild('klopft');
      ben.gruppe.aufnehmen(ben.gruppe.klopfendeJetzt.first.id);
      await t.runAsync(() async {
        o = Ermittlungsrunde(await Gruppe.beitreten(ben.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Ole', ole)), name: 'Ole', look: ole);
        for (var i = 0; i < 50 && ben.gruppe.klopfendeJetzt.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
      });
      ben.gruppe.aufnehmen(ben.gruppe.klopfendeJetzt.first.id);
      await warte();
      await bild('lobby');

      // Das Kapitel läuft bei allen dreien; Mira und Ole spielen ohne Oberfläche mit.
      final k = g.kapitel;
      ben.beginne(RundenKapitel(id: k.id, lauf: 'lauf1', mitgenommen: const {}, merker: const {}));
      await warte();
      ErmittlungsStand dazu(Ermittlungsrunde r) {
        final s = ErmittlungsStand(k, mitgebracht: g.mitgebracht)..merke('m_vorspann');
        r.verbinde(s);
        return s;
      }

      final (sm, so) = (dazu(m), dazu(o));
      await zeige(const ErmittlungSeite(kapitel: 'geschichte_03'));
      await bild('titel');
      final tippen = find.byKey(const ValueKey('szene-tippen'));
      await t.tap(tippen.last, warnIfMissed: false);
      await warte();
      await bild('vorspann');
      for (var i = 0; i < 40 && tippen.evaluate().isNotEmpty; i++) {
        await t.tap(tippen.last, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 400));
      }
      await warte(10);
      await bild('karte');

      Future<void> weg() async {
        for (var i = 0; i < 40 && tippen.evaluate().isNotEmpty; i++) {
          await t.tap(tippen.last, warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 400));
        }
        await warte();
      }

      Future<void> schluss() async {
        await t.pumpWidget(const SizedBox.shrink());
        await t.runAsync(() async {
          for (final r in [ben, m, o]) {
            await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
          }
          await relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
        });
        await t.pump(const Duration(seconds: 5));
      }

      if (Platform.environment['VERHOER'] != null) {
        final v = k.verhoere.first, karte = t.widget<GameView>(find.byType(GameView)).session as ErmittlungsKarte;
        // Nur was das Verhör braucht, sonst steht gleich eine Entscheidung an.
        v.wenn.where((w) => !w.startsWith('!')).forEach(sm.merke);
        for (final r in v.runden) {
          for (final b in r.behauptungen) {
            b.bricht.forEach(sm.merke);
          }
        }
        await warte(10);
        await weg();
        karte.versetze(karte.stand.personen[v.person]!);
        karte.onZiel(person: v.person);
        await warte();
        await weg();
        await bild('verhoer_vorher');
        await t.tap(find.byIcon(Icons.gavel_rounded).first, warnIfMissed: false);
        await warte();
        await weg();
        final satz = v.runden.first.behauptungen.indexWhere((b) => b.bricht.isNotEmpty);
        final beleg = v.runden.first.behauptungen[satz].bricht.firstWhere(sm.weiss);
        for (final r in [m, o]) {
          r
            ..bewegt(1, 1, 0, karte.raumHier)
            ..tut('verhoer:${v.id}');
        }
        await warte(3);
        await bild('verhoer_dabei');
        m.halte(beleg, satz);
        o.halte(sm.notizbuch.firstWhere((f) => f.id != beleg).id);
        await warte(4);
        await bild('verhoer_karten');
        await t.tap(find.byKey(ValueKey('nimm-$beleg')), warnIfMissed: false);
        await warte(2);
        await bild('verhoer_genommen');
        sm.widersprich(v, satz, beleg);
        await warte(4);
        await bild('verhoer_mira');
        return schluss();
      }

      // Mira steht beim Detektiv und fragt jemanden im Raum.
      final person = k.personen.keys.firstWhere((p) => sm.themen(p).isNotEmpty);
      final graph = g.daten.kanon.graph;
      final platz = sm.personen[person]!;
      final (px, py) = switch (graph.orte[platz.ort]) { final o? => (o.x, o.y), null => (platz.x, platz.y) };
      final (wx, wy) = (switch (graph.orte[k.start.ort]) { final o? => (o.x, o.y), null => (k.start.x, k.start.y) });
      m
        ..bewegt(px + 1, py, 0, graph.raumAn(wx, wy)?.id)
        ..tut('gespraech:$person');
      o
        ..bewegt(wx + 1.6, wy + 0.4, 3, graph.raumAn(wx, wy)?.id)
        ..tut('notizbuch');
      await warte(8);
      await bild('strip');
      sm.gruesse(person);
      sm.frage(sm.themen(person).first);
      final stelle = so.stellen.first;
      so.untersuche(stelle);
      await warte(3);
      await bild('mithoeren');
      await t.tap(tippen.last, warnIfMissed: false);
      await warte(3);
      await bild('mithoeren2');
      await weg();
      so.untersuche(so.stellen[1]);
      await warte(3);
      await bild('zettel');
      m.rufe(Zuruf.luegt);
      await warte(3);
      await bild('zuruf');
      await warte(16);
      await t.tap(find.byType(RundenLeiste), warnIfMissed: false);
      await warte();
      await bild('runde');

      // Eine Entscheidung zu dritt.
      await t.tap(find.byType(ZuKnopf).last, warnIfMissed: false);
      final e = k.ereignisse.firstWhere((e) => e.wahl != null);
      sm.geschieht(e);
      so.geschieht(e);
      m
        ..frage(e)
        ..stimme(e, e.wahl!.optionen.first)
        ..tut('wahl');
      o.frage(e);
      await warte();
      await bild('ereignis');
      await weg();
      await bild('wahl');
      await t.tap(find.byKey(ValueKey('entscheidung-${e.wahl!.optionen.last.id}')));
      await warte(3);
      await bild('wahl_fehlt');
      o.stimme(e, e.wahl!.optionen.last);
      await warte(3);
      await bild('wahl_uneinig');
      await t.tap(find.byType(MKnopf).last, warnIfMissed: false);
      await warte(6);
      await bild('wahl_wurf');
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await warte(14);
      await bild('entschieden');
      await schluss();
    });
  }
}
