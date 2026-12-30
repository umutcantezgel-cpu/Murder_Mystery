// Reden in einem Kapitel andere miteinander, zeigt die Kamera sie dabei. Spricht man selbst oder ist die
// Szene vorbei, gehört das Bild wieder dem Detektiv.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Lärm im Treppenhaus: Die Kamera geht zu den beiden, und wer spricht, redet mit den Händen', () async {
    final g = await (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {});
    final s = ErmittlungsStand(g.kapitel, gemeinsam: {'m_vorspann', 'f_ausweis', 'ereignis:streit'}, mitgebracht: g.mitgebracht);
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
    Offset wo(String p) => karte.figurenAnsicht().npcs.where((n) => n.id == p || n.id == 'kapitel:$p').map((n) => Offset(n.x, n.y)).single;
    String id(String p) => karte.figurenAnsicht().npcs.firstWhere((n) => n.id == p || n.id == 'kapitel:$p').id;
    const unter = {'kubin', 'sommerfeld'};
    expect(karte.kameraBlick, isNull);
    expect(karte.spieltGerade(id('kubin')), isNull);

    karte.rede('kubin', unter: unter);
    expect((karte.kameraBlick! - wo('kubin')).distance, lessThan(3));
    expect(karte.spieltGerade(id('kubin')), 'reden');
    expect(karte.spieltGerade(id('sommerfeld')), 'zuhoeren');
    final hin = wo('kubin') - wo('sommerfeld');
    if (hin.distance < 4.5) expect(math.cos(karte.blickVon(id('sommerfeld'))! - hin.direction), greaterThan(0.99));

    // Der Erzähler sagt etwas: Das Bild bleibt, wo es ist.
    final bild = karte.kameraBlick;
    karte.rede(null, unter: unter);
    expect(karte.kameraBlick, bild);

    // Erzählt er von Marlies, sieht man Marlies. Sie steht beim Detektiv, also gehört ihm das Bild.
    karte.rede(null, unter: unter, von: 'marlies');
    expect(karte.kameraBlick, isNot(bild));
    karte.rede(null, unter: unter);
    expect(karte.kameraBlick, isNot(bild), reason: 'Die nächste Zeile bleibt bei ihr');

    karte.rede('ich', unter: unter);
    expect(karte.kameraBlick, isNull);
    // Die nächste Szene beginnt mit dem Erzähler beim Detektiv, nicht bei dem, der zuletzt sprach.
    karte
      ..rede('sommerfeld', unter: unter)
      ..neueSzene()
      ..rede(null, unter: const {'marlies'});
    expect(karte.kameraBlick, isNull);

    karte
      ..rede('sommerfeld', unter: unter)
      ..rede(null, unter: const {});
    expect(karte.kameraBlick, isNull);
    expect(karte.spieltGerade(id('sommerfeld')), isNull);
    await karte.dispose();
    s.dispose();
  });
}
