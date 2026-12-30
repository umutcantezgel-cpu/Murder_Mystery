// Bildwerkstatt: „Der bunte Abend“, alle am eigenen Gerät, über ein Relais auf diesem Rechner. Zu sehen ist Bens Gerät.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/bunterabend_test.dart   →  build/bild/bunt_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=8, SPRACHE=en, SAAT=7 anderes Programm, LAENGE=0 kurz, BIS=3 nur die ersten drei Nummern.
//   FOLGE=1 LAENGE=3 der erste Abend der Staffel „Hinter dem Vorhang“, NUR=vorhang nur dessen Seiten.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/gemeinsam/seite.dart' show AlibirundeTisch, AlibirundeTischState;
import 'package:mordakte/augenzeuge/gemeinsam/seite.dart' show ZeugenrundeTisch, ZeugenrundeTischState;
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/nummern/butler.dart';
import 'package:mordakte/bunterabend/nummern/tat.dart';
import 'package:mordakte/bunterabend/seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/bunterabend/vorhang/teile.dart' show Zettel;
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/hotel/gemeinsam/seite.dart' show HotelrundeTisch, HotelrundeTischState;
import 'package:mordakte/kabinett/gemeinsam/seite.dart' show WettrundeTisch, WettrundeTischState;
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/gesucht/gemeinsam/seite.dart';
import 'package:mordakte/unruh/runde.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/bunterabend/kleine_hilfe.dart';
import '../../test/bunterabend/mitspieler.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/butler/koenner.dart' as koenner;

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

const _leute = [
  ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
  ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
  ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
  ('Frieda', LookDef(coat: '#4B3F72', skin: '#F2D3B6', hair: '#C9B9A0', gender: 'w')),
  ('Lina', LookDef(coat: '#A0522D', skin: '#8A5A3C', hair: '#1A1210', gender: 'w')),
  ('Tom', LookDef(coat: '#2F6F73', skin: '#E8BE96', hair: '#7A4A22', gender: 'm')),
  ('Alexandra', LookDef(coat: '#6B2F3A', skin: '#F0C9A4', hair: '#5A2E1A', gender: 'w')),
];

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('Ein ganzer bunter Abend, jeder am eigenen Gerät', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final vorrat = vorratVonPlatte(_spr), meta = MetaStore.memory()..name = 'Ben';
    final n = int.parse(_umgebung['LEUTE'] ?? '4'), saat = int.parse(_umgebung['SAAT'] ?? '4'), w = math.Random(saat);
    final b = (await t.runAsync(() => Bankrunde.starten(ben: const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm'), gaeste: [..._leute.take(n - 1)])))!;
    final gaeste = [for (final g in b.gaeste) Buntgegner(g.runde, vorrat.regeln)];

    final uhr = StreamController<void>.broadcast(sync: true);
    var nr = 0;
    final da = <String>{};
    Future<void> warte([int mal = 6, int ms = 80]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
        await t.pump(Duration(milliseconds: ms));
      }
    }

    Future<void> zeige(Widget seite) => t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite),
        ),
      ),
    );

    Future<void> bild(String was) async {
      if (_umgebung['NUR'] == 'vorhang' && !was.startsWith('vorhang_') && was != 'tisch' || !da.add(was)) return;
      nr++;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/bunt_${'$nr'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> tippe(String key) async {
      final wo = find.byKey(ValueKey(key));
      if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
      await warte(2);
      await t.tap(wo);
      await t.pump();
    }

    void alle() {
      for (final g in gaeste) {
        g.spiele(w);
      }
    }

    await zeige(const GemeinsamSeite(ziel: RundenKapitel.bunterabend));
    await warte(12);
    await bild('treffen');
    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.bunterabend));
    await warte();
    await zeige(BunterabendSeite(vorrat: vorrat, sekunden: uhr.stream));
    await warte(12);
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(16);
    await bild('tisch');
    if (_umgebung['NUR'] == 'vorhang') {
      // Die Wahl der Abende, wenn man schon drei kennt.
      for (var i = 0; i < 3; i++) {
        meta.bunterabend.merkeFolge(i, richtig: i != 1);
      }
      await tippe('bunt-was-1');
      await warte(8);
      await bild('vorhang_wahl');
      await Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('folge-12'))), alignment: 0.1);
      await warte(4);
      await bild('vorhang_wahl_unten');
    }
    final seite = t.state<BunterabendTischState>(find.byType(BunterabendTisch)), ich = b.ben.ich;
    seite.ziehFrei(['los', saat, int.parse(_umgebung['LAENGE'] ?? '1'), 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, _spr, int.parse(_umgebung['FOLGE'] ?? '0') - 1, 0]);
    await warte(10);
    while (seite.tisch.laeuft && seite.tisch.nr < int.parse(_umgebung['BIS'] ?? '99')) {
      final tisch = seite.tisch, art = tisch.art.name, schritt = tisch.schritt;
      switch (tisch.phase) {
        case Buntphase.ansage || Buntphase.aufloesung || Buntphase.tafel:
          await warte(26);
          await bild('${tisch.phase.name}_${tisch.nr}_$art');
          alle();
          await tippe('bunt-weiter');
          if (tisch.phase == Buntphase.ansage || seite.tisch.phase != Buntphase.ansage) {
            await warte(5, 90);
            await bild('vorhang');
          }
        case Buntphase.vorspiel || Buntphase.fund || Buntphase.gestaendnis:
          await warte(20);
          await bild('vorhang_${tisch.phase.name}');
          if (find.byType(Zettel).evaluate().isNotEmpty) {
            await Scrollable.ensureVisible(t.element(find.byType(Zettel)), alignment: 0.6);
            await warte(4);
            await bild('vorhang_zettel');
          }
          alle();
          await tippe('bunt-weiter');
        case Buntphase.kulisse:
          await warte(20);
          if (tisch.hinten != ich) {
            await bild('vorhang_warten');
            for (var i = 0; i < 40 && seite.tisch.schritt == schritt; i++) {
              alle();
              await warte(2);
            }
          } else {
            await bild('vorhang_haus');
            await tippe('ort-${vorrat.staffel.folgen[tisch.folge!].orte[tisch.offeneOrte[w.nextInt(tisch.offeneOrte.length)]].ort.name}');
            await warte(12);
            await bild('vorhang_gefunden_${tisch.funde.length}');
            await tippe(tisch.funde.length.isEven ? 'vorhang-zeigen' : 'vorhang-behalten');
          }
        case Buntphase.verdacht:
          await warte(20);
          await bild('vorhang_anklage');
          await tippe('verdaechtig-${tisch.fall!.tat}');
          await warte(6);
          await bild('vorhang_anklage_gewaehlt');
          await tippe('vorhang-klage');
          alle();
        case Buntphase.zwischen:
          await warte(26);
          await bild('${art}_1');
          switch (tisch.art) {
            case Nummernart.vonuns:
              await tippe('vonuns-1');
            case Nummernart.glas:
              await warte(70, 100);
              await bild('${art}_2');
              await tippe('glas-gib');
            case Nummernart.zwoelf:
              await tippe('zwoelf-los');
              await warte(15, 100);
              await bild('${art}_2');
              await warte(((Umlauf(tisch.saat).sekunden - 2) * 10).round(), 100);
              await bild('${art}_3');
              await tippe('zwoelf-jetzt');
            case Nummernart.butler:
              final b = t.state<ButlernummerState>(find.byType(Butlernummer));
              await koenner.dieneMit(t, b.werk!, patzt: (i) => i == 2, beimWechsel: (i, wann) => bild('${art}_x${i}_$wann'));
            case Nummernart.teilen:
              await teileTorte(t, schief: 14);
            case Nummernart.fehlt:
              await findeWasFehlt(t);
            case Nummernart.monokel:
              await maleMonokel(t, ei: 0.05);
            case Nummernart.applaus:
              await klatscheNach(t, daneben: 40);
            default:
              await tippe('tat-los');
              final haus = t.state<TatorthausState>(find.byType(Tatorthaus));
              for (var i = 0; i < 900 && !tisch.antworten.containsKey(ich); i++) {
                await t.pump(const Duration(milliseconds: 50));
                if (i % 23 == 22) await bild('${art}_x${i ~/ 23}');
                if (haus.siehtDieb case final f? when i.isEven) await t.tap(find.byKey(ValueKey('tat-fenster-$f')));
              }
          }
          await warte(8);
          await bild('${art}_fertig');
          alle();
        case Buntphase.nummer:
          await warte(26);
          await bild('${art}_1');
          for (var i = 0; i < 900 && seite.tisch.phase == Buntphase.nummer; i++) {
            alle();
            final void Function(List<Object?>) zieh = switch (tisch.art) {
              Nummernart.zug => t.state<ZeugenrundeTischState>(find.byType(ZeugenrundeTisch)).ziehFrei,
              Nummernart.wette => t.state<WettrundeTischState>(find.byType(WettrundeTisch)).ziehFrei,
              Nummernart.unruh => t.state<UnruhrundeTischState>(find.byType(UnruhrundeTisch)).ziehFrei,
              Nummernart.geruecht => t.state<GeruechtrundeTischState>(find.byType(GeruechtrundeTisch)).ziehFrei,
              Nummernart.gesucht => t.state<FahndungsrundeTischState>(find.byType(FahndungsrundeTisch)).ziehFrei,
              Nummernart.hotel => t.state<HotelrundeTischState>(find.byType(HotelrundeTisch)).ziehFrei,
              _ => t.state<AlibirundeTischState>(find.byType(AlibirundeTisch)).ziehFrei,
            };
            if (zugFuer(seite.tisch.nummer!, ich, w) case final was?) zieh(was);
            await warte(3);
            if (tisch.art == Nummernart.hotel && i % 9 == 4) await bild('${art}_x${i ~/ 9}');
          }
        case Buntphase.ende:
      }
      for (var i = 0; i < 80 && seite.tisch.schritt == schritt; i++) {
        await warte(1);
      }
    }
    await warte(26);
    await bild('ende');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
