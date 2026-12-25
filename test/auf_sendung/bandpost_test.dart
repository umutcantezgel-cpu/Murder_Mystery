import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/auf_sendung_seite.dart';
import 'package:mordakte/auf_sendung/bandpost.dart';
import 'package:mordakte/auf_sendung/kurzkrimi.dart';
import 'package:mordakte/auf_sendung/regie.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/auf_sendung/tisch.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:provider/provider.dart';

import 'spieler.dart';

/// Eine Sendung passt samt allen Patzern in einen Link und läuft beim anderen genauso ab.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Programm p;
  late Kurzbuch kurz;
  setUpAll(() async {
    p = await Programm.laden();
    kurz = await Kurzbuch.laden();
  });

  Future<Regie> sende(WidgetTester t, Folge f) async {
    final r = Regie(f, p.fuer(f), Sprecher.stumm(), uhr: () => t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(5));
    // Jeder dritte Einsatz geht daneben, damit auch der Stegreif auf dem Band ist.
    var n = 0;
    final hand = Spieler(r, fehler: (z) => ++n % 3 == 0 ? f.tisch.firstWhere((d) => d != z.ding && Dinge.art(d) == Dingart.tipp) : null);
    unawaited(r.beginne());
    for (var i = 0; i < 60 * 1000 && r.akt != Akt.fertig; i++) {
      await t.pump(const Duration(milliseconds: 60));
      if (r.bereit && r.akt == Akt.vor) r.aufSendung();
      if (r.akt == Akt.frage) r.waehle(f.richtig);
      hand.schritt();
    }
    return r;
  }

  testWidgets('Was auf dem Band ist, kommt beim anderen an, in einem Link von erträglicher Länge', (t) async {
    for (final f in [p.folgen[0], p.folgen[5], p.folgen[15], kurz.folge(Kurzbuch.lose(77))]) {
      final r = await sende(t, f), code = Bandpost.code(f, r.ensemble, r.mitschnitt, r.sprecher);
      expect(Bandpost.nummer(code), f.nr);
      final band = Bandpost.lies(code, f, p.fuer(f))!;
      List<String> reden(List<Tonstelle> b) => [for (final s in b) if (s.rede case final x?) x.text.de];
      List<String> griffe(List<Tonstelle> b) => [for (final s in b) if (s.klang case final Griffton g) '${g.ding}${g.fassung}'];
      expect(reden(band), reden(r.mitschnitt), reason: 'Folge ${f.nr}');
      expect(griffe(band), griffe(r.mitschnitt), reason: 'Folge ${f.nr}');
      // Was läuft, läuft auch dort, und am Ende ist es still.
      Set<String> laeuft(List<Tonstelle> b) => {for (final s in b) if (s.klang case final Laufton l) ...l.stand.keys};
      expect(laeuft(band), laeuft(r.mitschnitt));
      expect(bandAdresse(code, von: 'Anna Maria').length, lessThan(1900), reason: 'Folge ${f.nr}');
      expect(Bandpost.ausText('Hör dir das an!\n${bandAdresse(code, von: 'Ö & Co')}'), code);
      // Ein anderes Stück, ein abgeschnittener Link, Unsinn: Das läuft nicht, und nichts stürzt ab.
      expect(Bandpost.lies(code, p.folgen[8], p.ensemble), isNull);
      for (var i = 0; i < code.length; i += 7) {
        Bandpost.lies(code.substring(0, i), f, p.fuer(f));
      }
      r.dispose();
    }
    expect(Bandpost.nummer('%%%'), isNull);
    expect(Bandpost.nummer(''), isNull);
  });

  testWidgets('Ein geschicktes Band läuft im Studio, danach darf man selbst', (t) async {
    t.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final f = p.folgen.first, r = await sende(t, f), code = Bandpost.code(f, r.ensemble, r.mitschnitt, r.sprecher);
    r.dispose();
    final meta = MetaStore.memory();
    Widget seite(String band) => ChangeNotifierProvider<MetaStore>.value(
          value: meta,
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: AufSendungSeite(key: ValueKey(band), band: band, von: 'Anna', zurueck: '/'),
          ),
        );
    Future<void> warte() async {
      for (var i = 0; i < 5; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(seite(code));
    await warte();
    expect(find.text('Mitschnitt von Anna'), findsOneWidget);
    var gehoert = false;
    for (var i = 0; i < 9000 && find.byKey(const ValueKey('band-selbst')).evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 200));
      gehoert |= find.textContaining('Magen').evaluate().isNotEmpty;
      if (i == 200) {
        await t.tap(find.byKey(const ValueKey('send-pause')));
        await t.pump();
        expect(find.byKey(const ValueKey('send-weiter')), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('send-weiter')));
      }
    }
    expect(gehoert, isTrue);
    expect(meta.sendungen, isEmpty, reason: 'Zuhören ist nicht Senden.');
    await t.tap(find.byKey(const ValueKey('band-nochmal')));
    await t.pump(const Duration(seconds: 3));
    expect(find.byKey(const ValueKey('band-selbst')), findsNothing);

    await t.pumpWidget(seite('kaputt'));
    await warte();
    expect(find.text('Dieses Band läuft hier nicht'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
