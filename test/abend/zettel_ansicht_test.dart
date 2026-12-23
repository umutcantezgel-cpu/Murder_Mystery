// Zettel unter dem Tisch und Zwischenrufe auf dem Gerät eines Gastes, gegen den echten Raum: schreiben,
// ankommen, auffalten, dazwischenrufen und in der Auflösung alles offen, auch mit großer Schrift ohne Überlauf.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/abend_halter.dart';
import 'package:mordakte/abend/online/gast_seite.dart';
import 'package:mordakte/abend/online/online_halter.dart';
import 'package:mordakte/abend/online/zettel_ansicht.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/runden.dart';
import 'package:provider/provider.dart';

import 'online_hilfe.dart';

void main() {
  Finder key(String k) => find.byKey(ValueKey(k));

  Future<LiveGast> seite(WidgetTester t, SchlosskellerRaum raum, {String id = 'g1', double schrift = 1}) async {
    final g = LiveGast(raum, spielerId: id);
    final online = OnlineHalter()..uebernehmeGast(g);
    await zeigeImThema(
      t,
      (_) => const GastSeite(),
      schrift: schrift,
      huelle: (kind) => MultiProvider(
        providers: [
          ChangeNotifierProvider<MetaStore>.value(value: MetaStore.memory()..name = 'Ben'),
          ChangeNotifierProvider<OnlineHalter>.value(value: online),
          ChangeNotifierProvider<AbendHalter>.value(value: AbendHalter()),
        ],
        child: kind,
      ),
    );
    return g;
  }

  Future<void> tippe(WidgetTester t, String k) async {
    await t.ensureVisible(key(k));
    await t.pump();
    await t.tap(key(k));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
  }

  Future<void> weg(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  }

  SchlosskellerRaum gespraeche({bool zettel = true}) {
    final raum = sitzRaum(zettel: zettel);
    spieleBisSitz(raum, 'gespraeche', detektiv: 'gastgeber', leiter: 'gastgeber');
    return raum;
  }

  testWidgets('Ein Zettel mit Figur und Ort kommt so an, wie er zusammengestellt wurde', (t) async {
    final raum = gespraeche();
    final g = await seite(t, raum);
    await tippe(t, 'zettel-knopf');
    for (final k in ['zettel-an-g3', 'satz-warDort', 'zettel-figur-fatma', 'ort-turmgang', 'zettel-name', 'zettel-zustecken']) {
      await tippe(t, k);
    }
    expect(g.befehle.last.$1, {'typ': 'zettel', 'an': 'g3', 'satz': 'warDort', 'figur': 'fatma', 'ort': 'turmgang', 'unterschrieben': true});
    expect(g.befehle.last.$2, isNull, reason: 'Der Raum nimmt ihn an');
    expect(ZettelLage.gast(LiveGast(raum, spielerId: 'g3')).post.single['von'], 'g1');
    expect(ZettelLage.gast(g).frei, ZettelModul.jeRunde - 1);
    await weg(t);
  });

  testWidgets('Ankommen, auffalten, dazwischenrufen, am Ende alles offen', (t) async {
    final raum = gespraeche();
    final g = await seite(t, raum, schrift: 1.6);
    raum.nachricht('g2', {'typ': 'zettel', 'an': 'g1', 'satz': 'beobachtet'});
    raum.nachricht('g3', mitAbendzeit({'typ': 'ruf', 'art': 'verdacht'}, 1));
    g.geaendert();
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Ein Zettel für dich'), findsOneWidget);
    expect(find.text('Verdächtig!'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('Verdächtig!'), findsNothing, reason: 'Der Zwischenruf verschwindet von selbst');

    await tippe(t, 'zettel-ecke');
    expect(find.text('Du wirst beobachtet.'), findsNothing, reason: 'Wer danebensitzt, liest nicht mit');
    await tippe(t, 'zettel-1');
    expect(find.text('Du wirst beobachtet.'), findsWidgets);
    expect(find.descendant(of: key('zettel-1'), matching: find.text('Cleo')), findsNothing, reason: 'Ohne Unterschrift bleibt der Absender geheim');
    expect(find.descendant(of: key('zettel-1'), matching: find.text('Ohne Unterschrift')), findsOneWidget);
    expect(ZettelLage.gast(g).ungelesen, 0);
    await tippe(t, 'rufen-bravo');
    expect(g.befehle.last.$1, {'typ': 'ruf', 'art': 'bravo'});
    expect(g.befehle.last.$2, isNull);
    await weg(t);

    spieleBisSitz(raum, 'aufloesung', detektiv: 'gastgeber', leiter: 'gastgeber');
    await seite(t, raum, id: 'g3');
    await tippe(t, 'zettel-ecke');
    expect(find.text('Cleo an Ben'), findsOneWidget);
    await weg(t);
  });

  testWidgets('Fremde Zettel verraten nur, dass sie unterwegs sind; ohne Zettel im Raum gibt es keinen Knopf', (t) async {
    final raum = gespraeche();
    final g = await seite(t, raum);
    raum.nachricht('g2', {'typ': 'zettel', 'an': 'g3', 'satz': 'ja'});
    g.geaendert();
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Unter dem Tisch wandert ein Zettel.'), findsOneWidget);
    expect(key('zettel-ecke'), findsNothing);
    await weg(t);
    await seite(t, gespraeche(zettel: false));
    expect(key('zettel-knopf'), findsNothing);
    await weg(t);
  });
}
