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

  test('Niemand nimmt Path.combine direkt', () {
    final falsch = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.endsWith('ui/pfade.dart') && f.readAsStringSync().contains('Path.combine(')) f.path,
    ];
    expect(falsch, isEmpty, reason: 'Im Browser sind sonst Löcher gefüllt, siehe lib/ui/pfade.dart');
  });
}
