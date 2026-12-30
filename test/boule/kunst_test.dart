import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/boule/kunst.dart';
import 'package:mordakte/boule/regeln.dart';

Map<String, Object?> _lies(String pfad) => (jsonDecode(File(pfad).readAsStringSync()) as Map).cast();

/// Wirft [wuerfe] der Reihe nach und sagt, ob das Kunststück danach geschafft ist.
bool _gelingt(Kunststueck k, List<Wurfziel> wuerfe) {
  final w = k.welt(const Platz()), gehoert = <Stoss>{};
  late Kugel wurf;
  for (final (i, z) in wuerfe.indexed) {
    w.wirf(wurf = Kugel(i, Seite.ich), z);
    for (var n = 0; n < 200 && !w.ruhig; n++) {
      w.weiter(0.1, (s, _) => gehoert.add(s));
    }
    w.zuEnde();
  }
  return k.geschafft(w, wurf, gehoert);
}

void main() {
  final de = _lies('content/altstadt/boule.json'), en = _lies('content/altstadt/en/boule.json');
  final karten = [for (final k in de['kunst']! as List) Kunststueck((k as Map).cast())];

  test('Zwölf Karten, in beiden Sprachen dieselben Aufgaben', () {
    expect(karten.length, 12);
    expect(karten.map((k) => k.id).toSet().length, 12);
    Object? ohneText(Object? k) => {...(k! as Map)}..removeWhere((s, _) => const {'name', 'text', 'rueck'}.contains(s));
    expect([for (final k in en['kunst']! as List) ohneText(k)], [for (final k in de['kunst']! as List) ohneText(k)]);
  });

  for (final k in karten) {
    test('${k.name}: Emils Wurf gelingt, auch wenn die Hand ein wenig zittert, und von allein geht es nicht', () {
      expect(k.loesung.length, k.wuerfe);
      expect(_gelingt(k, k.loesung), isTrue);
      final erster = k.loesung.first;
      if (k.wuerfe == 1) {
        final knapp = [for (final (dx, dy) in const [(0.02, 0.0), (-0.02, 0.0), (0.0, 0.04), (0.0, -0.04)]) _gelingt(k, [(art: erster.art, x: erster.x + dx, y: erster.y + dy)])];
        expect(knapp.where((g) => g).length, greaterThanOrEqualTo(3), reason: '$knapp');
      }
      // Ein Wurf ins Leere darf nicht zählen.
      expect(_gelingt(k, [for (final _ in k.loesung) (art: Wurfart.legen, x: -1.5, y: 4.0)]), isFalse);
    });
  }
}
