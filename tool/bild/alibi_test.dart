// Bildwerkstatt: ein ganzes Spiel „Das falsche Alibi“, von jedem Schritt ein Bild. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/alibi_test.dart   →  build/bild/alibi_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=8, SAAT=3, SPRACHE=en, NUR=verhoer,skizze,geschichten.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/alibi_seite.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichenblatt.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

/// Eine Schnecke in zwölf Strichen, damit das Blatt aussieht wie am Tisch.
List<Offset> _strich(int i) {
  List<Offset> bogen(double x, double y, double r, double von, double bis, {double enger = 0}) => [
    for (var k = 0; k <= 30; k++)
      if (von + (bis - von) * k / 30 case final w) Offset(x + (r - enger * k / 30) * math.cos(w), y + (r - enger * k / 30) * math.sin(w)),
  ];
  return switch (i) {
    0 => bogen(0.52, 0.52, 0.26, 0.4, 9.2, enger: 0.2),
    1 => [const Offset(0.12, 0.8), const Offset(0.3, 0.83), const Offset(0.6, 0.83), const Offset(0.9, 0.79)],
    2 => [const Offset(0.29, 0.66), const Offset(0.2, 0.6), const Offset(0.16, 0.46), const Offset(0.14, 0.36)],
    3 => [const Offset(0.14, 0.36), const Offset(0.09, 0.3), const Offset(0.06, 0.36), const Offset(0.05, 0.5), const Offset(0.09, 0.7), const Offset(0.12, 0.8)],
    4 => [const Offset(0.13, 0.35), const Offset(0.16, 0.2)],
    5 => [const Offset(0.08, 0.32), const Offset(0.05, 0.18)],
    6 => bogen(0.16, 0.18, 0.018, 0, 6.3),
    7 => bogen(0.05, 0.16, 0.018, 0, 6.3),
    8 => bogen(0.82, 0.2, 0.09, 0, 6.3),
    9 => [const Offset(0.05, 0.92), const Offset(0.3, 0.9), const Offset(0.55, 0.93), const Offset(0.95, 0.9)],
    10 => [const Offset(0.76, 0.9), const Offset(0.74, 0.82), const Offset(0.78, 0.76)],
    _ => [Offset(0.1 + 0.07 * (i - 10), 0.97), Offset(0.12 + 0.07 * (i - 10), 0.92)],
  };
}

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  testWidgets('Ein ganzes Spiel', (t) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final vorrat = Alibivorrat(jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>, _spr), meta = MetaStore.memory();
    final arten = {for (final a in Rundenart.values) if (_umgebung['NUR']?.split(',').contains(a.name) ?? true) a};
    final leute = [for (final g in vorrat.leute.entries.take(int.parse(_umgebung['LEUTE'] ?? '5'))) (g.key, g.value.name)];
    meta.alibi.merkeTisch(leute, 3, arten);
    // Nur die Schnecke ist noch nicht gezeichnet.
    meta.alibi.merkeGehabt([for (final (i, m) in vorrat.motive.indexed) for (var j = 0; j < m.motive.length; j++) if (i + j > 0) 'm$i.$j']);
    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: AlibiSeite(zurueck: '/', saat: int.parse(_umgebung['SAAT'] ?? '7'), vorrat: vorrat),
          ),
        ),
      ),
    );
    final seite = t.state<AlibiSeiteState>(find.byType(AlibiSeite));
    Future<void> warte([int n = 8]) async {
      for (var i = 0; i < n; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    var nr = 0;
    final da = <String>{};
    Future<void> bild(String was) async {
      if (!da.add(was)) return;
      nr++;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/alibi_${'$nr'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> tippe(String key) async {
      final wo = find.byKey(ValueKey(key));
      await t.ensureVisible(wo);
      await warte(2);
      await t.tap(wo);
      await warte(6);
    }

    await warte(20);
    await bild('tisch');
    await tippe('alibi-los');
    while (seite.spiel!.phase != Alibiphase.ende) {
      final s = seite.spiel!, art = s.r.art.name;
      switch (s.phase) {
        case Alibiphase.ansage:
          await bild('ansage_$art');
          await tippe('alibi-austeilen');
        case Alibiphase.karten:
          await bild('verdeckt');
          final finger = await t.startGesture(t.getCenter(find.byType(Geheimkarte)));
          await warte(16);
          await bild(s.ahnungslos(s.dran) ? 'leer_$art' : 'karte_$art');
          await finger.up();
          await warte(5);
          await tippe('alibi-gemerkt');
        case Alibiphase.fragen:
          final wer = s.jetzt.karte.art;
          await bild('frage_${wer.name}');
          if (wer == Kartenart.drei) {
            await tippe('alibi-drei');
            await warte(8);
            await bild('zaehlt');
            await warte(50);
            await bild('jetzt');
          }
          await tippe('alibi-weiter');
        case Alibiphase.zeichnen:
          final blatt = t.getRect(find.byType(Zeichenblatt)), punkte = _strich(s.zug);
          if (s.zug == 6) await bild('zeichnen');
          final stift = await t.startGesture(blatt.topLeft + punkte.first * blatt.width);
          for (final p in punkte.skip(1)) {
            await stift.moveTo(blatt.topLeft + p * blatt.width);
          }
          if (s.zug == 0) {
            await t.pump();
            await bild('strich');
          }
          await stift.up();
          await warte(3);
          await tippe('alibi-strich');
        case Alibiphase.beraten:
          await warte(10);
          await bild('beraten_$art');
          await tippe('alibi-abstimmen');
        case Alibiphase.stimmen:
          await bild('stimmt_ab');
          await tippe('alibi-ich');
          // In der zweiten Runde liegt der Tisch falsch.
          final opfer = s.runde == 1 ? (s.r.falsch + 1) % s.leute.length : s.r.falsch, ziel = s.dran == opfer || s.dran == 1 ? (opfer + 2) % s.leute.length : opfer;
          await tippe('alibi-verdacht-${ziel == s.dran ? opfer : ziel}');
          await bild('wahl_$art');
          await tippe('alibi-einwerfen');
        case Alibiphase.auftritt:
          await warte(28);
          await bild('faeden');
          await warte(80);
          await bild(s.r.enttarnt ? 'enttarnt' : 'entkommen');
          await tippe('alibi-nach-auftritt');
        case Alibiphase.raten:
          await bild('raten_$art');
          await tippe('alibi-tipp-${s.r.auswahl[s.runde == 0 ? s.r.auswahl.indexOf(s.r.richtig) : 0]}');
          await bild('geraten_$art');
          await tippe('alibi-geraten');
        case Alibiphase.stand:
          await warte(24);
          await bild('stand_$art');
          await tippe('alibi-naechste');
        case Alibiphase.ende:
          break;
      }
    }
    await warte(16);
    await bild('ende');
    await tippe('alibi-tisch');
    if (find.byKey(const ValueKey('alibi-buch')).evaluate().isNotEmpty) {
      await tippe('alibi-buch');
      await warte(10);
      await bild('buch');
    }
  });
}
