// Bildwerkstatt: „Gerecht geteilt“ und „Was fehlt?“ aus dem bunten Abend. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/kleine_nummern_test.dart   →  build/bild/kleine_<was>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummern/fehlt.dart';
import 'package:mordakte/bunterabend/nummern/teilen.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/stil.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey();

void main() {
  setUpAll(echteSchriften);

  Future<void> bild(WidgetTester t, String was) => t.runAsync(() async {
    final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
    final png = await b.toByteData(format: ui.ImageByteFormat.png);
    File('build/bild/kleine_$was.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    b.dispose();
  });

  Future<void> zeige(WidgetTester t, Widget kind, Size groesse) async {
    t.view.physicalSize = groesse * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      key: _rahmen,
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: AkteThema(akte: 'bunterabend', child: Builder(builder: (context) => Scaffold(backgroundColor: MFarben.von(context).grund, body: kind)))),
    ));
    await t.pump();
  }

  testWidgets('Alle Tortenformen', (t) async {
    final torten = [for (final f in Tortenform.values) for (var n = 0, saat = 0; n < 2; saat++) if (Torte(saat) case final x when x.form == f && (++n > 0)) x];
    await zeige(t, GridView.count(crossAxisCount: 6, children: [for (final x in torten) Padding(padding: const EdgeInsets.all(4), child: Schnittbild(torte: x, schnitte: const []))]), const Size(1080, 560));
    await bild(t, 'torten');
  });

  testWidgets('Ein Schnitt', (t) async {
    await zeige(t, Tortenschnitt(torte: Torte(4), fertig: false, onAntwort: (_) {}), const Size(360, 420));
    final r = t.getRect(find.byKey(const ValueKey('teilen-torte')));
    final g = await t.startGesture(r.center + Offset(-r.width * 0.1, -r.height * 0.42));
    for (var i = 0; i < 8; i++) {
      await g.moveBy(Offset(r.width * 0.02, r.height * 0.09));
    }
    await t.pump();
    await bild(t, 'schnitt_1');
    await g.up();
    await t.pump();
    await t.pump(const Duration(milliseconds: 180));
    await bild(t, 'schnitt_2');
    await t.pump(const Duration(milliseconds: 900));
    await t.pump(const Duration(milliseconds: 100));
    await bild(t, 'schnitt_3');
    await zeige(t, Schnittbild(torte: Torte(4), schnitte: [for (final (i, f) in [Colors.red, Colors.blue, Colors.green, Colors.orange].indexed) (f, Torte(4).packe((winkel: 0.4 * i - 0.5, stelle: 0.08 * i - 0.1)))]), const Size(360, 420));
    await bild(t, 'schnitt_alle');
  });

  for (final (name, groesse) in [('hoch', const Size(360, 480)), ('breit', const Size(800, 520))]) {
    testWidgets('Der Requisitentisch $name', (t) async {
      await zeige(t, Requisitenspiel(tisch: Requisitentisch(7, stufe: 3), fertig: false, onAntwort: (_) {}), groesse);
      await bild(t, 'tisch_${name}_0');
      await t.tap(find.byKey(const ValueKey('fehlt-los')));
      final s = t.state<RequisitenspielState>(find.byType(Requisitenspiel));
      for (var r = 0; r < 3; r++) {
        for (var i = 0; i < 9; i++) {
          await t.pump(const Duration(milliseconds: 100));
          if (i == 2 && r == 0) await bild(t, 'tisch_${name}_auf');
        }
        await t.pump(const Duration(seconds: 2));
        if (r != 1) await bild(t, 'tisch_${name}_${r}_vorher');
        for (var i = 0; i < 200 && s.fehlt == null; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        for (var i = 0; i < 5; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        final weg = s.fehlt!, falsch = s.widget.tisch.auftritte[r].wahl.firstWhere((x) => x != weg);
        await t.tap(find.byKey(ValueKey('fehlt-wahl-$falsch')));
        await t.pump();
        if (r != 1) await bild(t, 'tisch_${name}_${r}_wahl');
        await t.tap(find.byKey(ValueKey('fehlt-wahl-$weg')));
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        if (r != 1) await bild(t, 'tisch_${name}_${r}_da');
        for (var i = 0; i < 14; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }
    });
  }
}
