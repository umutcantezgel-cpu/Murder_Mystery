// Jeder Spielteil hat seine eigene Musik: Die Adressen stimmen, die Stücke liegen bei, und
// wer eine Seite verlässt, landet wieder bei dem, was vorher lief.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/plattenkiste.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte/klang/spielmusik.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen, musikDatei, musikZweispurig, weitereSpuren;

void main() {
  final r = Musikregie.instanz;

  test('Zu jedem Eintrag gibt es eine Seite und alle Stücke', () {
    final wege = File('lib/app/router.dart').readAsStringSync();
    final ohneSeite = {auftaktImRegen, bunteAnsage, bunteKulisse, unruhAmSchrank, gesuchtAnDerStirn, passagiereAmTisch, passagiereImSturm, passagiereImNebel, elsternInDerStadt, elsternImZug, elsternAufDemSchiff, elsternAmGleis, vogelAmBrett, vogelImWartesaal, butlerImDienst};
    for (final (ort, bild) in spielKlang.entries.map((e) => (e.key, e.value))) {
      if (!ohneSeite.contains(ort)) expect(wege, contains("= '$ort'"), reason: ort);
      for (final d in weitereSpuren(bild.musik!, zweispurig: bild.zweispurig)) {
        expect(File('assets/klang/${musikDatei(d)}').existsSync(), isTrue, reason: '$ort: $d');
      }
      for (final stueck in [bild.musik!, ...bild.wechsel]) {
        expect(File('assets/klang/${musikDatei('musik_$stueck')}').existsSync(), isTrue, reason: '$ort: $stueck');
      }
      expect(musikZweispurig.contains(bild.musik), bild.zweispurig, reason: ort);
      if (bild.atmosphaere case final a?) expect(File('assets/klang/${musikDatei(a)}').existsSync(), isTrue, reason: '$ort: $a');
    }
  });

  test('Jedes eigene Stück liegt auf einer Platte, nur nicht das unter den Ansagen', () {
    final gepresst = {for (final p in platten) ...[p.musik, p.rueckmusik, p.zugabemusik]};
    expect({for (final b in spielKlang.values) b.musik}.difference(gepresst), {'spiel_bunt_ansage'});
  });

  test('Der bunte Abend hat alles, was in den Orchestergraben gehört', () {
    for (final name in ['tusch', 'wirbel', 'schlag', 'applaus', 'jubel', 'buh', 'glueck', 'eile']) {
      final n = geraeuschNamen['bunt_$name']!;
      for (var i = 1; i <= n; i++) {
        expect(File('assets/klang/bunt_$name${n > 1 ? i : ''}.ogg').existsSync(), isTrue, reason: name);
      }
    }
  });

  testWidgets('Jede Seite bringt ihre Musik mit und gibt beim Verlassen die vorige zurück', (t) async {
    Widget seite(String ort, [Widget kind = const SizedBox()]) => SpielMusik.um(ort, kind);
    await t.pumpWidget(seite('/hub'));
    expect(r.bild.musik, 'detektei');
    await t.pumpWidget(seite('/peilwagen'));
    expect(r.bild.musik, 'spiel_peilwagen');
    // Eine Seite über der anderen, dann schließt die obere.
    await t.pumpWidget(seite('/peilwagen', seite('/peilwagen/jagd')));
    expect(r.bild.musik, 'spiel_jagd');
    expect(r.bild.zweispurig, isTrue);
    await t.pumpWidget(seite('/peilwagen'));
    expect(r.bild.musik, 'spiel_peilwagen');
    // Wer sich eine Platte aufgelegt hat, behält sie.
    r.auflegen('ravensmoor');
    expect(r.bild.musik, 'ravensmoor');
    await t.pumpWidget(seite('/alibi'));
    expect(r.bild.musik, 'ravensmoor');
    r.auflegen(null);
    expect(r.bild.musik, 'spiel_alibi');
    await t.pumpWidget(const SizedBox());
    expect(r.bild, klangDetektei);
  });

  testWidgets('Von einer Seite zur nächsten: Die neue kommt, bevor die alte geht', (t) async {
    final alt = UniqueKey(), neu = UniqueKey();
    await t.pumpWidget(Stack(textDirection: TextDirection.ltr, children: [SpielMusik(key: alt, ort: '/gemeinsam', child: const SizedBox())]));
    await t.pumpWidget(Stack(textDirection: TextDirection.ltr, children: [
      SpielMusik(key: alt, ort: '/gemeinsam', child: const SizedBox()),
      SpielMusik(key: neu, ort: '/alibi/runde', child: const SizedBox()),
    ]));
    expect(r.bild.musik, 'spiel_alibi');
    await t.pumpWidget(Stack(textDirection: TextDirection.ltr, children: [SpielMusik(key: neu, ort: '/alibi/runde', child: const SizedBox())]));
    expect(r.bild.musik, 'spiel_alibi');
    await t.pumpWidget(const SizedBox());
    expect(r.bild, klangDetektei);
  });
}
