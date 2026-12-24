import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/vorleser.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

/// Ein Band wie aus `werkstatt/stimme.py baender`, die Aufnahmen sind Platzhalter.
Uint8List band(Map<String, int> zeilen) {
  var ab = 0;
  final kopf = utf8.encode(jsonEncode({
    for (final MapEntry(:key, value: ms) in zeilen.entries) '${Aufnahmen.pruefsumme(key)}': [(ab += 10) - 10, 10, ms],
  }));
  return Uint8List.fromList([...Uint8List(4)..buffer.asByteData().setUint32(0, kopf.length, Endian.little), ...kopf, ...Uint8List(ab)]);
}

void main() {
  test('Eine Aufnahme gilt für ihre Person und ihren Wortlaut', () {
    final s = Kapitelstimme.aus('ravensmoor_01', band({'butler: Sie wünschen?': 1200, ': Es regnet.': 1500}));
    expect(s.hat('butler', 'Sie wünschen?'), isTrue);
    expect(s.hat('zofe', 'Sie wünschen?'), isFalse);
    expect(s.hat('butler', 'Sie wünschen bitte?'), isFalse);
    expect(s.hat(null, 'Es regnet.'), isTrue);
    expect(s.dauer('butler', 'Sie wünschen?'), const Duration(milliseconds: 1200));
    expect(s.dauer('butler', 'Eins zwei drei vier fünf sechs.'), const Duration(milliseconds: 2700));
    s.dispose();
  });

  testWidgets('Ohne Ton bleibt jede Zeile ihre Lesezeit stehen, Weiterblättern bricht ab', (tester) async {
    final s = Kapitelstimme.stumm('geschichte_01');
    expect(s.gibtEs, isFalse);
    final zeilen = [(null, 'Eins zwei drei.'), ('marlies', 'Vier fünf sechs sieben.')];
    final dran = <int>[];
    bool? fertig;
    s.sprichAlle(zeilen, vor: dran.add).then((f) => fertig = f);
    await tester.pump(const Duration(milliseconds: 1700));
    expect(dran, [0]);
    await tester.pump(const Duration(milliseconds: 200));
    expect(dran, [0, 1]);
    await tester.pump(const Duration(milliseconds: 2200));
    expect(fertig, isTrue);

    dran.clear();
    s.sprichAlle(zeilen, vor: dran.add).then((f) => fertig = f);
    await tester.pump(const Duration(milliseconds: 100));
    s.stopp();
    await tester.pump(const Duration(seconds: 3));
    expect(fertig, isFalse);
    expect(dran, [0]);
    s.dispose();
  });

  testWidgets('Im Handgriff wird vorgelesen, was im Band liegt, und sonst nichts', (tester) async {
    final s = Kapitelstimme.aus('geschichte_18', band({': Ein Ring im Staub.': 1200, 'thekla: Notausgänge.': 900}));
    late BuildContext hier;
    await tester.pumpWidget(Vorleser(stimme: s, child: Builder(builder: (c) {
      hier = c;
      return const SizedBox();
    })));
    expect(Vorleser.lies(hier, 'Ein Ring im Staub.'), const Duration(milliseconds: 1200));
    expect(Vorleser.lies(hier, 'Notausgänge.', wer: 'thekla'), const Duration(milliseconds: 900));
    // Beim Befragen erzählt manchmal der Erzähler, was die Person tut.
    expect(Vorleser.lies(hier, 'Ein Ring im Staub.', wer: 'thekla'), const Duration(milliseconds: 1200));
    expect(Vorleser.lies(hier, 'Notausgänge.'), isNull);
    expect(Vorleser.lies(hier, 'Zieh mit dem Finger.'), isNull);
    Vorleser.still(hier);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    s.dispose();
  });
}
