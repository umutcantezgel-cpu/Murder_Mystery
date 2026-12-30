import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/maschinen.dart';
import 'package:mordakte/handgriffe/maschine_spiel.dart';

import '../../test/schriften.dart';

/// Bildwerkstatt: ein Bild aus `handwerk` in jeder Stufe, vor und mitten in jedem Schritt, quer und am Handy.
/// Keine Behauptungen; nur zum Ansehen.
/// Aufruf: SZENE='content/ermittlung/zartbitter/04.json|r_marmor' flutter test tool/bild/handwerk_stufen_test.dart
///   →  build/bild/zz_stufen_quer.png und zz_stufen_hoch.png
void main() {
  setUpAll(ladeSchriften);
  testWidgets('Stufen', (t) async {
    final [datei, id] = (Platform.environment['SZENE'] ?? '').split('|');
    final kapitel = jsonDecode(File(datei).readAsStringSync()) as Map<String, Object?>;
    final szene = ((kapitel['raetsel']! as List).cast<Map<String, Object?>>().firstWhere((r) => r['id'] == id)['szene']! as Map).cast<String, Object?>();
    await t.runAsync(() async {
      for (final hoch in const [false, true]) {
        final g = hoch ? const Size(100, 190) : const Size(178, 100), frei = hoch ? const Rect.fromLTRB(4, 26, 96, 164) : const Rect.fromLTRB(4, 14, 174, 90), px = hoch ? 3.4 : 4.0;
        final spiel = MaschinenSpiel(szene);
        final bild = Maschinenbild.von(szene['bild']! as String, frei, g);
        final rec = ui.PictureRecorder(), c = Canvas(rec), spalten = hoch ? 7 : 4;
        void zeige(int n) {
          c
            ..save()
            ..translate((n % spalten) * g.width * px, (n ~/ spalten) * g.height * px)
            ..clipRect(Offset.zero & g * px)
            ..scale(px)
            ..save()
            ..translate(bild.ecke.dx, bild.ecke.dy)
            ..scale(bild.m);
          final lage = Maschinenlage()..ruhig = true..lampe = frei.center;
          bild
            ..hinten(c, bild.alles)
            ..vorn(c, spiel, lage);
          c.restore();
          bild.licht(c, spiel, lage);
          c.restore();
        }

        var n = 0;
        zeige(n++);
        while (!spiel.geschafft && n < 80) {
          final s = spiel.jetzt!;
          for (final teil in s.teile) {
            spiel.fasse(teil);
            switch (s.art) {
              case Bedienung.ziehen || Bedienung.halten:
                // Ein Hebel kann auch zurückgehen, eine Klappe wieder zu.
                final d = s.nach - spiel.wert(teil);
                spiel.ziehe(d / 2, 9);
                zeige(n++);
                spiel.ziehe(d / 2, 9);
              case Bedienung.tragen:
                spiel.lege(trifft: true);
              case Bedienung.wischen:
                final v = bild.teile[teil]!.flecken.length;
                spiel.wische([for (var i = 0; i < v ~/ 2; i++) i], v);
                zeige(n++);
                spiel.wische([for (var i = 0; i < v; i++) i], v);
              case Bedienung.klopfen:
                for (var i = 0; i < s.mal; i++) {
                  spiel.klopfe();
                }
              case Bedienung.druecken:
                spiel.druecke();
                for (var i = 0; i < 600 && spiel.jetzt == s; i++) {
                  spiel.schritt(0.05);
                }
              default:
                for (var i = 0; i < 600 && spiel.jetzt == s; i++) {
                  // Beim Warten tut sich meist etwas: auch die Mitte zeigen.
                  if (s.art == Bedienung.warten && i == (s.sek * 10).round()) zeige(n++);
                  spiel
                    ..drehe(0.2, 0.05)
                    ..schritt(0.05);
                }
            }
          }
          zeige(n++);
        }
        final zeilen = (n + spalten - 1) ~/ spalten, b = await rec.endRecording().toImage((spalten * g.width * px).round(), (zeilen * g.height * px).round());
        File('build/bild/zz_stufen_${hoch ? 'hoch' : 'quer'}.png').writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      }
    });
  });
}
