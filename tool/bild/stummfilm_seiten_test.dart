// Zeigt die Seiten von „Kurbel und Klavier“: NUR=uebersicht,rede,tisch,ende GERAET=pc,hoch,quer ABEND=1 STAND=3 SPRACHE=en
//   flutter test --no-pub tool/bild/stummfilm_seiten_test.dart  →  build/stummfilm/seiten/
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stummfilm/abend_seite.dart';
import 'package:mordakte/stummfilm/eigenfilm.dart';
import 'package:mordakte/stummfilm/geschickt.dart';
import 'package:mordakte/stummfilm/gespraech.dart';
import 'package:mordakte/stummfilm/klebetisch_seite.dart';
import 'package:mordakte/stummfilm/kino_seite.dart';
import 'package:mordakte/stummfilm/leuchttisch_seite.dart';
import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/programm.dart';
import 'package:mordakte/stummfilm/vorstellung.dart';
import 'package:provider/provider.dart';

import '../../test/schriften.dart';

const _geraete = {'pc': Size(1280, 720), 'hoch': Size(390, 844), 'quer': Size(844, 390)};

void main() {
  final u = Platform.environment, nur = u['NUR']?.split(','), geraet = u['GERAET']?.split(',') ?? _geraete.keys.toList(), nr = int.parse(u['ABEND'] ?? '1'), sprache = u['SPRACHE'] ?? 'de';
  late Kinoprogramm p;
  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${u['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    String t(String n) => File('content/stummfilm/$n.txt').readAsStringSync();
    p = Kinoprogramm.aus(t('saal'), t('noten'), t('reste'), [for (var i = 1; i <= Kinoprogramm.anzahl; i++) t('$i'.padLeft(2, '0'))]);
  });
  for (final MapEntry(key: name, value: g) in _geraete.entries) {
    if (!geraet.contains(name)) continue;
    for (final was in const ['uebersicht', 'rede', 'tisch', 'ende', 'kleben', 'geschickt']) {
      if (nur != null && !nur.contains(was)) continue;
      testWidgets('$name $was', (t) async {
        final dpr = g.width > 1000 ? 1.0 : 2.0;
        t.view
          ..physicalSize = g * dpr
          ..devicePixelRatio = dpr;
        addTearDown(t.view.reset);
        final key = GlobalKey(), meta = MetaStore.memory();
        for (var i = 1; i <= int.parse(u['STAND'] ?? '3'); i++) {
          meta.kino.merkeFilm('$i', 1 + i % 3);
          meta.kino.merkeAbend(i);
        }
        Future<void> zeige(Widget seite) => t.pumpWidget(ChangeNotifierProvider.value(
              value: meta,
              child: RepaintBoundary(key: key, child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'stummfilm', child: seite))),
            ));
        Future<void> bild(String wort) async {
          final img = await t.runAsync(() => (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: dpr));
          final b = await t.runAsync(() => img!.toByteData(format: ui.ImageByteFormat.png));
          File('build/stummfilm/seiten/${name}_${was}_$wort.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(b!.buffer.asUint8List());
        }

        final a = p.abende[nr - 1];
        switch (was) {
          case 'uebersicht':
            await zeige(KinoSeite(programm: p, zurueck: '/'));
            for (var i = 0; i < 40; i++) {
              await t.pump(const Duration(milliseconds: 30));
            }
            await bild('oben');
            await t.drag(find.byType(Scrollable).first, const Offset(0, -700));
            await t.pump(const Duration(milliseconds: 500));
            await bild('unten');
          case 'rede':
            for (final (i, r) in {'davor': a.davor, 'danach': a.danach, 'schluss': a.schluss}.entries.indexed) {
              await zeige(Scaffold(body: Gespraech(key: ValueKey(i), reden: r.value, worte: p.worte, stimme: Kapitelstimme.stumm('x'), titel: i == 0 ? a.titel.text : null, unter: '1. Abend', onFertig: () {})));
              await t.pump(const Duration(milliseconds: 700));
              await bild('${r.key}_1');
              for (var k = 2; k <= (i == 0 ? 4 : 2); k++) {
                await t.tap(find.byKey(const ValueKey('kino-weiter')));
                await t.pump(const Duration(milliseconds: 200));
                await t.pump(const Duration(milliseconds: 500));
                await bild('${r.key}_$k');
              }
            }
          case 'tisch':
            await zeige(LeuchttischSeite(abend: a, onFertig: (_) {}, onZu: () {}));
            await t.pump(const Duration(milliseconds: 100));
            final s = t.state<LeuchttischSeiteState>(find.byType(LeuchttischSeite));
            await t.tap(find.byKey(ValueKey('tisch-bild-${a.tisch!.schnitt}')));
            await t.pump(const Duration(milliseconds: 100));
            await bild('1');
            s.schneide();
            await t.pump(const Duration(milliseconds: 100));
            await bild('2');
            s.lege(s.richtigesStueck);
            for (var i = 0; i < 30; i++) {
              await t.pump(const Duration(milliseconds: 190));
            }
            await bild('3');
          case 'ende':
            final v = Vorstellung(szenen: a.film, blaetter: p.blaetter, stufe: Stufe.alle[1], stumm: true)..zeugnis.addAll([(a.film[0].pult[0], 0.9), (a.film[1].pult[1], 0.4), (a.film[2].pult[0], 0.7), (a.film.last.pult[0], 0.5)]);
            await zeige(Scaffold(backgroundColor: const Color(0xFF120605), body: Filmende(v: v, worte: p.worte, blaetter: p.blaetter, onNochmal: () {}, onWeiter: () {})));
            await t.pump(const Duration(milliseconds: 100));
            await bild('');
          case 'kleben':
            final f = Eigenfilm.wuerfle(p, bis: 3, samen: nr);
            f.stuecke[1]
              ..farbe = 6
              ..gang = 3;
            meta.kino.merkeEigenen(Eigenfilm.wuerfle(p, bis: 3, samen: 77).code);
            await zeige(KlebetischSeite(programm: p, bis: 3, film: f, onVorfuehren: (_) {}, onZu: () {}));
            for (var i = 0; i < 60; i++) {
              await t.pump(const Duration(milliseconds: 30));
            }
            await bild('oben');
            await t.tap(find.byKey(const ValueKey('kleben-blatt-0')));
            await t.pump(const Duration(milliseconds: 100));
            await t.pump(const Duration(milliseconds: 500));
            await bild('musik');
            await t.tap(find.byKey(ValueKey('blatt-${f.stuecke.first.blatt}')));
            await t.pump(const Duration(milliseconds: 500));
            await t.drag(find.byType(Scrollable).first, const Offset(0, -620));
            await t.pump(const Duration(milliseconds: 500));
            await bild('unten');
          case 'geschickt':
            final f = Eigenfilm.wuerfle(p, bis: 3, samen: nr);
            await zeige(KinoSeite(programm: p, film: f.code, von: 'Alwine', zurueck: '/'));
            await t.pump(const Duration(milliseconds: 300));
            await bild('ansage');
            await t.tap(find.byKey(const ValueKey('fremd-los')));
            await t.pump(const Duration(milliseconds: 300));
            await bild('pult');
            final szenen = f.szenen(p), v = Vorstellung(szenen: szenen, blaetter: p.blaetter, stufe: Stufe.alle[1], stumm: true)..zeugnis.addAll([(f.stuecke[0].blatt, 0.9), (szenen[1].pult.firstWhere((b) => b != f.stuecke[1].blatt), 0.6), (f.stuecke[2].blatt, 0.95)]);
            await zeige(Scaffold(backgroundColor: const Color(0xFF120605), body: Fremdende(v: v, film: f, gemeint: f.gemeint(p), blaetter: p.blaetter, onNochmal: () {}, selbst: true, onWeiter: () {})));
            await t.pump(const Duration(milliseconds: 100));
            await bild('ende');
        }
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      });
    }
  }
}
