// Die Zimmer und die Regeln am Pult: Jedes Rätsel geht auf, und der Spielstand vergisst nichts.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/hotel/gespraech.dart';
import 'package:mordakte/hotel/stand.dart';
import 'package:mordakte/meta/meta_store.dart';

import 'hotel_hilfe.dart';

void main() {
  for (final sprache in const ['de', 'en']) {
    test('Jedes Zimmer lässt sich ohne Wink und mit allen Sternen ganz erfragen ($sprache)', () {
      final v = hotelvorrat(sprache);
      expect(v.zimmer.length, Hotelstand.letzter);
      for (final z in v.zimmer) {
        final g = Gespraech(z);
        for (var neu = true; neu;) {
          neu = false;
          for (final (i, f) in z.fragen.indexed) {
            if (f.fund != null && g.sichtbar(i) && !g.gefragt.contains(i)) neu = g.stelle(i) || neu;
          }
        }
        expect(g.funde.length, z.funde.length, reason: z.titel);
        expect(g.sterne, 3, reason: z.titel);
        // Zu jedem Thema gibt es sofort etwas zu fragen, und die vier Erklärungen sind verschieden.
        for (final thema in z.themen) {
          expect(thema.fragen.any((f) => f.nach.isEmpty), isTrue, reason: '${z.titel}: ${thema.name}');
        }
        expect({for (final i in g.erklaerungen) g.erklaerung(i)}.length, 4, reason: z.titel);
        expect(g.rate(0), isTrue);
      }
    });
  }

  test('Sterne kosten: ein Wink, eine falsche Erklärung, zu viele Fragen, nie unter einen', () {
    final v = hotelvorrat(), g = Gespraech(v.zimmer.first);
    expect((g.sterne, g.nochFrei), (3, g.frei));
    g.wink();
    expect(g.sterne, 2);
    expect(g.rate(2), isFalse);
    expect(g.sterne, 1);
    g.rate(1);
    expect(g.sterne, 1);

    final f = Gespraech(v.zimmer.first);
    for (var i = 0; i < f.zimmer.fragen.length; i++) {
      f.stelle(i);
      expect(f.sterne, f.gefragt.length > f.frei ? 2 : 3);
    }
    // Zweimal dasselbe fragen kostet nichts.
    final zahl = f.gefragt.length;
    f.stelle(0);
    expect(f.gefragt.length, zahl);
  });

  test('Ein angefangenes Gespräch geht beim nächsten Mal weiter, auch mit einem beschädigten Stand', () {
    final v = hotelvorrat(), z = v.zimmer[4], meta = MetaStore.memory(), g = Gespraech(z);
    for (final (i, f) in z.fragen.indexed) {
      if (f.nach.isEmpty) g.stelle(i);
    }
    g
      ..wink()
      ..rate(3);
    meta.hotel.merkeGespraech(g.stand);
    expect(meta.hotel.angefangen, z.nummer);
    expect(meta.hotel.gespraech(z.nummer + 1), isNull);
    final h = Gespraech(z, meta.hotel.gespraech(z.nummer));
    expect([h.gefragt, h.funde, h.winke, h.verworfen, h.sterne], [g.gefragt, g.funde, g.winke, g.verworfen, g.sterne]);
    final k = Gespraech(z, {'nr': z.nummer, 'gefragt': [99, 'x', 0], 'winke': 77, 'verworfen': [0, 12, 1]});
    expect([k.gefragt, k.winke, k.verworfen], [[0], z.winke.length, {1}]);
  });

  test('Neun Zimmer im Stock ergeben einen Tee, vier Tees den letzten Schlüssel', () {
    final meta = MetaStore.memory();
    expect((meta.hotel.naechstes(), meta.hotel.letzterOffen, meta.hotel.wartenderTee), (1, false, null));
    for (var stock = 0; stock < Hotelstand.stockwerke; stock++) {
      for (final (i, nr) in Hotelstand.imStock(stock).take(Hotelstand.fuerTee).indexed) {
        expect(meta.hotel.teeFertig(stock), isFalse);
        // Auch was in der Runde erzählt wurde, zählt.
        i.isEven ? meta.hotel.merke(nr, 2) : meta.hotel.merkeErzaehlt(nr);
      }
      expect(meta.hotel.wartenderTee, stock);
      expect(meta.hotel.letzterOffen, isFalse);
      meta.hotel.merkeTee(stock);
      expect(meta.hotel.wartenderTee, isNull);
    }
    expect(meta.hotel.letzterOffen, isTrue);
    expect(meta.hotel.bekannte, 36);
    // Ein schlechteres Ergebnis nimmt keinen Stern weg.
    meta.hotel.merke(1, 1);
    expect(meta.hotel.sterne(1), 2);
    for (var nr = 1; nr <= Hotelstand.zimmer; nr++) {
      meta.hotel.merke(nr, 3);
    }
    expect(meta.hotel.naechstes(), Hotelstand.letzter);
    meta.hotel.merke(Hotelstand.letzter, 3);
    expect((meta.hotel.naechstes(), meta.hotel.alleSterne), (null, Hotelstand.letzter * 3));
  });

  test('Vier Nachtkapitel, deutsch und englisch gleich lang', () {
    final de = hotelvorrat(), en = hotelvorrat('en');
    expect(de.nacht.length, Hotelstand.stockwerke);
    for (final (i, k) in de.nacht.indexed) {
      expect(k.absaetze.length, en.nacht[i].absaetze.length);
      expect(k.absaetze.length, greaterThan(2));
    }
  });
}
