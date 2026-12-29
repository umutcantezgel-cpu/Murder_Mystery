// ignore_for_file: invalid_use_of_visible_for_testing_member
// Öffnet jede Seite ohne Netz: Erst kommt kein Text an, dann scheitert jeder, dann geht wieder alles. Nennt Seiten, die
// dabei abstürzen, von denen B nicht zur Startseite führt oder die danach nicht wieder da sind.
//   NETZ=1 python3 tool/ermittlung/affe.py        (vier Läufe zugleich, rund eine Minute, NUR=/altstadt,/buero für einzelne)
// WORTE=1 schreibt dazu, was auf jeder Seite zu lesen ist.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/einmal.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/eingabe.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';

const _wege = [
  Routes.start, '/titel', '/ermittlung/geschichte/01', '/ermittlung/ravensmoor/01', '/beschattung/mittwoch', '/geschichte/radio/1', Routes.klassik, Routes.cases, Routes.collection, Routes.online, //
  Routes.zeitung, '${Routes.zeitung}?raetsel=krimi', Routes.kabinett, '${Routes.kabinett}?tag=heute', '${Routes.kabinett}?turnier=1', //
  Routes.puppenhaus, Routes.puppenrunde, Routes.ohrenzeuge, Routes.peilwagen, '${Routes.peilwagen}?los=1', Routes.buero, Routes.tagesfall, Routes.einsaetze, //
  '/einsatz/ravensmoor_1', Routes.beschattungen, Routes.aufSendung, '${Routes.aufSendung}?los=1', Routes.stummfilm, '${Routes.stummfilm}?los=1', Routes.altstadt, '${Routes.geschichteGericht}?akte=ravensmoor', //
  Routes.geschichte, Routes.geschichteAbzeichen, Routes.geschichteKartei, Routes.geschichteAsservate, Routes.geschichteWege, Routes.gemeinsam, //
  Routes.bunterabendTreffen, Routes.wettrundeTreffen, Routes.bunterabend, Routes.alibi, Routes.augenzeuge, Routes.abendNeu, Routes.beitreten, //
  Routes.sammlung, Routes.sammlungDeck, Routes.profile, '/akte/ravensmoor', '/akte/schlosskeller/druck', '/akte/ravensmoor/steckbriefe', //
  '/akte/ravensmoor/ideen', '/akte/ravensmoor/einladung', Routes.geruecht, Routes.gesucht, Routes.hotel, Routes.hotelRunde, Routes.unruh, Routes.kasse, //
];

enum _Netz { da, haengt, weg }

void main() => ohneNetz();

/// Den [teil] von [von] Teilen aller Seiten.
void ohneNetz({int teil = 0, int von = 1}) {
  setUpAll(ladeSchriften);
  final nur = Platform.environment['NUR']?.split(',');

  for (final (i, weg) in _wege.indexed) {
    if (i % von != teil || (nur != null && !nur.contains(weg))) continue;
    testWidgets(weg, (t) async {
      final funde = <String>{};
      var netz = _Netz.da;
      // Fehler, um die sich niemand kümmert, sind hier Funde und kein Abbruch.
      final fertig = Completer<void>();
      runZonedGuarded(
        () async {
          SharedPreferences.setMockInitialValues({});
          sprache.value = 'de';
          t.view.physicalSize = const Size(1280, 800);
          t.view.devicePixelRatio = 1;
          Eingabe.pad.value = true;
          addTearDown(() {
            t.view.reset();
            Eingabe.pad.value = false;
            FokusRahmen.verbergen();
          });
          final wartend = <Completer<ByteData?>>[];
          t.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (m) {
            final name = Uri.decodeFull(const StringCodec().decodeMessage(m)!), inhalt = name.startsWith(RegExp('content/|krimidinner/'));
            if (inhalt && netz == _Netz.weg) return Future.value();
            if (inhalt && netz == _Netz.haengt) {
              wartend.add(Completer());
              return wartend.last.future;
            }
            final d = File('build/unit_test_assets/$name');
            return Future.value(d.existsSync() ? ByteData.sublistView(d.readAsBytesSync()) : null);
          });
          Future<void> warte(int mal) async {
            for (var i = 0; i < mal; i++) {
              await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
              await t.pump(const Duration(milliseconds: 100));
              for (Object? f = t.takeException(); f != null; f = t.takeException()) {
                final s = '$f'.split('\n').take(2).join(' ');
                if (!s.contains('MissingPlugin')) funde.add('${netz.name}: $s');
              }
            }
          }

          GoRouterDelegate wege() => t.widget<Router<Object>>(find.byWidgetPredicate((w) => w is Router<Object>)).routerDelegate as GoRouterDelegate;
          String ort() => wege().currentConfiguration.isEmpty ? '' : wege().currentConfiguration.last.matchedLocation;
          String worte() => [
            for (final e in find.byType(Text).evaluate())
              if ((e.widget as Text).data case final w? when w.trim().isNotEmpty) w,
          ].join(' | ');

          Einmal.vergissAlles();
          // Alles schon gespielt, sonst stehen viele Seiten vor einer verschlossenen Tür.
          final meta = MetaStore.memory()..name = 'Test';
          for (final k in (jsonDecode(File('content/ermittlung/index.json').readAsStringSync()) as Map)['kapitel'] as List) {
            meta.schliesseErmittlung(k as String, sterne: 3, minuten: 60);
          }
          rootBundle.clear();
          await t.runAsync(
            () => t.pumpWidget(
              MordakteApp(
                app: AppState(meta: meta, scenarios: const {}),
                initialLocation: Routes.start,
              ),
            ),
          );
          await warte(12);
          final gelesen = <_Netz, String>{};
          for (final n in [_Netz.haengt, _Netz.weg, _Netz.da]) {
            netz = n;
            rootBundle.clear();
            final kontext = wege().navigatorKey.currentContext!;
            if (kontext.mounted) unawaited(GoRouter.of(kontext).push(weg));
            await warte(n == _Netz.da ? 25 : 14);
            gelesen[n] = worte();
            if (Platform.environment['WORTE'] != null) stdout.writeln('$weg ${n.name}: ${gelesen[n]!.length > 260 ? gelesen[n]!.substring(0, 260) : gelesen[n]}');
            // Ist das Netz wieder da, holt „Nochmal versuchen“ die Seite an Ort und Stelle.
            final nochmal = find.text(lookupL(const Locale('de')).abend_nochmal);
            if (n == _Netz.weg && nochmal.evaluate().isNotEmpty) {
              netz = _Netz.da;
              rootBundle.clear();
              await t.tap(nochmal.first);
              await warte(14);
              if (nochmal.evaluate().isNotEmpty) funde.add('„Nochmal versuchen“ hilft nicht');
              stdout.writeln('$weg: nochmal versucht');
            }
            for (var i = 0; i < 6 && ort() != Routes.start; i++) {
              await t.sendKeyEvent(LogicalKeyboardKey.escape);
              await warte(6);
            }
            if (ort() != Routes.start && netz != _Netz.da) funde.add('${n.name}: B führt nicht zur Startseite, Schluss bei ${ort()}');
            if (ort() != Routes.start) {
              final k = wege().navigatorKey.currentContext!;
              if (k.mounted) GoRouter.of(k).go(Routes.start);
              await warte(8);
            }
            // Was hing, scheitert am Ende.
            for (final c in [...wartend]) {
              c.complete(null);
            }
            wartend.clear();
            await warte(3);
          }
          for (final n in [_Netz.haengt, _Netz.weg]) {
            if (gelesen[n]!.isEmpty) funde.add('${n.name}: Die Seite bleibt schwarz');
          }
          // Steht nach dem Ausfall noch die Meldung da, hat sich die Seite nicht erholt.
          final l = lookupL(const Locale('de'));
          for (final x in [l.warte_fehler, l.warte_laedt, l.geschichte_fehler, l.beschattung_fehler, l.einsatz_fehler, l.tagesfall_fehler, l.detektei_akten_fehler, l.abend_laedt]) {
            if (gelesen[_Netz.da]!.contains(x)) funde.add('Mit Netz kommt die Seite nicht wieder: $x');
          }
          stdout.writeln('$weg: geprüft');
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 10));
          for (Object? f = t.takeException(); f != null; f = t.takeException()) {}
          t.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', null);
          fertig.complete();
        },
        (e, s) {
          final stelle = '$s'.split('\n').where((z) => z.contains('package:mordakte/')).firstOrNull?.trim();
          if (!'$e'.contains('MissingPlugin')) funde.add('${netz.name}: niemand fängt „${'$e'.split('\n').first}“ $stelle');
        },
      );
      await fertig.future;
      for (final f in funde) {
        stdout.writeln('FUND $weg $f');
      }
    });
  }
}
