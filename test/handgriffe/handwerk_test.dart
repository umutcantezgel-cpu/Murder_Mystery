import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/maschinen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/maschine.dart';
import 'package:mordakte/handgriffe/maschine_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Jedes Handwerk, das in einem Kapitel steht.
List<Map<String, Object?>> _ausKapiteln() => [
  for (final d in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((d) => RegExp(r'\d\d\.json$').hasMatch(d.path)).toList()..sort((a, b) => a.path.compareTo(b.path)))
    for (final e in ((jsonDecode(d.readAsStringSync()) as Map)['raetsel'] as List? ?? const []).cast<Map<String, Object?>>())
      if (e['szene'] case final Map szene when szene['handgriff'] == 'handwerk') {...szene.cast<String, Object?>(), 'id': e['id']},
];

void main() {
  setUpAll(echteSchriften);

  test('Das Uhrwerk: wischen, tragen, sachte, und beide Schrauben', () {
    final s = MaschinenSpiel(uhrwerkSzene);
    expect(s.fasse('federhaus').schritt!.frueh, 'Erst der Mohn.');
    s.fasse('platte');
    expect(s.wische([0, 1, 2], 20), Maschinenereignis.raste);
    expect(s.wische([1, 2], 20), Maschinenereignis.nichts, reason: 'da war schon nichts mehr');
    expect(s.wische([for (var i = 0; i < 19; i++) i], 20), Maschinenereignis.getan, reason: 'den letzten Krümel findet niemand');
    s.fasse('federhaus');
    expect(s.lege(trifft: false), Maschinenereignis.daneben);
    expect(s.wert('federhaus'), 0);
    s.fasse('federhaus');
    expect(s.lege(trifft: true), Maschinenereignis.getan);
    // Drei Räder, die Reihenfolge ist egal. Wer rennt, fängt mit dem Rad von vorn an.
    s.fasse('rad3');
    var e = Maschinenereignis.nichts;
    for (var i = 0; i < 30 && e == Maschinenereignis.nichts; i++) {
      e = s.trage(3, 1 / 60);
    }
    expect(e, Maschinenereignis.hastig);
    for (final k in ['rad3', 'rad1']) {
      s.fasse(k);
      for (var i = 0; i < 60; i++) {
        expect(s.trage(0.4, 1 / 60), Maschinenereignis.nichts);
      }
      expect(s.lege(trifft: true), Maschinenereignis.stueck);
      expect(s.fasse(k).schritt, isNull, reason: 'es sitzt schon');
    }
    s.fasse('rad2');
    expect(s.lege(trifft: true), Maschinenereignis.getan);
    for (final k in ['unruh', 'blatt']) {
      s.fasse(k);
      s.lege(trifft: true);
    }
    // Zwei Schrauben, jede für sich, auch abwechselnd.
    s.fasse('schraube2');
    s.drehe(0.5, 0.3);
    s.fasse('schraube1');
    expect(s.drehe(1, 0.3), Maschinenereignis.stueck);
    s.fasse('schraube2');
    expect(s.wert('schraube2'), 0.5);
    expect(s.drehe(0.6, 0.3), Maschinenereignis.getan);
    expect(s.jetzt!.id, 'kurz');
  });

  test('Festhalten heißt festhalten', () {
    final s = MaschinenSpiel(const {
      'schritte': [
        {'id': 'pfeife', 'art': 'druecken', 'sek': 2},
        {'id': 'tuer', 'art': 'klopfen', 'mal': 3},
      ],
    });
    s
      ..fasse('pfeife')
      ..druecke()
      ..schritt(1.5);
    expect(s.wert('pfeife'), 0.75);
    expect(s.lasse(), Maschinenereignis.los);
    expect(s.wert('pfeife'), 0);
    // Wer nur antippt, kommt stückweise voran, muss aber dranbleiben.
    for (var i = 0; i < 3; i++) {
      expect(s.stand, 0);
      s
        ..fasse('pfeife')
        ..druecke();
      expect(s.lasse(kurz: true), Maschinenereignis.nichts);
      s.schritt(0.05);
    }
    expect(s.stand, 1);
    s.fasse('tuer');
    expect(s.klopfe(), Maschinenereignis.schlag);
    expect(s.klopfe(), Maschinenereignis.schlag);
    expect(s.klopfe(), Maschinenereignis.getan);
    expect(s.geschafft, isTrue);
  });

  test('Kapitel mit Handwerk werden gefunden', () => expect(_ausKapiteln().length, greaterThanOrEqualTo(8)));

  for (final szene in [abfahrtSzene, ..._ausKapiteln()]) {
    for (final gross in const [Size(390, 844), Size(1280, 720), Size(320, 568)]) {
      testWidgets('${szene['titel']} mit der Hand, ${gross.width.round()}', (t) async {
        HandgriffErgebnis? raus;
        await zeigeHandgriff(t, szene, groesse: gross, onFertig: (e) => raus = e);
        final z = t.state(find.byType(Maschine)) as dynamic, spiel = z.spiel as MaschinenSpiel, bild = z.bild as Maschinenbild, u = z.einheit as double;
        Offset ort(String teil, [double? w]) => bild.ort(teil, w ?? spiel.wert(teil)) * u;
        for (var i = 0; i < 60 && !spiel.geschafft; i++) {
          final s = spiel.jetzt!, teil = s.teile.firstWhere((x) => !spiel.erledigt.contains(x));
          switch (s.art) {
            case Bedienung.wischen:
              final f = bild.teile[teil]!.flecken, g = await t.startGesture((bild.ecke + f.first * bild.m) * u);
              for (final o in f) {
                await g.moveTo((bild.ecke + o * bild.m) * u);
                await t.pump(const Duration(milliseconds: 16));
              }
              await g.up();
            case Bedienung.tragen || Bedienung.ziehen:
              final a = ort(teil), b = ort(teil, s.nach), g = await t.startGesture(a);
              for (var k = 1; k <= 30; k++) {
                await g.moveTo(Offset.lerp(a, b, k / 30)!);
                await t.pump(const Duration(milliseconds: 60));
              }
              await g.up();
            case Bedienung.druecken:
              final g = await t.startGesture(ort(teil, 0));
              await warte(t, (s.sek * 26).round());
              await g.up();
            case Bedienung.warten:
              await warte(t, (s.sek * 26).round());
            default:
              await t.tapAt(ort(teil));
          }
          await warte(t, 12);
        }
        expect(spiel.geschafft, isTrue);
        expect(spiel.fehler, 0);
        await warte(t, 60);
        await t.tap(find.byKey(const Key('maschine-fertig')));
        expect(raus?.gefunden, {szene['id']});
        expect(raus?.guete, 3);
        await t.pumpWidget(const SizedBox());
      });
    }

    testWidgets('${szene['titel']} nur mit Antippen und Tipps', (t) async {
      await zeigeHandgriff(t, szene);
      final z = t.state(find.byType(Maschine)) as dynamic, spiel = z.spiel as MaschinenSpiel, bild = z.bild as Maschinenbild, u = z.einheit as double;
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await warte(t, 2);
      for (var i = 0; i < 300 && !spiel.geschafft; i++) {
        final s = spiel.jetzt!, teil = s.teile.firstWhere((x) => !spiel.erledigt.contains(x)), f = bild.teile[teil]!.flecken;
        if (s.art == Bedienung.warten) {
          await warte(t, (s.sek * 26).round());
          continue;
        }
        await t.tapAt(f.isEmpty ? bild.ort(teil, spiel.wert(teil)) * u : (bild.ecke + f[i % f.length] * bild.m) * u);
        await warte(t, 8);
      }
      expect(spiel.geschafft, isTrue);
      expect(spiel.fehler, 0);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Was zu früh kommt oder nicht dazugehört, sagt es', (t) async {
    await zeigeHandgriff(t, uhrwerkSzene);
    final z = t.state(find.byType(Maschine)) as dynamic, bild = z.bild as Maschinenbild, u = z.einheit as double;
    for (final (teil, sagt) in const [('federhaus', 'Erst der Mohn.'), ('uebrig', 'Keiner weiß, wohin.')]) {
      await t.tapAt(bild.ort(teil, 0) * u);
      await warte(t, 2);
      expect(find.text(sagt), findsOneWidget);
    }
    // Der Pinsel liegt daneben. Wer ihn nimmt, kann gleich wischen.
    final spiel = z.spiel as MaschinenSpiel, g = await t.startGesture(bild.ort('buerste', 0) * u);
    for (final o in bild.teile['platte']!.flecken) {
      await g.moveTo((bild.ecke + o * bild.m) * u);
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    expect(spiel.stand, 1);
    await t.pumpWidget(const SizedBox());
  });
}
