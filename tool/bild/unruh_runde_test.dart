// Bildwerkstatt: „Das Haus Unruh“, jede Person am eigenen Gerät, über ein Relais auf diesem Rechner. Zu sehen ist Bens Gerät.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/unruh_runde_test.dart   →  build/bild/unruh_r_<nr>_<was>[_pc][_klein][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=2 bis 7, SPRACHE=en, SCHRANK=22, AM=buch Ben hat das Handbuch.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte/unruh/haus.dart';
import 'package:mordakte/unruh/runde.dart';
import 'package:mordakte/unruh/schranktisch.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/unruh/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

const _leute = [
  ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
  ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
  ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
  ('Dora', LookDef(coat: '#2F6F73', skin: '#F0C9A4', hair: '#A4472E', gender: 'w')),
  ('Emil', LookDef(coat: '#6B4A2E', skin: '#D9A77C', hair: '#4A3524', gender: 'm', hat: 'cap')),
  ('Hanne', LookDef(coat: '#7A6A2F', skin: '#EBC3A0', hair: '#C9C4BC', gender: 'w')),
];

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('Ein Schrank über echte Verbindungen', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben', n = int.parse(_umgebung['LEUTE'] ?? '3'), buch = _umgebung['AM'] == 'buch';
    final b = (await t.runAsync(() => Bankrunde.starten(ben: const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm'), gaeste: [..._leute.take(n - 1)])))!;
    final gaeste = [for (final g in b.gaeste) Hausgast(g.runde)], ich = b.ben.ich;
    var nr = 0;

    Future<void> warte([int mal = 8]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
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

    Future<void> bild(String was) => t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/unruh_r_${'${++nr}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_klein ? '_klein' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });

    Future<void> tippe(String key) async {
      final wo = find.byKey(ValueKey(key));
      if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
      await warte(1);
      await t.tap(wo);
      await warte(4);
    }

    await zeige(const GemeinsamSeite(ziel: RundenKapitel.unruh));
    await warte(12);
    await bild('treffen');
    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.unruh));
    await warte();
    await zeige(UnruhrundeSeite(vorrat: vorratVonPlatte(_spr)));
    await warte(12);
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(16);
    await bild('aussuchen');
    final seite = t.state<UnruhrundeTischState>(find.byType(UnruhrundeTisch));
    seite.waehle(Bauplan.haus[int.parse(_umgebung['SCHRANK'] ?? '22') - 1]);
    await warte(12);
    final m = seite.tisch.mannschaft(ich)!, tisch = seite.tisch.tische[m], freunde = [for (final g in gaeste) if (seite.tisch.mannschaft(g.id) == m) g];
    if ((tisch.amSchrank == ich) == buch) {
      if (buch) {
        freunde.first.setzeAnDenSchrank();
      } else {
        await tippe('unruh-tausch');
      }
      await warte(12);
    }
    if (freunde.length > 1 || freunde.length < gaeste.length) gaeste.firstWhere((g) => g != freunde.first).hilf(200);
    await warte(12);
    await bild('vorher');
    for (final g in gaeste) {
      if (!seite.tisch.tische[seite.tisch.mannschaft(g.id)!].bereit(g.id)) g.hilf(200);
    }
    await tippe('unruh-bereit');
    await warte(12);
    await bild('spiel');
    if (!_pc) {
      await tippe('unruh-rufen');
      await bild('rufen');
      await tippe('ruf-langsam');
      await bild('gerufen');
    }
    for (var i = 0; tisch.phase == Hausphase.spielt && i < 200; i++) {
      final werk = tisch.schrank!.faecher[tisch.schrank!.naechster(200)!.$1].werk;
      if (buch && werk.zuZweit && tisch.seitenVon(ich).contains(werk)) {
        final (fach, wo, was) = tisch.schrank!.naechster(200)!;
        await tippe('reiter-${werk.name}');
        if (i < 60) await bild('buch_${werk.name}');
        if (wo.index == 1) t.state<SchranktischState>(find.byType(Schranktisch)).ziehFrei(['tu', tisch.schritt, tisch.taten(ich), fach, 1, 200, was]);
      } else if (!buch) {
        await greifZu(t, tisch, stelle: (s) => t.state<SchranktischState>(find.byType(Schranktisch)).uhr.stelle(s * 1000));
      }
      for (final g in freunde) {
        g.hilf(200);
      }
      // Die anderen sind ein wenig langsamer, mit VORN=1 schneller.
      for (final g in gaeste.where((g) => !freunde.contains(g))) {
        if (_umgebung['VORN'] == '1' || i % 3 == 0) g.hilf(200);
      }
      await warte(5);
      if (i == 3) await bild('unterwegs');
    }
    await warte(20);
    await bild('danach');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
    await t.runAsync(b.schliessen);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
