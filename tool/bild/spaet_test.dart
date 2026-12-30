// Bildwerkstatt: „Hotel Sonderbar“ mit einem Gerät für jeden. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/spaet_test.dart   →  build/bild/spaet_<nr>_<was>[_pc][_en].png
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
import 'package:mordakte/hotel/gemeinsam/seite.dart';
import 'package:mordakte/hotel/gemeinsam/tisch.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/hotel/hotel_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _geraete = (_umgebung['GERAET'] ?? 'handy').split(','), _spr = _umgebung['SPRACHE'] ?? 'de';
const _groessen = {'handy': Size(390, 844), 'klein': Size(360, 640), 'pc': Size(1440, 900), 'quer': Size(844, 390)};

void main() {
  setUpAll(echteSchriften);

  for (final geraet in _geraete) {
    testWidgets('Hotel $geraet', (t) async {
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
      sprache.value = _spr;
      t.view.physicalSize = _groessen[geraet]! * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final leute = vorratVonPlatte(_spr).alibi, v = hotelvorrat(_spr), regeln = Gaestetisch.regeln(v), meta = MetaStore.memory(), w = math.Random(int.parse(_umgebung['SAAT'] ?? '4')), zahl = int.parse(_umgebung['LEUTE'] ?? '4');
      final gaeste = leute.leute.keys.take(zahl).toList(), da = <String>{};
      Future<void> bild(String was) async {
        if (!da.add(was)) return;
        await t.runAsync(() async {
          final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: geraet == 'pc' ? 1 : 1.5);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/spaet_${'${da.length}'.padLeft(2, '0')}_${was}_$geraet${_spr == 'de' ? '' : '_$_spr'}.png')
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
      b.ben.beginne(RundenKapitel.spiel(RundenKapitel.hotel));
      await t.pumpWidget(
        RepaintBoundary(
          key: _rahmen,
          child: ChangeNotifierProvider.value(
            value: meta,
            child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'hotel', child: HotelrundeTisch(runde: b.ben, vorrat: v))),
          ),
        ),
      );
      final andere = [for (final g in b.gaeste) Tischgast<Gaestetisch>(g.runde, RundenKapitel.hotel, () => Gaestetisch(regeln))];
      Gaestetisch tisch() => t.state<HotelrundeTischState>(find.byType(HotelrundeTisch)).tisch;
      Tischgast<Gaestetisch> gast(int platz) => andere.firstWhere((g) => g.id == tisch().leute[platz].id);
      await bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.hotel));
      for (final g in andere) {
        g.setzDich();
      }
      await bis(() => tisch().sitze.length == zahl);
      await warte(4);
      await bild('aufstellung');
      await t.ensureVisible(find.byKey(const ValueKey('spaet-los')));
      await warte(2);
      await t.tap(find.byKey(const ValueKey('spaet-los')));
      await bis(() => andere.every((g) => g.tisch.laeuft) && tisch().laeuft);
      final ich = b.ben.ich;
      Future<void> tippe(String key) async {
        final knopf = find.byKey(ValueKey(key));
        await t.ensureVisible(knopf);
        await warte(2);
        await t.tap(knopf);
        await warte(2);
      }

      while (tisch().laeuft) {
        final x = tisch(), nr = x.schritt, meins = x.platz(ich)!, runde = x.runde;
        await warte(10);
        if (x.phase == Spaetphase.fragen) {
          await bild(x.dran == meins ? 'frage_ich' : 'frage_andere');
          if (x.gefragt.isEmpty) await bild(x.dran == meins ? 'anfang_ich' : 'anfang_andere');
          if (x.gefragt.length >= 7 && !x.klingeln.containsKey(meins)) {
            await tippe('spaet-klingel');
            await bis(() => tisch().klingeln.containsKey(meins));
            await warte(6);
            await tippe('spaet-erklaerung-1');
            await bild('raten');
            await tippe('spaet-sagen');
            await bis(() => tisch().tipps.containsKey(meins));
            await warte(6);
            await bild('abgegeben');
            if (tisch().schritt != nr) continue;
          }
          if (x.gefragt.length == 4 && w.nextInt(3) > 0) {
            final wer = andere.firstWhere((g) => !x.klingeln.containsKey(x.platz(g.id)));
            wer.folge.bestehe(['klingel', runde]);
            await bis(() => tisch().klingeln.isNotEmpty);
            wer.folge.bestehe(['tipp', runde, w.nextInt(2)]);
            await bis(() => tisch().tipps.isNotEmpty);
            await warte(6);
            await bild('jemand_klingelt');
            if (tisch().schritt != nr) continue;
          }
          x.dran == meins ? await tippe('spaet-frage-${x.angebot.first}') : gast(x.dran).ziehe('frag', x.angebot.first);
        } else if (x.phase == Spaetphase.letzte) {
          await bild('letzte');
          if (!x.tipps.containsKey(meins)) {
            await tippe('spaet-erklaerung-0');
            await tippe('spaet-sagen');
            await bis(() => tisch().tipps.containsKey(meins));
          }
          for (final g in andere) {
            final p = tisch().platz(g.id)!;
            if (!tisch().tipps.containsKey(p)) g.folge.bestehe(['tipp', runde, w.nextInt(3)]);
          }
        } else {
          await warte(6);
          await bild('loesung');
          final s = tisch().schritt;
          await tippe('spaet-weiter');
          await bild('loesung_wartet');
          for (final g in andere) {
            if (tisch().schritt == s) g.ziehe('bereit');
          }
        }
        await bis(() => tisch().schritt > nr || !tisch().laeuft);
        await bis(() => andere.every((g) => g.tisch.schritt == tisch().schritt));
      }
      await warte(20);
      await bild('ende');
      await t.pumpWidget(const SizedBox());
      await t.runAsync(b.schliessen);
    });
  }
}
