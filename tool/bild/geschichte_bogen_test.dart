// Bildwerkstatt: alle Seiten und Fenster der langen Geschichte auf Handy und PC.
// Keine Behauptungen; nur zum Ansehen. Aufruf:
//   flutter test tool/bild/geschichte_bogen_test.dart  →  build/bild/geschichte/<gerät>_<seite>.png
//   NUR=verhoer,wahl GERAET=handy SPRACHE=en flutter test …
//   BROWSER=1 zeichnet wie im Browser (lib/stil/schonung.dart)
//   AKTE=zartbitter SATZ=6 NUR=gericht … eine andere Verhandlung, und welcher halbe Satz
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/entscheidung.dart';
import 'package:mordakte/ermittlung/beweishand.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/fundstelle.dart';
import 'package:mordakte/ermittlung/gespraech.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/kapitelende.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/rueckblick.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/ermittlung/siegel.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/verhoer.dart';
import 'package:mordakte/ermittlung/wand.dart';
import 'package:mordakte/game/detektiv_look.dart';
import 'package:mordakte/geschichte/ablage.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/asservate.dart';
import 'package:mordakte/geschichte/gericht_bilder.dart';
import 'package:mordakte/geschichte/gericht_seite.dart';
import 'package:mordakte/geschichte/geschichte_seite.dart';
import 'package:mordakte/geschichte/kartei.dart';
import 'package:mordakte/geschichte/nachtradio.dart';
import 'package:mordakte/geschichte/phantombild.dart';
import 'package:mordakte/geschichte/postkarte.dart';
import 'package:mordakte/geschichte/verhandlung.dart';
import 'package:mordakte/geschichte/wege.dart';
import 'package:mordakte/geschichte/zustellung.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/raetsel_szene.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/erzaehler_szene.dart' show Titelkarte;
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/abend/online_hilfe.dart' show zeigeImThema;
import '../../test/ermittlung/kapitel_test.dart' show spiele;
import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'laptop': Size(1280, 800), 'pc': Size(1600, 900)};

void main() {
  final nur = Platform.environment['NUR']?.split(',');
  final geraet = Platform.environment['GERAET']?.split(',');
  bool will(String name) => nur == null || nur.any(name.startsWith);

  setUpAll(() async {
    Schonung.an = Platform.environment['BROWSER'] == '1';
    SharedPreferences.setMockInitialValues({});
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (geraet != null && !geraet.contains(name)) continue;
    testWidgets(name, (t) async {
      final rahmen = GlobalKey();
      final meta = MetaStore.memory()..name = 'Ben';

      Future<void> bildJetzt(String seite) async {
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/geschichte/${name}_$seite.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
      }

      Future<void> bild(String seite, WidgetBuilder bauer, {double rollen = 0, Future<void> Function()? vorher}) async {
        if (!will(seite)) return;
        await t.pumpWidget(const SizedBox.shrink());
        await zeigeImThema(
          t,
          bauer,
          groesse: groesse,
          huelle: (kind) => RepaintBoundary(key: rahmen, child: ChangeNotifierProvider<MetaStore>.value(value: meta, child: kind)),
        );
        for (var i = 0; i < 8; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 250));
        }
        await vorher?.call();
        if (rollen > 0) {
          await t.drag(find.byType(RollFlaeche).last, Offset(0, -rollen), warnIfMissed: false);
        }
        await t.pump(const Duration(milliseconds: 400));
        await bildJetzt(seite);
        for (Object? f = t.takeException(); f != null; f = t.takeException()) {
          debugPrint('$name $seite: $f');
        }
      }

      late final Ermittlungen v;
      final kapitel = <String, GeladenesKapitel>{};
      await t.runAsync(() async {
        v = await Ermittlungen.verzeichnis();
        for (final id in ['siegel_03', 'ravensmoor_01', 'schlosskeller_03', 'schlosskeller_06', 'geschichte_03', 'ravensmoor_04', 'ravensmoor_09']) {
          kapitel[id] = await v.lade(id, mitgenommen: const {});
        }
      });

      ErmittlungsStand stand(String id, {bool ganz = true}) {
        final g = kapitel[id]!;
        final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
        if (ganz) spiele(s);
        return s;
      }

      Sprecher? sprecher(String id, String wer) {
        final g = kapitel[id]!;
        for (final n in g.kapitel.neue) {
          if (n.id == wer) return (name: n.name, rolle: n.titel, look: LookDef.fromJson(n.look));
        }
        final s = g.daten.szenario.suspectById[g.daten.npcKennung[wer] ?? wer];
        return s == null ? null : (name: s.name.resolve(), rolle: s.role.resolve(), look: s.look);
      }

      Sprecher ich(String id) {
        final d = kapitel[id]!.daten.kanon.figur((kapitel[id]!.daten.kanon.figurenJson['detektiv'] as Map)['id'] as String)!;
        return (name: 'Du', rolle: '', look: detektivLook(d, null));
      }

      /// Ein Fenster vor dem Raum der Akte.
      WidgetBuilder vor(String id, Widget Function(BuildContext context) fenster) => (_) => AkteThema(
            akte: kapitel[id]!.kapitel.akte,
            child: Builder(
              builder: (context) => Scaffold(
                body: Stack(fit: StackFit.expand, children: [Kulissenbild(akte: kapitel[id]!.kapitel.akte, bild: 2), fenster(context)]),
              ),
            ),
          );

      Widget lesung(String id, List<Zeile> zeilen, {String? titel, List<Fakt> neu = const []}) =>
          Lesung(titel: titel, zeilen: zeilen, neu: neu, sprecher: (w) => sprecher(id, w), ich: ich(id), onFertig: () {}, quelle: (f) => (wer: switch (herkunftVon(kapitel[id]!.kapitel)[f.id]?.person) { null => null, final p => sprecher(id, p) }, wo: herkunftVon(kapitel[id]!.kapitel)[f.id]?.stelle));

      Future<void> tippe(int mal) async {
        for (var i = 0; i < mal; i++) {
          await t.tap(find.byKey(const ValueKey('szene-tippen')), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 500));
        }
      }

      final siegel = kapitel['siegel_03']!.kapitel;
      final gespraech = siegel.gespraeche.first;
      final thema = gespraech.themen.reduce((a, b) => a.zeilen.length > b.zeilen.length ? a : b);
      final voll = stand('siegel_03');

      await bild('vorspann', vor('siegel_03', (_) => lesung('siegel_03', siegel.vorspann, titel: siegel.titel)));
      await bild('lesung1', vor('siegel_03', (_) => lesung('siegel_03', thema.zeilen)), vorher: () => tippe(1));
      await bild('lesung2', vor('siegel_03', (_) => lesung('siegel_03', thema.zeilen)), vorher: () => tippe(2));
      {
        final notizen = stand('ravensmoor_01').notizbuch;
        Fakt von(FaktArt a, [bool blatt = false]) => notizen.firstWhere((f) => f.art == a && f.zeilen.isNotEmpty == blatt);
        final funde = [von(FaktArt.ding), von(FaktArt.aussage), von(FaktArt.schrift, true), von(FaktArt.gedanke)];
        for (final (i, f) in funde.indexed) {
          await bild('funde_$i', vor('ravensmoor_01', (_) => lesung('ravensmoor_01', const [], neu: [f, if (i == 0) ...funde.skip(1)])));
        }
        await bild('funde_flug', vor('ravensmoor_01', (_) => lesung('ravensmoor_01', const [], neu: funde)), vorher: () async {
          await t.tap(find.text('Weiter'));
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 120));
          await bildJetzt('funde_flug_a');
          await t.pump(const Duration(milliseconds: 100));
          await bildJetzt('funde_flug_b');
        });
      }
      for (final (i, id) in ['siegel_03', 'ravensmoor_01', 'ravensmoor_09', 'schlosskeller_03'].indexed) {
        final k = kapitel[id]!.kapitel;
        // Einmal ganz am Anfang, sonst mit allem, was man wissen kann.
        final s = ErmittlungsStand(k, gemeinsam: const {}, mitgebracht: kapitel[id]!.mitgebracht);
        for (final x in [for (final g in k.gespraeche) for (final t in g.themen) ...t.wenn, if (i > 0) for (final v in k.verhoere) ...v.wenn]) {
          s.merke(x);
        }
        for (final x in k.fakten.take(4)) {
          s.merke(x.id);
        }
        final leute = {for (final g in k.gespraeche) g.person}.where((p) => sprecher(id, p) != null).toList()..sort((a, b) => s.themen(b).length.compareTo(s.themen(a).length));
        final wer = i == 1 ? leute.firstWhere((p) => s.verhoerMit(p) != null, orElse: () => leute.first) : leute.first;
        if (i == 2) s.frage(s.themen(wer).first);
        await bild('gespraech_$i', vor(id, (_) => GespraechsFenster(stand: s, person: wer, sprecher: sprecher(id, wer)!, onThema: (_) {}, onZeigen: () {}, onVerhoer: (_) {}, onZu: () {}, onFrueher: () {})));
        final stellen = k.stellen.toList()..sort((a, b) => b.handgriffe.length.compareTo(a.handgriffe.length));
        final stelle = stellen[i == 0 ? 0 : i * 2];
        for (final h in stelle.handgriffe) {
          h.wenn.forEach(s.merke);
        }
        if (i == 0) s.greife(stelle, stelle.handgriffe.first);
        await bild('stelle_$i', vor(id, (_) => StellenFenster(stand: s, stelle: stelle, onGriff: (_) {}, onZu: () {})));
      }
      for (final id in kapitel.keys) {
        final v = kapitel[id]!.kapitel.verhoere.firstOrNull;
        if (v == null) continue;
        await bild('verhoer_$id', vor(id, (_) => VerhoerFenster(stand: stand(id), leute: (w) => sprecher(id, w), onBeleg: (_, _) {}, verhoer: v, sprecher: sprecher(id, v.person)!, onNachhaken: (_) {}, onWidersprechen: (_) {}, onZu: () {})), vorher: () async {
          final b = v.runden.first.behauptungen, i = b.indexWhere((x) => x.bricht.isNotEmpty);
          final erste = find.byKey(ValueKey('karte-${stand(id).notizbuch.reversed.elementAt(1).id}'));
          final zug = await t.startGesture(t.getTopLeft(erste) + const Offset(40, 30));
          final ziel = t.getCenter(find.byKey(ValueKey('satz-$i')));
          for (var n = 0; n < 12; n++) {
            await zug.moveTo(Offset.lerp(t.getTopLeft(erste) + const Offset(40, 30), ziel, n / 11)!);
            await t.pump(const Duration(milliseconds: 30));
          }
          await t.pump(const Duration(milliseconds: 200));
          await bildJetzt('verhoer_zug_$id');
          await zug.moveTo(const Offset(10, 300));
          await zug.up();
          for (var n = 0; n < 12; n++) {
            await t.pump(const Duration(milliseconds: 30));
          }
          await t.tap(find.byKey(ValueKey('satz-$i')), warnIfMissed: false);
          final dauer = Kapitelstimme.lesezeit(b[i].text) * 0.55;
          for (var ms = 0; ms < dauer.inMilliseconds; ms += 40) {
            await t.pump(const Duration(milliseconds: 40));
          }
        });
        final b = v.runden.first.behauptungen.firstWhere((x) => x.bricht.isNotEmpty);
        for (final ms in [600, 900, 1900]) {
          final los = ValueNotifier(false);
          await bild(
            'widerlegt_${id}_$ms',
            vor(id, (_) => ValueListenableBuilder(
                  valueListenable: los,
                  builder: (_, an, _) => an ? WiderlegtMoment(satz: b.text, beleg: kapitel[id]!.kapitel.faktVon[b.bricht.first] ?? kapitel[id]!.mitgebracht[b.bricht.first]!, sprecher: sprecher(id, v.person)!, onFertig: () {}) : const SizedBox.shrink(),
                )),
            vorher: () async {
              los.value = true;
              for (var z = 0; z < ms - 400; z += 20) {
                await t.pump(const Duration(milliseconds: 20));
              }
            },
          );
        }
      }
      await bild('notizbuch', vor('ravensmoor_01', (_) => NotizbuchFenster(stand: stand('ravensmoor_01'), onZu: () {}, onErtrag: (_) {})));
      for (final id in kapitel.keys) {
        Widget wand(BuildContext _) => NotizbuchFenster(stand: stand(id), sprecher: (w) => sprecher(id, w), merk: WandMerk(), onZu: () {}, onErtrag: (_) {});
        await bild('wand_$id', vor(id, wand));
        final f = stand(id).notizbuch.where((f) => f.zeilen.isNotEmpty).firstOrNull ?? stand(id).notizbuch.last;
        await bild('wand_blatt_$id', vor(id, wand), vorher: () async {
          t.state<FallwandState>(find.byType(Fallwand)).widget.onKarte(f.id);
          await t.pump(const Duration(milliseconds: 100));
          t.state<FallwandState>(find.byType(Fallwand)).zeige(f.id);
          await t.pump(const Duration(milliseconds: 700));
        });
      }
      await bild('blatt', vor('ravensmoor_01', (_) => NotizbuchFenster(stand: stand('ravensmoor_01'), onZu: () {}, onErtrag: (_) {})), vorher: () async {
        final s = stand('ravensmoor_01').notizbuch.where((f) => f.zeilen.isNotEmpty).firstOrNull;
        if (s != null) await t.ensureVisible(find.byKey(ValueKey('fakt-${s.id}')));
        if (s != null) await t.tap(find.byKey(ValueKey('fakt-${s.id}')), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 300));
      });
      final gast = sprecher('siegel_03', gespraech.person)!;
      Widget zeigen(BuildContext _) => NotizbuchFenster(stand: voll, frage: 'Was zeigst du ${gast.name}?', look: gast.look, sprecher: (w) => sprecher('siegel_03', w), gezeigt: (f) => f == voll.notizbuch.reversed.elementAt(3).id, onWahl: (_) {}, onZu: () {}, onErtrag: (_) {});
      await bild('vorlegen', vor('siegel_03', zeigen));
      await bild('vorlegen_liste', vor('siegel_03', zeigen), vorher: () async {
        await t.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await t.pump(const Duration(milliseconds: 300));
      });
      await bild('vorlegen_gezogen', vor('siegel_03', zeigen), vorher: () async {
        final karte = find.byKey(ValueKey('fakt-${voll.notizbuch.reversed.elementAt(2).id}'));
        await t.tap(karte);
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 60));
        }
        final finger = await t.startGesture(t.getTopLeft(karte) + const Offset(80, 60));
        for (var i = 0; i < 9; i++) {
          await finger.moveBy(Offset(groesse.width > 900 ? 6 : 4, -groesse.height * 0.045));
          await t.pump(const Duration(milliseconds: 40));
        }
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 80));
        }
      });
      for (final (i, id) in ['ravensmoor_01', 'geschichte_03'].indexed) {
        final alt = stand(id);
        await bild('rueckblick_$i', vor(id, (_) => RueckblickFenster(titel: kapitel[id]!.kapitel.titel, bilder: rueckblickAus(alt.notizbuch, kapitel: kapitel[id]!.kapitel, sprecher: (w) => sprecher(id, w)), kulisse: i == 0 ? 'ravensmoor' : '', ziel: kapitel[id]!.kapitel.ziele.first.text, ich: ich(id), onFertig: () {})), vorher: () async {
          await t.tap(find.byKey(const ValueKey('rueckblick-tippen')));
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 300));
          if (i == 0) return bildJetzt('rueckblick_lauf');
          for (var n = 0; n < 5; n++) {
            if (n < 4) await bildJetzt('rueckblick_s$n');
            await t.tapAt(const Offset(30, 400));
            await t.pump(const Duration(milliseconds: 16));
            await t.pump(const Duration(milliseconds: 700));
          }
        });
      }
      ErmittlungsStand mitten(String id, int fertig) {
        final s = stand(id, ganz: false)..merke('m_vorspann');
        final ziele = s.kapitel.ziele;
        for (final z in ziele.take(fertig + 1)) {
          [...z.wenn, if (ziele.indexOf(z) < fertig) ...z.fertig].map((m) => m.split('|').first).where((m) => !m.startsWith('!')).forEach(s.merke);
        }
        return s;
      }

      for (final (i, id) in ['ravensmoor_01', 'ravensmoor_09'].indexed) {
        final s = mitten(id, 3);
        await bild('ziele_$i', vor(id, (_) => ZieleFenster(stand: s, onZu: () {}, onRueckblick: () {}, onNotizbuch: () {})), vorher: () async {
          final u = find.byType(Umschlag);
          if (i == 1 || u.evaluate().isEmpty) return;
          await t.tap(u.first);
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 300));
          await bildJetzt('ziele_umschlag');
          for (var n = 0; n < 6; n++) {
            await t.pump(const Duration(milliseconds: 200));
          }
        });
      }
      {
        final s = mitten('ravensmoor_01', 1), merk = ZielMerk()..zettel = mitten('ravensmoor_01', 0).kapitel.ziele.first;
        await bild('zettel', vor('ravensmoor_01', (_) => Align(alignment: const Alignment(-0.6, -0.8), child: SizedBox(width: 330, child: ZielZettel(ziel: s.ziele.where((z) => !s.erreicht(z)).firstOrNull, stand: s, merk: merk, onTap: () {})))));
      }
      // Eine kurze Wahl, eine lange und eine mit drei Antworten.
      final wahlen = [for (final g in kapitel.values) for (final e in g.kapitel.ereignisse) if (e.wahl != null) (id: g.kapitel.id, wahl: e.wahl!)];
      int laenge(Wahl w) => w.optionen.map((o) => o.text.length).reduce((a, b) => a > b ? a : b);
      wahlen.sort((a, b) => laenge(a.wahl).compareTo(laenge(b.wahl)));
      for (final (i, w) in [wahlen.first, wahlen.last, ?wahlen.where((w) => w.wahl.optionen.length > 2).firstOrNull].indexed) {
        final wer = kapitel[w.id]!.kapitel.gespraeche.first.person;
        await bild('wahl_$i', vor(w.id, (_) => WahlFenster(wahl: w.wahl, look: sprecher(w.id, wer)?.look, onWahl: (_) {})), vorher: i != 1 ? null : () async {
          await (await t.startGesture(t.getCenter(find.byKey(ValueKey('entscheidung-${w.wahl.optionen.last.id}'))))).up();
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 180));
        });
      }
      await bild('bericht', vor('ravensmoor_01', (_) => BerichtFenster(stand: stand('ravensmoor_01'), onRichtig: () {}, onZu: () {})));
      await bild('bericht_stempel', vor('ravensmoor_01', (_) => BerichtFenster(stand: stand('ravensmoor_01'), onRichtig: () {}, onZu: () {})), vorher: () async {
        await t.tap(find.byIcon(Icons.task_alt_rounded), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 60));
        await t.pump(const Duration(milliseconds: 460));
      });
      // Das goldene Siegel: heil, mit Rissen, gebrochen; auf der Titelseite; im Umschlag.
      await bild('siegel', vor('ravensmoor_01', (context) => Center(child: Wrap(spacing: 28, runSpacing: 28, alignment: WrapAlignment.center, children: [const Goldsiegel(blass: true, groesse: 150), for (var i = 0; i <= ErmittlungsStand.siegelFehler; i++) Goldsiegel(risse: i, groesse: 150), for (var i = 0; i <= ErmittlungsStand.siegelFehler; i++) Goldsiegel(risse: i, groesse: 46)]))));
      for (final an in const [false, true]) {
        await bild('siegel_wahl_${an ? 1 : 0}', vor('ravensmoor_01', (context) => MFilmszene(figuren: Titelkarte(oben: 'Kapitel 1', titel: Titelkarte.schrift(context, 'Die Nacht davor'), unten: 'Ein Hof im Schnee'), text: SiegelWahl(an: an, onWahl: (_) {}), aktionen: [MKnopf(text: 'Weiter', onPressed: () {})])));
      }
      {
        final s = mitten('ravensmoor_01', 3)..merke(ErmittlungsStand.siegelMerkmal);
        await bild('siegel_wacht', vor('ravensmoor_01', (_) => Stack(fit: StackFit.expand, children: [ZieleFenster(stand: s, onZu: () {}, onNotizbuch: () {}), SiegelWacht(stand: s)])), vorher: () async {
          for (var n = 0; n < 3; n++) {
            s.entdeckt('probe');
            await t.pump(const Duration(milliseconds: 16));
            await t.pump(const Duration(milliseconds: 700));
            await t.pump(const Duration(milliseconds: 500));
            await bildJetzt('siegel_wacht_$n');
            await t.pump(const Duration(seconds: 3));
          }
        });
      }
      final entschieden = siegel.ereignisse.where((e) => e.wahl != null).firstOrNull;
      await bild('ende', vor('siegel_03', (_) => EndeFenster(stand: voll..merke(ErmittlungsStand.siegelMerkmal)..merke('wahl:${entschieden?.id}=${entschieden?.wahl!.optionen.first.id}'), leute: [for (final g in {for (final g in siegel.gespraeche) g.person}) ?sprecher('siegel_03', g)], kulisse: 'siegel', bild: 4, folgt: (id: 'siegel_04', titel: v.titel('siegel_04')), abzeichen: const [Abzeichen.verhoer, Abzeichen.sterne], onWeiter: () {}, onZurueck: () {})));
      await bild('ende_voll', vor('siegel_03', (_) => EndeFenster(stand: voll..merke(ErmittlungsStand.siegelMerkmal)..merke('wahl:${entschieden?.id}=${entschieden?.wahl!.optionen.first.id}'), leute: [for (final g in {for (final g in siegel.gespraeche) g.person}) ?sprecher('siegel_03', g)], kulisse: 'siegel', bild: 4, folgt: (id: 'siegel_04', titel: v.titel('siegel_04')), abzeichen: const [Abzeichen.ganz, Abzeichen.sterne, Abzeichen.kreuzung, Abzeichen.siegelkranz], onWeiter: () {}, onZurueck: () {})));
      // Das erste Kapitel hat sieben Leute, am Handy wird es dort am engsten.
      final erstes = kapitel['ravensmoor_01']!.kapitel, wahl = erstes.ereignisse.where((e) => e.wahl != null).first;
      await bild('ende_erstes', vor('ravensmoor_01', (_) => EndeFenster(stand: stand('ravensmoor_01')..merke('wahl:${wahl.id}=${wahl.wahl!.optionen.first.id}'), leute: [for (final g in {for (final g in erstes.gespraeche) g.person}) ?sprecher('ravensmoor_01', g)], kulisse: 'ravensmoor', bild: 1, folgt: (id: 'ravensmoor_02', titel: v.titel('ravensmoor_02')), abzeichen: const [Abzeichen.verhoer, Abzeichen.sterne], onWeiter: () {}, onZurueck: () {})));
      for (final (n, id) in ['siegel_03', 'ravensmoor_01', kapitel.keys.last].indexed) {
        final graph = kapitel[id]!.daten.kanon.graph;
        final wer = {for (final g in kapitel[id]!.kapitel.gespraeche) g.person}.map((g) => sprecher(id, g)).nonNulls.toList();
        final orte = graph.orte.values.where((o) => graph.raeume[o.raum] != null).toList();
        final leute = [for (final (i, w) in wer.take(7).indexed) (wer: w, raum: orte[(i * 5) % orte.length].raum, ort: Offset(orte[(i * 5) % orte.length].x, orte[(i * 5) % orte.length].y))];
        final hier = orte.first;
        await bild('orte_$n', vor(id, (_) => OrteFenster(onZu: () {}, onGeh: (_) {},
              plan: (
                graph: graph,
                ich: (look: wer.last.look, ort: Offset(hier.x, hier.y)),
                leute: [for (final p in leute) (wer: p.wer, ort: p.ort)],
                freunde: const [],
              ),
              raeume: [
                for (final (i, r) in graph.raeume.values.indexed)
                  if (i % 5 != 4 || r.id == hier.raum)
                    (id: r.id, name: r.anzeigename, hier: r.id == hier.raum, leute: [for (final p in leute) if (p.raum == r.id) p.wer], wege: [for (final p in leute) if (p.raum == r.id) (name: p.wer.name, los: () {})], offen: i % 3 == 1),
              ],
            )), vorher: n != 1 ? null : () async {
          final ziel = graph.raeume.values.where((r) => r.id != hier.raum && leute.any((p) => p.raum == r.id)).first;
          await t.tap(find.byKey(ValueKey('plan-${ziel.id}')), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 600));
          await t.tap(find.byKey(const ValueKey('plan-geh')), warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(milliseconds: 380));
        });
      }
      for (final id in kapitel.keys) {
        for (final r in kapitel[id]!.kapitel.raetselVon.values) {
          if (r.art == RaetselArt.handgriff || r.art == RaetselArt.schleichen) continue;
          await bild('raetsel_${r.art.name}_$id', vor(id, (_) => HandgriffSzene(szene: raetselSzene(r.art.name, r.daten)!, daten: kapitel[id]!.daten, onZurueck: () {}, onFertig: (_) {})));
        }
      }

      // Die Seiten: erst ganz neu, dann mitten in der Geschichte.
      await bild('uebersicht_neu', (_) => const GeschichteSeite());
      await t.runAsync(() async {
        for (final k in v.kapitel.takeWhile((k) => k != 'ravensmoor_05')) {
          meta.schliesseErmittlung(k, sterne: 1 + k.codeUnits.last % 3, minuten: 48);
          if (k.codeUnits.last % 3 == 2) meta.setzeGeschichte(siegelTat(k));
        }
      });
      for (final a in [Abzeichen.verhoer, Abzeichen.hilfe, Abzeichen.schleichen]) {
        meta.setzeGeschichte(a.tat);
      }
      for (final (i, id) in ['ravensmoor_02', 'geschichte_01', 'schlosskeller_08'].indexed) {
        await bild('postkarte_$i', (_) => Center(child: FittedBox(child: Kapitelkarte(id: id, nr: int.parse(id.split('_').last), titel: v.titel(id), sterne: 3 - i, siegel: i != 1))));
      }
      // Asservatenkammer: aus den gelösten Kapiteln fehlt hier und da ein Stück.
      Future<void> bis(Finder f) async {
        for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 60));
        }
        await t.pump(const Duration(seconds: 1));
      }

      // Weggabelungen: zwei Kapitel mit Mitschrift, eines aus der Zeit davor.
      const wege = ['blue_palm_01', 'blue_palm_02', 'blue_palm_03'];
      await t.runAsync(() async {
        for (final id in wege) {
          final g = await v.lade(id, mitgenommen: const {});
          final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht);
          spiele(s);
          meta.schliesseErmittlung(id, sterne: 3, minuten: 60, merker: s.neueMerker, verlauf: id.endsWith('3') ? null : s.verlauf,
              wege: {for (final m in s.merkmale) if (m.startsWith('wahl:')) m.substring(5), if (id.endsWith('2')) for (final e in g.kapitel.wahlen.take(1)) '${e.id}=${e.wahl!.optionen.last.id}'});
        }
        await Wege.laden(meta, wege);
      });
      Finder zettel() => find.byWidgetPredicate((w) => w is Icon && w.icon == Icons.expand_more_rounded);
      await bild('wege', (_) => const WegeSeite(reihe: 'blue_palm'), vorher: () async {
        await bis(zettel());
        await t.ensureVisible(zettel().first);
        await t.tap(zettel().first);
        await t.pump();
        await t.pump(const Duration(milliseconds: 800));
      });
      await bild('wege_ziel', (_) => const WegeSeite(kapitel: 'blue_palm_02'), vorher: () => bis(zettel()));

      await t.runAsync(() => Phantombild.mische(meta, 'ravensmoor'));
      final pruefen = find.byKey(const ValueKey('phantom-pruefen')), weiter = find.byKey(const ValueKey('phantom-weiter'));
      Future<void> warte(int ms) async {
        for (var i = 0; i < ms; i += 50) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      // Vor Gericht: Auftakt, halber Satz, ergänzt, Zeugen, Schlusswort, Urteil.
      final akte = Platform.environment['AKTE'] ?? 'ravensmoor', nummer = int.parse(Platform.environment['SATZ'] ?? '3') - 1;
      final gericht = await t.runAsync(() => Verhandlung.laden(meta, akte));
      Future<void> lies(Finder ziel) async {
        await bis(find.byType(Geschworenenbank));
        for (var i = 0; i < 90 && ziel.evaluate().isEmpty; i++) {
          final tippen = find.byKey(const ValueKey('szene-tippen'));
          if (tippen.evaluate().isNotEmpty) await t.tapAt(t.getCenter(tippen.last));
          await t.pump(const Duration(milliseconds: 60));
        }
        await t.pump(const Duration(milliseconds: 900));
      }

      void saal(int runde, List<String> gewonnen, [List<String> gerufen = const [], List<int> gesagt = const []]) => meta.merkeProzess(akte, {'runde': runde, 'fehler': 0, 'gewonnen': gewonnen, 'gespielt': <String>[], 'gerufen': gerufen, 'gesagt': gesagt});
      final stuehle = [for (final s in gericht!.stuehle) s.id];
      final seite = GerichtSeite(akte: akte);
      final zeugen = [for (final z in gericht.zeugen) z.person];
      final hilfe = find.byKey(const ValueKey('gericht-hilfe'));
      if (nur?.any((n) => n.startsWith('gericht')) ?? true) {
        for (final k in v.kapitel.where((k) => k.startsWith('${akte}_'))) {
          if (meta.ermittlungFertig(k) == null) meta.schliesseErmittlung(k, sterne: 3, minuten: 60);
        }
        await bild('gericht_ladung', (_) => GeschichteSeite(teil: akte), vorher: () async {
          final blatt = find.byType(Vorladungsblatt);
          await bis(blatt);
          await t.ensureVisible(blatt);
          await t.pump(const Duration(milliseconds: 600));
        });
        await bild('gericht_auftakt', (_) => seite, vorher: () => bis(find.byKey(const ValueKey('szene-tippen'))));
        saal(nummer, stuehle.take(3).toList());
        await bild('gericht_satz', (_) => seite, vorher: () async {
          await lies(hilfe);
          await bildJetzt('gericht_satz');
          await t.tap(find.byKey(ValueKey('stuhl-${stuehle[1]}')));
          await warte(400);
          await bildJetzt('gericht_stuhl');
          await t.tap(find.byKey(ValueKey('stuhl-${stuehle[1]}')));
          await t.tap(hilfe);
          await warte(200);
        });
        saal(nummer, stuehle.take(3).toList());
        await bild('gericht_ergaenzt', (_) => seite, vorher: () async {
          await lies(hilfe);
          final p = Prozess(gericht, stand: meta.prozess(akte));
          final karte = find.byKey(ValueKey('karte-${p.satz.antworten.firstWhere((a) => p.hand.any((f) => f.id == a.fakt)).fakt}'), skipOffstage: false);
          await t.dragUntilVisible(karte, find.byType(Beweishand), const Offset(-120, 0));
          await warte(200);
          final von = t.getCenter(karte), nach = t.getCenter(find.byType(Schnittblatt)) + const Offset(0, 50);
          final g = await t.startGesture(von, kind: ui.PointerDeviceKind.mouse);
          for (var i = 1; i <= 12; i++) {
            await g.moveTo(Offset.lerp(von, nach, i / 12)!);
            await t.pump(const Duration(milliseconds: 16));
          }
          await bildJetzt('gericht_ziehen');
          await g.up();
          await warte(1400);
        });
        saal(6, stuehle.take(5).toList());
        await bild('gericht_zeugen', (_) => seite, vorher: () => lies(find.byKey(ValueKey('zeuge-${zeugen.first}'))));
        await bild('gericht_frage', (_) => seite, vorher: () async {
          await lies(find.byKey(ValueKey('zeuge-${zeugen.first}')));
          await t.tap(find.byKey(ValueKey('zeuge-${zeugen.first}')));
          await t.pump();
          await lies(find.byKey(ValueKey('frage-${gericht.zeugen.first.fragen.first.id}')));
        });
        saal(6, stuehle.take(9).toList(), zeugen.take(3).toList());
        await bild('gericht_schluss', (_) => seite, vorher: () => lies(find.byKey(const ValueKey('schluss-0'))));
        saal(6, stuehle, zeugen.take(3).toList(), [0, 1, 2]);
        await bild('gericht_urteil', (_) => seite, vorher: () => lies(find.byKey(const ValueKey('gericht-nochmal'))));
        if (nur?.every((n) => n.startsWith('gericht')) ?? false) return;
      }

      await bild('phantom', (_) => PhantombildSeite(meta: meta, reihe: 'ravensmoor', zufall: math.Random(4), onZu: () {}), vorher: () async {
        await bis(pruefen);
        await t.tap(find.byKey(const ValueKey('schieb-1-rechts')));
        await warte(120);
        await bildJetzt('phantom_schub');
        await warte(600);
      });
      await bild('phantom_geprueft', (_) => PhantombildSeite(meta: meta, reihe: 'ravensmoor', zufall: math.Random(4), onZu: () {}), vorher: () async {
        await bis(pruefen);
        await t.tap(pruefen);
        await warte(4200);
      });
      await bild('phantom_ende', (_) => PhantombildSeite(meta: meta, reihe: 'ravensmoor', zufall: math.Random(4), onZu: () {}), vorher: () async {
        for (var i = 0; i < Phantombild.gesichter; i++) {
          await bis(pruefen);
          await t.tap(find.byKey(ValueKey('schieb-${i % 4}-links')));
          await warte(400);
          await t.tap(pruefen);
          await warte(4200);
          await t.tap(weiter);
          await warte(600);
        }
      });

      final bestand = Asservate.bestand(v);
      meta.schliesseErmittlung('schlosskeller_01', sterne: 2, minuten: 50, mitgenommen: [for (final k in bestand.keys) if (meta.ermittlungFertig(k) != null || k == 'schlosskeller_01') for (final (i, x) in bestand[k]!.indexed) if (i % 5 != 3) x]);
      await t.runAsync(() => Asservate.laden([for (final k in bestand.keys) if (meta.ermittlungFertig(k) != null) k]));
      await bild('asservate', (_) => const AsservatenSeite(), vorher: () => bis(find.byType(Archivkasten)));
      await bild('asservate_kasten', (_) => const AsservatenSeite(reihe: 'schlosskeller'), vorher: () => bis(find.byType(Stueckbild)));
      for (final akten in const [true, false]) {
        final name = akten ? 'ablage_akten' : 'ablage_kapitel';
        await bild(name, (_) => AblageSeite(meta: meta, nachAkten: akten, zufall: math.Random(7), onZu: () {}), vorher: () async {
          await bis(find.byKey(const ValueKey('ablage-karte')));
          if (akten) return;
          await bildJetzt('${name}_ruhe');
          for (var i = 0; i < 4; i++) {
            await t.tap(find.byKey(const ValueKey('ablage-1')));
            await t.pump(const Duration(milliseconds: 16));
            await t.pump(const Duration(milliseconds: 700));
            if (i == 1) await bildJetzt('${name}_wurf');
            await t.pump(const Duration(seconds: 1));
            await t.pump(const Duration(milliseconds: 100));
          }
        });
      }
      await bild('ablage_ende', (_) => AblageSeite(meta: meta, nachAkten: false, zufall: math.Random(7), onZu: () {}), vorher: () async {
        await bis(find.byKey(const ValueKey('ablage-karte')));
        for (var i = 0; i < Sortierspiel.laenge; i++) {
          await t.tap(find.byKey(ValueKey('ablage-${i % 3}')));
          await t.pump(const Duration(milliseconds: 16));
          await t.pump(const Duration(seconds: 2));
          await t.pump(const Duration(milliseconds: 100));
        }
        await t.pump(const Duration(seconds: 1));
      });
      await bild('abzeichen', (_) => const AbzeichenSeite());
      await bild('abzeichen_unten', (_) => const AbzeichenSeite(), rollen: groesse.width < 600 ? 700 : 400);
      // Vor der Seite laden: Was die Uhr des Tests einmal holt, kommt außerhalb nicht mehr an.
      final uhr = Stopwatch()..start();
      final karten = (await t.runAsync(() => Kartei.laden(meta, 'schlosskeller')))!;
      debugPrint('KARTEI ${uhr.elapsedMilliseconds} ms');
      await bild('kartei', (_) => const KarteiSeite(reihe: 'schlosskeller'), vorher: () async {
        for (var i = 0; i < 40 && find.byType(Personenkarte).evaluate().isEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
          await t.pump(const Duration(milliseconds: 60));
        }
      });
      await bild('kartei_karte', (_) => KarteiAuszug(karte: karten[1], onZu: () {}));
      await bild('kartei_karte_unten', (_) => KarteiAuszug(karte: karten[2], onZu: () {}), rollen: 700);
      await bild('uebersicht_mitte', (_) => const GeschichteSeite());
      await bild('uebersicht_wand', (_) => const GeschichteSeite(), rollen: groesse.width < 600 ? 760 : 300);
      await bild('uebersicht_hand', (_) => const GeschichteSeite(teil: 'ravensmoor'), vorher: () async {
        final foto = find.byKey(const ValueKey('kapitel-ravensmoor_03'));
        await t.ensureVisible(foto);
        await t.pump(const Duration(milliseconds: 400));
        await t.tap(foto);
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
      });
      await bild('uebersicht_keller', (_) => const GeschichteSeite(teil: 'schlosskeller'), rollen: groesse.width < 600 ? 1100 : 600);
      for (final (i, z) in (await t.runAsync(Zustellung.laden))!.where((z) => z.nach == 'gewoelbe').indexed) {
        if (i < 2) meta.setzeGeschichte(z.zugestellt);
      }
      await bild('uebersicht_post', (_) => const GeschichteSeite(teil: 'gewoelbe'), rollen: 5000);
      await bild('uebersicht_zu', (_) => const GeschichteSeite(teil: 'blue_palm'));
      await bild('uebersicht_frei', (_) => const GeschichteSeite(teil: 'zartbitter'));
      await bild('radio_bereit', (_) => const NachtradioSeite(nr: 3));
      meta.setzeGeschichte('folge_1');
      await bild('radio_nachher', (_) => const NachtradioSeite(nr: 1));
      await bild('post_neu', (_) => const ZustellungSeite(id: 'schluckauf'), vorher: () async {
        await t.tap(find.byKey(const ValueKey('spur-0')), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 400));
      });
      meta.setzeGeschichte('post_schluckauf_0');
      await bild('post_fragen', (_) => const ZustellungSeite(id: 'schluckauf'), rollen: groesse.width < 600 ? 900 : 300);
      meta.setzeGeschichte('post_schluckauf');
      await bild('post_fertig', (_) => const ZustellungSeite(id: 'schluckauf'));
      await bild('kapitel', (_) => const ErmittlungSeite(kapitel: 'siegel_03'));
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
