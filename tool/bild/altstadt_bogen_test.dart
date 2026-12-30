// Bildwerkstatt: die freie Altstadt auf ihrer echten Seite.
// Aufruf: [GERAET=hoch|quer|pc] SZENEN="tag/zeit/ort/was …" flutter test tool/bild/altstadt_bogen_test.dart
//   →  build/bild/altstadt_<gerät>_<nummer>_<was>.png
// zeit: 0 Tag, 1 Dämmerung, 2 Abend. ort: Name aus raeume.json oder `x,y`.
// was: eingang (Karte über den Aufträgen), strasse, blende, sucher, buch0 bis buch4, buero, gehen, sitz, rede:<wer>, antwort:<wer>, geh:<gefallen> (letzter Schritt läuft),
// klient, erzaehlt, fall:<gelöste Fälle> (Notizbuch), schatten:<kopf>, spur:<vorfall>:<zug>,
// kleid:<id>.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/boule.dart';
import 'package:mordakte/altstadt/boulespiel.dart';
import 'package:mordakte/boule/platz_bild.dart' show Kugelart;
import 'package:mordakte/altstadt/faelle.dart';
import 'package:mordakte/altstadt/karte.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/schach/regeln.dart';
import 'package:mordakte/altstadt/stand.dart';

import '../../test/altstadt/hilfe.dart';
import '../../test/altstadt/seiten.dart';
import '../../test/party_widgets/hilfe.dart';

const _geraete = {'hoch': Size(390, 844), 'quer': Size(844, 390), 'pc': Size(1440, 810)};

void main() {
  setUpAll(() async {
    await echteSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (symbole.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  final env = Platform.environment, g = env['GERAET'] ?? 'quer', stadt = stadtInhalt();
  for (final (nr, szene) in (env['SZENEN'] ?? '0/0/tuer_nord_2/strasse').split(' ').indexed) {
    final [tag, zeit, ort, was] = szene.split('/');
    testWidgets('Altstadt $g $szene', (t) async {
      if (g == 'pc') debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      t.view.physicalSize = _geraete[g]! * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final rahmen = GlobalKey();
      final [art, ...rest] = was.split(':');
      final kleinerFall = const {'klient', 'erzaehlt', 'fall', 'schatten', 'spur'}.contains(art);
      final stand = kleinerFall ? bekannterStand(stadt, faelle: int.tryParse(rest.firstOrNull ?? '') ?? 9) : Stadtstand();
      stand
        ..tag = int.parse(tag)
        ..zeit = int.parse(zeit);
      if (was.startsWith('buch') && !was.startsWith('buch5') || was == 'buero') {
        stand
          ..offen.addAll({for (final g in stadt.gefallen.take(4)) g.id: 0})
          ..erledigt.addAll([for (final g in stadt.gefallen.skip(4).take(9)) g.id])
          ..gehoert.addAll([for (final m in stadt.leute.values.take(16)) for (final p in m.geschichten.take(3)) p.id])
          ..tasche.addAll(stadt.fundsachen.keys.take(4))
          ..kleider.addAll(stadt.kleider.keys.take(5));
      }
      if (art == 'kleid') {
        stand
          ..kleider.addAll(stadt.kleider.keys)
          ..kleid = rest.single;
      }
      if (was.startsWith('geh:')) {
        final g = stadt.gefallen.firstWhere((g) => g.id == was.substring(4));
        final i = g.schritte.lastIndexWhere((s) => s.buehne.isNotEmpty);
        stand
          ..offen[g.id] = i < 0 ? 0 : i
          ..erledigt.addAll([for (final x in stadt.gefallen) if (x != g) x.id])
          ..merker.addAll((env['MERKER'] ?? 'fe_brunnen').split(','));
      }
      final p = await Altstadtprobe.oeffne(t, stand: stand, rahmen: rahmen, ab: was == 'eingang' ? '/beschattungen' : '/altstadt');
      await p.warteAuf(find.byKey(ValueKey(was == 'eingang' ? 'altstadt' : 'los')));
      if (was == 'eingang') {
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await p.warte(10);
      } else if (was != 'blende') {
        await p.hinaus();
        final k = p.seite.karte!;
        final (x, y) = k.platz(ort.contains(',') ? [for (final z in ort.split(',')) double.parse(z)] : ort)!;
        // Alle laufen eine Weile, bevor das Bild entsteht.
        for (var i = 0; i < 150; i++) {
          k.szenenSchritt(0.1);
        }
        k.setzeDetektiv(x, y, facing: 1.2);
        for (var i = 0; i < 24; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        final buch = p.seite.leben!.faelle;
        // Der laufende Fall, aber mit genau diesem Hinweis.
        void stelle(Hinweis h, {String? vorfall}) => p.seite.leben!.stand.fall = KleinerFall.ausJson({
          ...buch.fall!.toJson(),
          'vorfall': ?vorfall,
          'hinweise': [h.toJson()],
        });
        if (const {'fall', 'schatten', 'spur'}.contains(art)) {
          buch.hoereAn().antworten.first.wahl();
          for (final (i, _) in [...buch.fehlende]) {
            if (art == 'fall' && i > 0) buch.fall!.gehoert.add(i);
          }
          if (art == 'fall') buch.hilf();
        }
        switch (was.split(':')) {
          case ['klient']:
            p.seite.auf(Auflagenart.buero);
          case ['erzaehlt']:
            p.seite.rede(buch.hoereAn());
          case ['fall', ...]:
            for (final w in buch.fall!.verdaechtige.take(3)) {
              buch.fall!.gefragt.add(w);
            }
            p.seite.notizbuch();
          case ['schatten', final kopf]:
            stelle(Hinweis(quelle: Quelle.schatten, art: 'zug', wert: kopf, von: 'konrad'));
            p.seite.rede(buch.antworten('konrad').first.wahl());
            await t.pump();
            await p.tippe('gespraech-weiter');
          case ['spur', final id, ...final zug]:
            stelle(Hinweis(quelle: Quelle.spur, art: 'zug', wert: zug.join(':')), vorfall: id);
            p.seite.karte!.onTat(const Spurensuche());
          case ['rede', final wer]:
            p.seite.rede(p.seite.leben!.sprich(wer));
          case ['antwort', final wer]:
            p.seite.rede(p.seite.leben!.sprich(wer));
            await t.pump();
            await p.hoereZu();
          // boule: die Kiste, boule:rosa: vor dem ersten Wurf
          // karte:mauer: eines von Emils Kunststücken, karte:mauer:hinten: geschafft, brief: der Umschlag
          case ['boule', ...final wer]:
            p.seite.spieleBoule(wer.firstOrNull);
            await p.warte(40);
          case ['karte', final id, ...final rest]:
            final heft = (await t.runAsync(Bouleheft.laden))!, boule = p.seite.leben!.stand.boule;
            boule.kunst.addAll([for (final k in heft.kunst) if (rest.contains('brief') ? k.id != id : heft.kunst.indexOf(k) < 4) k.id]);
            boule.bilanz.addAll({'mila': [1, 0], 'rosa': [2, 1]});
            boule.kugeln = Kugelart.buehne;
            p.seite.spieleBoule();
            await p.warte(40);
            final spiel = t.state<BoulespielState>(find.byType(Boulespiel))..nimmKarte(heft.kunst.firstWhere((k) => k.id == id));
            await p.warte(8);
            if (rest.isEmpty) break;
            for (final w in spiel.kunst!.loesung) {
              while (spiel.phase != Boulephase.zielen) {
                await p.warte(1);
              }
              spiel
                ..art = w.art
                ..zielX = w.x
                ..zielY = w.y
                ..holeAus();
              for (var s = 0.0; s < BoulespielState.umlauf / 2; s += 0.05) {
                await t.pump(const Duration(milliseconds: 50));
              }
              spiel.lassLos();
            }
            for (var i = 0; i < 200 && spiel.phase != Boulephase.gezaehlt; i++) {
              await p.warte(1);
            }
            await p.warte(20);
            if (rest.contains('brief')) spiel.weiter();
            await p.warte(5);
          // schach:timo, schach:berta (Rätselheft), schach:martha:e2e4:… mit schon gemachten Zügen
          case ['schach', final wer, ...final zuege]:
            if (zuege.isNotEmpty) p.seite.leben!.stand.schach.partie = (gegner: wer, weiss: true, zuege: [for (final z in zuege) feldVon(z.substring(0, 2)) | feldVon(z.substring(2)) << 6]);
            p.seite.spieleSchach(wer);
            await p.warte(20);
          // angel:0 (Schild), wurf:2 (im Wasser), fang:1 (alles oben), kanal:36 (Schrott für Wandas Laterne), sammlung:20
          case ['angel', final n]:
            p.seite.angle(int.parse(n));
          case ['wurf' || 'fang', final n]:
            p.seite.angle(int.parse(n));
            await p.warte();
            await p.tippe('ansehen-mehr');
            await p.warte(10);
            if (art == 'fang') p.seite.fange({0, 1, 2, 3, 4});
          case ['kanal', final n]:
            p.seite.leben!.stand
              ..zurueck.add('k_platte')
              ..kanal.schrott = int.parse(n);
            p.seite.leben!.gesichert();
          case ['sammlung', final n]:
            for (final (i, f) in p.seite.leben!.kanal!.funde.values.take(int.parse(n)).indexed) {
              if (i % 3 > 0) p.seite.leben!.stand.kanal.gefunden.add(f.id);
            }
            p.seite.auf(Auflagenart.notizbuch);
            await p.warte();
            await p.tippe('blatt-3');
          case ['sucher']:
            await t.tap(find.byKey(const ValueKey('kamera')));
          case ['buero']:
            p.seite.auf(Auflagenart.buero);
          case ['gehen']:
            p.seite.auf(Auflagenart.gehen);
          case ['sitz']:
            k.onTat(Ansehen(stadt.sehenswertes.firstWhere((s) => s.sitz)));
          case [final b] when b.startsWith('buch'):
            p.seite.auf(Auflagenart.notizbuch);
            await p.warte();
            await p.tippe('blatt-${b[4] == '5' ? 0 : b[4]}');
            // buch1.berta: Berta aufgeschlagen, dazu ihre erste Geschichte.
            if (b.length > 6) {
              await p.tippe('wer-${b.substring(6)}');
              await p.tippe('geschichte-${p.seite.leben!.stand.gehoert.firstWhere((g) => g.startsWith(b.substring(6)))}');
            }
        }
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
      }
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: g == 'pc' ? 1 : 2);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/bild').createSync(recursive: true);
        File('build/bild/altstadt_${g}_${nr}_${was.replaceAll(RegExp('[:/]'), '_')}.png').writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
      await p.schliesse();
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
