import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/altstadt/boule.dart';
import 'package:mordakte/altstadt/kanal.dart';
import 'package:mordakte/altstadt/schach.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/altstadt/stadt.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/beschattung/auftrag.dart';
import 'package:mordakte/beschattung/uebersicht.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hilfe.dart';

/// Ein Stand, bei dem man alle kennt und schon [faelle] kleine Fälle gelöst hat.
Stadtstand bekannterStand(Stadt stadt, {required int faelle, int tag = 6, int zeit = 0}) => Stadtstand()
  ..tag = tag
  ..zeit = zeit
  ..erledigt.addAll([for (final g in stadt.gefallen.take(12)) g.id])
  ..gehoert.addAll([for (final m in stadt.leute.values) for (final p in m.geschichten.take(2)) p.id])
  ..merker.addAll([for (final w in stadt.leute.keys) 'kennt_$w'])
  ..geloest.addAll([for (final (i, v) in stadt.vorfaelle.values.take(faelle).indexed) (vorfall: v.id, taeter: stadt.steckbriefe.keys.elementAt(i * 5 % 28), sterne: 3 - i % 3)]);

/// Die Altstadt auf ihrer echten Seite, so weit gespielt wie [stand].
class Altstadtprobe {
  Altstadtprobe._(this.t, this.meta, this.wege);
  final WidgetTester t;
  final MetaStore meta;
  final GoRouter wege;

  AltstadtSeiteState get seite => t.state(find.byType(AltstadtSeite));

  static Future<Altstadtprobe> oeffne(WidgetTester t, {Stadtstand? stand, GlobalKey? rahmen, String ab = '/altstadt', String sprache = 'de', bool auftraege = true, bool tastatur = false}) async {
    SharedPreferences.setMockInitialValues({});
    final meta = (await t.runAsync(MetaStore.load))!;
    if (stand != null) meta.sichereAltstadt(stand.toJson());
    if (auftraege) {
      for (final id in alleAuftraege()) {
        meta.bucheBeschattung(id, sterne: 7);
      }
    }
    final wege = GoRouter(
      initialLocation: ab,
      routes: [
        GoRoute(path: '/beschattungen', builder: (_, _) => const BeschattungenSeite()),
        GoRoute(path: '/altstadt', builder: (_, _) => const AltstadtSeite()),
      ],
    );
    rootBundle.clear();
    Beschattungen.vergiss();
    Stadt.vergiss();
    Schachheft.vergiss();
    Kanal.vergiss();
    Bouleheft.vergiss();
    await t.pumpWidget(
      RepaintBoundary(
        key: rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            locale: Locale(sprache),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            theme: buildMordakteTheme(),
            routerConfig: wege,
            builder: tastatur ? (_, seite) => Tastatur(zurueck: wege.routerDelegate.popRoute, child: seite!) : null,
          ),
        ),
      ),
    );
    return Altstadtprobe._(t, meta, wege);
  }

  Future<void> warte([int n = 5]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> warteAuf(Finder f) async {
    for (var i = 0; i < 100 && f.evaluate().isEmpty; i++) {
      await warte(1);
    }
    expect(f, findsWidgets);
  }

  Future<void> tippe(String schluessel) async {
    final f = find.byKey(ValueKey(schluessel));
    await warteAuf(f);
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 40));
    await t.tap(f.first);
    await warte(3);
  }

  /// Am Morgen vor die Tür.
  Future<void> hinaus() => tippe('los');

  /// Klickt sich bis zu den Antworten durch oder, wenn es keine gibt, bis zum Ende.
  Future<void> hoereZu() async {
    while (find.byKey(const ValueKey('gespraech-weiter')).evaluate().isNotEmpty) {
      await tippe('gespraech-weiter');
    }
  }

  Future<void> schliesse() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }
}
