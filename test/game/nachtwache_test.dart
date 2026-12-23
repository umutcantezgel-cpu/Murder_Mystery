// Nachteinsatz: hören, sehen, nachsehen, hinterherlaufen, verlieren, fassen.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/schleichen.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../party_widgets/klasse_hilfe.dart';

void main() {
  final raster = TileGrid(klassenDaten('ravensmoor').szenario.map);

  /// Im Salon, mit dem Rücken zum Raum.
  Waechter posten({double blick = -math.pi / 2, bool schlaeft = false}) => Waechter('w', 4.5, 12.5, blick, halte: const [], schlaeft: schlaeft);

  /// Läuft in gerader Linie von [von] nach [nach].
  void gehe(Nachtwache n, (double, double) von, (double, double) nach, {bool geduckt = false}) {
    n.geduckt = geduckt;
    final d = dist(von.$1, von.$2, nach.$1, nach.$2), v = geduckt ? 2.1 : 3.2;
    for (var s = 0.0; s < d && n.ende == null; s += v / 30) {
      n.schritt(1 / 30, von.$1 + (nach.$1 - von.$1) * s / d, von.$2 + (nach.$2 - von.$2) * s / d);
    }
  }

  test('Aufrechte Schritte hört man, geduckte nicht', () {
    for (final geduckt in [false, true]) {
      var gehoert = 0;
      // Auf den Fliesen der Halle; im Salon daneben schluckt der Teppich alles.
      final n = Nachtwache(raster, waechter: [Waechter('w', 13.5, 9.5, -math.pi / 2, halte: const [])], onGehoert: (_) => gehoert++);
      gehe(n, (2.5, 14.5), (9.5, 14.5), geduckt: geduckt);
      expect(gehoert, 0);
      gehe(n, (11.5, 11.7), (16.5, 11.7), geduckt: geduckt);
      expect(gehoert, geduckt ? 0 : 1, reason: 'geduckt: $geduckt');
      expect(n.waechter.single.tun, geduckt ? WachTun.runde : isNot(WachTun.runde));
    }
  });

  test('Ein Geräusch lockt ihn an, danach geht er zurück', () {
    final w = posten();
    final n = Nachtwache(raster, waechter: [w]);
    n.schritt(1 / 30, 28, 2);
    n.laerm(8.5, 13.5, 6);
    expect(w.tun, WachTun.horcht);
    var war = double.infinity;
    for (var t = 0.0; t < 25; t += 1 / 30) {
      n.schritt(1 / 30, 28, 2);
      war = math.min(war, dist(w.x, w.y, 8.5, 13.5));
    }
    expect(war, lessThan(1), reason: 'er sieht nach');
    expect(w.tun, WachTun.runde);
    expect(dist(w.x, w.y, 4.5, 12.5), lessThan(0.4), reason: 'und steht wieder auf seinem Posten');
    expect(n.alarme, 0);
  });

  test('Wer schläft, sieht nichts und wacht von Lärm auf', () {
    final w = posten(blick: 0, schlaeft: true);
    final n = Nachtwache(raster, waechter: [w]);
    for (var t = 0.0; t < 4; t += 1 / 30) {
      n.schritt(1 / 30, 6.5, 12.5);
    }
    expect(w.tun, WachTun.schlaeft);
    expect(n.argwohn, 0);
    n.laerm(6.5, 13.5, 4);
    expect(w.wach, isTrue);
  });

  test('Erkannt heißt noch nicht gefasst: Wer verschwindet, entkommt', () {
    final w = posten(blick: 0);
    var entkommen = 0, entdeckt = 0;
    final n = Nachtwache(raster, waechter: [w], onEntdeckt: () => entdeckt++, onEntkommen: () => entkommen++);
    for (var t = 0.0; t < 5 && !n.gejagt; t += 1 / 30) {
      n.schritt(1 / 30, 8.5, 12.5);
    }
    expect(entdeckt, 1);
    // Weit weg und außer Sicht: Er sucht noch und gibt dann auf.
    for (var t = 0.0; t < 40; t += 1 / 30) {
      n.schritt(1 / 30, 28, 2);
    }
    expect(entkommen, 1);
    expect(n.ende, isNull);
    expect(w.tun, WachTun.runde);
  });

  test('Wer stehen bleibt, wird gefasst, auch im Schrank vor seinen Augen', () {
    for (final schrank in [false, true]) {
      final enden = <SchleichEnde>[];
      final n = Nachtwache(raster, waechter: [posten(blick: 0)], onEnde: enden.add);
      for (var t = 0.0; t < 12 && n.ende == null; t += 1 / 30) {
        n.schritt(1 / 30, 6.6, 12.5);
        if (schrank && n.gejagt) n.versteckt = true;
      }
      expect(enden, [SchleichEnde.entdeckt], reason: 'Schrank: $schrank');
    }
  });

  test('Ein leerer Blick in den Raum findet den Versteckten nicht', () {
    final w = posten();
    final n = Nachtwache(raster, waechter: [w])..versteckt = true;
    n.laerm(7.5, 13.5, 6);
    for (var t = 0.0; t < 20; t += 1 / 30) {
      n.schritt(1 / 30, 7.5, 13.5);
    }
    expect(n.alarme, 0);
    expect(w.tun, WachTun.runde);
  });

  test('Was nicht stimmt, bringt er in Ordnung', () {
    final w = posten();
    final erledigt = <(int, int)>[];
    final n = Nachtwache(raster, waechter: [w], onErledigt: (s, _) => erledigt.add(s.dran!));
    n.offen.add(const Stoerung(1.5, 8.5, dran: (1, 8)));
    for (var t = 0.0; t < 20; t += 1 / 30) {
      n.schritt(1 / 30, 28, 2);
    }
    expect(erledigt, [(1, 8)]);
    expect(n.offen, isEmpty);
    expect(w.tun, WachTun.runde);
  });

  test('Die Runde geht reihum und durch Türen', () {
    final w = Waechter('w', 4.5, 12.5, 0, halte: const [SchleichHalt(13.5, 11.5, pause: 1, umdrehen: true), SchleichHalt(4.5, 5.5, pause: 1), SchleichHalt(4.5, 12.5)]);
    final n = Nachtwache(raster, waechter: [w]);
    final nah = [double.infinity, double.infinity];
    for (var t = 0.0; t < 90; t += 1 / 30) {
      n.schritt(1 / 30, 28, 2);
      nah[0] = math.min(nah[0], dist(w.x, w.y, 13.5, 11.5));
      nah[1] = math.min(nah[1], dist(w.x, w.y, 4.5, 5.5));
    }
    expect(nah, everyElement(lessThan(0.6)));
    expect(w.tun, WachTun.runde);
  });
}
