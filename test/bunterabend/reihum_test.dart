// „Der bunte Abend“ an einem einzigen Gerät: Es wandert, und vor jedem Geheimnis steht, wer es bekommt.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/teile.dart' show Geheimblatt, Verdachtswahl;
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/reihum_seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/bunterabend/vorhang/notizbuch.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';
import 'mitspieler.dart';
import 'reihum_hilfe.dart';

/// Mehr als fünf kleine Nummern passen auch in den langen Abend nicht. Diese beiden kommen erst hinter dem Vorhang dran,
/// die anderen beiden spielt seite_test.
const _kleineSpaeter = {Nummernart.glas, Nummernart.zwoelf}, _anderswo = {Nummernart.fehlt, Nummernart.applaus};

/// Die erste Saat, bei der nichts doppelt ist, [ohne] fehlt und alles aus [dabei] vorkommt.
(int, List<Nummernart>) _programm(Abendlaenge wie, Set<Nummernart> ohne, {Set<Nummernart> dabei = const {}}) {
  for (var saat = 0; ; saat++) {
    final p = wie.programm(4, math.Random(saat), einGeraet: true);
    if (p.toSet().length == p.length && !p.any(ohne.contains) && p.toSet().containsAll(dabei)) return (saat, p);
  }
}

void main() {
  setUpAll(echteSchriften);
  final vorrat = vorratVonPlatte('de');

  test('Mit einem Gerät steht nichts im Programm, was alle zugleich brauchen, und erst drei Leute fangen an', () {
    for (var saat = 0; saat < 60; saat++) {
      for (final laenge in Abendlaenge.values) {
        final p = laenge.programm(3 + saat % 6, math.Random(saat), einGeraet: true);
        expect(p.length, laenge.muster.length);
        expect(p.where((n) => !n.reihum), isEmpty);
      }
    }
    final t = Buntertisch(vorrat.regeln);
    List<Object?> los() => ['los', 1, 0, 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, 'de', -1, 1];
    t.wende((von: 'a', was: ['sitz', ['a', 'A'], ['b', 'B']]));
    expect(t.wende((von: 'a', was: los())), isFalse);
    t.wende((von: 'a', was: ['sitz', ['a', 'A'], ['b', 'B'], ['c', 'C']]));
    expect(t.wende((von: 'a', was: los())), isTrue);
  });

  Future<(MetaStore, BunterabendReihumSeiteState)> oeffne(WidgetTester t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben';
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: BunterabendReihumSeite(vorrat: vorrat)),
    ));
    await t.pump(const Duration(milliseconds: 400));
    return (meta, t.state<BunterabendReihumSeiteState>(find.byType(BunterabendReihumSeite)));
  }

  Reihumspiel spiel(WidgetTester t, int saat) => Reihumspiel(t, vorrat, math.Random(saat), pruefe: (wer) {
    // Zwischen zwei Leuten liegt nichts Geheimes offen.
    expect(find.byType(Geheimblatt), findsNothing);
    expect(find.byType(Verdachtswahl), findsNothing);
    expect(find.byType(Notizbuch), findsNothing);
  });

  testWidgets('Ein ganzer Abend zu viert, das Gerät wandert, und ein unterbrochener geht weiter', (t) async {
    final (meta, seite) = await oeffne(t);
    final s = spiel(t, 3);
    expect(s.zeigt('reihum-weiterspielen'), isFalse);
    await s.tippe('reihum-los');
    expect(seite.runde!.gaeste.length, 4);
    await s.warte(6);
    // Ein Programm, in dem nichts doppelt vorkommt: alle großen Nummern und fünf kleine.
    final programm = _programm(Abendlaenge.lang, {..._kleineSpaeter, ..._anderswo}), saat = programm.$1;
    s.seite.ziehFrei(['los', saat, Abendlaenge.lang.index, 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, 'de', -1, 1]);
    await s.warte(4);
    expect((s.tisch.laeuft, s.tisch.leute.length, s.tisch.einGeraet), (true, 4, true));
    await s.tippe('bunt-weiter');
    expect(s.tisch.phase, Buntphase.zwischen, reason: 'ein Tipper gilt für alle');
    // Hinaus und wieder herein.
    final vorher = s.tisch.schritt;
    s.seite.raus();
    await s.warte(6);
    await s.tippe('reihum-weiterspielen');
    await s.warte(4);
    expect((s.tisch.schritt, s.tisch.phase), (vorher, Buntphase.zwischen));

    await s.spiele();
    expect(s.gespielt.toSet(), programm.$2.toSet());
    expect(s.gespielt.toSet(), {for (final n in Nummernart.values) if (n.reihum && !_kleineSpaeter.contains(n) && !_anderswo.contains(n)) n});
    expect(s.uebergaben.length, 4, reason: 'alle hatten das Gerät einmal');
    expect(s.zeigt('bunt-ende'), isTrue);
    expect(meta.bunterabend.abende, 1);
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.leute.length), ('bunterabend', 4), reason: 'die einzelnen Nummern zählen nicht für sich');
    expect(meta.ermittlungsStand(rundenPlatz(RundenKapitel.bunterabend)), isNull, reason: 'ein fertiger Abend liegt nicht mehr herum');
    await s.tippe('bunt-nochmal');
    expect(s.tisch.laeuft, isTrue);
    await t.pumpWidget(const SizedBox());
    // Philomenas letzte Atempause läuft noch aus.
    await t.pump(const Duration(seconds: 8));
  });

  testWidgets('Hinter dem Vorhang an einem Gerät: Was jemand behält, sehen die anderen nicht', (t) async {
    final (meta, _) = await oeffne(t);
    final s = spiel(t, 5);
    await s.tippe('reihum-los');
    await s.warte(6);
    s.seite.ziehFrei(['los', _programm(Abendlaenge.staffel, const {}, dabei: _kleineSpaeter).$1, Abendlaenge.staffel.index, 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, 'de', 0, 1]);
    await s.warte(4);
    var behalten = 0;
    final merkt = Reihumspiel(t, vorrat, math.Random(5), pruefe: s.pruefe, zeige: (was) async {
      if (!was.startsWith('ansage')) return;
      final buch = t.widget<Notizbuch>(find.byType(Notizbuch));
      expect(buch.funde.length, s.tisch.funde.where((f) => f.gezeigt).length);
      expect(buch.onStrich, isNull);
      behalten = s.tisch.funde.where((f) => !f.gezeigt).length;
    });
    await merkt.spiele();
    expect(behalten, greaterThan(0));
    expect((s.tisch.funde.length, meta.bunterabend.richtig(0)), (6, true));
    await t.pumpWidget(const SizedBox());
  });
}
