import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/bildwaage.dart';

void main() {
  // Ein Rechner, der je Bild [fest] Sekunden braucht und dazu etwas je Bildpunkt.
  (Bildwaage, List<int>) rechner({required double fest, required double punkte, bool Function(int)? aendert}) {
    final gestellt = <int>[];
    late final Bildwaage w;
    w = Bildwaage(
      stufe: 0,
      stelle: (s) {
        if (!(aendert?.call(s) ?? true)) return false;
        gestellt.add(s);
        return true;
      },
    );
    for (var i = 0; i < 1000; i++) {
      w.bild(fest + punkte * const [1.0, 0.75, 0.5][w.stufe]);
    }
    return (w, gestellt);
  }

  test('Ein schneller Rechner behält die volle Auflösung', () {
    final (w, gestellt) = rechner(fest: 0.006, punkte: 0.011);
    expect(w.stufe, 0);
    expect(gestellt, isEmpty);
  });

  test('Ein schwacher Rechner bekommt nur so viele Stufen, wie er braucht', () {
    expect(rechner(fest: 0.004, punkte: 0.032).$1.stufe, 1);
    expect(rechner(fest: 0.004, punkte: 0.05).$2, [1, 2]);
    expect(rechner(fest: 0.004, punkte: 0.09).$2, [2], reason: 'gleich die sparsamste');
  });

  test('Liegt es nicht an den Bildpunkten, bleibt das Bild scharf', () {
    final (w, gestellt) = rechner(fest: 0.045, punkte: 0.002);
    expect(w.stufe, 0);
    expect(gestellt, [1, 0], reason: 'einmal versucht, zurückgenommen, nie wieder');
  });

  test('Eine Stufe, die am Fenster nichts ändert, wird übersprungen', () {
    final (w, gestellt) = rechner(fest: 0.004, punkte: 0.05, aendert: (s) => s == 2);
    expect(w.stufe, 2);
    expect(gestellt, [2]);
  });
}
