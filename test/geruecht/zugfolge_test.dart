// Lange Zuglisten gehen in Stücken hinaus: Der Dienst dazwischen nimmt je Nachricht nur eine bestimmte Länge.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';

void main() {
  List<Zug> viele(int n) => [for (var i = 0; i < n; i++) (von: 'ada', was: ['bild', i, 'x' * (200 + 331 * i % 5000)])];

  ({Zugfolge chefin, Zugfolge gast, List<String> post}) paar(List<Zug> da) {
    final post = <String>[];
    late final Zugfolge chefin, gast;
    chefin = Zugfolge(ich: 'ada', sende: (m) => post.add(jsonEncode(m)), leitet: () => true, darf: (_) => true, bisher: da);
    gast = Zugfolge(ich: 'ben', sende: (_) {}, leitet: () => false, darf: (_) => true);
    addTearDown(chefin.dispose);
    addTearDown(gast.dispose);
    return (chefin: chefin, gast: gast, post: post);
  }

  Map<String, Object?> auf(String s) => (jsonDecode(s) as Map).cast();

  test('Wer dazukommt, bekommt alles, auch wenn die Stücke durcheinander eintreffen', () {
    final (:chefin, :gast, :post) = paar(viele(120));
    chefin.empfange('ben', {'frag': 1});
    expect(post.length, greaterThan(3));
    expect(post.map((s) => s.length).reduce(math.max), lessThan(80000));
    var gemeldet = 0;
    gast.addListener(() => gemeldet++);
    for (final s in [...post]..shuffle(math.Random(2))) {
      gast.empfange('ada', auf(s));
    }
    expect((gast.laenge, gemeldet), (120, 1), reason: 'erst wenn alles da ist, und dann auf einmal');
    expect(gast.stand, chefin.stand);
  });

  test('Geht ein Stück verloren, hilft die nächste Nachfrage, und Altes mischt sich nicht mit Neuem', () {
    final (:chefin, :gast, :post) = paar(viele(120));
    chefin.empfange('ben', {'frag': 1});
    final erste = [...post];
    for (final s in erste.skip(1)) {
      gast.empfange('ada', auf(s));
    }
    expect(gast.laenge, 0);
    chefin.ziehe(['bild', 120, 'neu']);
    post.clear();
    chefin.empfange('ben', {'frag': 1});
    // Das verlorene Stück der alten Liste kommt doch noch, mitten in der neuen.
    gast.empfange('ada', auf(post.first));
    gast.empfange('ada', auf(erste.first));
    for (final s in post) {
      gast.empfange('ada', auf(s));
    }
    expect(gast.laenge, 121);
    expect(gast.stand, chefin.stand);
  });

  test('Eine kurze Liste geht weiter in einer Nachricht', () {
    final (:chefin, :gast, :post) = paar(viele(6));
    chefin.empfange('ben', {'frag': 1});
    expect(post.length, 1);
    gast.empfange('ada', auf(post.single));
    expect(gast.stand, chefin.stand);
  });
}
