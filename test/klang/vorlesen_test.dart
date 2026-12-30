// Was sich vorlesen lässt, ist ganz aufgenommen: die Nachteinsätze, der Fortsetzungsroman in jeder Fassung und die Wochenkrimis.
// Wer an diesen Texten etwas ändert, nimmt sie neu auf (`werkstatt/stimme.py vorlesen`), sonst fehlt der Satz beim Vorlesen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/einsatz/einsatz.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/zeitung/roman.dart';
import 'package:mordakte/zeitung/roman_seite.dart';

typedef Zeile = (String? wer, String text);

/// Alles, was auf den Seiten des Romans vorgelesen werden kann, egal welche Briefe gedruckt und welche Wörter gewählt sind.
Set<Zeile> romanzeilen(Roman r, Map<String, dynamic> roh) {
  final zeilen = <Zeile>{}, worte = (roh['worte'] as Map).keys.cast<String>().toList(), wer = [for (final l in r.leser) l.kennung];
  for (var teil = 0; teil < r.teile; teil++) {
    zeilen.add((null, r.teiltitel(teil)));
    // Jeder Brief davor, von der ersten bis zur letzten Möglichkeit, und jedes Wort in jeder Lücke.
    for (var k = 0; k < (teil == 0 ? 1 : 27); k++) {
      final briefe = [for (var i = 0; i < teil; i++) wer[(k ~/ const [1, 3, 9][(teil - 1 - i) % 3]) % 3]].join();
      for (var w = 0; w < 3; w++) {
        final Romanlauf lauf = (briefe: briefe, worte: {for (final n in worte) n: w}, schluesse: const []);
        final offen = (briefe: briefe, worte: {...lauf.worte}..remove(r.luecke(teil)?.name), schluesse: const <String>[]);
        zeilen.add((teil == 0 ? 'redaktion' : 'autorin', r.notiz(teil, lauf)));
        for (final l in [lauf, offen]) {
          for (final a in r.absaetze(teil, l)) {
            zeilen.add((null, RomanSeite.gelesen(a, r.luecke(teil), l.worte[r.luecke(teil)?.name])));
          }
        }
        if (!r.hatBriefe(teil)) continue;
        for (final l in wer) {
          zeilen.add((l, r.brief(teil, l)));
          if (r.nachsatz(teil, l, lauf) case final n?) zeilen.add((l, n));
        }
      }
    }
  }
  return zeilen;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Map<String, dynamic> roman(int nr) => jsonDecode(File('content/zeitung/${Roman.name(nr)}.json').readAsStringSync()) as Map<String, dynamic>;
  final krimi = (jsonDecode(File('content/zeitung/krimi.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();

  void pruefe(String name, String s, Iterable<Zeile> zeilen, int mindestens) {
    expect(zeilen.length, greaterThan(mindestens));
    final band = Kapitelstimme.aus(name, File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}$name/zeilen.band').readAsBytesSync());
    addTearDown(band.dispose);
    expect([for (final (wer, text) in zeilen) if (!band.hat(wer, text)) '${wer ?? ''}: $text'], isEmpty, reason: '$s $name');
  }

  // Englisch kommt dazu, sobald diese Bänder gesprochen sind.
  for (final s in ['de']) {
    test('Die Nachteinsätze liest der Erzähler ($s)', () async {
      sprache.value = s;
      addTearDown(() => sprache.value = 'de');
      final alle = await Einsaetze.laden();
      pruefe('einsaetze', s, [
        for (final e in alle) ...[
          for (final z in [...e.auftrag, ...e.gut, ...e.gesehen]) (null, z),
          for (final a in e.aufgaben) ...[(null, a.text), for (final o in a.wahl?.optionen ?? const []) (null, o.folge)],
          for (final f in e.funde) (null, f.text),
          for (final v in e.schloesser) if (v.text case final t?) (null, t),
        ],
        (null, oberflaeche.einsatz_gewarnt),
      ], 250);
    });

    for (final nr in [0, 1]) {
      test('Den ${nr + 1}. Fortsetzungsroman kann man sich anhören, wie immer er weitergeht ($s)', () => pruefe('zeitung_${Roman.name(nr)}', s, romanzeilen(Roman(roman(nr), s, nr: nr), roman(nr)), 200));
    }

    test('Die Wochenkrimis kann man sich anhören ($s)', () => pruefe('zeitung_krimi', s, [for (final k in krimi) for (final t in (k['teile'] as List).cast<Map<String, dynamic>>()) (null, t[s] as String)], 180));
  }
}
