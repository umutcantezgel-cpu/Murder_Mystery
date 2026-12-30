// Der Fehdehandschuh als Seite: ein ganzes Duell zwischen zwei Geräten, der Fechtclub bis zum letzten Handschuh und was mit
// kaputten, alten und verliehenen Links geschieht.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/handschuh/duell.dart';
import 'package:mordakte/handschuh/handschuh_seite.dart';
import 'package:mordakte/handschuh/spiel.dart';
import 'package:mordakte/handschuh/stand.dart';
import 'package:mordakte/handschuh/teile.dart';
import 'package:mordakte/handschuh/vorrat.dart';
import 'package:mordakte/handschuh/waffe.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/teilen.dart' show teilenUeber;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';

void main() {
  late Handschuhvorrat v;
  late Butlervorrat b;
  late Werkstatt w;
  setUpAll(() async {
    await echteSchriften();
    (v, b, w) = await (Handschuhvorrat.laden('de'), Butlervorrat.laden('de'), Werkstatt.laden('de')).wait;
  });
  // ignore: invalid_use_of_visible_for_testing_member
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final pc = TargetPlatformVariant.only(TargetPlatform.windows), l = lookupL(const Locale('de'));

  HandschuhSeiteState seite(WidgetTester t) => t.state<HandschuhSeiteState>(find.byType(HandschuhSeite));
  Finder knopf(String key) => find.byKey(ValueKey(key));

  Future<void> warte(WidgetTester t, [int mal = 8]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> tippe(WidgetTester t, String key) async {
    await t.ensureVisible(knopf(key));
    await t.tap(knopf(key));
    await warte(t);
  }

  /// Was zuletzt in die Zwischenablage kam.
  String ablage = '';
  void hoereZu(WidgetTester t) {
    final vorher = teilenUeber;
    teilenUeber = (_) async => throw TypeError();
    addTearDown(() => teilenUeber = vorher);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (m) async {
      if (m.method == 'Clipboard.setData') ablage = (m.arguments as Map)['text'] as String;
      if (m.method == 'Clipboard.getData') return {'text': ablage};
      return null;
    });
  }

  Future<void> auf(WidgetTester t, MetaStore m, {String? post, bool club = false, int saat = 3}) async {
    t.view.physicalSize = const Size(1440, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: m,
        child: MaterialApp(
          key: UniqueKey(),
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: HandschuhSeite(zurueck: '/', post: post, club: club, vorrat: v, butler: b, werkstatt: w, saat: saat),
        ),
      ),
    );
    await warte(t);
  }

  MetaStore geraet(String name) => MetaStore.memory()..name = name;

  /// Wählt, wenn nötig, eine Waffe und schlägt mit [punkte] zu.
  Future<void> spiele(WidgetTester t, int punkte, math.Random z) async {
    if (seite(t).wo == HandschuhWo.koffer) await tippe(t, 'hand-waffe-${seite(t).duell!.duell.uebrig.first.name}');
    expect(seite(t).wo, HandschuhWo.vor);
    await tippe(t, 'hand-los');
    expect(find.byType(Waffengang), findsOneWidget);
    final r = seite(t).duell!.duell.offen!;
    seite(t).schlag(r.waffe.ausgedacht(r.saat, punkte, z));
    await warte(t, 16);
    expect(seite(t).wo, HandschuhWo.nach);
  }

  testWidgets('Ein ganzes Duell fliegt zwischen zwei Geräten hin und her', variant: pc, (t) async {
    hoereZu(t);
    final kim = geraet('Kim'), mira = geraet('Mira'), z = math.Random(6);
    await auf(t, kim);
    await tippe(t, 'hand-fordern');
    var dran = kim, zuege = 0;
    // Kim spielt immer besser. Nach drei Fingern ist es vorbei.
    while (true) {
      zuege++;
      // Wer eine Runde beendet, eröffnet gleich die nächste.
      for (var i = 0; i < 2 && (seite(t).wo == HandschuhWo.koffer || seite(t).wo == HandschuhWo.vor); i++) {
        await spiele(t, dran == kim ? 95 : 30, z);
        await tippe(t, 'hand-weiter');
      }
      expect(seite(t).wo, HandschuhWo.wurf);
      await tippe(t, 'hand-wirf');
      await warte(t, 12);
      expect(seite(t).duell!.geworfen, isTrue);
      final code = Duell.codeIn(ablage)!, vorbei = Duell.lies(code).vorbei;
      expect(ablage, contains(vorbei ? 'Kim gegen Mira, 3 zu 0' : (dran == kim ? 'Kim' : 'Mira')));
      // Der eigene Link führt nur zum Duell zurück.
      await auf(t, dran, post: code);
      expect(seite(t).wo, HandschuhWo.duell);
      dran = dran == kim ? mira : kim;
      await auf(t, dran, post: code);
      expect(seite(t).wo, HandschuhWo.ankunft);
      await tippe(t, 'hand-aufheben');
      if (vorbei) break;
    }
    expect(zuege, 4);
    expect(seite(t).wo, HandschuhWo.duell);
    for (final (m, ich) in [(kim, true), (mira, false)]) {
      final st = m.handschuh, f = st.feinde.single;
      expect((st.duelle.length, st.wartend, st.freunde, st.gewonnen), (1, 0, 1, ich ? 1 : 0));
      expect(f, (ich ? 'Mira' : 'Kim', (siege: ich ? 1 : 0, pleiten: ich ? 0 : 1, remis: 0)));
      expect(abzeichenStand(m, kapitel: const [])[Abzeichen.klatsch], (da: 1, von: 1));
    }
  });

  testWidgets('Eine richtige Runde, vom Koffer bis zum Ergebnis', variant: pc, (t) async {
    final kim = geraet('Kim');
    await auf(t, kim);
    await tippe(t, 'hand-fordern');
    await tippe(t, 'hand-waffe-uhr');
    // Noch nicht angefangen: Die Waffe darf zurück in den Koffer.
    expect(kim.handschuh.duelle, isEmpty);
    await tippe(t, 'hand-los');
    t.state<WaffengangState>(find.byType(Waffengang)).gib(-240);
    await t.pump(Waffengang.pause);
    await warte(t);
    expect(seite(t).wo, HandschuhWo.nach);
    expect(seite(t).duell!.duell.runden.single.werte, (-240, null));
    expect(kim.handschuh.duelle.single.wirfbar, isTrue);
  });

  testWidgets('Zweimal weglaufen kostet den Finger', variant: pc, (t) async {
    final kim = geraet('Kim');
    await auf(t, kim);
    await tippe(t, 'hand-fordern');
    await tippe(t, 'hand-waffe-lampe');
    for (var i = 1; i <= Hausduell.anlaeufe; i++) {
      await tippe(t, 'hand-los');
      await t.tap(find.byIcon(Icons.close_rounded).first);
      await warte(t);
      expect(kim.handschuh.duelle.single.anlauf, i);
    }
    expect(knopf('hand-los'), findsNothing);
    await tippe(t, 'hand-aufgeben');
    expect(seite(t).duell!.duell.runden.single.werte.$1, Duellrunde.weg);
  });

  testWidgets('Wer den Handschuh in eine Gruppe wirft, ficht mit jedem einzeln', variant: pc, (t) async {
    final z = math.Random(2), kim = geraet('Kim');
    final d = Duell(nummer: Duell.neueNummer(z), a: Fechter.aus('Kim', kim.loadout)).waehle(Waffe.lampe, 5).schlage(0, 3000);
    kim.handschuh.leg(Hausduell(duell: d, ich: 0, geworfen: true));
    final antworten = <String>[];
    for (final name in ['Mira', 'Ole']) {
      final m = geraet(name);
      await auf(t, m, post: d.code, saat: name.length);
      expect(seite(t).wo, HandschuhWo.ankunft);
      expect(m.handschuh.duelle.single.ich, 1);
      // Derselbe Link noch einmal: kein zweites Duell.
      await auf(t, m, post: d.code, saat: 99);
      expect((m.handschuh.duelle.length, seite(t).wo), (1, HandschuhWo.duell));
      antworten.add(m.handschuh.duelle.single.duell.schlage(1, 5000).waehle(Waffe.etui, 8).schlage(1, 6000).code);
    }
    for (final a in antworten) {
      await auf(t, kim, post: a);
      expect((seite(t).wo, seite(t).duell!.ich), (HandschuhWo.ankunft, 0));
    }
    expect({for (final x in kim.handschuh.duelle) x.duell.b!.name}, {'Mira', 'Ole'});
    expect(kim.handschuh.wartend, 2);
  });

  testWidgets('Kaputte und fremde Links', variant: pc, (t) async {
    final m = geraet('Kim');
    await auf(t, m, post: 'AAAAAAAAAAAAAAAA');
    expect(find.text(l.hand_kaputt_text), findsOneWidget);
    // Ein fertiges Duell von zwei anderen darf man sich ansehen, es zählt aber nicht.
    var d = Duell(nummer: 7001, a: Fechter.aus('Mira', m.loadout), b: Fechter.aus('Ole', m.loadout));
    for (final w in [Waffe.lampe, Waffe.etui, Waffe.klatsche]) {
      d = d.waehle(w, 4);
      d = d.schlage(d.dran!, d.dran == 0 ? 30 : 90);
      d = d.schlage(d.dran!, d.dran == 0 ? 30 : 90);
    }
    expect(d.vorbei, isTrue);
    await auf(t, m, post: d.code);
    await tippe(t, 'hand-aufheben');
    expect((m.handschuh.duelle.length, m.handschuh.fertig), (0, 0));
    expect(knopf('hand-selbst'), findsOneWidget);

    hoereZu(t);
    ablage = 'Klatsch! https://mordakte.example/#/handschuh?h=${Duell(nummer: 9000, a: Fechter.aus('Ole', m.loadout)).waehle(Waffe.lampe, 5).schlage(0, 3000).code}';
    await auf(t, m);
    await tippe(t, 'hand-einloesen');
    await tippe(t, 'hand-einfuegen');
    expect(seite(t).wo, HandschuhWo.ankunft);
    expect(find.text(l.hand_wirft('Ole').toUpperCase()).evaluate().length + find.text(l.hand_wirft('Ole')).evaluate().length, greaterThan(0));
  });

  testWidgets('Der ganze Fechtclub, vom Baron bis zum letzten Paar Handschuhe', variant: pc, (t) async {
    final m = geraet('Kim'), z = math.Random(9);
    await auf(t, m, club: true);
    Future<void> besiege() async {
      await tippe(t, 'hand-planche');
      for (var i = 0; i < 5 && seite(t).wo != HandschuhWo.duell; i++) {
        await spiele(t, 100, z);
        await tippe(t, 'hand-weiter');
      }
      expect(seite(t).duell!.vorbei, isTrue);
    }

    for (final g in v.club.take(11)) {
      await tippe(t, 'hand-naechster');
      expect(find.byKey(ValueKey('hand-gegner-seite-${g.id}')), findsOneWidget);
      // Selbst wer alles kann, verliert gegen Glückstreffer. Dann noch einmal.
      for (var i = 0; i < 6 && m.handschuh.besiegt(g.id) == 0; i++) {
        if (i > 0) {
          await tippe(t, 'hand-zum-club');
          await tippe(t, 'hand-naechster');
        }
        await besiege();
      }
      await tippe(t, 'hand-zum-brief');
      expect(find.text(g.wort('fund')), findsOneWidget);
      await tippe(t, 'hand-brief-zu');
    }
    expect(knopf('hand-naechster'), findsNothing);
    await tippe(t, 'hand-verdacht');
    await tippe(t, 'hand-verdaechtig-zwist');
    await tippe(t, 'hand-beschuldigen');
    expect(find.text(v.club.first.wort('nein')), findsOneWidget);
    await tippe(t, 'hand-verdaechtig-${v.meisterin.id}');
    await tippe(t, 'hand-beschuldigen');
    expect((seite(t).wo, m.handschuh.geloest), (HandschuhWo.geloest, true));
    await tippe(t, 'hand-geschichte-weiter');
    for (var i = 0; i < 6 && m.handschuh.besiegt(v.meisterin.id) == 0; i++) {
      if (i > 0) {
        await tippe(t, 'hand-zum-club');
        await tippe(t, 'hand-naechster');
      }
      await besiege();
    }
    await tippe(t, 'hand-zum-ende');
    expect(seite(t).wo, HandschuhWo.ende);
    await tippe(t, 'hand-geschichte-weiter');
    expect(seite(t).wo, HandschuhWo.club);
    expect(abzeichenStand(m, kapitel: const [])[Abzeichen.satisfaktion], (da: 12, von: 12));
    expect(m.handschuh.freunde, 0);
  });

  testWidgets('Der Handschuh fliegt auch mit dem Finger', variant: TargetPlatformVariant.only(TargetPlatform.windows), (t) async {
    hoereZu(t);
    ablage = '';
    final kim = geraet('Kim');
    await auf(t, kim);
    await tippe(t, 'hand-fordern');
    await spiele(t, 80, math.Random(1));
    await tippe(t, 'hand-weiter');
    await t.drag(find.byType(Wurfplatz), const Offset(0, -30));
    await warte(t);
    expect(seite(t).wo, HandschuhWo.wurf);
    await t.drag(find.byType(Wurfplatz), const Offset(0, -160));
    await warte(t, 12);
    expect((seite(t).wo, Duell.codeIn(ablage) != null), (HandschuhWo.duell, true));
  });
}
