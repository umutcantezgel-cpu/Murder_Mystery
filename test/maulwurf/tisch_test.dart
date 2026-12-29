// Die Regeln von „Maulwurf im Haus“: tausend ausgeloste Nächte, in jeder Größe und jeder Stufe.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/maulwurf/tisch.dart';

import 'maulwurf_hilfe.dart';

Maulwurftisch _tisch(int leute, {int stufe = 0, int saat = 1, bool ein = true, String fassung = 'a'}) {
  final t = Maulwurftisch('a', 24);
  t.wende((von: 'p00', was: ['sitz', for (var i = 0; i < leute; i++) ['p${'$i'.padLeft(2, '0')}', 'Gast $i']]));
  expect(t.wende((von: 'p00', was: ['los', saat, stufe, ein ? 1 : 0, [3, 7, 1, 20, 11], fassung])), leute >= Maulwurftisch.mindestens && leute <= Maulwurftisch.hoechstens);
  return t;
}

void main() {
  test('Tausend Nächte gehen zu Ende, und auf allen Geräten steht dasselbe', () {
    var laterne = 0, maulwurf = 0;
    for (var n = 0; n < 1008; n++) {
      final w = math.Random(n), leute = 5 + n % 8, stufe = (n ~/ 8) % 3, ein = n.isEven;
      final a = _tisch(leute, stufe: stufe, saat: n * 7919, ein: ein), b = _tisch(leute, stufe: stufe, saat: n * 7919, ein: ein);
      expect(a.rollen, b.rollen);
      expect(a.graeber.length, Maulwurftisch.maulwuerfe(leute));
      expect(a.rollen.toSet(), Maulwurftisch.gibt(leute, stufe));
      var zuege = 0;
      while (a.laeuft) {
        if (zuege++ > 600) fail('Nacht $n nimmt kein Ende: ${a.phase}');
        final wer = a.fehlen[w.nextInt(a.fehlen.length)], id = a.leute[wer].id, was = zugVon(a, id, w)!;
        expect(a.wende((von: id, was: was)), isTrue, reason: '$n ${a.phase} $was');
        expect(b.wende((von: id, was: was)), isTrue);
        expect((a.schritt, a.phase, a.leiter), (b.schritt, b.phase, b.leiter));
        if (!a.laeuft) break;
        expect(a.versuch, lessThan(Maulwurftisch.vorschlaege));
        // Einen Fund sieht jede Person höchstens einmal.
        final leser = [for (final x in a.nachtbuch) ?x.leser];
        expect(leser.toSet().length, leser.length);
      }
      expect(a.laternen == 3 || a.huegel == 3, isTrue);
      // Genau eine Seite gewinnt, und alle von ihr.
      expect(a.siege.keys.map((id) => a.rollen[a.platz(id)!].graebt).toSet(), {!a.laterneSiegt!});
      expect(a.siege.length, a.laterneSiegt! ? leute - a.graeber.length : a.graeber.length);
      expect(a.urkunden.map((u) => u.wer).toSet().length, a.urkunden.length);
      a.laterneSiegt! ? laterne++ : maulwurf++;
    }
    // Wer nur würfelt, verliert gegen die Maulwürfe meistens, aber nicht immer.
    expect(laterne, greaterThan(60));
    expect(maulwurf, greaterThan(60));
  });

  test('Wer was weiß', () {
    for (var saat = 0; saat < 40; saat++) {
      final t = _tisch(9, stufe: 2, saat: saat), r = t.rollen;
      Set<Rolle> sieht(Rolle x) => {for (final i in t.kennt(r.indexOf(x))) r[i]};
      expect(sieht(Rolle.quelle), {Rolle.maulwurf, Rolle.einzelgaenger});
      expect(sieht(Rolle.einzelgaenger), isEmpty);
      expect(sieht(Rolle.maulwurf), {Rolle.schatten});
      expect(sieht(Rolle.zwilling), {Rolle.zwilling});
      expect(sieht(Rolle.tollpatsch), isEmpty);
      expect(sieht(Rolle.laterne), isEmpty);
    }
  });

  test('Ehrliche Leute können nicht patzen, der Tollpatsch schon, aber nur einmal', () {
    final t = _tisch(8, stufe: 1, saat: 5), tolpatsch = t.rollen.indexOf(Rolle.tollpatsch);
    for (final p in t.leute) {
      t.wende((von: p.id, was: ['fertig', t.schritt]));
    }
    void schicke(List<int> wer) {
      t.wende((von: t.leute[t.leiter].id, was: ['team', t.schritt, ...wer]));
      expect(t.wende((von: t.leute[t.leiter].id, was: ['haende', t.schritt])), isTrue);
      expect(t.phase, Maulwurfphase.einsatz);
      for (final i in wer) {
        expect(t.darf((von: t.leute[i].id, was: ['tat', t.schritt, 1])), t.rollen[i].graebt);
        t.wende((von: t.leute[i].id, was: ['tat', t.schritt, 0]));
      }
    }

    final sauber = [tolpatsch, for (var i = 0; i < 8; i++) if (i != tolpatsch && !t.rollen[i].graebt) i];
    schicke(sauber.take(3).toList()..sort());
    expect((t.jetzt.geglueckt, t.jetzt.patzer, t.jetzt.taten[tolpatsch]), (false, 1, true));
    for (final p in t.leute) {
      t.wende((von: p.id, was: ['fertig', t.schritt]));
    }
    schicke(sauber.take(4).toList()..sort());
    expect((t.jetzt.geglueckt, t.jetzt.patzer), (true, 0));
  });

  test('Der dritte Vorschlag gilt ohne Abstimmung, die Lampe wandert', () {
    final t = _tisch(6, saat: 3);
    for (final p in t.leute) {
      t.wende((von: p.id, was: ['fertig', t.schritt]));
    }
    final erste = t.leiter;
    for (var v = 0; v < 2; v++) {
      expect((t.ohneAbstimmung, t.leiter), (false, (erste + v) % 6));
      t.wende((von: t.leute[t.leiter].id, was: ['team', t.schritt, 0, 1]));
      // Drei zu drei reicht nicht.
      t.wende((von: t.leute[t.leiter].id, was: ['haende', t.schritt, 0, 2, 4]));
    }
    expect(t.ohneAbstimmung, isTrue);
    t.wende((von: t.leute[t.leiter].id, was: ['team', t.schritt, 2, 3]));
    expect(t.phase, Maulwurfphase.einsatz);
    expect(t.team, [2, 3]);
  });

  test('Mit eigenen Geräten: Wer geht, hält niemanden auf, wer nicht dran ist, darf drängen', () {
    final t = _tisch(7, ein: false, saat: 12), w = math.Random(2);
    for (final p in t.leute.skip(1)) {
      t.wende((von: p.id, was: ['fertig', t.schritt]));
    }
    expect(t.darf((von: t.leute[0].id, was: ['ohne', t.schritt])), isFalse);
    expect(t.wende((von: t.leute[1].id, was: ['ohne', t.schritt])), isTrue);
    expect(t.phase, Maulwurfphase.wahl);
    // Die Lampe geht mitten in der Wahl nach Hause: Die Nächsten übernehmen.
    final lampe = t.leiter;
    t.wende((von: 'p00', was: ['sitz', for (var i = 0; i < 7; i++) if (i != lampe) [t.leute[i].id, t.leute[i].name]]));
    expect((t.phase, t.leiter), (Maulwurfphase.wahl, (lampe + 1) % 7));
    for (var i = 0; i < 400 && t.laeuft; i++) {
      final id = t.leute[t.fehlen.first].id;
      expect(id, isNot(t.leute[lampe].id));
      expect(t.wende((von: id, was: zugVon(t, id, w)!)), isTrue, reason: '${t.phase}');
    }
    expect(t.laeuft, isFalse);
  });

  test('Zu viert oder zu dreizehnt geht es nicht los, und mit fremder Fassung sagt der Tisch Bescheid', () {
    expect(_tisch(4).laeuft, isFalse);
    expect(_tisch(13).laeuft, isFalse);
    expect(_tisch(5, fassung: 'b').andereFassung, isTrue);
  });
}
