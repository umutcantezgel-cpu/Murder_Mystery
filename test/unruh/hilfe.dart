import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/unruh/hausabend.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte/unruh/vorrat.dart';
import 'package:mordakte/unruh/werk.dart';
import 'package:mordakte/unruh/werke/glocke.dart';
import 'package:mordakte/unruh/werke/hebel.dart';
import 'package:mordakte/unruh/werke/mosaik.dart';

import '../alibi/tischgast.dart';

Unruhvorrat vorratVonPlatte(String sprache) {
  Map<String, dynamic> lies(String was) => jsonDecode(File('content/$was/vorrat.json').readAsStringSync()) as Map<String, dynamic>;
  return Unruhvorrat(lies('unruh'), Zeugenvorrat(lies('augenzeuge'), sprache), sprache);
}

/// Der nächste richtige Zug für [wer] an diesem Schrank, falls er in dessen Zimmer liegt. [rest] ist die Uhr.
List<Object?>? hausgriff(Haustisch t, String wer, int rest) {
  if (t.phase == Hausphase.vorher && !t.bereit(wer)) return ['bereit', t.schritt];
  if (t.phase != Hausphase.spielt) return null;
  final (fach, seite, was) = t.schrank!.naechster(rest)!;
  final f = t.schrank!.faecher[fach];
  // Der Hebel im Handbuch wartet auf den am Schrank und fällt dann zugleich.
  if ((seite == Seite.schrank) != (t.amSchrank == wer)) return null;
  if (seite == Seite.buch && !t.seitenVon(wer).contains(f.werk)) return null;
  if (f is Glockenfach && f.halten) {
    while (rest > 0 && !f.steht(rest)) {
      rest--;
    }
  }
  return ['tu', t.schritt, t.taten(wer), fach, seite.index, rest, was];
}

/// Dasselbe am Tisch der eigenen Mannschaft, verpackt für den ganzen Abend.
List<Object?>? abendgriff(Hausabend t, String wer, int rest) {
  final m = t.mannschaft(wer), was = m == null || t.phase != Abendstand.laeuft ? null : hausgriff(t.tische[m], wer, rest);
  return was == null ? null : ['h', t.lauf, m, ...was];
}

/// Jemand im Haus Unruh, ohne Oberfläche: Steht am Schrank oder hat ein paar Seiten des Handbuchs.
class Hausgast extends Tischgast<Hausabend> {
  Hausgast(Ermittlungsrunde runde) : super(runde, RundenKapitel.unruh, Hausabend.new);

  /// Der Tisch der eigenen Mannschaft.
  Haustisch get haus => tisch.tische[tisch.mannschaft(id)!];

  /// Macht den nächsten richtigen Handgriff, falls er in diesem Zimmer liegt. [rest] ist die Uhr.
  bool hilf(int rest) {
    final was = abendgriff(tisch, id, rest);
    if (was != null) folge.bestehe(was);
    return was != null;
  }

  void setzeAnDenSchrank() => folge.bestehe(['h', tisch.lauf, tisch.mannschaft(id), 'tausch', haus.schritt, id]);
}

/// Macht den nächsten richtigen Handgriff mit echten Tippern, wie eine Person vor dem Schrank. Gibt zurück, welches Werk
/// dran war, oder `null`, wenn jemand im anderen Zimmer dran ist.
Future<Werk?> greifZu(WidgetTester t, Haustisch tisch, {required void Function(int sekunden) stelle}) async {
  final (nr, seite, was) = tisch.schrank!.naechster(200)!;
  final f = tisch.schrank!.faecher[nr];
  if (seite == Seite.buch) return null;
  Future<void> tippe(String key) async {
    final wo = find.byKey(ValueKey(key)).hitTestable();
    expect(wo, findsOneWidget, reason: '${f.werk}: $key');
    await t.tap(wo);
    await t.pump(const Duration(milliseconds: 40));
    expect(t.takeException(), isNull, reason: '${f.werk}: $key');
  }

  await tippe('fach-$nr');
  await t.pump(const Duration(milliseconds: 300));
  switch (f.werk) {
    case Werk.schnuere:
      await tippe('schnur-${was.first}');
    case Werk.zeichen:
      await tippe('zeichen-${was.first}');
    case Werk.papagei:
      await tippe('schild-${was.first}');
    case Werk.ahnen:
      await tippe('ahne-${was.first}');
    case Werk.kommode:
      await tippe('lade-${was.first}');
    case Werk.maus:
      await tippe('maus-${was.first}');
    case Werk.spieluhr:
      await tippe('tier-${was.first}');
    case Werk.wetterhaus:
      await tippe('stunde-${was.first}');
      await tippe('uhr-stellen');
    case Werk.hebel:
      await tippe('hebel-${(f as Hebelfach).richtiger}');
    case Werk.mosaik:
      f as Mosaikfach;
      for (var i = 0; i < was.length; i++) {
        for (var n = 0; n < (was[i] - f.anfang[i]) % 4; n++) {
          await tippe('kachel-$i');
        }
      }
      await tippe('mosaik-fertig');
    case Werk.glocke:
      f as Glockenfach;
      final finger = await t.startGesture(t.getCenter(find.byKey(const ValueKey('glocke-knopf'))));
      if (f.halten) {
        await t.pump(const Duration(milliseconds: 600));
        stelle([for (var r = 200; r > 0; r--) if (f.steht(r)) r].first);
      }
      await t.pump(const Duration(milliseconds: 20));
      await finger.up();
      await t.pump(const Duration(milliseconds: 40));
    case Werk.rohrpost:
      break;
  }
  expect(t.takeException(), isNull, reason: '${f.werk}');
  return f.werk;
}
