// Die freie Altstadt: Jede Lage hat ihre Musik und ihre Straße, und was an
// einem Fleck klingt, liegt als Datei vor.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/stadtklang.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show musikDatei, musikNurGross;

const _zeiten = ['tag', 'daemmerung', 'abend'], _wetter = ['clear', 'rain', 'fog', 'snow'];

bool _da(String name) => File('assets/klang/${musikDatei(name)}').existsSync();

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  for (final (geraet, gross) in const [(TargetPlatform.windows, true), (TargetPlatform.android, false)]) {
    test('Jede Lage klingt, ${geraet.name}', () {
      debugDefaultTargetPlatformOverride = geraet;
      for (final zeit in _zeiten) {
        for (final wetter in _wetter) {
          for (final (fest, danach) in const [(false, false), (true, false), (false, true)]) {
            final lage = Stadtklang.lage(zeit: zeit, wetter: wetter, fest: fest, danach: danach);
            for (final b in [
              kapitelKlang('altstadt', Kapitelszene.erkunden, kapitel: lage),
              kapitelKlang('altstadt', Kapitelszene.gespraech, kapitel: lage),
              kapitelKlang('beschattung', Kapitelszene.schleichen, kapitel: lage, druck: 0.5),
            ]) {
              for (final m in [b.musik!, ...b.wechsel]) {
                expect(_da('musik_$m'), isTrue, reason: '$lage $m');
                if (!gross) expect(musikNurGross, isNot(contains(m)), reason: lage);
              }
              expect(_da(b.atmosphaere!), isTrue, reason: '$lage ${b.atmosphaere}');
            }
          }
        }
      }
    });
  }

  test('Leute hört man nur, solange sie etwas Hörbares tun', () {
    Hoerbar wer(String id, {String? tut, String? moment, bool geht = false}) => (id: id, x: 20, y: 20, geht: geht, tut: tut, moment: moment);
    List<String> laute(Hoerbar h, [String lage = 'tag/clear/-']) => [for (final (n, _, _) in Stadtklang.laute([h], x: 20, lage: lage)) n];
    expect(laute(wer('ilja', tut: 'jubel', moment: 'geige')), contains('quelle_geige'));
    expect(laute(wer('ilja', geht: true)), isNot(contains('quelle_geige')));
    expect(laute(wer('viktor', tut: 'reden', moment: 'kasper')), contains('quelle_kasper'));
    expect(laute(wer('gustl')), contains('quelle_fegen'));
    expect(laute(wer('gustl'), 'abend/clear/-'), isNot(contains('quelle_fegen')));
    expect(laute(wer('berta'), 'tag/snow/-'), isNot(contains('quelle_marktbrunnen')));
    for (final zeit in _zeiten) {
      for (final wetter in _wetter) {
        for (final n in laute(wer('rosa', tut: 'tanz'), '$zeit/$wetter/-')) {
          expect(_da(n), isTrue, reason: n);
        }
      }
    }
  });
}
