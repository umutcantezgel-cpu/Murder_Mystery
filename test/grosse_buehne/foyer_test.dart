// Der Weg eines Abends am großen Bildschirm, durch die echte App: Bühne aufbauen, Handys kommen dazu, eines zieht den
// Vorhang auf, danach stehen wieder alle im Foyer.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/einmal.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/geruecht/gross.dart';
import 'package:mordakte/grosse_buehne/aufstellung.dart';
import 'package:mordakte/grosse_buehne/foyer.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/netz/relay_einstellung.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PhoenixAttrappe relais;
  late RelayParameter relay;

  tearDown(() => Ermittlungsrunde.laufend.value = null);

  Future<L> auf(WidgetTester t, String weg, {Size groesse = const Size(1280, 720)}) async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    Einmal.vergissAlles();
    HttpOverrides.global = null;
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    relais = (await t.runAsync(PhoenixAttrappe.starten))!;
    relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    RundenAblage.relayZumPruefen = relay;
    final app = AppState(meta: MetaStore.memory()..name = 'Ben', scenarios: const {});
    await t.runAsync(() => t.pumpWidget(MordakteApp(app: app, initialLocation: weg)));
    return L.delegate.load(const Locale('de'));
  }

  Future<void> bis(WidgetTester t, bool Function() da, String was) async {
    for (var n = 0; n < 160 && !da(); n++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(da(), isTrue, reason: was);
  }

  Future<Ermittlungsrunde> handy(WidgetTester t, String code, String name) async => (await t.runAsync(
    () async => Ermittlungsrunde(await Gruppe.beitreten(code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, const LookDef())), name: name, look: const LookDef()),
  ))!;

  Future<void> zu(WidgetTester t, List<Ermittlungsrunde> runden) async {
    await t.runAsync(() async {
      for (final r in [...runden, ?Ermittlungsrunde.laufend.value]) {
        await r.verlassen().timeout(const Duration(seconds: 1), onTimeout: () {});
      }
      await relais.schliessen().timeout(const Duration(seconds: 1), onTimeout: () {});
    });
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }

  String wo(WidgetTester t) => GoRouter.of(t.element(find.byType(Navigator).last)).state.uri.toString();
  Finder knopf(String key) => find.byKey(ValueKey(key));

  testWidgets('Bühne aufbauen, wünschen, Vorhang auf, und danach zurück ins Foyer', (t) async {
    await auf(t, Routes.grosseBuehne);
    await bis(t, () => knopf('buehne-aufbauen').evaluate().isNotEmpty, 'Der Knopf steht da');
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => t.tap(knopf('buehne-aufbauen')));
    await bis(t, () => find.byType(Foyer).evaluate().isNotEmpty, 'Das Foyer ist offen');
    final ich = Ermittlungsrunde.laufend.value!;
    expect(ich.buehne && ich.gastgeber, isTrue);
    expect(find.byType(Eintrittskarte), findsWidgets);

    // Zwei Handys: Niemand muss an der Bühne jemanden hereinlassen.
    final mira = await handy(t, ich.gruppe.code, 'Mira'), ole = await handy(t, ich.gruppe.code, 'Ole');
    await bis(t, () => ich.anwesend.length == 2 && mira.wirtIstBuehne && mira.anwesend.isNotEmpty, 'Beide sind drin, und die Handys wissen von der Bühne');
    expect([for (final m in mira.anwesend) m.name], ['Ole'], reason: 'Die Bühne zählt nicht als Person');
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Mira'), findsOneWidget);

    mira.wuensche(RundenKapitel.geruecht);
    await bis(t, () => find.byKey(ValueKey('wunsch-${mira.ich}')).evaluate().isNotEmpty, 'Miras Gesicht hängt am Plakat');

    // Was nur auf Handys geht, reißt die Bühne nicht mit.
    mira.schlageAuf(RundenKapitel.puppenhaus);
    ole.schlageAuf(RundenKapitel.geruecht);
    await bis(t, () => find.byType(Geruechtsaal).evaluate().isNotEmpty, 'Der Vorhang geht auf');
    expect(wo(t), Routes.geruechtrunde);
    expect(ich.kapitel!.id, RundenKapitel.geruecht);
    await bis(t, () => mira.kapitel?.id == RundenKapitel.geruecht && ole.kapitel?.id == RundenKapitel.geruecht, 'Die Handys kommen mit');

    final saal = [for (final r in [mira, ole]) (r, r.verhandle(darf: (_) => true))];
    for (final (r, _) in saal) {
      r.tut('spiel');
    }
    await bis(t, () => ich.imKapitel.length == 2, 'Beide sitzen');
    for (final (r, z) in saal) {
      r.verlasseSaal(z);
      r.tut(null);
    }
    await bis(t, () => wo(t) == Routes.grosseBuehne, 'Sind alle weg, geht auch die Bühne ins Foyer');
    await bis(t, () => find.byType(Foyer).evaluate().isNotEmpty, 'Und dort steht wieder der Code');
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.byType(Geruechtsaal), findsNothing);
    expect(t.takeException(), isNull);
    await zu(t, [mira, ole]);
  });

  testWidgets('Als Bühne zu einer Runde, die am Handy schon offen ist', (t) async {
    final l = await auf(t, Routes.grosseBuehne);
    final chef = (await t.runAsync(() async => Ermittlungsrunde(await Gruppe.oeffnen(relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Mira', const LookDef())), name: 'Mira', look: const LookDef())))!;
    await bis(t, () => knopf('buehne-code').evaluate().isNotEmpty, 'Das Feld steht da');
    await t.ensureVisible(knopf('buehne-code'));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => t.enterText(find.descendant(of: knopf('buehne-code'), matching: find.byType(EditableText)).first, chef.gruppe.code));
    await bis(t, () => chef.gruppe.klopfendeJetzt.isNotEmpty, 'Sie klopft an');
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text(l.saal_klopft.toUpperCase()).evaluate().isNotEmpty || find.text(l.saal_klopft).evaluate().isNotEmpty || find.text(l.gemeinsam_wartet).evaluate().isNotEmpty || find.text(l.gemeinsam_wartet.toUpperCase()).evaluate().isNotEmpty, isTrue);
    await t.runAsync(() async => chef.gruppe.aufnehmen(chef.gruppe.klopfendeJetzt.first.id));
    await bis(t, () => find.byType(Foyer).evaluate().isNotEmpty, 'Drin');
    expect(chef.hatBuehne, isTrue);
    expect(chef.anwesend, isEmpty, reason: 'Sie spielt nicht mit');
    chef.beginne(RundenKapitel.spiel(RundenKapitel.geruecht));
    await bis(t, () => find.byType(Geruechtsaal).evaluate().isNotEmpty, 'Sie geht mit');
    await zu(t, [chef]);
  });

  testWidgets('Am Handy führt der große Knopf zum Treffpunkt, nicht auf die Bühne', (t) async {
    await auf(t, Routes.grosseBuehne, groesse: const Size(390, 844));
    await bis(t, () => knopf('buehne-mitspielen').evaluate().isNotEmpty, 'Der Knopf steht da');
    await t.pump(const Duration(seconds: 1));
    await t.tap(knopf('buehne-mitspielen'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(wo(t), Routes.gemeinsam);
    await zu(t, const []);
  });

  test('Die Adresse ist kurz genug zum Abtippen', () {
    for (final seite in ['https://murder-mystery-b.vercel.app/', 'https://murder-mystery-b.vercel.app/#/gemeinsam?raum=ABCDEF', 'https://murder-mystery-b.vercel.app/?x=1#/buehne']) {
      expect(buehnenAdresse(Uri.parse(seite)), 'murder-mystery-b.vercel.app/#/buehne', reason: seite);
    }
  });
}
