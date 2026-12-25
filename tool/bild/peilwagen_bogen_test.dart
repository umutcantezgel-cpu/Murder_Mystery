// Bildwerkstatt: „Der Peilwagen“ auf Handy und PC. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   GERAET=handy SPRACHE=en NUR=uebersicht,vor,fahrt,ziel,tuer,urteil,ende,chor NACHT=5 flutter test --no-pub tool/bild/peilwagen_bogen_test.dart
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
import 'package:mordakte/peilwagen/fahrt.dart';
import 'package:mordakte/peilwagen/karte.dart';
import 'package:mordakte/peilwagen/lose.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/peilwagen/nacht_seite.dart';
import 'package:mordakte/peilwagen/peilwagen_seite.dart';
import 'package:mordakte/peilwagen/stadt.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'klein': Size(360, 640), 'quer': Size(844, 390), 'pc': Size(1600, 900), 'laptop': Size(1280, 720)};

void main() {
  final geraet = Platform.environment['GERAET']?.split(',') ?? const ['handy', 'pc'];
  final nur = Platform.environment['NUR']?.split(',') ?? const ['uebersicht', 'vor', 'fahrt', 'ziel', 'tuer', 'urteil', 'ende'];
  final nr = int.parse(Platform.environment['NACHT'] ?? '1');
  final sprache = Platform.environment['SPRACHE'] ?? 'de';
  late Peilbuch buch;

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    buch = await Peilbuch.laden();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (!geraet.contains(name)) continue;
    testWidgets(name, (t) async {
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      final meta = MetaStore.memory(), rahmen = GlobalKey();
      final stand = int.parse(Platform.environment['STAND'] ?? '6');
      for (var i = 1; i <= stand; i++) {
        meta.merkePeilung(PeilwagenSeite.kennung(i), const [3, 4, 2][i % 3], buch.naechte[i - 1].wahl ? Urteil.values[i % 3].name : null);
      }
      Future<void> zeige(Widget seite) => t.pumpWidget(
        ChangeNotifierProvider.value(
          value: meta,
          child: RepaintBoundary(
            key: rahmen,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildMordakteTheme(),
              locale: Locale(sprache),
              localizationsDelegates: L.localizationsDelegates,
              supportedLocales: L.supportedLocales,
              home: AkteThema(akte: 'peilwagen', child: seite),
            ),
          ),
        ),
      );
      Future<void> bild(String wort) async {
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 120));
        }
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: groesse.width > 1000 ? 1 : 2);
          File('build/bild/peilwagen/${name}_${nr}_$wort${sprache == 'de' ? '' : '_$sprache'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        });
      }

      Future<void> druecke(String k) async {
        await t.tap(find.byKey(ValueKey(k)), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 60));
      }

      if (nur.contains('uebersicht')) {
        await zeige(PeilwagenSeite(zurueck: '/'));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await bild('uebersicht');
        await t.drag(find.byType(Scrollable).first, Offset(0, -groesse.height * 0.8));
        await bild('uebersicht2');
      }
      final n = nr == 0 ? LoseNacht.lose(buch, 7, 2).nacht : buch.naechte[nr - 1];
      await zeige(NachtSeite(key: UniqueKey(), buch: buch, nacht: n, stimme: Kapitelstimme.stumm('peilwagen'), kennung: 'x', onWeiter: () {}, onZu: () {}));
      if (nur.contains('vor')) await bild('vor');
      if (n.szene('vor').isNotEmpty) await druecke('peil-skip');
      if (nur.contains('fahrt')) await bild('fahrt');
      Fahrt f() => t.widget<Karte>(find.byType(Karte)).fahrt;
      final weg = n.freunde.isNotEmpty || !n.tuer ? null : Loesung.alle(buch.stadt, n, n.gesucht.first).first;
      if (weg != null) {
        final (a, b) = weg.ecken;
        if (n.suchen case final w?) f().stelleWelle(w.toDouble());
        for (final e in [a, b]) {
          f()
            ..fahre(e)
            ..stelle(f().richtungVon(n.gesucht.first));
          await t.pump(const Duration(milliseconds: 1400));
          await druecke('peil-strich');
        }
        await t.pump(const Duration(seconds: 12));
        final k = t.widget<Karte>(find.byType(Karte));
        k.onZiel!(HausZiel(buch.stadt.haeuser[n.gesucht.first.hausBei(f().minute)]!));
        if (nur.contains('ziel')) await bild('ziel');
        f().erstGehoert = true;
        await druecke('peil-tat');
      } else if (n.freunde.isNotEmpty) {
        for (final x in n.freunde) {
          f().stelle(richtung(f().standort, buch.stadt.zeichen[x.zeichen]!.ort));
          if (x == n.freunde[2] && nur.contains('ziel')) await bild('freund');
          await druecke('peil-strich');
        }
        await druecke('peil-skip');
        t.widget<Karte>(find.byType(Karte)).onZiel!(HausZiel(buch.stadt.haeuser['keiner']!));
        if (nur.contains('ziel')) await bild('ziel');
        await druecke('peil-tat');
      }
      if (nur.contains('tuer')) {
        await bild('tuer');
        await druecke('peil-weiter');
        await bild('tuer2');
      }
      if (find.byKey(const ValueKey('peil-skip')).evaluate().isNotEmpty) await druecke('peil-skip');
      if (nur.contains('chor')) {
        await t.pump(const Duration(seconds: 22));
        await bild('chor');
      }
      if (nur.contains('urteil') && find.byKey(const ValueKey('urteil-genehmigt')).evaluate().isNotEmpty) await bild('urteil');
      if (nur.contains('ende') && find.byKey(const ValueKey('urteil-genehmigt')).evaluate().isNotEmpty) {
        await druecke('urteil-genehmigt');
        await druecke('peil-skip');
        await druecke('peil-skip');
        await bild('ende');
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 30));
    });
  }
}
