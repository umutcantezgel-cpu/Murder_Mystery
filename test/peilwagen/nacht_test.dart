import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/peilwagen/fahrt.dart';
import 'package:mordakte/peilwagen/karte.dart';
import 'package:mordakte/peilwagen/lose.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/peilwagen/nacht_seite.dart';
import 'package:mordakte/peilwagen/stadt.dart';
import 'package:provider/provider.dart';

import '../schriften.dart';

String _hole(String n) => File('content/peilwagen/$n.txt').readAsStringSync();
final buch = Peilbuch.lies(_hole('stadt'), _hole('besetzung'), [for (var i = 1; i <= Peilbuch.zahl; i++) _hole(Peilbuch.datei(i))], _hole('kurz'), _hole('immer'), _hole('jagd'));

/// Spielt eine Nacht über die echten Knöpfe, vom Einsteigen bis zum Heimfahren.
class Beifahrer {
  Beifahrer(this.t);
  final WidgetTester t;

  Finder _knopf(String k) => find.byKey(ValueKey(k));
  bool _da(String k) => _knopf(k).evaluate().isNotEmpty;
  Future<void> _druecke(String k) async {
    await t.ensureVisible(_knopf(k).first);
    await t.tap(_knopf(k).first);
    await t.pump(const Duration(milliseconds: 60));
  }

  Karte get _karte => t.widget<Karte>(find.byType(Karte));

  Future<void> _nach(Ziel z) async {
    _karte.onZiel!(z);
    await t.pump();
    await _druecke('peil-tat');
  }

  Future<void> _peile(double grad) async {
    _karte.fahrt.stelle(grad);
    await t.pump();
    await _druecke('peil-strich');
  }

  Future<void> _fahre(Nacht n) async {
    final f = _karte.fahrt, stadt = f.stadt;
    if (f.freund case final x?) return _peile(richtung(f.standort, stadt.zeichen[x.zeichen]!.ort));
    final s = n.gesucht.firstWhere((s) => !f.gefunden.contains(s.id)), haeuser = stadt.haeuser;
    if (n.freunde.isNotEmpty) return _nach(HausZiel(haeuser[s.spur.last.haus]!));
    if (!n.tuer) {
      // Drei Abende, je ein Strich.
      if (!f.aufSendung) {
        final ecken = [for (final e in stadt.ecken.values) if ((e.ort - f.ortVon(s)).distance > 20) e]..sort((a, b) => a.id.compareTo(b.id));
        await _nach(EckenZiel(ecken[(f.abend * 9) % ecken.length]));
        await _druecke('peil-strich');
      }
      return _peile(f.richtungVon(s));
    }
    if (f.welle != null) f.stelleWelle(n.suchen!.toDouble());
    if (n.erst != null && !f.erstGehoert) {
      final erst = n.sender.firstWhere((x) => x.id == n.erst);
      final gut = [for (final e in stadt.ecken.values) if (abstand(richtung(e.ort, f.ortVon(s)), richtung(e.ort, f.ortVon(erst))) > 40) e]..sort((a, b) => f.minutenNach(a.id) - f.minutenNach(b.id));
      if (gut.first.id != f.ecke.id) await _nach(EckenZiel(gut.first));
      f.stelle(f.richtungVon(s));
      expect(f.hoertErst, isTrue);
      await t.pump(const Duration(seconds: 4));
      return;
    }
    final (a, b) = Loesung.alle(stadt, n, s).first.ecken;
    for (final e in f.minutenNach(b) < f.minutenNach(a) && !s.wandert ? [b, a] : [a, b]) {
      if (e != f.ecke.id) await _nach(EckenZiel(stadt.ecken[e]!));
      await _peile(f.richtungVon(s));
    }
    // Wer wandert, ist nur für eine Weile dort.
    final haus = n.nurEnde ? s.spur.last.haus : s.hausBei(f.minute + f.minutenNach(stadt.eckeBei(f.ortVon(s)).id) + Fahrt.laeutDauer);
    await _nach(HausZiel(haeuser[haus]!));
  }

  Future<void> spiele(Nacht n) async {
    for (var i = 0; i < 160 && !_da('peil-heim'); i++) {
      if (_da('peil-skip')) {
        await _druecke('peil-skip');
      } else if (_da('peil-weiter')) {
        await _druecke('peil-weiter');
      } else if (_da('urteil-genehmigt')) {
        await _druecke('urteil-genehmigt');
      } else if (_da('peil-morgen')) {
        await _druecke('peil-morgen');
      } else if (find.byType(Karte).evaluate().isNotEmpty) {
        await _fahre(n);
      }
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(_knopf('peil-heim'), findsOneWidget, reason: 'Die Nacht hört nicht auf.');
  }
}

void main() {
  setUpAll(ladeSchriften);

  const groessen = [Size(390, 844), Size(1280, 720), Size(844, 390), Size(360, 640), Size(1920, 1080)];
  for (final n in buch.naechte) {
    testWidgets('Nacht ${n.nr}, ${n.name.de}: über die Knöpfe bis nach Hause', (t) async {
      t.view
        ..physicalSize = groessen[n.nr % groessen.length]
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final meta = MetaStore.memory();
      var fertig = 0;
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: NachtSeite(buch: buch, nacht: n, stimme: Kapitelstimme.stumm('peilwagen'), kennung: 'nacht.${Peilbuch.datei(n.nr)}', onFertig: () => fertig++, onZu: () {}),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 60));
      await Beifahrer(t).spiele(n);
      expect(fertig, 1);
      expect(meta.peilungen['nacht.${Peilbuch.datei(n.nr)}'], greaterThanOrEqualTo(3));
      expect(meta.peilurteile.values, n.wahl ? ['genehmigt'] : isEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }
}
