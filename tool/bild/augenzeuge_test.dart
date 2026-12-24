// Bildwerkstatt: „Der Augenzeuge“, eine Fahrt allein und eine Runde an einem Gerät. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/augenzeuge_test.dart   →  build/bild/zeuge_<nr>_<was>[_pc][_klein][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, ZUG=nacht, SAAT=3, SPRACHE=en, NUR=allein,tisch.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/augenzeuge/augenzeuge_seite.dart';
import 'package:mordakte/augenzeuge/fahrt.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/lauf.dart';
import 'package:mordakte/augenzeuge/tischrunde.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  var nr = 0;
  Future<void> warte(WidgetTester t, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> bild(WidgetTester t, String was) async {
    await warte(t);
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 2);
      final ziel = File('build/bild/zeuge_${'${nr++}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_klein ? '_klein' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')..parent.createSync(recursive: true);
      ziel.writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }

  Future<void> auf(WidgetTester t, String schluessel) async {
    final ziel = find.byKey(ValueKey(schluessel));
    await Scrollable.maybeOf(t.element(ziel))?.position.ensureVisible(t.renderObject(ziel), alignment: 0.5);
    await t.pump();
    await t.tap(ziel);
    await warte(t);
  }

  Future<void> seite(WidgetTester t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final vorrat = Zeugenvorrat(jsonDecode(File('content/augenzeuge/vorrat.json').readAsStringSync()) as Map<String, dynamic>, _spr);
    final meta = MetaStore.memory()..augenzeuge.merkeFahrt(Zugart.bummel, 22);
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: AugenzeugeSeite(zurueck: '/', saat: int.parse(_umgebung['SAAT'] ?? '7'), vorrat: vorrat),
          ),
        ),
      ),
    );
    await warte(t);
  }

  /// Baut [ziel] bis auf ein paar Teile nach, über die Knöpfe.
  Future<void> baue(WidgetTester t, Gesicht ziel, {int ohne = 2}) async {
    for (final g in Griff.values.skip(ohne)) {
      await auf(t, 'griff-${g.name}');
      await auf(t, 'teil-${ziel[g]}');
    }
  }

  testWidgets('Allein', skip: !(_umgebung['NUR']?.contains('allein') ?? true), (t) async {
    await seite(t);
    await bild(t, 'fahrplan');
    await auf(t, 'zeuge-zeile-${_umgebung['ZUG'] ?? 'eil'}');
    final lauf = t.state<LaufState>(find.byType(Lauf));
    for (var i = 0; i < Fahrt.jeFahrt; i++) {
      if (i == 0) await bild(t, 'schranke');
      final v = lauf.frage;
      await auf(t, 'zeuge-ab');
      await t.pump(const Duration(milliseconds: 2700));
      if (i < 2) await bild(t, 'zug');
      for (var s = 0; s < 40; s++) {
        await t.pump(const Duration(milliseconds: 500));
      }
      await bild(t, v.art.name);
      if (v.art == Frageart.bauen) {
        await baue(t, v.ziel, ohne: i);
        await bild(t, 'gebaut');
        await auf(t, 'zeuge-fertig');
      } else {
        await auf(t, 'zeuge-person-${(v.richtig + 1) % v.auswahl.length}');
        if (i == 1) await bild(t, 'daneben');
        await auf(t, 'zeuge-person-${i == 1 ? v.richtig : (v.richtig + 2) % v.auswahl.length}');
      }
      await bild(t, 'antwort');
      await auf(t, 'zeuge-weiter');
    }
    await bild(t, 'ende');
  });

  testWidgets('An einem Gerät', skip: !(_umgebung['NUR']?.contains('tisch') ?? true), (t) async {
    await seite(t);
    await auf(t, 'zeuge-zeile-tisch');
    await auf(t, 'zeuge-runden-3');
    await bild(t, 'aufstellung');
    await auf(t, 'zeuge-tisch-los');
    final tisch = t.state<TischrundeState>(find.byType(Tischrunde));
    for (var i = 0; i < 3; i++) {
      if (i == 0) await bild(t, 'fenster');
      await auf(t, 'zeuge-allein');
      for (var s = 0; s < 24; s++) {
        await t.pump(const Duration(milliseconds: 500));
      }
      if (i == 0) await bild(t, 'regel');
      await auf(t, 'zeuge-weitergegeben');
      await baue(t, tisch.ziel, ohne: i * 2);
      if (i == 0) await bild(t, 'bauen');
      await auf(t, 'zeuge-fertig');
      if (i == 1) await bild(t, 'vergleich');
      await auf(t, 'zeuge-weiter');
    }
    await bild(t, 'ende');
  });
}
