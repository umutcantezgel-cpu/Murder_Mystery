import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/pinsel.dart' show gaeste;
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/aufgaben/foto.dart';
import 'package:mordakte/rueckwaerts/aufgaben/telefon.dart';
import 'package:mordakte/rueckwaerts/gespann.dart';
import 'package:mordakte/rueckwaerts/klaenge.dart';
import 'package:mordakte/rueckwaerts/werkstatt.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

import 'mitspieler.dart';

/// Ein Gespräch, wie es im Vorrat steht.
final gespraech = (
  dinge: [for (var i = 0; i < 6; i++) (was: Wandding.values[i], text: 'Ding $i')],
  fragen: [for (var i = 0; i < 4; i++) (frage: 'Frage $i', ding: i, antworten: ['richtig', 'falsch', 'daneben'])],
);

/// Zwei Omas spielen miteinander: So lange dauert es, und so laut ist es.
({double zeit, int laerm}) spiele(Art art, int saat, int stufe, int rolle, {double hoechstens = 400}) {
  final a = baueAufgabe(art, saat, stufe, () => gespraech);
  var laerm = 0;
  late Gespann g;
  final zweite = <Kopf>[];
  g = Gespann(
    aufgabe: a,
    rolle: rolle,
    onTu: (r, was) {
      if (was case ['laut', final int n]) {
        laerm += n;
      } else if (a.darf(r, was)) {
        laerm += a.tu(r, was);
      }
    },
    onSag: (_, _) {},
    onRuf: (r) => zweite.first.gerufen(r),
    onKlang: (_, _) {},
    look: const [LookDef(), LookDef()],
    wirt: gaeste.first,
  );
  // Beim Foto redet sie in Sätzen. Die versteht nur ein Mensch.
  zweite.add(g.posten is FotoPosten ? Fotomensch(g.posten as FotoPosten, saat) : baueKopf(g.posten, saat + 1));
  var t = 0.0;
  while (!a.fertig && t < hoechstens) {
    g.vergeht(1 / 60);
    zweite.first.vergeht(1 / 60);
    t += 1 / 60;
  }
  return (zeit: t, laerm: laerm);
}

void main() {
  test('Hinter jedem Augenblick steckt ein Geräusch, das es gibt', () => expect(nachtKlaenge.values.toSet().difference(geraeuschNamen.keys.toSet()), isEmpty));

  for (final art in Art.values) {
    test('Oma und Oma schaffen es: ${art.name}', () {
      final zeilen = <String>[];
      for (var stufe = 0; stufe < 4; stufe++) {
        final zeiten = <double>[], laute = <int>[];
        for (var saat = 0; saat < 24; saat++) {
          final e = spiele(art, 1000 + saat * 37, stufe, saat % 2);
          expect(e.zeit, lessThan(400), reason: '${art.name}, Stufe $stufe, Saat $saat wird nie fertig');
          zeiten.add(e.zeit);
          laute.add(e.laerm);
        }
        zeiten.sort();
        laute.sort();
        zeilen.add('Stufe $stufe: ${zeiten.first.round()} bis ${zeiten.last.round()} s, Mitte ${zeiten[12].round()} s, Lärm ${laute.first} bis ${laute.last}, Mitte ${laute[12]}');
        expect(laute[12], lessThan(6), reason: '${art.name}, Stufe $stufe ist zu laut');
      }
      printOnFailure(zeilen.join('\n'));
      // ignore: avoid_print
      if (const bool.fromEnvironment('ZEITEN')) print('${art.name}\n${zeilen.join('\n')}');
    });
  }
}
