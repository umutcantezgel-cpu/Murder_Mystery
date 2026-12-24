// Bildwerkstatt: „Um die Wette“, alle am eigenen Gerät, über ein Relais auf diesem Rechner. Zu sehen ist Bens Gerät.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/wettrunde_test.dart   →  build/bild/wette_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=8, SPRACHE=en, SAAT=7 andere Schubladen.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/kabinett/gemeinsam/seite.dart';
import 'package:mordakte/kabinett/gemeinsam/streich.dart';
import 'package:mordakte/kabinett/gemeinsam/tisch.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/geschichte/bank_hilfe.dart';
import '../../test/kabinett/runde_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

const _leute = [
  ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
  ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
  ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
  ('Frieda', LookDef(coat: '#4B3F72', skin: '#F2D3B6', hair: '#C9B9A0', gender: 'w')),
  ('Lina', LookDef(coat: '#A0522D', skin: '#8A5A3C', hair: '#1A1210', gender: 'w')),
  ('Tom', LookDef(coat: '#2F6F73', skin: '#E8BE96', hair: '#7A4A22', gender: 'm')),
  ('Alexandra', LookDef(coat: '#6B2F3A', skin: '#F0C9A4', hair: '#5A2E1A', gender: 'w')),
];

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('Ein ganzes Wettknobeln, jeder am eigenen Gerät', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final werkstatt = Werkstatt(jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, _spr), meta = MetaStore.memory()..name = 'Ben';
    final n = int.parse(_umgebung['LEUTE'] ?? '4'), w = math.Random(int.parse(_umgebung['SAAT'] ?? '4'));
    final b = (await t.runAsync(() => Bankrunde.starten(ben: const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm'), gaeste: [..._leute.take(n - 1)])))!;
    final gaeste = [for (final g in b.gaeste) Wettgast(g.runde, werkstatt)];

    final uhr = StreamController<void>.broadcast(sync: true);
    var nr = 0;
    final da = <String>{};
    Future<void> warte([int mal = 6]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> zeige(Widget seite) => t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite),
        ),
      ),
    );

    Future<void> bild(String was) async {
      if (!da.add(was)) return;
      nr++;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/wette_${'$nr'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> tippe(String key) async {
      final wo = find.byKey(ValueKey(key));
      if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
      await warte(3);
      await t.tap(wo);
      await warte();
    }

    await zeige(const GemeinsamSeite(ziel: RundenKapitel.kabinett));
    await warte(12);
    await bild('treffen');
    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.kabinett));
    await warte();
    await zeige(WettrundeSeite(werkstatt: werkstatt, sekunden: uhr.stream));
    await warte(12);
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(16);
    await bild('tisch');
    final seite = t.state<WettrundeTischState>(find.byType(WettrundeTisch)), ich = b.ben.ich;
    await tippe('wette-los');
    await warte(10);
    while (seite.tisch.laeuft) {
      final tisch = seite.tisch, schritt = tisch.schritt;
      switch (tisch.phase) {
        case Wettphase.aussuchen:
          for (final g in gaeste.where((g) => g.id != tisch.waehlt)) {
            g.runde.winke(['wunsch', schritt, w.nextInt(3)]);
          }
          await warte();
          if (tisch.waehlt == ich) {
            await bild('waehlt');
            await tippe('wette-lade-${w.nextInt(3)}');
          } else {
            await tippe('wette-lade-1');
            await bild('wuenscht');
            gaeste.firstWhere((g) => g.id == tisch.waehlt).ziehe('lade', w.nextInt(3));
          }
        case Wettphase.loesen:
          await warte(8);
          await bild('gleich');
          for (var i = 0; i < 20; i++) {
            uhr.add(null);
            await warte(1);
          }
          await bild('aufgabe_${tisch.aufgabe.art}');
          final erster = gaeste.first..ziehe('geloest', 3, 31 + w.nextInt(40));
          await warte(8);
          uhr.add(null);
          await warte(1);
          await bild('jemand_hat_es');
          final s = Streich.values[tisch.runde % Streich.values.length];
          erster.runde.winke(['streich', schritt, s.name, w.nextInt(900)]);
          await warte(14);
          await bild('streich_${s.name}');
          t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onFertig(HandgriffErgebnis(geschafft: true, guete: 1 + w.nextInt(3)));
          await warte(12);
          await bild('fertig');
          for (final g in gaeste.skip(1)) {
            g.ziehe('geloest', w.nextInt(4), 40 + w.nextInt(90));
          }
        case Wettphase.stand:
          await warte(24);
          await bild('stand_${tisch.runde}');
          for (final g in gaeste) {
            g.ziehe('fertig');
          }
          await tippe('wette-weiter');
        case Wettphase.ende:
      }
      await warte(10);
    }
    await warte(20);
    await bild('ende');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
