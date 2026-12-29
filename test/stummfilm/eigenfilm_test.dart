import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stummfilm/eigenfilm.dart';
import 'package:mordakte/stummfilm/kino_seite.dart';
import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/partie.dart';
import 'package:mordakte/stummfilm/programm.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'finger.dart';

void main() {
  String lies(String n) => File('content/stummfilm/$n.txt').readAsStringSync();
  final p = Kinoprogramm.aus(lies('saal'), lies('noten'), lies('reste'), [for (var i = 1; i <= Kinoprogramm.anzahl; i++) lies('$i'.padLeft(2, '0'))]);

  Eigenfilm zufall(int samen) {
    final z = math.Random(samen), n = 2 + z.nextInt(5), ids = p.blaetter.keys.toList();
    return Eigenfilm(
      titel: ['Ein Käfig voll Gänse', '', 'Ça va? 🎬 Привет!'][samen % 3],
      stuecke: [
        for (var i = 0; i < n; i++)
          () {
            final a = z.nextInt(p.abende.length);
            return Klebstueck(a, z.nextInt(p.abende[a].film.length), blatt: ids[z.nextInt(ids.length)], farbe: z.nextInt(8) - 1, gang: z.nextInt(4), karte: 'Tafel $i: „Wer hat den Würfelzucker?“ ' * z.nextInt(3));
          }(),
      ],
    );
  }

  test('Ein Film kommt heil durch den Link, und ein gerissener fällt auf', () {
    expect(Eigenfilm.stimmt, isTrue);
    for (var i = 0; i < 200; i++) {
      final f = zufall(i), link = f.adresse(von: 'Jörg & Söhne'), da = Eigenfilm.ausText('Schau mal: $link\nBis dann')!;
      expect(da.$2, 'Jörg & Söhne');
      final g = Eigenfilm.lies(da.$1, p)!;
      expect(g.titel, f.titel);
      expect([for (final s in g.stuecke) (s.abend, s.szene, s.blatt, s.farbe, s.gang, s.karte)], [for (final s in f.stuecke) (s.abend, s.szene, s.blatt, s.farbe, s.gang, String.fromCharCodes(s.karte.trim().runes.take(Eigenfilm.karteLang)))]);
      // Ein Stück fehlt oder ein Zeichen ist verdreht.
      expect(Eigenfilm.lies(da.$1.substring(0, da.$1.length - 3), p), isNull);
      final m = 4 + i % (da.$1.length - 6), anders = da.$1.replaceRange(m, m + 1, da.$1[m] == 'A' ? 'B' : 'A');
      expect(Eigenfilm.lies(anders, p), isNull, reason: 'Film $i Zeichen $m');
    }
    for (final t in ['', 'hallo', 'AAAAAAAAAAAA', 'https://example.org/?film=']) {
      final c = Eigenfilm.ausText(t);
      expect(c == null ? null : Eigenfilm.lies(c.$1, p), isNull, reason: t);
    }
  });

  test('Auf dem Pult liegt das gemeinte Blatt zwischen zwei anderen, und jeder Film lässt sich spielen', () {
    for (var i = 0; i < 60; i++) {
      final f = zufall(i), gemeint = f.gemeint(p);
      for (final (k, s) in f.szenen(p).indexed) {
        expect(s.pult.toSet(), hasLength(3));
        expect(s.pult, contains(gemeint[k].id));
        expect([for (final b in s.pult) s.passung(p.blaetter[b]!.passt)]..sort(), [0, 0, 3]);
        expect(s.fahrt.every((x) => x.$2 >= 0.7 && x.$2 <= 1.32), isTrue);
        if (i < 12) {
          final t = Finger(Partie(s, gemeint[k], Stufe.alle[1]))..spiele(tempo: (w) => w);
          expect(t.werk.fertig, isTrue);
          expect(t.werk.note, greaterThan(0.85), reason: 'Film $i Szene $k');
        }
      }
    }
    // Gewürfelt wird nur aus dem, was schon gelaufen ist.
    for (var i = 0; i < 100; i++) {
      final f = Eigenfilm.wuerfle(p, bis: 2, samen: i);
      expect(f.fertig, isTrue);
      expect(f.titel, isNotEmpty);
      expect(f.stuecke.every((s) => s.abend < 2 && s.karte.isNotEmpty), isTrue);
    }
  });

  group('Seite', () {
    Future<MetaStore> zeige(WidgetTester t, {String? film, String? von, int fertig = 2}) async {
      SharedPreferences.setMockInitialValues({});
      final meta = (await t.runAsync(MetaStore.load))!;
      for (var i = 1; i <= fertig; i++) {
        meta.kino.merkeAbend(i);
      }
      t.view
        ..physicalSize = const Size(1280, 2600)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            theme: buildMordakteTheme(),
            locale: const Locale('de'),
            supportedLocales: L.supportedLocales,
            localizationsDelegates: L.localizationsDelegates,
            home: KinoSeite(programm: p, film: film, von: von, zurueck: '/'),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 100));
      return meta;
    }

    testWidgets('Kleben, umstellen, wegschneiden, vorführen, und der Film steht im Regal', (t) async {
      final meta = await zeige(t);
      await t.tap(find.byKey(const ValueKey('kino-kleben')));
      await t.pump(const Duration(milliseconds: 100));
      await t.enterText(find.byKey(const ValueKey('kleben-titel')), 'Der Fall Gans');
      await t.enterText(find.byKey(const ValueKey('kleben-karte-0')), 'Es war einmal eine Gans.');
      await t.tap(find.byKey(const ValueKey('kleben-dose-1-2')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('kleben-runter-0')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('kleben-farbe-0')));
      await t.tap(find.byKey(const ValueKey('kleben-gang-0')));
      await t.pump(const Duration(milliseconds: 700));
      Eigenfilm regal() => Eigenfilm.lies(meta.kino.eigene.single, p)!;
      expect(regal().titel, 'Der Fall Gans');
      expect(regal().stuecke, hasLength(4));
      expect(regal().stuecke[1].karte, 'Es war einmal eine Gans.');
      expect((regal().stuecke.last.abend, regal().stuecke.last.szene), (1, 2));
      expect((regal().stuecke.first.farbe, regal().stuecke.first.gang), (0, 2));
      await t.tap(find.byKey(const ValueKey('kleben-weg-0')));
      await t.pump(const Duration(milliseconds: 700));
      expect(regal().stuecke, hasLength(3));
      await t.tap(find.byKey(const ValueKey('kleben-blatt-1')));
      await t.pump(const Duration(milliseconds: 400));
      await t.ensureVisible(find.byKey(const ValueKey('blatt-donau')));
      await t.tap(find.byKey(const ValueKey('blatt-donau')));
      await t.pump(const Duration(milliseconds: 700));
      expect(regal().stuecke[1].blatt, 'donau');
      await t.tap(find.byKey(const ValueKey('kleben-vor')));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Es war einmal eine Gans.'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('Ein geschickter Film wird angesagt und fragt, welches Blatt gemeint war', (t) async {
      await zeige(t, film: zufall(3).code, von: 'Jörg', fertig: 0);
      expect(find.text('Jörg zeigt'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('fremd-los')));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Welches Blatt war gemeint?'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('Ein gerissener Film fragt nach dem Link', (t) async {
      await zeige(t, film: 'kaputt123', fertig: 0);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('unterwegs gerissen'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('film-code')), zufall(4).adresse(von: 'Ida'));
      await t.tap(find.byKey(const ValueKey('film-einlegen')));
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('Ida zeigt'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  });
}
