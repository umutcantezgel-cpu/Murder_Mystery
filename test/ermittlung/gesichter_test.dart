// Im Gespräch rücken die Figuren zusammen, wenn ein langer Satz mehr Platz braucht. Im Browser
// darf dafür kein Gesicht neu gemalt werden: Ohne Grafikkarte dauerte das bei jedem „Weiter“ zwei
// Sekunden.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

const _leute = <String, Sprecher>{
  'ich': (name: 'Ich', rolle: '', look: LookDef(coat: '#30406a', hat: 'none', hair: '#5a3a20')),
  'anna': (name: 'Anna', rolle: '', look: LookDef(coat: '#6a3040', hat: 'none', hair: '#d0b080')),
  'milo': (name: 'Milo', rolle: '', look: LookDef(coat: '#306a40', hat: 'fedora', hair: '#202020')),
};

void main() {
  setUp(() => Schonung.an = true);
  tearDown(() => Schonung.an = false);

  testWidgets('Nach „Weiter“ wird kein Gesicht neu gemalt, auch nicht für wer zum ersten Mal spricht', (t) async {
    final lang = 'Das war ein langer Abend, und niemand hat gesehen, wer den Schlüssel nahm. ' * 4;
    await zeigeImThema(
      t,
      (_) => Lesung(
        zeilen: [
          const Zeile('Guten Abend.', wer: 'anna'),
          Zeile(lang, wer: 'ich'),
          const Zeile('Nein.', wer: 'milo'),
          Zeile(lang, wer: 'anna'),
        ],
        sprecher: (w) => _leute[w],
        ich: _leute['ich']!,
        onFertig: () {},
      ),
      groesse: const Size(1280, 720),
    );
    await t.pump(const Duration(milliseconds: 100));
    Set<double> groessen() => {for (final p in t.widgetList<LebendesPortrait>(find.byType(LebendesPortrait))) p.size};
    final anfangs = groessen();
    expect(anfangs, hasLength(1));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final vorher = LebendesPortrait.gemalt;
    final gesehen = {...anfangs};
    for (var i = 0; i < 3; i++) {
      await t.tap(find.text('Weiter'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      gesehen.addAll(groessen());
    }
    expect(gesehen.length, greaterThan(1), reason: 'der lange Satz rückt die Figuren zusammen');
    expect(LebendesPortrait.gemalt, vorher);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
