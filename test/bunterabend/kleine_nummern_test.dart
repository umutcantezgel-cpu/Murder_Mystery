// Die Rechnung hinter „Gerecht geteilt“ und „Was fehlt?“ und beide mit echten Fingern und Tasten.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummern/fehlt.dart';
import 'package:mordakte/bunterabend/nummern/teilen.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/hilfe.dart';
import 'kleine_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  test('Jede Torte passt auf den Teller, und beide Stücke ergeben zusammen die ganze', () {
    final formen = <Tortenform>{};
    for (var saat = 0; saat < 400; saat++) {
      final t = Torte(saat), w = math.Random(saat), ganz = Torte.flaeche(t.rand);
      formen.add(t.form);
      expect(t.rand.map((p) => p.x * p.x + p.y * p.y).reduce(math.max), lessThan(0.72));
      expect(ganz, greaterThan(0.45), reason: '${t.form} mit Saat $saat ist zu klein');
      expect(t.kirschen.length, greaterThan(1));
      final s = (winkel: w.nextDouble() * 7 - 3, stelle: w.nextDouble() * 0.8 - 0.4), x = t.packe(s);
      expect(Torte.flaeche(t.stueck(s, erste: true)) + Torte.flaeche(t.stueck(s, erste: false)), closeTo(ganz, 1e-9));
      expect((Torte.gueltig(x), Torte.anteil(x)), (true, t.tausendstel(s)));
      // Aus der Zahl lässt sich der Schnitt wieder malen.
      expect(t.tausendstel(Torte.schnitt(x)), closeTo(Torte.anteil(x), 14));
      // In jeder Richtung gibt es eine Mitte.
      var a = -1.0, b = 1.0;
      for (var i = 0; i < 40; i++) {
        final m = (a + b) / 2;
        t.tausendstel((winkel: s.winkel, stelle: m)) > 500 ? a = m : b = m;
      }
      expect(Torte.daneben(t.packe((winkel: s.winkel, stelle: a))), lessThan(2));
    }
    expect(formen, Tortenform.values.toSet());
  });

  test('Auf dem Requisitentisch liegt nichts doppelt, und jede Sache ist gemalt und benannt', () async {
    final de = await L.delegate.load(const Locale('de')), en = await L.delegate.load(const Locale('en'));
    for (final (i, s) in Requisitentisch.sachen.indexed) {
      expect(fundstuecke[s], isNotNull, reason: s);
      expect(sachenname(de, i), isNot('Knopf'), reason: s);
      expect(sachenname(en, i), isNot('Button'), reason: s);
    }
    expect({for (var i = 0; i < Requisitentisch.sachen.length; i++) sachenname(de, i)}.length, Requisitentisch.sachen.length);
    for (var saat = 0; saat < 200; saat++) {
      for (var stufe = 1; stufe <= 5; stufe++) {
        final t = Requisitentisch(saat, stufe: stufe), alle = [for (final a in t.auftritte) ...a.da];
        expect(alle.toSet().length, alle.length);
        for (final a in t.auftritte) {
          expect((a.vorher.toSet().length, a.nachher.toSet().length, a.wahl.toSet().length), (a.da.length, a.da.length, 4));
          expect(a.wahl.where(a.da.contains).length, 3);
          expect(a.wahl, contains(a.da.first));
        }
      }
    }
  });

  Future<void> zeige(WidgetTester t, Widget kind, [Size groesse = const Size(360, 440)]) async {
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: Scaffold(body: kind)));
    await t.pump();
  }

  testWidgets('Die Torte mit dem Finger teilen: Daneben zählt nicht, danach gilt der erste Schnitt', (t) async {
    final torte = Torte(4), gesagt = <int>[];
    await zeige(t, Tortenschnitt(torte: torte, fertig: false, onAntwort: gesagt.add));
    final r = t.getRect(find.byKey(const ValueKey('teilen-torte')));
    await t.dragFrom(r.topLeft + const Offset(3, 30), const Offset(30, -28));
    await t.pump();
    expect(find.textContaining('vorbei'), findsOneWidget);
    expect(gesagt, isEmpty);
    await teileTorte(t, schief: 20);
    expect(gesagt.length, 1);
    expect(Torte.gueltig(gesagt.single), isTrue);
    expect(Torte.daneben(gesagt.single), lessThan(350));
    await teileTorte(t);
    expect(gesagt.length, 1, reason: 'geschnitten ist geschnitten');
  });

  testWidgets('Die Torte mit den Tasten teilen', (t) async {
    final gesagt = <int>[];
    await zeige(t, Tortenschnitt(torte: Torte(9), fertig: false, onAntwort: gesagt.add));
    for (final k in [LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowLeft]) {
      await t.sendKeyEvent(k);
      await t.pump();
    }
    expect(gesagt, isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(Torte.gueltig(gesagt.single), isTrue);
  });

  testWidgets('Dreimal fehlt etwas, und ein falscher Griff kostet drei Sekunden', (t) async {
    final gesagt = <int>[];
    for (final daneben in [false, true]) {
      await zeige(t, Requisitenspiel(key: ValueKey(daneben), tisch: Requisitentisch(7), fertig: false, onAntwort: gesagt.add));
      await findeWasFehlt(t, daneben: daneben);
    }
    expect(gesagt.length, 2);
    expect(gesagt[0], lessThan(1500));
    expect(gesagt[1] - gesagt[0], closeTo(Requisitentisch.strafe, 700));
  });
}
