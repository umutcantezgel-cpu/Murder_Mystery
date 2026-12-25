// Bildwerkstatt: „Auf Sendung“ auf Handy und PC. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   GERAET=handy SPRACHE=en NUR=uebersicht,folge,uebung,schreiben,sitze,geraete FOLGE=5 (heute: der Kurzkrimi des Tages) flutter test --no-pub tool/bild/auf_sendung_bogen_test.dart  →  build/bild/auf_sendung/
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/auf_sendung_seite.dart';
import 'package:mordakte/auf_sendung/bandpost.dart';
import 'package:mordakte/auf_sendung/kurzkrimi.dart';
import 'package:mordakte/auf_sendung/kurzplan.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/runde.dart';
import 'package:mordakte/auf_sendung/runde_seite.dart';
import 'package:mordakte/auf_sendung/schreib_seite.dart';
import 'package:mordakte/auf_sendung/sendung_seite.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/auf_sendung/uebung.dart';
import 'package:mordakte/auf_sendung/uebung_seite.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/auf_sendung/spieler.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'klein': Size(360, 640), 'quer': Size(844, 390), 'pc': Size(1600, 900), 'laptop': Size(1280, 720)};

void main() {
  final geraet = Platform.environment['GERAET']?.split(',') ?? const ['handy', 'pc'];
  final nur = Platform.environment['NUR']?.split(',');
  final nr = switch (Platform.environment['FOLGE']) { 'heute' => Kurzbuch.desTages(Nachtkalender.heute), final n => int.parse(n ?? '1') };
  final sprache = Platform.environment['SPRACHE'] ?? 'de';
  late Programm p;
  late Zettel z;
  late Folge folge;
  late Kurzbuch buch;

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    HttpOverrides.global = null;
    p = await Programm.laden();
    z = await Zettel.laden();
    buch = await Kurzbuch.laden();
    folge = Kurzbuch.istKurz(nr) ? buch.folge(nr) : p.folgen[nr - 1];
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (!geraet.contains(name)) continue;
    for (final was in const ['uebersicht', 'folge', 'uebung', 'schreiben', 'sitze', 'geraete']) {
      if (nur != null && !nur.contains(was)) continue;
      testWidgets('$name $was', (t) async {
        t.view.physicalSize = groesse;
        t.view.devicePixelRatio = 1;
        final rahmen = GlobalKey(), meta = MetaStore.memory();
        final gesendet = int.parse(Platform.environment['STAND'] ?? '3');
        for (var i = 0; i < gesendet; i++) {
          final s = const [3, 4, 2][i % 3];
          meta.merkeSendung(p.folgen[i].id, s, gold: s == 4);
        }
        Future<void> zeige(Widget seite) => t.pumpWidget(
              ChangeNotifierProvider.value(
                value: meta,
                child: RepaintBoundary(
                  key: rahmen,
                  child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AkteThema(akte: 'auf_sendung', child: seite)),
                ),
              ),
            );
        Future<void> bild(String wort) async {
          await t.runAsync(() async {
            final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: groesse.width > 1000 ? 1 : 2);
            File('build/bild/auf_sendung/${name}_${was == 'folge' ? nr : '${was}_$nr'}_$wort${sprache == 'de' ? '' : '_$sprache'}.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          });
        }

        addTearDown(() {
          for (Object? f = t.takeException(); f != null; f = t.takeException()) {
            debugPrint('$name $was: $f');
          }
        });
        if (was == 'uebersicht') {
          await zeige(const AufSendungSeite(zurueck: '/'));
          for (var i = 0; i < 6; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
            await t.pump(const Duration(milliseconds: 250));
          }
          await bild('0');
          if (gesendet >= Programm.staffel) {
            await t.ensureVisible(find.text(sprache == 'de' ? 'Fräulein Fips verreist' : 'Miss Fips Goes Away'));
            await t.pump(const Duration(milliseconds: 400));
            await bild('1kopf');
            await t.ensureVisible(find.byKey(ValueKey('folge-${gesendet + 1}')));
            await t.pump(const Duration(milliseconds: 400));
            return bild('2staffel');
          }
          await t.ensureVisible(find.byKey(const ValueKey('send-leute-3')));
          await t.tap(find.byKey(const ValueKey('send-leute-3')));
          await t.pump(const Duration(milliseconds: 400));
          return bild('1leute');
        }
        if (was == 'schreiben') {
          meta.eigenerKrimi = Kurzplan.wuerfle(buch, nr).nummer;
          await zeige(SchreibSeite(programm: p, buch: buch, onProbe: (_) {}, onZu: () {}, stumm: true));
          await t.pump(const Duration(milliseconds: 400));
          await bild('0');
          for (final (i, taste) in const ['stufe-3', 'vor-1', 'taeter-1', 'schreib-code'].indexed) {
            await t.ensureVisible(find.byKey(ValueKey(taste)));
            if (i < 3) await t.tap(find.byKey(ValueKey(taste)));
            await t.pump(const Duration(milliseconds: 400));
            await bild('${i + 1}');
          }
          await t.pumpWidget(const SizedBox());
          return t.pump(const Duration(seconds: 5));
        }
        if (was == 'geraete') {
          SharedPreferences.setMockInitialValues({});
          Future<void> warte([int mal = 6]) async {
            for (var i = 0; i < mal; i++) {
              await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
              await t.pump(const Duration(milliseconds: 200));
            }
          }

          final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
          final mira = b.gaeste[0].runde;
          int uhr() => t.binding.clock.now().millisecondsSinceEpoch;
          await zeige(const GemeinsamSeite());
          await warte();
          final auf = find.byIcon(Icons.expand_more_rounded);
          if (auf.evaluate().isNotEmpty) {
            await t.ensureVisible(auf.last);
            await t.tap(auf.last);
            await warte(3);
          }
          await t.ensureVisible(find.byKey(ValueKey('ziel-${RundenKapitel.sendungId(nr)}')));
          await t.tap(find.byKey(ValueKey('ziel-${RundenKapitel.sendungId(nr)}')));
          await warte(3);
          await bild('0lobby');
          b.ben.beginne(RundenKapitel.sendung(nr));
          await warte(3);
          await zeige(SendungsrundeSeite(key: const ValueKey('studio'), onZu: () {}, uhr: uhr));
          await warte();
          await t.tap(find.byKey(const ValueKey('runde-fern')));
          await warte(3);
          await bild('1studio');
          // Dasselbe von Miras Platz aus; das Studio führt jetzt eine Regie ohne Seite.
          await t.pumpWidget(const SizedBox());
          final plan = Sitzplan.fuer(folge, [(id: b.ben.ich, name: 'Ben'), for (final m in b.ben.anwesend) (id: m.id, name: m.name)], ab: nr - 1);
          Ermittlungsrunde.laufend.value = mira;
          await zeige(SendungsrundeSeite(key: const ValueKey('mira'), onZu: () {}, uhr: uhr));
          await warte();
          await bild('2warten');
          b.ben.funke({'plan': plan.alsJson(), 'fern': 0, 'los': 0});
          await warte(8);
          await bild('3teil');
          final r = Regie(folge, p.fuer(folge), Sprecher.stumm(), dinge: plan.tisch, uhr: uhr, zufall: math.Random(3));
          final leitung = Studioleitung(r, sende: b.ben.funke, fern: false);
          b.ben.beiFunk = leitung.hoere;
          b.ben.funke({'plan': plan.alsJson(), 'fern': 0, 'los': 1});
          await warte(3);
          unawaited(r.beginne());
          for (var i = 0; i < 400 && !r.bereit; i++) {
            await t.pump(const Duration(milliseconds: 100));
          }
          await warte(2);
          await bild('4bereit');
          r.aufSendung();
          final hand = Spieler(r);
          var gezeigt = 0;
          for (var i = 0; i < 9000 && gezeigt < 2 && r.akt != Akt.frage; i++) {
            await t.pump(const Duration(milliseconds: 60));
            final e = r.einsatz, meins = e != null && plan.wem(e.ding) == plan.sitze.indexWhere((s) => s.id == mira.ich);
            if (e != null && (meins ? gezeigt == 0 : gezeigt == 1)) {
              gezeigt++;
              await warte(2);
              await bild(meins ? '5meins' : '6anderer');
            }
            hand.schritt();
          }
          leitung.dispose();
          r.dispose();
          await t.pumpWidget(const SizedBox());
          Ermittlungsrunde.laufend.value = null;
          await t.runAsync(b.schliessen);
          return t.pump(const Duration(seconds: 4));
        }
        if (was == 'uebung') {
          final u = Uebung(z, Sprecher.stumm(), uhr: () => t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(nr));
          await zeige(UebungSeite(programm: p, zettel: z, uebung: u, onZu: () {}));
          await t.pump(const Duration(milliseconds: 400));
          await bild('0');
          unawaited(u.los());
          final gezeigt = <String>{};
          Future<void> einmal(String wort, bool jetzt) async {
            if (jetzt && gezeigt.add(wort)) await bild(wort);
          }

          for (var i = 0; i < 20000 && u.lage != Lage.vorbei; i++) {
            await t.pump(const Duration(milliseconds: 60));
            await einmal('1ruf', u.lage == Lage.ruf && u.punkte == 2 && u.frist < 0.6);
            await einmal('2mal', u.lage == Lage.ruf && u.zahl > 0);
            await einmal('3um', u.lage == Lage.umraeumen && u.punkte > 9);
            await einmal('4lob', u.lage == Lage.richtig && u.sagt != null);
            await einmal('5falsch', u.lage == Lage.falsch && u.sagt != null);
            if (u.lage != Lage.ruf || i % 9 > 0 || u.punkte == 2 && !gezeigt.contains('1ruf')) continue;
            if (u.punkte < 27) {
              u.tisch.tippe(u.ruf!.ding);
            } else if (u.tassen == 3) {
              u.tisch.tippe(u.tisch.dinge.firstWhere((d) => d != u.ruf!.ding));
            }
          }
          await t.pump(const Duration(milliseconds: 400));
          await bild('6ende');
          await t.pumpWidget(const SizedBox());
          return t.pump(const Duration(seconds: 2));
        }
        final f = folge;
        final plan = was == 'folge' ? null : Sitzplan.fuer(f, const [(id: '0', name: 'Blau'), (id: '1', name: 'Gelb'), (id: '2', name: 'Grün')], ab: nr - 1);
        final r = Regie(f, p.fuer(f), Sprecher.stumm(), dinge: plan?.tisch, uhr: () => t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(3));
        var n = 0;
        final hand = Spieler(r, fehler: (z) => switch (n++) { 1 => f.tisch.last, 4 => '', _ => null });
        await zeige(SendungSeite(programm: p, folge: f, regie: r, plan: plan, onWeiter: () {}, onZu: () {}));
        unawaited(r.beginne());
        final gezeigt = <String>{};
        Future<void> einmal(String wort, bool jetzt) async {
          if (!jetzt || !gezeigt.add(wort)) return;
          await t.pump(const Duration(milliseconds: 20));
          await bild(wort);
        }

        for (var i = 0; i < 20000 && r.akt != Akt.fertig; i++) {
          await t.pump(const Duration(milliseconds: 60));
          await einmal('1vor', r.akt == Akt.vor && r.stelle == 2);
          if (r.bereit && r.akt == Akt.vor) r.aufSendung();
          await einmal('2einsatz', r.einsatz != null && r.zahl > 0 && r.wertungen.length > 2);
          await einmal('8vormachen', r.vorgemacht == 2);
          await einmal('9takt', r.einsatz?.takt.isNotEmpty == true && r.zahl == 2);
          await einmal('3stegreif', r.stegreif != null);
          await einmal('4rede', r.akt == Akt.sendung && r.spricht != null && r.wertungen.length > 5);
          await einmal('5frage', r.akt == Akt.frage && r.spricht == null && r.stelle >= 0);
          if (gezeigt.contains('5frage')) r.waehle(f.richtig);
          await einmal('6nach', r.akt == Akt.nach && r.stelle == 1);
          hand.schritt();
        }
        await t.pump(const Duration(milliseconds: 400));
        await bild('7ende');
        if (was == 'folge') {
          // Dieselbe Sendung, wie sie bei jemand anderem ankommt.
          final code = Bandpost.code(f, r.ensemble, r.mitschnitt, r.sprecher);
          await zeige(AufSendungSeite(key: const ValueKey('band'), band: code, von: 'Anna', zurueck: '/'));
          for (var i = 0; i < 9000 && find.byKey(const ValueKey('band-selbst')).evaluate().isEmpty; i++) {
            if (i < 8) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
            await t.pump(const Duration(milliseconds: 100));
            if (i == 420) await bild('a_band');
            if (find.textContaining('es klopft').evaluate().isNotEmpty && gezeigt.add('c')) await bild('c_klopft');
          }
          await t.pump(const Duration(milliseconds: 400));
          await bild('b_bandende');
        }
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}
