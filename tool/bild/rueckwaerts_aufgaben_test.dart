// Bildwerkstatt: jede Aufgabe aus „Einbruch rückwärts“, links Rolle null, rechts Rolle eins, mittendrin.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/rueckwaerts_aufgaben_test.dart   →  build/bild/rueckwaerts_<n>.png
//   NUR=lampe,tragen nur diese, STUFE=2, SAAT=3, BEI=9.5 (Sekunden), HOCH=1 im Handyformat.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/pinsel.dart';
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/aufgaben/foto.dart';
import 'package:mordakte/rueckwaerts/gespann.dart';
import 'package:mordakte/rueckwaerts/werkstatt.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/party_widgets/hilfe.dart';
import '../../test/rueckwaerts/oma_test.dart' show gespraech;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(echteSchriften);
  test('Aufgaben', () async {
    final um = Platform.environment, nur = (um['NUR'] ?? '').split(',').where((s) => s.isNotEmpty).toList(), stufe = int.parse(um['STUFE'] ?? '1'), saat = int.parse(um['SAAT'] ?? '3'), bei = double.parse(um['BEI'] ?? '9.4');
    final arten = [for (final a in Art.values) if (nur.isEmpty || nur.contains(a.name)) a], ganz = um['HOCH'] == '1' ? const Rect.fromLTRB(0, -110, 400, 460) : const Rect.fromLTRB(-10, -30, 410, 430);
    const jeBlatt = 6, mass = 0.78;
    final zelle = ganz.size * mass;
    for (var b = 0; b * jeBlatt < arten.length; b++) {
      final teil = arten.skip(b * jeBlatt).take(jeBlatt).toList(), r = ui.PictureRecorder(), c = Canvas(r);
      for (final (i, art) in teil.indexed) {
        final a = baueAufgabe(art, saat, stufe, () => gespraech), zweite = <Kopf>[];
        final g = Gespann(
          aufgabe: a,
          rolle: 0,
          onTu: (r, was) {
            if (was.first != 'laut' && a.darf(r, was)) a.tu(r, was);
          },
          onSag: (_, _) {},
          onRuf: (r) => zweite.firstOrNull?.gerufen(r),
          onKlang: (_, _) {},
          look: const [LookDef(coat: '#b4553f', hat: 'none'), LookDef(coat: '#3f7a6a', hair: '#2b1d22')],
          wirt: gaeste[4],
        );
        if (g.posten is! FotoPosten) zweite.add(baueKopf(g.posten, saat + 1));
        while (!a.fertig && g.posten.t < bei) {
          g.vergeht(1 / 60);
          zweite.firstOrNull?.vergeht(1 / 60);
        }
        for (final p in [g.posten, g.ihrPosten]) {
          c.save();
          c.translate((i % 3) * (zelle.width * 2 + 16) + p.rolle * (zelle.width + 3), (i ~/ 3) * (zelle.height + 14));
          c.scale(mass);
          c.translate(-ganz.left, -ganz.top);
          c.clipRect(ganz);
          p.maleHinten(c, ganz);
          p.male(c, ganz);
          c.restore();
        }
      }
      final bild = await r.endRecording().toImage(((zelle.width * 2 + 16) * math.min(3, teil.length)).round(), ((zelle.height + 14) * (teil.length / 3).ceil()).round()), png = await bild.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/rueckwaerts_${b + 1}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    }
  });
}
