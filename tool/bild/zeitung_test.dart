// ignore_for_file: invalid_use_of_visible_for_testing_member
// Bilder der Zeitung: NUR=titel,kreuzwort GERAET=pc SPRACHE=en TAG=2026-12-24 flutter test --no-pub tool/bild/zeitung_test.dart
// titel: die Seite, wie sie morgens daliegt; gelesen: mit Stempeln und Löchern; fertig: nach dem Kreuzworträtsel; mappe;
// sammelband: die Hefte im Regal; heft: das vierte davon, mitten im Lesen.
// roman: der Fortsetzungsroman (ROMAN=1 der zweite); BRIEFE=krt nimmt die gedruckten Briefe, acht davon zeigen den Schluss.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte/tagesfall/tagesfall.dart';
import 'package:mordakte/zeitung/faelschung.dart';
import 'package:mordakte/zeitung/faelschung_spiel.dart';
import 'package:mordakte/zeitung/kreuzwort.dart';
import 'package:mordakte/zeitung/kreuzwort_spiel.dart';
import 'package:mordakte/zeitung/krimi.dart';
import 'package:mordakte/zeitung/roman.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';
import 'package:provider/provider.dart';

import '../../test/party_widgets/hilfe.dart';

final _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc';
final _rahmen = GlobalKey();

final _roman = int.parse(_umgebung['ROMAN'] ?? '0');

void main() {
  setUpAll(() async {
    Schonung.an = _umgebung['BROWSER'] == '1'; // Zeichnet so sparsam wie im Browser.
    await echteSchriften();
    await echteSymbole();
  });
  final spr = _umgebung['SPRACHE'] ?? 'de';

  Future<void> warte(WidgetTester t, [int n = 14]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  for (final was in _umgebung['NUR']?.split(',') ?? ['titel', 'gelesen', 'fertig', 'mappe', 'krimi', 'sammelband', 'heft', 'roman', 'kreuzwort', 'bild']) {
    testWidgets(was, (t) async {
      rootBundle.clear();
      sprache.value = spr;
      final ganz = was == 'titel' || was == 'gelesen', regal = was == 'sammelband' || was == 'heft';
      var heft = 0;
      t.view.physicalSize = (_pc ? Size(1440, ganz ? 1750 : 810) : Size(390, ganz ? 4500 : switch (was) { 'krimi' || 'heft' => 2700, 'roman' => 2600, 'sammelband' => 1900, _ => 844 })) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final woerter = <Wortkarte>[
        for (final z in File('tool/zeitung/woerter_$spr.txt').readAsLinesSync())
          if (!z.startsWith('#')) if (z.split('|') case [final a, final b]) (gitter: Kreuzwort.gitterform(a.trim()), wort: a.trim(), hinweis: b.trim()),
      ];
      final r = Kreuzwort.baue(woerter, [(gitter: 'LATERNE', wort: 'Laterne', satz: 'x')], int.parse(_umgebung['SAAT'] ?? '3'));
      final seite = ganz || was == 'fertig' || was == 'mappe' || was == 'krimi' || was == 'roman' || regal;
      if (_umgebung['TAG'] case final tag?) Nachtkalender.uhr = () => DateTime.parse(tag);
      final meta = MetaStore.memory(), h = Nachtkalender.heute;
      if (was == 'gelesen' || was == 'mappe') {
        for (final (i, k) in const ['ravensmoor_09', 'schlosskeller_09', 'geschichte_12'].indexed) {
          meta.schliesseErmittlung(k, sterne: 3, minuten: 50 + i);
        }
        for (var i = 0; i < 5; i++) {
          final k = Nachtkalender.schreibe(DateTime(h.year, h.month, h.day - i));
          meta.zeitung.merkeKreuzwort(k, 3 - i % 3, 260 + i * 40);
          if (i.isEven) meta.zeitung.merkeBild(k, 3, 90 + i * 12);
        }
        for (var i = was == 'mappe' ? 0 : 30; i < 48; i++) {
          if (i % 2 == 0) meta.zeitung.schneideAus(i);
        }
        meta.merkeNacht(Nachtkalender.kennung(h), 3);
        meta.setzeTagesfall(Tagesfall.kennung(h), 'x', 2);
      }
      if (was == 'gelesen' || was == 'krimi') {
        final woche = Nachtkalender.schreibe(Wochenkrimi.montagVon(h));
        meta.zeitung
          ..streicheVerdacht(woche, 1)
          ..streicheVerdacht(woche, 0)
          ..tippe(woche, 3, 3);
        if (_umgebung['LOESUNG'] != null) meta.zeitung.loeseKrimi(woche, richtig: true);
      }
      if (was == 'roman') {
        final j = Roman((jsonDecode(File('content/zeitung/${Roman.name(_roman)}.json').readAsStringSync()) as Map).cast(), spr, nr: _roman), briefe = _umgebung['BRIEFE'] ?? '';
        for (final (i, b) in briefe.split('').indexed) {
          if (j.luecke(i) case final l?) meta.zeitung.setzeWort(_roman, l.name, (i + 1) % 3);
          meta.zeitung.druckeBrief(_roman, b);
        }
        if (j.schluss(meta.zeitung.roman(_roman)) case final s?) meta.zeitung.merkeSchluss(_roman, s);
      }
      if (regal) {
        final band = Krimivorrat(jsonDecode(File('content/zeitung/krimi.json').readAsStringSync()).cast<Map<String, dynamic>>(), spr).sammelband(h);
        for (final (i, k) in band.take(4).indexed) {
          meta.zeitung
            ..schlageAuf(k.kennung, 2 + i)
            ..streicheVerdacht(k.kennung, k.teile[1].frei.firstOrNull ?? 0);
          heft = k.nummer!;
          if (i < 3) meta.zeitung..tippe(k.kennung, i == 1 ? (k.wars + 1) % 5 : k.wars, 2 + i)..loeseKrimi(k.kennung, richtig: i != 1);
        }
      }
      await t.pumpWidget(RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(value: meta, child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: Locale(spr),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: seite
              ? ZeitungSeite(spiel: regal ? 'sammelband' : (was == 'krimi' ? was : (was == 'roman' ? Roman.name(_roman) : null)), zurueck: '/')
              : was == 'bild'
              ? FaelschungSpiel(bild: Faelschung.baue(int.parse(_umgebung['SAAT'] ?? '3')), titel: 'Original und Fälschung', text: 'Unser Fotograf war auf dem Flohmarkt.', onFertig: (_, _) {}, onZu: () {})
              : KreuzwortSpiel(raetsel: r, titel: 'Kreuzworträtsel', onStand: (_, _) {}, onFertig: (_) {}, onZu: () {}),
        )),
      ));
      await warte(t);
      if (seite) {
        if (was == 'mappe') {
          await t.ensureVisible(find.byKey(const ValueKey('zeitung-mappe')));
          await warte(t);
          await t.tap(find.byKey(const ValueKey('zeitung-mappe')));
        }
        if (was == 'heft') await t.tap(find.byKey(ValueKey('heft-$heft')));
        if (was == 'fertig') {
          await t.tap(find.byKey(const ValueKey('zeitung-kreuzwort')));
          await warte(t);
          final s = t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel)), k = s.widget.raetsel;
          for (final (w, e) in k.eintraege.indexed) {
            if (find.byType(KreuzwortSpiel).evaluate().isEmpty) break;
            s.probiere(w, e.karte.gitter);
            await t.pump(const Duration(milliseconds: 60));
          }
          await warte(t, 40);
        }
      } else if (was == 'kreuzwort') {
        final s = t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel));
        for (var w = 0; w < 5; w++) {
          for (final c in r.eintraege[w].karte.gitter.split('')) {
            s.probiere(w, c);
            await t.pump(const Duration(milliseconds: 60));
          }
        }
        s.probiere(7, 'QX');
      } else {
        final s = t.state<FaelschungSpielState>(find.byType(FaelschungSpiel));
        for (final u in s.widget.bild.unterschiede.take(int.parse(_umgebung['ZAHL'] ?? '3'))) {
          s.tippe(u.mitte);
        }
      }
      await warte(t, 20);
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/zeitung_$was${_pc ? '_pc' : ''}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
