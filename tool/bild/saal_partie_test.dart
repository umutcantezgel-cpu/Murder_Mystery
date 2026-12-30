// Bildwerkstatt: „Vogelfrei“ und „Maulwurf im Haus“ auf dem großen Bildschirm. Die Handys spielen ohne Oberfläche mit.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: SPIEL=vogelfrei flutter test --no-pub tool/bild/saal_partie_test.dart   →  build/bild/partie_<spiel>_<nr>_<was>[_<groesse>][_en].png
//   SPIEL=maulwurf, GROESSE=1024x768, LEUTE=6, SPRACHE=en, SAAT=7, BIS=3 nur die ersten drei Nächte,
//   HANDY=1 zeigt stattdessen Bens Handy, während die Bühne an der Wand hängt.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/gemeinsam/am_tisch.dart' show Tischregeln;
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/maulwurf/seite.dart';
import 'package:mordakte/maulwurf/tisch.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/vogelfrei/flucht.dart';
import 'package:mordakte/vogelfrei/gegner.dart';
import 'package:mordakte/vogelfrei/runde_seite.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/maulwurf/maulwurf_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/vogelfrei/vogel_hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _handy = _umgebung['HANDY'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de', _spiel = _umgebung['SPIEL'] ?? 'vogelfrei';
final _groesse = _umgebung['GROESSE'] ?? (_handy ? '390x844' : '1920x1080');
final _saat = int.parse(_umgebung['SAAT'] ?? '7'), _bis = int.parse(_umgebung['BIS'] ?? '99');

const _ben = LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm');
const _leute = [
  ('Mira', LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'w', hat: 'bun')),
  ('Ole', LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'm')),
  ('Yusuf', LookDef(coat: '#8A5A2B', skin: '#B98055', hair: '#1D1410', gender: 'm')),
  ('Frieda', LookDef(coat: '#4B3F72', skin: '#F2D3B6', hair: '#C9B9A0', gender: 'w')),
  ('Lina', LookDef(coat: '#A0522D', skin: '#8A5A3C', hair: '#1A1210', gender: 'w')),
  ('Tom', LookDef(coat: '#2F6F73', skin: '#E8BE96', hair: '#7A4A22', gender: 'm')),
  ('Alexandra', LookDef(coat: '#6B2F3A', skin: '#F0C9A4', hair: '#5A2E1A', gender: 'w')),
  ('Paul', LookDef(coat: '#35506B', skin: '#C98F66', hair: '#241712', gender: 'm')),
  ('Hatice', LookDef(coat: '#7A3B5E', skin: '#D9A877', hair: '#1E1512', gender: 'w')),
  ('Jo', LookDef(coat: '#4B6B35', skin: '#F2D2B0', hair: '#B5783A', gender: 'm')),
  ('Maximilian', LookDef(coat: '#28343F', skin: '#8A5A3C', hair: '#16100D', gender: 'm')),
  ('Ada', LookDef(coat: '#A5672A', skin: '#6B4430', hair: '#120C0A', gender: 'w')),
];

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('$_spiel auf der großen Bühne', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    final [b0, h0] = _groesse.split('x').map(double.parse).toList();
    final dichte = _handy ? 1.5 : 1.0;
    t.view.physicalSize = Size(b0, h0) * dichte;
    t.view.devicePixelRatio = dichte;
    addTearDown(t.view.reset);
    final n = int.parse(_umgebung['LEUTE'] ?? (_spiel == 'maulwurf' ? '6' : '4'));
    final b = (await t.runAsync(() => Bankrunde.starten(ben: _ben, gaeste: [if (!_handy) ('Ben', _ben), ..._leute.take(n - 1)], alsBuehne: !_handy, mitBuehne: _handy)))!;
    final _Partie f = switch (_spiel) { 'maulwurf' => _Maulwurf(b), _ => _Vogel(b) };
    b.ben.beginne(RundenKapitel.spiel(f.id));
    await f.warte(t, 6);
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: MetaStore.memory()..name = 'Ben',
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: f.seite()),
        ),
      ),
    );
    await f.warte(t, 10);
    f.setzDich();
    b.wand?.tut('spiel');
    await f.warte(t, 16);
    await f.bild(t, 'aufstellung');
    f.los();
    await f.warte(t, 14);
    await f.spiele(t);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
    await t.pump(const Duration(seconds: 12));
  }, timeout: const Timeout(Duration(minutes: 20)));
}

abstract class _Partie<T extends Tischregeln> {
  _Partie(this.b);
  final Bankrunde b;
  late final List<Tischgast<T>> gaeste = [for (final g in b.gaeste) Tischgast<T>(g.runde, id, neuerTisch)];
  String get id;
  T neuerTisch();
  Widget seite();
  void los();
  Future<void> spiele(WidgetTester t);
  var _nr = 0;

  void setzDich() {
    for (final g in gaeste) {
      g.setzDich();
    }
    // Die Bühne sieht nur zu, muss aber am selben Tisch stehen, damit die Handys sich zurückhalten.
    if (b.wand case final w?) Tischgast<T>(w, id, neuerTisch).setzDich();
  }

  Future<void> warte(WidgetTester t, [int mal = 6, int ms = 80]) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(Duration(milliseconds: ms));
    }
  }

  Future<void> bild(WidgetTester t, String was) async {
    _nr++;
    await t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _handy ? 1.5 : 1);
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/partie_${_spiel}_${_handy ? 'hand_' : ''}${'$_nr'.padLeft(2, '0')}_$was${_umgebung['GROESSE'] == null ? '' : '_$_groesse'}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
  }
}

class _Vogel extends _Partie<Flucht> {
  _Vogel(super.b);
  final vorrat = fluchtvorrat(_spr);
  @override
  String get id => RundenKapitel.vogelfrei;
  @override
  Flucht neuerTisch() => Flucht(vorrat.europa.netz, vorrat.fassung);
  @override
  Widget seite() => AkteThema(akte: 'vogelfrei', child: Vogeltisch(runde: b.ben, vorrat: vorrat, saat: _saat));

  @override
  void los() {
    final n = gaeste.first.tisch.sitze.length, w = math.Random(_saat), figuren = ([for (final f in Figur.values) f.index]..shuffle(w)).take(figurenzahl(n - 1)).toList()..sort();
    // Ben ist nie die Elster, damit sein Handy eine Figur der Polizei zeigt.
    gaeste.first.folge.bestehe(['los', _saat, Fluchtplan.fuer(figuren).alsListe(), 0, gaeste.first.tisch.sitze.indexWhere((s) => s.$1 != b.ben.ich), vorrat.fassung]);
  }

  @override
  Future<void> spiele(WidgetTester t) async {
    final seite = t.state<VogeltischState>(find.byType(Vogeltisch)), koepfe = {for (final g in gaeste) g: Gegner(g.tisch, schlau: int.parse(_umgebung['SCHLAU'] ?? '2'))};
    var alt = (0, Fluchtphase.ende, 0);
    for (var i = 0; i < 4000 && seite.tisch.laeuft && seite.tisch.nacht <= _bis; i++) {
      final f = seite.tisch;
      final neu = (f.nacht, f.phase, f.entwischt);
      if (neu != alt) {
        final entwischt = neu.$3 < alt.$3;
        alt = neu;
        await warte(t, 8);
        await bild(t, '${f.nacht}_${f.phase.name}${entwischt ? '_entwischt' : ''}');
        if (f.phase == Fluchtphase.polizei) await warte(t, 100);
      }
      for (final g in gaeste) {
        final x = g.tisch;
        final ich = x.platz(g.id);
        if (ich == null || !x.laeuft || !x.fehlen.contains(ich)) continue;
        final offen = x.figurenVon(ich).where((i) => !x.gefahren.contains(i)), zug = koepfe[g]!.zug();
        final was = x.phase == Fluchtphase.elster
            ? zug
            : offen.isEmpty
            ? ['fertig', x.schritt]
            : (zug.first == 'fahr' || zug.first == 'kann') && x.figurenVon(ich).contains(zug[2])
            ? zug
            : ['fahr', x.schritt, offen.first, x.steht[offen.first], ''];
        if (was.first == 'fahr') {
          g.runde.winke(['plant', x.schritt, was[2], was[3], was[4]]);
          await warte(t, 5);
          if (f.nacht < 4) await bild(t, '${f.nacht}_plan');
        }
        g.folge.bestehe(was);
        await warte(t, 3);
      }
      // Auch Bens Handy muss ziehen.
      if (_handy && f.laeuft && f.fehlen.contains(f.platz(b.ben.ich))) {
        final ich = f.platz(b.ben.ich)!, offen = f.figurenVon(ich).where((i) => !f.gefahren.contains(i));
        seite.ziehFrei(offen.isEmpty ? ['fertig', f.schritt] : ['fahr', f.schritt, offen.first, f.steht[offen.first], '']);
      }
      await warte(t, 2);
      if (f.phase == Fluchtphase.polizei && f.gefahren.length == f.steht.length - 1) await bild(t, '${f.nacht}_antworten');
    }
    await warte(t, 14);
    await bild(t, 'ausgang');
    await warte(t, 70);
    await bild(t, 'film');
    await warte(t, 300);
    await bild(t, 'schluss');
  }
}

class _Maulwurf extends _Partie<Maulwurftisch> {
  _Maulwurf(super.b);
  final vorrat = maulwurfvorrat(_spr);
  @override
  String get id => RundenKapitel.maulwurf;
  @override
  Maulwurftisch neuerTisch() => Maulwurftisch(vorrat.fassung, vorrat.orte.length);
  @override
  Widget seite() => AkteThema(akte: 'maulwurf', child: MaulwurfTisch(runde: b.ben, vorrat: vorrat, saat: _saat));

  @override
  void los() {
    final wo = ([for (var i = 0; i < vorrat.orte.length; i++) i]..shuffle(math.Random(_saat))).take(Maulwurftisch.naechte).toList();
    gaeste.first.folge.bestehe(['los', _saat, int.parse(_umgebung['STUFE'] ?? '2'), 0, wo, vorrat.fassung]);
  }

  @override
  Future<void> spiele(WidgetTester t) async {
    final seite = t.state<MaulwurfTischState>(find.byType(MaulwurfTisch)), w = math.Random(_saat), lust = double.parse(_umgebung['LUST'] ?? '0.45');
    var alt = -1;
    for (var i = 0; i < 3000 && seite.tisch.laeuft && seite.tisch.nacht < _bis; i++) {
      final x = seite.tisch, neu = x.schritt != alt, name = '${x.nacht + 1}_${x.phase.name}';
      if (neu) {
        alt = x.schritt;
        await warte(t, 14);
        await bild(t, name);
        if (x.phase == Maulwurfphase.urteil) {
          await warte(t, 60);
          if (x.schritt == alt) await bild(t, '${name}_fertig');
        } else if (x.phase == Maulwurfphase.ergebnis) {
          await warte(t, 100);
          if (x.schritt == alt) await bild(t, '${name}_offen');
        }
      }
      for (final (k, g) in gaeste.indexed) {
        final zug = zugVon(g.tisch, g.id, w, lust: lust);
        if (zug == null) continue;
        if (zug.first == 'team') {
          for (var n = 3; n <= zug.length; n++) {
            g.runde.winke(['waehlt', g.tisch.schritt, ...zug.sublist(2, n)]);
            await warte(t, 4);
          }
          await bild(t, '${name}_denkt');
        }
        g.folge.bestehe(zug);
        await warte(t, 3);
        if (k == 1 && x.schritt == alt) await bild(t, '${name}_b');
      }
      // Ben erst, wenn seine Seite schon aufgenommen ist.
      if (_handy && x.laeuft && x.schritt == alt) {
        if (zugVon(x, b.ben.ich, w, lust: lust) case final zug?) seite.ziehFrei(zug);
      }
      await warte(t, 3);
    }
    await warte(t, 50);
    await bild(t, 'ende');
    await warte(t, 200);
    await bild(t, 'wahrheit');
    await warte(t, 190);
    await bild(t, 'urkunden');
  }
}
