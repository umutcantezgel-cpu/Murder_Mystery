// Am PC steht der Zeiger oft neben dem Blatt, das man lesen will. Das Rad rollt es trotzdem.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/mausrad.dart';
import 'package:mordakte/stil/stil.dart';

void main() {
  final blatt = ScrollController(), liste = ScrollController();

  Future<void> rad(WidgetTester t, Offset ort, [double weit = 120]) async {
    final maus = TestPointer(1, PointerDeviceKind.mouse)..hover(ort);
    // Jeder Dreh ein neuer: Die Uhr steht im Test, also liegt der Zeiger jedes Mal ein Stück anders.
    await t.sendEventToBinding(maus.scroll(Offset(0, weit)));
    await t.pumpAndSettle();
  }

  Widget lang(ScrollController c, {double hoch = 3000}) => ListView(controller: c, children: [SizedBox(height: hoch)]);

  Future<void> seite(WidgetTester t, {required Widget links, double hoch = 3000}) => t.pumpWidget(MaterialApp(
        scrollBehavior: const MRollen(),
        builder: (_, kind) => Mausrad(child: kind!),
        home: Scaffold(body: Row(children: [SizedBox(width: 300, child: links), Expanded(child: lang(blatt, hoch: hoch))])),
      ));

  testWidgets('Neben dem Blatt rollt das Rad das Blatt, über dem Blatt nur einmal', (t) async {
    await seite(t, links: const Center(child: Text('Titel')));
    await rad(t, const Offset(100, 300));
    expect(blatt.offset, 120);
    await rad(t, const Offset(600, 300));
    expect(blatt.offset, 240);
    await rad(t, const Offset(110, 300), -500);
    expect(blatt.offset, 0);
  });

  testWidgets('Zwei Finger auf dem Tastfeld wirken genauso', (t) async {
    await seite(t, links: const Center(child: Text('Titel')));
    Future<void> wisch(Offset ort) async {
      final finger = await t.createGesture(kind: PointerDeviceKind.trackpad);
      await finger.panZoomStart(ort);
      for (var i = 1; i <= 5; i++) {
        await finger.panZoomUpdate(ort, pan: Offset(0, -40.0 * i), timeStamp: Duration(milliseconds: 100 * i));
      }
      await t.pump();
      await finger.panZoomEnd(timeStamp: const Duration(seconds: 2));
      await t.pumpAndSettle();
    }

    await wisch(const Offset(100, 300));
    final einmal = blatt.offset;
    expect(einmal, inInclusiveRange(120, 260));
    await wisch(const Offset(600, 300));
    expect(blatt.offset - einmal, inInclusiveRange(120, 260));
  });

  testWidgets('Eine Liste unter dem Zeiger behält das Rad, auch an ihrem Ende', (t) async {
    await seite(t, links: lang(liste, hoch: 700));
    await rad(t, const Offset(100, 300), 900);
    expect((liste.offset, blatt.offset), (100, 0));
    await rad(t, const Offset(101, 300), 900);
    expect((liste.offset, blatt.offset), (100, 0));
  });

  testWidgets('Wer das Rad selbst braucht, bekommt es allein', (t) async {
    var gedreht = 0;
    await seite(t, links: Listener(behavior: HitTestBehavior.opaque, onPointerSignal: (e) => nimmRad(e, (_) => gedreht++), child: const SizedBox.expand()));
    await rad(t, const Offset(100, 300));
    expect((gedreht, blatt.offset), (1, 0));
  });

  testWidgets('Rollt nichts auf und ab, rückt die Plakatreihe weiter', (t) async {
    final reihe = ScrollController();
    await t.pumpWidget(MaterialApp(
      scrollBehavior: const MRollen(),
      builder: (_, kind) => Mausrad(child: kind!),
      home: Column(children: [
        const Expanded(child: SizedBox.expand()),
        SizedBox(height: 120, child: ListView(controller: reihe, scrollDirection: Axis.horizontal, children: const [SizedBox(width: 3000)])),
      ]),
    ));
    await rad(t, const Offset(100, 200));
    expect(reihe.offset, 120);
    await rad(t, const Offset(100, 560));
    expect(reihe.offset, 240);
  });

  testWidgets('Hinter einem Fenster rollt nichts mit', (t) async {
    await seite(t, links: const Center(child: Text('Titel')));
    showDialog<void>(context: t.element(find.text('Titel')), builder: (_) => const AlertDialog(content: Text('Wirklich?')));
    await t.pumpAndSettle();
    await rad(t, const Offset(100, 300));
    expect(blatt.offset, 0);
  });
}
