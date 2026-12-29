// „Hotel Sonderbar“ über echte Tipper: ein Zimmer allein, eine Nacht bis zum Tee und eine Runde mit Portier.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/hotel/hotel_seite.dart';
import 'package:mordakte/hotel/nachtpult.dart';
import 'package:mordakte/hotel/portierpult.dart';
import 'package:mordakte/hotel/stand.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';
import 'hotel_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final vorrat = hotelvorrat();

  Future<void> zeige(WidgetTester t, MetaStore meta, {bool runde = false, Size groesse = const Size(360, 640)}) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: L.localizationsDelegates,
          home: HotelSeite(key: UniqueKey(), zurueck: '/', runde: runde, vorrat: vorrat),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> tippe(WidgetTester t, String key) async {
    final ziel = find.byKey(ValueKey(key));
    // Weiter unten in einer Liste gibt es den Knopf erst, wenn man hinrollt.
    if (ziel.evaluate().isEmpty) await t.scrollUntilVisible(ziel, 120, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(ziel);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(ziel);
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  testWidgets('Ein Zimmer: fragen, hinaus und wieder herein, falsch raten, richtig raten', (t) async {
    final meta = MetaStore.memory();
    await zeige(t, meta);
    await tippe(t, 'hotel-weiter');
    NachtpultState pult() => t.state(find.byType(Nachtpult));
    final z = vorrat.zimmer.first;
    expect(find.text(z.raetsel), findsOneWidget);
    // Die erste Frage ist ein Nein mit einer Bemerkung.
    await tippe(t, 'hotel-frage-0');
    expect(find.textContaining(z.fragen.first.dazu!, findRichText: true), findsWidgets);
    // Unter einem anderen Thema steckt der erste Fund.
    await tippe(t, 'hotel-thema-1');
    await tippe(t, 'hotel-frage-5');
    expect(pult().g.funde, {0});
    expect(find.textContaining(z.funde.first, findRichText: true), findsWidgets);

    // Hinaus, und das Gespräch wartet am Brett.
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('hotel-brett')), findsOneWidget);
    expect(meta.hotel.angefangen, 1);
    await tippe(t, 'hotel-weiter');
    expect(pult().g.gefragt, [0, 5]);

    // Erst daneben, dann richtig.
    await tippe(t, 'hotel-weiss');
    await tippe(t, 'hotel-erklaerung-2');
    await tippe(t, 'hotel-sagen');
    expect(find.textContaining(z.falsch[1].antwort, findRichText: true), findsWidgets);
    await tippe(t, 'hotel-erklaerung-0');
    await tippe(t, 'hotel-sagen');
    expect(find.textContaining(z.loesung, findRichText: true), findsWidgets);
    expect((meta.hotel.sterne(1), meta.hotel.angefangen), (2, null));
    await tippe(t, 'hotel-naechstes');
    expect(pult().g.zimmer.nummer, 2);
  });

  testWidgets('Nach neun Zimmern gibt es Tee, der letzte Haken bleibt bis zum vierten zu', (t) async {
    final meta = MetaStore.memory();
    for (var nr = 1; nr <= 8; nr++) {
      meta.hotel.merke(nr, 3);
    }
    await zeige(t, meta);
    HotelSeiteState seite() => t.state(find.byType(HotelSeite));
    seite().nimm(Hotelstand.letzter);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(Nachtpult), findsNothing);

    await tippe(t, 'hotel-weiter');
    await tippe(t, 'hotel-weiss');
    await tippe(t, 'hotel-erklaerung-0');
    await tippe(t, 'hotel-sagen');
    await tippe(t, 'hotel-tee');
    final kapitel = vorrat.nacht.first;
    expect(find.text(kapitel.absaetze.first), findsOneWidget);
    for (var i = 0; i < kapitel.absaetze.length; i++) {
      await tippe(t, 'hotel-tee-weiter');
    }
    expect(meta.hotel.tees, {0});
    expect(find.byKey(const ValueKey('hotel-brett')), findsOneWidget);
  });

  testWidgets('In der Runde: Der Portier wählt, antwortet, hakt ab und gibt das Gerät weiter', (t) async {
    final meta = MetaStore.memory();
    await zeige(t, meta, runde: true);
    await tippe(t, 'hotel-runde-los');
    PortierpultState pult() => t.state(find.byType(Portierpult));
    final vorher = [...pult().auswahl];
    expect(vorher.toSet().length, 3);
    await tippe(t, 'hotel-andere');
    final nr = pult().auswahl.first, z = vorrat.zimmer[nr - 1];
    await tippe(t, 'hotel-wahl-$nr');
    expect(find.text(z.raetsel), findsOneWidget);
    // Die Auflösung liegt verdeckt da.
    expect(find.text(z.loesung), findsNothing);
    await tippe(t, 'hotel-aufloesung');
    expect(find.text(z.loesung), findsOneWidget);
    for (final a in const [Antwort.nein, Antwort.egal, Antwort.ja]) {
      await tippe(t, 'hotel-antwort-${a.name}');
    }
    await tippe(t, 'hotel-fund-0');
    await tippe(t, 'hotel-wink-vor');
    expect(find.text(z.winke.first), findsOneWidget);
    await tippe(t, 'hotel-geloest');
    expect(find.text('Gelöst mit 3 Fragen'.toUpperCase()).evaluate().length + find.text('Gelöst mit 3 Fragen').evaluate().length, greaterThan(0));
    expect((meta.hotel.erzaehlt(nr), meta.hotel.sterne(nr)), (true, 0));
    await tippe(t, 'hotel-naechster-portier');
    expect(pult().auswahl.contains(nr), isFalse);
    await tippe(t, 'hotel-wahl-${pult().auswahl.last}');
    await tippe(t, 'hotel-aufgeben');
    meta.stammrunde.merkeHeute(rundentag, [for (final n in ['Mia', 'Ben']) (name: n, look: const LookDef())]);
    await tippe(t, 'hotel-runde-schluss');
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.geschafft), ('hotel', true), reason: 'wer heute im Hinterzimmer sitzt, war dabei');
    // Beide Geschichten stehen auf der Liste der Nacht.
    expect(find.byType(Nachtliste), findsOneWidget);
    expect(meta.hotel.bekannte, 2);
  });
}
