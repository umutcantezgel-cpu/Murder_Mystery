import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/peilwagen/funk.dart';
import 'package:mordakte/peilwagen/jagd.dart';
import 'package:mordakte/peilwagen/jagd_haus.dart';
import 'package:mordakte/peilwagen/jagd_runde.dart';
import 'package:mordakte/peilwagen/jagd_seite.dart';
import 'package:mordakte/peilwagen/karte.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../schriften.dart';

String _hole(String n) => File('content/peilwagen/$n.txt').readAsStringSync();
final buch = Peilbuch.lies(_hole('stadt'), _hole('besetzung'), [for (var i = 1; i <= Peilbuch.zahl; i++) _hole(Peilbuch.datei(i))], _hole('kurz'), _hole('immer'), _hole('jagd'));

/// Spielt eine Jagd über die echten Knöpfe. [gut]: fährt dorthin, wo der Fuchs ist, statt davon.
class Jaeger {
  Jaeger(this.t, {this.gut = true});
  final WidgetTester t;
  final bool gut;

  Finder knopf(String k) => find.byKey(ValueKey(k));
  bool da(String k) => knopf(k).evaluate().isNotEmpty;
  Future<void> druecke(String k) async {
    await t.ensureVisible(knopf(k).first);
    await t.tap(knopf(k).first);
    await t.pump(const Duration(milliseconds: 60));
  }

  JagdSeite get _seite => t.widget<JagdSeite>(find.byType(JagdSeite));

  Future<void> peile() async {
    final tisch = _seite.tisch, j = tisch.jagd;
    for (var i = 0; i < 9; i++) {
      final f = t.widget<Karte>(find.byType(Karte)).fahrt, offen = tisch.meine.where((n) => !j.fertig[n] && j.hoert(n) && j.striche[n] == null).firstOrNull;
      if (offen == null) break;
      f.stelle(j.stille(offen)!.$1);
      await t.pump();
      await druecke('jagd-strich');
    }
  }

  Future<void> fahre() async {
    final tisch = _seite.tisch, j = tisch.jagd;
    for (var i = 0; i < 9 && !tisch.unterwegs && tisch.meine.any((n) => !j.fertig[n]); i++) {
      final karte = t.widget<Karte>(find.byType(Karte)), hin = karte.ecken!.toList()..sort((a, b) => (j.schritte(a, j.fuchs) - j.schritte(b, j.fuchs)) * (gut ? 1 : -1));
      karte.onZiel!(EckenZiel(j.stadt.ecken[hin.first]!));
      await t.pump();
      await druecke('jagd-fahren');
    }
  }

  Future<void> sende() async {
    final j = _seite.tisch.jagd;
    if ((j.vorrat[Kniff.vollgas] ?? 0) > 0 && j.runde > 1) await druecke('kniff-vollgas');
    final karte = t.widget<Karte>(find.byType(Karte)), hin = karte.ecken!.toList()..sort((a, b) => (Fuchskopf.gefahr(j, a) - Fuchskopf.gefahr(j, b)).sign.toInt() * (gut ? 1 : -1));
    karte.onZiel!(EckenZiel(j.stadt.ecken[hin.first]!));
    await t.pump();
    await druecke('jagd-senden');
  }

  /// Spielt, bis der Film läuft oder die Runde [bis] anfängt.
  Future<void> jage({int bis = 99}) async {
    for (var i = 0; i < 160 && !da('jagd-ergebnis'); i++) {
      if (find.byType(JagdSeite).evaluate().isNotEmpty && _seite.tisch.jagd.runde >= bis && !_seite.tisch.unterwegs) return;
      if (da('peil-skip')) {
        await druecke('peil-skip');
      } else if (da('peil-weiter')) {
        await druecke('peil-weiter');
      } else if (find.byType(JagdSeite).evaluate().isNotEmpty && !_seite.tisch.unterwegs && !_seite.tisch.jagd.vorbei) {
        final tisch = _seite.tisch;
        if (tisch.binFuchs && !tisch.jagd.fuchsFertig) await sende();
        if (tisch.meine.isNotEmpty) {
          await peile();
          await fahre();
        }
      }
      await t.pump(const Duration(milliseconds: 450));
    }
    expect(knopf('jagd-ergebnis'), findsOneWidget, reason: 'Die Jagd hört nicht auf.');
  }
}

Widget app(MetaStore meta, Widget seite, {String sprache = 'de'}) => ChangeNotifierProvider.value(
  value: meta,
  child: MaterialApp(theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite),
);

/// Was vorher geladen war, kommt in der echten Zeit an.
Future<void> _geladen(WidgetTester t) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() async {
    await ladeSchriften();
    await Peilbuch.laden();
    await Funkzeiten.laden();
    Aufnahmen.instanz.da = (_) => false;
  });
  tearDownAll(() => Aufnahmen.instanz.da = null);

  test('Zehn Jagden, jede mit zwölf Stücken Nachricht und allen Szenen', () {
    expect(buch.jagden, hasLength(10));
    for (final j in buch.jagden) {
      expect(Jagdfall.stuecke(j.nachricht, 12), hasLength(12), reason: j.wer);
      final zehn = Jagdfall.stuecke(j.nachricht, 10);
      expect(zehn, hasLength(10), reason: j.wer);
      for (final sprache in ['de', 'en']) {
        String wort(dynamic s) => sprache == 'de' ? s.de as String : s.en as String;
        expect([for (final x in zehn) wort(x)].join(' '), [for (final x in Jagdfall.stuecke(j.nachricht, 12)) wort(x)].join(' '), reason: '${j.wer} $sprache');
      }
      for (final szene in ['vor', 'ruf', 'erwischt', 'entwischt']) {
        expect(j.szene(szene), isNotEmpty, reason: '${j.wer}: $szene');
        for (final r in j.szene(szene)) {
          expect(buch.stimmen, contains(r.wer));
        }
      }
    }
    for (final n in ['kreuz', 'leer', 'doppel', 'dach', 'nah', 'fast', 'tipp']) {
      expect(buch.jagdrufe[n], isNotEmpty, reason: n);
    }
  });

  test('Der Stand geht über die Leitung und kommt gleich wieder an', () {
    final z = math.Random(4), kopf = const Fuchskopf(mut: 0.5, schlau: 0.8);
    for (final wagen in [2, 3, 4]) {
      final j = Jagd.neu(buch.stadt, wagen, z, teile: Jagdfall.teile(wagen)), ahnung = Ahnung(j);
      while (!j.vorbei) {
        for (var i = 0; i < wagen; i++) {
          j.strich(i, j.stille(i)?.$1);
        }
        final (nach, k) = kopf.zieh(j, z);
        expect(j.planeFuchs(nach, k), isTrue);
        ahnung.hoere();
        ahnung.plane([for (var i = 0; i < wagen; i++) i], z: z).forEach(j.plane);
        final text = jsonEncode(j.alsJson()), neu = Jagd.aus(buch.stadt, (jsonDecode(text) as Map).cast());
        expect(jsonEncode(neu.alsJson()), text);
        expect(text.length, lessThan(6000), reason: 'Der Stand muss in eine Nachricht passen.');
        j.fahre();
        ahnung.weiter();
      }
    }
  });

  const groessen = [Size(390, 844), Size(1280, 720), Size(844, 390), Size(360, 640), Size(1920, 1080)];
  void stelleEin(WidgetTester t, Size g) {
    t.view
      ..physicalSize = g
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  testWidgets('Von der Übersicht durch die ersten fünf Jagden, jede in einer anderen Größe', (t) async {
    final meta = MetaStore.memory();
    await t.pumpWidget(app(meta, JagdHaus(zurueck: '/', zufall: math.Random(3))));
    await _geladen(t);
    final jaeger = Jaeger(t);
    expect(jaeger.knopf('fuchs-2'), findsOneWidget);
    await jaeger.druecke('jagd-beginnen');
    for (var nr = 1; nr <= 5; nr++) {
      stelleEin(t, groessen[nr % 5]);
      await t.pump(const Duration(milliseconds: 100));
      await jaeger.jage();
      await jaeger.druecke('jagd-ergebnis');
      for (var i = 0; i < 30 && !jaeger.da('jagd-nochmal'); i++) {
        await jaeger.druecke(jaeger.da('peil-skip') ? 'peil-skip' : 'peil-weiter');
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(meta.peilungen['jagd.${Peilbuch.datei(nr)}'], isNotNull);
      await jaeger.druecke('jagd-naechste');
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  });

  testWidgets('Wer mittendrin geht, jagt an derselben Stelle weiter', (t) async {
    stelleEin(t, const Size(1280, 720));
    final meta = MetaStore.memory();
    for (final (los, bis) in [('jagd-beginnen', 3), ('fliehen-0', 2)]) {
      await t.pumpWidget(app(meta, JagdHaus(key: UniqueKey(), zurueck: '/', zufall: math.Random(3))));
      await _geladen(t);
      final jaeger = Jaeger(t, gut: false);
      expect(jaeger.da('jagd-weiter'), isFalse);
      await jaeger.druecke(los);
      await jaeger.jage(bis: bis);
      final alt = t.widget<JagdSeite>(find.byType(JagdSeite)).tisch.jagd, wo = (alt.runde, alt.fuchs, '${alt.wagen}', alt.gesendet, alt.spur.length);
      // Die App geht einfach zu.
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
      await t.pumpWidget(app(meta, JagdHaus(key: UniqueKey(), zurueck: '/', zufall: math.Random(8))));
      await _geladen(t);
      await jaeger.druecke('jagd-weiter');
      await t.pump(const Duration(milliseconds: 100));
      final neu = t.widget<JagdSeite>(find.byType(JagdSeite)).tisch.jagd;
      expect((neu.runde, neu.fuchs, '${neu.wagen}', neu.gesendet, neu.spur.length), wo);
      await jaeger.jage();
      await jaeger.druecke('jagd-ergebnis');
      expect(meta.offeneJagd, isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
    }
  });

  for (final (i, g) in groessen.indexed) {
    testWidgets('Selbst der Fuchs, Stufe ${i % 3 + 1}, ${g.width.toInt()} breit', (t) async {
      stelleEin(t, g);
      final meta = MetaStore.memory();
      await t.pumpWidget(app(meta, JagdHaus(zurueck: '/', zufall: math.Random(i)), sprache: i.isEven ? 'de' : 'en'));
      await _geladen(t);
      final fuchs = Jaeger(t, gut: i != 3);
      await fuchs.druecke('fliehen-${i % 3}');
      await fuchs.jage();
      final entwischt = t.widget<JagdSeite>(find.byType(JagdSeite)).tisch.jagd.ausgang == Ausgang.entwischt;
      await fuchs.druecke('jagd-ergebnis');
      await t.pump(const Duration(milliseconds: 300));
      expect(fuchs.knopf('jagd-nochmal'), findsOneWidget);
      expect(meta.fluchten, entwischt ? 1 : 0);
      expect(meta.peilungen, isEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
    });
  }

  testWidgets('Zu zweit an zwei Geräten: einer sendet, einer sitzt im Wagen', (t) async {
    SharedPreferences.setMockInitialValues({});
    stelleEin(t, groessen.first);
    final b = (await t.runAsync(Bankrunde.starten))!, mira = b.gaeste.single.runde;
    Future<void> bis(bool Function() da, String was) async {
      for (var i = 0; i < 80 && !da(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(da(), isTrue, reason: was);
    }

    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.fuchsjagd));
    await bis(() => mira.kapitel?.id == RundenKapitel.fuchsjagd, 'Mira erfährt, was gespielt wird');
    final post = <Map<String, Object?>>[];
    mira.beiFunk = (von, m) => post.add(m);

    // Das Gerät, das führt: Ben ist der Fuchs, Mira sitzt in einem Wagen, im anderen der Computer.
    await t.pumpWidget(app(MetaStore.memory(), JagdrundeSeite(onZu: () {}, zufall: math.Random(5))));
    await bis(() => post.any((m) => m['plan'] != null), 'Der Plan kommt an');
    expect(find.text('Mira'), findsOneWidget);
    final jaeger = Jaeger(t);
    await jaeger.druecke('jagd-zaehlen');
    await bis(() => post.any((m) => m['jagd'] != null), 'Der Stand kommt an');
    final seite = t.widget<JagdSeite>(find.byType(JagdSeite)), tisch = seite.tisch;
    expect(tisch.binFuchs, isTrue);
    final wagen = tisch.fahrer.indexWhere((f) => f.id == mira.ich);
    expect(wagen, greaterThanOrEqualTo(0));
    await jaeger.sende();
    expect(tisch.fehlen, ['Mira']);
    mira.funke({'tu': ['strich', 33.0]});
    await bis(() => tisch.jagd.striche[wagen] == 33.0, 'Miras Strich kommt an');
    mira.funke({'tu': ['ziel', tisch.jagd.wagen[wagen], 1]});
    await bis(() => tisch.jagd.runde == 2, 'Alle fahren los');
    await t.pumpWidget(const SizedBox());
    await bis(() => post.any((m) => m['zu'] != null), 'Das Ende kommt an');

    // Miras Gerät: Sie bekommt den Stand, peilt und fährt.
    Ermittlungsrunde.laufend.value = mira;
    final tat = <List<Object?>>[];
    final leitung = Jagd.neu(buch.stadt, 2, math.Random(2), teile: 12);
    void schicke() => b.ben.funke({'jagd': leitung.alsJson(), 'wer': [[b.ben.ich, 'Ben'], [mira.ich, 'Mira'], [null, 'Wagen 2']], 'faehrt': 0, 'nr': 1, 'welcher': 2});
    b.ben.beiFunk = (von, m) {
      if (m['da'] != null) {
        b.ben.funke({'plan': 1, 'fuchs': b.ben.ich, 'punkte': {b.ben.ich: 7}, 'los': 1, 'nr': 1, 'welcher': 2});
        schicke();
      }
      if (m['tu'] case final List<Object?> x) tat.add(x);
    };
    final meta = MetaStore.memory();
    await t.pumpWidget(app(meta, JagdrundeSeite(key: const ValueKey('mira'), onZu: () {})));
    await bis(() => find.byType(JagdSeite).evaluate().isNotEmpty, 'Die Jagd erscheint');
    await jaeger.peile();
    await jaeger.fahre();
    await bis(() => tat.any((x) => x.first == 'ziel' && x.last == 1), 'Miras Zug kommt an');
    expect(tat.any((x) => x.first == 'strich'), isTrue);

    // Mira erwischt den Fuchs: Das steht danach im Buch der Stammrunde, und der Pokal geht an sie.
    for (final ecke in [leitung.fuchs, leitung.wagen.first]) {
      leitung.spur.add(Spurpunkt(ecke, null, [...leitung.wagen], [12, null]));
    }
    leitung
      ..werHats = 0
      ..ausgang = Ausgang.erwischt;
    schicke();
    await bis(() => find.byKey(const ValueKey('jagd-ergebnis')).evaluate().isNotEmpty, 'Der Film der Jagd läuft');
    await jaeger.druecke('jagd-ergebnis');
    await bis(() => meta.stammrunde.runden.isNotEmpty, 'Die Jagd steht im Buch');
    final r = meta.stammrunde.runden.single;
    expect((r.spiel, meta.stammrunde.nameVon(r.sieger.single), r.geschafft), ('fuchsjagd', 'Mira', null));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(Pokalzeile), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    Ermittlungsrunde.laufend.value = null;
    await t.runAsync(b.schliessen);
    await t.pump(const Duration(seconds: 12));
  });
}
