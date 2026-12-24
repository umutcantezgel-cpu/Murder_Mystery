import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/maschinen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/maschine.dart';
import 'package:mordakte/handgriffe/maschine_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

  test('Der Notstrom: Trinken, Luft holen, husten, Haus, und dann Geduld', () {
    final s = MaschinenSpiel(notstromSzene);
    // Der Hebel zuerst, wie es jeder machen würde.
    expect(s.fasse('hebel').was, Maschinenereignis.zufrueh);
    expect(s.fasse('hebel').schritt!.frueh, 'Erst husten.');
    expect(s.fasse('hahn').was, Maschinenereignis.nichts);
    expect(s.drehe(1, 0.5), Maschinenereignis.runde);
    expect(s.drehe(-1, 0.5), Maschinenereignis.getan, reason: 'die Richtung ist egal');
    expect(s.ziehe(0.6, 0.2), Maschinenereignis.nichts);
    expect(s.ziehe(0.6, 0.2), Maschinenereignis.getan);
    expect(s.wert('klappe'), 1);
    // Zu gemächlich zählt nicht, und wer loslässt, fängt von vorn an.
    for (var i = 0; i < 300; i++) {
      s.drehe(0.3 / 60, 1 / 60);
    }
    expect(s.runden, 0);
    var e = Maschinenereignis.nichts;
    for (var i = 0; i < 90; i++) {
      s.drehe(1.4 / 60, 1 / 60);
    }
    expect(s.runden, greaterThan(1));
    expect(s.lasse(), Maschinenereignis.lahm);
    expect(s.runden, 0);
    for (var i = 0; i < 300 && e != Maschinenereignis.getan; i++) {
      e = s.drehe(1.4 / 60, 1 / 60);
    }
    expect(e, Maschinenereignis.getan);
    expect(s.ziehe(1, 0.3), Maschinenereignis.getan);
    // Ungeduld kostet Zeit.
    s.schritt(2);
    expect(s.fasse('hebel').was, Maschinenereignis.ungeduld);
    expect(s.wartet, 0.5);
    expect(s.schritt(4), Maschinenereignis.nichts);
    expect(s.schritt(1), Maschinenereignis.getan);
    expect(s.geschafft, isTrue);
    s.schritt(2);
    expect(s.fertig, isTrue);
  });

  test('Die Seilbahn: eins nach dem anderen, sachte, und bei hundertzwölf ist Schluss', () {
    MaschinenSpiel bis(int stand) {
      final s = MaschinenSpiel(seilbahnSzene)..ziehe(1, 0.3);
      for (var i = 0; i < 3 && stand > 1; i++) {
        s
          ..laeute()
          ..schritt(0.5);
      }
      if (stand > 2) s.schritt(6);
      if (stand > 3) s.ziehe(1, 2);
      expect(s.stand, stand);
      return s;
    }

    // Sturmläuten zählt nicht.
    final a = bis(1);
    expect(a.laeute(), Maschinenereignis.schlag);
    a.schritt(0.1);
    expect(a.laeute(), Maschinenereignis.hastig);
    expect(a.runden, 1);
    // Der Hebel rutscht zurück, wenn man reißt.
    final b = bis(3);
    var e = Maschinenereignis.nichts;
    for (var i = 0; i < 12 && e == Maschinenereignis.nichts; i++) {
      e = b.ziehe(0.05, 1 / 60);
    }
    expect(e, Maschinenereignis.hastig);
    expect(b.wert('bremse'), lessThan(0.3));
    for (var i = 0; i < 400 && e != Maschinenereignis.getan; i++) {
      e = b.ziehe(0.6 / 60, 1 / 60);
    }
    expect(e, Maschinenereignis.getan);
    // Zu früh geschlossen: Sie hängt in der Luft, und es geht weiter.
    for (var i = 0; i < 600; i++) {
      b.schritt(1 / 60);
    }
    expect(b.zahl, closeTo(80, 1));
    expect(b.ziehe(-1, 0.3), Maschinenereignis.zukurz);
    b.ziehe(0.5, 0.3);
    for (var i = 0; i < 240; i++) {
      b.schritt(1 / 60);
    }
    expect(b.zahl, closeTo(112, 1));
    expect(b.ziehe(-1, 0.3), Maschinenereignis.getan);
    expect(b.geschafft, isTrue);
    // Verschlafen: Es rumst, und sie kommt noch einmal.
    final d = bis(4);
    e = Maschinenereignis.nichts;
    for (var i = 0; i < 1200 && e != Maschinenereignis.zuweit; i++) {
      e = d.schritt(1 / 60);
    }
    expect(e, Maschinenereignis.zuweit);
    expect(d.zahl, 94);
  });

  test('Der Fahrstuhl: Kurbel, Bremse, kurbeln, Bremse, Tür', () {
    final s = MaschinenSpiel(aufzugSzene);
    expect(s.fasse('tuer').schritt!.frueh, 'Finger weg.');
    expect(s.fasse('bremse').schritt!.id, 'auf');
    s.ziehe(1, 0.3);
    expect(s.fasse('welle').was, Maschinenereignis.zufrueh);
    s.ziehe(1, 0.3);
    for (var i = 0; i < 10; i++) {
      s.drehe(1, 2);
    }
    expect(s.jetzt!.id, 'zu');
    expect(s.wert('bremse'), 1);
    expect(s.fasse('tuer').was, Maschinenereignis.zufrueh);
    s
      ..ziehe(-1, 0.3)
      ..ziehe(1, 0.3);
    expect(s.geschafft, isTrue);
  });

  for (final gross in const [Size(390, 844), Size(1280, 720), Size(320, 568)]) {
    testWidgets('Der Notstrom mit Ziehen und Kurbeln, ${gross.width.round()}', (t) async {
      HandgriffErgebnis? raus;
      await zeigeHandgriff(t, notstromSzene, groesse: gross, onFertig: (e) => raus = e);
      final z = t.state(find.byType(Maschine)) as dynamic, spiel = z.spiel as MaschinenSpiel, bild = z.bild as Maschinenbild, u = z.einheit as double;
      Offset ort(String teil) => bild.ort(teil, spiel.wert(teil)) * u;
      await t.tapAt(ort('hebel'));
      await warte(t, 2);
      expect(find.text('Erst husten.'), findsOneWidget);
      Future<void> drehe(String teil, double r, double runden) async {
        final o = ort(teil), ziel = spiel.stand + 1, g = await t.startGesture(o + Offset(r, 0));
        for (var i = 1; i <= runden * 12 && spiel.stand < ziel; i++) {
          await g.moveTo(o + Offset(math.cos(i * math.pi / 6), math.sin(i * math.pi / 6)) * r);
          await t.pump(const Duration(milliseconds: 40));
        }
        await g.up();
        await t.pump();
        expect(spiel.stand, ziel);
      }

      Future<void> ziehe(String teil) async {
        final ziel = spiel.stand + 1, g = await t.startGesture(ort(teil)), weg = bild.teile[teil]!.weg * bild.m * u;
        for (var i = 0; i < 12; i++) {
          await g.moveBy(weg / 10);
          await t.pump(const Duration(milliseconds: 40));
        }
        await g.up();
        await t.pump();
        expect(spiel.stand, ziel);
      }

      final m = bild.m * u;
      await drehe('hahn', 5 * m, 3);
      await ziehe('klappe');
      await drehe('kurbel', 11 * m, 6);
      expect(find.text('Er läuft.'), findsOneWidget);
      await ziehe('hebel');
      await warte(t, 160);
      expect(spiel.geschafft, isTrue);
      await t.tap(find.byKey(const Key('maschine-fertig')));
      expect(raus?.geschafft, isTrue);
      expect(raus?.gefunden, {'notstrom'});
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Die Seilbahn nur mit Antippen und Tipps', (t) async {
    await zeigeHandgriff(t, seilbahnSzene);
    final z = t.state(find.byType(Maschine)) as dynamic, spiel = z.spiel as MaschinenSpiel, bild = z.bild as Maschinenbild, u = z.einheit as double;
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await warte(t, 2);
    expect(find.text('Riegel lösen.'), findsOneWidget);
    for (var i = 0; i < 400 && !spiel.geschafft; i++) {
      final j = spiel.jetzt!;
      if (j.art == Bedienung.warten || j.art == Bedienung.halten && spiel.zahl < j.bei - 3) {
        await warte(t, 2);
        continue;
      }
      await t.tapAt(bild.ort(j.teil, spiel.wert(j.teil)) * u);
      await warte(t, 10);
    }
    expect(spiel.geschafft, isTrue);
    expect(spiel.fehler, 0);
    await t.pumpWidget(const SizedBox());
  });
}
