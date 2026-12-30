// Bildwerkstatt: „Vogelfrei“, vom Wartesaal bis zum Morgen danach.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/vogelfrei_test.dart   →  build/bild/vog_<szene>_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy oder kleiner Bildschirm, SPRACHE=en, SZENE=start,elster (sonst alles), SAAT=7.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/vogelfrei/flucht.dart';
import 'package:mordakte/vogelfrei/gegner.dart';
import 'package:mordakte/vogelfrei/runde_seite.dart';
import 'package:mordakte/vogelfrei/stand.dart';
import 'package:mordakte/vogelfrei/vogelfrei_seite.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/vogelfrei/vogel_hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _nur = _umgebung['SZENE']?.split(','), _saat = int.parse(_umgebung['SAAT'] ?? '7'), _naechte = int.parse(_umgebung['NAECHTE'] ?? '99');

void main() {
  setUpAll(echteSchriften);

  void szene(String name, Future<void> Function(Bilder b) tu) {
    if (_nur != null && !_nur!.contains(name)) return;
    testWidgets(name, variant: TargetPlatformVariant.only(_pc ? TargetPlatform.windows : TargetPlatform.android), (t) async {
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
      sprache.value = _spr;
      t.view.physicalSize = (_pc ? (_klein ? const Size(1280, 720) : const Size(1440, 900)) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await tu(Bilder(t, name));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }

  MetaStore weit(int abende, {bool ende = false}) {
    final m = MetaStore.memory(), v = fluchtvorrat(_spr);
    for (final a in v.abende.take(abende)) {
      m.vogelfrei.merke(Partie.fuerAbend(a), 1 + a.nr % 3);
    }
    if (ende) m.vogelfrei.merkeEnde();
    return m;
  }

  szene('start', (b) async {
    await b.auf(MetaStore.memory());
    await b.bild('neu');
    await b.runter(700);
    await b.bild('neu_unten');
    for (final (wo, name) in [(VogelWo.abende, 'abende'), (VogelWo.vor, 'vor'), (VogelWo.frei, 'frei'), (VogelWo.gruppe, 'gruppe'), (VogelWo.morgen, 'morgen')]) {
      await b.auf(weit(wo == VogelWo.morgen ? 12 : 4));
      b.seite.geh(wo, 4);
      await b.spiel.warte(6);
      await b.bild(name);
      if (wo == VogelWo.gruppe || wo == VogelWo.morgen) {
        await b.runter(700);
        await b.bild('${name}_unten');
      }
    }
    await b.auf(weit(12, ende: true));
    await b.bild('fertig');
  });

  szene('gruppe', (b) async {
    await b.auf(MetaStore.memory());
    b.seite.geh(VogelWo.gruppe);
    await b.spiel.warte(4);
    await b.spiel.tippe('vogel-start');
    await b.spiele();
  });

  szene('netz', (b) async {
    final alibi = vorratVonPlatte(_spr).alibi, vorrat = fluchtvorrat(_spr), leute = alibi.leute.values.take(4).toList();
    final bank = (await b.t.runAsync(() => Bankrunde.starten(gaeste: [for (final x in leute.skip(1)) (x.name, x.look)])))!;
    bank.ben.beginne(RundenKapitel.spiel(RundenKapitel.vogelfrei));
    await b.zeig(MetaStore.memory(), AkteThema(akte: 'vogelfrei', child: Vogeltisch(runde: bank.ben, vorrat: vorrat, saat: _saat)));
    final andere = [for (final g in bank.gaeste) Tischgast<Flucht>(g.runde, RundenKapitel.vogelfrei, () => Flucht(vorrat.europa.netz, vorrat.fassung))], s = Vogelspiel(b.t, zeige: b.bild, netz: true);
    await s.bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.vogelfrei), 'alle wissen, wohin');
    for (final g in andere) {
      g.setzDich();
    }
    final seite = b.t.state<VogeltischState>(find.byType(Vogeltisch));
    await s.bis(() => seite.tisch.sitze.length == 4, 'alle sitzen');
    await b.bild('aufstellung');
    await s.tippe('vogel-start');
    await s.bis(() => andere.every((g) => g.tisch.laeuft) && seite.tisch.laeuft, 'es geht los');
    final f = seite.tisch;
    s.hier = (p) => p == f.platz(bank.ben.ich);
    final koepfe = {for (final g in andere) g: Gegner(g.tisch, schlau: 1)};
    var wartet = 0;
    while (f.laeuft && f.nacht <= _naechte) {
      final stand = (f.schritt, f.gefahren.length, f.gemeldet.length);
      if (!s.amBrett || !await s.schritt()) {
        await s.warte(3);
        if (wartet++ % 9 == 0) await b.bild('wartet_${f.nacht}');
      }
      for (final g in andere) {
        final x = g.tisch, ich = g.platz;
        if (!x.laeuft || !x.fehlen.contains(ich)) continue;
        if (x.phase == Fluchtphase.elster) {
          g.folge.bestehe(koepfe[g]!.zug());
        } else {
          final offen = x.figurenVon(ich).where((i) => !x.gefahren.contains(i)), zug = koepfe[g]!.zug();
          g.folge.bestehe(offen.isEmpty ? ['fertig', x.schritt] : zug.first == 'fahr' && zug[2] == offen.first ? zug : ['fahr', x.schritt, offen.first, x.steht[offen.first], '']);
        }
        await s.warte(1);
      }
      if ((f.schritt, f.gefahren.length, f.gemeldet.length) == stand) await s.warte(2);
    }
    await s.warte(30);
    await b.bild('ende');
    await s.warte(140);
    await b.bild('ende_zahlen');
    await b.t.pumpWidget(const SizedBox());
    await b.t.runAsync(bank.schliessen);
  });

  for (final elster in [true, false]) {
    szene(elster ? 'elster' : 'polizei', (b) async {
      await b.auf(MetaStore.memory());
      b.seite.zeige(Partie.frei(saat: _saat, elster: elster, figuren: 3, schlau: 1));
      await b.spiel.warte(6);
      await b.bild('brett');
      await b.spiele();
    });
  }
}

class Bilder {
  Bilder(this.t, this.szene);
  final WidgetTester t;
  final String szene;
  late final Vogelspiel spiel = Vogelspiel(t, zeige: bild);
  var _zahl = 0;

  VogelfreiSeiteState get seite => t.state<VogelfreiSeiteState>(find.byType(VogelfreiSeite));

  /// Bis die Partie vorbei und der Film gelaufen ist.
  Future<void> spiele() async {
    while ((spiel.amBrett || spiel.zeigt('reihum-ich')) && (!spiel.amBrett || spiel.tisch.t.nacht <= _naechte)) {
      if (!await spiel.schritt()) await spiel.warte(4);
    }
    debugPrint('Herangeholt: ${spiel.herangeholt}');
    if (spiel.amBrett) return;
    await spiel.warte(5);
    await bild('film');
    for (var i = 0; i < 40 && spiel.zeigt('vogel-film-vor') && t.widget<MTipp>(find.byKey(const ValueKey('vogel-film-vor'))).onTap != null; i++) {
      await spiel.tippe('vogel-film-vor');
    }
    await spiel.warte(6);
    await bild('film_ende');
    await runter(700);
    await bild('film_unten');
  }

  Future<void> auf(MetaStore m) => zeig(m, VogelfreiSeite(zurueck: '/', vorrat: fluchtvorrat(_spr), leute: vorratVonPlatte(_spr).alibi, saat: _saat));

  Future<void> zeig(MetaStore m, Widget seite) async {
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: m,
          child: MaterialApp(
            key: ObjectKey(m),
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: seite,
          ),
        ),
      ),
    );
    await spiel.warte(8);
  }

  Future<void> runter(double wie) async {
    final wo = find.byType(Scrollable).evaluate().where((e) => (e.widget as Scrollable).axisDirection == AxisDirection.down);
    if (wo.isEmpty) return;
    final p = ((wo.first as StatefulElement).state as ScrollableState).position;
    p.jumpTo((p.pixels + wie).clamp(0, p.maxScrollExtent));
    await spiel.warte(3);
  }

  Future<void> bild(String was) async {
    _zahl++;
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/vog_${szene}_${'$_zahl'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }
}
