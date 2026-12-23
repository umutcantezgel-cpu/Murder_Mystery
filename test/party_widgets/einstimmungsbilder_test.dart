// Die Einstimmung als Bilderbuch (PC und Fernseher): Zu jedem Baustein gibt es ein Bild, keines
// verrät etwas (R15), und die Detektivin sieht im Spiel aus wie eine Detektivin.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/detektiv_look.dart';
import 'package:mordakte/game/scene/figur_rig.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/party/bildschirme/einstimmung.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/diashow_ansicht.dart';
import 'package:mordakte/party/einstimmungsbilder.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late final List<PartyDaten> akten;
  setUpAll(() async {
    final ids = (await AktenKatalog.laden()).map((a) => a.id);
    akten = [for (final id in ids) await PartyDaten.laden(rootBundle, fall: id)];
  });

  test('jede Akte mit Einstimmung hat zu jedem Baustein ein Bild, und keines zeigt eine Spur', () {
    final mit = [for (final d in akten) if (d.einstimmung != null) d];
    expect(mit, isNotEmpty);
    final befunde = <String>[];
    for (final d in mit) {
      final show = einstimmungsbilder(d);
      if (show == null) {
        befunde.add('${d.fall}: keine Bilder');
        continue;
      }
      final e = d.einstimmung!, g = d.kanon.graph, sperren = diaSperren(d.kanon);
      for (final k in e.katalog()) {
        final nr = show.nrFuer(k);
        if (nr == null) {
          befunde.add('${d.fall}: $k ohne Bild');
          continue;
        }
        final dia = show.dias[nr], ort = dia.kamera.ort;
        if (!g.orte.containsKey(ort)) befunde.add('${d.fall}: $k schaut auf den unbekannten Ort $ort');
        if (sperren.orte.contains(ort) || sperren.spurOrte.contains(ort)) befunde.add('${d.fall}: $k schaut auf den Fundort $ort');
        if (dia.kamera.zoom < DiaKamera.zoomMin || dia.kamera.zoom > DiaKamera.zoomMax) befunde.add('${d.fall}: $k mit Zoom ${dia.kamera.zoom}');
        if (dia.figuren.length > diaFigurenMax || dia.figuren.toSet().length != dia.figuren.length) befunde.add('${d.fall}: $k mit ${dia.figuren}');
        for (final f in dia.figuren) {
          if (!d.npcKennung.containsKey(f)) befunde.add('${d.fall}: $k zeigt die unbekannte Figur $f');
          // Im Kapitel stehen nur Gäste, die sein Text nennt; in der Runde stellen sich alle vor.
          if (!k.startsWith('vorgeschichte.') || f == (d.kanon.figurenJson['opfer'] as Map)['id']) continue;
          final name = d.kanon.figur(f)!['name'] as String;
          if (!name.split(' ').any((w) => w.length > 2 && d.texte.baustein(k).contains(w))) befunde.add('${d.fall}: $k zeigt $name, der Text nennt niemanden so');
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });

  test('Detektiv und Detektivin: auf der Karte und auf den Abzügen so, wie der Abend sie wählt', () {
    for (final d in akten) {
      final f = d.kanon.figur((d.kanon.figurenJson['detektiv'] as Map)['id'] as String)!;
      FigurAussehen a(String? g) => aussehenAus(FigureLook.fromLook(detektivLook(f, g)));
      expect([a('w').weiblich, a('w').frisur, a('w').bart, a('w').brille], [true, Frisur.lang, 0, a(null).brille], reason: d.fall);
      expect(a('m').weiblich, isFalse, reason: d.fall);
      for (final g in ['w', 'm']) {
        final s = PartySitzung(d)..einrichten(rollen: 5, detektiv: g, solo: true);
        final karte = PartyKartenSession(s);
        addTearDown(karte.dispose);
        expect([karte.detektivAussehen?.gender, s.figurAussehen(f['id'] as String).gender], [g, g], reason: d.fall);
      }
    }
  });

  testWidgets('das Bild füllt die Seite und wechselt mit dem Text, am PC wie auf dem Handy', (t) async {
    final d = akten.firstWhere((d) => d.einstimmung != null);
    Future<PartySitzung> zeige(Size g) async {
      t.view.physicalSize = g;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final s = PartySitzung(d)..einrichten(rollen: 5, detektiv: 'w', solo: true, einstimmung: true);
      while (s.einstimmung == null) {
        s.weiter();
      }
      await t.pumpWidget(rahmen(MediaQuery(data: MediaQueryData(disableAnimations: true, size: g), child: EinstimmungBildschirm(key: UniqueKey(), sitzung: s))));
      await t.pump();
      return s;
    }

    final s = await zeige(const Size(1280, 800));
    DiashowAnsicht bild() => t.widget<DiashowAnsicht>(find.byType(DiashowAnsicht));
    expect(bild().nr, 0);
    s.einstimmungWeiter();
    await t.pump();
    expect(bild().nr, 1);
    while (s.einstimmung!.figur == null) {
      s.einstimmungWeiter();
    }
    // Danach stehen die Leute selbst groß im Bild, einer nach dem anderen.
    await t.pump();
    expect(find.byKey(ValueKey('vorstellung-${s.einstimmung!.figur}')), findsOneWidget);
    expect(t.takeException(), isNull);
    await zeige(const Size(390, 844));
    expect(find.byType(DiashowAnsicht), findsOneWidget, reason: 'Auch auf dem Handy füllt das Bild die Seite');
    await t.pumpWidget(const SizedBox.shrink());
  });
}
