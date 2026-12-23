import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/personenkachel.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

void main() {
  testWidgets('Der Bildschirmleser nennt an der Kachel Name, Rolle und Nummer und kann sie antippen', (t) async {
    final lesen = t.ensureSemantics();
    var getippt = 0;
    await t.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      home: Scaffold(
        body: PersonenKachel(look: LookDef.fromJson(const {}), name: 'Ahmet', dazu: 'Der Organisator', marke: 'Nr. 01', breite: 160, gewaehlt: true, onTap: () => getippt++),
      ),
    ));
    final kachel = find.bySemanticsLabel('Ahmet, Der Organisator, Nr. 01');
    expect(t.getSemantics(kachel), isSemantics(isButton: true, isSelected: true, hasTapAction: true));
    t.semantics.tap(find.semantics.byLabel('Ahmet, Der Organisator, Nr. 01'));
    await t.pump(const Duration(milliseconds: 400));
    expect(getippt, 1);
    lesen.dispose();
  });
}
