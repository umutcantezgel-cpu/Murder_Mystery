// Bildwerkstatt: alle Stellen einer Akte zum Selbstsuchen, je Fallverlauf, einmal
// verdeckt und einmal mit allem, was man finden kann. Keine Behauptungen.
// Aufruf: AKTE=ravensmoor flutter test tool/bild/handarbeit_bogen_test.dart
//   →  build/bild/hand_<akte>_<stelle>_<nr>_<pfad|zu>.png   (GERAET=pc für quer, NUR=e2_1)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey();
final _pc = Platform.environment['GERAET'] == 'pc';

Future<void> _bild(WidgetTester t, String name) => t.runAsync(() async {
  final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: double.parse(Platform.environment['FEIN'] ?? '1'));
  final png = await b.toByteData(format: ui.ImageByteFormat.png);
  File('build/bild/hand_$name${_pc ? '_pc' : ''}.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  b.dispose();
});

/// Ohne Verstecke: nichts liegt darauf, nichts ist winzig oder verstaubt.
Map<String, Object?> _offen(Map<String, Object?> s) => {
  ...s,
  'licht': 'hell',
  'belag': null,
  'funde': [for (final f in s.liste('funde')) {...f, 'sicht': 'offen'}],
  'dinge': [for (final d in s.liste('dinge')) if (!d.ja('lose')) d],
};

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final akte = Platform.environment['AKTE'] ?? 'ravensmoor', nur = Platform.environment['NUR'] ?? '';
  testWidgets('Stellen', (t) async {
    t.view.physicalSize = _pc ? const Size(1280, 720) : const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final daten = (await t.runAsync(() => PartyDaten.laden(rootBundle, fall: akte)))!;
    final erm = daten.karte.ermittlung;
    Future<void> zeige(Map<String, Object?> szene, String name) async {
      await t.pumpWidget(RepaintBoundary(
        key: _rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: Scaffold(body: HandgriffSzene(key: ValueKey(name), szene: szene, onFertig: (_) {}, onZurueck: () {})),
        ),
      ));
      await t.pump(const Duration(milliseconds: 100));
      await _bild(t, '${akte}_$name');
    }

    for (final stelle in daten.handarbeit!.stellen.where((s) => s.startsWith(nur))) {
      final gesehen = <String>{};
      for (final pfad in erm.pfade) {
        for (final (i, s) in daten.handarbeit!.szenen(stelle, (f) => erm.gibtEs(f, pfad)).indexed) {
          if (i == 0 || !gesehen.contains('$stelle$i')) {
            if (gesehen.add('$stelle$i')) await zeige(s, '${stelle}_${i}_zu');
          }
          if (s['handgriff'] == 'nahaufnahme' && gesehen.add('$i${s['funde']}')) await zeige(_offen(s), '${stelle}_${i}_$pfad');
        }
      }
    }
  });
}
