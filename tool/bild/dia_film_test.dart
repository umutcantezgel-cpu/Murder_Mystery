// Bildwerkstatt: die Bilder mit Regie (lib/party/dia_spiel.dart) als Bogen, eine Zeile je Bild und
// eine Spalte je Zeitpunkt: So sieht man, wer kommt, wen er ansieht und was er tut. Keine
// Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=gewoelbe WAS=einstimmung flutter test tool/bild/dia_film_test.dart
//   →  build/bild/film_<akte>_<was>.png
// WAS: einstimmung, einleitung oder ein Täter für die Rückblende. ZEITEN=1,4,8 in Sekunden.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/diashow_ansicht.dart';
import 'package:mordakte/party/diashow_regie.dart';
import 'package:mordakte/party/einleitungsbilder.dart';
import 'package:mordakte/party/einstimmungsbilder.dart';
import 'package:mordakte/party/rueckblendebilder.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

const _groesse = Size(560, 420);

void main() {
  setUpAll(echteSchriften);

  final akte = Platform.environment['AKTE'] ?? 'gewoelbe', was = Platform.environment['WAS'] ?? 'einstimmung';
  final zeiten = [for (final z in (Platform.environment['ZEITEN'] ?? '1,3.5,7').split(',')) double.parse(z)];
  testWidgets('$akte, $was', (t) async {
    t.view.physicalSize = _groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final daten = (await t.runAsync(() => PartyDaten.laden(rootBundle, fall: akte)))!;
    final show = switch (was) {
      'einstimmung' => einstimmungsbilder(daten),
      'einleitung' => einleitungsbilder(akte) ?? mitRegie(daten.diashow!),
      _ => rueckblendebilder(daten, was),
    }!;
    final rahmen = GlobalKey(), bilder = <ui.Image>[];
    final zeilen = [for (final (i, d) in show.dias.indexed) if (d.figuren.isNotEmpty) i];
    for (final nr in zeilen) {
      await t.pumpWidget(RepaintBoundary(
        key: rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(akte: AkteStil.fuer(akte)),
          home: DiashowAnsicht(daten: daten, show: show, nr: nr, abzug: false),
        ),
      ));
      var uhr = 0.0;
      for (final z in zeiten) {
        for (; uhr < z; uhr += 0.05) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.runAsync(() async => bilder.add(await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage()));
      }
    }
    await t.runAsync(() async {
      final r = ui.PictureRecorder(), c = Canvas(r), spalten = zeiten.length;
      for (final (i, b) in bilder.indexed) {
        c.drawImage(b, Offset(i % spalten * (_groesse.width + 6), i ~/ spalten * (_groesse.height + 6)), Paint());
      }
      final bogen = await r.endRecording().toImage((spalten * (_groesse.width + 6)).round(), (zeilen.length * (_groesse.height + 6)).round());
      final png = await bogen.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/film_${akte}_$was.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    await t.pumpWidget(const SizedBox());
  });
}
