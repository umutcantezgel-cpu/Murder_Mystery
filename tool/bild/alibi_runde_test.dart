// Bildwerkstatt: „Das falsche Alibi“, alle am eigenen Gerät, über ein Relais auf diesem Rechner. Zu sehen ist Bens Gerät.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/alibi_runde_test.dart   →  build/bild/alibirunde_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=8, SPRACHE=en, NUR=skizze.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/gemeinsam/seite.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/stand.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichenblatt.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/runde_hilfe.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import 'alibi_schnecke.dart';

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

  testWidgets('Ein ganzes Spiel, jeder am eigenen Gerät', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final vorrat = Alibivorrat(jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>, _spr), meta = MetaStore.memory()..name = 'Ben';
    final n = int.parse(_umgebung['LEUTE'] ?? '5');
    final b = (await t.runAsync(() => Bankrunde.starten(ben: const LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'm'), gaeste: [..._leute.take(n - 1)])))!;
    final gaeste = [for (final g in b.gaeste) Alibigast(g.runde, vorrat)];

    var nr = 0;
    final da = <String>{};
    Future<void> warte([int mal = 6]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 80));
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
      if (!da.add(was)) return;
      nr++;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/alibirunde_${'$nr'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> tippe(String key) async {
      final wo = find.byKey(ValueKey(key));
      // Oben rechts liegt das Kreuz: in die Mitte rollen, nicht an den Rand.
      if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
      await warte(3);
      await t.tap(wo);
      await warte();
    }

    Future<void> auftritt(Alibispiel s) async {
      await warte(20);
      await bild('faeden');
      await warte(60);
      await bild(s.r.enttarnt ? 'enttarnt' : 'entkommen');
      await tippe('alibi-nach-auftritt');
    }

    await zeige(const GemeinsamSeite(ziel: RundenKapitel.alibi));
    await warte(12);
    await bild('treffen');
    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.alibi));
    await warte();
    await zeige(AlibirundeSeite(vorrat: vorrat));
    await warte(12);
    await bild('allein');
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(16);
    await bild('tisch');
    final seite = t.state<AlibirundeTischState>(find.byType(AlibirundeTisch));
    final nur = _umgebung['NUR']?.split(',');
    for (final a in Rundenart.values) {
      if (nur != null && !nur.contains(a.name)) await tippe('alibi-art-${a.name}');
    }
    await tippe('alibi-los');
    await warte(10);
    while (seite.spiel!.phase != Alibiphase.ende) {
      final s = seite.spiel!, art = s.r.art.name, ich = seite.tisch.platz(b.ben.ich)!, schritt = seite.tisch.schritt;
      final andere = [for (final g in gaeste) if (g.platz != ich) g];
      Alibigast gast(int platz) => andere.firstWhere((g) => g.platz == platz);
      switch (s.phase) {
        case Alibiphase.karten:
          await bild('ansage_$art');
          await tippe('alibi-karte-holen');
          await bild('verdeckt');
          final finger = await t.startGesture(t.getCenter(find.byType(Geheimkarte)));
          await warte(16);
          await bild(s.ahnungslos(ich) ? 'leer_$art' : 'karte_$art');
          await finger.up();
          await warte();
          await tippe('alibi-gemerkt');
          for (final g in andere.skip(1)) {
            g.ziehe('fertig');
          }
          await warte();
          await bild('wartet_karten');
          andere.first.ziehe('fertig');
        case Alibiphase.fragen:
          final wen = s.jetzt.wen;
          await bild(wen == null ? 'frage_drei' : (wen == ich ? 'frage_ich' : 'frage_andere'));
          if (wen == null) {
            andere.first.runde.winke(['drei', schritt]);
            await warte(14);
            await bild('zaehlt');
            await warte(50);
            await bild('jetzt');
            await tippe('alibi-weiter');
          } else if (wen == ich) {
            andere.first.runde.winke(['ruf', 'aha']);
            await warte();
            await bild('zuruf');
            await tippe('alibi-rufen');
            await bild('rufe');
            await tippe('ruf-verdacht');
            await tippe('alibi-weiter');
          } else {
            gast(wen).ziehe('weiter');
          }
        case Alibiphase.zeichnen:
          final punkte = schneckenstrich(s.zug);
          if (s.zeichnet == ich) {
            if (s.zug > 0) await bild('zeichnet_ich');
            final blatt = t.getRect(find.byType(Zeichenblatt)), stift = await t.startGesture(blatt.topLeft + punkte.first * blatt.width);
            for (final p in punkte.skip(1)) {
              await stift.moveTo(blatt.topLeft + p * blatt.width);
            }
            await stift.up();
            await warte(3);
            await tippe('alibi-strich');
          } else {
            final g = gast(s.zeichnet);
            g.runde.winke(['zug', schritt, packe(punkte.take(punkte.length * 2 ~/ 3).toList())]);
            await warte(8);
            if (s.zug > 0) await bild('zeichnet_andere');
            g.ziehe('strich', packe(punkte));
          }
        case Alibiphase.beraten:
          // In der zweiten Runde liegt der Tisch falsch.
          final opfer = s.runde == 1 ? (s.r.falsch + 1) % s.leute.length : s.r.falsch;
          int ziel(int wer) => wer == opfer ? (opfer + 1) % s.leute.length : opfer;
          await warte(10);
          await bild('beraten_$art');
          for (final g in andere.skip(1)) {
            g.ziehe('stimme', s.leute[ziel(g.platz)].gast);
          }
          await tippe('alibi-verdacht-${ziel(ich)}');
          await bild('wahl_$art');
          await tippe('alibi-einwerfen');
          await bild('wartet_stimmen');
          andere.first.ziehe('stimme', s.leute[ziel(andere.first.platz)].gast);
        case Alibiphase.raten:
          await auftritt(s);
          await bild(s.r.falsch == ich ? 'raten_ich' : 'raten_andere');
          if (s.r.falsch == ich) {
            await tippe('alibi-tipp-${s.r.richtig}');
          } else {
            gast(s.r.falsch).ziehe('rate', s.runde == 0 ? s.r.richtig : s.r.auswahl.firstWhere((a) => a != s.r.richtig));
          }
        case Alibiphase.stand:
          if (find.byKey(const ValueKey('alibi-nach-auftritt')).evaluate().isNotEmpty) await auftritt(s);
          if (find.byKey(const ValueKey('alibi-geraten')).evaluate().isNotEmpty) {
            await bild('geraten');
            await tippe('alibi-geraten');
          }
          await warte(24);
          await bild('stand_$art');
          for (final g in andere.skip(1)) {
            g.ziehe('fertig');
          }
          await tippe('alibi-naechste');
          await bild('wartet_weiter');
          andere.first.ziehe('fertig');
        default:
          break;
      }
      for (var i = 0; i < 60 && seite.tisch.schritt == schritt; i++) {
        await warte(1);
      }
      await warte(3);
    }
    await warte(16);
    await bild('ende');
    await zeige(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
