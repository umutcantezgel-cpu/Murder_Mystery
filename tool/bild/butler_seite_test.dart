// Bildwerkstatt: alle Seiten von „Der Butler war’s!“, vom Empfang bis zur Siegerehrung.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/butler_seite_test.dart   →  build/bild/bus_<szene>_<nr>_<was>[_pc][_quer][_en].png
//   GERAET=pc quer, KLEIN=1 klein, QUER=1 Handy quer, SPRACHE=en, SZENE=seiten,dienst,duell,reihum (sonst alles).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/ablaeufe.dart';
import 'package:mordakte/butler/butler_seite.dart';
import 'package:mordakte/butler/dienst.dart';
import 'package:mordakte/butler/spielwerk.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/butler/koenner.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _quer = _umgebung['QUER'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _nur = _umgebung['SZENE']?.split(',');
final _v = Butlervorrat(jsonDecode(File('content/butler/vorrat.json').readAsStringSync()) as Map<String, Object?>, _spr);

void main() {
  setUpAll(echteSchriften);

  void szene(String name, Future<void> Function(Bilder b) tu) {
    if (_nur != null && !_nur!.contains(name)) return;
    testWidgets(name, variant: TargetPlatformVariant.only(_pc ? TargetPlatform.windows : TargetPlatform.android), (t) async {
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      sprache.value = _spr;
      final g = _pc ? (_klein ? const Size(1280, 720) : const Size(1440, 900)) : (_klein ? const Size(360, 640) : const Size(390, 844));
      t.view.physicalSize = (_quer ? g.flipped : g) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await tu(Bilder(t, name));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }

  Dienst gespielt(Dienstplan p, {bool Function(int)? patzt}) {
    final d = Dienst(p);
    spiele(Spielwerk(Dienstlauf(d, _v, lookupL(Locale(_spr)), kennt: (_) => true)), patzt: [patzt ?? (_) => false]);
    return d;
  }

  MetaStore weit(int abende, {bool ende = false}) {
    final m = MetaStore.memory();
    for (final a in _v.abende.take(abende)) {
      m.butler.merke(gespielt(Dienstplan.fuerAbend(a), patzt: (n) => a.nr.isOdd && n == 2));
    }
    if (ende) m.butler.merkeEnde();
    return m;
  }

  szene('seiten', (b) async {
    await b.auf(MetaStore.memory());
    await b.bild('neu');
    await b.runter(700);
    await b.bild('neu_unten');
    final m = weit(4);
    for (final (wo, name, runter) in [(ButlerWo.abende, 'abende', 0.0), (ButlerWo.vor, 'vor', 0.0), (ButlerWo.uebung, 'uebung', 500.0), (ButlerWo.reihum, 'reihum', 0.0), (ButlerWo.duell, 'duell', 0.0), (ButlerWo.schluss, 'schluss', 500.0)]) {
      await b.auf(m);
      b.seite.geh(wo, abend: 4);
      await b.warte(4);
      await b.bild(name);
      if (runter > 0) {
        await b.runter(runter);
        await b.bild('${name}_unten');
      }
    }
    for (final (d, name) in [
      (gespielt(Dienstplan.fuerAbend(_v.abende[4])), 'nach_gut'),
      (gespielt(Dienstplan.fuerAbend(_v.abende[5]), patzt: (n) => n.isEven), 'nach_schlecht'),
      (gespielt(Dienstplan.fuerTag(DateTime(2027, 1, 4)), patzt: (n) => n == 3), 'nach_tag'),
      (gespielt(Dienstplan.ohneEnde(4), patzt: (n) => n > 27), 'nach_ohneende'),
    ]) {
      await b.auf(m);
      b.seite.geh(ButlerWo.nach, mit: d);
      await b.warte(4);
      await b.bild(name);
      await b.runter(600);
      await b.bild('${name}_unten');
    }
    final l = lookupL(Locale(_spr)), r = Reihumlauf(['Ada', 'Bo', 'Cyrill', 'Dominika'], _v, l, 5), d = Duelllauf(['Ada', 'Bo'], _v, l, 9);
    spiele(Spielwerk(r), patzt: [(_) => r.dran == 0 || r.dran == 1 && r.runde > 3 || r.dran == 3 && r.runde > 5]);
    spiele(Spielwerk(d), patzt: [(_) => false, (n) => n.isEven]);
    final leute = vorratVonPlatte(_spr).alibi.leute.keys.toList();
    for (final (g, namen) in [(r, r.namen), (d, d.namen)]) {
      await b.auf(m);
      b.seite.geh(ButlerWo.ehrung, gruppe: g, spieler: [for (final (i, n) in namen.indexed) (leute[i], n)]);
      await b.warte(4);
      await b.bild(g == r ? 'ehrung' : 'ehrung_duell');
    }
    await b.auf(weit(12, ende: true));
    await b.bild('fertig');
  });

  szene('dienst', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.geh(ButlerWo.vor, abend: 0);
    await b.warte(2);
    await b.tippe('butler-los');
    await b.buehne(patzt: [(n) => n == 1], hoechstens: 5);
    // Pause mitten im Spiel.
    await b.tippe('butler-pause');
    await b.bild('pause');
  });

  szene('haupt', (b) async {
    await b.auf(weit(2));
    b.seite.geh(ButlerWo.vor, abend: 2);
    await b.warte(2);
    await b.tippe('butler-los');
    final w = b.seite.werk!, d = b.seite.dienst!;
    while (!d.haupt) {
      d.merke(true);
    }
    spiele(w, hoechstens: 400);
    await b.warte(1);
    await b.bild('spiel');
  });

  szene('reihum', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.geh(ButlerWo.reihum);
    await b.warte(2);
    await b.tippe('butler-gruppe-los');
    await b.buehne(patzt: [(n) => n == 1], hoechstens: 3);
  });

  szene('duell', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.geh(ButlerWo.duell);
    await b.warte(2);
    await b.tippe('butler-gruppe-los');
    await b.buehne(patzt: [(n) => n == 1, (n) => n == 0], hoechstens: 4);
  });
}

class Bilder {
  Bilder(this.t, this.szene);
  final WidgetTester t;
  final String szene;
  var _zahl = 0;

  ButlerSeiteState get seite => t.state<ButlerSeiteState>(find.byType(ButlerSeite));

  Future<void> warte(int mal) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> tippe(String key) async {
    await t.ensureVisible(find.byKey(ValueKey(key)));
    await t.tap(find.byKey(ValueKey(key)));
    await warte(1);
  }

  Future<void> runter(double um) async {
    await t.drag(find.byType(Scrollable).first, Offset(0, -um), warnIfMissed: false);
    await warte(3);
  }

  /// Spielt auf der Bühne weiter und knipst jedes Brett und jede Aufgabe einmal.
  Future<void> buehne({required List<bool Function(int)> patzt, required int hoechstens}) async {
    final w = seite.werk!, k = <int, Koenner>{};
    Akt? war;
    var nr = -1, gezeigt = false;
    for (var i = 0; i < 4000 && nr < hoechstens; i++) {
      if (w.akt != war) {
        war = w.akt;
        gezeigt = false;
        if (war == Akt.spiel) {
          nr++;
          for (final (p, platz) in w.plaetze.indexed) {
            k[p] = Koenner(platz.a!, platz.h);
          }
        }
      }
      if (!gezeigt && w.t > switch (w.akt) { Akt.brett => 0.9, Akt.befehl => 0.25, Akt.spiel => 0.9, _ => 0.5 }) {
        gezeigt = true;
        await t.pump(const Duration(milliseconds: 5));
        await bild('${nr + 1}_${w.akt.name}${w.akt == Akt.spiel ? '_${seite.dienst?.jetzt ?? ''}' : ''}');
        if (w.akt == Akt.brett && w.brett!.wartet) w.druck(0, null);
      }
      if (w.akt == Akt.spiel) {
        for (final (p, platz) in w.plaetze.indexed) {
          if (platz.a!.offen && !patzt[math.min(p, patzt.length - 1)](nr)) k[p]!.tick(1 / 60 * w.tempo);
        }
      }
      await t.pump(const Duration(milliseconds: 17));
    }
  }

  Future<void> auf(MetaStore m) async {
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: m,
          child: MaterialApp(
            key: UniqueKey(),
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: ButlerSeite(zurueck: '/', vorrat: _v, leute: vorratVonPlatte(_spr).alibi, saat: 7),
          ),
        ),
      ),
    );
    await warte(4);
  }

  Future<void> bild(String was) async {
    _zahl++;
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/bus_${szene}_${'$_zahl'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_quer ? '_quer' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }
}
