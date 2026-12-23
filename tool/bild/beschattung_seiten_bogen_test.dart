// Bildwerkstatt: alle Seiten eines Beschattungsauftrags, vom Gespräch bis zum Album.
// Aufruf: AUFTRAG=mittwoch GERAET=hoch|quer|pc flutter test tool/bild/beschattung_seiten_bogen_test.dart
//   →  build/bild/schatten_<gerät>_*.png. Ein Gerät je Aufruf.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/beschattung/durchspielen.dart';
import '../../test/beschattung/hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1440, 810)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });
  final env = Platform.environment, g = env['GERAET'] ?? 'hoch';
  testWidgets('Beschattung, Seiten $g', (t) async {
    if (g == 'pc') debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    t.view.physicalSize = _geraete[g]!;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final rahmen = GlobalKey();
    await spieleDurch(
      t,
      auftraege().firstWhere((a) => a.id == (env['AUFTRAG'] ?? 'mittwoch')),
      rahmen: rahmen,
      bild: (name) async {
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pump(const Duration(milliseconds: 200));
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: g == 'pc' ? 1 : 2);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/bild').createSync(recursive: true);
          File('build/bild/schatten_${g}_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      },
    );
    debugDefaultTargetPlatformOverride = null;
  });
}
