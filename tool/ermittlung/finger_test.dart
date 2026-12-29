// Schlägt jede Seite am Handy auf, rollt sie durch und nennt alles, was sich antippen lässt und dafür zu klein ist, was für
// Vorlesehilfen keinen Namen hat, und Paare, die einander die Fläche nehmen. Gemessen wird die Fläche, die wirklich reagiert.
//   flutter test --no-pub tool/ermittlung/finger_test.dart
// NUR=/buero,/zeitung nennt einzelne Seiten, GROESSE=360x640 das Bild, MASS=48 das kleinste Maß (sonst 40), SPRACHE=en.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/einmal.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';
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
      final funde = <String>{}, bild = Offset.zero & Size(breite, hoehe);
      void miss() {
        void geh(SemanticsNode n, Matrix4 lage, Rect sicht) {
          final hier = n.transform == null ? lage : lage.multiplied(n.transform!);
          final d = n.getSemanticsData();
          if (!d.flagsCollection.isHidden && d.hasAction(SemanticsAction.tap)) {
            final r = MatrixUtils.transformRect(hier, n.rect);
            final ganz = r.left >= 1 && r.top >= 1 && r.right <= bild.right - 1 && r.bottom <= bild.bottom - 1;
            final name = [d.label, d.tooltip, d.value].where((x) => x.isNotEmpty).join(' ').replaceAll('\n', ' ');
            final kurz = name.length > 50 ? '${name.substring(0, 50)} …' : name;
            // Was am Rand einer Liste halb abgeschnitten ist, kommt beim Rollen noch ganz.
            final schmal = r.width < mass && r.left > sicht.left + 1 && r.right < sicht.right - 1, flach = r.height < mass && r.top > sicht.top + 1 && r.bottom < sicht.bottom - 1;
            if (ganz && !n.isMergedIntoParent) {
              if (schmal || flach) funde.add('klein „$kurz“ ${r.width.round()}x${r.height.round()}');
              if (name.isEmpty) funde.add('ohne Namen bei ${r.left.round()}, ${r.top.round()}, ${r.width.round()}x${r.height.round()}');
            }
          }
          n.visitChildren((k) {
            geh(k, hier, k.parentPaintClipRect == null ? sicht : sicht.intersect(MatrixUtils.transformRect(k.transform == null ? hier : hier.multiplied(k.transform!), k.parentPaintClipRect!)));
            return true;
          });
        }

        final wurzel = t.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
        if (wurzel != null) geh(wurzel, Matrix4.identity(), bild);
      }

      miss();
      // Halb verdeckte Zeilen am Rand messen nur, was zu sehen ist: zwei Runden mit krummem Schritt gleichen das aus.
      final listen = [for (final e in find.byType(Scrollable).evaluate()) ((e as StatefulElement).state as ScrollableState).position];
      final erste = funde.toSet();
      for (final p in listen.where((p) => p.axis == Axis.vertical && p.hasContentDimensions && p.maxScrollExtent > 0).take(2)) {
        for (var y = 0.0; y < p.maxScrollExtent && y < 9000; y += hoehe * 0.37) {
          if (!p.hasContentDimensions) break;
          p.jumpTo(y.clamp(0, p.maxScrollExtent));
          await warte(2);
          miss();
        }
      }
      // Dieselbe Fläche, einmal ganz und einmal angeschnitten: Es zählt die größte.
      final groesste = <String, (double, String)>{};
      for (final f in {...erste, ...funde}) {
        final m = RegExp(r'^klein „(.*)“ (\d+)x(\d+)$').firstMatch(f);
        if (m == null) {
          groesste[f] = (0, f);
        } else {
          final flaeche = double.parse(m[2]!) * double.parse(m[3]!);
          if (flaeche > (groesste[m[1]!]?.$1 ?? 0)) groesste[m[1]!] = (flaeche, f);
        }
      }
      stdout.writeln('$weg: ${groesste.isEmpty ? 'gut' : groesste.values.map((x) => x.$2).join(' | ')}');
      for (Object? f = t.takeException(); f != null; f = t.takeException()) {
        stdout.writeln('$weg: $f');
      }
      horcher.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }
}
