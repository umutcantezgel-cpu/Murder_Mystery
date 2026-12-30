// Bildwerkstatt: „Der bunte Abend“ an einem einzigen Gerät, das reihum wandert.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/bunterabend_reihum_test.dart   →  build/bild/reihum_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=6, SPRACHE=en, SAAT=7 anderes Programm, LAENGE=0 kurz, FOLGE=1 ein Abend der Staffel.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/reihum_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/bunterabend/mitspieler.dart';
import '../../test/bunterabend/reihum_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Der bunte Abend an einem Gerät', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final vorrat = vorratVonPlatte(_spr), meta = MetaStore.memory(), folge = int.parse(_umgebung['FOLGE'] ?? '0') - 1, saat = int.parse(_umgebung['SAAT'] ?? '4');
    final gaeste = vorrat.alibi.leute.keys.take(int.parse(_umgebung['LEUTE'] ?? '4')).toList();
    meta.alibi.merkeTisch([for (final g in gaeste) (g, vorrat.alibi.leute[g]!.name)], 3, meta.alibi.arten);
    final da = <String>{};
    Future<void> bild(String was) async {
      if (!da.add(was)) return;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/reihum_${'${da.length}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    await t.pumpWidget(RepaintBoundary(
      key: _rahmen,
      child: ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: BunterabendReihumSeite(vorrat: vorrat)),
      ),
    ));
    final s = Reihumspiel(t, vorrat, math.Random(saat), zeige: bild);
    await s.warte(8);
    await bild('wer');
    await s.tippe('reihum-los');
    await s.warte(8);
    await bild('programm');
    s.seite.ziehFrei(['los', saat, folge < 0 ? int.parse(_umgebung['LAENGE'] ?? '1') : Abendlaenge.staffel.index, 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, _spr, folge, 1]);
    await s.warte(4);
    await s.spiele();
    await bild('ende');
    await t.pumpWidget(const SizedBox());
  });
}
