// Bildwerkstatt: die Rückblende im Finale als ganze Seite, ein Bild nach dem anderen mit seinem
// Absatz. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=gewoelbe PFAD=merle GERAET=pc flutter test tool/bild/rueckblende_seite_bogen_test.dart
//   →  build/bild/rueckblende_seite_<akte>_<pfad>_<gerät>.png
// Ohne PFAD jeder Täter der Akte, GERAET: pc, pc_klein, handy, quer. SPRACHE=en auf Englisch.
// ZEITEN=0.1,0.5,0.9 nimmt jedes Bild an diesen Stellen seiner Lesezeit auf, eine Zeile je Bild: So
// sieht man, wer kommt und wer geht.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/party/rueckblendebilder.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'pc': Size(1920, 1080), 'pc_klein': Size(1280, 720), 'handy': Size(390, 844), 'quer': Size(844, 390)};

void main() {
  setUpAll(echteSchriften);

  final akte = Platform.environment['AKTE'] ?? 'gewoelbe', geraet = Platform.environment['GERAET'] ?? 'pc_klein';
  testWidgets('Rückblende $akte, $geraet', (t) async {
    final kennung = Platform.environment['SPRACHE'] ?? 'de', groesse = _geraete[geraet]!;
    sprache.value = kennung;
    addTearDown(() => sprache.value = 'de');
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final daten = (await t.runAsync(() => PartyDaten.laden(rootBundle, fall: akte)))!;
    for (final pfad in Platform.environment['PFAD']?.split(',') ?? daten.kanon.pfade) {
      final s = neueSitzung(daten: daten, rollen: 7, pfad: pfad);
      spieleBis(s, PartyPhase.finale);
      final rahmen = GlobalKey(), bilder = <ui.Image>[];
      await t.pumpWidget(RepaintBoundary(
        key: rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(kennung),
          theme: buildMordakteTheme(akte: AkteStil.fuer(akte)),
          home: Scaffold(body: ListenableBuilder(listenable: s, builder: (context, _) => bildschirm(s))),
        ),
      ));
      for (var i = 0; i < 12 && find.byType(RueckblendeBilder).evaluate().isEmpty; i++) {
        await t.tap(find.byKey(const ValueKey('erzaehler-weiter')));
        await t.pump(const Duration(milliseconds: 400));
      }
      final anzahl = rueckblendebilder(daten, pfad)!.dias.length;
      final zeiten = [for (final z in (Platform.environment['ZEITEN'] ?? '0.45').split(',')) double.parse(z)];
      final absaetze = rueckblendeAbsaetze(daten, pfad, s.text('rueckblende.$pfad'))!;
      for (var i = 0; i < anzahl; i++) {
        var uhr = 0.0;
        final dauer = RueckblendeBilder.lesezeit(absaetze[i]).inMilliseconds / 1000;
        for (final z in zeiten) {
          for (; uhr < z * dauer; uhr += 0.05) {
            await t.pump(const Duration(milliseconds: 50));
          }
          await t.runAsync(() async => bilder.add(await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage()));
        }
        if (i + 1 < anzahl) await t.tap(find.byKey(const ValueKey('rueckblende-naechstes')));
      }
      await t.runAsync(() async {
        final spalten = zeiten.length > 1 ? zeiten.length : (groesse.width > groesse.height ? 2 : anzahl);
        final r = ui.PictureRecorder(), c = Canvas(r);
        for (final (i, b) in bilder.indexed) {
          c.drawImage(b, Offset(i % spalten * (groesse.width + 8), i ~/ spalten * (groesse.height + 8)), Paint());
        }
        final bogen = await r.endRecording().toImage((spalten * (groesse.width + 8)).round(), ((bilder.length / spalten).ceil() * (groesse.height + 8)).round());
        final png = await bogen.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/rueckblende_seite_${akte}_${pfad}_$geraet.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
      await t.pumpWidget(const SizedBox());
      s.dispose();
    }
  });
}
