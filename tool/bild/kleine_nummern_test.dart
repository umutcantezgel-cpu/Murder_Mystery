// Bildwerkstatt: „Gerecht geteilt“ und „Was fehlt?“ aus dem bunten Abend. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/kleine_nummern_test.dart   →  build/bild/kleine_<was>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/zeichen.dart' show stiftfarben;
import 'package:mordakte/bunterabend/applaus.dart';
import 'package:mordakte/bunterabend/monokel.dart';
import 'package:mordakte/bunterabend/nummern/applaus.dart';
import 'package:mordakte/bunterabend/nummern/fehlt.dart';
import 'package:mordakte/bunterabend/nummern/monokel.dart';
import 'package:mordakte/bunterabend/nummern/teilen.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/stil.dart';

import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/bunterabend/kleine_hilfe.dart';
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
    await t.pump(const Duration(milliseconds: 500));
    await bild(t, 'schnitt_2');
    await t.pump(const Duration(milliseconds: 1300));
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

  for (final (name, groesse) in [('hoch', const Size(360, 470)), ('breit', const Size(800, 560))]) {
    testWidgets('Das Monokel $name', (t) async {
      await zeige(t, Monokelspiel(key: UniqueKey(), saat: 4, fertig: false, onAntwort: (_) {}), groesse);
      await bild(t, 'monokel_${name}_0');
      final r = t.getRect(find.byKey(const ValueKey('monokel-spiegel')));
      final g = await t.startGesture(r.center + Offset(r.width * 0.16, -r.height * 0.05));
      for (var w = 0; w < 230; w += 6) {
        await g.moveTo(r.center + Offset(0, -r.height * 0.05) + Offset.fromDirection(w * 3.14159 / 180, r.width * (0.16 + 0.004 * (w % 24 == 0 ? 1 : 0))));
      }
      await t.pump();
      await bild(t, 'monokel_${name}_1');
      for (var w = 230; w <= 360; w += 6) {
        await g.moveTo(r.center + Offset(0, -r.height * 0.05) + Offset.fromDirection(w * 3.14159 / 180, r.width * 0.166));
      }
      await g.up();
      await t.pump();
      await t.pump(const Duration(milliseconds: 450));
      await bild(t, 'monokel_${name}_2');
      await t.pump(const Duration(milliseconds: 900));
      await bild(t, 'monokel_${name}_3');
      await zeige(t, Monokelspiel(key: UniqueKey(), saat: 4, fertig: false, onAntwort: (_) {}), groesse);
      await maleMonokel(t, ei: 0.2, gross: 0.24);
      await bild(t, 'monokel_${name}_ei');
    });
    testWidgets('Der Applaus $name', (t) async {
      await zeige(t, Applausspiel(key: UniqueKey(), takt: Klatschtakt(6), fertig: false, onAntwort: (_) {}, haut: const Color(0xFF8D5A3B), aermel: const Color(0xFF3F6FB5)), groesse);
      await bild(t, 'applaus_${name}_0');
      await t.tap(find.byKey(const ValueKey('applaus-los')));
      await t.pump();
      final s = t.state<ApplausspielState>(find.byType(Applausspiel));
      for (var i = 0; i < 75; i++) {
        await t.pump(const Duration(milliseconds: 10));
      }
      await bild(t, 'applaus_${name}_1');
      for (var i = 0; i < 1000 && s.muster == null; i++) {
        await t.pump(const Duration(milliseconds: 10));
      }
      await bild(t, 'applaus_${name}_2');
      final m = s.muster!;
      await t.tap(find.byKey(const ValueKey('applaus-flaeche')));
      for (final (i, a) in m.indexed) {
        for (var ms = 0; ms < a * s.widget.takt.achtel + const [10, -60, 150, 20, -170][i % 5]; ms += 10) {
          await t.pump(const Duration(milliseconds: 10));
        }
        await t.tap(find.byKey(const ValueKey('applaus-flaeche')));
        await t.pump(const Duration(milliseconds: 20));
        if (i == 1) await bild(t, 'applaus_${name}_3');
      }
      await t.pump(const Duration(milliseconds: 700));
      await bild(t, 'applaus_${name}_4');
      await t.pump(const Duration(seconds: 3));
      for (var i = 0; i < 2000 && (s.muster == null); i++) {
        await t.pump(const Duration(milliseconds: 10));
      }
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Alle tragen ihr Monokel', (t) async {
    const leute = [LookDef(gender: 'w', hair: '#3b2a20'), LookDef(gender: 'm', hat: 'cap', skin: '#8D5A3B'), LookDef(gender: 'w', hair: '#C9A15A', skin: '#F0C9A4'), LookDef(gender: 'm', hair: '#888888')];
    const formen = [
      [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0],
      [1.2, 1.0, 0.8, 1.0, 1.2, 1.0, 0.8, 1.0],
      [1.05, 1.15, 0.95, 0.85, 1.05, 1.2, 0.9, 0.8],
      [1.0, 1.05, 1.0, 0.95, 1.0, 1.05, 1.0, 0.95],
    ];
    await zeige(t, Center(child: Wrap(spacing: 12, runSpacing: 12, children: [for (final (i, p) in leute.indexed) Monokelkopf(look: p, antwort: Monokel.ausgedacht(50, formen[i]), groesse: 138, farbe: stiftfarben[i])])), const Size(360, 330));
    await bild(t, 'monokel_alle');
  });
}
