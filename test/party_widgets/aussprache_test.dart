// Die Aussprache nach der Anklage: Alle stehen noch zusammen, wer dran ist, tritt vor und redet, danach geht er zurück.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/aufloesung.dart';
import 'package:mordakte/party/gespraechsbuehne.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/umhoeren/anklagen.dart';
import 'package:mordakte/party/umhoeren/aussprache.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'erzaehl_hilfe.dart';
import 'hilfe.dart';

const _akten = ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'];

/// Diese beiden Opfer hat es nur umgehauen: Sie stehen am Ende wieder dabei.
const _wiederDa = {'schlosskeller', 'gewoelbe'};

PartySitzung _abend(String akte, PartyPhase bis, {int rollen = 7, bool solo = true}) {
  final d = akteMitVorstellung(akte), s = neueSitzung(daten: d, rollen: rollen, pfad: d.kanon.pfade.first, solo: solo);
  spieleBis(s, PartyPhase.anklage);
  if (bis == PartyPhase.anklage) return s;
  s.anklagen(s.kernverdaechtige[1]);
  spieleBis(s, bis);
  return s;
}

void main() {
  setUp(() => Umhoeren.an = true);
  tearDown(() => Umhoeren.an = false);

  for (final akte in _akten) {
    test('$akte: Alle sind da, und jeder kann vortreten, ohne im Möbel zu stehen', () {
      final s = _abend(akte, PartyPhase.aufloesung);
      final karte = AussprachKarte(s), a = karte.aufstellung;
      final opfer = (s.daten.kanon.figurenJson['opfer'] as Map)['id'] as String;
      expect(karte.plaetze.containsKey(opfer), _wiederDa.contains(akte), reason: 'Tote stehen nicht dabei');
      expect(karte.plaetze.keys, containsAll(s.kernverdaechtige));
      final (dx, dy) = karte.wo;
      expect(karte.raster.canStand(dx, dy, 0.25), isTrue);
      for (final p in karte.plaetze.values) {
        expect((p - Offset(dx, dy)).distance, greaterThan(0.9), reason: 'Der Detektiv steht niemandem auf den Füßen');
      }
      for (final p in karte.plaetze.keys) {
        final z = karte.ziel(p);
        expect(karte.raster.canStand(z.dx, z.dy, 0.2), isTrue, reason: p);
        expect((z - Offset(dx, dy)).distance, greaterThan(0.6), reason: p);
      }
      // Einer nach dem anderen: vor, reden, zurück.
      NpcView figur(String p) => karte.figurenAnsicht().npcs.firstWhere((n) => n.id == s.daten.npcKennung[p]);
      void laeuft() {
        for (var i = 0; i < 30; i++) {
          karte.szenenSchritt(0.1);
        }
      }

      final [erste, zweite, ...] = s.kernverdaechtige;
      karte.dran = erste;
      expect(karte.sprichtMit(erste), isFalse, reason: 'Erst gehen, dann reden');
      laeuft();
      expect(karte.sprichtMit(erste), isTrue);
      expect((Offset(figur(erste).x, figur(erste).y) - karte.ziel(erste)).distance, lessThan(0.01));
      karte.dran = zweite;
      laeuft();
      expect((Offset(figur(erste).x, figur(erste).y) - a.vorn.first).distance, lessThan(0.01), reason: 'wieder am Platz');
      expect(karte.sprichtMit(zweite), isTrue);
      expect(karte.figurenAnsicht().gehend, isEmpty);
      karte.dispose();
      s.dispose();
    });

    test('$akte: Bei der Anklage steht kein Toter im Raum', () {
      final s = _abend(akte, PartyPhase.anklage), karte = AnklageKarte(s, onZeigen: (_) {});
      final opfer = s.daten.npcKennung[(s.daten.kanon.figurenJson['opfer'] as Map)['id']];
      expect(karte.figurenAnsicht().npcs.any((n) => n.id == opfer), _wiederDa.contains(akte));
      karte.dispose();
      s.dispose();
    });
  }

  for (final solo in [true, false]) {
    testWidgets('Auf der Seite tritt vor, von wem erzählt wird (${solo ? 'allein' : 'am Tisch'})', (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1280, 720);
      addTearDown(t.view.reset);
      final s = _abend('siegel', PartyPhase.aufloesung, solo: solo);
      await t.pumpWidget(MaterialApp(
        theme: buildMordakteTheme(),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1280, 720), disableAnimations: true),
          child: Scaffold(body: ListenableBuilder(listenable: s, builder: (_, _) => AufloesungBildschirm(sitzung: s))),
        ),
      ));
      await t.pump(const Duration(milliseconds: 100));
      String? dran() => t.widget<AussprachBild>(find.byType(AussprachBild)).dran;
      expect(dran(), isNull, reason: 'Zuerst geht es um alle');
      expect(find.byType(Personenreihe), findsNothing, reason: 'Sie stehen ja schon da');
      final gesehen = <String>{};
      for (var i = 0; i < 30 && find.byKey(const ValueKey('erzaehler-weiter')).evaluate().isNotEmpty; i++) {
        await t.tap(find.byKey(const ValueKey('erzaehler-weiter')));
        await t.pump(const Duration(milliseconds: 400));
        if (dran() case final p?) gesehen.add(p);
      }
      expect(gesehen, containsAll(s.kernverdaechtige));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      s.dispose();
      await t.pump(const Duration(seconds: 1));
    });
  }
}
