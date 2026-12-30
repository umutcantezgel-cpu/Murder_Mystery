import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kastanien.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kastanien.dart';
import 'package:mordakte/handgriffe/kastanien_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Kastaniending>[];
  void laufe(KastanienSpiel s, [double sekunden = 8]) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, gehoert.add);
    }
  }

  setUp(gehoert.clear);

  group('Regeln', () {
    test('zu genau einer Figur passen alle Sätze', () {
      final s = KastanienSpiel(kastanienSzene);
      expect(s.gesuchte!.art, Kastanienart.schildkroete);
      expect(s.sortiert, isFalse);
      expect(s.da, isNull);
      expect(s.versuche(Kastanienprobe.kopf), isNull, reason: 'Ohne Figur gibt es nichts zu drücken.');
    });

    test('jede zwei Figuren unterscheiden sich, außer Zwerg und Kürbis', () {
      for (final a in Kastanienart.values) {
        for (final b in Kastanienart.values) {
          if (a.index >= b.index) continue;
          final gleich = [Kastanienprobe.kopf, Kastanienprobe.kippen, Kastanienprobe.licht, Kastanienprobe.rufen].every((p) => a.tut(p) == b.tut(p));
          expect(gleich, a == Kastanienart.zwerg && b == Kastanienart.kuerbis, reason: '${a.name} ${b.name}');
        }
      }
    });

    test('man sieht es erst, dann weiß man es', () {
      final s = KastanienSpiel(kastanienSzene)..stelle(1);
      laufe(s, 1);
      expect(s.versuche(Kastanienprobe.rufen), Kastaniending.los);
      expect(s.stelle(2), isNull, reason: 'Solange der Dackel rennt, bleibt er auf der Bank.');
      expect(s.stand(s.da!, s.saetze[3]), isNull);
      laufe(s);
      expect(gehoert, contains(Kastaniending.gesehen));
      expect(s.stand(s.da!, s.saetze[3]), isFalse);
      expect(s.laeuft, isFalse);
    });

    test('auf dem Rücken wartet die Schildkröte auf Hilfe', () {
      final s = KastanienSpiel(kastanienSzene)..stelle(2);
      laufe(s, 1);
      s.versuche(Kastanienprobe.kippen);
      laufe(s, 20);
      expect(s.rueckenlage, isTrue);
      expect(s.stand(s.da!, s.saetze[1]), isNull);
      expect(s.dreheUm(), Kastaniending.ruecken);
      expect(s.dreheUm(), isNull);
      laufe(s);
      expect(s.rueckenlage, isFalse);
      expect(s.stand(s.da!, s.saetze[1]), isTrue);
      for (final p in [Kastanienprobe.kopf, Kastanienprobe.licht]) {
        s.versuche(p);
        laufe(s);
        expect(s.geschafft, isFalse);
      }
      s.versuche(Kastanienprobe.rufen);
      laufe(s, 12);
      expect(gehoert, contains(Kastaniending.gefunden));
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('mit einer Figur kommt jeder Satz auf seinen Haufen', () {
      final s = KastanienSpiel(kastanienmannSzene);
      expect(s.sortiert, isTrue);
      expect(s.sortiere(true), isNull, reason: 'Erst ausprobieren.');
      for (final (i, satz) in s.saetze.indexed) {
        expect(s.jetzt, satz);
        s.versuche(satz.probe);
        laufe(s);
        final richtig = s.da!.passt(satz);
        expect(richtig, const [false, true, false, true, false, false, true][i]);
        expect(s.sortiere(!richtig), Kastaniending.falsch);
        expect(s.sortiere(richtig), i == 6 ? Kastaniending.alle : Kastaniending.sortiert);
      }
      expect(s.fehler, 7);
      expect(s.geschafft, isTrue);
    });

    test('nur mit Tipps', () {
      for (final szene in [kastanienSzene, kastanienmannSzene]) {
        final s = KastanienSpiel(szene);
        for (var i = 0; i < 60 && !s.geschafft; i++) {
          s.tipp();
          laufe(s);
        }
        expect(s.geschafft, isTrue);
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, kastanienSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Kastanien)) as dynamic, s = z.spiel as KastanienSpiel, plan = z.plan as Kastanienplan, u = z.einheit as double;
      Offset an(double x, double y) => plan.welt(x, y) * u;
      for (final f in plan.faecher) {
        expect(f.width * u, greaterThan(40));
        expect(f.bottom <= plan.g.height, isTrue);
      }
      Future<void> stelle(int i) async {
        await t.tapAt(plan.faecher[i].center * u);
        await warte(t, 12);
        expect(s.da!.nr, i);
      }

      Future<void> fertig() async {
        for (var i = 0; i < 40 && s.laeuft && !s.rueckenlage; i++) {
          await warte(t, 6);
        }
      }

      await stelle(1);
      await t.tapAt(an(plan.tuer, -8));
      expect(s.probe, Kastanienprobe.rufen);
      await fertig();
      expect(find.text('Zwei Sekunden. Davon eine für die Kurve.'), findsOneWidget);
      await stelle(2);
      final (_, _, kopf, _) = Kastanienmaler.masse(Kastanienart.schildkroete);
      await t.tapAt(an(plan.mitte + kopf.dx, kopf.dy));
      expect(s.probe, Kastanienprobe.kopf);
      await fertig();
      // Nur ein wenig angehoben zählt nicht.
      await t.dragFrom(an(plan.mitte - 3, -5), Offset(0, -1.6 * plan.k * u));
      expect(s.laeuft, isFalse);
      await t.dragFrom(an(plan.mitte - 3, -5), Offset(0, -10 * plan.k * u));
      expect(s.probe, Kastanienprobe.kippen);
      await warte(t, 20);
      expect(s.rueckenlage, isTrue);
      await t.tapAt(an(plan.mitte, -4));
      await fertig();
      await warte(t, 60);
      // Die Laterne selbst hinhalten.
      final g = await t.startGesture(an(plan.laterne.dx, plan.laterne.dy));
      for (var i = 1; i <= 8; i++) {
        await g.moveTo(Offset.lerp(an(plan.laterne.dx, plan.laterne.dy), an(plan.mitte + kopf.dx, kopf.dy - 6), i / 8)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      expect(s.probe, Kastanienprobe.licht);
      await fertig();
      await t.tapAt(an(plan.tuer - 5.6, -11));
      await fertig();
      await warte(t, 60);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('kastanien-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('ein Mann, zwei Haufen, und der Zettel lässt sich auch ziehen', (t) async {
    await zeigeHandgriff(t, kastanienmannSzene, groesse: const Size(390, 844));
    final z = t.state(find.byType(Kastanien)) as dynamic, s = z.spiel as KastanienSpiel, plan = z.plan as Kastanienplan, u = z.einheit as double;
    final (_, _, kopf, _) = Kastanienmaler.masse(Kastanienart.mann);
    await t.tapAt(plan.welt(plan.mitte + kopf.dx, kopf.dy) * u);
    expect(s.probe, Kastanienprobe.kopf);
    await warte(t, 60);
    expect(find.text('Nur der Hut rutscht.'), findsOneWidget);
    await t.dragFrom(plan.zettel.first.center * u, (plan.haufen[0].center - plan.zettel.first.center) * u);
    expect(s.fehler, 1);
    await t.dragFrom(plan.zettel.first.center * u, (plan.haufen[1].center - plan.zettel.first.center) * u);
    await warte(t, 12);
    expect(s.erledigt, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('mit den Tasten', (t) async {
    await zeigeHandgriff(t, kastanienSzene, groesse: const Size(1280, 800));
    final s = (t.state(find.byType(Kastanien)) as dynamic).spiel as KastanienSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 10);
    expect(s.da!.nr, 0);
    expect(t.takeException(), isNull);
  });
}
