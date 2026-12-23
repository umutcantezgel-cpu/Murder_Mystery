// Malt Tatortfotos und Porträts der Akten groß als PNG nach build/steam/, für die Steam-Bilder.
// Aufruf: flutter test tool/steam/tatortfotos.dart   (danach node tool/steam/bilder.mjs)
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/akte_bausteine.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';

/// Akten, deren Figuren auf der Pinnwand hängen.
const _akten = ['ravensmoor', 'nachtexpress', 'blue_palm'];

Future<void> _male(WidgetTester tester, String name, Widget kind, {required double faktor}) async {
  final flaeche = GlobalKey();
  await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: Center(child: RepaintBoundary(key: flaeche, child: kind))));
  await tester.runAsync(() async {
    final bild = await (flaeche.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: faktor);
    final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
    File('build/steam/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(daten!.buffer.asUint8List());
  });
}

void main() {
  for (final id in ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel']) {
    testWidgets('Tatortfoto $id', (tester) => _male(
          tester,
          id,
          SizedBox(width: 480, height: 320, child: AkteDeckel(akte: AkteInfo(id: id, titel: id, untertitel: '', ton: ''))),
          faktor: 3,
        ));
  }
  for (final akte in _akten) {
    final figuren = (jsonDecode(File('content/party/$akte/figuren.json').readAsStringSync()) as Map).values.whereType<List<Object?>>().expand((l) => l).whereType<Map<String, Object?>>();
    for (final f in figuren) {
      if (f['look'] == null || f['colorCode'] == null) continue;
      testWidgets('Porträt $akte ${f['id']}', (tester) => _male(
            tester,
            '${akte}_${f['id']}',
            Padding(
              padding: const EdgeInsets.all(12),
              child: MFotoabzug(
                look: LookDef.fromJson(renderLook(f)),
                groesse: 150,
                akzent: Color(int.parse((f['colorCode']! as String).substring(1), radix: 16) | 0xFF000000),
              ),
            ),
            faktor: 4,
          ));
    }
  }
}
