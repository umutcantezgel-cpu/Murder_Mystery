import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/pinsel.dart' show gaeste;
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/aufgaben/foto.dart';
import 'package:mordakte/rueckwaerts/aufgaben/telefon.dart';
import 'package:mordakte/rueckwaerts/gespann.dart';
import 'package:mordakte/rueckwaerts/werkstatt.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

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
  zweite.add(g.posten is FotoPosten ? _Fotomensch(g.posten as FotoPosten, saat) : baueKopf(g.posten, saat + 1));
  var t = 0.0;
  while (!a.fertig && t < hoechstens) {
    g.vergeht(1 / 60);
    zweite.first.vergeht(1 / 60);
    t += 1 / 60;
  }
  return (zeit: t, laerm: laerm);
}

class _Fotomensch extends Kopf {
  _Fotomensch(this.p, super.saat);
  @override
  final FotoPosten p;
  double _wann = 2;
  late final _reihe = [for (var i = 0; i < Foto.plaetze; i++) if (p.aufgabe.soll[i] >= 0) i];
  int _bei = -1;

  @override
  void gerufen(String ruf) {
    final a = p.aufgabe;
    if (p.rolle == 0 && ruf == 'muster') p.funk.rufe(a.stuecke[a.soll[_reihe[_bei]]].muster.name);
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (t < _wann || a.fertig) return;
    _wann = t + 3;
    if (p.rolle == 0) {
      if (a.falsch == 0) return p.funk.rufe('stimmt');
      _bei = _reihe.indexWhere((i) => a.ist[i] != a.soll[i]);
      return p.tippe(_reihe[_bei]);
    }
    if (a.falsch == 0) return p.tippe(9);
    if (p.gezeigt case final i? when a.ist[i] != a.soll[i]) {
      p
        ..tippe(a.ist.indexOf(a.soll[i]))
        ..tippe(i);
    }
  }
}

void main() {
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
