import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/karte.dart' show Kartenfenster, KartenfensterState;
import 'package:mordakte/vogelfrei/flucht.dart';
import 'package:mordakte/vogelfrei/gegner.dart';
import 'package:mordakte/vogelfrei/spieltisch.dart';
import 'package:mordakte/vogelfrei/teile.dart';
import 'package:mordakte/vogelfrei/vorrat.dart';

import '../elstern/elstern_hilfe.dart';
import '../../tool/ermittlung/tasten.dart';

Fluchtvorrat fluchtvorrat([String sprache = 'de']) => Fluchtvorrat(jsonDecode(File('content/vogelfrei/vorrat.json').readAsStringSync()) as Map<String, Object?>, elsternvorrat(sprache));

final netz = elsternvorrat().netz;

/// Eine ganze Partie, in der das Programm beide Seiten spielt. Jeder Zug muss erlaubt sein.
Flucht spieleAus(int saat, Fluchtplan plan, {int elster = 2, int polizei = 2, void Function(Flucht t)? danach}) {
  final t = Flucht(netz, 'x')
    ..wende((von: 'a', was: const ['sitz', ['a', 'A'], ['b', 'B']]))
    ..wende((von: 'a', was: ['los', saat, plan.alsListe(), 1, 0, 'x']));
  final e = Gegner(t, schlau: elster), p = Gegner(t, schlau: polizei);
  for (var i = 0; i < 700 && t.laeuft; i++) {
    final z = t.phase == Fluchtphase.elster ? (von: 'a', was: e.zug()) : (von: 'b', was: p.zug());
    expect(t.wende(z), isTrue, reason: '$z in Nacht ${t.nacht} ${t.phase}');
    danach?.call(t);
  }
  expect(t.laeuft, isFalse);
  return t;
}

/// Spielt „Vogelfrei“ über die Oberfläche, mit echten Tippern. Was zu tun ist, sagt der Gegner aus dem Spiel.
class Vogelspiel {
  Vogelspiel(this.t, {this.zeige, this.schlau = 1, this.netz = false, this.kreuz = false});
  final WidgetTester t;
  final int schlau;
  final bool netz;

  /// Nur mit dem Steuerkreuz statt mit dem Finger.
  final bool kreuz;
  final Future<void> Function(String was)? zeige;
  Gegner? _kopf;

  /// Wie oft das Kreuz bis zu jedem Knopf gedrückt wurde.
  final List<int> wege = [];

  /// Städte, die beim Antippen nicht im Bild waren.
  final List<String> herangeholt = [];

  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
  Spieltisch get tisch => t.widget<Spieltisch>(find.byType(Spieltisch));
  bool get amBrett => find.byType(Spieltisch).evaluate().isNotEmpty;

  Future<void> warte([int mal = 3, int ms = 100]) async {
    for (var i = 0; i < mal; i++) {
      if (netz) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(Duration(milliseconds: ms));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> bis(bool Function() da, String was, {int mal = 300}) async {
    for (var i = 0; i < mal && !da(); i++) {
      await warte(1);
    }
    if (!da()) fail(was);
  }

  Future<void> tippe(String key) async {
    await bis(() => zeigt(key), 'Knopf $key ist nicht da');
    await warte(3);
    final wo = find.byKey(ValueKey(key)).last;
    if (kreuz) {
      expect(await geheZu(t, wo), isTrue, reason: '$key ist mit dem Kreuz nicht zu erreichen: $wegBeschreibung');
      wege.add(gedrueckt);
      await taste(t, LogicalKeyboardKey.enter);
      await warte(3);
      return;
    }
    // Was nicht im Bild ist, holt man sich mit dem Finger heran.
    final karte = find.byType(Kartenfenster).evaluate().isEmpty ? null : t.state<KartenfensterState>(find.byType(Kartenfenster)), stadt = key.startsWith('vogel-stadt-') ? key.substring(12) : null;
    if (karte != null && stadt != null && !t.getRect(find.byType(Kartenfenster)).deflate(20).contains(t.getCenter(wo))) {
      herangeholt.add(stadt);
      final s = tisch.vorrat.europa.staedte[stadt]!;
      karte.sichtbar(Offset(s.x, s.y));
      await warte(6);
    }
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await warte(1);
    await t.tap(wo, warnIfMissed: !key.startsWith('vogel-linie-'));
    await warte(2);
  }

  /// Wer an diesem Gerät sitzt. Allein und an einem Gerät: alle.
  bool Function(int platz) _hier = (_) => true;
  set hier(bool Function(int platz) wer) => _hier = wer;

  /// Ein Schritt auf der eigenen Seite: Zeitung zuklappen oder ziehen. `false`, wenn gerade die andere Seite dran ist.
  Future<bool> schritt() async {
    if (zeigt('reihum-ich')) {
      await zeige?.call('weiterreichen');
      await tippe('reihum-ich');
      return true;
    }
    if (zeigt('vogel-zeitung-zu')) {
      await zeige?.call('zeitung');
      await tippe('vogel-zeitung-zu');
      return true;
    }
    final f = tisch.t, nacht = f.phase == Fluchtphase.elster;
    if (!f.laeuft || nacht != tisch.elster || !nacht && !f.fehlen.any(_hier)) return false;
    if (_kopf?.t != f) _kopf = Gegner(f, schlau: schlau);
    final zug = _meiner(f, _kopf!.zug()), vorher = f.schritt, gefahren = f.gefahren.length, gekonnt = f.gekonnt.length;
    if (zug.first == 'flieg') {
      final [_, _, ziel as String, ueber as String, stiehlt as int, kniff as String, extra as String] = zug;
      await zeige?.call('nacht_${f.nacht}');
      if (kniff != 'untertauchen') await tippe('vogel-stadt-$ziel');
      final greift = zeigt('vogel-greift');
      if (greift && (stiehlt == 1) != _an('vogel-greift') && kniff != 'taube') await tippe('vogel-greift');
      if (kniff.isNotEmpty) {
        await tippe('vogel-kniff-$kniff');
        if (extra.isNotEmpty) {
          // Gibt es nur ein Ziel für die Taube, ist es schon gewählt.
          if (kniff != 'taube' || zeigt('vogel-opfer-$extra')) await tippe(kniff == 'taube' ? 'vogel-opfer-$extra' : 'vogel-stadt-$extra');
          await zeige?.call('kniff_$kniff');
          if (zeigt('vogel-feder')) await tippe('vogel-feder');
        }
      }
      await zeige?.call('nacht_${f.nacht}_ziel');
      await tippe('vogel-los');
      expect(f.schritt, isNot(vorher), reason: 'Der Zug $zug kam nicht an ($ueber).');
    } else {
      final i = zug.length > 2 ? zug[2]! as int : -1;
      if (zug.first == 'fertig') {
        await zeige?.call('tag_${f.nacht}_fertig');
        await tippe('vogel-fertig');
        return true;
      }
      if (zeigt('vogel-figur-$i')) await tippe('vogel-figur-$i');
      await zeige?.call('tag_${f.nacht}_$i');
      if (zug.first == 'fahr') {
        final ziel = zug[3]! as String;
        if (ziel != f.steht[i]) await tippe('vogel-stadt-$ziel');
        await zeige?.call('tag_${f.nacht}_${i}_ziel');
        await tippe(ziel == f.steht[i] ? 'vogel-bleib' : 'vogel-fahr');
        expect(f.gefahren.length != gefahren || f.schritt != vorher, isTrue, reason: 'Die Fahrt $zug kam nicht an.');
      } else {
        final was = switch (zug[3]) { [final String a, final String b] => '$a-$b', final x => '$x' }, linie = zug[3] is List;
        await tippe('vogel-kann');
        if (zeigt('vogel-frag')) {
          if (linie) {
            final [String a, String b] = was.split('-');
            final p = tisch.vorrat.europa.staedte[a]!, q = tisch.vorrat.europa.staedte[b]!;
            t.state<KartenfensterState>(find.byType(Kartenfenster)).hin(Offset((p.x + q.x) / 2, (p.y + q.y) / 2));
            await warte(6);
            await tippe(zeigt('vogel-linie-$was') ? 'vogel-linie-$was' : 'vogel-linie-${was.split('-').reversed.join('-')}');
          } else if (was.isNotEmpty) {
            await tippe('vogel-stadt-$was');
          }
          await zeige?.call('kann_${f.figurenVon(f.besitzer(i)).length}_$i');
          await tippe('vogel-frag');
        }
        expect(f.gekonnt.length, isNot(gekonnt), reason: 'Die Fähigkeit $zug kam nicht an.');
      }
    }
    return true;
  }

  /// Mit mehreren am Tisch führt jeder nur die eigenen Figuren.
  List<Object?> _meiner(Flucht f, List<Object?> zug) {
    if (f.phase == Fluchtphase.elster) return zug;
    final meine = tisch.eigene, offen = meine.where((x) => !f.gefahren.contains(x));
    if (zug.first != 'fertig' && meine.contains(zug[2])) return zug;
    return offen.isEmpty ? ['fertig', f.schritt] : ['fahr', f.schritt, offen.first, f.steht[offen.first], ''];
  }

  bool _an(String key) => t.widget<Tippmarke>(find.byKey(ValueKey(key))).aktiv;
}
