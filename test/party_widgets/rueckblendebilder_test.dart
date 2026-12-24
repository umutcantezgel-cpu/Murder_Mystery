// Die Rückblende im Finale als Bilder: Jede Akte ohne Simulation hat sie zu jedem Täter, Orte und
// Personen gibt es, und der Täter ist darauf zu sehen.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/dia_session.dart';
import 'package:mordakte/party/rueckblendebilder.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

String _eng(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('jede Akte ohne Simulation zeigt zu jedem Täter eine Rückblende', () async {
    final befunde = <String>[];
    for (final a in await AktenKatalog.laden()) {
      final d = await PartyDaten.laden(rootBundle, fall: a.id);
      if (d.kanon.hatSimulation) continue;
      final opfer = (d.kanon.figurenJson['opfer'] as Map)['id'];
      for (final pfad in d.kanon.pfade) {
        final wo = '${d.fall}, $pfad', show = rueckblendebilder(d, pfad);
        if (show == null) {
          befunde.add('$wo: keine Bilder');
          continue;
        }
        if (show.dias.length < diaMin || show.dias.length > diaMax) befunde.add('$wo: ${show.dias.length} Bilder');
        if (!show.dias.any((b) => b.liegt.contains(opfer))) befunde.add('$wo: kein Bild nach der Tat');
        if (!show.dias.last.figuren.contains(pfad)) befunde.add('$wo: das letzte Bild zeigt nicht $pfad');
        for (final b in show.dias) {
          if (!d.kanon.graph.orte.containsKey(b.kamera.ort)) befunde.add('$wo: unbekannter Ort ${b.kamera.ort}');
          for (final f in b.figuren) {
            if (!d.npcKennung.containsKey(f)) befunde.add('$wo: unbekannte Figur $f');
          }
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });

  test('zu jedem Bild gehört ein Absatz, auf Deutsch und auf Englisch', () async {
    addTearDown(() => sprache.value = 'de');
    final befunde = <String>[];
    for (final kennung in ['de', 'en']) {
      sprache.value = kennung;
      for (final a in await AktenKatalog.laden()) {
        final d = await PartyDaten.laden(rootBundle, fall: a.id);
        if (d.kanon.hatSimulation) continue;
        for (final pfad in d.kanon.pfade) {
          final wo = '${d.fall}, $pfad, $kennung', text = neueSitzung(daten: d, pfad: pfad).text('rueckblende.$pfad');
          final teile = rueckblendeAbsaetze(d, pfad, text), bilder = rueckblendebilder(d, pfad)!.dias.length;
          if (teile == null || teile.length != bilder) {
            befunde.add('$wo: ${teile?.length} Absätze zu $bilder Bildern');
            continue;
          }
          if (teile.any((s) => s.isEmpty)) befunde.add('$wo: ein Absatz ist leer');
          if (_eng(teile.join(' ')) != _eng(text)) befunde.add('$wo: der Text ist nicht vollständig');
        }
      }
    }
    expect(befunde, isEmpty, reason: befunde.join('\n'));
  });

  test('ein Bild steht so lange, wie sein Absatz braucht', () {
    expect(RueckblendeBilder.lesezeit('Kurz.').inMilliseconds, 4500);
    expect(RueckblendeBilder.lesezeit('a' * 200).inMilliseconds, closeTo(12200, 100));
    expect(RueckblendeBilder.lesezeit('a' * 2000).inSeconds, 26);
  });

  testWidgets('die Bilder laufen von selbst bis zum letzten; mit „Bewegung reduzieren“ nur auf Knopfdruck', (t) async {
    late final PartyDaten d;
    await t.runAsync(() async => d = await PartyDaten.laden(rootBundle, fall: 'ravensmoor'));
    final show = rueckblendebilder(d, 'butler')!;
    int bild() => (t.widget<GameView>(find.byType(GameView)).session as DiaSession).nr;
    Future<void> zeige({required bool ruhig}) => t.pumpWidget(rahmen(MediaQuery(
          data: MediaQueryData(disableAnimations: ruhig, size: const Size(390, 844)),
          child: SizedBox(height: 320, child: RueckblendeBilder(key: ValueKey(ruhig), daten: d, show: show)),
        )));
    Future<void> warte(Duration dauer) async {
      for (var ms = 0; ms < dauer.inMilliseconds; ms += 200) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    await zeige(ruhig: false);
    expect(bild(), 0);
    await warte(RueckblendeBilder.dauer + const Duration(seconds: 1));
    expect(bild(), 1);
    await warte(RueckblendeBilder.dauer * show.dias.length);
    expect(bild(), show.dias.length - 1);
    await t.tap(find.byKey(const ValueKey('rueckblende-naechstes')));
    await warte(const Duration(seconds: 1));
    expect(bild(), 0);

    await zeige(ruhig: true);
    await warte(RueckblendeBilder.dauer * 2);
    expect(bild(), 0);
    await t.tap(find.byKey(const ValueKey('rueckblende-naechstes')));
    await warte(const Duration(seconds: 1));
    expect(bild(), 1);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('im Browser zählt die Zeit eines Bildes erst, wenn der Ort zu sehen ist', (t) async {
    Schonung.an = true;
    addTearDown(() => Schonung.an = false);
    late final PartyDaten d;
    await t.runAsync(() async => d = await PartyDaten.laden(rootBundle, fall: 'ravensmoor'));
    final show = rueckblendebilder(d, 'butler')!;
    await t.pumpWidget(rahmen(MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: SizedBox(height: 320, child: RueckblendeBilder(daten: d, show: show)),
    )));
    final szene = t.widget<GameView>(find.byType(GameView));
    final session = szene.session as DiaSession;
    Future<void> warte(Duration dauer) async {
      for (var ms = 0; ms < dauer.inMilliseconds; ms += 200) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    szene.onBereit!(false);
    await warte(RueckblendeBilder.dauer * 2);
    expect(session.nr, 0);
    expect(session.wartet, isTrue);
    szene.onBereit!(true);
    await warte(RueckblendeBilder.dauer - const Duration(seconds: 1));
    expect(session.nr, 0);
    await warte(const Duration(seconds: 2));
    expect(session.nr, 1);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
