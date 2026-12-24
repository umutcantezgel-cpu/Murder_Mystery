import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/weiter.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  final kapitel = Kapitel({
    'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
    'start': 'a',
    'ziele': [
      {'id': 'z1', 'text': 'Melde dich bei Pell, dem Butler, bevor es dunkel wird.', 'fertig': ['m_eins']},
      {'id': 'z2', 'text': 'Öffne die Kassette.', 'fertig': ['m_zwei'], 'hilfen': ['Sieh dir den Schreibtisch an.', 'Der Schlüssel liegt im Buch.']},
    ],
  });
  ErmittlungsStand stand() => ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});

  Future<void> warte(WidgetTester t, [int mal = 24]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('Aus jedem Umschlag kommt eine Hilfe, danach gibt es keinen mehr', (t) async {
    final s = stand()..merke('m_eins');
    await zeigeImThema(t, (_) => Scaffold(body: ZieleFenster(stand: s, onZu: () {})), groesse: const Size(360, 640));
    await warte(t);
    expect(find.text('Der Schlüssel liegt im Buch.'), findsNothing);
    for (final hilfe in ['Sieh dir den Schreibtisch an.', 'Der Schlüssel liegt im Buch.']) {
      await t.ensureVisible(find.byType(Umschlag));
      await warte(t, 4);
      await t.tap(find.byType(Umschlag));
      await warte(t);
      expect(find.text(hilfe), findsOneWidget);
    }
    expect(find.byType(Umschlag), findsNothing);
    expect(s.hilfenGesamt, 2);
    expect(t.takeException(), isNull);
  });

  testWidgets('Sind alle Hilfen gelesen, zeigt der letzte Umschlag den nächsten Schritt und bleibt bei ihm', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht);
    while (s.anstehend != null) {
      s.geschieht(s.anstehend!);
    }
    final ziel = s.ziele.firstWhere((z) => !s.erreicht(z));
    while (s.mehrHilfe(ziel)) {
      s.hilf(ziel);
    }
    await zeigeImThema(t, (_) => Scaffold(body: ZieleFenster(stand: s, name: (p) => 'Name von $p', onZu: () {})), groesse: const Size(360, 640));
    await warte(t);
    await t.ensureVisible(find.byKey(ValueKey('schritt-${ziel.id}')));
    await warte(t, 4);
    await t.tap(find.byKey(ValueKey('schritt-${ziel.id}')));
    await warte(t);
    expect(s.gefuehrt(ziel), isTrue);
    for (var n = 0; n < 40 && !s.erreicht(ziel); n++) {
      final z = weiter(s)!;
      expect(find.byKey(ValueKey('schritt-${z.id}')), findsOneWidget, reason: 'Der Streifen nennt immer, was jetzt kommt');
      z.tu();
      await warte(t, 2);
    }
    expect(s.erreicht(ziel), isTrue);
    expect(t.takeException(), isNull);
  });

  testWidgets('Ein erledigtes Ziel wird abgerissen, darunter liegt das nächste', (t) async {
    final s = stand(), merk = ZielMerk();
    Widget zettel() => ZielZettel(ziel: s.ziele.where((z) => !s.erreicht(z)).firstOrNull, stand: s, merk: merk, onTap: () {}, sonst: const Text('Bericht'));
    await zeigeImThema(t, (_) => Scaffold(body: Center(child: ListenableBuilder(listenable: s, builder: (_, _) => zettel()))), groesse: const Size(360, 640));
    await warte(t, 4);
    s.merke('m_eins');
    await warte(t, 4);
    expect(find.textContaining('Pell'), findsOneWidget);
    expect(find.text('Öffne die Kassette.'), findsOneWidget);
    await warte(t, 40);
    expect(find.textContaining('Pell'), findsNothing);
    s.merke('m_zwei');
    await warte(t, 44);
    expect(find.text('Bericht'), findsOneWidget);
    expect(find.text('Öffne die Kassette.'), findsNothing);
  });
}
