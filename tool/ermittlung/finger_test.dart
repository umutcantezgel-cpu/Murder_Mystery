// Schlägt jede Seite am Handy auf, rollt sie durch und nennt alles, was sich antippen lässt und dafür zu klein ist, was für
// Vorlesehilfen keinen Namen hat. Was sich auf den Seiten erst öffnet, sieht FINGER=1 vor affe.py.
//   flutter test --no-pub tool/ermittlung/finger_test.dart
// NUR=/buero,/zeitung nennt einzelne Seiten, GROESSE=360x640 das Bild, MASS=48 das kleinste Maß (sonst 40), SPRACHE=en.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/einmal.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';
import 'flaechen.dart';
import 'wege.dart';

const _weitere = ['/ermittlung/geschichte/01', '/ermittlung/ravensmoor/01', '/beschattung/mittwoch', '/geschichte/radio/1', '/einsatz/ravensmoor_1'];

void main() {
  final umgebung = Platform.environment, nur = umgebung['NUR']?.split(','), mass = double.parse(umgebung['MASS'] ?? '40');
  final [breite, hoehe] = (umgebung['GROESSE'] ?? '360x760').split('x').map(double.parse).toList();
  setUpAll(() async {
    app.sprache.value = umgebung['SPRACHE'] ?? 'de';
    await ladeSchriften();
  });

  for (final weg in {...alleWege, ..._weitere}) {
    if (nur != null && !nur.contains(weg)) continue;
    testWidgets(weg, (t) async {
      rootBundle.clear();
      Einmal.vergissAlles();
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = Size(breite, hoehe);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final horcher = t.ensureSemantics();
      final stand = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
      await t.runAsync(() => t.pumpWidget(MordakteApp(app: stand, initialLocation: weg)));
      Future<void> warte(int bilder) async {
        for (var i = 0; i < bilder; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 6)));
          await t.pump(const Duration(milliseconds: 60));
        }
      }

      await warte(24);
      final flaechen = Flaechen(t, mass: mass)..miss();
      final listen = [for (final e in find.byType(Scrollable).evaluate()) ((e as StatefulElement).state as ScrollableState).position];
      for (final p in listen.where((p) => p.axis == Axis.vertical && p.hasContentDimensions && p.maxScrollExtent > 0).take(2)) {
        for (var y = 0.0; y < p.maxScrollExtent && y < 9000; y += hoehe * 0.37) {
          if (!p.hasContentDimensions) break;
          p.jumpTo(y.clamp(0, p.maxScrollExtent));
          await warte(2);
          flaechen.miss();
        }
      }
      stdout.writeln('$weg: ${flaechen.funde.isEmpty ? 'gut' : flaechen.funde.join(' | ')}');
      for (Object? f = t.takeException(); f != null; f = t.takeException()) {
        stdout.writeln('$weg: $f');
      }
      horcher.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }
}
