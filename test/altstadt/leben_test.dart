import 'dart:io';

import 'package:flutter/widgets.dart' show Rect;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/leben.dart';
import 'package:mordakte/altstadt/stadt.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/handgriffe/brief_spiel.dart';

import 'hilfe.dart';

/// Geht jeden Tag durch die Stadt, spricht mit jedem und tut, worum man ihn bittet.
class Bummler {
  Bummler(this.leben, {required this.wahl});
  final Stadtleben leben;
  final int wahl;
  final Map<String, int> fertigAm = {};
  final Set<String> gesagt = {};
  int umwege = 0;

  void fuehre(Gespraech? g) {
    for (var i = 0; g != null; i++) {
      expect(i, lessThan(60), reason: 'Das Gespräch endet nie: ${g.zeilen}');
      gesagt.addAll([for (final z in g.zeilen) z.text]);
      if (g.antworten.isEmpty) {
        g = g.danach?.call();
      } else {
        final a = g.antworten.where((a) => a.text == 'helfen').firstOrNull ?? g.antworten.where((a) => a.text == 'annehmen').firstOrNull ?? g.antworten.where((a) => a.text == 'gehen').firstOrNull ?? g.antworten[(wahl + i) % g.antworten.length];
        if (a.text == 'gehen') return;
        g = a.wahl();
      }
    }
  }

  /// Ist jetzt auf der Straße, was [was] verlangt?
  bool zuSehen(String was) {
    final wert = was.substring(was.indexOf(':') + 1), stadt = leben.stadt;
    final gaenge = [
      for (final m in stadt.leute.keys) ?leben.planVon(m)?.gang,
      for (final (_, s) in leben.laufend) ...s.buehne,
    ];
    return switch (was.substring(0, was.indexOf(':'))) {
      'wer' => gaenge.any((p) => p.id == wert),
      'moment' => gaenge.any((p) => p.weg.any((s) => s.moment == wert)),
      'tier' => stadt.tiere.any((t) => t.id == wert && leben.alle(t.wenn) && (t.wer == null || zuSehen('wer:${t.wer}'))),
      _ => true,
    };
  }

  void eineRunde() {
    final stand = leben.stand;
    for (var getan = true; getan;) {
      getan = false;
      final vorher = '${stand.offen}${stand.erledigt.length}';
      for (final wer in leben.stadt.leute.keys) {
        if (leben.planVon(wer) != null || leben.laufend.any((x) => x.$2.buehne.any((p) => p.id == wer))) fuehre(leben.sprich(wer));
      }
      for (final (g, s) in [...leben.laufend]) {
        if (leben.schrittVon(g) != s) continue;
        switch (s.art) {
          case SchrittArt.sprich:
            if (s.buehne.any((p) => p.id == s.wer) || leben.planVon(s.wer!) != null) fuehre(leben.sprich(s.wer!));
          case SchrittArt.suche:
            for (final o in s.orte.keys.where((o) => o != s.richtig)) {
              fuehre(leben.sieheNach(g, s, o));
              umwege++;
            }
            fuehre(leben.sieheNach(g, s, s.richtig!));
          case SchrittArt.foto:
            if (s.was.every(zuSehen)) fuehre(leben.weiter(g));
          case SchrittArt.warte:
            fail('${g.id}: Warten bleibt stehen');
          case _:
            fuehre(leben.weiter(g));
        }
      }
      for (final id in stand.erledigt) {
        fertigAm.putIfAbsent(id, () => stand.tag);
      }
      getan = '${stand.offen}${stand.erledigt.length}' != vorher;
    }
  }
}

void main() {
  final stadt = stadtInhalt();

  for (final wahl in [0, 1, 2]) {
    test('In drei Wochen ist jeder Gefallen getan (Antwort $wahl)', () {
      final leben = neuesLeben(stadt, wahl: wahl), b = Bummler(leben, wahl: wahl);
      while (leben.stand.erledigt.length < stadt.gefallen.length && leben.stand.tag < 42) {
        b.eineRunde();
        // Der Stand überlebt das Speichern an jeder Stelle.
        expect(Stadtstand.ausJson(leben.stand.toJson()).toJson(), leben.stand.toJson());
        leben.bleibSitzen();
      }
      final offen = [for (final g in stadt.gefallen) if (!leben.stand.erledigt.contains(g.id)) '${g.id} (${leben.stand.offen[g.id]})'];
      if (Platform.environment['ZEIG'] != null) stdout.writeln('Tag ${leben.stand.tag}: ${b.fertigAm}');
      expect(offen, isEmpty);
      expect(leben.stand.tag, lessThan(28), reason: '${b.fertigAm}');
      expect(leben.stand.tasche.where((x) => !stadt.fundsachen.containsKey(x)), ['traurigerstein'], reason: 'Alles andere ist abgeliefert');
      expect(leben.stand.kleider, stadt.kleider.keys.toSet().difference({...stadt.falltexte.kleider, leben.kanal!.kleid.id}), reason: 'Die übrigen verdient man sich bei den Fällen und am Kanal');
      expect(leben.stand.merker, contains('lichterfest'));
    });
  }

  test('Auch ohne einen einzigen Auftrag gibt es zu tun', () {
    final leben = neuesLeben(stadt, auftraege: false), b = Bummler(leben, wahl: 0);
    while (leben.stand.tag < 28) {
      b.eineRunde();
      leben.bleibSitzen();
    }
    expect(leben.stand.offen, isEmpty, reason: 'Nichts bleibt hängen, weil jemand noch unbekannt ist');
    expect(leben.stand.erledigt.length, greaterThanOrEqualTo(12));
  });

  test('Jede Geschichte wird erzählt, jedes Motiv gibt es, alles Verlorene kommt zurück', () {
    final motive = <String>{}, fertig = <String>{};
    for (final wahl in [0, 1]) {
      final leben = neuesLeben(stadt, wahl: wahl), b = Bummler(leben, wahl: wahl), stand = leben.stand;
      for (; stand.tag < 45; leben.bleibSitzen()) {
        for (final g in stadt.gefallen.where((g) => stand.offen.containsKey(g.id))) {
          for (final m in stadt.motive) {
            if (leben.alle(m.wenn) && leben.schrittVon(g)!.buehne.isNotEmpty && m.was.every(b.zuSehen)) motive.add(m.id);
          }
        }
        b.eineRunde();
        for (final m in stadt.motive) {
          if (leben.alle(m.wenn) && m.was.every(b.zuSehen)) motive.add(m.id);
        }
        for (final id in [...leben.liegtHerum.keys]) {
          leben.hebAuf(id);
          final f = stadt.fundsachen[id]!;
          expect(leben.liegtHerum.keys, isNot(contains(id)));
          if (leben.planVon(f.besitzer) == null) continue;
          final zeigen = leben.sprich(f.besitzer)!.antworten.singleWhere((a) => a.text == 'zeigen').wahl()!;
          b.fuehre(zeigen.antworten.firstWhere((a) => a.text == f.name).wahl());
        }
        for (final f in stadt.fundsachen.values.where((f) => stand.tasche.contains(f.id) && leben.planVon(f.besitzer) != null)) {
          b.fuehre(leben.sprich(f.besitzer)!.antworten.singleWhere((a) => a.text == 'zeigen').wahl()!.antworten.firstWhere((a) => a.text == f.name).wahl());
        }
      }
      expect(stand.zurueck, stadt.fundsachen.keys.toSet());
      fertig.addAll(stand.gehoert);
    }
    expect({for (final m in stadt.leute.values) for (final p in m.geschichten) p.id}.difference(fertig), isEmpty);
    expect({for (final m in stadt.motive) m.id}.difference(motive), isEmpty);
  });

  test('Die Briefe gehen in beiden Sprachen auf', () {
    final en = stadtInhalt('en');
    for (final s in [stadt, en]) {
      for (final g in s.gefallen) {
        for (final x in g.schritte) {
          final d = x.szene;
          if (d == null || d['handgriff'] != 'brief') continue;
          final brief = BriefSpiel(d)..vermesse(const Rect.fromLTRB(2, 15, 55, 107));
          expect(brief.stellen.length, (d['stellen'] as List).length, reason: '${g.id}: Jede verräterische Stelle steht wörtlich im Text');
        }
      }
    }
    expect([for (final g in en.gefallen) '${g.id}${g.schritte.length}'], [for (final g in stadt.gefallen) '${g.id}${g.schritte.length}']);
    expect([for (final m in en.leute.values) m.plausch.length], [for (final m in stadt.leute.values) m.plausch.length]);
  });
}
