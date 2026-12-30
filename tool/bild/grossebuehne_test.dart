// Bildwerkstatt: „Der bunte Abend“ auf dem großen Bildschirm, über ein Relais auf diesem Rechner. Die Handys spielen ohne Oberfläche mit.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/grossebuehne_test.dart   →  build/bild/saal_<nr>_<was>[_<groesse>][_en].png
//   GROESSE=1024x768 anderer Bildschirm, LEUTE=8, SPRACHE=en, SAAT=7 anderes Programm, LAENGE=0 kurz, BIS=3 nur die ersten drei Nummern,
//   FOLGE=1 LAENGE=3 der erste Abend der Staffel, NUR=gesucht nur Bilder, in deren Namen das steht.
//   NUMMERN=alibi,wette genau dieses Programm (Namen aus `Nummernart`).
//   HANDY=1 zeigt stattdessen Bens Handy, während die Bühne an der Wand hängt.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/bunterabend/mitspieler.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _handy = _umgebung['HANDY'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _groesse = _umgebung['GROESSE'] ?? (_handy ? '390x844' : '1920x1080');

const _leute = [
  ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
  ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
  ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
  ('Frieda', LookDef(coat: '#4B3F72', skin: '#F2D3B6', hair: '#C9B9A0', gender: 'w')),
  ('Lina', LookDef(coat: '#A0522D', skin: '#8A5A3C', hair: '#1A1210', gender: 'w')),
  ('Tom', LookDef(coat: '#2F6F73', skin: '#E8BE96', hair: '#7A4A22', gender: 'm')),
  ('Alexandra', LookDef(coat: '#6B2F3A', skin: '#F0C9A4', hair: '#5A2E1A', gender: 'w')),
  ('Paul', LookDef(coat: '#35506B', skin: '#C98F66', hair: '#241712', gender: 'm')),
];

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('Ein bunter Abend auf der großen Bühne', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    final [b0, h0] = _groesse.split('x').map(double.parse).toList();
    final dichte = _handy ? 1.5 : 1.0;
    t.view.physicalSize = Size(b0, h0) * dichte;
    t.view.devicePixelRatio = dichte;
    addTearDown(t.view.reset);
    final vorrat = vorratVonPlatte(_spr), meta = MetaStore.memory()..name = 'Ben';
    final n = int.parse(_umgebung['LEUTE'] ?? '4'), saat = int.parse(_umgebung['SAAT'] ?? '4'), w = math.Random(saat);
    final b = (await t.runAsync(() => Bankrunde.starten(ben: const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm'), gaeste: [..._leute.take(_handy ? n - 1 : n)], alsBuehne: !_handy, mitBuehne: _handy)))!;
    final gaeste = [for (final g in b.gaeste) Buntgegner(g.runde, vorrat.regeln)];
    var nr = 0;
    final da = <String>{};
    Future<void> warte([int mal = 6, int ms = 80]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
        await t.pump(Duration(milliseconds: ms));
      }
    }

    Future<void> bild(String was) async {
      if (!was.contains(_umgebung['NUR'] ?? '') || !da.add(was)) return;
      nr++;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _handy ? 1.5 : 1);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/${_handy ? 'hand' : 'saal'}_${'$nr'.padLeft(2, '0')}_$was${_umgebung['GROESSE'] == null ? '' : '_$_groesse'}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.bunterabend));
    await warte();
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: BunterabendSeite(vorrat: vorrat, sekunden: const Stream.empty())),
        ),
      ),
    );
    await warte(12);
    await bild('leer');
    for (final g in gaeste) {
      g.setzDich();
    }
    b.wand?.tut('spiel');
    await warte(20);
    await bild('tisch');
    final seite = t.state<BunterabendTischState>(find.byType(BunterabendTisch)), ich = b.ben.ich;
    if (_umgebung['NUMMERN'] case final wahl?) Buntertisch.probeprogramm = [for (final x in wahl.split(',')) Nummernart.values.byName(x)];
    gaeste.first.folge.bestehe(['los', saat, int.parse(_umgebung['LAENGE'] ?? '1'), 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, _spr, int.parse(_umgebung['FOLGE'] ?? '0') - 1, 0]);
    await warte(10);

    Object? stand() => (seite.tisch.schritt, seite.tisch.nummer?.schritt);
    while (seite.tisch.laeuft && seite.tisch.nr < int.parse(_umgebung['BIS'] ?? '99')) {
      final tisch = seite.tisch, art = tisch.art.name, vorher = stand();
      final name = tisch.phase == Buntphase.nummer ? '${art}_x${nr.toString().padLeft(2, '0')}' : '${tisch.phase.name}_${tisch.nr}_$art';
      await warte(tisch.phase == Buntphase.aufloesung ? 60 : 26);
      await bild(name);
      for (var i = 0; i < 400 && stand() == vorher; i++) {
        // Einer nach dem anderen, damit unten Haken erscheinen.
        gaeste[i % gaeste.length].spiele(w);
        if (_handy && zugFuer(seite.tisch, ich, w) != null) seite.folge.bestehe(zugFuer(seite.tisch, ich, w)!);
        await warte(2);
        if (i == gaeste.length - 2) await bild('${name}_b');
      }
      if (stand() == vorher) {
        debugPrint('Es geht nicht weiter: $name');
        break;
      }
    }
    await warte(60);
    await bild('ende');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
