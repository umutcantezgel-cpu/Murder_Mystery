// Was ein Bild der Spielwelt im Browser kostet: zählt die Zeichenbefehle eines lebenden Bildes nach Herkunft.
//   KAPITEL=nachtexpress_08 flutter test --no-pub tool/bild/befehle_test.dart
// KAPITEL=altstadt BEI=bank_brunnen zeigt die freie Altstadt an dieser Stelle. NACH=20 wartet zwanzig Sekunden. Mit GEHT=1 läuft die eigene Figur. Im Browser ist jeder Pfad teuer, ein Bild fast umsonst.
// EREIGNISSE=hinauf24,neun24 lässt sie erst geschehen, ORT=11.5/18.5 stellt den Detektiv auf diese Kachel.
// ignore_for_file: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/karte.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show Platz;
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/welt_szene.dart';
import 'package:mordakte/stil/schonung.dart';

import '../../test/altstadt/hilfe.dart';
import '../../test/beschattung/hilfe.dart' show stadtDaten;
import '../../test/schriften.dart';

/// Malt nichts, sondern schreibt mit, wer etwas malen wollte.
class _Zaehler implements Canvas {
  final Canvas _echt = Canvas(ui.PictureRecorder());
  final Map<String, Map<String, int>> wer = {};

  @override
  void save() => _echt.save();
  @override
  void restore() => _echt.restore();
  @override
  void scale(double sx, [double? sy]) => _echt.scale(sx, sy);
  @override
  void translate(double dx, double dy) => _echt.translate(dx, dy);
  @override
  void rotate(double radians) => _echt.rotate(radians);
  @override
  getTransform() => _echt.getTransform();
  @override
  int getSaveCount() => _echt.getSaveCount();
  @override
  void restoreToCount(int count) => _echt.restoreToCount(count);
  @override
  void saveLayer(Rect? bounds, Paint paint) {
    _merke('saveLayer', bounds);
    _echt.saveLayer(bounds, paint);
  }

  /// Wie viele Bildschirme voll jeder malt. Ohne Grafikkarte zählt vor allem das.
  final Map<String, double> flaeche = {};

  void _merke(String was, [Rect? feld]) {
    final zeilen = StackTrace.current.toString().split('\n').where((z) => z.contains('package:mordakte/')).map((z) => z.replaceFirst(RegExp(r'^#\d+\s+'), '').split(' (').first.replaceAll('.<anonymous closure>', ''));
    final kette = <String>[];
    for (final z in zeilen) {
      if (kette.isEmpty || kette.last != z) kette.add(z);
    }
    // Die Stelle im Spiel, die den Maler gerufen hat, und der Maler selbst.
    final im = kette.indexWhere((z) => z.startsWith('MordakteGame') || z.startsWith('_ImBrowser') || z.startsWith('_AufDemBild'));
    final n = im <= 0 ? kette.first : '${kette[im - 1]} <- ${kette[im]}';
    final m = wer[n] ??= {};
    m[was] = (m[was] ?? 0) + 1;
    if (feld != null) {
      final r = MatrixUtils.transformRect(Matrix4.fromFloat64List(_echt.getTransform()), feld).intersect(_echt.getDestinationClipBounds()).intersect(const Rect.fromLTWH(0, 0, 1280, 720));
      if (r.width > 0 && r.height > 0) flaeche[n] = (flaeche[n] ?? 0) + r.width * r.height / (1280 * 720);
    }
  }

  /// Ausschnitte, in denen etwas Bewegtes neu entsteht.
  final List<Rect> felder = [];

  @override
  void clipRect(Rect rect, {ui.ClipOp clipOp = ui.ClipOp.intersect, bool doAntiAlias = true}) {
    felder.add(rect);
    _merke('clipRect');
    _echt.clipRect(rect);
  }

  @override
  dynamic noSuchMethod(Invocation i) {
    final was = i.memberName.toString().replaceAll(RegExp(r'Symbol\("|"\)'), ''), a = i.positionalArguments;
    _merke(was, switch (was) {
      'drawImageRect' => a[2] as Rect,
      'drawRect' || 'drawOval' => a[0] as Rect,
      'drawPath' => (a[0] as Path).getBounds(),
      'drawCircle' => Rect.fromCircle(center: a[0] as Offset, radius: a[1] as double),
      'drawImage' => (a[1] as Offset) & Size((a[0] as ui.Image).width.toDouble(), (a[0] as ui.Image).height.toDouble()),
      _ => null,
    });
    return null;
  }
}

void main() {
  final env = Platform.environment;

  testWidgets('Befehle', (t) async {
    await t.runAsync(ladeSchriften);
    Schonung.an = true;
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    final alle = (await t.runAsync(Ermittlungen.verzeichnis))!;
    for (final id in (env['KAPITEL'] ?? 'nachtexpress_08').split(',')) {
      final WeltSzene karte;
      ErmittlungsStand? stand;
      if (id == 'altstadt') {
        final leben = neuesLeben(stadtInhalt());
        karte = StadtKarte(stadtDaten(wetter: leben.wetter, zeit: env['ZEIT'] ?? leben.zeit), leben, bei: env['BEI'], onTat: (_) {});
      } else {
        final g = (await t.runAsync(() async => alle.lade(id, mitgenommen: const {})))!;
        final s = stand = ErmittlungsStand(g.kapitel, gemeinsam: const {'m_vorspann'}, mitgebracht: g.mitgebracht);
        for (final e in (env['EREIGNISSE'] ?? '').split(',').where((e) => e.isNotEmpty)) {
          s.geschieht(g.kapitel.ereignisse.firstWhere((x) => x.id == e));
        }
        final k = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
        if (env['ORT']?.split('/') case [final x, final y]) k.versetze(Platz.kachel(double.parse(x), double.parse(y)));
        karte = k;
      }
      final game = MordakteGame(session: karte);
      await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey(id), game: game)));
      void melde() {
        final jetzt = SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
        t.binding.platformDispatcher.onReportTimings?.call([
          FrameTiming(vsyncStart: jetzt, buildStart: jetzt, buildFinish: jetzt + 1000, rasterStart: jetzt + 1000, rasterFinish: jetzt + 5000, rasterFinishWallTime: jetzt + 5000),
        ]);
      }

      for (var i = 0; i < 900 && !game.bereit.value; i++) {
        await t.pump(const Duration(milliseconds: 17));
        melde();
      }
      for (var i = 0; i < 90 + 60 * int.parse(env['NACH'] ?? '0'); i++) {
        await t.pump(const Duration(milliseconds: 17));
        melde();
      }
      if (env['GEHT'] == '1') {
        for (final (taste, bilder) in [(LogicalKeyboardKey.keyA, 45), (LogicalKeyboardKey.keyD, 28)]) {
          await t.sendKeyDownEvent(taste);
          for (var i = 0; i < bilder; i++) {
            await t.pump(const Duration(milliseconds: 17));
            melde();
          }
          if (taste != LogicalKeyboardKey.keyD) await t.sendKeyUpEvent(taste);
        }
      }
      final z = _Zaehler();
      game.render(z);
      final summe = {for (final e in z.wer.entries) e.key: e.value.values.fold(0, (a, b) => a + b)};
      final reihe = summe.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      debugPrint('$id: ${summe.values.fold(0, (a, b) => a + b)} Befehle');
      debugPrint('  Felder: ${z.felder.map((f) => '${f.width.round()}x${f.height.round()} bei ${f.left.round()},${f.top.round()}').join('  ')}');
      final voll = z.flaeche.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      debugPrint('  Bildschirme voll: ${z.flaeche.values.fold(0.0, (a, b) => a + b).toStringAsFixed(2)}');
      for (final e in voll.take(14)) {
        debugPrint('  ${e.value.toStringAsFixed(2).padLeft(5)}  ${e.key}');
      }
      for (final e in reihe.take(24)) {
        debugPrint('  ${e.value.toString().padLeft(5)}  ${e.key}  ${z.wer[e.key]}');
      }
      await t.pumpWidget(const SizedBox());
      await karte.dispose();
      stand?.dispose();
    }
    Schonung.an = false;
  }, timeout: Timeout.none);
}
