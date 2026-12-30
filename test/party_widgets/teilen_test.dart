// M8 Teilen: Karte und Text eines beendeten Abends verraten nie den Täter, nennen
// Akte, Ende und Punkte und laden mit dem Fall-Code zum selben Fall ein. Der Knopf
// am Ende teilt ein PNG und den Text über das System.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/bildschirme/aufloesung.dart';
import 'package:mordakte/party/druck_speichern.dart';
import 'package:mordakte/party/kopieren.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/teilen.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';
import 'package:share_plus/share_plus.dart';

import 'hilfe.dart';

PartySitzung _beendet(String akte, String pfad, {bool richtig = true}) {
  final s = PartySitzung(akteDaten(akte), wuerfel: const FesterWuerfel.neutral());
  s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(pfad, s.kanon.pfade).code, namen: {pfad: 'Zoe Zett'});
  spieleBis(s, PartyPhase.anklage);
  s.anklagen(richtig ? pfad : s.kernverdaechtige.firstWhere((k) => k != pfad));
  spieleBis(s, PartyPhase.ende);
  return s;
}

/// Ein Browser: kein Teilen, aber Downloads.
class _Browser extends DateiGeraet {
  String? name;
  Uint8List? bytes;

  @override
  bool get kannHerunterladen => true;

  @override
  Future<bool> anbieten(String name, Uint8List bytes, {required String typ, Rect? ursprung, required DateiWeg weg}) async {
    this.name = name;
    this.bytes = bytes;
    return weg == DateiWeg.herunterladen;
  }
}

void main() {
  setUpAll(echteSchriften);

  for (final akte in ['schlosskeller', 'ravensmoor', 'gewoelbe', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball']) {
    test('$akte: Text und Karte nennen Akte, Ende und Punkte, nie den Täter', () {
      final pfade = akteDaten(akte).kanon.pfade;
      for (final pfad in pfade) {
        for (final richtig in [true, false]) {
          final s = _beendet(akte, pfad, richtig: richtig);
          final text = teilText(s);
          final karte = teilKarteFuer(s);
          expect(text, contains(s.kanon.fall['titel'] as String));
          expect(text, contains(s.ende.name));
          for (final verraeterisch in [s.figurName(pfad), 'Zoe Zett', s.figurTitel(pfad)]) {
            expect(text.contains(verraeterisch), isFalse, reason: '$akte/$pfad: $verraeterisch im Text');
            expect([karte.akte, karte.ende, karte.punkte, karte.urteil].any((t) => t.contains(verraeterisch)), isFalse);
          }
          if (s.daten.kanon.festeLoesung) {
            expect(karte.code, isNull);
          } else {
            expect(text, contains(s.fallCode.code));
            expect(karte.code, s.fallCode.code);
          }
          s.dispose();
        }
      }
    });
  }

  testWidgets('Am Ende teilt der Knopf ein PNG und den Text', (tester) async {
    final s = _beendet('ravensmoor', 'butler');
    ShareParams? geteilt;
    final vorher = teilenUeber;
    teilenUeber = (p) async {
      geteilt = p;
      return const ShareResult('ok', ShareResultStatus.success);
    };
    addTearDown(() => teilenUeber = vorher);
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      home: Scaffold(body: AufloesungBildschirm(sitzung: s)),
    ));
    await tester.pump(const Duration(milliseconds: 800));
    final knopf = find.text('Teilen');
    expect(knopf, findsOneWidget);
    await tester.ensureVisible(knopf);
    await tester.tap(knopf);
    for (var i = 0; i < 50 && geteilt == null; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(geteilt, isNotNull);
    expect(geteilt!.text, teilText(s));
    final png = await tester.runAsync(() => geteilt!.files!.single.readAsBytes());
    expect(png!.length, greaterThan(10000), reason: 'ein echtes Bild');
    expect(png.sublist(0, 4), Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]), reason: 'PNG');
    expect(tester.takeException(), isNull);
    s.dispose();
  });

  testWidgets('Kann der Browser nicht teilen, liegt der Text bereit und das Bild lässt sich speichern', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = _beendet('ravensmoor', 'butler');
    addTearDown(s.dispose);
    final vorher = teilenUeber, geraet = dateiGeraet;
    teilenUeber = (p) async => throw TypeError();
    final browser = dateiGeraet = _Browser();
    addTearDown(() {
      teilenUeber = vorher;
      dateiGeraet = geraet;
    });
    String? kopiert;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (ruf) async {
      if (ruf.method == 'Clipboard.setData') kopiert = (ruf.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => abendTeilen(c, s), child: const Text('los')))),
    ));
    await tester.tap(find.text('los'));
    final speichern = find.text('Bild speichern');
    for (var i = 0; i < 100 && speichern.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 600));
    expect(kopiert, teilText(s));
    expect(find.textContaining('ist kopiert'), findsOneWidget);
    await tester.tap(speichern);
    expect(browser.name, 'mordakte-ravensmoor.png');
    expect(browser.bytes!.length, greaterThan(10000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lässt der Browser das Kopieren nicht zu, steht der Text zum Markieren da', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (ruf) async {
      if (ruf.method == 'Clipboard.setData') throw PlatformException(code: 'copy_fail');
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      locale: const Locale('de'),
      home: Scaffold(body: Builder(builder: (c) => TextButton(onPressed: () => kopiereMitMeldung(c, 'Komm um acht', 'Kopiert'), child: const Text('los')))),
    ));
    await tester.tap(find.text('los'));
    await tester.pumpAndSettle();
    expect(find.text('Kopiert'), findsNothing);
    expect(find.widgetWithText(SelbstKopieren, 'Komm um acht'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Am Rechner sagt ein Blatt, wo Bild und Text liegen', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final s = _beendet('ravensmoor', 'butler');
    addTearDown(s.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TeilBlatt(karte: teilKarteFuer(s), pfad: r'C:\Users\Robin\Downloads\mordakte-ravensmoor (2).png')),
    ));
    expect(find.textContaining('„Downloads“'), findsOneWidget);
    expect(find.text('mordakte-ravensmoor (2).png'), findsOneWidget);
    expect(find.text('Bild öffnen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
