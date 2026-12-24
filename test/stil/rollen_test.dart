import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/rollen.dart';

void main() {
  final seite = ScrollController(), reihe = ScrollController();
  Widget app(Widget kind) => MaterialApp(scrollBehavior: const MRollen(), home: Material(child: kind));
  Widget karten({ScrollController? rolle, int zahl = 30}) => SizedBox(
    height: 120,
    child: ListView(scrollDirection: Axis.horizontal, controller: rolle, children: [for (var i = 0; i < zahl; i++) SizedBox(width: 100, child: Text('$i'))]),
  );

  Future<void> rad(WidgetTester t, Finder wo, Offset weit) async {
    final maus = TestPointer(1, PointerDeviceKind.mouse)..hover(t.getCenter(wo));
    await t.sendEventToBinding(maus.scroll(weit));
    await t.pumpAndSettle();
  }

  testWidgets('Das Mausrad bewegt eine Reihe seitwärts, bis sie zu Ende ist', (t) async {
    await t.pumpWidget(app(karten(rolle: reihe)));
    await rad(t, find.byType(ListView), const Offset(0, 250));
    expect(reihe.offset, 250);
    await rad(t, find.byType(ListView), const Offset(0, -900));
    expect(reihe.offset, 0);
    await rad(t, find.byType(ListView), const Offset(0, 90000));
    expect(reihe.offset, reihe.position.maxScrollExtent);
  });

  testWidgets('Auf einer Seite, die selbst rollt, gehört ihr das Rad', (t) async {
    await t.pumpWidget(app(ListView(controller: seite, children: [karten(rolle: reihe), const SizedBox(height: 3000)])));
    await rad(t, find.text('2'), const Offset(0, 60));
    expect((seite.offset, reihe.offset), (60, 0));
  });

  testWidgets('Mit gedrückter Maus lässt sich die Reihe ziehen, ein Klick bleibt ein Klick', (t) async {
    var klicks = 0;
    await t.pumpWidget(
      app(
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            controller: reihe,
            children: [for (var i = 0; i < 30; i++) SizedBox(width: 100, child: InkWell(onTap: () => klicks++, child: Text('$i')))],
          ),
        ),
      ),
    );
    await t.tap(find.text('3'), kind: PointerDeviceKind.mouse);
    expect(klicks, 1);
    await t.drag(find.text('4'), const Offset(-200, 0), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(reihe.offset, greaterThan(150));
    expect(klicks, 1);
  });

  testWidgets('Passt alles ins Fenster, bleibt die Maus für die Karten frei', (t) async {
    var gezogen = 0.0;
    await t.pumpWidget(
      app(
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [GestureDetector(onPanUpdate: (d) => gezogen += d.delta.dx, child: const SizedBox(width: 200, child: Text('Karte')))],
          ),
        ),
      ),
    );
    await t.drag(find.text('Karte'), const Offset(80, 0), kind: PointerDeviceKind.mouse);
    expect(gezogen, greaterThan(60));
  });

  testWidgets('Seiten blättert das Rad einzeln um', (t) async {
    final buch = PageController();
    await t.pumpWidget(app(PageView(controller: buch, children: const [Text('A'), Text('B'), Text('C')])));
    final maus = TestPointer(1, PointerDeviceKind.mouse)..hover(t.getCenter(find.byType(PageView)));
    await t.sendEventToBinding(maus.scroll(const Offset(0, 100)));
    await t.pump(const Duration(milliseconds: 40));
    await t.sendEventToBinding(maus.scroll(const Offset(0, 100)));
    await t.pumpAndSettle();
    expect(buch.page, 1);
    await rad(t, find.byType(PageView), const Offset(0, -100));
    expect(buch.page, 0);
  });
}
