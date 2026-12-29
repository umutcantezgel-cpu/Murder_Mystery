import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geraet/neigung.dart';
import 'package:mordakte/geraet/schwerkraft.dart';
import 'package:mordakte/geraet/tiefe.dart';

/// Schwerkraft eines Handys: [auf] Grad aufgerichtet, [rechts] Grad nach rechts gekippt.
Oben _haltung(double auf, double rechts) {
  final a = auf * math.pi / 180, r = rechts * math.pi / 180;
  return (x: -math.sin(r), y: math.sin(a) * math.cos(r), z: math.cos(a) * math.cos(r));
}

void main() {
  test('Null ist die Haltung der Person, Kippen schlägt aus, die Mitte folgt langsam', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final sensor = StreamController<Oben>.broadcast(sync: true);
    final n = Neigung(sensor: sensor.stream, kippt: true);
    void messen(Oben lage, int mal) {
      for (var i = 0; i < mal; i++) {
        sensor.add(lage);
      }
    }

    messen(_haltung(50, 0), 1);
    expect(sensor.hasListener, isFalse, reason: 'Ohne Zuhörer läuft der Sensor nicht');
    void zuhoerer() {}
    n.addListener(zuhoerer);
    messen(_haltung(50, 0), 50);
    expect(n.value, Offset.zero);
    messen(_haltung(50, 14), 40);
    expect(n.value.dx, greaterThan(0.5));
    expect(n.value.dy.abs(), lessThan(0.05));
    messen(_haltung(50, 40), 40);
    expect(n.value.dx, inInclusiveRange(0.85, 1));
    messen(_haltung(50, 40), 2000);
    expect(n.value.dx.abs(), lessThan(0.05), reason: 'So hält sie es jetzt');
    messen(_haltung(36, 40), 40);
    expect(n.value.dy, lessThan(-0.2));
    n.removeListener(zuhoerer);
    expect(sensor.hasListener, isFalse);
  });

  Widget buehne({required Neigung neigung, bool ruhig = false}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: ruhig),
          child: Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: TiefenBuehne(neigung: neigung, ebenen: const [
                TiefenEbene(weite: 10, child: ColoredBox(key: ValueKey('hinten'), color: Color(0xFF112233))),
                TiefenEbene(weite: -16, child: ColoredBox(key: ValueKey('vorn'), color: Color(0x88FFFFFF))),
              ]),
            ),
          ),
        ),
      );

  testWidgets('Am PC folgen die Ebenen der Maus gegenläufig, der Rand bleibt gefüllt', (tester) async {
    await tester.pumpWidget(buehne(neigung: Neigung(kippt: false)));
    final mitte = tester.getCenter(find.byType(TiefenBuehne));
    final rahmen = tester.getRect(find.byType(TiefenBuehne));
    expect(tester.getRect(find.byKey(const ValueKey('hinten'))), rahmen.inflate(10));
    final maus = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await maus.addPointer(location: Offset.zero);
    await maus.moveTo(mitte + const Offset(99, 0));
    await tester.pumpAndSettle();
    final hinten = tester.getRect(find.byKey(const ValueKey('hinten'))), vorn = tester.getRect(find.byKey(const ValueKey('vorn')));
    expect(hinten.center.dx, closeTo(mitte.dx - 10, 0.5));
    expect(vorn.center.dx, closeTo(mitte.dx + 16, 0.5));
    expect(hinten.right, greaterThanOrEqualTo(rahmen.right));
    expect(vorn.left, lessThanOrEqualTo(rahmen.left));
    await maus.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.byKey(const ValueKey('vorn'))), mitte);
    await maus.removePointer();
  });

  testWidgets('Bewegung reduzieren: alles steht, der Sensor bleibt aus', (tester) async {
    final sensor = StreamController<Oben>.broadcast();
    await tester.pumpWidget(buehne(neigung: Neigung(sensor: sensor.stream, kippt: true), ruhig: true));
    expect(sensor.hasListener, isFalse);
    await tester.pumpWidget(buehne(neigung: Neigung(sensor: sensor.stream, kippt: true)));
    expect(sensor.hasListener, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(sensor.hasListener, isFalse);
  });
}
