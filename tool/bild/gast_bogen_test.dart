// Bildwerkstatt: die Seite eines Gastes, der am eigenen Handy ermittelt.
// Keine Behauptungen; nur zum Ansehen. Aufruf:
//   flutter test tool/bild/gast_bogen_test.dart  →  build/bild/gast_<schritt>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/abend/online_hilfe.dart';
import '../../test/party_widgets/hilfe.dart' show echteSchriften;

void main() {
  setUpAll(() async {
    await echteSchriften();
    final flutter = Platform.environment['FLUTTER_ROOT'];
    final symbole = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    }
  });

  testWidgets('Gast ermittelt', (t) async {
    final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber');
    final ben = LiveGast(raum, spielerId: 'g1');
    final rahmen = GlobalKey();
    await zeigeImThema(t, (c) => RepaintBoundary(key: rahmen, child: gastSeiteLive(ben)), groesse: const Size(390, 844));
    var nr = 0;
    Future<void> bild(String name) async {
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/gast_${nr++}$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> lauf(double sekunden) async {
      for (var i = 0; i < sekunden * 20; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    spieleBisSitz(raum, 'entscheidungen', detektiv: 'g1', leiter: 'gastgeber', ersteEntscheidung: true);
    ben.geaendert();
    await lauf(8);
    await bild('wahl');
    // Auf der Karte wählen: die Person rechts unten antippen.
    await t.tapAt(t.getTopLeft(find.byKey(const ValueKey('gast-karte'))) + const Offset(253, 165));
    await lauf(2);
    await bild('vorschlag');
    final ja = find.byKey(const ValueKey('option-bestaetigen'));
    await t.ensureVisible(ja);
    await t.tap(ja);
    ben.geaendert();
    await lauf(0.5);
    await t.ensureVisible(find.byKey(const ValueKey('gast-karte')));
    await lauf(1.5);
    await bild('weg');
    await lauf(5);
    await bild('aktion');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
