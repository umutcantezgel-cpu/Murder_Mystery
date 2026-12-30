// Bildwerkstatt: „Der Auftakt“, der Weg durch den Regen vor dem ersten Kapitel. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/auftakt_test.dart   →  build/bild/auftakt_<groesse>_<x>.png
//   GROESSE=1536x864,390x844   WO=22,148,303,455 (wo auf der Straße du stehst)   SPRACHE=en   WAS=weg (nur der ganze Ablauf)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/auftakt/auftakt.dart';
import 'package:mordakte/geschichte/auftakt/fussgaenger.dart';
import 'package:mordakte/geschichte/auftakt/strasse.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  final u = Platform.environment;
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  for (final groesse in u['WAS'] == 'weg' ? const <String>[] : (u['GROESSE'] ?? '1536x864,390x844').split(',')) {
    for (final wo in (u['WO'] ?? '40,150,303,452').split(',')) {
      testWidgets('Auftakt $groesse $wo', (t) async {
        final [b, h] = [for (final z in groesse.split('x')) double.parse(z)];
        final rahmen = GlobalKey();
        t.view.physicalSize = Size(b, h) * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final stand = Strassenstand(), bis = double.parse(wo);
        for (var i = 0; i < 4000 && stand.x < bis - 0.2; i++) {
          stand.vor(1 / 60, geht: true, bis: bis + 30);
          if (stand.x > bis) break;
        }
        await t.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: rahmen,
              child: CustomPaint(size: Size.infinite, painter: Strassenmaler(stand, figur: Fussgaenger(detektivAussehen(MetaStore.memory())), faden: const Color(0xFFD5162F), boden: b > 900 ? 0.68 : 0.58)),
            ),
          ),
        );
        await t.runAsync(() async {
          final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: b > 900 ? 1 : 1.3);
          final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/auftakt_${groesse}_$wo.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(daten!.buffer.asUint8List());
        });
      });
    }
  }

  // Der ganze Ablauf, wie man ihn spielt.
  for (final groesse in (u['GROESSE'] ?? '1536x864,390x844').split(',')) {
    testWidgets('Ablauf $groesse', (t) async {
      final [b, h] = [for (final z in groesse.split('x')) double.parse(z)];
      final rahmen = GlobalKey(), spr = u['SPRACHE'] ?? 'de';
      t.view.physicalSize = Size(b, h) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      sprache.value = spr;
      Auftakt.an = true;
      addTearDown(() => Auftakt.an = false);
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
      var fertig = false;
      Future<void> knips(String was) => t.runAsync(() async {
        final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: b > 900 ? 1 : 1.3);
        final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/auftakt_${groesse}_$was.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(daten!.buffer.asUint8List());
      });
      Future<void> warte(double s) async {
        for (var i = 0; i < s * 30; i++) {
          await t.pump(const Duration(microseconds: 33333));
        }
      }

      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: Locale(spr),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: RepaintBoundary(
            key: rahmen,
            child: Scaffold(
              body: AkteThema(akte: '', child: Builder(builder: (context) => Auftakt(kapitel: g.kapitel, look: detektivAussehen(MetaStore.memory()), onFertig: () => fertig = true, onRaus: () {}))),
            ),
          ),
        ),
      );
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await warte(1);
      await knips('a_start');
      await t.tap(find.byKey(const ValueKey('auftakt-los')));
      await warte(15);
      await knips('b_brief');
      await t.tap(find.byKey(const ValueKey('auftakt-brief')));
      await warte(0.9);
      await knips('c_auf');
      await warte(0.7);
      await knips('d_heraus');
      await warte(3);
      await knips('e_schreibt');
      await warte(12);
      await knips('f_ganz');
      await t.tap(find.byKey(const ValueKey('auftakt-ein')));
      await warte(14);
      await knips('g_tuer');
      await t.tap(find.byKey(const ValueKey('auftakt-laeuten')));
      await warte(0.6);
      await knips('h_laeutet');
      await t.tap(find.byKey(const ValueKey('auftakt-laeuten')));
      await warte(4.5);
      await knips('i_kommt');
      await warte(3);
      await t.tap(find.byKey(const ValueKey('auftakt-ein')));
      await warte(1.4);
      await knips('j_offen');
      await warte(3.2);
      await knips('k_titel');
      await warte(8);
      expect(fertig, isTrue);
    });
  }
}
