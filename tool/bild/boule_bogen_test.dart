import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/boule/platz_bild.dart';
import 'package:mordakte/boule/regeln.dart';

/// Der Bouleplatz bei jedem Licht und Wetter, nach `build/bild/boule_<name>.png`:
/// `flutter test --no-pub tool/bild/boule_bogen_test.dart`
void main() {
  testWidgets('Bouleplatz', (tester) async {
    final r = math.Random(3), welt = Boulewelt(const Platz(), [Kugel(0, null, x: 0.1, y: 7.2)]);
    for (var i = 0; i < 5; i++) {
      welt
        ..wirf(Kugel(i + 1, i.isEven ? Seite.ich : Seite.gegner), (art: i == 3 ? Wurfart.rollen : Wurfart.legen, x: 0.2 + r.nextDouble() * 0.9 - 0.45, y: 6.8 + r.nextDouble() * 0.8))
        ..zuEnde();
    }
    Future<void> male(String name, Size s, Platzlicht licht, void Function(Platzbild) wie) async {
      final b = Platzbild()..welt = welt, k = Platzkulisse(licht), rec = ui.PictureRecorder();
      wie(b);
      Platzmaler(b, k, schrift: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w700), akzent: const Color(0xFFE8604C)).paint(Canvas(rec), s);
      await tester.runAsync(() async {
        final bild = await rec.endRecording().toImage(s.width.round(), s.height.round()), daten = await bild.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/boule_$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(daten!.buffer.asUint8List());
      });
    }

    const pc = Size(1280, 720), hoch = Size(390, 844);
    await male('zielen', pc, const Platzlicht('tag', 'clear'), (b) => b
      ..hand = Seite.ich
      ..ziel = (ziel: (art: Wurfart.legen, x: 0.25, y: 6.9), ring: 0.3, holtAus: false));
    await male('nah', pc, const Platzlicht('tag', 'clear'), (b) => b
      ..blick = Blick.auf(0.1, 7.2)
      ..zaehlt = {welt.reihe(Seite.ich).first.nr}
      ..band = (kugel: welt.reihe(Seite.ich).first, text: '23 cm'));
    await male('abend', pc, const Platzlicht('abend', 'clear'), (b) => b
      ..hand = Seite.gegner
      ..arm = -0.5);
    await male('schnee', pc, const Platzlicht('daemmerung', 'snow'), (b) => b
      ..hand = Seite.ich
      ..arm = 0.4
      ..ziel = (ziel: (art: Wurfart.rollen, x: -0.25, y: 7.6), ring: 0.3, holtAus: true));
    await male('regen', pc, const Platzlicht('tag', 'rain'), (b) => b
      ..blick = Blick.zwischen(Blick.werfen, Blick.auf(0.1, 7.2), 0.5));
    await male('hoch', hoch, const Platzlicht('tag', 'clear'), (b) => b
      ..hand = Seite.ich
      ..ziel = (ziel: (art: Wurfart.schiessen, x: 0.25, y: 6.9), ring: 0.05, holtAus: true));
  });
}
