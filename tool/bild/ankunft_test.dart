// Bildwerkstatt: „Die Ankunft“, der selbst gespielte Anfang eines Falls. Spielt den ganzen Ablauf und knipst jeden
// Augenblick am Anfang, mitten in der Tat und am Ende.
// Aufruf: KAPITEL=ravensmoor_01 flutter test --no-pub tool/bild/ankunft_test.dart   →  build/bild/ankunft/<kapitel>_<groesse>_<nn><a|b|c>.png
//   GROESSE=1536x864,390x844   SPRACHE=en   NUR=2,5 (nur diese Augenblicke knipsen)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/ankunft/ankunft.dart';
import 'package:mordakte/geschichte/ankunft/stand.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  final u = Platform.environment;
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  for (final kapitel in (u['KAPITEL'] ?? Ankunft.kapitelMit.join(',')).split(',')) {
    for (final groesse in (u['GROESSE'] ?? '1536x864,390x844').split(',')) {
      testWidgets('Ankunft $kapitel $groesse', (t) async {
        final [b, h] = [for (final z in groesse.split('x')) double.parse(z)];
        final rahmen = GlobalKey(), spr = u['SPRACHE'] ?? 'de', nur = u['NUR']?.split(',').map(int.parse).toSet();
        t.view.physicalSize = Size(b, h) * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        sprache.value = spr;
        Ankunft.an = true;
        addTearDown(() => Ankunft.an = false);
        final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
        var fertig = false;
        Future<void> knips(int i, String was) async {
          if (nur != null && !nur.contains(i)) return;
          await t.runAsync(() async {
            final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: b > 900 ? 1 : 1.3);
            final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
            File('build/bild/ankunft/${kapitel}_${groesse}_${'$i'.padLeft(2, '0')}$was.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(daten!.buffer.asUint8List());
          });
        }

        Future<void> warte(double s) async {
          for (var i = 0; i < s * 30; i++) {
            await t.pump(const Duration(microseconds: 33333));
          }
        }

        await t.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: RepaintBoundary(
              key: rahmen,
              child: Scaffold(
                body: AkteThema(
                  akte: kapitel.replaceFirst(RegExp(r'_\d+$'), ''),
                  child: Builder(
                    builder: (context) => Ankunft(kapitel: g.kapitel, bild: Ankunft.zu(context, g.kapitel, detektivAussehen(MetaStore.memory()))!, onFertig: () => fertig = true, onRaus: () {}),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        final stand = t.state<AnkunftState>(find.byType(Ankunft)).stand, ablauf = t.widget<Ankunft>(find.byType(Ankunft)).bild.ablauf;
        for (var i = 0; i < ablauf.length; i++) {
          for (var k = 0; k < 900 && stand.i < i; k++) {
            await warte(0.1);
          }
          expect(stand.i, i);
          await warte(1.4);
          await knips(i, 'a');
          final tat = ablauf[i].tat;
          if (tat != null) {
            while (find.byKey(const ValueKey('ankunft-tat')).evaluate().isEmpty) {
              await warte(0.2);
            }
            final laeuft = tat.griff == Griff.halten || tat.griff == Griff.ziehen;
            for (var n = 0; n < tat.mal + 4 && stand.fertigHer(i) < 0; n++) {
              for (var k = 0; k < 90 && tat.griff == Griff.treffen && stand.pendel.abs() > 0.15; k++) {
                await warte(0.034);
              }
              await t.tap(find.byKey(const ValueKey('ankunft-tat')));
              await warte(laeuft ? tat.dauer * 0.5 : 0.5);
              if (n == (tat.mal - 1) ~/ 2) await knips(i, 'b');
              if (laeuft) await warte(tat.dauer * 0.5 + 1.5);
              await warte(tat.griff == Griff.wischen ? 0.4 : tat.pause);
              if (n == 0 && tat.mal > 1) await knips(i, 'd');
            }
            expect(stand.fertigHer(i), greaterThanOrEqualTo(0), reason: 'Augenblick $i');
            await warte(0.7);
            await knips(i, 'c');
            await warte(ablauf[i].nach - 1.1);
            if (stand.i == i) await knips(i, 'e');
          } else {
            await warte(3);
            if (stand.i == i) await knips(i, 'c');
          }
        }
        await warte(25);
        expect(fertig, isTrue);
      });
    }
  }
}
