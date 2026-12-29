import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/maulwurf/seite.dart';
import 'package:mordakte/maulwurf/tisch.dart';
import 'package:mordakte/maulwurf/vorrat.dart';

Maulwurfvorrat maulwurfvorrat(String sprache) => Maulwurfvorrat(jsonDecode(File('content/maulwurf/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// So viele verschiedene Plätze aus [aus].
List<int> _lose(Iterable<int> aus, int zahl, math.Random w) => ([...aus]..shuffle(w)).take(zahl).toList()..sort();

/// Ein erlaubter Zug für [wer]. `null`, wenn gerade andere dran sind. [lust] sagt, wie gern die Maulwürfe patzen.
List<Object?>? zugVon(Maulwurftisch t, String wer, math.Random w, {double lust = 0.6}) {
  final i = t.platz(wer), nr = t.schritt, alle = [for (var p = 0; p < t.leute.length; p++) p];
  // Bei der Jagd beraten sich die Maulwürfe um das eine Gerät herum. Wer es hält, ist gleich.
  if (i == null || !t.fehlen.contains(i) && !(t.einGeraet && t.phase == Maulwurfphase.jagd)) return null;
  return switch (t.phase) {
    Maulwurfphase.wahl => ['team', nr, ..._lose(alle.where(t.da), t.gebraucht, w)],
    Maulwurfphase.abstimmung => t.einGeraet ? ['haende', nr, ..._lose(alle, w.nextInt(t.leute.length + 1), w)] : ['hand', nr, w.nextInt(2)],
    Maulwurfphase.einsatz => ['tat', nr, t.rollen[i].graebt && w.nextDouble() < lust ? 1 : 0],
    Maulwurfphase.leser => ['leser', nr, ..._lose(alle.where(t.darfLesen), 1, w)],
    Maulwurfphase.lesen when t.jetzt.gezeigt.isEmpty => ['zeig', nr, ..._lose(alle.where((x) => x != i), Maulwurftisch.fundIn(t.nacht) == Fund.foto ? 2 : 1, w)],
    Maulwurfphase.anklage => ['verdacht', nr, ..._lose(alle, t.graeber.length, w)],
    Maulwurfphase.jagd => ['jagd', nr, ..._lose(alle.where((x) => !t.rollen[x].graebt), 1, w)],
    _ => ['fertig', nr],
  };
}

/// Spielt „Maulwurf im Haus“ über die Oberfläche, mit echten Tippern.
class Maulwurfspiel {
  Maulwurfspiel(this.t, this.w, {this.netz = false, this.zeige, this.lust = 0.6});
  final WidgetTester t;
  final math.Random w;
  final bool netz;
  final double lust;

  /// Wird vor jedem Griff gerufen, mit dem Namen der Stelle.
  final Future<void> Function(String was)? zeige;

  MaulwurfTischState get seite => t.state(find.byType(MaulwurfTisch, skipOffstage: false));
  Maulwurftisch get tisch => seite.tisch;
  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> warte([int mal = 3, int ms = 90]) async {
    for (var i = 0; i < mal; i++) {
      if (netz) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(Duration(milliseconds: ms));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> bis(bool Function() da, String was, [String Function()? lage]) async {
    for (var i = 0; i < 300 && !da(); i++) {
      await warte(1, 50);
    }
    if (!da()) fail('$was ${lage?.call() ?? ''}');
  }

  Future<void> tippe(String key, {bool ruhig = true}) async {
    await bis(() => zeigt(key), 'Knopf $key');
    if (ruhig) await warte(4);
    final wo = find.byKey(ValueKey(key)).last;
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await warte(1);
    await t.tap(wo);
    await warte(2);
  }

  /// Karte festhalten, bis sie offen liegt, und wieder zudecken.
  Future<void> halteKarte([String? was]) async {
    final finger = await t.startGesture(t.getCenter(find.byType(Geheimkarte)));
    await warte(8);
    if (was != null) await zeige?.call(was);
    await finger.up();
    await warte(5);
  }

  Future<void> _koepfe(List<Object?> wen, [String kennung = 'maul-kopf']) async {
    for (final i in wen) {
      await tippe('$kennung-$i', ruhig: false);
    }
  }

  /// Tut, was gerade auf diesem Gerät zu tun ist.
  Future<void> meinZug() async {
    if (zeigt('reihum-ich')) {
      await warte(6);
      await zeige?.call('uebergabe_${tisch.phase.name}');
      await tippe('reihum-ich');
    }
    final phase = tisch.phase, n = tisch.nacht, zug = zugVon(tisch, seite.meineId, w, lust: lust);
    if (zug == null) return;
    final rest = zug.skip(2).toList();
    switch (phase) {
      case Maulwurfphase.rollen:
        await halteKarte('rolle_${tisch.rollen[tisch.platz(seite.meineId)!].name}');
        await tippe('maul-bescheid');
      case Maulwurfphase.wahl:
        await _koepfe(rest);
        await zeige?.call('wahl_${n + 1}_${tisch.versuch}');
        await tippe('maul-vorschlagen');
      case Maulwurfphase.abstimmung:
        if (tisch.einGeraet) await _koepfe(rest, 'maul-daumen');
        await zeige?.call('abstimmung');
        await tippe(tisch.einGeraet ? 'maul-haende' : (rest.single == 1 ? 'maul-dafuer' : 'maul-dagegen'));
      case Maulwurfphase.einsatz:
        final ich = tisch.platz(seite.meineId)!;
        if (!tisch.rollen[ich].graebt) {
          // Ehrliche Leute können gar nicht patzen.
          await tippe('maul-tat-1');
          await zeige?.call('geht_nicht');
          final vorher = tisch.gemeldet.length;
          await tippe('maul-abgeben');
          expect(tisch.gemeldet.length, vorher);
        }
        await tippe('maul-tat-${rest.single}');
        await zeige?.call('einsatz${tisch.stolpert(ich) ? '_stolpert' : ''}');
        await tippe('maul-abgeben');
      case Maulwurfphase.ergebnis:
        await zeige?.call('umschlaege');
        await warte(50, 120);
        await zeige?.call(tisch.jetzt.geglueckt! ? 'geglueckt' : 'schief');
        await tippe('maul-weiter');
      case Maulwurfphase.leser:
        await _koepfe(rest);
        await zeige?.call('leser');
        await tippe('maul-gib-fund');
      case Maulwurfphase.lesen when tisch.jetzt.gezeigt.isEmpty:
        await _koepfe(rest);
        await zeige?.call('zeig_${Maulwurftisch.fundIn(n)!.name}');
        await tippe('maul-ansehen');
      case Maulwurfphase.lesen:
        await halteKarte('fund_${Maulwurftisch.fundIn(n)!.name}');
        await tippe('maul-gelesen');
      case Maulwurfphase.anklage:
        await _koepfe(rest, 'maul-verdaechtig');
        await zeige?.call('anklage');
        await tippe('maul-verdacht');
      case Maulwurfphase.jagd:
        await _koepfe(rest, 'maul-quelle');
        await zeige?.call('jagd');
        await tippe('maul-jagd');
      case Maulwurfphase.urteil:
        await zeige?.call('urteil');
        await tippe('maul-weiter');
      case Maulwurfphase.ende:
    }
    await warte(2);
  }

  /// Spielt an einem gemeinsamen Gerät bis zum Bericht.
  Future<void> spiele() async {
    for (var i = 0; i < 400 && tisch.laeuft; i++) {
      final vorher = (tisch.schritt, tisch.gemeldet.length);
      await meinZug();
      if (tisch.laeuft && (tisch.schritt, tisch.gemeldet.length) == vorher) fail('hängt in ${tisch.phase} bei ${seite.meineId}');
    }
    await warte(60, 120);
  }
}
