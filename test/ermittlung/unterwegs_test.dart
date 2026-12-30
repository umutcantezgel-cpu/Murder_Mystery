// Geschieht etwas, gehen die Leute zu ihrem neuen Platz: durch freie Kacheln, in ein paar Sekunden, durch die Tür
// hinein und hinaus. Bei einem Schnitt (woanders, zu einer anderen Stunde) sind sie schon da.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/unterwegs.dart';

void main() {
  test('Ein Weg von ein paar Schritten: gleichmäßig, und ein langer dauert auch nur Sekunden', () {
    final u = Unterwegs()
      ..gehe('a', const [Offset(0, 0), Offset(4, 0), Offset(4, 4)])
      ..gehe('b', [for (var x = 0; x < 18; x++) Offset(x.toDouble(), 0)], fort: true);
    expect(u.gehenFort, ['b']);
    var vorher = u.ort('a')!, t = 0.0;
    while (!u.leer && t < 10) {
      u.schritt(0.05);
      t += 0.05;
      final o = u.ort('a') ?? const Offset(4, 4);
      expect((o - vorher).distance, lessThan(0.2));
      vorher = o;
    }
    expect(t, lessThan(5));
  });

  testWidgets('Jutta geht vom Frühstück ins Vereinsheim, und nach einem Schnitt sitzt sie schon da', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('abendfrieden_07', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
    s.merke('m_vorspann');
    Offset wo(String p) => switch (karte.figurenAnsicht().npcs.firstWhere((n) => n.id == (g.daten.npcKennung[p] ?? p))) { final n => Offset(n.x, n.y) };
    double geht(int schritte) {
      var weit = 0.0, vorher = wo('jutta');
      for (var i = 0; i < schritte; i++) {
        karte.szenenSchritt(0.05);
        final o = wo('jutta');
        if ((o - vorher).distance > weit) weit = (o - vorher).distance;
        vorher = o;
      }
      return weit;
    }

    // ignore: invalid_use_of_protected_member
    karte.stelleDetektiv(15.5, 15.5);
    final e = g.kapitel.ereignisse.firstWhere((e) => e.id == 'e_kasse'), amTisch = wo('jutta');
    s.geschieht(e);
    expect(karte.figurenAnsicht().gehend, isEmpty, reason: 'erst die Antwort schickt sie los');
    s.waehle(e, e.wahl!.optionen.firstWhere((o) => o.id == 'gehen'));
    expect(karte.figurenAnsicht().gehend, contains(g.daten.npcKennung['jutta']));
    expect(wo('jutta'), amTisch);
    expect(geht(60), lessThan(0.6), reason: 'sie springt nicht');
    // Das Vereinsheim ist weit: Den Rest des Weges sieht man nicht mehr.
    geht(60);
    expect(karte.figurenAnsicht().gehend, isEmpty);
    final (zx, zy) = karte.platz(s.personen['jutta']!)!;
    expect((wo('jutta') - Offset(zx, zy)).distance, lessThan(0.1));

    // Wer die andere Antwort gibt, sitzt mit ihr am Zähltisch: Dort ist sie dann schon.
    final s2 = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht)..merke('m_vorspann');
    // ignore: invalid_use_of_protected_member
    final zweite = ErmittlungsKarte(g.daten, s2, onZiel: ({stelle, person}) {})..stelleDetektiv(15.5, 15.5);
    s2.geschieht(e);
    final o = e.wahl!.optionen.firstWhere((o) => o.id == 'zaehlen');
    s2.waehle(e, o);
    zweite.versetze(o.zu!);
    expect(zweite.figurenAnsicht().gehend, isEmpty);
    expect((zweite.wo - Offset(zx, zy)).distance, lessThan(2));

    await karte.dispose();
    await zweite.dispose();
    s.dispose();
    s2.dispose();
  });
}
