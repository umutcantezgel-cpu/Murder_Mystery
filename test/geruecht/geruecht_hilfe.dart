import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geruecht/kritzelei.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/geruecht/teile.dart';
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/geruecht/vorrat.dart';

Geruechtvorrat geruechtvorrat(String sprache) => Geruechtvorrat(jsonDecode(File('content/geruecht/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// Spielt „Das Gerücht“ über die Oberfläche, mit Fingerstrichen und echten Tippern.
class Geruechtspiel {
  Geruechtspiel(this.t, this.vorrat, this.w, {this.netz = false, this.zeige, this.bilder});
  final WidgetTester t;
  final Geruechtvorrat vorrat;
  final math.Random w;

  /// Sitzen andere über eine Verbindung mit am Tisch?
  final bool netz;
  final Future<void> Function(String was)? zeige;

  /// Was statt eines Fingerstrichs auf dem Blatt landet, je Satz.
  final Kritzelei Function(Satz s)? bilder;

  GeruechtrundeTischState get seite => t.state(find.byType(GeruechtrundeTisch, skipOffstage: false));
  Geruechttisch get tisch => seite.tisch;
  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> warte([int mal = 3, int ms = 90]) async {
    for (var i = 0; i < mal; i++) {
      if (netz) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(Duration(milliseconds: ms));
    }
    expect(t.takeException(), isNull);
  }

  /// Wartet, bis [da] stimmt; [lage] erzählt sonst, woran es hing.
  Future<void> bis(bool Function() da, String was, [String Function()? lage]) async {
    for (var i = 0; i < 300 && !da(); i++) {
      await warte(1, 50);
    }
    if (!da()) fail('$was ${lage?.call() ?? ''}');
  }

  Future<void> tippe(String key) async {
    await bis(() => zeigt(key), 'Knopf $key');
    await warte(4);
    final wo = find.byKey(ValueKey(key)).last;
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await warte(1);
    await t.tap(wo);
    await warte(2);
  }

  Future<void> zeichne(List<Offset> wege) async {
    final blatt = t.getRect(find.byType(Kritzelblatt).last), finger = await t.startGesture(blatt.topLeft + wege.first * blatt.width);
    for (final p in wege.skip(1)) {
      await finger.moveTo(blatt.topLeft + p * blatt.width);
      await t.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await t.pump(const Duration(milliseconds: 16));
  }

  /// Tut, was gerade auf diesem Gerät zu tun ist.
  Future<void> meinZug() async {
    if (zeigt('reihum-ich')) {
      await warte(12);
      await zeige?.call('uebergabe_${tisch.phase.name}');
      await tippe('reihum-ich');
    }
    final ich = seite.meineId, nr = tisch.schritt;
    switch (tisch.phase) {
      case Geruechtphase.zeichnen:
        await bis(() => zeigt('kritzelblatt'), 'das Blatt');
        if (bilder case final b?) {
          final z = tisch.aufgabe(ich)!, bild = b(tisch.zettel[z].satzVor(tisch.station));
          for (final s in bild.striche) {
            t.widget<Kritzelblatt>(find.byType(Kritzelblatt).last).onStrich(s);
            await t.pump(const Duration(milliseconds: 16));
          }
        } else {
          await zeichne([for (var i = 0; i < 12; i++) Offset(0.5 + 0.35 * math.sin(i * (1 + w.nextDouble() * 0.2)), 0.5 + 0.35 * math.cos(i * 1.3))]);
        }
        await warte(2);
        await zeige?.call('zeichnen');
        await tippe('geruecht-gezeichnet');
      case Geruechtphase.raten:
        await bis(() => find.byType(Walzen).evaluate().isNotEmpty, 'die Walzen');
        await warte(4);
        await zeige?.call('raten_leer');
        for (var i = 0; i < 3; i++) {
          final walzen = t.widget<Walzen>(find.byType(Walzen).last), z = tisch.aufgabe(ich)!, richtig = walzen.auswahl[i].indexOf(tisch.zettel[z].satzVor(tisch.station).teile[i]);
          expect(walzen.walze, i, reason: 'nach jeder Wahl geht die nächste Walze auf');
          await tippe('teil-$i-${w.nextInt(5) < 3 ? richtig : w.nextInt(8)}');
        }
        await warte(20, 200);
        await zeige?.call('raten');
        await tippe('geruecht-geraten');
      case Geruechtphase.lesen:
        await warte(24, 200);
        await zeige?.call('lesen_${tisch.offen}');
        await tippe('geruecht-weiter');
      case Geruechtphase.wahl:
        final b = tisch.bilderFuer(ich).first;
        await tippe('bild-${b.zettel}-${b.station}');
        await zeige?.call('wahl');
        await tippe('geruecht-drucken');
      case Geruechtphase.zeitung:
        await warte(8);
        await zeige?.call('zeitung');
        await tippe('geruecht-fertig');
      case Geruechtphase.ende:
    }
    if (!netz) expect(tisch.schritt, greaterThan(nr));
  }

  Future<void> spiele() async {
    while (tisch.laeuft) {
      await meinZug();
    }
    await warte(10);
  }
}
