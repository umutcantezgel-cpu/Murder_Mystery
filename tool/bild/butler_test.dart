// Bildwerkstatt: jede kleine Aufgabe aus „Der Butler war’s!“, mittendrin, geschafft und daneben.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/butler_test.dart   →  build/bild/butler_aufgaben_<n>.png
//   NUR=tee,katze nur diese, SCHWER=2, SAAT=3, BREIT=1 im Querformat.
//   HOCH=1 alle auf einem Blatt, so hoch wie ein Handy  →  build/bild/butler_hoch.png
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/aufgabe.dart';
import 'package:mordakte/butler/pinsel.dart';
import 'package:mordakte/butler/werk.dart';

import '../../test/butler/aufgaben_test.dart' show butlerworte;
import '../../test/butler/koenner.dart';
import '../../test/party_widgets/hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(echteSchriften);
  test('Aufgaben', () async {
    final um = Platform.environment, nur = (um['NUR'] ?? '').split(',').where((s) => s.isNotEmpty).toList(), schwer = int.parse(um['SCHWER'] ?? '1'), saat = int.parse(um['SAAT'] ?? '3'), breit = um['BREIT'] == '1';
    final namen = nur.isEmpty ? aufgaben.keys.toList() : nur, ganz = breit ? const Rect.fromLTRB(-160, 0, 560, 400) : const Rect.fromLTRB(0, -60, 400, 460);
    Aufgabe neu(String n) => baue(n, (schwer: schwer, z: math.Random(saat), worte: butlerworte));
    if (um['HOCH'] == '1') return _hoch(nur.isEmpty ? [...aufgaben.keys, ...hauptgaenge.keys] : nur, neu);
    const jeBlatt = 6, mass = 0.62;
    final zelle = ganz.size * mass;
    for (var b = 0; b * jeBlatt < namen.length; b++) {
      final teil = namen.skip(b * jeBlatt).take(jeBlatt).toList(), r = ui.PictureRecorder(), c = Canvas(r);
      for (final (i, name) in teil.indexed) {
        for (var art = 0; art < 3; art++) {
          final a = neu(name), h = Hand(), k = Koenner(a, h);
          if (art < 2) {
            // Mittendrin und geschafft: der Könner spielt.
            while (a.offen && a.t < a.dauer * (art == 0 ? 0.42 : 1)) {
              k.tick(1 / 60);
              a.vergeht(1 / 60, h);
            }
          } else {
            while (a.offen && a.t < a.dauer) {
              if (a.griff == Griff.nichts && a.t > 2.6) a.druck(null);
              if (a.griff != Griff.nichts && a.t > a.dauer * 0.4 && a.t < a.dauer * 0.4 + 0.02) a.druck(const Offset(200, 200));
              a.vergeht(1 / 60, h);
            }
          }
          if (art > 0) {
            a.ausgang ??= art == 1 ? a.durchhalten : false;
            for (var n = 0; n < 34; n++) {
              a.vergeht(1 / 60, h);
            }
          }
          c.save();
          c.translate((i % 3) * (zelle.width * 3 + 14) + art * (zelle.width + 2), (i ~/ 3) * (zelle.height + 14));
          c.scale(mass);
          c.translate(-ganz.left, -ganz.top);
          c.clipRect(ganz);
          a.maleHinten(c, ganz);
          a.male(c, ganz);
          c.drawRect(const Rect.fromLTWH(0, 0, 400, 400), stift(const Color(0x22FFFFFF), 1));
          schrift(c, '$name ${a.ausgang == null ? '' : (a.ausgang! ? 'gut' : 'daneben')}', Offset(200, ganz.top + 18), 20, const Color(0xFFFFFFFF));
          c.restore();
        }
      }
      final bild = await r.endRecording().toImage(((zelle.width * 3 + 14) * math.min(3, teil.length)).round(), ((zelle.height + 14) * (teil.length / 3).ceil()).round()), png = await bild.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/butler_aufgaben_${b + 1}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    }
  });
}

Future<void> _hoch(List<String> namen, Aufgabe Function(String) neu) async {
  const ganz = Rect.fromLTRB(0, -244, 400, 622), mass = 0.5, jeZeile = 12;
  final r = ui.PictureRecorder(), c = Canvas(r);
  for (final (i, name) in namen.indexed) {
    final a = neu(name), h = Hand(), k = Koenner(a, h);
    while (a.offen && a.t < a.dauer * 0.42) {
      k.tick(1 / 60);
      a.vergeht(1 / 60, h);
    }
    c.save();
    c.translate(i % jeZeile * (400 * mass + 4), i ~/ jeZeile * (ganz.height * mass + 4));
    c.scale(mass);
    c.translate(-ganz.left, -ganz.top);
    c.clipRect(ganz);
    a.maleHinten(c, ganz);
    a.male(c, ganz);
    schrift(c, name, Offset(200, ganz.top + 24), 30, const Color(0xFFFFFFFF));
    c.restore();
  }
  final bild = await r.endRecording().toImage((jeZeile * (400 * mass + 4)).round(), ((namen.length / jeZeile).ceil() * (ganz.height * mass + 4)).round()), png = await bild.toByteData(format: ui.ImageByteFormat.png);
  File('build/bild/butler_hoch.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}
