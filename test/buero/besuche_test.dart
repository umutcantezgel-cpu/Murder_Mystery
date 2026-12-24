// Wer in dein Büro kommt: Jeder Besuch kommt irgendwann dran, jeder Wunsch lässt sich erfüllen, und keiner ist es von allein.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/buero/besuch.dart';
import 'package:mordakte/buero/stand.dart';

import 'hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Bueroprobe p;
  setUpAll(() async => p = await Bueroprobe.laden());

  /// Stellt [id] irgendwohin, notfalls in ein leergeräumtes Büro.
  bool stelle(Buero b, String id, {bool Function(int x, int y)? wo}) {
    final m = p.katalog[id]!, map = p.daten.szenario.map;
    if (b.stehenVon(m) >= m.anzahl) b.raeumeWeg(b.steht.firstWhere((s) => s.moebel.id == id));
    for (var y = 0; y < map.height; y++) {
      for (var x = 0; x < map.width; x++) {
        if ((wo?.call(x, y) ?? true) && b.stelle(m, x, y)) return true;
      }
    }
    return false;
  }

  test('Jeder Besuch kommt, sobald alles gelöst ist, zu irgendeiner Stunde', () {
    final b = p.buero(sterne: 9999), offen = {for (final v in p.buch.besuche) v.id};
    for (final id in {for (final v in p.buch.besuche) for (final w in v.wenn) if (w.startsWith('steht:')) w.substring(6)}) {
      if (!b.steht.any((s) => s.moebel.id == id)) expect(stelle(b, id), isTrue, reason: id);
    }
    for (final monat in [5, 12]) {
      for (var tag = 1; tag <= 28; tag++) {
        for (final stunde in [11, 20, 2]) {
          final l = p.leben(b, jetzt: DateTime(2026, monat, tag, stunde));
          while (l.besuch != null) {
            offen.remove(l.besuch!.id);
            b.war(l.besuch!.id, 0);
          }
        }
      }
    }
    expect(offen, isEmpty);
  });

  test('Am ersten Tag kommt genau, wer keinen Fall braucht', () {
    final l = p.leben(p.buero(geloest: (_) => false));
    expect(l.besuch!.id, 'einzug');
    expect(l.hausleute.map((h) => h.id), ['marlies']);
  });

  test('Kein Wunsch ist von allein erfüllt, und jeder lässt sich erfüllen', () {
    for (final w in p.buch.wuensche) {
      final b = p.buero(sterne: 9999), l = p.leben(b);
      expect(l.steht(w), isFalse, reason: '${w.id} gilt schon am ersten Tag');
      final passend = [for (final m in p.katalog.alle.values) if (!m.fest && (w.dinge.contains(m.id) || w.dinge.contains('@${m.gruppe.name}'))) m.id];
      for (final id in passend) {
        if (l.steht(w)) break;
        stelle(b, id, wo: (x, y) {
          if (w.raum != null && b.plan.raum(x, y)?.id != w.raum) return false;
          return w.bei.isEmpty || b.steht.any((s) => w.bei.contains(s.moebel.id) && s.moebel.id != id && (s.x - x).abs() <= w.weit && (s.y - y).abs() <= w.weit);
        });
      }
      expect(l.steht(w), isTrue, reason: w.id);
    }
  });

  test('Nie mehr als zwei Wünsche auf einmal, und jeder bringt Sterne', () {
    final b = p.buero(sterne: 0), l = p.leben(b);
    expect(l.wuensche.length, 2);
    final vorher = b.uebrig, erster = l.wuensche.first.id;
    b.erfuellt(erster);
    expect(b.uebrig, vorher + Buero.wunschlohn);
    expect(l.wuensche.map((w) => w.id), isNot(contains(erster)));
  });

  test('Wer im Haus wohnt, hat zu jeder Stunde etwas zu sagen, und nicht immer dasselbe', () {
    for (final h in p.buch.leute.values.where((h) => h.plaetze.isNotEmpty)) {
      for (final stunde in [9, 20, 3]) {
        final l = p.leben(p.buero(), jetzt: DateTime(2026, 5, 4, stunde));
        expect({for (var i = 0; i < 4; i++) l.sagt(h).first.text}.length, greaterThan(1), reason: '${h.id} um $stunde');
      }
    }
  });

  test('Marcy kommt nicht herein, niemand aus den alten Akten und Arne erst nach dem Dezember', () {
    expect(p.buch.leute.keys.toSet().intersection({'marcy', 'vale', 'brandt', 'lenz', 'clara', 'ruby', 'ruth'}), isEmpty);
    for (final v in p.buch.besuche.where((v) => v.wer.contains('arne'))) {
      expect(v.wenn, contains('nach:geschichte_24'), reason: v.id);
    }
    for (final w in p.buch.wuensche.where((w) => w.wer == 'arne')) {
      expect(w.wenn, contains('nach:geschichte_24'), reason: w.id);
    }
  });

  test('Kurze Sätze ohne Ziffern und Gedankenstriche, in beiden Sprachen', () {
    final roh = jsonDecode(File('content/buero/besuche.json').readAsStringSync()) as Map<String, Object?>;
    Iterable<String> texte(Object? x) sync* {
      switch (x) {
        case [final String _ || null, final String de, final String en] || [final String de, final String en] when de.contains(' '):
          yield de;
          yield en;
        case final List l:
          for (final y in l) {
            yield* texte(y);
          }
        case final Map m:
          for (final y in m.values) {
            yield* texte(y);
          }
      }
    }

    final alle = texte(roh).toList();
    expect(alle.length, greaterThan(1000));
    for (final t in alle) {
      expect(t, isNot(matches(RegExp('[0-9–—]'))), reason: t);
      for (final satz in t.split(RegExp(r'(?<=[.!?…:])[“”’]?\s+'))) {
        expect(satz.split(' ').length, lessThanOrEqualTo(25), reason: satz);
      }
    }
  });

  test('Jeder Besuch hat ein Bild, eine Stimme und eine Zeile im Gästebuch', () {
    for (final Besuch v in p.buch.besuche) {
      expect(v.eintrag, isNotEmpty, reason: v.id);
      expect(v.antworten.length, isNot(1), reason: '${v.id}: eine Wahl mit nur einer Antwort');
      expect(v.wer.every(p.buch.leute.containsKey), isTrue, reason: v.id);
      if (v.platz case final o?) expect(p.katalog[o], isNotNull, reason: v.id);
    }
  });
}
