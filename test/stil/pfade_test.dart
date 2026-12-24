import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ui/pfade.dart';

void main() {
  test('Ein ausgeschnittenes Loch bleibt ein Loch, auch im Browser', () {
    final a = Path()..addRect(const Rect.fromLTRB(0, 0, 10, 10)), b = Path()..addRect(const Rect.fromLTRB(3, 3, 7, 7));
    final p = verschneide(PathOperation.difference, a, b);
    expect(p.fillType, PathFillType.evenOdd);
    expect(p.contains(const Offset(5, 5)), isFalse);
    expect(p.contains(const Offset(1, 1)), isTrue);
  });

  test('Nur die Ecken bleiben, der Umriss ist derselbe', () {
    final raute = Path()..addPolygon(const [Offset(50, 20), Offset(80, 35), Offset(50, 50), Offset(20, 35)], true);
    final balken = Path()..addRect(const Rect.fromLTRB(40, 30, 95, 60));
    final voll = verschneide(PathOperation.difference, Path()..addRect(const Rect.fromLTRB(-4000, -4000, 4000, 4000)), verschneide(PathOperation.union, raute, balken));
    final p = nurEcken(voll);
    expect(p.fillType, PathFillType.evenOdd);
    for (var x = 10.5; x < 100; x += 3) {
      for (var y = 10.25; y < 70; y += 3) {
        expect(p.contains(Offset(x, y)), voll.contains(Offset(x, y)), reason: '$x, $y');
      }
    }
    expect(p.getBounds(), rectMoreOrLessEquals(voll.getBounds(), epsilon: 0.1));
  });

  test('Niemand nimmt Path.combine direkt', () {
    final falsch = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.endsWith('ui/pfade.dart') && f.readAsStringSync().contains('Path.combine(')) f.path,
    ];
    expect(falsch, isEmpty, reason: 'Im Browser sind sonst Löcher gefüllt, siehe lib/ui/pfade.dart');
  });
}
