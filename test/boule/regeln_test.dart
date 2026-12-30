import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/boule/partie.dart';
import 'package:mordakte/boule/regeln.dart';

void main() {
  Kugel wirf(Platz p, Wurfart art, double x, double y, [List<Kugel> da = const []]) {
    final w = Boulewelt(p, da), k = Kugel(9, Seite.ich);
    w
      ..wirf(k, (art: art, x: x, y: y))
      ..zuEnde();
    return k;
  }

  test('Auf ebenem Boden bleibt die Kugel liegen, wo man hinzeigt, bei jedem Wetter', () {
    for (final wetter in const ['clear', 'rain', 'snow']) {
      for (final art in const [Wurfart.rollen, Wurfart.legen]) {
        for (var y = 4.0; y <= 9.5; y += 0.5) {
          final k = wirf(Platz.bei(wetter).eben, art, 0.3, y);
          expect(math.sqrt(math.pow(k.x - 0.3, 2) + math.pow(k.y - y, 2)), lessThan(0.06), reason: '$wetter $art $y: ${k.x} ${k.y}');
        }
      }
    }
  });

  test('Das Gefälle zieht nach links, gerollte Kugeln mehr als gelegte', () {
    final rollt = wirf(const Platz(), Wurfart.rollen, 0, 7), liegt = wirf(const Platz(), Wurfart.legen, 0, 7);
    expect(rollt.x, lessThan(liegt.x - 0.08));
    expect(liegt.x, lessThan(-0.04));
    expect(rollt.x, greaterThan(-0.8));
  });

  test('Ein Schuss auf den Punkt räumt die Kugel weg', () {
    final weg = Kugel(1, Seite.gegner, x: 0.2, y: 7);
    final ich = wirf(const Platz(), Wurfart.schiessen, 0.2, 7, [weg]);
    expect((weg.y - 7).abs() + (weg.x - 0.2).abs(), greaterThan(0.8));
    expect(ich.bis(weg), greaterThan(0.3));
  });

  test('Kugeln liegen nie ineinander und nie neben dem Platz', () {
    final r = math.Random(4);
    for (var n = 0; n < 60; n++) {
      final w = Boulewelt(const Platz(), [Kugel(0, null, y: 7)]);
      for (var i = 0; i < 6; i++) {
        w
          ..wirf(Kugel(i + 1, i.isEven ? Seite.ich : Seite.gegner), (art: Wurfart.values[r.nextInt(3)], x: r.nextDouble() * 1.4 - 0.7, y: 6 + r.nextDouble() * 2))
          ..zuEnde();
      }
      for (final a in w.kugeln) {
        expect(a.x.abs(), lessThanOrEqualTo(Platz.breite / 2));
        expect(a.y, lessThanOrEqualTo(Platz.laenge));
        for (final b in w.kugeln) {
          if (a != b) expect(a.bis(b), greaterThan(a.r + b.r - 0.02));
        }
      }
    }
  });

  test('Es wirft, wer hinten liegt, und gezählt wird, was näher ist als die beste des anderen', () {
    final p = Boulepartie(const Platz(), anwurf: Seite.ich, zufall: math.Random(1));
    p
      ..wirf((art: Wurfart.legen, x: 0, y: 7))
      ..welt.zuEnde();
    expect(p.liegt(), isTrue);
    expect(p.dran, Seite.ich);
    p
      ..wirf((art: Wurfart.legen, x: 0.1, y: 6.8))
      ..welt.zuEnde()
      ..liegt();
    expect(p.dran, Seite.gegner);
    p
      ..wirf((art: Wurfart.legen, x: 1, y: 8.6))
      ..welt.zuEnde()
      ..liegt();
    expect(p.dran, Seite.gegner, reason: 'Der andere liegt noch immer hinten');
    for (final x in const [1.2, -1.2]) {
      p
        ..wirf((art: Wurfart.legen, x: x, y: 5.5))
        ..welt.zuEnde()
        ..liegt();
    }
    expect(p.dran, Seite.ich, reason: 'Der andere hat keine Kugel mehr');
    for (final x in const [0.35, -0.35]) {
      p
        ..wirf((art: Wurfart.legen, x: x, y: 6.7))
        ..welt.zuEnde()
        ..liegt();
    }
    expect(p.rundeAus, isTrue);
    expect(p.zaehle(), (seite: Seite.ich, punkte: 3));
    expect(p.punkte[Seite.ich], 3);
  });

  test('Ein zu kurz geworfenes Schweinchen kommt auf seinen Platz', () {
    final p = Boulepartie(const Platz(), anwurf: Seite.ich)
      ..wirf((art: Wurfart.legen, x: 0, y: 3))
      ..welt.zuEnde();
    expect(p.liegt(), isFalse);
    expect(p.welt.sau!.y, 7);
  });

  test('Die ruhigere Hand gewinnt meistens', () async {
    final siege = {Seite.ich: 0, Seite.gegner: 0};
    for (var n = 0; n < 12; n++) {
      final p = Boulepartie(const Platz(), anwurf: n.isEven ? Seite.ich : Seite.gegner, zufall: math.Random(n));
      final gut = Boulekopf(p, const Hand(streuung: 0.12)), schlecht = Boulekopf(p, const Hand(streuung: 0.6, blick: 0));
      while (p.sieger == null) {
        while (!p.rundeAus) {
          p
            ..wirf(await (p.dran == Seite.ich ? gut : schlecht).denke())
            ..welt.zuEnde()
            ..liegt();
        }
        p
          ..zaehle()
          ..naechsteRunde();
        expect(p.runde, lessThan(40));
      }
      siege[p.sieger!] = siege[p.sieger!]! + 1;
    }
    expect(siege[Seite.ich], greaterThanOrEqualTo(9), reason: '$siege');
  });
}
