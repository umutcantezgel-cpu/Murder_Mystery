// Im Browser steht eine ruhende Karte als Bild da: Schieben malt sie nicht neu, eine Änderung schon.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/ui/als_bild.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

void main() {
  tearDown(() => Schonung.an = false);

  Widget flaeche(Offset ort, Color farbe) => Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: const ValueKey('alles'),
          child: ColoredBox(
            color: const Color(0xFF000000),
            child: Transform.translate(
              offset: ort,
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox.square(
                  dimension: 40,
                  child: AlsBild(rand: 10, child: DecoratedBox(decoration: BoxDecoration(color: farbe, boxShadow: const [BoxShadow(color: Color(0xFF00FF00), spreadRadius: 5)]))),
                ),
              ),
            ),
          ),
        ),
      );

  Future<int> punkt(WidgetTester t, int x, int y) async => (await t.runAsync(() async {
        final bild = await t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('alles'))).toImage();
        final daten = (await bild.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        final b = bild.width;
        bild.dispose();
        return daten.getUint32((y * b + x) * 4);
      }))!;

  for (final an in [false, true]) {
    testWidgets('Karte und Schatten stehen am richtigen Fleck${an ? ', auch als Bild' : ''}', (t) async {
      Schonung.an = an;
      await t.pumpWidget(flaeche(const Offset(100, 60), const Color(0xFFFF0000)));
      expect(await punkt(t, 120, 80), 0xFF0000FF, reason: 'Karte');
      expect(await punkt(t, 97, 80), 0x00FF00FF, reason: 'Schatten links neben der Karte');
      expect(await punkt(t, 142, 102), 0x00FF00FF, reason: 'Schatten rechts unten');
      expect(await punkt(t, 90, 80), 0x000000FF, reason: 'dahinter');
    });
  }

  testWidgets('Schieben malt nichts neu, eine neue Farbe schon', (t) async {
    Schonung.an = true;
    RenderAlsBild karte() => t.renderObject<RenderAlsBild>(find.byType(AlsBild));
    await t.pumpWidget(flaeche(Offset.zero, const Color(0xFFFF0000)));
    expect(karte().gemalt, 1);
    for (var i = 1; i < 6; i++) {
      await t.pumpWidget(flaeche(Offset(i * 9, 0), const Color(0xFFFF0000)));
    }
    expect(karte().gemalt, 1);
    await t.pumpWidget(flaeche(const Offset(45, 0), const Color(0xFF0000FF)));
    expect(karte().gemalt, 2);
    expect(await punkt(t, 60, 20), 0x0000FFFF);
  });

  // „Der Augenzeuge“: Beim Nachbauen blieb am PC das alte Gesicht stehen, weil große Porträts eine eigene Malebene hatten.
  testWidgets('Auch ein großes Porträt wechselt im Bild sofort sein Gesicht', (t) async {
    Schonung.an = true;
    Widget foto(String hut) => Center(child: AlsBild(child: Portrait(look: LookDef(hat: hut), size: 300, background: false)));
    await t.pumpWidget(MediaQuery(data: const MediaQueryData(), child: foto('fedora')));
    final karte = t.renderObject<RenderAlsBild>(find.byType(AlsBild));
    expect(karte.gemalt, 1);
    await t.pumpWidget(MediaQuery(data: const MediaQueryData(), child: foto('none')));
    expect(karte.gemalt, 2);
  });
}
