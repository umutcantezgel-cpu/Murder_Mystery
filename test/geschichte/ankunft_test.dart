import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/ankunft/ankunft.dart';
import 'package:mordakte/geschichte/ankunft/stand.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';

void main() {
  final kapitel = <String, Kapitel>{};
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final v = await Ermittlungen.verzeichnis();
    for (final k in Ankunft.kapitelMit) {
      kapitel[k] = (await v.lade(k, mitgenommen: const {})).kapitel;
    }
  });
  setUp(() => Ankunft.an = true);
  tearDown(() => Ankunft.an = false);

  Future<({int Function() fertig, Future<void> Function(double) warte, Ankunftsbild? bild})> auf(WidgetTester t, String k, Size g, {bool ruhig = false}) async {
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var n = 0;
    Ankunftsbild? bild;
    await t.pumpWidget(
      MaterialApp(
        theme: buildMordakteTheme(),
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: ruhig), child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              bild ??= Ankunft.zu(context, kapitel[k]!, detektivAussehen(MetaStore.memory()));
              return bild == null ? const SizedBox() : Ankunft(kapitel: kapitel[k]!, bild: bild!, onFertig: () => n++, onRaus: () {});
            },
          ),
        ),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    Future<void> warte(double s) async {
      for (var i = 0; i < s * 25; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
    }

    await warte(0.2);
    return (fertig: () => n, warte: warte, bild: bild);
  }

  for (final k in Ankunft.kapitelMit) {
    testWidgets('$k: Wer nur zusieht, kommt an, und jeder Satz war zu lesen', (t) async {
      final a = await auf(t, k, const Size(390, 844)), da = <String>{};
      for (var i = 0; i < 240 && a.fertig() == 0; i++) {
        await a.warte(1);
        for (final z in kapitel[k]!.vorspann) {
          if (find.text(z.text).evaluate().isNotEmpty) da.add(z.text);
        }
        expect(t.takeException(), isNull);
      }
      expect(a.fertig(), 1);
      expect(da, {for (final z in kapitel[k]!.vorspann) z.text});
    });

    testWidgets('$k: Wer nur im Takt E drückt, kommt durch und überspringt nichts', (t) async {
      final a = await auf(t, k, const Size(1280, 720)), da = <String>{};
      var druck = 0;
      for (; druck < 160 && a.fertig() == 0; druck++) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
        for (var i = 0; i < 3; i++) {
          await a.warte(0.2);
          for (final z in kapitel[k]!.vorspann) {
            if (find.text(z.text).evaluate().isNotEmpty) da.add(z.text);
          }
        }
        expect(t.takeException(), isNull);
      }
      expect(a.fertig(), 1);
      expect(da, {for (final z in kapitel[k]!.vorspann) z.text});
    });
  }

  testWidgets('Mit der Maus wischen, was zu wischen ist', (t) async {
    final a = await auf(t, 'ravensmoor_01', const Size(1280, 720)), tat = find.byKey(const ValueKey('ankunft-tat')), weiter = find.byKey(const ValueKey('ankunft-weiter'));
    // Bis zur beschlagenen Scheibe.
    for (var i = 0; i < 80 && find.text('Scheibe freiwischen').evaluate().isEmpty; i++) {
      for (final f in [tat, weiter]) {
        if (f.evaluate().isNotEmpty) {
          await t.tap(f, warnIfMissed: false);
          break;
        }
      }
      await a.warte(0.7);
    }
    expect(find.text('Scheibe freiwischen'), findsOneWidget);
    final maus = await t.startGesture(const Offset(300, 120), kind: PointerDeviceKind.mouse);
    for (var i = 0; i < 24; i++) {
      await maus.moveTo(Offset(i.isEven ? 1000 : 300, 120.0 + i * 12));
      await t.pump(const Duration(milliseconds: 40));
    }
    await maus.up();
    await a.warte(1);
    expect(weiter, findsOneWidget);
    await t.tap(find.byKey(const ValueKey('ankunft-ueberspringen')));
    await t.pump();
    expect(a.fertig(), 1);
  });

  testWidgets('Ohne Bewegung liest man den Vorspann wie sonst', (t) async {
    final a = await auf(t, 'siegel_01', const Size(1280, 720), ruhig: true);
    expect(a.bild, isNull);
  });

  test('Jeder Augenblick weiß, wie es dort klingt', () {
    for (final k in Ankunft.kapitelMit) {
      final b = Ankunft.neu(k, detektivAussehen(MetaStore.memory()));
      expect(b.zeilen, kapitel[k]!.vorspann.length, reason: k);
      expect(b.atmo, isNotEmpty, reason: k);
      expect(b.atmo.length, lessThanOrEqualTo(b.ablauf.length), reason: k);
    }
  });
}
