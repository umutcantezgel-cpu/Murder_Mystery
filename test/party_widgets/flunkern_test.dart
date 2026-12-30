// „Das glaube ich nicht“: Wer allein ermittelt, zweifelt Aussagen an. Erst die Auflösung zeigt, ob das Gespür stimmte.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/aufloesung.dart';
import 'package:mordakte/party/bildschirme/solo_gespraeche.dart';
import 'package:mordakte/party/flunkerprobe.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show BotGespraech;

import 'hilfe.dart';

PartySitzung _abend(String akte) => neueSitzung(daten: akteDaten(akte), rollen: 7, pfad: akteDaten(akte).kanon.pfade.first, solo: true);

bool _gelogen(BotGespraech g) => g.preisgaben.any((p) => p.quelle.startsWith('luege:'));

/// Hört alle drei Runden an und zweifelt an, was [wen] trifft.
void _durchspielen(PartySitzung s, bool Function(BotGespraech g) wen) {
  for (var runde = 1; runde <= 3; runde++) {
    spieleBis(s, PartyPhase.gespraeche, runde: runde);
    for (final g in s.soloPflicht) {
      s.soloGespraechGelesen(g.id);
      if (s.zweifelhaft(g) && wen(g)) s.zweifeln(g.id, an: true);
    }
  }
  spieleBis(s, PartyPhase.aufloesung);
}

void main() {
  testWidgets('Im Gespräch: anzweifeln, Stempel, zurücknehmen; im Notizbuch bleibt es stehen', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend('siegel');
    spieleBis(s, PartyPhase.gespraeche, runde: 2);
    final erstes = s.soloPflicht.first;
    s.soloGespraechGelesen(erstes.id);
    final zweites = s.soloPflicht[1];
    await t.pumpWidget(rahmen(SoloGespraecheBildschirm(sitzung: s)));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(MStempel), findsNothing);
    await antippen(t, find.byKey(const ValueKey('solo-zweifeln')));
    await t.pump(const Duration(seconds: 1));
    expect(s.zweifelt(zweites.id), isTrue);
    expect(find.byType(MStempel), findsOneWidget);
    await antippen(t, find.byKey(const ValueKey('solo-zweifeln')));
    await t.pump(const Duration(seconds: 1));
    expect(s.zweifelt(zweites.id), isFalse);
    expect(find.byType(MStempel), findsNothing);

    await t.pumpWidget(rahmen(ListenableBuilder(listenable: s, builder: (context, _) => SingleChildScrollView(child: BotSprechblase(sitzung: s, gespraech: erstes)))));
    await antippen(t, find.byKey(ValueKey('zweifel-${erstes.id}')));
    expect(s.zweifelt(erstes.id), isTrue);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });

  test('Der Zweifel liegt mit dem Abend im Speicher', () {
    final d = akteDaten('siegel');
    final s = PartySitzung(d, salz: '1122334455667788')..einrichten(rollen: 7, detektiv: 'w', solo: true, code: FallCode.fuerPfad(d.kanon.pfade.first, d.kanon.pfade).code);
    spieleBis(s, PartyPhase.gespraeche);
    final [a, b, c, ...] = s.soloPflicht;
    s
      ..zweifeln(a.id, an: true)
      ..soloGespraechGelesen(a.id)
      ..zweifeln(b.id, an: true)
      ..zweifeln(b.id, an: false);
    final wieder = PartySitzung.fortsetzen(d, jsonDecode(jsonEncode(s.abendstand)) as Map<String, Object?>);
    expect([for (final g in [a, b, c]) wieder.zweifelt(g.id)], [true, false, false]);
    s.dispose();
    wieder.dispose();
  });

  test('Der Zweifel ändert nichts am Fall, und nach dem Finale ist es dafür zu spät', () {
    final s = _abend('siegel'), ohne = _abend('siegel');
    _durchspielen(s, (g) => true);
    _durchspielen(ohne, (g) => false);
    expect(s.spiel.punkte, ohne.spiel.punkte);
    expect(s.spiel.ende.name, ohne.spiel.ende.name);
    expect(() => s.zweifeln(s.soloNotizen.first.id, an: false), throwsStateError);
    s.dispose();
    ohne.dispose();
  });

  for (final akte in ['gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball']) {
    test('$akte: genug zu durchschauen, und in jeder Akte steht dazu, was wirklich war', () {
      final s = _abend(akte);
      _durchspielen(s, _gelogen);
      final proben = Flunkerprobe.proben(s);
      expect(proben.length, inInclusiveRange(4, 14));
      expect(proben.every((p) => p.gezweifelt && p.wahrheit!.isNotEmpty && p.gesagt.isNotEmpty), isTrue);
      s.dispose();
    });
  }

  testWidgets('In der Auflösung rückt nur mit der Wahrheit heraus, wer durchschaut wurde', (t) async {
    t.view.physicalSize = const Size(1280, 5000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend('siegel');
    // Clara wird durchschaut, Nadia zu Unrecht verdächtigt.
    _durchspielen(s, (g) => g.rolle == 'clara' && _gelogen(g) || g.rolle == 'nadia' && !_gelogen(g));
    await t.pumpWidget(rahmen(ListenableBuilder(listenable: s, builder: (context, _) => AufloesungBildschirm(sitzung: s))));
    await alleAufloesen(t);
    final probe = find.byType(Flunkerprobe);
    expect(probe, findsOneWidget);
    Finder darin(String text) => find.descendant(of: probe, matching: find.textContaining(text));
    final clara = Flunkerprobe.proben(s).where((p) => p.wer == 'clara').toList();
    expect(clara, isNotEmpty);
    for (final p in clara) {
      expect(darin(p.wahrheit!), findsOneWidget);
    }
    final andere = Flunkerprobe.proben(s).where((p) => p.wahrheit != null && !p.gezweifelt).toList();
    expect(andere, isNotEmpty);
    for (final p in andere) {
      expect(darin(p.gesagt), findsOneWidget);
      expect(darin(p.wahrheit!), findsNothing, reason: 'Wer damit durchkam, behält sein Geheimnis');
    }
    expect(darin('Das hat gestimmt'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });
}
