import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/auf_sendung_seite.dart';
import 'package:mordakte/auf_sendung/kurzkrimi.dart';
import 'package:mordakte/auf_sendung/kurzplan.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/schreib_seite.dart';
import 'package:mordakte/auf_sendung/sendung_seite.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/auf_sendung/uebung.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:provider/provider.dart';

import 'spieler.dart';

void main() {
  late Programm p;
  late Zettel zettel;
  late Kurzbuch kurz;
  setUpAll(() async {
    p = await Programm.laden();
    zettel = await Zettel.laden();
    kurz = await Kurzbuch.laden();
  });

  Widget huelle(MetaStore meta, Widget seite) => ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite),
      );

  testWidgets('die erste Folge am Handy: ausprobieren, senden, den Täter nennen, Post lesen', (t) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory(), f = p.folgen.first;
    final r = Regie(f, p.fuer(f), Sprecher.stumm(), uhr: () => t.binding.clock.now().millisecondsSinceEpoch);
    await t.pumpWidget(huelle(meta, SendungSeite(programm: p, folge: f, regie: r, onZu: () {})));
    await t.pump(const Duration(milliseconds: 100));

    // Vor der Sendung klingt alles, und niemand schreibt mit.
    await t.tap(find.byKey(const ValueKey('ding-kokos')));
    await t.sendKeyDownEvent(LogicalKeyboardKey.digit7);
    await t.sendKeyUpEvent(LogicalKeyboardKey.digit7);
    expect(r.tisch.griffe['kokos']!.value, 2, reason: 'einmal mit dem Finger, einmal mit der Taste');
    expect(r.wertungen, isEmpty);

    r.ueberspringe();
    await t.pump();
    await t.tap(find.byKey(const ValueKey('send-licht')));
    await t.pump(const Duration(milliseconds: 100));
    expect(r.rot, isTrue);
    await t.tap(find.byKey(const ValueKey('send-pause')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('send-weiter')), findsOneWidget);
    await t.pump(const Duration(seconds: 30));
    expect(r.wertungen, isEmpty, reason: 'In der Pause läuft nichts weiter.');
    await t.tap(find.byKey(const ValueKey('send-weiter')));

    final hand = Spieler(r);
    for (var i = 0; i < 20000 && r.akt != Akt.fertig; i++) {
      await t.pump(const Duration(milliseconds: 60));
      hand.schritt();
      if (r.akt == Akt.frage) {
        await t.ensureVisible(find.byKey(ValueKey('wer-${f.richtig}')));
        await t.pump();
        await t.tap(find.byKey(ValueKey('wer-${f.richtig}')));
      }
    }
    await t.pump(const Duration(milliseconds: 100));
    expect(meta.sendungen, {f.id: 4});
    expect(find.text('Hörerpost'), findsOneWidget);
    expect(find.byKey(const ValueKey('send-mitschnitt')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('der Kurzkrimi von heute: hören, auflösen, noch einer', (t) async {
    t.view
      ..physicalSize = const Size(1440, 2400)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory(), nr = Kurzbuch.desTages(Nachtkalender.heute), f = kurz.folge(nr);
    await t.pumpWidget(huelle(meta, const AufSendungSeite(zurueck: '/')));
    Future<void> warte() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await warte();
    expect(find.byKey(const ValueKey('send-kurz-heute')), findsNothing, reason: 'Erst die erste Folge.');
    meta.merkeSendung(p.folgen.first.id, 2);
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byKey(const ValueKey('send-kurz-heute')));
    await warte();
    expect(t.widget<SendungSeite>(find.byType(SendungSeite)).folge.nr, nr);
    expect(find.text('Nebel in drei Minuten'), findsOneWidget);
    await t.pumpWidget(const SizedBox());

    final r = Regie(f, p.fuer(f), Sprecher.stumm(), uhr: () => t.binding.clock.now().millisecondsSinceEpoch);
    var noch = 0;
    await t.pumpWidget(huelle(meta, SendungSeite(programm: p, folge: f, regie: r, onWeiter: () => noch++, onZu: () {})));
    await t.pump(const Duration(milliseconds: 100));
    r.ueberspringe();
    await t.pump();
    r.aufSendung();
    final hand = Spieler(r);
    for (var i = 0; i < 20000 && r.akt != Akt.fertig; i++) {
      await t.pump(const Duration(milliseconds: 60));
      hand.schritt();
      if (r.akt == Akt.frage) {
        await t.pump();
        await t.tap(find.byKey(ValueKey('wer-${f.richtig}')));
      }
    }
    await t.pump(const Duration(milliseconds: 100));
    expect(meta.kurzkrimis, {Nachtkalender.kennung(Nachtkalender.heute): 4});
    expect(meta.kurzkrimisGeloest, 1);
    expect(meta.sendungen, hasLength(1), reason: 'Kurze Folgen zählen nicht zu den zehn großen.');
    await t.tap(find.text('Noch ein Fall'));
    expect(noch, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('ein eigener Fall: schreiben, selbst senden, verschicken, öffnen', (t) async {
    t.view
      ..physicalSize = const Size(1440, 2400)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Anna Maria';
    Future<void> warte() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    // Eine Sache reicht nie: Wer genauso klingt wie der Täter, muss erst geändert werden.
    final plan = Kurzplan(leute: [Planperson(0), Planperson(1), Planperson(4, {Merkmal.mit: 1})])..taeter = 0;
    plan.leute[1].wie[Merkmal.gang] = 1;
    meta.eigenerKrimi = plan.nummer;
    Kurzplan? probe;
    await t.pumpWidget(huelle(meta, SchreibSeite(programm: p, buch: kurz, onProbe: (x) => probe = x, onZu: () {}, stumm: true)));
    await t.pump(const Duration(milliseconds: 100));
    Finder k(String key) => find.byKey(ValueKey(key));
    expect(t.widget<SelectableText>(k('schreib-code')).data, plan.code);
    await t.tap(k('wie-1-gang-herr'));
    await t.tap(k('tat-goldfisch'));
    await t.tap(k('stufe-2'));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(k('taeter-2'));
    await t.pump(const Duration(milliseconds: 100));
    final neu = Kurzplan.lies(meta.eigenerKrimi, kurz)!;
    expect((neu.taeter, neu.stufe, kurz.taten[neu.tat].id, neu.leute[1].wie[Merkmal.gang]), (2, 2, 'goldfisch', 0));
    expect(t.widget<SelectableText>(k('schreib-code')).data, neu.code);
    await t.tap(k('schreib-probe'));
    expect(probe!.nummer, neu.nummer);
    final adresse = fallAdresse(neu, von: meta.name, seite: Uri.parse('https://spiel.example/'));
    expect(adresse, 'https://spiel.example/#/auf-sendung?fall=${neu.code}&von=Anna+Maria');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));

    // Beim anderen: Der Link geht gleich auf Sendung, darüber steht, von wem er ist.
    final ziel = Uri.parse(Uri.parse(adresse).fragment).queryParameters, dort = MetaStore.memory();
    await t.pumpWidget(huelle(dort, AufSendungSeite(fall: ziel['fall'], von: ziel['von'], zurueck: '/')));
    await warte();
    final seite = t.widget<SendungSeite>(find.byType(SendungSeite));
    expect((seite.folge.nr, seite.folge.unter.de, seite.weiter), (neu.nummer, 'Ein Fall von Anna Maria', 'Zurückschreiben'));
    expect(find.textContaining('Ein Fall von Anna Maria'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));

    // Ein kaputter Code fragt nach, statt etwas Falsches zu spielen.
    await t.pumpWidget(huelle(dort, const AufSendungSeite(key: ValueKey('kaputt'), fall: 'ZZZ', zurueck: '/')));
    await warte();
    expect(find.byType(SendungSeite), findsNothing);
    await t.enterText(k('fall-code'), neu.code.toLowerCase());
    await t.tap(k('fall-los'));
    await warte();
    expect(t.widget<SendungSeite>(find.byType(SendungSeite)).folge.nr, neu.nummer);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('im Programmheft öffnet jede gesendete Folge die nächste', (t) async {
    t.view
      ..physicalSize = const Size(1440, 2400)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..merkeSendung(p.folgen.first.id, 2);
    await t.pumpWidget(huelle(meta, const AufSendungSeite(zurueck: '/')));
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Erst muss Folge 2 gelaufen sein.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('send-geduld')));
    await t.pump(const Duration(milliseconds: 300));
    expect(meta.sendungGeduldig, isTrue);
    await t.tap(find.byKey(const ValueKey('folge-3')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(SendungSeite), findsNothing, reason: 'Folge 3 ist noch zu.');
    await t.tap(find.byKey(const ValueKey('folge-2')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(SendungSeite), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  for (final sprache in ['de', 'en']) {
    test('jede Zeile ist aufgenommen, auch aus dem Stegreif ($sprache)', () {
      Kapitelstimme band(String name) => Kapitelstimme.aus(name, File('assets/klang/stimme/${sprache == 'de' ? '' : 'en/'}$name/zeilen.band').readAsBytesSync());
      final frei = band('sendung_stegreif'), uebung = band('sendung_uebung'), drei = band('sendung_kurz');
      expect([
        for (final r in [...p.ensemble.reden, ...p.unterwegs.reden])
          if (!frei.hat(r.rolle, sprache == 'de' ? r.text.de : r.text.en)) r.text.de,
        for (final r in kurz.reden)
          if (!drei.hat(r.rolle, sprache == 'de' ? r.text.de : r.text.en)) r.text.de,
        for (final r in zettel.reden)
          if (!uebung.hat(r.rolle, sprache == 'de' ? r.text.de : r.text.en)) r.text.de,
        for (final f in p.folgen)
          if (band(f.band) case final b)
            for (final r in f.reden)
              if (!b.hat(r.rolle, sprache == 'de' ? r.text.de : r.text.en)) '${f.nr}: ${r.text.de}',
      ], isEmpty);
    });
  }
}
