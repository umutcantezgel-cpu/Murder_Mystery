// Bildwerkstatt: alle Seiten von „Einbruch rückwärts“, von Omas Küche bis zum Morgen danach.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/rueckwaerts_seite_test.dart   →  build/bild/rws_<szene>_<nr>_<was>[_pc][_quer][_en].png
//   GERAET=pc quer, KLEIN=1 klein, QUER=1 Handy quer, SPRACHE=en, SZENE=seiten,nacht,zimmer,runde (sonst alles), NACHT=3.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/nacht.dart';
import 'package:mordakte/rueckwaerts/rueckwaerts_seite.dart';
import 'package:mordakte/rueckwaerts/runde_seite.dart';
import 'package:mordakte/rueckwaerts/vorrat.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/rueckwaerts/mitspieler.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _quer = _umgebung['QUER'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _nur = _umgebung['SZENE']?.split(',');
final _v = nachtvorrat(_spr);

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

  MetaStore weit(int naechte) {
    final m = MetaStore.memory();
    for (var i = 0; i < naechte; i++) {
      final p = _v.nacht(i, 1), t = Nachttisch(_v.gespraech)
        ..wende((von: 'a', was: const ['sitz', ['a', 'A'], [Nachttisch.oma, 'Oma']]))
        ..wende((von: 'a', was: ['los', p.kennung, p.saat, Nachtvorrat.fassung, p.stationen]));
      t.weckt = i % 3;
      m.rueckwaerts.merke(t);
      if (i.isEven) m.rueckwaerts.finde(i);
    }
    return m;
  }

  szene('seiten', (b) async {
    await b.auf(MetaStore.memory());
    await b.bild('neu');
    await b.rolle(700);
    await b.bild('neu_unten');
    await b.auf(weit(5));
    await b.bild('start');
    for (final wo in EinbruchWo.values) {
      if (wo == EinbruchWo.anfang || wo == EinbruchWo.nacht || wo == EinbruchWo.foto) continue;
      b.seite.geh(wo);
      await b.s.warte(5);
      await b.bild(wo.name);
    }
    b.seite.geh(EinbruchWo.album);
    await b.s.tippe('einbruch-foto-4');
    await b.bild('foto');
    await b.auf(weit(12));
    await b.bild('ende');
  });

  szene('nacht', (b) async {
    final nr = int.parse(_umgebung['NACHT'] ?? '1') - 1;
    await b.auf(weit(nr));
    b.seite.spiele(_v.nacht(nr, 5));
    await b.s.warte(4);
    await b.s.durch();
    await b.rolle(600);
    await b.bild('morgen_unten');
  });

  szene('zimmer', (b) async {
    await b.auf(MetaStore.memory());
    for (final a in Art.values) {
      for (final saat in const [2, 3]) {
        if (a.allein != null && saat == 3) continue;
        b.seite.spiele(Nachtvorrat.uebung(a, 1, saat));
        await b.s.warte(3);
        await b.s.zimmer();
      }
    }
  });

  szene('wach', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.spiele(_v.nacht(3, 5));
    await b.s.warte(4);
    await b.s.tippe('nacht-bereit-vorher');
    await b.s.tippe('nacht-bereit-karte');
    await b.s.warte(4);
    final p = b.s.spiel.widget;
    for (var i = 0; i < 3; i++) {
      p.zieh(0, ['tu', 0, 100 + i, 'laut', 3]);
      await b.s.warte(2);
      if (i == 1) await b.bild('laut');
    }
    await b.s.warte(6);
    await b.bild('wach');
    await b.s.tippe('nacht-sag-1');
    await b.s.warte(4);
    await b.bild('antwort');
  });

  szene('runde', (b) async {
    final t = b.t, meta = MetaStore.memory()..name = 'Ben';
    final r = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    final andere = [for (final g in r.gaeste) Nachtgast(g.runde, _v)];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.rueckwaerts)),
      GoRoute(path: '/tisch', builder: (_, _) => NachtrundeSeite(vorrat: _v)),
    ]);
    r.ben.beiKapitel = (_) => weg.go('/tisch');
    await b.auf(meta, weg: weg);
    final s = b.s = Nachtspieler(t, netz: true, zeige: b.bild, nebenher: (dt) {
      for (final a in andere) {
        a.vergeht(dt);
      }
    });
    await s.warte(5);
    await b.bild('treffpunkt');
    await s.tippe('ins-fremde-haus');
    await s.bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.rueckwaerts), 'alle wissen, wohin');
    for (final a in andere) {
      a.setzDich();
    }
    await s.warte(12);
    await b.bild('aufstellung');
    await s.tippe('nacht-start');
    for (var halt = 0; halt < 12 && s.zeigt('nacht-aufstellung'); halt++) {
      await s.warte(2);
    }
    await b.bild('vorher');
    for (var halt = 0; halt < 40 && s.nacht.phase != Nachtphase.morgen; halt++) {
      for (final a in andere) {
        a.vergeht(0);
      }
      await s.warte(2);
      if (s.nacht.fehlen.contains(s.spiel.widget.platz)) {
        await b.bild('bereit');
        await s.tippe('nacht-bereit-${s.nacht.phase.name}');
      }
      if (s.nacht.phase == Nachtphase.spiel || s.spiel.schicht != null) await s.zimmer();
    }
    await s.warte(8);
    await b.bild('morgen');
    await t.runAsync(r.schliessen);
  });
}

class Bilder {
  Bilder(this.t, this.name);
  final WidgetTester t;
  final String name;
  int _nr = 0;
  late Nachtspieler s = Nachtspieler(t, zeige: bild);

  RueckwaertsSeiteState get seite => t.state(find.byType(RueckwaertsSeite));

  Future<void> auf(MetaStore meta, {GoRouter? weg}) async {
    final thema = buildMordakteTheme();
    await t.pumpWidget(ChangeNotifierProvider.value(
      key: UniqueKey(),
      value: meta,
      child: RepaintBoundary(
        key: _rahmen,
        child: weg != null
            ? MaterialApp.router(debugShowCheckedModeBanner: false, theme: thema, locale: Locale(_spr), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg)
            : MaterialApp(debugShowCheckedModeBanner: false, theme: thema, locale: Locale(_spr), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: RueckwaertsSeite(key: UniqueKey(), zurueck: '/', vorrat: _v, saat: 8)),
      ),
    ));
    await s.warte(6);
  }

  Future<void> rolle(double um) async {
    await t.drag(find.byType(Scrollable).last, Offset(0, -um));
    await s.warte(5);
  }

  String _letztes = '';
  Future<void> bild(String was) async {
    if (was == 'geschafft' && _letztes == was) return;
    _letztes = was;
    final nr = '${_nr++}'.padLeft(2, '0');
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1), png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/rws_${name}_${nr}_$was${_pc ? '_pc' : ''}${_quer ? '_quer' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }
}
