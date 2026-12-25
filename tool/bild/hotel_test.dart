// Bildwerkstatt: „Hotel Sonderbar“, allein und in der Runde.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/hotel_test.dart   →  build/bild/hotel_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, SPRACHE=en, ZIMMER=7 anderes Zimmer.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/hotel/hotel_seite.dart';
import 'package:mordakte/hotel/nachtpult.dart';
import 'package:mordakte/hotel/portierpult.dart';
import 'package:mordakte/hotel/stand.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/hotel/hotel_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Hotel Sonderbar', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final vorrat = hotelvorrat(_spr), nr = int.parse(_umgebung['ZIMMER'] ?? '1');
    var zahl = 0;
    Future<void> bild(String was) async {
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/hotel_${'${++zahl}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Widget app(MetaStore meta, {bool runde = false}) => RepaintBoundary(
      key: _rahmen,
      child: ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: HotelSeite(key: ValueKey((meta, runde)), zurueck: '/', runde: runde, vorrat: vorrat)),
      ),
    );
    HotelSeiteState seite() => t.state(find.byType(HotelSeite));
    NachtpultState pult() => t.state(find.byType(Nachtpult));

    await t.pumpWidget(app(MetaStore.memory()));
    await bild('neu');
    for (var i = 0; i < 4; i++) {
      seite().laeute();
    }
    await bild('glocke');
    seite().nimm(nr);
    await bild('raetsel');
    final g = seite().gespraech!, z = g.zimmer;
    void frage(bool Function(Frage) passt) => pult().frage([for (final (i, f) in z.fragen.indexed) if (g.sichtbar(i) && !g.gefragt.contains(i) && passt(f)) i].first);
    frage((f) => f.antwort == Antwort.nein && f.dazu != null);
    await bild('nein');
    frage((f) => f.fund != null);
    await bild('fund');
    frage((f) => f.antwort == Antwort.egal);
    await bild('egal');
    pult().wink();
    await bild('wink');
    pult().rate();
    await bild('erklaerungen');
    pult().waehle(g.erklaerungen.firstWhere((i) => i > 0));
    pult().sage();
    await bild('falsch');
    pult().waehle(0);
    await bild('gewaehlt');
    pult().sage();
    await bild('geloest');

    // Fast am Ziel: vieles golden, manches in der Runde gehört.
    final weit = MetaStore.memory();
    for (var i = 1; i <= Hotelstand.zimmer; i++) {
      if (i % 7 == 3) {
        weit.hotel.merkeErzaehlt(i);
      } else if (i % 9 != 4) {
        weit.hotel.merke(i, 1 + i * 5 % 3);
      }
    }
    weit.hotel.merkeTee(0);
    weit.hotel.merkeTee(1);
    await t.pumpWidget(app(weit));
    await bild('weit');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await bild('weit_unten');
    seite().trinkTee(3);
    await bild('tee');
    await t.tap(find.byKey(const ValueKey('hotel-tee-weiter')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('hotel-tee-weiter')));
    await bild('tee_mehr');

    final fertig = MetaStore.memory();
    for (var i = 0; i < Hotelstand.stockwerke; i++) {
      fertig.hotel.merkeTee(i);
    }
    await t.pumpWidget(app(fertig));
    await t.pump();
    seite().nimm(Hotelstand.letzter);
    await t.pump();
    pult().rate();
    pult().waehle(0);
    pult().sage();
    await bild('letzter');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
    await bild('letzter_unten');

    await t.pumpWidget(app(MetaStore.memory(), runde: true));
    await bild('runde');
    await t.tap(find.byKey(const ValueKey('hotel-runde-los')));
    await bild('runde_wahl');
    PortierpultState portier() => t.state(find.byType(Portierpult));
    portier().nimm(nr);
    portier().antworte(Antwort.nein);
    portier().antworte(Antwort.ja);
    portier().hake(0);
    await bild('runde_pult');
    portier().ende(geloest: true);
    await bild('runde_geloest');
  });
}
