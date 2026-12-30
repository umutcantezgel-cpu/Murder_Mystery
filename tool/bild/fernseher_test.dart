// Die App auf einem Fernseher, bedient nur mit der Fernbedienung: Bühne, Startseite, Name auf der Schreibmaschine, ein Spiel.
//
// Aufruf: flutter test --no-pub tool/bild/fernseher_test.dart   →  build/bild/fernseher_<nr>_<was>[_en].png
//   SPRACHE=en, WEG=/hotel,/butler (fotografiert diese Seiten, die letzte auch nach jedem Druck aus DRUCK=uuoz: u unten, h hoch, l links,
//   r rechts, o OK, z Zurück, x OK gehalten, w warten; groß geschrieben ohne Bild)
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/geraet/fernseher.dart';
import 'package:mordakte/geraet/steuerung.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _spr = _umgebung['SPRACHE'] ?? 'de';
const _knopf = {'h': 0, 'u': 1, 'l': 2, 'r': 3, 'o': 4, 'x': 4, 'y': 7};

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('Fernseher', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    Fernseher.ist = true;
    // Android meldet am Fernseher 960 × 540 Einheiten mit doppelt so vielen Pixeln.
    t.view.physicalSize = const Size(1920, 1080);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final bote = t.binding.defaultBinaryMessenger;
    bote.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    Steuerung.starten();
    var nr = 0;
    Future<void> warte([int mal = 10]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> bild(String was) => t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
      File('build/bild/fernseher_${'${++nr}'.padLeft(2, '0')}_$was${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      b.dispose();
    });

    Future<void> druck(String taste) async {
      if (taste == 'w') return warte(60);
      if (taste == 'z') {
        // Die Antwort kommt erst nach dem nächsten Bild.
        unawaited(bote.handlePlatformMessage('flutter/navigation', const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')), (_) {}));
        return warte();
      }
      // „x“ ist OK, lange gehalten.
      final lang = taste == 'x';
      for (final bits in [1 << _knopf[taste]!, 0]) {
        await bote.handlePlatformMessage('mordakte/steuerung', const StandardMethodCodec().encodeMethodCall(MethodCall('pad', <int>[1, bits, 0, 0, 0, 0, 1])), (_) {});
        await t.pump(Duration(milliseconds: lang ? 500 : 40));
      }
      await warte();
    }

    Future<void> starte(String weg, {String? name}) => t.runAsync(
      () => t.pumpWidget(
        RepaintBoundary(
          key: _rahmen,
          child: MordakteApp(key: UniqueKey(), app: AppState(meta: MetaStore.memory()..name = name ?? '', scenarios: const {}), initialLocation: weg),
        ),
      ),
    );

    if (_umgebung['WEG'] case final weg?) {
      for (final w in weg.split(',')) {
        await starte(w, name: 'Ben');
        await warte(40);
        await bild('seite');
      }
      for (final taste in (_umgebung['DRUCK'] ?? '').split('')) {
        if (taste.isEmpty) continue;
        final klein = taste.toLowerCase();
        await druck(klein);
        if (klein == taste) await bild('nach_$taste');
      }
    } else {
      await starte(Routes.grosseBuehne);
      await warte(40);
      await bild('eingang');
      await druck('u');
      await bild('eingang_wahl');
      await druck('z');
      await warte(20);
      await bild('name');
      for (final x in ['r', 'o', 'r', 'o', 'z']) {
        await druck(x);
      }
      await bild('name_getippt');
      await starte(Routes.detektei, name: 'Ben');
      await warte(40);
      await bild('start');
      for (final x in ['u', 'r', 'r']) {
        await druck(x);
        await bild('start_$x');
      }
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  });
}
