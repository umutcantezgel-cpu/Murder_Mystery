import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/ortslager.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/session/game_session.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

/// Am Abend blendet eine Seite in die nächste über, und jede hat ihre eigene Karte.
Widget _seite(GameSession s) => MaterialApp(
  theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
  home: AnimatedSwitcher(
    duration: const Duration(milliseconds: 500),
    child: GameView(key: ObjectKey(s), session: s, steuerung: false),
  ),
);

void main() {
  for (final browser in [false, true]) {
    testWidgets('Die nächste Seite des Abends übernimmt den fertigen Ort${browser ? ' (Browser)' : ''}', (t) async {
      Schonung.an = browser;
      addTearDown(() => Schonung.an = false);
      final daten = klassenDaten('ravensmoor');
      final eins = ProbeSzene(daten), zwei = ProbeSzene(daten), drei = ProbeSzene(daten);
      final spiele = <MordakteGame>[];
      Future<MordakteGame> zeige(GameSession s) async {
        await t.pumpWidget(_seite(s));
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 17));
        }
        return t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
      }

      Ortslager.oeffne();
      spiele.add(await zeige(eins));
      spiele.add(await zeige(zwei));
      // Außerhalb des Browsers wartet die zweite Seite nicht, sie baut selbst.
      expect([for (final g in spiele) g.szenenGebacken], [1, browser ? 0 : 1]);
      expect(spiele.last.szenenImSpeicher, {daten.szenario.id});

      await t.pumpWidget(const SizedBox());
      expect(Ortslager.belegt, isTrue);
      expect((await zeige(drei)).szenenGebacken, 0);
      await t.pumpWidget(const SizedBox());
      Ortslager.schliesse();
      expect(Ortslager.belegt, isFalse, reason: 'nach dem Abend bleibt nichts im Speicher');
      expect(t.takeException(), isNull);
      for (final s in [eins, zwei, drei]) {
        s.dispose();
      }
    });
  }

  for (final browser in [false, true]) {
    testWidgets('Eine Aufgabe über dem Kapitel leiht sich dessen Haus${browser ? ' (Browser)' : ''}', (t) async {
      Schonung.an = browser;
      addTearDown(() => Schonung.an = false);
      final daten = klassenDaten('ravensmoor');
      final kapitel = ProbeSzene(daten), aufgabe = ProbeSzene(daten);
      final oben = MordakteGame(session: aufgabe)..darfLeihen = true;
      Future<void> zeige({required bool mitKapitel, required bool mitAufgabe}) async {
        await t.pumpWidget(
          MaterialApp(
            theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
            home: Stack(
              children: [
                if (mitKapitel) GameView(key: const Key('kapitel'), session: kapitel, verdeckt: mitAufgabe),
                if (mitAufgabe) GameWidget(key: const Key('aufgabe'), game: oben),
              ],
            ),
          ),
        );
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(milliseconds: 17));
        }
      }

      await zeige(mitKapitel: true, mitAufgabe: false);
      final unten = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!, haus = unten.ort;
      await zeige(mitKapitel: true, mitAufgabe: true);
      expect(oben.szenenGebacken, 0);
      expect(oben.ort, same(haus));
      expect(oben.ort, isNotNull);

      // Zurück im Kapitel gehört ihm sein Haus wieder, mit seinen eigenen Türen.
      oben.dispose();
      await zeige(mitKapitel: true, mitAufgabe: false);
      expect(unten.ort, same(haus));
      expect(haus!.fremdeTueren, isFalse);
      expect(unten.szenenGebacken, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      kapitel.dispose();
      aufgabe.dispose();
    });
  }

  testWidgets('Wer sich ein Haus geliehen hat, behält es, auch wenn die Seite darunter schon fort ist', (t) async {
    final s = klassenDaten('ravensmoor').szenario, ort = Ortslager.nimm(s, 2, () => StaticScene.build(s));
    expect(Ortslager.leihe(s, 1), isNull, reason: 'die Schärfe passt nicht');
    expect(Ortslager.leihe(s, 2), same(ort));
    Ortslager.gib(ort);
    expect(Ortslager.leihe(s, 2), isNull, reason: 'die Seite darunter ist fort');
    expect(ort.drawables.first.picture!.debugDisposed, isFalse);
    Ortslager.bringe(ort);
    expect(ort.drawables.first.picture!.debugDisposed, isTrue);
  });

  testWidgets('Im Browser gelten auch die fertigen Stücke des Bildes auf der nächsten Seite weiter', (t) async {
    Schonung.an = true;
    addTearDown(() => Schonung.an = false);
    final daten = klassenDaten('ravensmoor');
    final eins = ProbeSzene(daten), zwei = ProbeSzene(daten);

    /// Zeigt [s], bis der Ort steht, und meldet jedes Bild als fertig, wie es sonst der Browser tut.
    Future<(MordakteGame, int)> zeige(GameSession s) async {
      await t.pumpWidget(_seite(s));
      final spiel = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
      for (var i = 1; i < 900; i++) {
        await t.pump(const Duration(milliseconds: 17));
        final jetzt = SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
        t.binding.platformDispatcher.onReportTimings?.call([
          FrameTiming(vsyncStart: jetzt, buildStart: jetzt, buildFinish: jetzt + 1000, rasterStart: jetzt + 1000, rasterFinish: jetzt + 5000, rasterFinishWallTime: jetzt + 5000),
        ]);
        if (spiel.bereit.value) return (spiel, i);
      }
      fail('Der Ort wird nicht fertig');
    }

    Ortslager.oeffne();
    final (a, lang) = await zeige(eins);
    final gemalt = a.standbilderGemalt;
    expect(gemalt, greaterThan(8));
    await t.pumpWidget(const SizedBox());
    final (b, kurz) = await zeige(zwei);
    expect(b.standbilderGemalt, gemalt, reason: 'nichts wird zweimal gemalt');
    expect(kurz, lessThan(lang), reason: 'erst $lang Bilder lang, dann $kurz');
    await t.pumpWidget(const SizedBox());
    Ortslager.schliesse();
    expect(t.takeException(), isNull);
    eins.dispose();
    zwei.dispose();
  });

  testWidgets('Der Browser hebt den letzten Ort auch ohne Abend auf, bis ein anderer kommt', (t) async {
    Schonung.an = true;
    addTearDown(() => Schonung.an = false);
    final hier = [for (var i = 0; i < 2; i++) ProbeSzene(klassenDaten('ravensmoor'))], dort = ProbeSzene(klassenDaten('nachtexpress'));
    Future<int> gebaut(GameSession s) async {
      await t.pumpWidget(_seite(s));
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 17));
      }
      final n = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!.szenenGebacken;
      await t.pumpWidget(const SizedBox());
      return n;
    }

    expect(await gebaut(hier[0]), 1);
    expect(Ortslager.belegt, isTrue);
    expect(await gebaut(hier[1]), 0, reason: 'zurück am selben Ort');
    expect(await gebaut(dort), 1);
    expect(await gebaut(hier[1]), 1, reason: 'nur der letzte Ort bleibt');
    Ortslager.oeffne();
    Ortslager.schliesse();
    expect(Ortslager.belegt, isFalse);
    expect(t.takeException(), isNull);
    dort.dispose();
    for (final s in hier) {
      s.dispose();
    }
  });

  testWidgets('Ohne Abend wirft jede Seite ihren Ort weg', (t) async {
    final s = ProbeSzene(klassenDaten('ravensmoor'));
    await t.pumpWidget(_seite(s));
    await t.pump(const Duration(milliseconds: 17));
    await t.pumpWidget(const SizedBox());
    expect(Ortslager.belegt, isFalse);
    s.dispose();
  });
}
