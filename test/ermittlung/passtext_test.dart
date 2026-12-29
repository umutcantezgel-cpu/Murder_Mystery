import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/passtext.dart';
import 'package:mordakte/ermittlung/rueckblick.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/stil.dart';

import '../schriften.dart';

/// Die längsten Texte aller Kapitel, deutsch und englisch.
List<Fakt> _lange() {
  final fakten = <Map<String, Object?>>[];
  for (final d in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/\d\d\.json$').hasMatch(f.path))) {
    final akte = d.parent.path.split('/').last;
    final en = (jsonDecode(File('content/sprachen/en/ermittlung_$akte.json').readAsStringSync()) as Map)['texte'] as Map;
    for (final f in (jsonDecode(d.readAsStringSync()) as Map)['fakten'] as List) {
      for (final m in [f as Map, {...f, 'titel': en[f['titel']] ?? f['titel'], 'text': en[f['text']] ?? ''}]) {
        if ((m['text'] as String? ?? '').length > 205) fakten.add({...m.cast<String, Object?>(), 'id': 'f${fakten.length}'});
      }
    }
  }
  return Kapitel({'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1, 'start': 'a', 'fakten': fakten, 'ziele': const []}).fakten.toList();
}

void main() {
  setUpAll(ladeSchriften);

  testWidgets('Im Rückblick reißt am kleinen Handy kein Text ab', (t) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final lange = _lange();
    expect(lange.length, greaterThan(50));
    final ab = <String>[];
    // Mit Ziel folgt noch ein Bild, ohne steht unter dem Text schon der Knopf.
    for (final ziel in ['Weiter', null]) {
      for (final f in lange) {
        await t.pumpWidget(MaterialApp(
          theme: buildMordakteTheme(),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: RueckblickFenster(key: UniqueKey(), titel: 'T', bilder: [(fakt: f, wer: null, wo: null)], kulisse: 'siegel', ziel: ziel, onFertig: () {}),
        ));
        final p = t.renderObject<RenderParagraph>(find.descendant(of: find.byType(Passtext), matching: find.byType(RichText)));
        if (p.didExceedMaxLines || p.size.height < p.getMaxIntrinsicHeight(p.size.width) - 1) ab.add('$ziel: ${f.text}');
      }
    }
    expect(t.takeException(), isNull);
    expect(ab, isEmpty);
    await t.pumpWidget(const SizedBox());
  });
}
