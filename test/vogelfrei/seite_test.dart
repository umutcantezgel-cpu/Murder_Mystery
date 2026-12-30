// „Vogelfrei“ über echte Tipper: allein auf beiden Seiten, unterbrochen, reihum an einem Gerät und zu viert an eigenen.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/vogelfrei/brett.dart';
import 'package:mordakte/vogelfrei/flucht.dart';
import 'package:mordakte/vogelfrei/gegner.dart';
import 'package:mordakte/vogelfrei/runde_seite.dart';
import 'package:mordakte/vogelfrei/spieltisch.dart';
import 'package:mordakte/vogelfrei/stand.dart';
import 'package:mordakte/vogelfrei/vogelfrei_seite.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../alibi/tischgast.dart';
import '../bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'vogel_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final vorrat = fluchtvorrat(), alibi = vorratVonPlatte('de').alibi;

  void buehne(WidgetTester t, [Size groesse = const Size(360, 640)]) {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget app(MetaStore meta, {Widget? seite, GoRouter? weg}) => ChangeNotifierProvider.value(
    value: meta,
    child: weg != null
        ? MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg)
        : MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
  );

  Widget spiel({int? heute, DateTime? tag, Key? key}) => VogelfreiSeite(key: key, zurueck: '/', heute: heute, tag: tag, leute: alibi, vorrat: vorrat, saat: 8);

  Future<void> zuEnde(Vogelspiel s) async {
    for (var i = 0; i < 900 && (s.amBrett || s.zeigt('reihum-ich')); i++) {
      if (!await s.schritt()) await s.warte(4);
    }
    expect(s.zeigt('vogel-film-spiel'), isTrue, reason: 'Nach der Partie läuft der Film.');
  }

  for (final elster in [true, false]) {
    testWidgets('Nur mit dem Steuerkreuz ${elster ? 'als Elster' : 'mit der Bahnpolizei'} vom ersten Zug bis zum Film', (t) async {
      buehne(t, const Size(1280, 800));
      Eingabe.pad.value = true;
      addTearDown(() => Eingabe.pad.value = false);
      final meta = MetaStore.memory(), s = Vogelspiel(t, kreuz: true);
      await t.pumpWidget(app(meta, seite: spiel()));
      await s.warte(4);
      t.state<VogelfreiSeiteState>(find.byType(VogelfreiSeite)).zeige(Partie.frei(saat: 5, elster: elster, figuren: 3, schlau: 1));
      await s.warte(4);
      await zuEnde(s);
      debugPrint('Kreuz: ${s.wege.length} Knöpfe, im Schnitt ${(s.wege.fold(0, (a, b) => a + b) / s.wege.length).toStringAsFixed(1)} Drücker, höchstens ${s.wege.reduce((a, b) => a > b ? a : b)}');
    });
  }

  testWidgets('Der erste Winterabend am kleinen Handy, mittendrin unterbrochen, und danach geht es weiter', (t) async {
    buehne(t);
    final meta = MetaStore.memory(), s = Vogelspiel(t);
    await t.pumpWidget(app(meta, seite: spiel()));
    await s.tippe('vogel-abend');
    await s.tippe('vogel-ans-brett');
    while (s.tisch.t.nacht < 3) {
      if (!await s.schritt()) await s.warte(4);
    }
    await s.bis(() => s.tisch.t.phase == Fluchtphase.polizei, 'es wird Tag');
    await s.warte(2);
    // Wo die Elster ist, darf auf dem Brett der Polizei nicht zu sehen sein.
    final brett = t.widget<Brett>(find.byType(Brett)), stand = (s.tisch.t.nacht, s.tisch.t.ort, s.tisch.t.steht.join(','));
    expect((brett.lage.elster, brett.lage.weg.length), (null, 0));

    await t.pumpWidget(app(meta, seite: spiel(key: UniqueKey())));
    await s.tippe('vogel-weiter');
    await s.warte(3);
    expect((s.tisch.t.nacht, s.tisch.t.ort, s.tisch.t.steht.join(',')), stand);
    await zuEnde(s);
    expect((meta.vogelfrei.abend, meta.vogelfrei.offen, meta.vogelfrei.partien), (1, null, 1));
    await s.tippe('vogel-naechster');
    expect(find.text(vorrat.abende[1].vor), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Das Brett des Tages am PC zählt für diesen Tag, auf beiden Seiten', (t) async {
    buehne(t, const Size(1280, 720));
    for (final tag in [DateTime(2026, 12, 30), DateTime(2026, 12, 31)]) {
      final meta = MetaStore.memory(), s = Vogelspiel(t), p = Partie.fuerTag(tag);
      await t.pumpWidget(app(meta, seite: spiel(tag: tag, key: ValueKey(tag))));
      await s.warte(3);
      expect(s.tisch.elster, p.elster);
      await zuEnde(s);
      expect(meta.vogelfrei.tag(p.tag!), isNotNull);
      expect(s.herangeholt, isEmpty, reason: 'Am großen Schirm ist alles Erreichbare gleich im Bild.');
      await s.bis(() => s.zeigt('vogel-verschicken'), 'verschicken');
    }
    await t.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Zu viert an einem Gerät: Nachts hat es die Elster, und niemand sonst sieht, wo sie ist', (t) async {
    buehne(t);
    final meta = MetaStore.memory(), s = Vogelspiel(t);
    await t.pumpWidget(app(meta, seite: spiel(heute: 4)));
    await s.tippe('vogel-wer-2');
    await s.tippe('vogel-start');
    expect((s.zeigt('reihum-ich'), s.amBrett), (true, false));
    final tisch = t.state<VogeltischState>(find.byType(Vogeltisch)).tisch;
    expect((tisch.leute.length, tisch.elster, tisch.einGeraet), (4, 2, true));
    await zuEnde(s);
    final buch = meta.stammrunde.runden.single;
    expect((buch.spiel, buch.sieger.length), ('vogelfrei', tisch.elsterSiegt ? 1 : 3));
    await s.tippe('vogel-nochmal');
    expect(s.zeigt('vogel-start'), isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Zu viert an eigenen Geräten: Alle hören dieselben Antworten, nur die Elster kennt ihren Weg', (t) async {
    buehne(t);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Ida', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Tischgast<Flucht>(g.runde, RundenKapitel.vogelfrei, () => Flucht(vorrat.europa.netz, vorrat.fassung))];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.vogelfrei)),
      GoRoute(path: '/tisch', builder: (_, _) => VogelrundeSeite(vorrat: vorrat)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(app(meta, weg: weg));
    final s = Vogelspiel(t, netz: true);
    await s.tippe('ans-brett');
    await s.bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.vogelfrei), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    final f = t.state<VogeltischState>(find.byType(Vogeltisch)).tisch;
    await s.bis(() => f.sitze.length == 4, 'alle sitzen');
    await s.tippe('vogel-start');
    await s.bis(() => f.laeuft && gaeste.every((g) => g.tisch.laeuft), 'es geht los');
    final ich = f.platz(b.ben.ich)!;
    s.hier = (p) => p == ich;
    for (var runde = 0; runde < 400 && f.laeuft && f.nacht < 5; runde++) {
      if (s.amBrett) {
        final tisch = t.widget<Spieltisch>(find.byType(Spieltisch)), brett = t.widget<Brett>(find.byType(Brett));
        expect((tisch.elster, brett.lage.elster == null), (ich == f.elster, ich != f.elster || f.weg.isEmpty));
        expect(tisch.eigene.every((x) => f.besitzer(x) == ich), isTrue);
      }
      if (!s.amBrett || !await s.schritt()) await s.warte(2);
      for (final g in gaeste) {
        final x = g.tisch;
        if (!x.laeuft || !x.fehlen.contains(g.platz)) continue;
        if (x.phase == Fluchtphase.elster) {
          g.folge.bestehe(Gegner(x, schlau: 1).zug());
        } else {
          final offen = x.figurenVon(g.platz).where((i) => !x.gefahren.contains(i));
          g.folge.bestehe(offen.isEmpty ? ['fertig', x.schritt] : ['fahr', x.schritt, offen.first, x.steht[offen.first], '']);
        }
        await s.warte(1);
      }
    }
    expect(f.nacht >= 5 || !f.laeuft, isTrue, reason: 'Nach vierhundert Schritten erst Nacht ${f.nacht}.');
    await s.bis(() => gaeste.every((g) => g.tisch.nacht == f.nacht && g.tisch.ort == f.ort), 'alle auf demselben Stand');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
