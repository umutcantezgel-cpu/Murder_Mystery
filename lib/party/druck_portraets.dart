import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../game/detektiv_look.dart';
import '../ui/widgets/portrait.dart';

export '../game/detektiv_look.dart' show detektivLook;

// Porträts für die Druckfassung (Erzählerakte, Druckpaket): je Figur der Akte
// und für den Detektiv (`detektiv-w`, `detektiv-m`) ein Brustbild als PNG auf
// ruhigem, hellem Atelierhintergrund, aus demselben Zeichner wie im Spiel
// (PortraitPainter, Aussehen aus `renderLook`). Die App zeichnet sie beim
// Erstellen der Erzählerakte in 240 px, die Bildwerkstatt
// (`tool/bild/druck_portraets_test.dart`) für die Kommandozeile in 720 px.
//
// Warum 240 px: Die Browserprobe (Web-Build, 390 px) maß für die Erzählerakte mit
// 360 px im Mittel 20,7 s; ohne Ladekreis 8 bis 9 s, mit 240 px 5,2 bis 5,5 s, bei
// vierfach gedrosselter CPU (mittleres Handy) 19,9 statt 27,5 bis 31,5 s. Die
// JPEG-Umrechnung im Satz wächst mit der Fläche. Im PDF steht ein Porträt höchstens
// 86 pt breit (1,2 Zoll); 240 px sind dort rund 200 dpi.

/// Das Aussehen aller Porträts der Druckfassung: die Figuren der Akte in ihrer
/// Reihenfolge, dann `detektiv-w` und `detektiv-m`. Das Opfer bekommt keins.
Map<String, LookDef> druckLooks(Kanon kanon) {
  final detektiv = (kanon.figurenJson['detektiv'] as Map).cast<String, Object?>();
  return {
    for (final f in kanon.figuren) f['id'] as String: LookDef.fromJson(renderLook(f)),
    for (final g in ['w', 'm']) 'detektiv-$g': detektivLook(detektiv, g),
  };
}

/// Porträt als PNG mit [groesse] Pixeln Kantenlänge: heller, warmer
/// Atelierhintergrund mit sanfter Vignette, darauf die Büste.
Future<Uint8List> portraetPng(LookDef look, {double groesse = 360}) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final r = Rect.fromLTWH(0, 0, groesse, groesse);
  c.drawRect(
    r,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.35),
        radius: 1.05,
        colors: [Color(0xFFF4EDE0), Color(0xFFE2D6C1), Color(0xFFC9B99E)],
        stops: [0, 0.55, 1],
      ).createShader(r),
  );
  PortraitPainter(look: look, background: false, fein: false).paint(c, Size.square(groesse));
  final bild = await rec.endRecording().toImage(groesse.round(), groesse.round());
  try {
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  } finally {
    bild.dispose();
  }
}

/// Alle Porträts der Druckfassung ([druckLooks]) als PNG, Schlüssel wie in
/// `FestPortraets`, in der App 240 px (siehe oben). Zwischen zwei Bildern kommt
/// die Oberfläche zum Zug (im Browser gibt es keine Isolates): Eingaben und,
/// online am Gastgeber, der Raum laufen weiter.
Future<Map<String, Uint8List>> druckPortraets(Kanon kanon, {double groesse = 240}) async {
  final bilder = <String, Uint8List>{};
  for (final e in druckLooks(kanon).entries) {
    bilder[e.key] = await portraetPng(e.value, groesse: groesse);
    await Future<void>.delayed(Duration.zero);
  }
  return bilder;
}

/// Wie die App die Porträts für ihre Druckfassung zeichnet ([druckPortraets]);
/// Tests setzen hier kleine Ersatzbilder ein wie bei `dateiTeilenUeber`.
@visibleForTesting
Future<Map<String, Uint8List>> Function(Kanon kanon) druckPortraetsUeber = druckPortraets;

/// Die Porträts, die die App in die Erzählerakte setzt ([druckPortraetsUeber]).
Future<Map<String, Uint8List>> appDruckPortraets(Kanon kanon) => druckPortraetsUeber(kanon);
