// Bildwerkstatt: „Gesucht!“ mit einem Gerät für jeden. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/fahndung_test.dart   →  build/bild/fahndung_<nr>_<was>[_pc][_en].png
//   GERAET=handy,klein,pc,quer  LEUTE=5  SPRACHE=en  SAAT=7
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/gesucht/gemeinsam/seite.dart';
import 'package:mordakte/gesucht/gemeinsam/tisch.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte, zugFuer;
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/gesucht/gesucht_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _geraete = (_umgebung['GERAET'] ?? 'handy').split(','), _spr = _umgebung['SPRACHE'] ?? 'de';
const _groessen = {'handy': Size(390, 844), 'klein': Size(360, 640), 'pc': Size(1440, 900), 'quer': Size(844, 390)};

void main() {
  setUpAll(echteSchriften);

  for (final geraet in _geraete) {
    testWidgets('Gesucht! $geraet', (t) async {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
      sprache.value = _spr;
      t.view.physicalSize = _groessen[geraet]! * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final leute = vorratVonPlatte(_spr).alibi, v = gesuchtvorrat(_spr), fassung = Fahndungstisch.fassungVon(v), meta = MetaStore.memory(), w = math.Random(int.parse(_umgebung['SAAT'] ?? '4')), zahl = int.parse(_umgebung['LEUTE'] ?? '4');
      final gaeste = leute.leute.keys.take(zahl).toList(), da = <String>{};
      Future<void> bild(String was) async {
        if (!da.add(was)) return;
        await t.runAsync(() async {
          final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: geraet == 'pc' ? 1 : 1.5);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/fahndung_${'${da.length}'.padLeft(2, '0')}_${was}_$geraet${_spr == 'de' ? '' : '_$_spr'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      Future<void> warte([int mal = 1]) async {
        for (var i = 0; i < mal; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> bis(bool Function() da) async {
        for (var i = 0; i < 700 && !da(); i++) {
          await warte();
        }
        if (!da()) throw StateError('Hier geht es nicht weiter');
      }

      final b = (await t.runAsync(() => Bankrunde.starten(gaeste: [for (final g in gaeste.skip(1)) (leute.leute[g]!.name, leute.leute[g]!.look)])))!;
      b.ben.beginne(RundenKapitel.spiel(RundenKapitel.gesucht));
      await t.pumpWidget(
        RepaintBoundary(
          key: _rahmen,
          child: ChangeNotifierProvider.value(
            value: meta,
            child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'gesucht', child: FahndungsrundeTisch(runde: b.ben, vorrat: v))),
          ),
        ),
      );
      final andere = [for (final g in b.gaeste) Tischgast<Fahndungstisch>(g.runde, RundenKapitel.gesucht, () => Fahndungstisch(fassung))];
      Fahndungstisch tisch() => t.state<FahndungsrundeTischState>(find.byType(FahndungsrundeTisch)).tisch;
      Tischgast<Fahndungstisch> gast(int platz) => andere.firstWhere((g) => g.id == tisch().leute[platz].id);
      await bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.gesucht));
      for (final g in andere) {
        g.setzDich();
      }
      await bis(() => tisch().sitze.length == zahl);
      await warte(4);
      await bild('aufstellung');
      await t.ensureVisible(find.byKey(const ValueKey('fahnd-los')));
      await warte(2);
      await t.tap(find.byKey(const ValueKey('fahnd-los')));
      await bis(() => andere.every((g) => g.tisch.laeuft) && tisch().laeuft);
      final ich = b.ben.ich;
      while (tisch().laeuft) {
        final x = tisch(), nr = x.schritt, dran = x.raet == x.platz(ich), wer = dran ? 'raet' : 'sagt', phase = x.phase, anderer = x.redner.firstWhere((i) => i != x.platz(ich));
        await warte(8);
        await bild('${phase.name}_$wer');
        if (phase == Fahndungsphase.raten) {
          await warte(24);
          await bild('raten_laeuft_$wer');
          for (var k = 0; k < 5; k++) {
            gast(anderer).ziehe('wort', k, k == 2 ? 0 : 1);
            await bis(() => tisch().treffer.length == k + 1);
            if (k == 1) await bild('raten_blitz_$wer');
            await warte(8);
          }
          await bild('raten_mitte_$wer');
          await bis(() => find.text(L.of(t.element(find.byType(Scaffold).first)).gesucht_zeitum.toUpperCase()).evaluate().isNotEmpty || tisch().schritt > nr);
          await bild('raten_um_$wer');
          gast(anderer).ziehe('um');
        } else if (dran) {
          final knopf = find.byKey(ValueKey(phase == Fahndungsphase.fach ? 'fahnd-fach-${x.angebot.first}' : 'fahnd-stern-an-$anderer'));
          await t.ensureVisible(knopf);
          await warte(2);
          await t.tap(knopf);
        } else {
          final g = gast(x.raet);
          g.folge.bestehe(zugFuer(g.tisch, g.id, w)!);
        }
        await bis(() => tisch().schritt > nr && andere.every((g) => g.tisch.schritt == tisch().schritt));
      }
      await warte(20);
      await bild('ende');
      await t.pumpWidget(const SizedBox());
      await t.runAsync(b.schliessen);
    });
  }
}
