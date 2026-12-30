import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/boule/platz_bild.dart';
import 'package:mordakte/boule/platz_leute.dart';
import 'package:mordakte/boule/regeln.dart';
import 'package:mordakte/game/scene/figur_rig.dart' show Taetigkeit;
import 'package:mordakte/game/scene/figure_painter.dart' show FigureLook;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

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
    final leute = {for (final p in (jsonDecode(File('content/altstadt/stadt.json').readAsStringSync()) as Map)['leute'] as List) p['id'] as String: FigureLook.fromLook(LookDef.fromJson((p['look'] as Map).cast()))};
    void stelle(Platzbild b, {bool ende = false}) => b.gaeste.addAll([
      Platzgast(leute['mila']!, x: ende ? 0.62 : Platzgast.wartet.$1, y: ende ? 5.7 : Platzgast.wartet.$2)..reagiert(ende ? Taetigkeit.winken : Taetigkeit.hurra)..weiter(0.3)..blickX = ende ? -0.62 : 0.8..blickY = ende ? 0.9 : 0.45,
      if (ende) Platzgast(FigureLook.fromLook(const LookDef()), x: -0.62, y: 5.7)..reagiert(Taetigkeit.hurra)..weiter(0.3)..blickX = 0.62..blickY = 0.9,
      Platzgast(leute['rosa']!, x: 3.05, y: 10.12, sitzt: true)..blickX = -0.45..blickY = 0.85,
      Platzgast(leute['gustl']!, x: 4.15, y: 10.12, sitzt: true, versatz: 2)..blickX = -0.45..blickY = 0.85..reagiert(Taetigkeit.lachen)..weiter(0.3),
      Platzgast.gans(x: -4.3, y: 9.9),
    ]);

    Future<void> male(String name, Size s, Platzlicht licht, void Function(Platzbild) wie) async {
      final b = Platzbild()..welt = welt, k = Platzkulisse(licht), rec = ui.PictureRecorder();
      if (!name.startsWith('nah')) stelle(b, ende: name == 'ende');
      wie(b);
      // „wandert“ zeigt dasselbe, wie es mitten in einer Bewegung des Blicks gemalt wird.
      if (name.startsWith('wandert')) k.grund(Canvas(ui.PictureRecorder()), const Blick(y: 0, z: 1, neig: 0), s, (_, _) {});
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
    await male('wandert', pc, const Platzlicht('tag', 'clear'), (b) => b..hand = Seite.ich);
    await male('wandert_nah', pc, const Platzlicht('tag', 'clear'), (b) => b..blick = Blick.auf(0.1, 7.2));
    await male('ende', pc, const Platzlicht('tag', 'clear'), (b) {});
    await male('hoch', hoch, const Platzlicht('tag', 'clear'), (b) => b
      ..hand = Seite.ich
      ..ziel = (ziel: (art: Wurfart.schiessen, x: 0.25, y: 6.9), ring: 0.05, holtAus: true));
  });
}
