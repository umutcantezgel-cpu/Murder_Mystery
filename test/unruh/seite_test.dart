import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/unruh/am_schrank/teile.dart' show Werkbild;
import 'package:mordakte/unruh/briefe.dart';
import 'package:mordakte/unruh/handbuchblatt.dart';
import 'package:mordakte/unruh/handbuchseite.dart';
import 'package:mordakte/unruh/haus.dart';
import 'package:mordakte/unruh/hausabend.dart';
import 'package:mordakte/unruh/hausspiel.dart';
import 'package:mordakte/unruh/mannschaft.dart';
import 'package:mordakte/unruh/runde.dart';
import 'package:mordakte/unruh/schranktisch.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte/unruh/unruh_seite.dart';
import 'package:mordakte/unruh/werk.dart';
import 'package:mordakte/unruh/werke/glocke.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../tool/ermittlung/tasten.dart';
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  late WidgetTester t;
  late MetaStore meta;
  final vorrat = vorratVonPlatte('de');

  void bereite(WidgetTester w, [Size groesse = const Size(360, 640)]) {
    t = w;
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    meta = MetaStore.memory()..name = 'Ben';
  }

  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  // Die Grenze ist weit: Auf einem ausgelasteten Rechner brauchen drei echte Verbindungen auch einmal länger.
  Future<void> bis(bool Function() da, String was, {int mal = 1500}) async {
    for (var i = 0; i < mal && !da(); i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(da(), isTrue, reason: was);
    expect(t.takeException(), isNull, reason: was);
  }

  Future<void> tippe(String key) async {
    await bis(() => zeigt(key), 'Knopf $key');
    var wo = find.byKey(ValueKey(key));
    if (wo.evaluate().length > 1) {
      await t.pump(const Duration(milliseconds: 400));
      wo = wo.hitTestable();
    }
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await t.pump(const Duration(milliseconds: 350));
    await t.tap(wo);
    await t.pump(const Duration(milliseconds: 350));
    expect(t.takeException(), isNull, reason: key);
  }

  Future<GoRouter> zeige(String los) async {
    final weg = GoRouter(initialLocation: los, routes: [
      GoRoute(path: Routes.start, builder: (_, _) => const Scaffold(key: ValueKey('start'))),
      GoRoute(path: Routes.unruh, builder: (_, _) => UnruhSeite(zurueck: Routes.start, vorrat: vorrat, saat: 11)),
      GoRoute(
        path: Routes.unruhBuch,
        builder: (_, s) => HandbuchSeite(auflage: int.tryParse(s.uri.queryParameters['auflage'] ?? ''), papagei: s.uri.queryParameters['papagei'], vorrat: vorrat),
      ),
      GoRoute(path: Routes.unruhRunde, builder: (_, _) => UnruhrundeSeite(vorrat: vorrat)),
      GoRoute(path: Routes.gemeinsam, builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.unruh)),
    ]);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg, builder: (_, kind) => Tastatur(zurueck: () async => false, child: kind!)),
    ));
    return weg;
  }

  Future<void> raeumeAuf() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }

  for (final (name, groesse) in const [('kleines Handy', Size(360, 640)), ('quer am PC', Size(1366, 768))]) {
    testWidgets('Allein: jedes Werk geht mit echten Tippern auf, $name', (w) async {
      bereite(w, groesse);
      await zeige(Routes.unruh);
      await bis(() => zeigt('unruh-weiter'), 'das Haus');
      final seite = t.state<UnruhSeiteState>(find.byType(UnruhSeite)), da = <Werk>{};
      for (final plan in Bauplan.haus) {
        if (da.containsAll(plan.werke.where((x) => !x.zuZweit))) continue;
        seite.waehle(plan);
        await tippe('weg-allein');
        await tippe('unruh-los');
        final h = seite.tisch!;
        expect(h.phase, Hausphase.spielt);
        for (var n = 0; h.phase == Hausphase.spielt; n++) {
          expect(n, lessThan(120), reason: plan.kennung);
          da.add((await greifZu(t, h, stelle: (s) => seite.uhr.stelle(s * 1000)))!);
          expect(h.schrank!.fehler, 0, reason: '${plan.kennung} ${da.last}');
          if (h.letzte!.antwort == Antwort.fertig && h.phase == Hausphase.spielt) expect(find.byType(Hausruf), findsOneWidget, reason: 'schon das erste Fach wird angesagt');
        }
        expect(h.geschafft, isTrue);
        await t.pump(const Duration(seconds: 1));
        expect(meta.unruh.sterne(plan.kennung), greaterThan(0));
        expect(find.byType(Briefhaelfte), findsNWidgets(2), reason: 'allein liest man beide Hälften');
      }
      expect(da, containsAll(Werk.values.where((x) => !x.zuZweit)));
      await raeumeAuf();
    });
  }

  testWidgets('An der Schnur ziehen: Ein kleiner Ruck gibt nach, ein richtiger Zug zählt genau einmal', (w) async {
    bereite(w);
    await zeige(Routes.unruh);
    await bis(() => zeigt('unruh-weiter'), 'das Haus');
    final seite = t.state<UnruhSeiteState>(find.byType(UnruhSeite));
    seite.waehle(Bauplan.haus.first);
    await tippe('weg-allein');
    await tippe('unruh-los');
    final h = seite.tisch!;
    await tippe('fach-0');
    final (_, _, was) = h.schrank!.naechster(200)!;
    final schnur = find.byKey(ValueKey('schnur-${was.first}'));
    await t.timedDrag(schnur, const Offset(0, 40), const Duration(milliseconds: 200));
    await t.pump(const Duration(milliseconds: 100));
    expect(h.phase, Hausphase.spielt);
    expect(h.letzte, isNull);
    await t.timedDrag(schnur, const Offset(0, 160), const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 100));
    expect(h.geschafft, isTrue);
    expect(h.schrank!.fehler, 0);
    await raeumeAuf();
  });

  testWidgets('Allein: hinüber und zurück, Merkzeichen bleiben, Fehler verklemmen den Schrank, Zurück fragt nach', (w) async {
    bereite(w, const Size(390, 844));
    await zeige(Routes.unruh);
    await tippe('unruh-weiter');
    await tippe('weg-allein');
    await tippe('unruh-los');
    final seite = t.state<UnruhSeiteState>(find.byType(UnruhSeite)), h = seite.tisch!;
    await tippe('hinueber');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('reiter-schnuere')).hitTestable(), findsOneWidget);
    await tippe('reiter-schnuere');
    await tippe('anzahl-5');
    await tippe('hinueber');
    await tippe('hinueber');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('anzahl-5')).hitTestable(), findsOneWidget);
    await tippe('hinueber');
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(L.of(t.element(find.byType(UnruhSeite))).unruh_weg), findsOneWidget);
    await t.tap(find.widgetWithText(MKnopf, L.of(t.element(find.byType(UnruhSeite))).unruh_weg_nein));
    await t.pump(const Duration(milliseconds: 500));
    expect(h.phase, Hausphase.spielt);
    // Die Uhr läuft ab.
    seite.uhr.stelle(1);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 200));
    expect(h.phase, Hausphase.danach);
    expect(h.geschafft, isFalse);
    expect(meta.unruh.sterne('h1'), 0);
    await bis(() => zeigt('unruh-nochmal'), 'noch einmal');
    await raeumeAuf();
  });

  testWidgets('Nur mit Tasten, wie am Controller: Fächer wechseln, hinübergehen, blättern, zurück und einen Schrank öffnen', (w) async {
    bereite(w, const Size(1280, 800));
    Eingabe.pad.value = true;
    FokusRahmen.zeigen();
    addTearDown(() {
      Eingabe.pad.value = false;
      FokusRahmen.verbergen();
    });
    // Der erste Schrank mit Schnüren und Zeichen, also mit zwei Fächern.
    final nummer = Bauplan.haus.indexWhere((p) => p.werke.length > 1);
    for (var i = 0; i < nummer; i++) {
      meta.unruh.merke('h${i + 1}', 3);
    }
    await zeige(Routes.unruh);
    await tippe('unruh-weiter');
    await tippe('weg-allein');
    await tippe('unruh-los');
    final seite = t.state<UnruhSeiteState>(find.byType(UnruhSeite)), h = seite.tisch!, spiel = find.byType(Hausspiel);
    expect(find.descendant(of: spiel, matching: find.byType(MTaste)), findsWidgets);
    String werk() => (t.widget(find.byWidgetPredicate((x) => x is Werkbild)).key! as ValueKey<String>).value.split('-').last;
    expect(werk(), '0');
    await taste(t, LogicalKeyboardKey.pageDown);
    expect(werk(), '1');
    await taste(t, LogicalKeyboardKey.digit1);
    expect(werk(), '0');
    await taste(t, LogicalKeyboardKey.keyN);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('reiter-schnuere')).hitTestable(), findsOneWidget);
    Werk seiteImBuch() => t.widget<Handbuchblatt>(find.byType(Handbuchblatt)).seite;
    expect(seiteImBuch(), Werk.schnuere);
    await taste(t, LogicalKeyboardKey.pageDown);
    expect(seiteImBuch(), Werk.zeichen);
    await taste(t, LogicalKeyboardKey.keyN);
    await t.pump(const Duration(milliseconds: 300));
    for (var n = 0; h.phase == Hausphase.spielt; n++) {
      expect(n, lessThan(80));
      final (fach, _, was) = h.schrank!.naechster(200)!;
      final f = h.schrank!.faecher[fach];
      while (werk() != '$fach') {
        await taste(t, LogicalKeyboardKey.pageDown);
      }
      Future<void> druecke(String key) async {
        expect(await geheZu(t, find.byKey(ValueKey(key)).hitTestable()), isTrue, reason: '$key: $wegBeschreibung');
        await taste(t, LogicalKeyboardKey.enter);
        expect(t.takeException(), isNull);
      }

      switch (f.werk) {
        case Werk.schnuere:
          await druecke('schnur-${was.first}');
        case Werk.zeichen:
          await druecke('zeichen-${was.first}');
        case Werk.ahnen:
          await druecke('ahne-${was.first}');
        case Werk.papagei:
          await druecke('schild-${was.first}');
        case Werk.kommode:
          await druecke('lade-${was.first}');
        case Werk.glocke:
          await druecke('glocke-knopf');
          if ((f as Glockenfach).halten) {
            await t.pump(const Duration(milliseconds: 600));
            seite.uhr.stelle([for (var r = 200; r > 0; r--) if (f.steht(r)) r].first * 1000);
          }
          await taste(t, LogicalKeyboardKey.enter);
        default:
          await greifZu(t, h, stelle: (s) => seite.uhr.stelle(s * 1000));
      }
      expect(h.schrank!.fehler, 0, reason: '${f.werk}');
    }
    expect(h.geschafft, isTrue);
    await raeumeAuf();
  });

  testWidgets('Das Handbuch auf dem zweiten Gerät: Nummer eintippen, blättern, zurück', (w) async {
    bereite(w);
    await zeige(Routes.unruh);
    await tippe('unruh-buch');
    await bis(() => zeigt('unruh-auflage-feld'), 'das Feld');
    await t.enterText(find.byKey(const ValueKey('unruh-auflage-feld')), '87');
    await tippe('unruh-aufschlagen');
    for (final x in Werk.values) {
      if (x.zuZweit) {
        expect(zeigt('reiter-${x.name}'), isFalse);
        continue;
      }
      await tippe('reiter-${x.name}');
      expect(zeigt('blatt-${x.name}'), isTrue);
    }
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 400));
    expect(zeigt('unruh-auflage-feld'), isTrue);
    await t.binding.handlePopRoute();
    await bis(() => zeigt('unruh-haus'), 'wieder im Haus');
    await raeumeAuf();
  });

  testWidgets('Zu dritt über echte Verbindungen: alle Werke, Hebel und Rohrpost, dann tauscht der Platz am Schrank', (w) async {
    bereite(w);
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Hausgast(g.runde)], ich = b.ben.ich;
    final weg = await zeige(Routes.unruhTreffen);
    b.ben.beiKapitel = (_) => weg.go(Routes.unruhRunde);
    await tippe('ins-haus');
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.unruh), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
    final seite = t.state<UnruhrundeTischState>(find.byType(UnruhrundeTisch));
    final gemacht = <Werk>{};
    Haustisch haus() => seite.tisch.tische.single;
    SchranktischState schrank() => t.state(find.byType(Schranktisch));
    for (final (n, plan) in [Bauplan.haus[21], Bauplan.haus[22], Bauplan.haus[23]].indexed) {
      seite.waehle(plan);
      await bis(() => seite.tisch.lauf == n + 1 && gaeste.every((g) => g.tisch.lauf == n + 1), 'Schrank $n steht da');
      expect(haus().phase, Hausphase.vorher);
      // Beim ersten Mal muss Ben selbst die Maus führen, beim dritten hat er das Buch.
      if (n < 2 && haus().amSchrank != ich) {
        await tippe('unruh-tausch');
        await bis(() => haus().amSchrank == ich && gaeste.every((g) => g.haus.amSchrank == ich), 'Ben geht an den Schrank');
      }
      for (final g in gaeste) {
        g.hilf(200);
      }
      await tippe('unruh-bereit');
      await bis(() => haus().phase == Hausphase.spielt && gaeste.every((g) => g.haus.phase == Hausphase.spielt), 'die Uhr läuft');
      final h = haus(), amSchrank = h.amSchrank == ich;
      if (n < 2) expect(amSchrank, isTrue);
      expect(find.byType(Hausspiel), findsOneWidget);
      // Wer nicht telefoniert, ruft hinüber.
      await tippe('unruh-rufen');
      await tippe('ruf-langsam');
      expect(zeigt('ruf-langsam'), isFalse);
      while (h.phase == Hausphase.spielt) {
        final (fach, wo, _) = h.schrank!.naechster(200)!;
        final werk = h.schrank!.faecher[fach].werk, vorher = h.letzte?.nr;
        gemacht.add(werk);
        if (amSchrank) {
          await greifZu(t, h, stelle: (s) => schrank().uhr.stelle(s * 1000));
        } else if (wo == Seite.buch && h.seitenVon(ich).contains(werk)) {
          await tippe('reiter-${werk.name}');
          if (werk == Werk.rohrpost) {
            await tippe('schluessel-${h.schrank!.naechster(200)!.$3.first}');
            await tippe('rohr-los');
          } else {
            schrank().uhr.stelle(h.schrank!.naechster(200)!.$3.first);
            await tippe('hebel-buch');
          }
        }
        for (final g in gaeste) {
          if (g.haus.letzte?.nr == h.letzte?.nr) g.hilf(200);
        }
        await bis(() => h.phase != Hausphase.spielt || h.letzte?.nr != vorher && gaeste.every((g) => g.haus.letzte?.nr == h.letzte?.nr || g.haus.phase != Hausphase.spielt), '$werk am ${plan.kennung}');
        expect(h.schrank!.fehler, 0, reason: '$werk am ${plan.kennung}');
      }
      await bis(() => zeigt('unruh-danach') && gaeste.every((g) => g.tisch.phase == Abendstand.danach), 'offen');
      expect(h.geschafft, isTrue);
      expect(gaeste.every((g) => g.haus.geschafft), isTrue);
      expect(meta.unruh.sterne(plan.kennung), greaterThan(0));
      expect((meta.stammrunde.runden.last.spiel, meta.stammrunde.runden.last.geschafft, meta.stammrunde.lauf.halter), ('unruh', true, null), reason: 'alle zusammen, also kein Pokal');
      expect(meta.unruh.gelesen(plan.nummer!, amSchrank ? Seite.schrank : Seite.buch), isTrue);
      expect(meta.unruh.gelesen(plan.nummer!, amSchrank ? Seite.buch : Seite.schrank), isFalse, reason: 'die andere Hälfte erzählen die anderen');
      await t.pump(const Duration(seconds: 1));
    }
    expect(gemacht, containsAll([Werk.hebel, Werk.rohrpost]));
    // Eine Person geht: Das Haus wartet nicht, zu zweit geht es weiter.
    await raeumeAuf();
    await t.runAsync(b.schliessen);
  }, timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('Zu fünft in zwei Mannschaften: Köpfe tauschen, um die Wette öffnen, Revanche', (w) async {
    bereite(w);
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Yusuf', LookDef()), ('Dora', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Hausgast(g.runde)], ich = b.ben.ich;
    final weg = await zeige(Routes.unruhTreffen);
    b.ben.beiKapitel = (_) => weg.go(Routes.unruhRunde);
    await tippe('ins-haus');
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.unruh), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 5) && zeigt('unruh-mischen'), 'alle sitzen, und es sind zwei Mannschaften');
    final seite = t.state<UnruhrundeTischState>(find.byType(UnruhrundeTisch));
    final karten = t.widgetList<Mannschaftskarte>(find.byType(Mannschaftskarte)).toList();
    List<String> wer(Mannschaftskarte k) => [for (final x in k.leute) x.id];
    final drueben = wer(karten.firstWhere((k) => !wer(k).contains(ich))).first;
    await tippe('kopf-$ich');
    await tippe('kopf-$drueben');
    final getauscht = t.widgetList<Mannschaftskarte>(find.byType(Mannschaftskarte)).toList();
    expect(wer(getauscht[0]).contains(ich), !wer(karten[0]).contains(ich), reason: 'Ben ist drüben');
    expect([wer(getauscht[0]).length, wer(getauscht[1]).length], [3, 2]);

    seite.waehle(Bauplan.haus[3]);
    await bis(() => seite.tisch.lauf == 1 && gaeste.every((g) => g.tisch.lauf == 1), 'zwei Schränke stehen da');
    var m = seite.tisch.mannschaft(ich)!;
    expect({for (final (id, _) in seite.tisch.tische[m].sitze) id}, wer(getauscht[m]).toSet());
    for (final g in gaeste) {
      g.hilf(200);
    }
    await tippe('unruh-bereit');
    await bis(() => seite.tisch.tische.every((x) => x.phase == Hausphase.spielt) && gaeste.every((g) => g.haus.phase == Hausphase.spielt), 'beide Uhren laufen, und alle wissen es');
    // Die anderen öffnen ein Fach: Man sieht es, und hier ruft der Kuckuck.
    final gegner = [for (final g in gaeste) if (seite.tisch.mannschaft(g.id) != m) g];
    Future<void> gegnerHandgriff() async {
      final vorher = gegner.first.haus.letzte?.nr;
      for (final g in gegner) {
        g.hilf(150);
      }
      await bis(() => seite.tisch.phase != Abendstand.laeuft || gegner.every((g) => g.haus.letzte?.nr != vorher), 'drüben geht es weiter');
    }

    while (seite.tisch.tische[1 - m].faecherOffen == 0) {
      await gegnerHandgriff();
    }
    await bis(() => find.textContaining(' von ').evaluate().isNotEmpty, 'die Meldung von nebenan');
    while (seite.tisch.phase == Abendstand.laeuft) {
      await gegnerHandgriff();
    }
    await bis(() => zeigt('unruh-danach'), 'die anderen waren schneller');
    expect(find.text('Die anderen waren schneller'), findsOneWidget);
    expect((seite.tisch.sieger, meta.unruh.sterne('h4')), (1 - m, 1), reason: 'der Schrank zählt trotzdem als offen');

    // Revanche in denselben Mannschaften, diesmal gewinnt Ben.
    final teams = [for (final x in seite.tisch.tische) {for (final (id, _) in x.sitze) id}];
    await tippe('unruh-nochmal');
    await bis(() => seite.tisch.lauf == 2 && gaeste.every((g) => g.tisch.lauf == 2), 'Revanche');
    expect([for (final x in seite.tisch.tische) {for (final (id, _) in x.sitze) id}], teams);
    m = seite.tisch.mannschaft(ich)!;
    final haus = seite.tisch.tische[m], freunde = [for (final g in gaeste) if (seite.tisch.mannschaft(g.id) == m) g];
    for (final g in gaeste) {
      g.hilf(200);
    }
    await tippe('unruh-bereit');
    await bis(() => haus.phase == Hausphase.spielt && gaeste.every((g) => g.haus.phase == Hausphase.spielt), 'die Uhr läuft');
    SchranktischState schrank() => t.state(find.byType(Schranktisch));
    while (haus.phase == Hausphase.spielt) {
      final (fach, _, _) = haus.schrank!.naechster(200)!;
      final werk = haus.schrank!.faecher[fach].werk, vorher = haus.letzte?.nr;
      if (haus.amSchrank == ich) {
        await greifZu(t, haus, stelle: (s) => schrank().uhr.stelle(s * 1000));
      } else if (werk == Werk.rohrpost && haus.seitenVon(ich).contains(werk) && haus.schrank!.naechster(200)!.$2 == Seite.buch) {
        await tippe('reiter-${werk.name}');
        await tippe('schluessel-${haus.schrank!.naechster(200)!.$3.first}');
        await tippe('rohr-los');
      }
      for (final g in freunde) {
        g.hilf(200);
      }
      await bis(() => haus.letzte?.nr != vorher && freunde.every((g) => g.haus.letzte?.nr == haus.letzte?.nr), '$werk');
    }
    await bis(() => zeigt('unruh-danach'), 'gewonnen');
    expect(find.text('Ihr wart schneller!'), findsOneWidget);
    expect(meta.unruh.sterne('h4'), 3);
    expect((meta.stammrunde.runden.length, meta.stammrunde.runden.last.geschafft, meta.stammrunde.runden.last.sieger.length), (2, null, haus.sitze.length));
    await raeumeAuf();
    await t.runAsync(b.schliessen);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
