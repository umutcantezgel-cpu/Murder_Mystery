// Bildwerkstatt: die Seite „Große Bühne“ in der echten App, vom Eingang bis zum vollen Foyer.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/foyer_test.dart   →  build/bild/foyer_<nr>_<was>_<groesse>[_en].png
//   GROESSE=1024x768 anderer Bildschirm, LEUTE=8, SPRACHE=en
//   HANDY=1 zeigt stattdessen den Treffpunkt auf Bens Handy, wenn der Fernseher eingeladen hat
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _spr = _umgebung['SPRACHE'] ?? 'de', _groesse = _umgebung['GROESSE'] ?? '1920x1080';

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

  testWidgets('Foyer', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    HttpOverrides.global = null;
    final [b0, h0] = _groesse.split('x').map(double.parse).toList();
    final handy = b0 < 600;
    t.view.physicalSize = Size(b0, h0) * (handy ? 2 : 1);
    t.view.devicePixelRatio = handy ? 2 : 1;
    addTearDown(t.view.reset);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    final relais = (await t.runAsync(PhoenixAttrappe.starten))!, relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    RundenAblage.relayZumPruefen = relay;
    var nr = 0;
    Future<void> warte([int mal = 12]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> bild(String was) async {
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: handy ? 2 : 1);
        File('build/bild/foyer_${++nr}_${was}_$_groesse${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        b.dispose();
      });
    }

    if (_umgebung['HANDY'] == '1') {
      final wand = (await t.runAsync(() async => Ermittlungsrunde(await Gruppe.oeffnen(relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Große Bühne', const LookDef(), buehne: true)), name: 'Große Bühne', look: const LookDef(), buehne: true)))!;
      wand.gruppe.maxLeute = 12;
      await t.runAsync(() => t.pumpWidget(RepaintBoundary(key: _rahmen, child: MordakteApp(app: AppState(meta: MetaStore.memory()..name = 'Ben', scenarios: const {}), initialLocation: '${Routes.gemeinsam}?raum=${wand.gruppe.code}'))));
      await warte(30);
      final da = <Ermittlungsrunde>[wand];
      for (final (name, look) in _leute.take(3)) {
        da.add((await t.runAsync(() async => Ermittlungsrunde(await Gruppe.beitreten(wand.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, look)), name: name, look: look)))!);
        await warte(6);
      }
      da[1].wuensche(RundenKapitel.bunterabend);
      da[2].wuensche(RundenKapitel.gesucht);
      await warte(20);
      await bild('handy_drin');
      final plakat = find.text(L.of(t.element(find.byType(Scaffold).last)).bunt_titel);
      await t.ensureVisible(plakat.last);
      await warte(4);
      await t.tap(plakat.last, warnIfMissed: false);
      await warte(20);
      await bild('handy_wunsch');
      await t.runAsync(() async {
        for (final r in [...da, ?Ermittlungsrunde.laufend.value]) {
          await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
        }
        await relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
      return;
    }

    final app = AppState(meta: MetaStore.memory()..name = 'Ben', scenarios: const {});
    await t.runAsync(() => t.pumpWidget(RepaintBoundary(key: _rahmen, child: MordakteApp(app: app, initialLocation: Routes.grosseBuehne))));
    await warte(30);
    await bild('eingang');
    if (handy) {
      await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await warte();
      await bild('eingang_unten');
    }
    final knopf = find.byKey(const ValueKey('buehne-aufbauen'));
    await t.ensureVisible(knopf);
    await warte(4);
    await t.runAsync(() => t.tap(knopf));
    await warte(30);
    await bild('leer');
    final ich = Ermittlungsrunde.laufend.value!, da = <Ermittlungsrunde>[];
    for (final (name, look) in _leute.take(int.parse(_umgebung['LEUTE'] ?? '4'))) {
      da.add((await t.runAsync(() async => Ermittlungsrunde(await Gruppe.beitreten(ich.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, look)), name: name, look: look)))!);
      await warte(6);
    }
    await warte(20);
    await bild('leute');
    for (final (i, r) in da.indexed) {
      r.wuensche(i < 3 ? RundenKapitel.bunterabend : (i.isEven ? RundenKapitel.gesucht : RundenKapitel.hotel));
    }
    await warte(20);
    await bild('wuensche');
    da.first.schlageAuf(RundenKapitel.bunterabend);
    await warte(50);
    await bild('vorhang');
    await t.runAsync(() async {
      for (final r in [...da, ich]) {
        await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
      }
      await relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
    });
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  });
}
