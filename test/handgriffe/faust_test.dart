import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show PictureRecorder;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/faustbank.dart';
import 'package:mordakte/handgriffe/faust.dart';
import 'package:mordakte/handgriffe/faust_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

typedef _Bank = ({dynamic z, FaustSpiel s, Faustplan p, double u});

_Bank _bank(WidgetTester t) {
  final z = t.state(find.byType(FaustSzene)) as dynamic;
  return (z: z, s: z.spiel as FaustSpiel, p: z.plan as Faustplan, u: z.einheit as double);
}

void _bis(FaustSpiel s, bool Function() fertig, {double Function()? zug}) {
  for (var i = 0; i < 6000 && !fertig(); i++) {
    if (zug != null) s.ziehe(zug());
    s.schritt(1 / 60);
  }
  expect(fertig(), isTrue);
}

void _probiereAlle(FaustSpiel s) {
  for (final d in s.dinge) {
    expect(s.gib(d.id), isTrue);
    _bis(s, () => s.phase == Faustphase.waehlen, zug: () => 0.6);
  }
}

void main() {
  setUpAll(echteSchriften);

  test('In jedem Kapitel gibt es das Gesuchte, und jedes Band lässt sich malen', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, Object?>>()) {
        final szene = r['szene'];
        if (szene is! Map || szene['handgriff'] != 'faust') continue;
        n++;
        final s = FaustSpiel(szene.cast<String, Object?>());
        expect(s.dinge.map((d) => d.id), contains(s.loesung));
        for (final d in s.dinge) {
          expect(faustformen, contains(d.form));
          expect(d.text, isNotEmpty);
        }
      }
    }
    expect(n, greaterThan(0));
  });

  test('Erst wird an allem gezogen, dann noch einmal am Richtigen, und das zieht zurück', () {
    final s = FaustSpiel(faustSzene);
    expect(s.gib('gurt'), isTrue);
    _bis(s, () => s.phase == Faustphase.waehlen, zug: () => 0.6);
    expect(s.gib('gurt'), isFalse, reason: 'jedes nur einmal');
    s
      ..gib('kordel')
      ..ziehe(0.6);
    _bis(s, () => s.phase == Faustphase.waehlen);
    s.gib('guertel');
    _bis(s, () => s.phase == Faustphase.waehlen, zug: () => 0.6);
    expect(s.zweites, isTrue);
    s.gib('kordel');
    _bis(s, () => s.phase == Faustphase.waehlen, zug: () => 0.6);
    expect((s.fehler, s.dinge.first.gestrichen, s.gib('kordel')), (1, true, false));
    s.gib('gurt');
    _bis(s, () => s.geschafft, zug: () => (0.6 - s.lage * 0.9).clamp(0, 1.1));
    expect((s.patzer, s.ergebnis.guete), (0, 2));
  });

  test('Schlaff fühlt man nichts, und wer reißt, hat es wieder in der Hand', () {
    final s = FaustSpiel(faustSzene)..gib('kordel');
    for (var i = 0; i < 300; i++) {
      s
        ..ziehe(0.1)
        ..schritt(1 / 60);
    }
    expect((s.phase, s.fest), (Faustphase.halten, 0));
    s.ziehe(1.6);
    _bis(s, () => s.phase == Faustphase.waehlen);
    expect((s.dinge.first.probiert, s.fehler), (false, 0));
  });

  test('Loslassen und umreißen kosten nur Zeit, und beim dritten Mal wird es leichter', () {
    for (final z in const [0.0, 1.2]) {
      final s = FaustSpiel(faustSzene);
      _probiereAlle(s);
      s.gib('gurt');
      _bis(s, () => s.phase == Faustphase.kampf, zug: () => 0.6);
      _bis(s, () => s.patzer == 3, zug: () => z);
      expect((s.leicht, s.geschafft), (true, false));
      _bis(s, () => s.geschafft, zug: () => (0.6 - s.lage * 0.9).clamp(0, 1.1));
    }
  });

  test('Mit genug Tipps bleibt nur das Richtige übrig', () {
    final s = FaustSpiel(faustSzene);
    expect(s.tipp(), 'probier');
    _probiereAlle(s);
    expect((s.tipp(), s.tipp()), ('weniger', 'dies'));
    expect(s.dinge.where((d) => !d.gestrichen).single.id, 'gurt');
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer, große Schrift', Size(844, 390), 1.3), ('PC', Size(1600, 900), 1.0)]) {
    testWidgets('Mit dem Finger: hinüberziehen, zugreifen, dagegenhalten ($name)', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, faustSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      await warte(t, 10);
      final b = _bank(t);
      Future<void> gib(int i) async {
        final g = await t.startGesture(b.p.platz(i) * b.u);
        await warte(t, 2);
        await g.moveTo((b.p.platz(i) + (b.z.faustOrt as Offset)) / 2 * b.u);
        await warte(t, 2);
        final von = b.z.faustOrt as Offset;
        await g.moveTo(von * b.u);
        await warte(t, 1);
        expect(b.s.inDerFaust, b.s.dinge[i].id);
        final versatz = von - (b.z.endeOrt as Offset);
        for (var k = 0; k < 900 && (b.s.phase == Faustphase.halten || b.s.phase == Faustphase.kampf); k++) {
          final zug = b.s.phase == Faustphase.kampf ? (0.62 - b.s.lage * 0.9).clamp(0.05, 1.1) : 0.62;
          await g.moveTo((von + b.p.richtung * (b.p.schlaff + b.p.weg * zug) + versatz) * b.u);
          await t.pump(const Duration(milliseconds: 33));
        }
        await g.up();
        await warte(t, 30);
      }

      for (var i = 0; i < 3; i++) {
        await gib(i);
      }
      expect(b.s.zweites, isTrue);
      await gib(2);
      expect(b.s.geschafft, isTrue);
      await t.tap(find.byKey(const Key('faust-fertig')));
      await warte(t, 4);
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('Mit den Tasten geht es auch', (t) async {
    await zeigeHandgriff(t, faustSzene, groesse: const Size(1280, 720));
    await warte(t, 10);
    final b = _bank(t);
    // Ein Pfeil weckt den Zeiger, Enter gibt das Ding darunter hinüber, und dann zieht der Pfeil.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(b.s.phase, Faustphase.halten);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 60 && b.s.zug < 0.5; i++) {
      await t.pump(const Duration(milliseconds: 33));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 24);
    expect(b.s.dinge.where((d) => d.probiert), hasLength(1));
    // Danach wartet der Zeiger schon über dem nächsten.
    await warte(t, 24);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(b.s.phase, Faustphase.halten);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  test('Ein Band ist so lang, wie es gemalt wird', () {
    final r = PictureRecorder(), c = Canvas(r);
    for (final f in faustformen) {
      final l = Faustbank.strang(c, [for (var i = 0; i <= 10; i++) Offset(i * 2.0, math.sin(i / 3))], f, const Color(0xFF808080));
      expect(l, closeTo(20.2, 0.4), reason: f);
      Faustbank.ende(c, Offset.zero, 1, f, const Color(0xFF808080));

      Faustbank.gelegt(c, f, const Color(0xFF808080), 3);
    }
    r.endRecording().dispose();
  });
}
