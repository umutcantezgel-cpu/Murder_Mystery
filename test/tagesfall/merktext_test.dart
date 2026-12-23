// Der Textmarker im „Fall des Tages“: Sätze lassen sich anstreichen, der Wortlaut bleibt.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/tagesfall/merktext.dart';
import 'package:mordakte/tagesfall/tagesfall.dart';

void main() {
  test('Die Sätze ergeben zusammen genau den Text', () {
    final faelle = (jsonDecode(File('content/tagesfall/faelle.json').readAsStringSync()) as Map)['faelle'] as List;
    for (final f in faelle.cast<Map<String, Object?>>().map(Kurzfall.ausJson)) {
      final s = Merktext.saetze(f.text);
      expect(s.join(), f.text);
      expect(s.length, greaterThan(1), reason: f.id);
      expect(s.every((x) => x.trim().length > 3), isTrue, reason: f.id);
    }
  });

  testWidgets('Ein Tipp streicht an, der zweite nimmt es weg', (t) async {
    await t.pumpWidget(const MaterialApp(home: Merktext('Es regnet. Alle sind nass.')));
    List<TextSpan> teile() => ((t.widget<RichText>(find.byType(RichText)).text as TextSpan).children!.single as TextSpan).children!.cast<TextSpan>();
    void tippe(int i) => (teile()[i].recognizer! as TapGestureRecognizer).onTap!();
    tippe(1);
    await t.pump();
    expect([for (final s in teile()) s.style?.backgroundColor != null], [false, true]);
    tippe(1);
    await t.pump();
    expect([for (final s in teile()) s.style?.backgroundColor != null], [false, false]);
    expect(find.text('Es regnet. Alle sind nass.'), findsOneWidget);
  });
}
