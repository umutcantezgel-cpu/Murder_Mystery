// In der Altstadt und bei den Beschattungen redet jeder selbst: Wer an `content/altstadt/stadt.json` oder
// `content/beschattung/auftraege.json` etwas ändert, muss es neu aufnehmen (`werkstatt/stimme.py stadt`),
// sonst bleibt es an der Stelle still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/klang/klang.dart';

Map<String, Object?> _lies(String pfad) => jsonDecode(File(pfad).readAsStringSync()) as Map<String, Object?>;

/// Alle Zeilen `[wer, Text]` oder `[wer, Text, wenn]`, egal wie tief sie stecken. Zeilen, in die das Spiel
/// erst etwas einsetzt (`{wo}`), bleiben Text.
Iterable<(String, String)> _zeilen(Object? x, Set<String> leute) sync* {
  if (x case [final String wer, final String text, ...] when x.length < 4 && leute.contains(wer) && !leute.contains(text)) {
    if (!text.contains('{')) yield (wer, text);
  } else if (x is List) {
    for (final y in x) {
      yield* _zeilen(y, leute);
    }
  } else if (x is Map) {
    for (final y in x.values) {
      yield* _zeilen(y, leute);
    }
  }
}

/// Was jemand unterwegs vor sich hin sagt. Wer es ist, steht erst eine Ebene höher.
Iterable<(String, String)> _gemurmelt(Object? x, [String wer = '']) sync* {
  if (x is List) {
    for (final y in x) {
      yield* _gemurmelt(y, wer);
    }
  } else if (x is Map) {
    final ich = x.containsKey('look') ? x['id'] as String : wer;
    if (x['sagt'] case final String t) yield (ich, t);
    for (final y in x.values) {
      yield* _gemurmelt(y, ich);
    }
  }
}

Set<String> _kennungen(Object? leute) => {'', for (final p in leute! as List) (p as Map)['id'] as String};

void main() {
  for (final s in ['de', 'en']) {
    final ordner = s == 'de' ? '' : 'en/';

    void prueft(String name, Iterable<(String, String)> zeilen, int mindestens) {
      final band = Kapitelstimme.aus(name, File('assets/klang/stimme/$ordner$name/zeilen.band').readAsBytesSync());
      final alle = zeilen.toList();
      expect(alle.length, greaterThan(mindestens));
      expect([for (final (wer, text) in alle) if (!band.hat(wer, text)) '$wer: $text'], isEmpty, reason: '$ordner$name');
      band.dispose();
    }

    test('In der Altstadt hat jeder eine Stimme ($s)', () {
      final stadt = _lies('content/altstadt/${ordner}stadt.json'), knoepfe = _lies('lib/l10n/app_$s.arb');
      prueft('altstadt', [
        ..._zeilen([for (final k in ['leute', 'fundsachen', 'gefallen', 'vorfaelle']) stadt[k]], _kennungen(stadt['leute'])),
        // Was man sich ansieht, und wie der Tag anfängt.
        for (final k in ['dinge', 'tiere'])
          for (final x in stadt[k]! as List)
            for (final t in (x as Map)['texte'] as List) ('', t is String ? t : (t as Map)['text'] as String),
        for (final f in stadt['fundsachen']! as List) ('', (f as Map)['text'] as String),
        for (final t in stadt['kalender']! as List) ('', (t as Map)['satz'] as String),
        for (final k in ['willkommen', 'es_daemmert', 'es_wird_nacht']) ('', knoepfe['altstadt_$k']! as String),
        // Wer nur vorbeigeht, hat eine von vier Stimmen.
        for (final t in stadt['passanten']! as List)
          for (final wer in ['m0', 'm1', 'w0', 'w1']) ('passant_$wer', t as String),
      ], 1250);
    });

    test('Am Schachbrett und am Kanal wird geredet und vorgelesen ($s)', () {
      final schach = _lies('content/altstadt/${ordner}schach.json'), kanal = _lies('content/altstadt/${ordner}kanal.json');
      List<Map<String, Object?>> viele(Object? x) => (x! as List).cast<Map<String, Object?>>();
      final heft = schach['heft']! as Map<String, Object?>, berta = heft['wer']! as String, kassette = kanal['kassette']! as Map<String, Object?>;
      Iterable<String> texte(Object? x) => x is String ? [x] : (x! as List).expand(texte);
      prueft('altstadt', [
        for (final g in viele(schach['gegner']))
          for (final v in g.values.whereType<List<Object?>>())
            for (final t in texte(v))
              if (!t.startsWith('> ')) t.startsWith('# ') ? ('', t.substring(2)) : (g['id']! as String, t),
        for (final t in (schach['lehre']! as Map).values) ('timo', t as String),
        for (final k in ['start', 'richtig', 'falsch', 'vierzehn', 'fertig'])
          for (final t in texte(heft[k])) (berta, t),
        for (final k in ['schild', 'wieder', 'leer', 'fertig']) ('', kanal[k]! as String),
        for (final g in viele(kanal['sammlungen']))
          for (final f in viele(g['funde'])) ('', f['text']! as String),
        for (final k in ['laterne', 'verein'])
          for (final x in viele(kanal[k])) ('', x['text']! as String),
        for (final t in texte(kassette['blatt'])) ('', t),
        ('', kassette['ende']! as String),
      ], 240);
    });

    test('Bei den Beschattungen hat jeder eine Stimme ($s)', () {
      final alle = (_lies('content/beschattung/${ordner}auftraege.json')['auftraege']! as List).cast<Map<String, Object?>>();
      // Marlies gibt in jedem Auftrag die Befehle, steht aber nicht bei jedem unter den Leuten.
      final leute = {'marlies', for (final a in alle) ..._kennungen(a['leute'])};
      prueft('beschattung', [..._zeilen(alle, leute), ..._gemurmelt(alle)], 200);
    });

    test('Die Geräusche der Altstadt gibt es, und ihre Sätze stehen noch da ($s)', () {
      final plan = _lies('packages/mordakte_klang/werkstatt/kapitelklang.json');
      for (final (band, datei) in [('altstadt', 'stadt'), ('beschattung', 'auftraege')]) {
        final text = File('content/$band/$ordner$datei.json').readAsStringSync().replaceAll(r'\"', '"');
        for (final g in (plan[band]! as List).cast<Map<String, Object?>>()) {
          expect(Klang.szenenDatei(g['klang']! as String), isNotNull, reason: '${g['klang']}');
          expect(text, contains(g[s]! as String));
        }
      }
    });
  }
}
