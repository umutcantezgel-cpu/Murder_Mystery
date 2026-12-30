import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zwilling.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zwilling.dart';
import 'package:mordakte/handgriffe/zwilling_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    test('im Dunkeln sieht alles gleich aus', () {
      final s = ZwillingSpiel(zwillingSzene);
      double fern(double hell) {
        final a = ZwillingSpiel.farbeBei(s.farbziel, hell), b = ZwillingSpiel.farbeBei(Offset.zero, hell);
        return (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs();
      }

      expect(fern(0.1), lessThan(0.05));
      expect(fern(1), greaterThan(0.35));
      s.mische(s.farbziel);
      expect(s.lassFarbe(), Zwillingsding.dunkel);
      expect(s.stelleHell(0.4), isNull);
      expect(s.stelleHell(0.9), Zwillingsding.hell);
      expect(s.stelleHell(0.95), isNull);
      s.mische(s.farbziel + const Offset(0.2, 0));
      expect(s.lassFarbe(), isNull);
      s.mische(s.farbziel + const Offset(0.05, 0.05));
      expect(s.lassFarbe(), Zwillingsding.sitzt);
      expect(s.farbe, s.farbziel);
      s.mische(Offset.zero);
      expect(s.farbe, s.farbziel, reason: 'Was sitzt, bleibt sitzen.');
    });

    test('unterwegs erkennt man, wem welche Einstellung gehört', () {
      final s = ZwillingSpiel(zwillingSzene), schrift = s.der('schrift')!, akku = s.der('akku')!;
      expect(s.schiebe(schrift, 5), Zwillingsding.erkannt);
      expect(s.zuletzt!.wer, 'schneider');
      expect(s.schiebe(schrift, 60), Zwillingsding.erkannt, reason: 'Auch wer schnell schiebt, kommt daran vorbei.');
      expect(s.zuletzt!.wer, 'ebert');
      expect(s.lass(schrift), isNull);
      s.schiebe(schrift, 64);
      expect(s.lass(schrift), Zwillingsding.sitzt);
      expect(schrift.wert, 66);
      expect(s.schiebe(akku, 90), Zwillingsding.erkannt);
      s.schiebe(akku, 4);
      expect(s.lass(akku), Zwillingsding.sitzt);
      expect(s.waehle(s.leute.last), Zwillingsding.erst);
      s
        ..stelleHell(1)
        ..mische(s.farbziel);
      expect(s.lassFarbe(), Zwillingsding.alles);
      expect(s.waehle(s.leute[1]), Zwillingsding.falsch);
      expect(s.waehle(s.leute.last), Zwillingsding.geschafft);
      final danach = <Zwillingsding>[];
      for (var i = 0; i < 60; i++) {
        s.schritt(0.05, danach.add);
      }
      expect(danach, [Zwillingsding.fertig]);
      expect((s.fehler, s.ergebnis.guete), (1, 3));
    });

    test('ohne Leute ist es fertig, sobald alles passt', () {
      final s = ZwillingSpiel({...zwillingSzene, 'leute': const <Object?>[], 'dunkel': false});
      for (final r in s.regler) {
        s
          ..schiebe(r, r.ziel)
          ..lass(r);
      }
      s.mische(s.farbziel);
      expect(s.lassFarbe(), Zwillingsding.geschafft);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, zwillingSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Zwillingsbild)) as dynamic, s = z.spiel as ZwillingSpiel, p = z.plan as Zwillingsplan, u = z.einheit as double;
      expect(p.bahnen.first.height * u, greaterThan(24), reason: 'Die Schieber liegen weit genug auseinander.');
      expect(p.bahnen.first.width * u, greaterThan(55));
      expect(p.scheibe.width * u, greaterThan(110));
      for (final r in [p.scheibe, for (final b in p.bahnen) b.inflate(0.1), for (final o in p.gesichter) Rect.fromCircle(center: o, radius: p.gesicht)]) {
        expect(p.innen.inflate(0.5).contains(r.topLeft) && p.innen.inflate(0.5).contains(r.bottomRight), isTrue, reason: 'Alles liegt auf dem Bildschirm: $r');
      }
      for (var i = 1; i < p.gesichter.length; i++) {
        expect((p.gesichter[i] - p.gesichter[i - 1]).distance, greaterThan(p.gesicht * 2), reason: 'Die Gesichter überdecken sich nicht.');
      }

      Future<void> zieh(Offset a, Offset b) async {
        final f = await t.startGesture(a * u);
        for (var i = 1; i <= 6; i++) {
          await f.moveTo(Offset.lerp(a, b, i / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 3);
      }

      // Zu früh gewählt: Von diesem Handy weiß man noch nichts.
      await t.tapAt(p.gesichter[3] * u);
      await warte(t, 2);
      expect(s.fehler, 0);
      await zieh(p.knopf(0, s.hell), p.knopf(0, 1));
      expect(s.zuDunkel, isFalse);
      await zieh(p.vonScheibe(s.farbe), p.vonScheibe(s.farbziel));
      expect(s.farbeSitzt, isTrue);
      expect(find.text('Dunkelgrün. Fast, als sollte es leuchten.'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await zieh(p.knopf(i + 1, s.regler[i].wert / 100), p.knopf(i + 1, s.regler[i].ziel / 100));
        expect(s.regler[i].sitzt, isTrue, reason: s.regler[i].was);
      }
      expect(s.leute.where((q) => q.erkannt), hasLength(3));
      await warte(t, 20);
      await t.tapAt(p.gesichter[2] * u);
      await warte(t, 3);
      expect(s.fehler, 1);
      expect(find.text('Bei drei Prozent wäre Ahmet umgefallen.'), findsOneWidget);
      await t.tapAt(p.gesichter[3] * u);
      await warte(t, 40);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('zwilling-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, zwillingSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Zwillingsbild)) as dynamic, s = z.spiel as ZwillingSpiel, p = z.plan as Zwillingsplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, d) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, 0), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, 1)]) {
        double fehlt() => d == 0 ? ziel.dx - (z.zeiger as Offset).dx : ziel.dy - (z.zeiger as Offset).dy;
        if (fehlt().abs() < 0.5) continue;
        final k = fehlt() < 0 ? minus : plus, war = fehlt().sign;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 120 && fehlt().sign == war && fehlt().abs() > 0.4; i++) {
          await warte(t, 1);
        }
        await t.sendKeyUpEvent(k);
      }
    }

    Future<void> zieh(Offset ziel) async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
      await hin(ziel);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await warte(t, 3);
    }

    await zieh(p.knopf(0, 1));
    expect(s.zuDunkel, isFalse, reason: 'Beim ersten Druck steht der Zeiger schon auf der Sonne.');
    await hin(p.vonScheibe(s.farbe));
    await zieh(p.vonScheibe(s.farbziel));
    expect(s.farbeSitzt, isTrue);
    for (var i = 0; i < 2; i++) {
      await zieh(p.knopf(i + 1, s.regler[i].ziel / 100));
      expect(s.regler[i].sitzt, isTrue, reason: 'Der Zeiger springt von selbst auf den nächsten Schieber.');
    }
    await hin(p.gesichter[3]);
    await zieh(p.gesichter[3]);
    expect(s.geschafft, isTrue);
  });

  testWidgets('nur mit Tipps geht es auch', (t) async {
    await zeigeHandgriff(t, zwillingSzene, onFertig: (_) {});
    final z = t.state(find.byType(Zwillingsbild)) as dynamic, s = z.spiel as ZwillingSpiel;
    // Nach fünf Tipps fragt das Spiel, ob es übernehmen soll. Hier zählt, was der Tipp selbst kann.
    for (var i = 0; i < 6; i++) {
      s.tipp();
      await warte(t, 60);
    }
    expect(s.fertig, isTrue);
  });
}
