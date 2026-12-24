import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/beweishand.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/gericht_seite.dart';
import 'package:mordakte/geschichte/verhandlung.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart' show MKnopf;
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

/// Der beste Zug für den halben Satz, der dran ist: starke Beweise zuerst, dann die, deren Art noch offene Stühle hat.
Ergaenzung _bester(Prozess p) {
  int offen(Ergaenzung a) {
    final art = p.v.mappe.firstWhere((f) => f.id == a.fakt).art;
    return p.v.stuehle.where((s) => s.traut == art && !p.gewonnen.contains(s.id)).length;
  }

  final da = [for (final a in p.satz.antworten) if (p.hand.any((f) => f.id == a.fakt)) a];
  int wert(Ergaenzung a) => offen(a) == 0 ? 0 : (a.stark && offen(a) > 1 ? 20 : 10) + offen(a);
  return (da..sort((a, b) => wert(b) - wert(a))).first;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Ermittlungen alle;
  late List<Vorladung> ladungen;

  MetaStore meta() {
    final m = MetaStore.memory()..name = 'Ben';
    for (final k in alle.kapitel) {
      m.schliesseErmittlung(k, sterne: 2, minuten: 50);
    }
    return m;
  }

  setUpAll(() async {
    alle = await Ermittlungen.verzeichnis();
    ladungen = await Verhandlung.vorladungen();
    // Vor der Uhr der Seitentests laden.
    for (final g in ladungen) {
      await Verhandlung.laden(meta(), g.akte);
      await Ermittlungen.ort(g.akte);
    }
  });
  tearDown(() => sprache.value = 'de');

  test('Jede Verhandlung lässt sich in beiden Sprachen gewinnen, auch ohne Funde vom Rand', () async {
    expect(ladungen, isNotEmpty);
    for (final sp in const ['de', 'en']) {
      sprache.value = sp;
      for (final g in ladungen) {
        expect(alle.kapitel, contains(g.nach));
        final v = await Verhandlung.laden(meta(), g.akte);
        expect(v.mappe.any((f) => f.amRand), isFalse, reason: 'nichts vom Rand mitgenommen');
        final p = Prozess(v);
        while (p.teil == Prozessteil.halbe) {
          p.lege(_bester(p).fakt);
        }
        for (final z in v.zeugen) {
          final wer = {z.gewinnt, for (final f in z.fragen) f.gewinnt}.nonNulls.where((x) => !p.gewonnen.contains(x));
          if (p.teil == Prozessteil.zeugen && wer.isNotEmpty) p.frage(z, z.fragen.where((f) => f.gewinnt == wer.first).firstOrNull);
        }
        for (final z in v.zeugen) {
          if (p.teil == Prozessteil.zeugen && !p.gerufen.contains(z.person)) p.frage(z, z.fragen.where((f) => !f.verliert).firstOrNull);
        }
        for (final (i, s) in v.saetze.indexed) {
          if (p.teil == Prozessteil.schluss && s.traut != null && v.stuehle.any((x) => x.traut == s.traut && !p.gewonnen.contains(x.id))) p.sage(i);
        }
        for (final (i, s) in v.saetze.indexed) {
          if (p.teil == Prozessteil.schluss && s.traut != null && !p.gesagt.contains(i)) p.sage(i);
        }
        expect(p.teil, Prozessteil.urteil);
        expect(p.gewonnen.length, greaterThanOrEqualTo(11), reason: '${g.akte} $sp: ${p.gewonnen}');
        expect(p.gewonnen.toSet().length, p.gewonnen.length);
      }
    }
  });

  test('Zwei falsche Beweise kosten den Satz, Hilfe und Fehler die Hälfte', () async {
    final v = await Verhandlung.laden(meta(), ladungen.first.akte);
    final p = Prozess(v);
    String falsch() => p.hand.firstWhere((f) => p.satz.antworten.every((a) => a.fakt != f.id)).id;
    expect(p.lege(falsch()).vorbei, isFalse);
    expect(p.runde, 0);
    expect(p.lege(falsch()).vorbei, isTrue);
    expect((p.runde, p.gewonnen.length), (1, 0));
    while (p.teil == Prozessteil.halbe && !p.satz.antworten.any((a) => a.stark && v.mappe.any((f) => f.id == a.fakt))) {
      p.lege(p.satz.antworten.firstWhere((a) => v.mappe.any((f) => f.id == a.fakt)).fakt);
    }
    final stark = p.satz.antworten.firstWhere((a) => a.stark && v.mappe.any((f) => f.id == a.fakt)).fakt;
    final stand = (jsonDecode(jsonEncode(p.stand)) as Map).cast<String, Object?>();
    final ohne = Prozess(v, stand: stand).lege(stark).neu.length, mit = (Prozess(v, stand: stand)..hilfGelesen()).lege(stark).neu.length;
    expect((ohne, mit), (2, 1));
  });

  testWidgets('Ohne gelöste Akte bleibt der Saal zu', (t) async {
    await zeigeImThema(t, (_) => ChangeNotifierProvider(create: (_) => MetaStore.memory(), child: GerichtSeite(akte: ladungen.first.akte)), ruhig: true);
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Hier ist noch nichts zu verhandeln.'), findsOneWidget);
  });

  for (final (nr, (name, groesse, schrift)) in const [('Handy', Size(360, 760), 1.0), ('PC', Size(1280, 720), 1.0), ('sehr große Schrift', Size(390, 844), 2.0)].indexed) {
    testWidgets('Vom Auftakt bis zum Urteil: $name', (t) async {
      // Jedes Gerät spielt eine andere Akte.
      final m = meta(), g = ladungen[nr % ladungen.length];
      final v = (await t.runAsync(() => Verhandlung.laden(m, g.akte)))!;
      await zeigeImThema(
        t,
        (c) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(schrift)), child: ChangeNotifierProvider<MetaStore>.value(value: m, child: GerichtSeite(akte: g.akte))),
        groesse: groesse,
        ruhig: true,
      );
      for (var i = 0; i < 80 && find.byKey(const ValueKey('szene-tippen')).evaluate().isEmpty; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 50));
      }
      Future<void> lies() async {
        for (var i = 0; i < 60 && find.byKey(const ValueKey('szene-tippen')).evaluate().isNotEmpty; i++) {
          await t.tap(find.widgetWithIcon(MKnopf, Icons.chevron_right_rounded));
          await t.pump(const Duration(milliseconds: 400));
        }
        await t.pump(const Duration(milliseconds: 900));
        expect(find.byKey(const ValueKey('szene-tippen')), findsNothing);
      }

      Future<void> tippe(String key) async {
        final f = find.byKey(ValueKey(key));
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        await t.pump(const Duration(milliseconds: 400));
        await t.pump(const Duration(milliseconds: 900));
      }

      await lies();
      final p = Prozess(v);
      // Erst daneben: Die Anklage hat etwas zu sagen, der Satz bleibt liegen.
      while (p.teil == Prozessteil.halbe) {
        final fakt = _bester(p).fakt;
        final karte = find.byKey(ValueKey('karte-$fakt'), skipOffstage: false);
        if (schrift == 1) {
          // Von ganz links an durchsehen.
          await t.drag(find.byType(Beweishand), const Offset(20000, 0));
          await t.pump();
          for (var i = 0; i < 40 && (karte.evaluate().isEmpty || t.getCenter(karte).dx > groesse.width - 40 || t.getCenter(karte).dx < 40); i++) {
            final weg = karte.evaluate().isNotEmpty && t.getCenter(karte).dx < 40 ? 80.0 : -groesse.width * 0.3;
            await t.drag(find.byType(Beweishand), Offset(weg, 0));
            await t.pump();
          }
        }
        await tippe('karte-$fakt');
        await tippe('gericht-vorlegen');
        p.lege(fakt);
        expect(m.prozess(g.akte)!['gewonnen'], p.gewonnen);
        await tippe('gericht-weiter');
        await lies();
      }
      for (final z in v.zeugen.take(v.aufrufe)) {
        await tippe('zeuge-${z.person}');
        await lies();
        final f = z.fragen.firstOrNull;
        if (f != null) {
          await tippe('frage-${f.id}');
          await lies();
        }
        p.frage(z, f);
        expect(m.prozess(g.akte)!['gewonnen'], p.gewonnen);
      }
      await tippe('gericht-weiter');
      await lies();
      for (var i = 0; i < Verhandlung.schluss; i++) {
        await tippe('schluss-$i');
        await lies();
        p.sage(i);
      }
      await tippe('gericht-weiter');
      await lies();
      expect(find.text(p.urteil.titel), findsOneWidget);
      expect(m.stuehle(g.akte), p.gewonnen.length);
      expect(m.prozess(g.akte), isNull);
      expect(m.geschichteGetan(Abzeichen.gericht.tat), p.gewonnen.length == 12);
      await tippe('gericht-nochmal');
      expect(find.byKey(const ValueKey('szene-tippen')), findsOneWidget);
      // Der beste Stand bleibt.
      expect(m.stuehle(g.akte), p.gewonnen.length);
    });
  }
}
