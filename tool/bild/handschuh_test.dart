// Bildwerkstatt: alle Seiten von „Der Fehdehandschuh“.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/handschuh_test.dart   →  build/bild/fehde_<nr>_<was>[_pc][_quer][_en].png
//   GERAET=pc quer, KLEIN=1 klein, QUER=1 Handy quer, SPRACHE=en, SZENE=duell,runden,club (sonst alles).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/handschuh/duell.dart';
import 'package:mordakte/handschuh/handschuh_seite.dart';
import 'package:mordakte/handschuh/stand.dart';
import 'package:mordakte/handschuh/vorrat.dart';
import 'package:mordakte/handschuh/waffe.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _quer = _umgebung['QUER'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';
final _nur = _umgebung['SZENE']?.split(',');

const _kim = Fechter('Kim', Loadout()), _mira = Fechter('Mira', Loadout(coat: 2, hat: 'beret', gesicht: Gesicht(weich: true, haar: 4, frisur: 'zopf', brille: true)));

void main() {
  setUpAll(echteSchriften);
  late Handschuhvorrat v;
  late Butlervorrat b;
  late Werkstatt w;
  setUpAll(() async => (v, b, w) = await (Handschuhvorrat.laden(_spr), Butlervorrat.laden(_spr), Werkstatt.laden(_spr)).wait);

  /// Ein Duell mitten im Gang: Links gewinnt, wo [wie] null sagt.
  Duell duell(List<int?> wie, {bool offen = false}) {
    final z = math.Random(8);
    var d = const Duell(nummer: 77000, a: _kim, b: _mira, spitze: 3);
    for (final (i, s) in wie.indexed) {
      final waffe = const [Waffe.torte, Waffe.monokel, Waffe.uhr, Waffe.lampe, Waffe.glas][i], saat = 100 + i;
      d = d.waehle(waffe, saat);
      final gut = waffe.ausgedacht(saat, 86, z), schlecht = s == null ? gut : waffe.ausgedacht(saat, 38, z), erster = d.dran!;
      d = d.schlage(erster, s == null || s == erster ? gut : schlecht).schlage(1 - erster, s == null || s != erster ? gut : schlecht);
    }
    if (offen) d = d.waehle(Waffe.klatsche, 9).schlage(d.waehle(Waffe.klatsche, 9).dran!, 60);
    return d;
  }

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
      await tu(Bilder(t, name, (v, b, w)));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }

  MetaStore laden() => MetaStore.memory()..name = 'Kim';

  szene('duell', (x) async {
    await x.auf(laden());
    await x.bild('neu');
    final m = laden(), st = m.handschuh;
    st
      ..leg(Hausduell(duell: duell([0, 1, 0, 0]), ich: 0, geworfen: true))
      ..leg(Hausduell(duell: Duell(nummer: 5000, a: _kim, runden: duell([0]).runden.map((r) => Duellrunde(r.waffe, r.saat, (r.werte.$1, null))).toList()), ich: 0, geworfen: true))
      ..leg(Hausduell(duell: Duell(nummer: 9000, a: _kim, b: _mira, runden: duell([0, 1], offen: true).runden), ich: 1));
    await x.auf(m);
    await x.bild('liste');
    // Ein frischer Handschuh und einer, der zurückkommt.
    final z = math.Random(4), neu = const Duell(nummer: 31000, a: _mira, spitze: 1).waehle(Waffe.torte, 100).schlage(0, Waffe.torte.ausgedacht(100, 80, z));
    await x.auf(laden(), post: neu.code);
    await x.bild('ankunft_fliegt');
    await x.warte(16);
    await x.bild('ankunft');
    for (final (d, ich, wo, was) in [
      (duell([0, 1], offen: true), 1, HandschuhWo.duell, 'dran'),
      (duell([0, 1, null]), 1, HandschuhWo.koffer, 'koffer'),
      (duell([0, 1], offen: true), 1, HandschuhWo.vor, 'vor'),
      (duell([0, 1], offen: true), 0, HandschuhWo.wurf, 'wurf'),
      (duell([0, 1, 0, 0]), 0, HandschuhWo.duell, 'sieg'),
      (duell([0, 1, 0, 0]), 1, HandschuhWo.duell, 'pleite'),
    ]) {
      await x.auf(laden());
      x.seite.geh(wo, duell: Hausduell(duell: d, ich: ich));
      await x.warte(3);
      await x.bild(was);
    }
    x.seite.geh(HandschuhWo.wurf, qr: true);
    await x.warte(3);
    await x.bild('qr');
  });

  szene('runden', (x) async {
    final d = duell([0, 1, null, 0, 1]);
    for (var i = 0; i < 5; i++) {
      await x.auf(laden());
      x.seite.geh(HandschuhWo.nach, duell: Hausduell(duell: d, ich: 0), runde: i);
      await x.warte(2);
      if (i == 0) {
        await x.warte(8);
        await x.bild('stich');
      }
      await x.warte(20);
      await x.bild('nach_${d.runden[i].waffe.name}');
    }
    await x.auf(laden());
    x.seite.geh(HandschuhWo.nach, duell: Hausduell(duell: duell([0, 1], offen: true), ich: 0), runde: 2);
    await x.warte(20);
    await x.bild('nach_offen');
    for (final w in [Waffe.etui, Waffe.buch, Waffe.glocke]) {
      await x.auf(laden());
      x.seite.geh(HandschuhWo.koffer, duell: const Hausduell(duell: Duell(nummer: 1000, a: _kim), ich: 0));
      await x.warte(2);
      x.seite.waehle(w);
      await x.warte(2);
      await x.tippe('hand-los');
      await x.warte(10);
      await x.bild('spiel_${w.name}');
    }
  });

  szene('club', (x) async {
    MetaStore weit(int wieviele, {bool geloest = false}) {
      final m = laden();
      for (final (i, g) in v.club.take(wieviele).indexed) {
        m.handschuh.leg(Hausduell(duell: Duell(nummer: 1000 * (i + 1), a: _kim, b: _mira, runden: duell([0, 0, 0]).runden), ich: 0, gegner: g.id, staerke: i % 3 + 1));
        m.handschuh.merkeSchwaeche(g.id, g.schwach.first);
      }
      if (geloest) m.handschuh.merkeGeloest();
      return m;
    }

    for (final (m, was) in [(weit(0), 'neu'), (weit(5), 'halb'), (weit(11), 'reif'), (weit(12, geloest: true), 'ganz')]) {
      await x.auf(m);
      x.seite.geh(HandschuhWo.club);
      await x.warte(3);
      await x.bild('club_$was');
    }
    final m = weit(6), neu = v.club[6], ritter = v.club.firstWhere((g) => g.ruestung);
    for (final (g, was) in [(neu, 'gegner_neu'), (v.club[2], 'gegner_alt'), (ritter, 'gegner_ruestung')]) {
      await x.auf(m);
      x.seite.geh(HandschuhWo.gegner, gegner: g.id);
      await x.warte(3);
      await x.bild(was);
    }
    for (final (wo, wieviele, was) in [(HandschuhWo.brief, 1, 'brief'), (HandschuhWo.beweise, 11, 'beweise'), (HandschuhWo.verdacht, 11, 'verdacht'), (HandschuhWo.geloest, 11, 'geloest'), (HandschuhWo.ende, 12, 'ende')]) {
      await x.auf(weit(wieviele));
      x.seite.geh(wo, gegner: v.club[wieviele - 1].id);
      await x.warte(3);
      await x.bild(was);
    }
    for (final (g, wie, was) in [(v.club[1], [0, 0, 0], 'club_sieg'), (ritter, [1, 1, 1], 'club_ruestung'), (v.club[4], [1, 1, 1], 'club_pleite')]) {
      final d = duell(wie), h = Hausduell(duell: Duell(nummer: 8000, a: _kim, b: Fechter(Fechter.kurz(g.name), const Loadout()), runden: d.runden), ich: 0, gegner: g.id);
      await x.auf(laden());
      x.seite.geh(HandschuhWo.nach, duell: h, gegner: g.id, runde: 1);
      await x.warte(20);
      await x.bild('${was}_nach');
      x.seite.geh(HandschuhWo.duell, duell: h, gegner: g.id);
      await x.warte(3);
      await x.bild(was);
    }
  });
}

class Bilder {
  Bilder(this.t, this.szene, this._da);
  final WidgetTester t;
  final String szene;
  final (Handschuhvorrat, Butlervorrat, Werkstatt) _da;
  static var _zahl = 0;

  HandschuhSeiteState get seite => t.state<HandschuhSeiteState>(find.byType(HandschuhSeite));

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

  Future<void> auf(MetaStore m, {String? post}) async {
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: m,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: HandschuhSeite(zurueck: '/', post: post, vorrat: _da.$1, butler: _da.$2, werkstatt: _da.$3, saat: 5),
          ),
        ),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await warte(4);
  }

  Future<void> bild(String was) async {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump();
    final ui.Image i = (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImageSync(pixelRatio: _pc ? 1 : 1.5);
    await t.runAsync(() async {
      final png = await i.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/fehde_${'${_zahl++}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_quer ? '_quer' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    i.dispose();
  }
}
