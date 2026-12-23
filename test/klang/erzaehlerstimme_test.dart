import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/party/stimme.dart';

/// Eine Gerätestimme, die erst fertig wird, wenn der Test es sagt.
class _Geraet extends Stimme {
  final gesprochen = <String>[];
  Completer<bool>? _laeuft;

  @override
  bool get verfuegbar => true;

  @override
  Future<bool> sprich(String text) {
    gesprochen.add(text);
    return (_laeuft = Completer<bool>()).future;
  }

  void ende([bool ok = true]) {
    final l = _laeuft;
    _laeuft = null;
    l?.complete(ok);
  }

  @override
  void stopp() => ende(false);
}

void main() {
  test('Prüfsumme rechnet wie die Werkstatt', () {
    expect(Aufnahmen.pruefsumme('Um zwölf war Schluss – „Bitte warten“.'), 924883780);
  });

  test('Eine Aufnahme gilt nur für ihren Wortlaut', () {
    final a = Aufnahmen.instanz..verzeichnis = {'ravensmoor': {'intro.start': Aufnahmen.pruefsumme('Regen.')}};
    addTearDown(() => a.verzeichnis = const {});
    expect(a.gibtEs('ravensmoor'), isTrue);
    expect(a.gibtEs('gewoelbe'), isFalse);
    expect(a.datei('ravensmoor', 'intro.start', 'Regen.'), 'assets/klang/stimme/ravensmoor/intro-start.ogg');
    expect(a.datei('ravensmoor', 'intro.start', 'Schnee.'), isNull);
    expect(a.datei('ravensmoor', 'intro.auftrag.m', 'Regen.'), isNull);
    // Auf Englisch gelten nur englische Aufnahmen.
    a
      ..sprache = 'en'
      ..verzeichnis = {'gewoelbe': {'intro.start': 1}, 'en/ravensmoor': {'intro.start': Aufnahmen.pruefsumme('Rain.')}};
    addTearDown(() => a.sprache = 'de');
    expect(a.gibtEs('gewoelbe'), isFalse);
    expect(a.datei('ravensmoor', 'intro.start', 'Rain.'), 'assets/klang/stimme/en/ravensmoor/intro-start.ogg');
  });

  test('Was noch nicht geladen ist, gilt nicht als Aufnahme', () {
    final da = <String>{};
    final a = Aufnahmen.instanz
      ..verzeichnis = {'kapitel': {'intro.start': Aufnahmen.pruefsumme('Regen.')}}
      ..da = da.contains;
    addTearDown(() => a
      ..verzeichnis = const {}
      ..da = null);
    expect(a.datei('kapitel', 'intro.start', 'Regen.'), isNull);
    expect(a.vorhanden('kapitel', 'intro.start'), isNull);
    da.add('assets/klang/stimme/kapitel/intro-start.ogg');
    expect(a.datei('kapitel', 'intro.start', 'Regen.'), da.single);
    expect(a.vorhanden('kapitel', 'intro.start'), da.single);
  });

  test('Mehrere Felder sprechen nacheinander, keines fällt dem anderen ins Wort', () async {
    final geraet = _Geraet();
    final eins = Erzaehlerstimme(geraet), zwei = Erzaehlerstimme(geraet), drei = Erzaehlerstimme(geraet);
    final a = eins.sprich('eins'), b = zwei.sprich('zwei'), c = drei.sprich('drei');
    await pumpEventQueue();
    expect(geraet.gesprochen, ['eins']);
    // Wer wartet und abbricht, stört den Sprechenden nicht.
    zwei.stopp();
    geraet.ende();
    expect(await a, isTrue);
    expect(await b, isFalse);
    await pumpEventQueue();
    expect(geraet.gesprochen, ['eins', 'drei']);
    drei.stopp();
    expect(await c, isFalse);
    final d = eins.sprich('vier');
    await pumpEventQueue();
    geraet.ende();
    expect(await d, isTrue);
  });
}
