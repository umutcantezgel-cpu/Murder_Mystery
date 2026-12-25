// Alle Funde der langen Kapitel, wie sie im Notizbuch und an der Fallwand hängen: Passt das Bild zum Titel?
//   →  build/bild/fundbilder_<akte>.png   (AKTE=geschichte für eine Akte, NUR=wort für Kennungen mit diesem Wort)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/beweiskarte.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  testWidgets('Bogen', (t) async {
    await t.runAsync(echteSchriften);
    final alle = (await t.runAsync(Ermittlungen.verzeichnis))!, nur = Platform.environment['NUR'], akte = Platform.environment['AKTE'];
    final jeAkte = <String, List<Fakt>>{};
    for (final id in alle.kapitel) {
      final k = (await t.runAsync(() => alle.lade(id, mitgenommen: const {})))!.kapitel;
      for (final f in k.fakten) {
        if (f.art == FaktArt.ding && (akte == null || f.akte == akte) && (nur == null || f.id.contains(nur))) (jeAkte[f.akte] ??= []).add(f);
      }
    }
    for (final MapEntry(:key, value: funde) in jeAkte.entries) {
      const spalten = 14;
      final schluessel = GlobalKey();
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(spalten * 172, (funde.length / spalten).ceil() * 220);
      await t.pumpWidget(MaterialApp(
        theme: buildMordakteTheme(),
        home: RepaintBoundary(
          key: schluessel,
          child: ColoredBox(
            color: const Color(0xFF2A211B),
            child: Wrap(children: [
              for (final (i, f) in funde.indexed)
                Container(width: 156, height: 204, margin: const EdgeInsets.all(8), child: Beweispapier(art: f.art, hell: false, child: ClipRect(child: Beweiskarte(f, nummer: i + 1)))),
            ]),
          ),
        ),
      ));
      await t.pump();
      final bild = await t.runAsync(() => (schluessel.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage());
      final png = await t.runAsync(() => bild!.toByteData(format: ui.ImageByteFormat.png));
      File('build/bild/fundbilder_$key.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    }
  });
}
