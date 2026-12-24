import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/teilen.dart';
import 'package:mordakte/puppenhaus/code.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/puppenhaus/nacht.dart';
import 'package:mordakte/puppenhaus/planer_seite.dart';
import 'package:mordakte/puppenhaus/puppenhaus_seite.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../schriften.dart';

void main() {
  late Puppenwelt welt;
  setUpAll(ladeSchriften);

  Future<MetaStore> zeige(WidgetTester t, Widget seite, {MetaStore? stand}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = stand ?? MetaStore.memory();
    welt = (await t.runAsync(Puppenwelt.laden))!;
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
    ));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(seconds: 1));
    return meta;
  }

  Future<void> tippe(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await t.ensureVisible(f);
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(f, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Erste Nacht lösen: falsch zeigen, Beweis sehen, richtig zeigen, Sterne behalten', (t) async {
    final meta = await zeige(t, const PuppenhausSeite(zurueck: '/'));
    final n = welt.nacht(welt.haeuser.first.naechte.first)!, falsch = n.dieb == 0 ? 1 : 0;
    await tippe(t, 'nacht-0');
    // Alle Puppen an ihren Platz: Tippt man mit einer Puppe in der Hand auf eine andere, geht sie in deren Zimmer.
    for (var z = 0; z < Haus.zeiten; z++) {
      await tippe(t, 'uhr-$z');
      for (var p = 0; p < n.puppen; p++) {
        await tippe(t, 'puppe-$p');
        await tippe(t, 'zimmer-${n.wege[p][z]}');
      }
    }
    // Wer alles richtig hinstellt, sieht genau einen Satz rot: die Lüge.
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
    await tippe(t, 'phaus-wer');
    await tippe(t, 'dieb-$falsch');
    expect(find.textContaining('kann es nicht gewesen sein'), findsOneWidget);
    expect(meta.naechte, isEmpty);
    await tippe(t, 'phaus-weiter');
    await tippe(t, 'phaus-wer');
    await tippe(t, 'dieb-${n.dieb}');
    await t.pump(const Duration(seconds: 6));
    expect(meta.naechte, {'villa.0': 2});
    await tippe(t, 'phaus-naechste');
    expect(find.text('Nacht 2'), findsOneWidget);
  });

  testWidgets('Eine geschickte Nacht öffnet sich gleich, eine kaputte sagt es', (t) async {
    await zeige(t, const PuppenhausSeite(code: 'kaputt', zurueck: '/'));
    expect(find.byKey(const ValueKey('phaus-planen')), findsOneWidget);
    expect(find.text(L.of(t.element(find.byType(RollFlaeche).first)).phaus_kaputt), findsOneWidget);
    await zeige(t, PuppenhausSeite(key: UniqueKey(), code: welt.haeuser[3].naechte[2], zurueck: '/'));
    expect(find.byKey(const ValueKey('phaus-wer')), findsOneWidget);
  });

  testWidgets('Selbst planen: durchs Haus gehen, Ausrede wählen, Nacht mit genau einer Lösung', (t) async {
    Nacht? probe;
    late Widget seite;
    await zeige(t, const SizedBox());
    seite = PlanerSeite(welt: welt, saat: 4, onProbe: (n) => probe = n, onZu: () {});
    await zeige(t, seite);
    await tippe(t, 'haus-theater');
    for (final r in [3, 5, 4]) {
      await tippe(t, 'zimmer-$r');
    }
    await tippe(t, 'zimmer-1');
    await tippe(t, 'plan-probe');
    expect(probe, isNotNull);
    final n = welt.nacht(Nachtcode.schreibe(probe!));
    expect(n?.wege[n.dieb].sublist(1), [3, 5, 4]);
  });

  testWidgets('Beim Planen heißt ein Tipp auf die eigene Puppe: hier bleiben', (t) async {
    await zeige(t, PlanerSeite(welt: welt, saat: 12, onZu: () {}));
    await tippe(t, 'haus-theater');
    expect(find.text('Um neun: Wohin gehst du?'), findsOneWidget);
    await t.tap(find.text('Cora'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Um zehn: Wohin gehst du?'), findsOneWidget);
  });

  testWidgets('Sieben Tage hintereinander geben ein Abzeichen, und es bleibt auch nach einer Lücke', (t) async {
    Nachtkalender.uhr = () => DateTime(2027, 1, 10);
    addTearDown(() => Nachtkalender.uhr = DateTime.now);
    final stand = MetaStore.memory();
    for (var tag = 4; tag < 10; tag++) {
      stand.merkeNacht(Nachtkalender.kennung(DateTime(2027, 1, tag)), 2);
    }
    await zeige(t, const PuppenhausSeite(zurueck: '/', tag: 'heute'), stand: stand);
    await tippe(t, 'phaus-wer');
    await tippe(t, 'dieb-${welt.nachtVom(DateTime(2027, 1, 10))!.dieb}');
    await t.pump(const Duration(seconds: 6));
    expect(find.text('Neues Abzeichen'), findsOneWidget);
    expect(find.text('Lichterkette'), findsOneWidget);
    Nachtkalender.uhr = () => DateTime(2027, 2, 1);
    expect(abzeichenStand(stand, kapitel: const [])[Abzeichen.lichter], (da: 7, von: 7));
    expect(abzeichenStand(stand, kapitel: const [])[Abzeichen.puppen], (da: 7, von: 10));
    expect(abzeichenStand(stand, kapitel: const [])[Abzeichen.zimmer], (da: 0, von: 96));
  });

  testWidgets('Die Nacht des Tages: aus dem Link lösen, Serie sehen, Ergebnis verschicken, im Kalender brennt Licht', (t) async {
    Nachtkalender.uhr = () => DateTime(2027, 1, 2, 23, 59);
    addTearDown(() => Nachtkalender.uhr = DateTime.now);
    String? geteilt;
    final vorher = teilenUeber;
    teilenUeber = (p) async {
      geteilt = p.text;
      return const ShareResult('', ShareResultStatus.success);
    };
    addTearDown(() => teilenUeber = vorher);
    final meta = await zeige(t, const PuppenhausSeite(zurueck: '/', tag: '2027-01-02'), stand: MetaStore.memory()..merkeNacht('tag.2027-01-01', 2)..merkeNacht('tag.2026-12-31', 1));
    final n = welt.nachtVom(DateTime(2027, 1, 2))!;
    expect(find.text('2. Januar'), findsOneWidget);
    await tippe(t, 'phaus-wer');
    await tippe(t, 'dieb-${n.dieb}');
    await t.pump(const Duration(seconds: 6));
    expect(meta.naechte['tag.2027-01-02'], 3);
    expect(find.text('3 Nächte in Folge'), findsOneWidget);
    await tippe(t, 'tag-teilen');
    expect(geteilt, allOf(contains('Puppenhaus vom 2. Januar: ★★★'), endsWith('/#/puppenhaus?tag=2027-01-02'), isNot(contains(welt.puppen[n.dieb].name))));
    await tippe(t, 'tag-kalender');
    expect(find.text('Januar 2027'), findsOneWidget);
    expect(find.bySemanticsLabel('2. Januar, 3/3'), findsOneWidget);
    expect(find.bySemanticsLabel('3. Januar, noch zu'), findsOneWidget);
    await tippe(t, 'monat-zurueck');
    expect(find.bySemanticsLabel('31. Dezember, 1/3'), findsOneWidget);
    await tippe(t, 'tag-30');
    expect(find.text('30. Dezember'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });
}
