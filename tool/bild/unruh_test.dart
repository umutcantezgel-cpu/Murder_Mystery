// Bildwerkstatt: „Das Haus Unruh“ ohne Verbindung. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/unruh_test.dart   →  build/bild/unruh_<was>[_pc][_klein][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, SPRACHE=en, NUR=werke|buch|seiten|glas nur ein Teil, SAAT=7 andere Schränke.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte/unruh/handbuchseite.dart';
import 'package:mordakte/unruh/haus.dart';
import 'package:mordakte/unruh/hausspiel.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte/unruh/uhr.dart';
import 'package:mordakte/unruh/unruh_seite.dart';
import 'package:mordakte/unruh/vorrat.dart';
import 'package:mordakte/unruh/werk.dart';
import 'package:mordakte/unruh/werke/glocke.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de', _nur = _umgebung['NUR'], _saat = int.parse(_umgebung['SAAT'] ?? '11');

Unruhvorrat vorratVonPlatte(String spr) {
  Map<String, dynamic> j(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;
  return Unruhvorrat(j('content/unruh/vorrat.json'), Zeugenvorrat(j('content/augenzeuge/vorrat.json'), spr), spr);
}

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  late WidgetTester t;
  late MetaStore meta;
  final vorrat = vorratVonPlatte(_spr);

  void bereite(WidgetTester w) {
    t = w;
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    meta = MetaStore.memory()..name = 'Ben';
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
  }

  Future<void> zeige(Widget seite) => t.pumpWidget(
    RepaintBoundary(
      key: _rahmen,
      child: ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'unruh', child: seite)),
      ),
    ),
  );

  Future<void> warte([int mal = 6]) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> bild(String was) => t.runAsync(() async {
    final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
    final png = await b.toByteData(format: ui.ImageByteFormat.png);
    File('build/bild/unruh_$was${_pc ? '_pc' : ''}${_klein ? '_klein' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    b.dispose();
  });

  Future<void> tippe(String key) async {
    // Allein liegen Schrank und Handbuch nebeneinander, die Tür gibt es darum zweimal.
    final wo = find.byKey(ValueKey(key)).hitTestable();
    if (wo.evaluate().isEmpty) await t.ensureVisible(find.byKey(ValueKey(key)));
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await warte(1);
    await t.tap(wo);
    await warte(4);
  }

  Haustisch gedeckt(String plan, {String wer = 'ich', int leute = 2}) {
    final h = Haustisch()..wende((von: 'ich', was: ['sitz', ['ich', 'Ben'], ['b', 'Mira'], if (leute > 2) ['c', 'Ole']]));
    h.wende((von: 'ich', was: ['plan', h.schritt, plan, _saat, _spr, Haustisch.fassung, wer]));
    for (final (id, _) in [...h.sitze]) {
      h.wende((von: id, was: ['bereit', h.schritt]));
    }
    return h;
  }

  Widget spiel(Haustisch h, Schrankuhr uhr) => StatefulBuilder(
    builder: (context, setze) => Hausspiel(key: ValueKey(h.hashCode), tisch: h, vorrat: vorrat, uhr: uhr, ich: 'ich', namen: const {'ich': 'Ben', 'b': 'Mira', 'c': 'Ole'}, onZu: () {}, onTu: (fach, seite, was) => setze(() => h.wende((von: seite == Seite.schrank ? h.amSchrank : 'ich', was: ['tu', h.schritt, h.taten(seite == Seite.schrank ? h.amSchrank : 'ich'), fach, seite.index, uhr.rest.value, was])))),
  );

  testWidgets('Alle Werke am Schrank', (w) async {
    bereite(w);
    final da = <Werk>{}, uhr = Schrankuhr();
    for (final plan in ['h24', 'h22', 'h23', 'h16', 'h18']) {
      final h = gedeckt(plan);
      uhr.rest.value = h.rest;
      await zeige(spiel(h, uhr));
      for (final (i, f) in h.schrank!.faecher.indexed) {
        if (!da.add(f.werk)) continue;
        await t.tap(find.byKey(ValueKey('fach-$i')));
        await warte(5);
        if (f.werk == Werk.glocke) {
          final g = await t.startGesture(t.getCenter(find.byKey(const ValueKey('glocke-knopf'))));
          await warte(8);
          await bild('w_${f.werk.name}');
          uhr.rest.value = [for (var s = 200; s > 0; s--) if ((f as Glockenfach).steht(s)) s].first;
          await g.up();
          await warte(4);
          await bild('w_${f.werk.name}_2');
          continue;
        }
        if (f.werk == Werk.spieluhr) {
          await tippe('kurbel');
          await warte(12);
        }
        await bild('w_${f.werk.name}');
        final (seite, was) = f.loesung(60);
        if (seite == Seite.schrank && f.werk != Werk.mosaik && f.werk != Werk.hebel) {
          h.wende((von: 'ich', was: ['tu', h.schritt, h.taten('ich'), i, 0, 60, was]));
          await zeige(spiel(h, uhr));
          await warte(3);
          await bild('w_${f.werk.name}_2');
        }
      }
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }, skip: _nur != null && _nur != 'werke');

  testWidgets('Alle Seiten im Handbuch', (w) async {
    bereite(w);
    final uhr = Schrankuhr(), h = gedeckt('h22', wer: 'b');
    uhr.rest.value = h.rest;
    await zeige(spiel(h, uhr));
    await warte(4);
    for (final x in Werk.values) {
      final wo = find.byKey(ValueKey('reiter-${x.name}'));
      await warte(2);
      await t.tap(wo);
      await warte(3);
      if (x == Werk.papagei) {
        await tippe('sagt-4');
        await tippe('schild-9');
      }
      if (x == Werk.maus) await tippe('plan-2');
      if (x == Werk.mosaik) await tippe('muster-1');
      if (x == Werk.rohrpost) await tippe('schluessel-3');
      if (x == Werk.kommode) await tippe('platz-0-2');
      await bild('b_${x.name}');
    }
    final drei = gedeckt('h22', wer: 'b', leute: 3);
    await zeige(spiel(drei, uhr));
    await warte(4);
    await bild('b_zu_dritt');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }, skip: _nur != null && _nur != 'buch');

  testWidgets('Die Seiten drum herum', (w) async {
    bereite(w);
    await zeige(UnruhSeite(zurueck: '/', vorrat: vorrat, saat: _saat));
    await warte(8);
    await bild('s_haus_neu');
    for (var i = 1; i < 21; i++) {
      meta.unruh.merke('h$i', 1 + i % 3);
      meta.unruh.lies(i - 1, i.isEven ? Seite.values : [Seite.schrank]);
    }
    await warte(4);
    await bild('s_haus');
    await tippe('unruh-briefe');
    await bild('s_briefe');
    final seite = t.state<UnruhSeiteState>(find.byType(UnruhSeite))..waehle(Bauplan.haus[20]);
    await warte(4);
    await bild('s_wahl');
    await tippe('weg-zweites');
    await bild('s_zweites');
    seite.waehle(Bauplan.haus[20]);
    await warte(2);
    await tippe('weg-allein');
    await bild('s_allein');
    await tippe('unruh-los');
    await bild('s_spiel');
    final h = seite.tisch!;
    await tippe('hinueber');
    await bild('s_spiel_buch');
    while (h.phase == Hausphase.spielt) {
      final (fach, s, was) = h.schrank!.naechster(200)!;
      final f = h.schrank!.faecher[fach], rest = f is Glockenfach && f.halten ? [for (var r = 200; r > 0; r--) if (f.steht(r)) r].first : 200;
      h.wende((von: 'ich', was: ['tu', h.schritt, h.taten('ich'), fach, s.index, rest, was]));
    }
    seite.uhr.halt();
    // ignore: invalid_use_of_protected_member
    seite.setState(() {});
    await warte(4);
    await bild('s_offen');
    await zeige(HandbuchSeite(vorrat: vorrat));
    await warte(4);
    await bild('s_auflage');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }, skip: _nur != null && _nur != 'seiten');
}
