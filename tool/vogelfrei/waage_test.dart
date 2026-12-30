// Rechnet aus, wer bei „Vogelfrei“ wie oft gewinnt, wenn das Programm beide Seiten spielt.
// Aufruf: N=60 flutter test --no-pub tool/vogelfrei/waage_test.dart   (STUFEN=1-2,2-2 heißt Elster 1 gegen Polizei 2)
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/vogelfrei/flucht.dart';

import '../../test/vogelfrei/vogel_hilfe.dart' show fluchtvorrat, spieleAus;

void main() {
  test('Waage', () {
    final u = Platform.environment, n = int.parse(u['N'] ?? '60');
    if (u['ABENDE'] == '1') {
      // Jeder Winterabend gegen jemanden, der ordentlich spielt.
      for (final a in fluchtvorrat().abende) {
        var siege = 0, diebstahl = 0;
        for (var s = 0; s < n; s++) {
          final t = spieleAus(s * 7 + 1, a.plan, elster: a.elster ? 2 : a.schlau, polizei: a.elster ? a.schlau : 2);
          if (t.elsterSiegt == a.elster) siege++;
          diebstahl += t.weg.where((x) => x.beute != null).length;
        }
        // ignore: avoid_print
        print('Abend ${a.nr + 1} (${a.elster ? 'Elster' : 'Polizei'}): ${(siege * 100 / n).round()}% gewonnen, Diebstähle ${(diebstahl / n).toStringAsFixed(1)}');
      }
      return;
    }
    final stufen = [for (final s in (u['STUFEN'] ?? '0-1,1-1,2-2,3-3,3-1,1-3').split(',')) (int.parse(s[0]), int.parse(s[2]))];
    for (final fig in const [[0, 1, 2], [3, 4, 5], [0, 2, 3, 4], [1, 2, 3, 4, 5]].take(int.parse(u['F'] ?? '4'))) {
      for (final (e, p) in stufen) {
        final aus = <Ausgang, int>{}, nach = List.filled(16, 0);
        var beute = 0, naechte = 0, knapp = 0;
        for (var s = 0; s < n; s++) {
          final t = spieleAus(s * 7 + 1, Fluchtplan.fuer(fig), elster: e, polizei: p);
          aus[t.ausgang!] = (aus[t.ausgang!] ?? 0) + 1;
          for (final x in t.weg) {
            if (x.beute != null) nach[x.nacht]++;
            if (x.beute != null) beute++;
          }
          naechte += t.nacht;
          knapp += t.knapp;
        }
        // ignore: avoid_print
        print('${fig.length} Figuren, Elster $e gegen Polizei $p: ${[for (final a in Ausgang.values) '${a.name} ${((aus[a] ?? 0) * 100 / n).round()}%'].join(', ')}, Diebstähle ${(beute / n).toStringAsFixed(1)}, Nächte ${(naechte / n).toStringAsFixed(1)}, knapp ${(knapp / n).toStringAsFixed(1)} | je Nacht ${[for (final x in nach.skip(1)) (x * 100 / n).round()].join(' ')}');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 8)));
}
