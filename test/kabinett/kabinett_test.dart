import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/kabinett/kabinett_seite.dart';
import 'package:mordakte/kabinett/runde.dart';
import 'package:mordakte/kabinett/schrank.dart';
import 'package:mordakte/kabinett/stand.dart';
import 'package:mordakte/kabinett/verschicken.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/als_bild.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:provider/provider.dart';

import '../schriften.dart';

void main() {
  final l = lookupL(const Locale('de'));
  final raetsel = (jsonDecode(File('content/ermittlung/raetsel.json').readAsStringSync()) as Map).cast<String, List<Object?>>();
  setUpAll(ladeSchriften);

  test('Der bessere Stempel bleibt, und der Spielstand vergisst nichts', () {
    final m = MetaStore.memory();
    m.kabinett.merkeStempel('geschichte_01.r_lade', 3);
    m.kabinett.merkeStempel('geschichte_01.r_lade', 1);
    m.kabinett.merkeFrisch('lampen', 1, 2);
    m.kabinett.merkeFrisch('lampen', 2, 3);
    m.kabinett.merkeTag('2026-12-24', 2, 3, 40);
    m.kabinett.merkeTag('2026-12-24', 2, 1, 99);
    final s = m.kabinett;
    expect(s.stempel, {'geschichte_01.r_lade': 3});
    expect((s.frisch('lampen'), s.frischOhneHilfe('lampen'), s.offeneStufe('lampen'), s.offeneStufe('sterne')), (2, 1, 3, 1));
    expect(s.tag('2026-12-24'), [0, 0, 3, 0, 0]);
    expect((s.sekunden('2026-12-24'), s.tagFertig('2026-12-24')), (40, false));
    expect([s.rang('lampen', 0), s.rang('lampen', 1), s.rang('lampen', 10), s.rang('lampen', 28)], [0, 1, 2, 3]);
  });

  test('Sterne: drei saubere Stempel einer, eine Runde einer, ganz ohne Hilfe zwei', () {
    final m = MetaStore.memory(), vorher = m.sterneGesamt;
    for (var i = 0; i < 4; i++) {
      m.kabinett.merkeStempel('x_01.r_$i', 3);
    }
    for (var i = 0; i < Kabinettstand.jeTag; i++) {
      m.kabinett.merkeTag('2026-12-23', i, 3, 10);
      m.kabinett.merkeTag('2026-12-24', i, i == 0 ? 1 : 3, 10);
    }
    expect(m.sterneGesamt - vorher, 1 + 2 + 1);
    expect(abzeichenStand(m, kapitel: const [])[Abzeichen.tablett], (da: 2, von: 10));
  });

  test('Die Runde eines Tages ist fest, bringt jede Art gleich oft und wird zur Woche hin schwerer', () {
    final arten = <String, int>{};
    for (var i = 0; i < 60; i++) {
      final tag = DateTime(2026, 12, 1 + i), runde = Tagesrunde.vom(tag);
      expect(runde, Tagesrunde.vom(tag));
      for (final (g, a) in runde.indexed) {
        expect(Tagesrunde.gruppen[g], contains(a.art));
        arten[a.art] = (arten[a.art] ?? 0) + 1;
      }
    }
    for (final g in Tagesrunde.gruppen) {
      for (final a in g) {
        expect(arten[a], closeTo(60 / g.length, 2), reason: a);
      }
    }
    int schwer(DateTime t) => Tagesrunde.vom(t).fold(0, (n, a) => n + a.stufe);
    expect(schwer(DateTime(2026, 12, 21)), lessThan(schwer(DateTime(2026, 12, 27))));
  });

  test('Eine Adresse führt zur selben Aufgabe, Unsinn zu keiner', () {
    const a = (art: 'lampen', stufe: 4, saat: 987654321);
    expect(Aufgabencode.lies(Aufgabencode.schreibe(a), ['lampen']), a);
    for (final u in ['lampen', 'lampen-9-1', 'befragen-1-1', 'lampen-1-?', 'lampen-1--5']) {
      expect(Aufgabencode.lies(u, ['lampen']), isNull, reason: u);
    }
    expect(aufgabenAdresse(a, seite: Uri.parse('https://spiel.example/#/kabinett?fach=x')), 'https://spiel.example/#/kabinett?aufgabe=${Aufgabencode.schreibe(a)}');
  });

  test('Jedes Rätsel der Geschichte hat eine Schublade', () {
    final w = Werkstatt(jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, 'de');
    final faecher = {for (final f in w.faecher) f.art};
    expect(faecher, containsAll(w.frische));
    for (final e in raetsel.entries) {
      for (final r in e.value.cast<List<Object?>>()) {
        expect(faecher, contains(r[1]), reason: '${e.key} ${r[0]}');
      }
    }
  });

  group('Seite', () {
    Future<MetaStore> zeige(WidgetTester t, KabinettSeite seite, {MetaStore? stand}) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      rootBundle.clear();
      final meta = stand ?? MetaStore.memory();
      await t.pumpWidget(ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
      ));
      return meta;
    }

    Future<void> warte(WidgetTester t) async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tippe(WidgetTester t, Finder f) async {
      await t.ensureVisible(f);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(f);
      await warte(t);
    }

    Future<void> loese(WidgetTester t, int guete) async {
      t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onFertig(HandgriffErgebnis(geschafft: true, guete: guete));
      await warte(t);
    }

    testWidgets('Tagesrunde: fünf Aufgaben, fünf Stempel, dann nichts mehr zu tun', (t) async {
      final meta = await zeige(t, const KabinettSeite(zurueck: '/'));
      await warte(t);
      await tippe(t, find.byKey(const ValueKey('kab-runde')));
      for (var i = 0; i < 5; i++) {
        await loese(t, 3);
        if (i < 4) await tippe(t, find.byKey(const ValueKey('kab-weiter')));
      }
      expect(find.text(l.kab_tag_ende), findsOneWidget);
      expect(find.byKey(const ValueKey('kab-weiter')), findsNothing);
      expect(meta.kabinett.tagFertig(Nachtkalender.schreibe(Nachtkalender.heute)), isTrue);
      await tippe(t, find.byKey(const ValueKey('kab-zu')));
      expect(find.text(l.kab_tag_fertig), findsOneWidget);
    });

    testWidgets('Aus der Schublade kommt nur, was man schon kennt, und ein echtes Rätsel aus dem Kapitel', (t) async {
      final meta = MetaStore.memory()..schliesseErmittlung('geschichte_01', sterne: 2, minuten: 30);
      await zeige(t, const KabinettSeite(fach: 'schloss', zurueck: '/'), stand: meta);
      await warte(t);
      final titel = raetsel['geschichte_01']!.cast<List<Object?>>().firstWhere((r) => r[1] == 'schloss')[2]! as String;
      final alle = raetsel.values.expand((e) => e.cast<List<Object?>>()).where((r) => r[1] == 'schloss').length;
      expect(find.text(l.kab_verschlossen(alle - 1)), findsOneWidget);
      await tippe(t, find.text(titel));
      await warte(t);
      await loese(t, 2);
      expect(meta.kabinett.stempel.values, [2]);
      expect(find.text(l.kab_stempel_besser), findsOneWidget);
      // Alle anderen Karten sind noch zu: Es geht nur zurück.
      expect(find.byKey(const ValueKey('kab-weiter')), findsNothing);
      await tippe(t, find.byKey(const ValueKey('kab-zu')));
      expect(find.byKey(const ValueKey('kab-frisch')), findsOneWidget);
    });

    testWidgets('Wer eine Schublade zumacht, steht wieder an derselben Stelle vor dem Schrank', (t) async {
      await zeige(t, const KabinettSeite(zurueck: '/'));
      await warte(t);
      double hoehe() => t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
      final lade = find.byKey(const ValueKey('lade-kochen'));
      await t.ensureVisible(lade);
      await t.pump(const Duration(milliseconds: 400));
      final vorher = hoehe();
      expect(vorher, greaterThan(200));
      await tippe(t, lade);
      expect(lade, findsNothing);
      await tippe(t, find.byType(ZuKnopf));
      expect(lade, findsOneWidget);
      expect(hoehe(), vorher);
    });

    testWidgets('Im Browser füllt sich der Schrank Lade für Lade, und auf dem Rückweg steht er fertig da', (t) async {
      Schonung.an = true;
      addTearDown(() => Schonung.an = false);
      await zeige(t, const KabinettSeite(zurueck: '/'));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump();
      final laden = find.byType(Lade), bilder = find.descendant(of: laden, matching: find.byType(AlsBild));
      expect(laden.evaluate().length, greaterThan(60));
      expect(bilder, findsNothing, reason: 'Zuerst steht die Seite');
      await t.pump(const Duration(milliseconds: 16));
      while (bilder.evaluate().isEmpty) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(bilder.evaluate().length, lessThan(5));
      // Je Bild ungefähr eine Lade, und es werden immer mehr.
      for (var i = 0; i < laden.evaluate().length; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(bilder.evaluate().length, laden.evaluate().length);
      int gemalt() => t.renderObjectList<RenderAlsBild>(bilder).fold(0, (n, b) => n + b.gemalt);
      final vorher = gemalt();
      expect(vorher, laden.evaluate().length);
      await tippe(t, find.byKey(const ValueKey('lade-lampen')));
      expect(find.byKey(const ValueKey('lade-lampen')), findsNothing);
      await tippe(t, find.byType(ZuKnopf));
      expect(gemalt(), vorher);
    });

    testWidgets('Eine gelöste Stufe öffnet die nächste', (t) async {
      final meta = await zeige(t, const KabinettSeite(fach: 'lampen', zurueck: '/'));
      await warte(t);
      expect(find.bySemanticsLabel(l.kab_stufe_zu(2)), findsOneWidget);
      await tippe(t, find.byKey(const ValueKey('kab-frisch')));
      await loese(t, 3);
      await tippe(t, find.byKey(const ValueKey('kab-zu')));
      expect(find.bySemanticsLabel(l.kab_stufe(2)), findsOneWidget);
      expect(meta.kabinett.frisch('lampen'), 1);
    });

    testWidgets('Eine geschickte Aufgabe öffnet sich gleich, eine kaputte sagt es', (t) async {
      await zeige(t, const KabinettSeite(aufgabe: 'sterne-2-7', zurueck: '/'));
      await warte(t);
      expect(find.byType(HandgriffSzene), findsOneWidget);
      await zeige(t, KabinettSeite(key: UniqueKey(), aufgabe: 'nichts', zurueck: '/'));
      await warte(t);
      expect(find.text(l.kab_kaputt), findsOneWidget);
    });
  });
}
