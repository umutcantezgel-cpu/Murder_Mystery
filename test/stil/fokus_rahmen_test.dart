import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';

void main() {
  testWidgets('Verschwindet das Fenster mit dem Fokus, bleibt der Rahmen ruhig', (t) async {
    final offen = ValueNotifier(true);
    await t.pumpWidget(MaterialApp(
      home: FokusRahmen(
        child: ValueListenableBuilder(
          valueListenable: offen,
          builder: (_, an, _) => an ? MFokusFang(child: TextButton(onPressed: () {}, child: const Text('Weiter'))) : const SizedBox(),
        ),
      ),
    ));
    FokusRahmen.zeigen();
    addTearDown(FokusRahmen.verbergen);
    await t.pump();
    offen.value = false;
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(t.takeException(), isNull);
  });
}
