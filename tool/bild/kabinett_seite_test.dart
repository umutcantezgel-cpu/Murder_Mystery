// Bildwerkstatt: das Rätselkabinett selbst. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/kabinett_seite_test.dart   →  build/bild/schrank_<was>[_pc].png
//   GERAET=pc quer, NUR=schrank,lade,stempel,tag,runde, SPRACHE=en.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/kabinett/kabinett_seite.dart';
import 'package:mordakte/kabinett/turnier.dart';
import 'package:mordakte/kabinett/turnier_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc';

/// Ein Stand mitten in der Geschichte, mit Stempeln in vielen Schubladen.
MetaStore _stand() {
  final m = MetaStore.memory(), alle = jsonDecode(File('content/ermittlung/raetsel.json').readAsStringSync()) as Map;
  var i = 0;
  for (final e in alle.entries.take(60)) {
    m.schliesseErmittlung(e.key as String, sterne: 3, minuten: 50);
    for (final r in (e.value as List).cast<List<Object?>>()) {
      if (i++ % 3 > 0) m.kabinett.merkeStempel('${e.key}.${r[0]}', 1 + i % 3);
    }
  }
  for (final (art, n) in const [('lampen', 14), ('gitter', 5), ('sterne', 3)]) {
    for (var j = 0; j < n; j++) {
      m.kabinett.merkeFrisch(art, 1 + j % 3, 3);
    }
  }
  final h = Nachtkalender.heute;
  for (var t = 1; t < 4; t++) {
    for (var s = 0; s < 5; s++) {
      m.kabinett.merkeTag(Nachtkalender.schreibe(DateTime(h.year, h.month, h.day - t)), s, 3, 60);
    }
  }
  for (final (s, g) in const [(0, 3), (1, 2)]) {
    m.kabinett.merkeTag(Nachtkalender.schreibe(h), s, g, 70);
  }
  return m;
}

void main() {
  setUpAll(() async {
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

  for (final was in _umgebung['NUR']?.split(',') ?? ['schrank', 'lade', 'stempel', 'tag', 'runde', for (var i = 1; i < 6; i++) 'turnier$i']) {
    testWidgets(was, (t) async {
      rootBundle.clear();
      sprache.value = spr;
      final lang = was == 'schrank' && !_pc;
      t.view.physicalSize = (_pc ? Size(1440, was == 'schrank' ? 1700 : 900) : Size(390, lang ? 2500 : 844)) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: _stand(),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: KabinettSeite(zurueck: '/', turnier: was.startsWith('turnier'), fach: was == 'lade' ? 'gitter' : null, aufgabe: was == 'stempel' ? 'lampen-3-7' : null, tag: was == 'tag' || was == 'runde' ? 'heute' : null),
          ),
        ),
      ));
      await warte(t);
      Future<void> loese(int guete) async {
        t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onFertig(HandgriffErgebnis(geschafft: true, guete: guete));
        await warte(t);
      }

      // Eins stellt auf, zwei sucht aus, drei reicht weiter, vier zählt, fünf ehrt.
      if (was.startsWith('turnier')) {
        final weit = int.parse(was.substring(7)), seite = t.state<TurnierSeiteState>(find.byType(TurnierSeite));
        Future<void> tippe(String key) async {
          await t.ensureVisible(find.byKey(ValueKey(key)));
          await warte(t, 4);
          await t.tap(find.byKey(ValueKey(key)));
          await warte(t);
        }

        for (var i = 0; i < 2; i++) {
          await tippe('turnier-dazu');
        }
        if (weit > 1) await tippe('turnier-los');
        var zug = 0;
        while (weit > 2 && seite.turnier!.phase != TurnierPhase.ende) {
          final phase = seite.turnier!.phase;
          if (weit == 3 && zug == 6 || weit == 4 && zug == 8 && phase == TurnierPhase.stand) break;
          if (phase == TurnierPhase.aussuchen) await tippe('turnier-lade-0');
          if (phase == TurnierPhase.stand) await tippe('turnier-weiter');
          if (phase == TurnierPhase.spielen) {
            await tippe('turnier-bereit');
            await loese(const [3, 1, 2, 3, 2, 2, 3][zug++ % 7]);
          }
        }
        await warte(t, 24);
        FocusManager.instance.primaryFocus?.unfocus();
        await warte(t, 4);
      }
      if (was == 'stempel' || was == 'tag') await loese(3);
      if (was == 'runde') {
        for (var i = 0; i < 3; i++) {
          if (i > 0) {
            await t.tap(find.byKey(const ValueKey('kab-weiter')));
            await warte(t);
          }
          await loese(3);
        }
      }
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/schrank_$was${_pc ? '_pc' : ''}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
