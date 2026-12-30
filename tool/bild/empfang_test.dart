// Bildwerkstatt: „Großer Empfang“, der Butler für alle zugleich. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/empfang_test.dart   →  build/bild/empfang_<nr>_<was>_<geraet>[_en].png
//   GERAET=handy,klein,pc,quer  WAND=1 zeigt die große Bühne  LEUTE=5  SPRACHE=en  SAAT=7  LANG=1  SCHELM=1 Ben ist immer am schnellsten
//   BIS=2 hört nach der zweiten Klingel auf
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/gemeinsam/seite.dart';
import 'package:mordakte/butler/gemeinsam/tisch.dart';
import 'package:mordakte/butler/spielwerk.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _wand = _umgebung['WAND'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de', _schelm = _umgebung['SCHELM'] == '1';
final _geraete = (_umgebung['GERAET'] ?? (_wand ? 'fernseher' : 'handy')).split(',');
const _groessen = {'handy': Size(390, 844), 'klein': Size(360, 640), 'pc': Size(1440, 900), 'quer': Size(844, 390), 'fernseher': Size(1920, 1080), 'vierzudrei': Size(1024, 768)};

const _ben = LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm');
const _leute = [
  ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
  ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
  ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
  ('Alexandra', LookDef(coat: '#4B3F72', skin: '#F2D3B6', hair: '#C9B9A0', gender: 'w')),
  ('Lina', LookDef(coat: '#A0522D', skin: '#8A5A3C', hair: '#1A1210', gender: 'w')),
  ('Tom', LookDef(coat: '#2F6F73', skin: '#E8BE96', hair: '#7A4A22', gender: 'm')),
  ('Jo', LookDef(coat: '#6B2F3A', skin: '#F0C9A4', hair: '#5A2E1A', gender: 'w')),
];

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  for (final geraet in _geraete) {
    testWidgets('Empfang $geraet', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
      sprache.value = _spr;
      final dichte = _wand || geraet == 'pc' ? 1.0 : 1.5;
      t.view.physicalSize = _groessen[geraet]! * dichte;
      t.view.devicePixelRatio = dichte;
      addTearDown(t.view.reset);
      final v = Butlervorrat(jsonDecode(File('content/butler/vorrat.json').readAsStringSync()) as Map<String, Object?>, _spr), w = math.Random(int.parse(_umgebung['SAAT'] ?? '4')), n = int.parse(_umgebung['LEUTE'] ?? '4'), letzte = int.parse(_umgebung['BIS'] ?? '99');
      var nr = 0;
      Future<void> bild(String was) async {
        nr++;
        await t.runAsync(() async {
          final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: dichte);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/empfang_${'$nr'.padLeft(2, '0')}_${was}_$geraet${_spr == 'de' ? '' : '_$_spr'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      Future<void> warte([int mal = 1, int ms = 40]) async {
        for (var i = 0; i < mal; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
          await t.pump(Duration(milliseconds: ms));
        }
      }

      Future<void> bis(bool Function() da, [int mal = 900]) async {
        for (var i = 0; i < mal && !da(); i++) {
          await warte();
        }
        if (!da()) throw StateError('Hier geht es nicht weiter');
      }

      final b = (await t.runAsync(() => Bankrunde.starten(ben: _ben, gaeste: [if (_wand) ('Ben', _ben), ..._leute.take(n - 1)], alsBuehne: _wand)))!;
      b.ben.beginne(RundenKapitel.spiel(RundenKapitel.butler));
      await t.pumpWidget(
        RepaintBoundary(
          key: _rahmen,
          child: ChangeNotifierProvider.value(
            value: MetaStore.memory()..name = 'Ben',
            child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'butler', child: EmpfangTisch(runde: b.ben, vorrat: v))),
          ),
        ),
      );
      final andere = [for (final g in b.gaeste) Tischgast<Empfangstisch>(g.runde, RundenKapitel.butler, () => Empfangstisch(vorrat: v))];
      EmpfangTischState seite() => t.state(find.byType(EmpfangTisch));
      Empfangstisch tisch() => seite().tisch;
      await bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.butler));
      for (final g in andere) {
        g.setzDich();
      }
      await bis(() => tisch().sitze.length == n);
      await warte(8);
      await bild('aufstellung');
      final (gaenge, je) = _umgebung['LANG'] == '1' ? Empfangstisch.lang : Empfangstisch.kurz;
      andere.first.folge.bestehe(['los', int.parse(_umgebung['SAAT'] ?? '4'), gaenge, je, true, Empfangstisch.fassung()]);
      await bis(() => tisch().laeuft && andere.every((g) => g.tisch.laeuft));
      final ich = b.ben.ich;
      while (tisch().laeuft) {
        final x = tisch(), schritt = x.schritt;
        if (x.phase.index < Empfangsphase.hauben.index && x.nr >= letzte) break;
        await warte(22);
        switch (x.phase) {
          case Empfangsphase.gang:
            await bild('gang_${x.waehler == ich ? 'ich' : 'andere'}');
            if (x.waehler == ich) {
              seite().zieh('zimmer', 1);
            } else if (x.waehler != null) {
              andere.firstWhere((g) => g.id == x.waehler).ziehe('zimmer', 0);
            } else {
              seite().zieh('weiter');
            }
          case Empfangsphase.klingel:
            if (x.nr < 3 || x.anschlag != null) await bild('brett${x.anschlag == null ? '' : '_${x.anschlag!.was.name}'}');
            Spielwerk werk() => seite().werk!;
            await bis(() => werk().akt != Akt.brett);
            await warte(24);
            await bild('klingel_${x.aufgabe}');
            for (final (i, g) in andere.indexed) {
              // Die Ersten sind schnell, und manchmal geht etwas daneben.
              g.ziehe('fertig', w.nextInt(5) > 0, 1400 + w.nextInt(2400));
              if (i == 0) {
                await warte(12);
                if (_wand) await bild('fertig');
              }
            }
            if (!_wand) {
              await warte(10);
              // Damit man Bens Handy beim Warten sieht, meldet es sich selbst.
              if (tisch().schritt == schritt) seite().zieh('fertig', _schelm || w.nextInt(4) > 0, _schelm ? 900 : 1300 + w.nextInt(2400));
            }
          case Empfangsphase.hauben:
            await warte(50);
            await bild('hauben');
            seite().zieh('weiter');
          case Empfangsphase.streich:
            await bild('streich_${x.schelm == ich ? 'ich' : 'andere'}');
            final opfer = x.opfer.where((d) => !_wand && d.id == ich).firstOrNull ?? x.opfer[w.nextInt(x.opfer.length)];
            x.schelm == ich ? seite().zieh('streich', opfer.id, x.streichwahl.first.name) : andere.firstWhere((g) => g.id == x.schelm).ziehe('streich', opfer.id, x.streichwahl[w.nextInt(x.streichwahl.length)].name);
          case Empfangsphase.ende:
        }
        await bis(() => tisch().schritt > schritt);
        await bis(() => andere.every((g) => g.tisch.schritt == tisch().schritt));
      }
      await warte(40);
      if (!tisch().laeuft) await bild('ende');
      await t.pumpWidget(const SizedBox());
      await t.runAsync(b.schliessen);
      await t.pump(const Duration(seconds: 12));
    }, timeout: const Timeout(Duration(minutes: 8)));
  }
}
