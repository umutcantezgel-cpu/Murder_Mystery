import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/diktat.dart';
import 'package:mordakte/handgriffe/diktat.dart';
import 'package:mordakte/handgriffe/diktat_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    DiktatSpiel neu() => DiktatSpiel(diktatSzene);

    /// Spricht den laufenden Satz im Takt zu Ende.
    void sprich(DiktatSpiel s) {
      for (var i = 0; i < 4000 && s.laeuft; i++) {
        if (!s.schreibt && s.winkt <= 0 && !s.ausgeredet) s.sag();
        s.schritt(1 / 30);
      }
    }

    test('der Reihe nach, im Takt, und am Ende alles richtig', () {
      final s = neu();
      for (var i = 0; i < s.saetze.length; i++) {
        expect(s.nimm(i), Diktatding.beginnt);
        sprich(s);
        expect(s.nummer, i + 1);
        final f = s.saetze[i].falsch;
        if (f != null) expect(s.zeige(i, f), Diktatding.berichtigt);
      }
      expect(s.offene, isEmpty);
      expect(s.geschafft, isTrue);
    });

    test('was noch nicht dran ist, schreibt niemand auf', () {
      final s = neu();
      expect(s.nimm(2), Diktatding.frueh);
      expect(s.laeuft, isFalse);
      expect(s.nummer, 0);
    });

    test('ein Stück merkt sich jeder im Voraus, zwei nicht', () {
      final s = neu()..nimm(0);
      s.schritt(0.05);
      expect(s.sag(), Diktatding.sagt);
      final vorher = s.gesagt;
      expect(s.sag(), Diktatding.schnell);
      expect(s.gesagt, vorher);
      expect(s.winkt, greaterThan(0));
      sprich(s);
      expect(s.nummer, 1, reason: 'danach geht es weiter');
    });

    test('wer zu lange wartet, wird gefragt, ob das alles war', () {
      final s = neu()..nimm(0);
      final gehoert = <Diktatding>[];
      for (var i = 0; i < 300; i++) {
        final d = s.schritt(1 / 30);
        if (d != null) gehoert.add(d);
      }
      expect(gehoert, contains(Diktatding.halb));
      expect(s.laeuft, isTrue);
      sprich(s);
      expect(s.nummer, 1);
    });

    test('ein Fehler darf stehen bleiben, aber nicht am Schluss', () {
      final s = neu();
      for (var i = 0; i < s.saetze.length; i++) {
        s.nimm(i);
        sprich(s);
      }
      expect(s.geschafft, isFalse);
      expect(s.offene, [0, 1]);
      expect(s.zeige(2, 0), Diktatding.stimmt);
      expect(s.zeige(1, s.saetze[1].falsch!), Diktatding.berichtigt);
      expect(s.geschafft, isFalse);
      expect(s.zeige(0, s.saetze[0].falsch!), Diktatding.fertig);
      expect(s.geschafft, isTrue);
    });

    test('mit Tipps allein kommt man auch bis zum Ende', () {
      final s = neu();
      for (var i = 0; i < 20000 && !s.geschafft; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(1 / 30);
      }
      expect(s.geschafft, isTrue);
      expect(s.tipps, greaterThan(4));
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(320, 568)), ('tablet', Size(768, 1024)), ('pc', Size(1440, 810))]) {
    testWidgets('auf dem Bildschirm: $name', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, diktatSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(Diktat)) as dynamic, s = z.spiel as DiktatSpiel, p = z.plan as Diktatplan, x = z.schrift as Diktatschrift, u = z.einheit as double;
      expect(p.g.width * u, closeTo(groesse.width, 1));
      for (final w in x.worte.expand((l) => l)) {
        expect(p.blatt.inflate(0.5).contains(w.topLeft) && p.blatt.inflate(0.5).contains(w.bottomRight), isTrue, reason: 'alles steht auf dem Blatt: $w in ${p.blatt}');
      }
      for (var i = 0; i < s.saetze.length; i++) {
        await t.tapAt(p.platz(s.stapel.indexOf(i)) * u);
        await t.pump(const Duration(milliseconds: 50));
        expect(s.laeuft, isTrue, reason: 'Satz $i');
        for (var k = 0; k < 900 && s.laeuft; k++) {
          if (!s.schreibt && s.winkt <= 0 && !s.ausgeredet) await t.tapAt(p.unten.center * u);
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(s.nummer, i + 1);
      }
      for (final i in [1, 0]) {
        await t.tapAt(x.worte[i][s.saetze[i].falsch!].center * u);
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(s.geschafft, isTrue);
      await warte(t, 50);
      await t.tap(find.byKey(const Key('diktat-fertig')));
      await t.pump();
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  test('jeder Hörfehler wird gefunden, auch am Ende eines Satzes', () {
    expect(DiktatSpiel(diktatSzene).saetze.map((s) => s.falsch), [5, 7, null, null]);
    expect(DiktatSpiel({'handgriff': 'diktat', 'id': 'x', 'saetze': [{'id': 'a', 'text': 'Wer ihn zurückbringt.', 'hoert': 'Wer ihn zurücksingt.'}]}).saetze.single.falsch, 2);
  });
}
