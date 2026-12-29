import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/alibi/gemeinsam/seite.dart';
import 'package:mordakte/alibi/gemeinsam/zuschauen.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/stand.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichenblatt.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'runde_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final roh = jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>;

  testWidgets('Ben spielt mit zwei anderen über echte Verbindungen, vom Treffen bis zur Siegerehrung', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final vorrat = Alibivorrat(roh, 'de'), meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    // Ole spielt auf Englisch mit.
    final mira = Alibigast(b.gaeste[0].runde, vorrat), ole = Alibigast(b.gaeste[1].runde, Alibivorrat(roh, 'en')), gaeste = [mira, ole];

    Future<void> bis(bool Function() da, String was) async {
      for (var i = 0; i < 250 && !da(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 60));
      }
      expect(da(), isTrue, reason: was);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: was);
    }

    bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
    Future<void> tippe(String key) async {
      await bis(() => zeigt(key), 'Knopf $key');
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(ValueKey(key)), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: key);
    }

    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.alibi)),
      GoRoute(path: '/tisch', builder: (_, _) => AlibirundeSeite(vorrat: vorrat)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    await bis(() => zeigt('an-den-tisch'), 'Treffen');
    expect(b.ben.gruppe.maxLeute, 8);
    await tippe('an-den-tisch');
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.alibi), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
    await tippe('alibi-los');
    final seite = t.state<AlibirundeTischState>(find.byType(AlibirundeTisch));
    await bis(() => gaeste.every((g) => g.tisch.spiel != null) && seite.spiel != null, 'es geht los');

    final arten = <Rundenart>{};
    var gezeichnet = 0, zugesehen = 0, geraten = 0;
    while (seite.spiel!.phase != Alibiphase.ende) {
      final s = seite.spiel!, ich = seite.tisch.platz(b.ben.ich)!, nr = seite.tisch.schritt;
      Future<void> weiter(String was) => bis(() => seite.tisch.schritt > nr && gaeste.every((g) => g.tisch.schritt == seite.tisch.schritt), was);
      switch (s.phase) {
        case Alibiphase.karten:
          arten.add(s.r.art);
          await tippe('alibi-karte-holen');
          final geheim = Kartentext.fuer(L.of(t.element(find.byType(Geheimkarte))), s, ich).text;
          expect(find.text(geheim), findsNothing);
          final finger = await t.startGesture(t.getCenter(find.byType(Geheimkarte)));
          await t.pump(const Duration(milliseconds: 500));
          await t.pump(const Duration(milliseconds: 500));
          expect(find.text(geheim), findsOneWidget);
          await finger.up();
          for (final g in gaeste) {
            g.ziehe('fertig');
          }
          await tippe('alibi-gemerkt');
          await weiter('Karten gelesen');
        case Alibiphase.fragen:
          final wen = s.jetzt.wen;
          if (wen == null) {
            // Ole zählt für alle an.
            ole.runde.winke(['drei', nr]);
            await bis(() => t.widgetList<MKnopf>(find.byKey(const ValueKey('alibi-weiter'))).any((k) => k.onPressed != null), 'eins, zwei, drei');
            await tippe('alibi-weiter');
          } else if (wen == ich) {
            await tippe('alibi-weiter');
          } else {
            expect(zeigt('alibi-weiter'), isFalse, reason: 'wer nicht gefragt ist, wartet erst einmal');
            gaeste.firstWhere((g) => g.platz == wen).ziehe('weiter');
          }
          await weiter('Frage ${s.frage}');
        case Alibiphase.zeichnen:
          if (s.zeichnet == ich) {
            gezeichnet++;
            final blatt = t.getRect(find.byType(Zeichenblatt)), finger = await t.startGesture(blatt.topLeft + Offset(blatt.width * 0.2, blatt.height * 0.3));
            for (var i = 0; i < 8; i++) {
              await finger.moveBy(Offset(blatt.width * 0.05, blatt.height * 0.03));
              await t.pump(const Duration(milliseconds: 60));
            }
            await finger.up();
            await t.pump(const Duration(milliseconds: 100));
            await tippe('alibi-strich');
          } else {
            final g = gaeste.firstWhere((g) => g.platz == s.zeichnet);
            const punkte = [Offset(0.2, 0.2), Offset(0.5, 0.6), Offset(0.8, 0.3)];
            g.runde.winke(['zug', nr, packe(punkte)]);
            // Der Strich ist zu sehen, bevor er gilt.
            await bis(() => (t.widget<Zeichenblatt>(find.byType(Zeichenblatt)).fremd! as Mitschau).value.length == 3, 'zusehen');
            expect(s.r.striche.length, s.zug);
            zugesehen++;
            g.ziehe('strich', packe(punkte));
          }
          await weiter('Strich ${s.zug}');
        case Alibiphase.beraten:
          for (final g in gaeste) {
            final fuer = g.platz == s.r.falsch ? (g.platz + 1) % 3 : s.r.falsch;
            g.ziehe('stimme', s.leute[fuer].gast);
          }
          await tippe('alibi-verdacht-${ich == s.r.falsch ? (ich + 1) % 3 : s.r.falsch}');
          await tippe('alibi-einwerfen');
          await weiter('Abstimmung');
        case Alibiphase.raten:
          await t.pump(const Duration(seconds: 6));
          await tippe('alibi-nach-auftritt');
          geraten++;
          if (s.r.falsch == ich) {
            await tippe('alibi-tipp-${s.r.richtig}');
          } else {
            gaeste.firstWhere((g) => g.platz == s.r.falsch).ziehe('rate', s.r.richtig);
          }
          await weiter('geraten');
        case Alibiphase.stand:
          await tippe('alibi-geraten');
          await bis(() => zeigt('alibi-stand'), 'Zwischenstand');
          expect([for (final p in s.leute) p.dazu.last], everyElement(2), reason: 'zwei haben richtig verdächtigt, eine Person hat richtig geraten');
          for (final g in gaeste) {
            g.ziehe('fertig');
          }
          await tippe('alibi-naechste');
          await weiter('nächste Runde');
        default:
          fail('${s.phase}');
      }
    }
    expect((arten.length, geraten, gezeichnet, zugesehen), (3, 3, 3, 6));
    await bis(() => zeigt('alibi-ende'), 'Siegerehrung');
    expect(meta.alibi.sterne, 3);
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.jeder), ('alibi', true));
    expect({for (final m in meta.stammrunde.mitglieder) m.name}, {'Ben', 'Mira', 'Ole'});
    expect((await Skizzenbuch.lies()).single.leute.map((l) => l.$2), containsAll(['Ben', 'Mira', 'Ole']));

    // Ein Zuruf steht eine Weile da, dann nicht mehr.
    mira.runde.winke(['ruf', 'aha']);
    await bis(() => find.text('Mira: Aha!').evaluate().isNotEmpty, 'Zuruf');
    await bis(() => find.text('Mira: Aha!').evaluate().isEmpty, 'der Zuruf ist verhallt');

    // Revanche: neue Karten für alle.
    await tippe('alibi-revanche');
    await bis(() => seite.spiel!.phase == Alibiphase.karten && gaeste.every((g) => g.tisch.spiel!.phase == Alibiphase.karten), 'Revanche');
    expect([for (final g in gaeste) g.tisch.spiel!.r.falsch], everyElement(seite.spiel!.r.falsch));
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
