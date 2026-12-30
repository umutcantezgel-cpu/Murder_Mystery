// Schlägt jede Aufgabe aller Kapitel auf und sieht nach, ob sie in jeder Bildschirmgröße sauber steht: Fehler beim
// Aufbau, abgeschnittener Text, Text über den Rand hinaus.
//   GERAET=quer,klein SPRACHE=en flutter test --no-pub tool/ermittlung/griffe_test.dart
// KAP nennt Kapitel, NUR eine Art (`tonband`), BILD=1 legt zu jedem Fund ein Bild nach build/bild/griffe/, BILD=alle zu
// jeder Aufgabe, SCHRIFT vergrößert die Schrift. TIPP=1 drückt nur auf „Tipp“ und „Fertig“ und nennt Aufgaben, die sich so
// nicht lösen lassen: Wer gar nicht weiterweiß, bliebe dort stecken. TIPP=allein bietet dabei nicht an, sie abzugeben.
// BLIND=1 tippt, zieht und drückt davor vierzigmal irgendwohin: Danach darf nichts abgestürzt und die Aufgabe mit TIPP=1
// noch zu lösen sein. SAAT=2 drückt woanders.
// TASTEN=1 tut dasselbe mit den Knöpfen des Controllers (Y, X, A) und nennt Aufgaben, in denen das Kreuz nichts bewegt.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/handgriffe/frage_auflage.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/raetsel_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/party/gespraechsbuehne.dart' show Antwortbalken;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/party_widgets/hilfe.dart' show echteSymbole;
import '../../test/schriften.dart';
import 'blick.dart';

/// Liest den Inhalt von der Platte, unabhängig von der Uhr des Tests.
class _Platte extends AssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(File(key).readAsBytesSync());
  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
  @override
  Future<T> loadStructuredData<T>(String key, Future<T> Function(String value) parser) async => parser(await loadString(key));
}

void main() {
  final umgebung = Platform.environment;
  final geraete = (umgebung['GERAET'] ?? 'handy').split(','), sprache = umgebung['SPRACHE'] ?? 'de', nur = umgebung['NUR']?.split(','), bild = umgebung['BILD'];
  final tasten = umgebung['TASTEN'] != null, tipp = tasten || umgebung['TIPP'] != null, abgeben = umgebung['TIPP'] != 'allein', blind = umgebung['BLIND'] != null;
  final zufall = Random(int.parse(umgebung['SAAT'] ?? '1'));
  final schrift = double.parse(umgebung['SCHRIFT'] ?? '1');
  final kapitel = umgebung['KAP']?.split(',') ?? ((jsonDecode(File('content/ermittlung/index.json').readAsStringSync()) as Map)['kapitel'] as List).cast<String>();
  final platte = _Platte();
  late Ermittlungen verzeichnis;
  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    await echteSymbole();
    verzeichnis = await Ermittlungen.verzeichnis(platte);
  });

  for (final id in kapitel) {
    testWidgets(id, (t) async {
      final g = (await t.runAsync(() => verzeichnis.lade(id, mitgenommen: const {}, bundle: platte)))!;
      final rahmen = GlobalKey(), funde = <String>[];
      ({String name, String rolle, LookDef look})? wer(String p) {
        final s = g.daten.szenario.suspectById[g.daten.npcKennung[p] ?? p] ?? g.daten.szenario.suspects.first;
        return (name: p == 'du' ? 'Du' : s.name.resolve(), rolle: s.role.resolve(), look: s.look);
      }

      addTearDown(t.view.reset);
      t.view.devicePixelRatio = 1;
      for (final r in g.kapitel.raetsel) {
        if (r.art == RaetselArt.schleichen) continue;
        final szene = raetselSzene(r.art.name, r.daten) ?? r.daten['szene'] as Json;
        final art = szene['handgriff'] as String?;
        if (nur != null && !nur.contains(art) && !nur.contains(r.id)) continue;
        for (final geraet in geraete) {
          t.view.physicalSize = geraeteMasse[geraet]!;
          var fertig = false;
          await t.pumpWidget(RepaintBoundary(
            key: rahmen,
            child: MaterialApp(
              key: ValueKey('${r.id}-$geraet'),
              debugShowCheckedModeBanner: false,
              theme: buildMordakteTheme(),
              locale: Locale(sprache),
              localizationsDelegates: L.localizationsDelegates,
              supportedLocales: L.supportedLocales,
              builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: kind!),
              home: Scaffold(
                body: HandgriffSzene(
                  szene: szene,
                  daten: g.daten,
                  wer: switch (szene['person']) { final String p => wer(p), _ => null },
                  leute: wer,
                  onFertig: (_) => fertig = true,
                  onAbgeben: abgeben ? () => fertig = true : null,
                  onZurueck: () {},
                ),
              ),
            ),
          ));
          for (var i = 0; i < 12; i++) {
            await t.pump(const Duration(milliseconds: 60));
          }
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 60));
          final schlecht = blicke(t, t.renderObject(find.byType(HandgriffSzene)));
          for (final s in schlecht) {
            final satz = '[$geraet $sprache] ${r.id} ($art): ${s.replaceAll('\n', ' ')}';
            funde.add(satz);
            stdout.writeln(satz);
          }
          Future<void> knipse(String name) => t.runAsync(() async {
            final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
            final png = await b.toByteData(format: ui.ImageByteFormat.png);
            File('build/bild/griffe/$name.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
            b.dispose();
          });
          if (bild == 'alle' || (bild != null && schlecht.isNotEmpty)) await knipse('${geraet}_${sprache}_${art}_${r.id}');
          if (blind) {
            final masse = geraeteMasse[geraet]!, spur = <String>[];
            Offset irgendwo() => Offset(1 + zufall.nextDouble() * (masse.width - 2), 1 + zufall.nextDouble() * (masse.height - 2));
            for (var n = 0; n < 40 && !fertig; n++) {
              switch (zufall.nextInt(10)) {
                case < 3:
                  final p = irgendwo();
                  spur.add('Tipp ${p.dx.round()},${p.dy.round()}');
                  await t.tapAt(p);
                case < 6:
                  final von = irgendwo(), nach = irgendwo();
                  spur.add('Zug ${von.dx.round()},${von.dy.round()} nach ${nach.dx.round()},${nach.dy.round()}');
                  final finger = await t.startGesture(von);
                  for (var i = 1; i <= 6; i++) {
                    await finger.moveTo(Offset.lerp(von, nach, i / 6)!);
                    await t.pump(const Duration(milliseconds: 30));
                  }
                  await finger.up();
                case < 8:
                  final knoepfe = find.byWidgetPredicate((w) => w is MKnopf && w.onPressed != null).hitTestable().evaluate().toList();
                  if (knoepfe.isEmpty) continue;
                  final k = knoepfe[zufall.nextInt(knoepfe.length)];
                  spur.add('„${(k.widget as MKnopf).text}“');
                  await t.tapAt((k.renderObject! as RenderBox).localToGlobal((k.renderObject! as RenderBox).size.center(Offset.zero)));
                default:
                  final k = const [LogicalKeyboardKey.enter, LogicalKeyboardKey.space, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.keyL, LogicalKeyboardKey.keyN][zufall.nextInt(8)];
                  spur.add(k.keyLabel);
                  await t.sendKeyEvent(k, character: '');
              }
              await t.pump(Duration(milliseconds: 40 + zufall.nextInt(3) * 160));
              for (Object? f = t.takeException(); f != null; f = t.takeException()) {
                final satz = '[$geraet $sprache] ${r.id} ($art) blind: ${'$f'.split('\n').first}';
                if (funde.contains(satz)) continue;
                funde.add(satz);
                stdout.writeln('$satz\n  zuletzt: ${spur.skip(max(0, spur.length - 8)).join(' | ')}');
                if (bild != null) await knipse('blind_${art}_${r.id}');
              }
            }
          }
          if (tasten) {
            // Ohne `Tastatur` darüber sagt der Rückgabewert, ob die Szene selbst mit dem Kreuz etwas anfängt.
            final geruehrt = <LogicalKeyboardKey>[];
            for (final p in const [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowUp]) {
              if (await t.sendKeyDownEvent(p)) geruehrt.add(p);
              await t.pump(const Duration(milliseconds: 40));
              await t.sendKeyUpEvent(p);
              await t.pump(const Duration(milliseconds: 40));
            }
            if (geruehrt.isEmpty) {
              funde.add('[$geraet $sprache] ${r.id} ($art): das Kreuz bewirkt nichts');
              stdout.writeln(funde.last);
            }
          }
          // Ein Gespräch hat keine Tipps: Wer nur ungeduldig auf A oder auf irgendetwas tippt, muss trotzdem ans Ende kommen.
          if (tipp && art == 'befragen') {
            final irgendwas = [find.byKey(const Key('befragen-halten')), find.byWidgetPredicate((w) => w is Antwortbalken), find.byWidgetPredicate((w) => w is MKnopf && w.art == MKnopfArt.haupt && w.onPressed != null)];
            for (var n = 0; n < 500 && !fertig; n++) {
              await t.pump(const Duration(milliseconds: 150));
              await t.pump(const Duration(milliseconds: 150));
              if (tasten) {
                await t.sendKeyEvent(LogicalKeyboardKey.enter);
              } else if (irgendwas[n % 3].hitTestable() case final ziel when ziel.evaluate().isNotEmpty) {
                await t.tapAt(t.getCenter(ziel.at(n % ziel.evaluate().length)));
              }
            }
            if (!fertig) {
              funde.add('[$geraet $sprache] ${r.id} ($art): mit blindem Drücken nicht zu Ende, Fokus auf ${FocusManager.instance.primaryFocus?.debugLabel}');
              stdout.writeln(funde.last);
              if (bild != null) await knipse('offen_${art}_${r.id}');
            }
          } else if (tipp) {
            var mal = 0, eben = false;
            for (var n = 0; n < 700 && !fertig; n++) {
              await t.pump(const Duration(milliseconds: 100));
              final knopf = find.byKey(const Key('handgriff-tipp')).hitTestable();
              final weiter = find.byWidgetPredicate((w) => w is MKnopf && w.art == MKnopfArt.haupt && w.onPressed != null).hitTestable();
              if (tasten) {
                // „Fertig“ nur bei jedem dritten Mal: Manches spielt sich danach erst ab, und so lange gibt es keinen Tipp.
                if (n % 5 == 0) mal++;
                final LogicalKeyboardKey? k = switch (n % 5) { 0 => LogicalKeyboardKey.keyN, 2 when n % 15 == 12 => LogicalKeyboardKey.keyL, 4 when weiter.evaluate().isNotEmpty => LogicalKeyboardKey.enter, _ => null };
                // Das Steuergerät schickt keine Buchstaben mit, sonst drehte Y in einem Buchstabenschloss das Rädchen auf N.
                if (k != null) await t.sendKeyEvent(k, character: '');
                // Eine Frage zum Schluss: jede Antwort einmal nehmen, was falsch ist, streicht sie durch.
                if (n % 5 == 3 && find.byType(FrageAuflage).evaluate().isNotEmpty) {
                  await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
                  await t.sendKeyEvent(LogicalKeyboardKey.enter);
                }
              } else if (blind) {
                // Nach dem Durcheinander abwechselnd „Tipp“ und „Fertig“, sonst liefe manches immer wieder von vorn ab.
                if (n % 4 != 0) continue;
                final antwort = find.descendant(of: find.byType(FrageAuflage), matching: find.byWidgetPredicate((w) => w is MKnopf && w.art == MKnopfArt.zweit && w.onPressed != null)).hitTestable();
                if (antwort.evaluate().isNotEmpty) {
                  await t.tap(antwort.first, warnIfMissed: false);
                } else if ((!eben || weiter.evaluate().isEmpty) && knopf.evaluate().isNotEmpty) {
                  mal++;
                  eben = true;
                  await t.tap(knopf.last, warnIfMissed: false);
                } else if (weiter.evaluate().isNotEmpty && (n % 100 == 96 || find.text('Noch einmal').evaluate().isEmpty)) {
                  // „Noch einmal“ am Klavier fängt von vorn an vorzuspielen, wer das dauernd drückt, kommt nie dran.
                  eben = false;
                  await t.tap(weiter.last, warnIfMissed: false);
                }
              } else if (n % 5 == 4 && weiter.evaluate().isNotEmpty && (eben || knopf.evaluate().isEmpty || n % 25 == 24)) {
                // Nicht zweimal hintereinander „Fertig“: Was sich danach erst abspielt, ließe sonst nie Zeit für den nächsten Tipp.
                eben = false;
                await t.tap(weiter.last, warnIfMissed: false);
              } else if (n % 5 == 0 && knopf.evaluate().isNotEmpty) {
                mal++;
                eben = true;
                await t.tap(knopf.last, warnIfMissed: false);
              }
            }
            if (!fertig) {
              funde.add('[$geraet $sprache] ${r.id} ($art): mit $mal Tipps nicht gelöst, Fokus auf ${FocusManager.instance.primaryFocus?.debugLabel}');
              stdout.writeln(funde.last);
              if (bild != null) await knipse('offen_${art}_${r.id}');
            }
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 6));
          for (Object? f = t.takeException(); f != null; f = t.takeException()) {
            funde.add('${r.id} ($art) beim Schließen: $f');
            stdout.writeln(funde.last);
          }
        }
      }
      expect(funde, isEmpty);
    }, timeout: Timeout.none);
  }
}
