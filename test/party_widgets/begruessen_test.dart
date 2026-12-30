// „Sag allen Hallo“: die Vorstellung allein, zu Fuß. Geprüft wird, dass man in jeder Akte zu jedem Gast kommt, dass die
// Reihenfolge egal ist und dass Lesen und Laufen denselben Stand haben.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/bildschirme/einstimmung.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/umhoeren/begruessen.dart';
import 'package:mordakte/party/umhoeren/begruessung.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'erzaehl_hilfe.dart';

const _akten = ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'];

Future<void> _zeige(WidgetTester t, PartySitzung s, {bool vorleser = false}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(1280, 720);
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: buildMordakteTheme(),
      home: MediaQuery(
        data: MediaQueryData(size: const Size(1280, 720), disableAnimations: true, accessibleNavigation: vorleser),
        child: Scaffold(body: EinstimmungBildschirm(sitzung: s)),
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> _weg(WidgetTester t, PartySitzung s) async {
  await t.pumpWidget(const SizedBox());
  s.dispose();
  await t.pump(const Duration(seconds: 1));
}

BegruessKarte _karte(WidgetTester t) => t.widget<GameView>(find.byType(GameView)).session as BegruessKarte;

void main() {
  setUp(() {
    Umhoeren.an = true;
    Umhoeren.lieberLesen = false;
  });
  tearDown(() => Umhoeren.an = Umhoeren.lieberLesen = false);

  for (final akte in _akten) {
    test('$akte: Zu jedem Gast führt ein Weg, niemand liegt herum, und jeder hat etwas zu sagen', () {
      for (final rollen in const [4, 7]) {
        final s = vorDerVorstellung(akte, rollen: rollen);
        expect(BegruessKarte.passt(s), isTrue);
        final karte = BegruessKarte(s, onBegruessen: (_) {});
        expect(karte.leute, hasLength(rollen));
        expect(karte.ruhende, isEmpty);
        final start = Pt(karte.wo.$1.floor(), karte.wo.$2.floor()), orte = {for (final n in karte.figurenAnsicht().npcs) n.id: Offset(n.x, n.y)};
        expect(karte.figurenAnsicht().npcs.every((n) => n.alive), isTrue);
        for (final f in karte.leute) {
          final a = orte[s.daten.npcKennung[f]];
          expect(a, isNotNull, reason: '$akte: $f stellt sich vor, ist aber nicht da');
          final nah = [
            for (var y = a!.dy.floor() - 1; y <= a.dy.floor() + 1; y++)
              for (var x = a.dx.floor() - 1; x <= a.dx.floor() + 1; x++)
                if (karte.raster.walkable(x, y) && (Offset(x + 0.5, y + 0.5) - a).distance <= Tuning.interactRange) Pt(x, y),
          ];
          expect(nah.any((p) => p == start || karte.raster.findPath(start, p) != null), isTrue, reason: '$akte: zu $f führt kein Weg');
          expect(s.daten.steckbriefe?.je[f]?.satz, isNotEmpty);
        }
        karte.dispose();
        s.dispose();
      }
    });
  }

  test('Wer schon begrüßt ist, wird beim Lesen übersprungen', () {
    final s = vorDerVorstellung('siegel');
    s.einstimmungWeiter();
    final leute = BegruessKarte.gaeste(s);
    expect(s.einstimmung!.figur, leute.first);
    s.begruesse(leute[1]);
    s.begruesse(leute[2]);
    expect(s.einstimmung!.figur, leute.first, reason: 'Der Erste wartet noch');
    s.begruesse(leute.first);
    expect(s.einstimmung!.figur, leute[3], reason: 'Zwei und drei kennt man schon');
    s.einstimmungWeiter();
    expect(s.einstimmung!.figur, leute[4]);
    // Nach dem Fortsetzen steht der Lauf an derselben Stelle.
    final f = PartySitzung.fortsetzen(s.daten, s.abendstand);
    expect(f.einstimmungNr, s.einstimmungNr);
    s.dispose();
    f.dispose();
  });

  testWidgets('Erst die Seite, dann läuft man herum, begrüßt in beliebiger Reihenfolge, danach geht es weiter', (t) async {
    final s = vorDerVorstellung('siegel');
    await _zeige(t, s);
    expect(find.byType(Begruessung), findsNothing, reason: 'Die erste Seite erzählt, wie man sich hier vorstellt');
    await t.tap(find.byKey(const ValueKey('einstimmung-weiter')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Begruessung), findsOneWidget);
    final karte = _karte(t);
    expect(karte.wahl, hasLength(7));
    for (final f in karte.leute.reversed.toList()) {
      expect(karte.npcAktion(s.daten.npcKennung[f]!), oberflaeche.begruessen_hallo);
      karte.send(Interact(s.daten.npcKennung[f]!));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(ValueKey('vorstellung-$f')), findsOneWidget);
      expect(find.text(s.figurName(f)), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('begruessen-weiter')));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(Begruessung), findsNothing);
    expect(s.einstimmung!.figur, anyOf(isNull, Besetzung.detektiv), reason: 'Alle Gäste sind begrüßt');
    expect(t.takeException(), isNull);
    await _weg(t, s);
  });

  testWidgets('Danach sagt der Gast seinen Satz, und noch ein Hallo öffnet keine Karte mehr', (t) async {
    final s = vorDerVorstellung('siegel')..einstimmungWeiter();
    await _zeige(t, s);
    final karte = _karte(t), f = karte.leute[2], npc = s.daten.npcKennung[f]!;
    karte.send(Interact(npc));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byKey(const ValueKey('begruessen-weiter')));
    await t.pump(const Duration(milliseconds: 100));
    expect(karte.getuschelVon(npc), s.daten.steckbriefe!.je[f]!.satz);
    karte.szenenSchritt(0.1);
    for (var i = 0; i < 60; i++) {
      karte.szenenSchritt(0.1);
    }
    expect(karte.getuschelVon(npc), isNull);
    karte.send(Interact(npc));
    expect(karte.dran, isNull);
    expect(karte.getuschelVon(npc), isNotNull);
    await _weg(t, s);
  });

  testWidgets('Lieber lesen: dieselben Seiten wie sonst, und zurück ins Haus geht auch', (t) async {
    final s = vorDerVorstellung('siegel')..einstimmungWeiter();
    await _zeige(t, s);
    await t.tap(find.text(oberflaeche.begruessen_nacheinander));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Begruessung), findsNothing);
    expect(find.byKey(ValueKey('vorstellung-${s.einstimmung!.figur}')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('einstimmung-selbst')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Begruessung), findsOneWidget);
    await _weg(t, s);
  });

  testWidgets('Mit Bildschirmleser bleibt es bei den Seiten', (t) async {
    final s = vorDerVorstellung('siegel')..einstimmungWeiter();
    await _zeige(t, s, vorleser: true);
    expect(find.byType(Begruessung), findsNothing);
    expect(find.byKey(const ValueKey('einstimmung-selbst')), findsNothing);
    await _weg(t, s);
  });
}
