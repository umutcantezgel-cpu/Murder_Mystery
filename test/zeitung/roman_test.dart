import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/zeitung/roman.dart';
import 'package:mordakte/zeitung/stand.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';
import 'package:provider/provider.dart';

import '../party_widgets/hilfe.dart';

Romanlauf _lauf(String briefe, [Map<String, int> worte = const {}]) => (briefe: briefe, worte: worte, schluesse: const []);

void main() {
  setUpAll(echteSchriften);
  tearDown(() => sprache.value = 'de');

  for (final spr in ['de', 'en']) {
    test('$spr: Jeder Weg durch den Roman geht auf', () async {
      final r = await Roman.laden(spr), n = r.teile - 1, folgen = <String>{''};
      for (var i = 0; i < 2; i++) {
        folgen.addAll([for (final f in folgen.toList()) for (final l in r.leser) f + l.kennung]);
      }
      // Es kommt immer nur auf den letzten Brief, die Wörter und den Schluss an. Darum reicht eine Auswahl von Wegen.
      for (final anfang in folgen.where((f) => f.length == 2)) {
        for (final wort in [0, 1, 2]) {
          final briefe = (anfang * n).substring(0, n), worte = {for (var t = 0; t <= n; t++) if (r.luecke(t) case final l?) l.name: wort};
          for (var t = 0; t <= n; t++) {
            final lauf = _lauf(briefe.substring(0, t), worte), absaetze = r.absaetze(t, lauf);
            expect(absaetze.length, greaterThanOrEqualTo(6), reason: '$briefe, Teil ${t + 1}');
            for (final a in absaetze) {
              final (davor, danach) = Roman.umLuecke(a);
              expect('$davor${danach ?? ''}', isNot(matches(RegExp(r'[\[\]{}]|\.\d'))));
              expect(davor.isEmpty || !RegExp('^[a-zäöü]').hasMatch(davor), isTrue, reason: davor);
            }
            expect(r.notiz(t, lauf), isNotEmpty);
            for (final l in r.leser) {
              if (r.hatBriefe(t)) expect(r.brief(t, l.kennung), isNotEmpty);
            }
          }
        }
      }
    });
  }

  test('Wessen Briefe am häufigsten gedruckt wurden, bekommt seinen Schluss', () async {
    final r = await Roman.laden('de');
    String? schluss(String briefe) => r.schluss(_lauf(briefe));
    expect(schluss('kkkkkkk'), isNull);
    expect(schluss('kkkkkkkk'), 'k');
    expect(schluss('krtkrrrr'), 'r');
    expect(schluss('krtkrtkr'), 'alle');
    expect(schluss('ttttkkkk'), 'k');
    expect(schluss('ktktktkt'), 't');
    // Wer zuletzt gedruckt wurde, bedankt sich, die anderen haben es gemerkt. Nach zweien ist die Freude Gewohnheit.
    expect(r.nachsatz(0, 'k', _lauf('')), isNull);
    expect(r.nachsatz(1, 'k', _lauf('k')), contains('Danke'));
    expect(r.nachsatz(1, 't', _lauf('k')), contains('beleidigt'));
    expect(r.nachsatz(3, 'k', _lauf('kkk')), isNull);
  });

  test('Was geschrieben ist, bleibt, und Schlüsse zählen einmal', () {
    Map<String, Object?> da = {};
    final s = Zeitungsstand({}, (j) => da = j)..setzeWort('anhaenger', 2)..druckeBrief('t')..merkeSchluss('r')..merkeSchluss('r');
    expect(s.sterne, 3);
    final neu = Zeitungsstand(da, (j) => da = j);
    expect((neu.roman.briefe, neu.roman.worte['anhaenger'], neu.roman.schluesse.single), ('t', 2, 'r'));
    neu
      ..beginneRomanNeu()
      ..merkeSchluss('alle');
    expect((neu.roman.briefe, neu.roman.worte.isEmpty, neu.sterne), ('', true, 5));
  });

  Future<void> warte(WidgetTester t, [int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(const Duration(milliseconds: 90));
    }
  }

  for (final (name, g, spr, schrift) in const [('Handy', Size(360, 740), 'de', 1.0), ('Handy mit großer Schrift', Size(360, 740), 'en', 1.6), ('PC', Size(1366, 768), 'de', 1.0)]) {
    testWidgets('$name: den Roman bis zum Schluss schreiben', (t) async {
      rootBundle.clear();
      sprache.value = spr;
      t.view.physicalSize = g;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final meta = MetaStore.memory(), l = lookupL(Locale(spr)), r = (await t.runAsync(() => Roman.laden(spr)))!;
      rootBundle.clear();
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            theme: buildMordakteTheme(),
            locale: Locale(spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: kind!),
            home: const ZeitungSeite(zurueck: '/'),
          ),
        ),
      );
      await warte(t);
      Future<void> tippe(String key) async {
        await t.ensureVisible(find.byKey(ValueKey(key)));
        await warte(t, 3);
        await t.tap(find.byKey(ValueKey(key)));
        await warte(t);
      }

      await tippe('zeitung-roman');
      // Ohne das fehlende Wort geht kein Brief in Druck.
      await tippe('brief-k');
      expect(meta.zeitung.roman.briefe, isEmpty);
      for (final (i, b) in 'krtkrtkr'.split('').indexed) {
        expect(find.text(r.teiltitel(i)), findsOneWidget);
        if (r.luecke(i) != null) await tippe('wort-${i % 3}');
        await tippe('brief-$b');
        expect(meta.zeitung.roman.briefe, hasLength(i + 1));
      }
      expect(find.text(r.schlussname('alle')), findsWidgets);
      expect((meta.zeitung.roman.schluesse.single, meta.zeitung.sterne), ('alle', 3));
      // Zurückblättern zeigt den gedruckten Brief, ändern lässt sich nichts mehr.
      await tippe('roman-zurueck');
      expect(find.byKey(const ValueKey('brief-k')), findsNothing);
      expect(find.byKey(const ValueKey('wort-0')), findsNothing);
      await tippe('roman-vor');
      await tippe('roman-neu');
      expect(find.text(r.teiltitel(0)), findsOneWidget);
      expect(find.text(l.zeitung_roman_wort), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
