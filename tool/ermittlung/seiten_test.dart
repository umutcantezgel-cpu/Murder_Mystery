// Schlägt jede Seite des Spiels auf und geht nur mit dem Steuerkreuz umher. Nennt Knöpfe, zu denen es nicht hinführt, und
// Flächen, die sich nur antippen lassen.
//   flutter test --no-pub tool/ermittlung/seiten_test.dart
// NUR=/buero,/zeitung nennt einzelne Seiten, GROESSE=1280x720 das Bild (sonst wie am Steam Deck, 1280x800).
// ignore_for_file: invalid_use_of_visible_for_testing_member, use_build_context_synchronously
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/eingabe.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/schriften.dart';
import 'tasten.dart';

const _wege = [
  Routes.start, Routes.kasse, '/titel', Routes.zeitung, '${Routes.zeitung}?raetsel=kreuzwort', '${Routes.zeitung}?raetsel=bild', '${Routes.zeitung}?raetsel=krimi', //
  Routes.kabinett, '${Routes.kabinett}?tag=heute', '${Routes.kabinett}?turnier=1', '${Routes.kabinett}?fach=lampen', //
  Routes.puppenhaus, '${Routes.puppenhaus}?los=1', Routes.puppenrunde, Routes.ohrenzeuge, '${Routes.ohrenzeuge}?los=1', Routes.peilwagen, '${Routes.peilwagen}?los=1', Routes.fuchsjagd, '${Routes.fuchsjagd}?los=1', //
  Routes.buero, Routes.tagesfall, Routes.einsaetze, Routes.beschattungen, //
  Routes.aufSendung, '${Routes.aufSendung}?los=1', Routes.altstadt, '${Routes.geschichteGericht}?akte=ravensmoor', Routes.profilErfolge, //
  Routes.geschichte, Routes.geschichteAbzeichen, Routes.geschichteKartei, Routes.geschichteAsservate, Routes.geschichteWege, //
  Routes.unruh, '${Routes.unruh}?tag=heute', Routes.unruhBuch, '${Routes.unruhBuch}?auflage=87', //
  Routes.alibi, Routes.augenzeuge, Routes.bunterabendReihum, '${Routes.gemeinsam}?ziel=bunterabend', Routes.geruecht, Routes.geruechtTreffen, Routes.gesucht, Routes.maulwurf, Routes.maulwurfTreffen, Routes.passagiere, Routes.hotel, Routes.hotelRunde, //
  Routes.gemeinsam, Routes.abendNeu, Routes.beitreten, Routes.sammlung, Routes.sammlungDeck, Routes.profile, //
  '/akte/ravensmoor', '/akte/schlosskeller/druck', '/akte/ravensmoor/steckbriefe', '/akte/ravensmoor/ideen', '/akte/ravensmoor/einladung', //
];

String _name(Element e) {
  final worte = <String>[];
  void lies(Element x) {
    if (x.widget case final Text w) worte.add(w.data ?? w.textSpan?.toPlainText() ?? '');
    if (x.widget case final Icon w when worte.isEmpty) worte.add('Zeichen ${w.icon?.codePoint.toRadixString(16)}');
    x.visitChildren(lies);
  }

  lies(e);
  final text = worte.join(' ').replaceAll('\n', ' ');
  return text.length > 70 ? '${text.substring(0, 70)} …' : text;
}

void main() {
  final umgebung = Platform.environment, nur = umgebung['NUR']?.split(',');
  final [breite, hoehe] = (umgebung['GROESSE'] ?? '1280x800').split('x').map(double.parse).toList();
  setUpAll(ladeSchriften);

  for (final weg in _wege) {
    if (nur != null && !nur.contains(weg)) continue;
    testWidgets(weg, (t) async {
      rootBundle.clear();
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = Size(breite, hoehe);
      t.view.devicePixelRatio = 1;
      Eingabe.pad.value = true;
      addTearDown(() {
        t.view.reset();
        Eingabe.pad.value = false;
        FokusRahmen.verbergen();
      });
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final app = AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});
      await t.runAsync(() => t.pumpWidget(MordakteApp(app: app, initialLocation: weg)));
      for (var i = 0; i < 24; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 6)));
        await t.pump(const Duration(milliseconds: 60));
      }

      const pfeile = [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowLeft];
      final besucht = <FocusNode>{};
      void merke() {
        if (primaryFocus case final k?) besucht.add(k);
      }

      FocusManager.instance.addListener(merke);
      addTearDown(() => FocusManager.instance.removeListener(merke));
      final offen = <FocusNode, String>{}, versucht = <(FocusNode?, int, LogicalKeyboardKey), int>{}, tippen = <String>{};
      for (var n = 0; n < 240; n++) {
        // Sind alle bekannten Knöpfe erreicht, reicht noch ein kurzer Blick.
        if (n > 120 && offen.keys.every((x) => besucht.contains(x) || !(x.context?.mounted ?? false))) break;
        final k = primaryFocus;
        if (k != null && MFokus.inSzene(k)) await taste(t, LogicalKeyboardKey.keyL);
        final da = primaryFocus;
        if (da != null) besucht.add(da);
        final bereich = da is FocusScopeNode ? da : da?.enclosingScope;
        for (final x in bereich?.traversalDescendants ?? const <FocusNode>[]) {
          final ort = x.context;
          if (x is FocusScopeNode || MFokus.inSzene(x) || MFokus.gesperrt(x) || ort is! Element || !ort.mounted) continue;
          if (Actions.maybeFind<ActivateIntent>(ort) == null && ort.findAncestorWidgetOfExactType<EditableText>() == null) continue;
          offen[x] = '${_name(ort)} (${x.rect.left.round()}, ${x.rect.top.round()}, ${x.rect.width.round()} mal ${x.rect.height.round()})';
        }
        if (n % 40 == 0) tippen.addAll(nurZumTippen(t, find.byType(MordakteApp)));
        final ort = da?.context == null ? 0 : (Scrollable.maybeOf(da!.context!)?.position.pixels.round() ?? 0);
        int oft(LogicalKeyboardKey p) => versucht[(da, ort, p)] ?? 0;
        final p = pfeile.reduce((a, b) => oft(b) < oft(a) ? b : a);
        versucht[(da, ort, p)] = oft(p) + 1;
        await taste(t, p);
      }
      // Wer planlos geht, lässt manches aus: Zu dem, was fehlt, geht es noch einmal gezielt.
      final fehlt = <String>{};
      for (final MapEntry(:key, :value) in offen.entries.toList()) {
        final ort = key.context;
        if (besucht.contains(key) || ort == null || !ort.mounted) continue;
        final ziel = find.byElementPredicate((e) => e == ort);
        // Reihen, die weiterrollen, räumen Plakate weit außerhalb des Bildes ab. Die fehlen dann nicht, sie sind gerade nicht da.
        if (!await geheZu(t, ziel) && ziel.evaluate().isNotEmpty) fehlt.add(value);
      }
      if (besucht.length == 1 && besucht.single is! FocusScopeNode) {
        // Ein Spiel, in dem die Pfeile etwas anderes tun. Dafür gibt es eigene Prüfungen, etwa test/zeitung/controller_test.dart.
        stdout.writeln('$weg: hört selbst auf die Tasten (${besucht.single.debugLabel})');
        fehlt.clear();
      }
      stdout.writeln('$weg: ${besucht.length} erreicht${fehlt.isEmpty ? '' : ', NICHT: ${fehlt.map((x) => '„$x“').join(', ')}'}${tippen.isEmpty ? '' : ', ${tippen.join(', ')}'}');
      for (Object? f = t.takeException(); f != null; f = t.takeException()) {
        stdout.writeln('$weg: $f');
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
    });
  }
}
