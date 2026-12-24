// Der kurze Start im Browser (tool/webstart.py): Was nach dem ersten Bild kommt, darf die Startseite nicht brauchen.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/spaetschriften.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/filmplakat.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Die späten Schriften stehen mit denselben Dateien in der pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final MapEntry(key: name, value: dateien) in Spaetschriften.dateien.entries) {
      final block = RegExp('- family: $name\n      fonts:\n((?:        .*\n)+)').firstMatch('$pubspec\n')?.group(1);
      expect(block, isNotNull, reason: name);
      expect([for (final m in RegExp(r'- asset: (\S+)').allMatches(block!)) m.group(1)], dateien, reason: name);
    }
  });

  test('Die Seite hat genau eine Stelle für die Liste zum Vorladen', () {
    final marke = RegExp(r'/\*vorladen\*/ \{\};');
    expect(marke.allMatches(File('web/index.html').readAsStringSync()), hasLength(1));
    expect(File('build.sh').readAsStringSync(), contains('tool/webstart.py build/web'));
  });

  test('Jedes Plakat der Startseite liegt fertig bereit (tool/bild/plakate_klein.sh)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final id in ['haelfte', 'nacht', 'strasse', 'altstadt', 'buero', 'puppenhaus', for (final a in await AktenKatalog.laden()) a.id]) {
      expect(File(Plakatkunst.pfad(id)).existsSync(), isTrue, reason: id);
    }
  });

  for (final groesse in const [Size(1536, 730), Size(390, 844)]) {
    testWidgets('Die Startseite steht beim ersten Bild und kommt ohne die späten Schriften aus ($groesse)', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final meta = MetaStore.memory()..name = 'Test';
      await t.runAsync(() async {
        await kartenBereit(meta);
        await DetekteiSeite.vorladen();
      });
      await t.pumpWidget(
        MordakteApp(
          app: AppState(meta: meta, scenarios: {}),
        ),
      );
      // Kein weiteres Bild nötig: Das erste zeigt schon die lange Geschichte.
      expect(find.bySemanticsLabel('Die andere Hälfte'), findsWidgets);
      await t.pump(const Duration(seconds: 1));
      final schriften = <String>{};
      void sammle(InlineSpan s) => s.visitChildren((k) {
        if (k.style?.fontFamily case final f?) schriften.add(f);
        return true;
      });
      for (final p in t.renderObjectList<RenderParagraph>(find.byType(RichText, skipOffstage: false))) {
        sammle(p.text);
      }
      expect(schriften, isNotEmpty);
      expect(schriften.intersection(Spaetschriften.dateien.keys.toSet()), isEmpty);
    });
  }
}
