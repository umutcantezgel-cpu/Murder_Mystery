import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/bande.dart';
import 'package:mordakte/elstern/jagd.dart';
import 'package:mordakte/elstern/netz.dart';
import 'package:mordakte/elstern/vorrat.dart';

/// Spielt eine Jagd, wie es jemand täte, der gut aufpasst: glaubt niemandem mit Feder, fragt an jedem Ort nach beidem,
/// nimmt den schnellsten Zug und klopft dreimal, bevor er zugreift.
({Ausgang ausgang, int sterne, int zeit, int staedte}) spiele(Jagd j) {
  for (var runde = 0; runde < 40 && !j.vorbei; runde++) {
    if (!j.istDa) {
      final orte = j.netz.orte[j.stadt]!;
      j.warteBis(j.netz.offenAb(j.stadt, j.zeit));
      for (var ort = 0; ort < 3 && !j.vorbei && !j.istDa; ort++) {
        if (!orte[ort].offen(j.zeit) || j.feder(ort) || j.getan.length > 40) continue;
        j.betritt(ort, orte[ort]);
        if (!j.vorbei) j.frage(ort, wohin: true);
        if (!j.vorbei) j.frage(ort, wohin: false);
        if (ort == 1) break;
      }
    }
    if (j.vorbei) break;
    if (j.istDa) {
      final passt = [for (final (i, p) in j.zug.indexed) if ([Zeichen.gepaeck, Zeichen.marotte, Zeichen.proviant].every((z) => p.zeigt[z.index] == j.fall.person[z.index])) i];
      expect(passt, hasLength(1), reason: 'Genau eine Person darf passen: ${j.fall.saat} ${j.fall.stufe}');
      for (var i = 0; i < 3 && i < j.zug.length && !j.vorbei; i++) {
        j.klopfe(i);
      }
      if (j.vorbei || j.zugWeg) {
        if (!j.vorbei) j.verpasst();
        continue;
      }
      expect(j.greifZu(passt.single), isTrue);
      break;
    }
    j.steigEin(j.netz.schnellste(j.stadt, j.fall.weg[j.stelle + 1].stadt, j.zeit));
  }
  return (ausgang: j.ausgang, sterne: j.sterne, zeit: j.zeit, staedte: j.route.length);
}

void main() {
  final v = Elsternvorrat(jsonDecode(File('content/elstern/vorrat.json').readAsStringSync()) as Map<String, Object?>, 'de');

  test('Das Netz hängt zusammen, und das Kursbuch ist für alle gleich', () {
    final n = v.netz, gesehen = {'wien'}, offen = ['wien'];
    while (offen.isNotEmpty) {
      for (final s in n.nachbarn(offen.removeLast())) {
        if (gesehen.add(s)) offen.add(s);
      }
    }
    expect(gesehen, n.lage.keys.toSet());
    for (final (a, b, _) in n.strecken) {
      expect(n.plan(a, b), isNotEmpty);
      expect(n.dauer(a, b), n.dauer(b, a));
      expect(n.dauer(a, b), inInclusiveRange(60, 26 * 60), reason: '$a nach $b');
    }
    final f = n.abfahrten('paris', Fall.anfang);
    expect(f, isNotEmpty);
    expect(f.first.ab, greaterThanOrEqualTo(Fall.anfang));
    expect(n.richtung('paris', 'berlin'), Richtung.nordost);
    expect(n.richtung('wien', 'triest'), anyOf(Richtung.sued, Richtung.suedwest));
  });

  test('Jede Jagd auf jeder Stufe ist zu gewinnen', () {
    final zeiten = <int>[];
    final sterne = <int, List<int>>{}, tage = <int, List<double>>{}, staedte = <int, List<int>>{};
    for (var stufe = 1; stufe <= Stufe.alle.length; stufe++) {
      for (var saat = 0; saat < 40; saat++) {
        final uhr = Stopwatch()..start();
        final fall = Fall.lose(v.netz, v.zeichen, saat: saat, stufe: stufe);
        expect(fall.weg.map((h) => h.stadt).toSet(), hasLength(fall.weg.length));
        for (var i = 1; i < fall.weg.length; i++) {
          expect(v.netz.verbunden(fall.weg[i - 1].stadt, fall.weg[i].stadt), isTrue);
          expect(fall.weg[i].an, greaterThan(fall.weg[i - 1].ab));
        }
        zeiten.add(uhr.elapsedMilliseconds);
        final e = spiele(Jagd(fall));
        // Wer zügig arbeitet, schafft es immer. Wer an jedem Ort wartet, bis er öffnet, meistens auch.
        expect(fall.par, lessThan(fall.frist), reason: 'Saat $saat auf Stufe $stufe');
        (sterne[stufe] ??= []).add(e.sterne);
        (tage[stufe] ??= []).add((e.zeit - Fall.anfang) / Uhr.tag);
        (staedte[stufe] ??= []).add(e.staedte);
      }
    }
    for (final MapEntry(key: s, value: l) in sterne.entries) {
      printOnFailure('Stufe $s: entwischt, ein, zwei, drei Sterne ${[for (final n in [0, 1, 2, 3]) l.where((x) => x == n).length]}, Tage im Schnitt ${(tage[s]!.reduce((a, b) => a + b) / l.length).toStringAsFixed(1)}, Städte ${(staedte[s]!.reduce((a, b) => a + b) / l.length).toStringAsFixed(1)}');
    }
    printOnFailure('Stufe egal: längste Auslosung ${zeiten.reduce((a, b) => a > b ? a : b)} ms, im Schnitt ${zeiten.reduce((a, b) => a + b) ~/ zeiten.length} ms');
    for (final l in sterne.values) {
      expect(l.where((x) => x > 0).length, greaterThan(l.length * 0.9));
    }
  });

  test('Speichern und Weiterspielen', () {
    final j = Jagd(Fall.lose(v.netz, v.zeichen, saat: 7, stufe: 4))
      ..warteBis(Fall.anfang + 120)
      ..betritt(0, Ortsart.cafe)
      ..frage(0, wohin: true)
      ..frage(0, wohin: false)
      ..frageTraeger()
      ..nimm(Sache.pfeife);
    j.steigEin(j.netz.abfahrten(j.stadt, j.zeit).first);
    final k = Jagd.aus(jsonDecode(jsonEncode(j.toJson())) as Map, v.netz, v.zeichen);
    expect(jsonEncode(k.toJson()), jsonEncode(j.toJson()));
    expect(k.fall.weg, j.fall.weg);
  });

  test('Zwei Elstern sehen sich nie zum Verwechseln ähnlich', () {
    for (final (i, a) in v.zeichen.indexed) {
      for (final b in v.zeichen.skip(i + 1)) {
        expect([for (var k = 0; k < 6; k++) if (a[k] != b[k]) k].length, greaterThanOrEqualTo(4));
      }
    }
  });
}
