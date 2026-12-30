import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/passagiere/abend.dart';
import 'package:mordakte/passagiere/beruf.dart';
import 'package:mordakte/passagiere/reise.dart';
import 'package:mordakte/passagiere/stand.dart';
import 'package:mordakte/passagiere/tisch.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'passagier_hilfe.dart';

void main() {
  final vorrat = passagiervorrat(), englisch = passagiervorrat('en');

  Abend decke(Reise r) {
    final t = r.tisch!;
    return Abend(
      vorrat: vorrat,
      tisch: loseTisch(r.vorgabe, RngRandom(Rng(r.tischsaat)), kartei: vorrat.leute.length, nicht: t.nichtAmTisch, merkmale: (p) => vorrat.leute[p].merkmale),
      stand: t,
      saat: r.tischsaat,
      geduld: r.geduld,
      gespraeche: r.gespraeche,
    );
  }

  for (final route in Route.values) {
    test('${route.name}: Wer genau zuhört, kommt bei jeder Windstärke an', () {
      for (var wind = 0; wind <= 12; wind += route == Route.welt ? 3 : 1) {
        var r = Reise(saat: 1000 + wind, route: route, wind: wind, berufe: [8, 12, 18, 24][route.index]);
        while (!r.angekommen) {
          expect(r.karte[r.tag].length, inInclusiveRange(2, 3));
          r.waehle(r.moeglich.last);
          expect(r.auslage('kiosk', 4).toSet(), hasLength(4));
          r.zuTisch();
          final a = decke(r);
          a.hoerZu();
          // Mitten am Abend weggelegt und wieder geholt: derselbe Tisch, dieselben Sätze.
          final vorher = [for (final z in a.alleSaetze) a.text(z)];
          r = Reise.aus(jsonDecode(jsonEncode(r)) as Map);
          final b = decke(r);
          expect([for (final z in b.alleSaetze) b.text(z)], vorher);
          b.geduld = 5;
          b.loese();
          expect(b.fertig, isTrue, reason: '$route, Wind $wind, Abend ${r.tag}');
          if (r.gespraeche == null) expect(b.stand.falsch, 0, reason: '$route, Wind $wind, Abend ${r.tag}');
          for (final z in b.alleSaetze) {
            expect(b.text(z), allOf(isNotEmpty, isNot(contains('{'))));
            expect(englisch.satz(z.satz, z.als, b.name), allOf(isNotEmpty, isNot(contains('{'))));
          }
          final x = r.abrechnung(b.n, const []);
          r.naechsterTag(x.grund + x.ungehoert + x.wetter + x.sauber + x.mannschaft, const []);
        }
      }
    });
  }

  test('Jede Hilfe sagt die Wahrheit', () {
    for (var saat = 0; saat < 12; saat++) {
      final t = loseTisch(Vorgabe(plaetze: 9, tricks: const [Trick.schwindler, Trick.nachahmer, Trick.fluesterer], seekrank: 1, berufe: Beruf.values.take(14).toList()), RngRandom(Rng(saat)), kartei: vorrat.leute.length, merkmale: (p) => vorrat.leute[p].merkmale);
      for (final h in Hilfe.values) {
        final a = Abend(vorrat: vorrat, tisch: t, stand: Tischstand(), saat: saat, geduld: 3)
          ..hoerZu()
          ..hoerZu();
        if (!a.geht(h)) continue;
        a
          ..hilfe(h, null)
          ..zeigeIrgendwen();
        expect(a.nochMoeglich(), contains(t.wahrheit), reason: h.name);
      }
    }
  });

  test('Der Rat der Kapitänin stimmt', () {
    for (var saat = 0; saat < 20; saat++) {
      final t = loseTisch(Vorgabe(plaetze: 8, tricks: const [Trick.schwindler, Trick.nachahmer], berufe: Beruf.values.take(10).toList()), RngRandom(Rng(saat)), kartei: vorrat.leute.length, merkmale: (p) => vorrat.leute[p].merkmale);
      final a = Abend(vorrat: vorrat, tisch: t, stand: Tischstand(), saat: saat, geduld: 3);
      while (a.hoerZu()) {
        if (a.suche() case final rat?) expect(t.blinde.contains(rat.platz), rat.blind);
      }
      expect(a.suche(), isNotNull);
    }
  });

  test('Spielstand: Kartei, Wind und Logbuch wachsen, das Angefangene bleibt liegen', () {
    Map<String, Object?> j = {};
    Passagierstand stand() => Passagierstand(jsonDecode(jsonEncode(j)) as Map<String, Object?>, (x) => j = x);
    expect(stand().offen(Route.donau), isTrue);
    expect(stand().offen(Route.mittelmeer), isFalse);
    final r = Reise(saat: 3, route: Route.donau, wind: 0, berufe: stand().berufe)..gefunden.addAll([4, 7]);
    stand().merkeReise(r);
    expect(stand().reise!.saat, 3);
    stand()
      ..merkeGefunden(4)
      ..merkeGefunden(4);
    final berufe = stand().berufe;
    stand().merkeEnde(r, geschafft: true);
    expect(stand().reise, isNull);
    expect(stand().kartei, contains(4));
    expect(stand().offen(Route.mittelmeer), isTrue);
    expect(stand().hoechsterWind(Route.donau), 1);
    expect(stand().logbuch, 1);
    expect(stand().berufe, berufe + 2);
    stand().merkeTag('2026-12-29', 2);
    stand().merkeTag('2026-12-29', 1);
    expect(stand().tag('2026-12-29'), 2);
  });
}
