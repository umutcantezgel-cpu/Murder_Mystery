import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/vorleser.dart';
import 'package:mordakte/klang/abendstimmen.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

typedef _J = Map<String, Object?>;

_J _lies(String pfad) => jsonDecode(File(pfad).readAsStringSync()) as _J;
Iterable<_J> _viele(Object? x) => ((x ?? const []) as List).cast<_J>();

/// Was an einem Abend vorgelesen wird: Fundstücke, Antworten und Erwiderungen einer Akte.
Iterable<String> _zeilen(_J akte) sync* {
  for (final szenen in (akte['stellen']! as _J).values) {
    for (final s in _viele(szenen)) {
      for (final x in [..._viele(s['funde']), ..._viele(s['dinge'])]) {
        if (x['text'] case final String t) yield t;
      }
      if (s['handgriff'] != 'befragen') continue;
      yield s['satz']! as String;
      for (final x in _viele(s['schritte'])) {
        for (final k in ['text', 'antwort', 'satz']) {
          if (x[k] case final String t) yield t;
        }
        for (final y in _viele(x['antworten'])) {
          yield y['antwort']! as String;
        }
        for (final y in _viele(x['saetze'])) {
          yield y['text']! as String;
        }
      }
    }
  }
  for (final e in ((akte['nachfragen'] ?? const <String, Object?>{}) as _J).values) {
    for (final x in _viele(e)) {
      yield x['text']! as String;
    }
  }
}

/// Was auf der Fundkarte stehen kann: Beobachtungen, Spuren in beiden Fassungen, Abstecher.
Iterable<String> _funde(String akte) sync* {
  List<_J> liste(String name) {
    final roh = jsonDecode(File('content/party/$name.json').readAsStringSync()) as Object;
    return _viele(roh is _J ? roh[name.split('/').last] : roh).toList();
  }

  final e = _lies('content/party/$akte/entscheidungen.json');
  final fakten = {for (final f in _viele(e['fakten'])) f['id']: f['quelle']! as _J};
  final gesehen = {for (final b in liste('$akte/beobachtungen')) b['id']: b}, spuren = {for (final g in liste('$akte/gegenstaende')) for (final x in _viele(g['spuren'])) x['id']: x};
  for (final x in _viele(e['entscheidungen'])) {
    for (final o in _viele(x['optionen'])) {
      for (final f in (o['fakten'] ?? const []) as List) {
        if (gesehen[fakten[f]!['beobachtung']] case final b?) {
          yield b['text']! as String;
        } else {
          final s = spuren[fakten[f]!['spur']]!;
          yield s['zeigt']! as String;
          if (s['harmlos'] case final String t) yield t;
        }
      }
    }
  }
  for (final a in liste('zusatz/$akte/abstecher')) {
    for (final k in ['erfolg', 'teilerfolg', 'pech']) {
      yield a[k]! as String;
    }
  }
}

void main() {
  for (final s in ['de', 'en']) {
    test('Wer am Krimiabend selbst fragt und sucht, hört in jeder Akte eine Stimme ($s)', () {
      for (final f in Directory('content/handgriffe').listSync().whereType<File>()) {
        final akte = _lies(f.path);
        if (akte['stellen'] == null) continue;
        final name = f.uri.pathSegments.last.replaceAll('.json', '');
        final tafel = s == 'de' ? null : _lies('content/sprachen/$s/$name.json')['texte']! as _J;
        final band = Kapitelstimme.aus('griff_$name', File('assets/klang/stimme/${s == 'de' ? '' : '$s/'}griff_$name/zeilen.band').readAsBytesSync());
        final alle = {for (final t in [..._zeilen(akte), ..._funde(name)]) tafel == null ? t : tafel[t]! as String};
        expect(alle.length, greaterThan(150), reason: name);
        expect([for (final t in alle) if (!band.hat(null, t)) t], isEmpty, reason: '$s $name');
        band.dispose();
      }
    });
  }

  testWidgets('Die Stimmen kommen an, wenn der Abend spricht, und schweigen sonst', (tester) async {
    final kopf = utf8.encode(jsonEncode({
      '${Aufnahmen.pruefsumme(': „Mäuse“, sagt sie.')}': [0, 4, 1300],
    }));
    Abendstimmen.testBand = (name) async => Kapitelstimme.aus(name, Uint8List.fromList([...Uint8List(4)..buffer.asByteData().setUint32(0, kopf.length, Endian.little), ...kopf, 0, 0, 0, 0]));
    addTearDown(() => Abendstimmen.testBand = null);
    late BuildContext innen;
    Widget abend(bool an) => Abendstimmen(akte: 'zartbitter', an: an, child: Builder(builder: (c) => (innen = c, const SizedBox()).$2));
    await tester.pumpWidget(abend(true));
    await tester.pump();
    expect(Vorleser.von(innen)!.kapitel, 'griff_zartbitter');
    expect(Vorleser.dauer(innen, '„Mäuse“, sagt sie.'), const Duration(milliseconds: 1300));
    expect(Vorleser.dauer(innen, 'Etwas anderes.'), isNull);
    await tester.pumpWidget(abend(false));
    expect(Vorleser.von(innen), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Ein Fund hat nur dann einen Hörknopf, wenn es ihn zu hören gibt', (tester) async {
    Abendstimmen.testBand = (name) async => Kapitelstimme.stumm(name);
    addTearDown(() => Abendstimmen.testBand = null);
    await tester.pumpWidget(
      const MaterialApp(
        home: Abendstimmen(akte: 'zartbitter', an: true, child: Vorgelesen(zeilen: ['Ein Knopf.'], child: Text('Fund'))),
      ),
    );
    await tester.pump();
    expect(find.text('Fund'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });
}
