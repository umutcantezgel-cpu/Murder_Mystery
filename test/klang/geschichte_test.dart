import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show musikDatei;

void main() {
  test('Zu jeder Szene eines Kapitels gibt es Musik und Atmosphäre, in jeder Akte und ohne', () {
    // Am PC sind auch die vierten Stücke dabei.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    bool da(String name) => File('assets/klang/${musikDatei(name)}').existsSync();
    for (final akte in [...akteKlang.keys, null, 'noch_ohne_musik']) {
      for (final s in Kapitelszene.values) {
        final b = kapitelKlang(akte, s, druck: 1);
        expect(da('musik_${b.musik}'), isTrue, reason: '$akte $s');
        if (b.zweispurig) expect(da('musik_${b.musik}_spannung'), isTrue, reason: '$akte $s');
        for (final w in b.wechsel) {
          expect(da('musik_$w'), isTrue, reason: '$akte $s');
        }
        if (b.atmosphaere != null) expect(da(b.atmosphaere!), isTrue, reason: '$akte $s');
      }
    }
    expect(kapitelKlang('siegel', Kapitelszene.erkunden).wechsel, contains('siegel_nacht'));
    // Bei Tag klingt die Grabung anders, und der Nachtexpress steht.
    expect(kapitelKlang('siegel', Kapitelszene.erkunden, tag: true).atmosphaere, 'atmo_grabung');
    expect(kapitelKlang('siegel', Kapitelszene.erkunden).atmosphaere, 'atmo_wueste');
    expect(kapitelKlang('nachtexpress', Kapitelszene.erkunden, kapitel: 'nachtexpress_04').atmosphaere, 'atmo_schneezug');
    for (final MapEntry(key: kapitel, value: musik) in kapitelVerhoer.entries) {
      expect(kapitelKlang('detektei', Kapitelszene.verhoer, kapitel: kapitel).musik, musik);
      expect(da('musik_$musik') && da('musik_${musik}_spannung'), isTrue, reason: kapitel);
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(kapitelKlang('siegel', Kapitelszene.erkunden).wechsel, isNot(contains('siegel_nacht')));
    expect(kapitelKlang('detektei', Kapitelszene.verhoer, kapitel: 'geschichte_04').musik, 'verhoer');
    for (final nr in ['', for (var i = 1; i <= 8; i++) '$i']) {
      expect(da('stich_radio$nr'), isTrue);
    }
  });

  testWidgets('Der Druck im Verhör blendet die zweite Spur ein, ein Rätsel darüber gibt die Musik zurück', (t) async {
    final r = Musikregie.instanz..beginnen();
    Widget bild({double druck = 0, bool raetsel = false}) => Column(
          children: [
            KapitelMusik(akte: 'ravensmoor', szene: Kapitelszene.verhoer, druck: druck, child: const SizedBox()),
            if (raetsel) const KapitelMusik(akte: 'ravensmoor', szene: Kapitelszene.raetsel, child: SizedBox()),
          ],
        );
    await t.pumpWidget(bild());
    expect((r.bild.musik, r.bild.spannung), ('verhoer_schloss', 0));
    await t.pumpWidget(bild(druck: 0.8));
    expect((r.bild.musik, r.bild.spannung), ('verhoer_schloss', 0.8));
    await t.pumpWidget(bild(druck: 0.8, raetsel: true));
    expect(r.bild.musik, 'raetsel');
    await t.pumpWidget(bild(druck: 0.9));
    expect((r.bild.musik, r.bild.spannung), ('verhoer_schloss', 0.9));
    await t.pumpWidget(const SizedBox());
    expect(r.bild.musik, 'detektei');
  });

  test('Orte je Kapitel gibt es als Datei, und im Sturm klingt es nach Sturm', () {
    for (final ort in {...kapitelOrt.values, ...kapitelGrund.values, ...tagOrt.values, ...schauplatz.values, for (final w in kapitelWende.values) ...w.map((x) => x.$2).nonNulls}) {
      expect(File('assets/klang/${musikDatei(ort)}').existsSync(), isTrue, reason: ort);
    }
    final erreicht = <String>{};
    String? ort() => kapitelKlang('siegel', Kapitelszene.erkunden, kapitel: 'siegel_06', wende: wendeOrt('siegel_06', erreicht.contains)).atmosphaere;
    expect(ort(), 'atmo_wueste');
    erreicht.add('ereignis:e_wind');
    expect(ort(), 'atmo_sandsturm');
    erreicht.add('ereignis:e_ruhe');
    expect(ort(), 'atmo_wueste');
  });

  test('ein eigener Schauplatz behält die Musik seiner Akte', () {
    final k = kapitelKlang('gefaengnis', Kapitelszene.erkunden, kapitel: 'ravensmoor_09');
    expect((k.musik, k.atmosphaere, k.ortGilt), ('ravensmoor', 'atmo_gefaengnis', true));
    // Ohne Kapitel, etwa im Finale: das Büro der großen Geschichte, aber derselbe Ort.
    final f = kapitelKlang('gefaengnis', Kapitelszene.erkunden, kapitel: 'geschichte_09');
    expect((f.musik, f.atmosphaere), ('detektei', 'atmo_gefaengnis'));
  });
}
