import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart' show Sprecher;
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, renderLook;

import '../../test/party_widgets/hilfe.dart';

/// Eine Szene zum Stillhalten (`handgriff: "stille"`) von Anfang bis Ende, quer und am Handy. Keine Behauptungen, nur zum Ansehen.
/// Aufruf: SZENE='content/ermittlung/zartbitter/05.json|r_tuer' AKTE=zartbitter flutter test --no-pub tool/bild/stille_bogen_test.dart
///   →  build/bild/stille_quer_*.png und stille_hoch_*.png
void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final u = Platform.environment;
  for (final hoch in [false, true]) {
    testWidgets(hoch ? 'hoch' : 'quer', (t) async {
      final [datei, id] = (u['SZENE'] ?? '').split('|');
      final kapitel = jsonDecode(File(datei).readAsStringSync()) as Map<String, Object?>;
      final szene = ((kapitel['raetsel']! as List).cast<Map<String, Object?>>().firstWhere((r) => r['id'] == id)['szene']! as Map).cast<String, Object?>();
      final figuren = (jsonDecode(File('content/party/${u['AKTE'] ?? 'schlosskeller'}/figuren.json').readAsStringSync())['figuren'] as List).cast<Map<String, dynamic>>();
      Sprecher? wer(String id) => switch (figuren.where((f) => f['id'] == id).firstOrNull) {
        null => null,
        final f => (name: '${f['name']}', rolle: '', look: LookDef.fromJson(renderLook(f.cast<String, Object?>()))),
      };
      final k = GlobalKey();
      t.view.physicalSize = hoch ? const Size(390, 844) : const Size(1280, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        RepaintBoundary(
          key: k,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: Scaffold(body: HandgriffSzene(szene: szene, leute: wer, onFertig: (_) {}, onZurueck: () {})),
          ),
        ),
      );
      var n = 0;
      Future<void> bild() async {
        final b = await t.runAsync(() async {
          final i = await (k.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          return (await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
        });
        File('build/bild/stille_${hoch ? 'hoch' : 'quer'}_${n++}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(b!);
      }

      Future<void> warte(double sek) async {
        for (var i = 0; i < sek * 20; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      final weile = (szene['weile'] as num? ?? 5.5).toDouble(), momente = (szene['momente']! as List).length;
      await warte(1.2);
      await bild();
      for (var i = 0; i < momente; i++) {
        await warte(i == momente - 1 ? weile - 0.6 : weile);
        await bild();
      }
      for (var i = 0; i < 4; i++) {
        await warte(1.3);
        await bild();
      }
      await warte(4);
    });
  }
}
