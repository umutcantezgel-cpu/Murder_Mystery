import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/stofflupe.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/stofflupe.dart';
import 'package:mordakte/handgriffe/stofflupe_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Lupending>[];
  void warten(StofflupeSpiel s, double sekunden) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, gehoert.add);
    }
  }

  group('Regeln', () {
    setUp(gehoert.clear);

    test('wer falsch ist, dessen Kringel verschwindet wieder, wer richtig ist, behält ihn', () {
      final s = StofflupeSpiel(stofflupeSzene), falsch = s.leute[1], a = s.ziele.first, b = s.ziele.last;
      expect(s.kreiseEin(falsch), Lupending.falsch);
      expect(s.kreiseEin(a), isNull, reason: 'Der Stift ist noch unterwegs.');
      warten(s, 3);
      expect(falsch.eingekreist, isFalse);
      expect(s.kreis, isNull);
      expect(s.kreiseEin(a), Lupending.richtig);
      warten(s, 2);
      expect(s.kreiseEin(a), Lupending.schon);
      expect(s.gefunden, 1);
      expect(s.kreiseEin(b), Lupending.alle);
      warten(s, 4);
      expect(s.fertig, isTrue);
      expect(gehoert, [Lupending.fertig]);
      expect(s.ergebnis.guete, 3, reason: 'Einmal danebenliegen darf man.');
    });

    test('das blaue Glas geht mit der Lupe mit, bis man es wieder wegschiebt', () {
      final s = StofflupeSpiel(stofflupeSzene)..lege(lupe: const Offset(40, 40), glas: const Offset(10, 60));
      expect(s.glasTippen(), Lupending.glasDrunter);
      warten(s, 2);
      expect((s.glas - s.lupe).distance, lessThan(0.5));
      s.lupeNach(const Offset(20, 30));
      warten(s, 2);
      expect((s.glas - const Offset(20, 30)).distance, lessThan(0.5));
      expect(s.glasTippen(), Lupending.glasWeg);
      warten(s, 2);
      expect((s.glas - const Offset(10, 60)).distance, lessThan(0.5));
      s
        ..glasTippen()
        ..glasNach(const Offset(5, 5), gleich: true);
      warten(s, 1);
      expect(s.drunter, isFalse);
      expect(s.glas, const Offset(5, 5));
    });

    test('nur mit Tipps kommt man durch', () {
      final s = StofflupeSpiel(stofflupeSzene);
      var n = 0;
      for (; n < 30 && !s.geschafft; n++) {
        s.tipp();
        warten(s, 3);
      }
      expect(s.geschafft, isTrue);
      expect(n, 6);
    });
  });

  test('alle passen auf das Bild, und jeden sieht man gut genug, um ihn anzutippen', () {
    for (final (g, oben) in const [(Size(57, 123.5), 17.0), (Size(123.5, 57), 14.0), (Size(112, 63), 9.0), (Size(66, 106), 15.0)]) {
      for (var n = 4; n <= 24; n++) {
        final s = StofflupeSpiel({
          ...stofflupeSzene,
          'leute': [for (var i = 0; i < n; i++) (stofflupeSzene['leute']! as List)[i % 9]],
        });
        final p = Fotoplan(Rect.fromLTRB(2, oben, g.width - 2, g.height - 14), g, s), grund = '$g $n';
        expect(p.ort.length, n, reason: grund);
        expect(p.bild.left, greaterThanOrEqualTo(0), reason: grund);
        expect(p.bild.right, lessThanOrEqualTo(g.width), reason: grund);
        expect(p.bild.bottom, lessThanOrEqualTo(g.height), reason: grund);
        expect(p.karte.overlaps(p.bild), isFalse, reason: grund);
        for (var i = 0; i < n; i++) {
          final o = p.ort[i].$1;
          expect(o.dx - 40 * p.mass, greaterThan(p.innen.left), reason: '$grund $i');
          expect(o.dx + 40 * p.mass, lessThan(p.innen.right), reason: '$grund $i');
          final blick = p.frei(i, const Offset(38, 96));
          expect(p.bei(blick), i, reason: '$grund $i');
          expect(p.bei(p.punkt(i, const Offset(50, 40))), i, reason: 'Gesicht $grund $i');
        }
      }
    }
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, stofflupeSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Stofflupe)) as dynamic, s = z.spiel as StofflupeSpiel, p = z.plan as Fotoplan, u = z.einheit as double;
      expect(find.text('Alles ist golden.'), findsOneWidget);

      // Am Griff ziehen.
      final vorher = s.lupe, griff = s.lupe + Offset(math.cos(0.78), math.sin(0.78)) * (p.r + 4), ziel = p.bild.center;
      final g = await t.startGesture(griff * u);
      for (var i = 1; i <= 5; i++) {
        await g.moveBy((ziel - vorher) / 5 * u);
        await warte(t, 1);
      }
      await g.up();
      await warte(t, 10);
      expect((s.lupe - ziel).distance, lessThan(2));

      // Ein Tipp auf das blaue Glas schiebt es darunter.
      await t.tapAt(s.glas * u);
      await warte(t, 20);
      expect(s.drunter, isTrue);
      expect((s.glas - s.lupe).distance, lessThan(1));

      // Jemanden antippen, hinsehen, einkreisen.
      Future<void> kreise(Fotomensch m) async {
        final i = s.leute.indexOf(m), o = p.punkt(i, const Offset(50, 40));
        if ((o - s.lupe).distance > p.r + 1 && !(z.anDerLupe(o) as bool)) {
          await t.tapAt(o * u);
        } else {
          s.lupeNach(z.blick(i) as Offset);
        }
        await warte(t, 24);
        expect((s.lupe - (z.blick(i) as Offset)).distance, lessThan(p.hoch ? 1 : 9), reason: m.name);
        await t.tapAt((s.lupe + ((z.blick(i) as Offset) - s.lupe) * Fotoplan.zoom) * u);
        await warte(t, 4);
      }

      await kreise(s.leute[1]);
      expect(find.text('Das ist Cord.'), findsOneWidget);
      await warte(t, 40);
      await kreise(s.ziele.first);
      expect(s.gefunden, 1);
      expect(find.text('Glatt wie ein Blatt.'), findsOneWidget);
      await warte(t, 20);
      await kreise(s.ziele.last);
      expect(s.geschafft, isTrue);
      expect(find.text('Zwei Kringel.'), findsOneWidget);
      await warte(t, 60);
      await t.tap(find.byKey(const Key('stofflupe-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
