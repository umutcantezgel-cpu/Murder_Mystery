import 'package:flutter/material.dart' hide Route;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/passagiere/passagiere_seite.dart';
import 'package:mordakte/passagiere/reise.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import '../party_widgets/hilfe.dart';
import 'passagier_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  Future<MetaStore> auf(WidgetTester t, {String spr = 'de', Size groesse = const Size(390, 844), MetaStore? m, DateTime? tag}) async {
    sprache.value = spr;
    addTearDown(() => sprache.value = 'de');
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = m ?? MetaStore.memory();
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(
          key: UniqueKey(),
          theme: buildMordakteTheme(),
          locale: Locale(spr),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: PassagiereSeite(zurueck: '/', vorrat: passagiervorrat(spr), tag: tag),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    return meta;
  }

  PassagiereSeiteState seite(WidgetTester t) => t.state(find.byType(PassagiereSeite));
  bool da(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> tippe(WidgetTester t, String key) async {
    final f = find.byKey(ValueKey(key));
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  /// Von der Seekarte bis zum nächsten Morgen, alles über die Knöpfe.
  Future<void> einTag(WidgetTester t) async {
    final r = seite(t).reise!;
    await tippe(t, 'pass-stelle-${r.moeglich.last}');
    await tippe(t, 'pass-kurs');
    for (final k in const ['pass-wahl-0', 'pass-wahl-1', 'pass-kombuese-0', 'pass-post']) {
      if (da(k) && r.getan == null) await tippe(t, k);
    }
    if (da('pass-kaffee')) {
      await tippe(t, 'pass-kaffee');
      if (da('pass-vorspann-zu')) await tippe(t, 'pass-vorspann-zu');
      final a = seite(t).abend!;
      while (a.sicher() == null && a.hoerZu()) {}
      a.waehle(a.sicher());
      await t.pump(const Duration(milliseconds: 500));
      await tippe(t, 'pass-karte');
      await tippe(t, 'pass-karte-weiter');
      expect(r.getan, 1);
    }
    await tippe(t, 'pass-zu-tisch');
    if (da('pass-vorspann-zu')) await tippe(t, 'pass-vorspann-zu');
    while (!seite(t).abend!.fertig) {
      final a = seite(t).abend!;
      while (a.sicher() == null && a.hoerZu()) {}
      a.waehle(a.sicher());
      await t.pump(const Duration(milliseconds: 500));
      await tippe(t, 'pass-karte');
      await tippe(t, da('pass-heuer') ? 'pass-heuer' : 'pass-kombuese');
    }
    await tippe(t, 'pass-morgen');
  }

  for (final (spr, groesse) in const [('de', Size(390, 844)), ('en', Size(360, 640)), ('de', Size(1440, 900))]) {
    testWidgets('Die erste Überfahrt von Passau bis Belgrad, $spr, ${groesse.width.round()} breit', (t) async {
      final m = await auf(t, spr: spr, groesse: groesse);
      await tippe(t, 'pass-ablegen');
      final r = seite(t).reise!;
      await einTag(t);
      // Dazwischen weggelegt: Es geht an derselben Stelle weiter.
      await auf(t, spr: spr, groesse: groesse, m: m);
      expect(seite(t).reise!.tag, 1);
      expect(seite(t).reise!.saat, r.saat);
      await tippe(t, 'pass-weiterfahren');
      await einTag(t);
      await einTag(t);
      expect(m.passagiere.angekommen(Route.donau), isTrue);
      expect(m.passagiere.reise, isNull);
      expect(m.passagiere.kartei.length, greaterThanOrEqualTo(3));
      await tippe(t, 'pass-ende-logbuch');
      expect(m.passagiere.gelesen, 1);
    });
  }

  testWidgets('Wer immer falsch fragt, landet in der Kombüse, und der Tisch des Tages zählt trotzdem', (t) async {
    final tag = DateTime(2026, 12, 29), m = await auf(t, tag: tag);
    await tippe(t, 'pass-vorspann-zu');
    final a = seite(t).abend!;
    for (var i = 0; i < 3; i++) {
      a.waehle([for (var p = 0; p < a.n; p++) if (!a.tisch.blinde.contains(p) && !a.stand.mitKarte.contains(p)) p].first);
      await t.pump(const Duration(milliseconds: 500));
      await tippe(t, 'pass-karte');
      await tippe(t, 'pass-karte-weiter');
    }
    expect(da('pass-danach'), isTrue);
    expect(m.passagiere.tag('2026-12-29'), 0);
    await tippe(t, 'pass-tag-nochmal');
    expect(seite(t).abend!.stand.mitKarte, isEmpty);
    expect(seite(t).abend!.tisch.leute, a.tisch.leute);
  });
}
