import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/tapete.dart';
import 'package:mordakte/handgriffe/tapete_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  const feld = Rect.fromLTWH(10, 10, 60, 40);
  TapetenSpiel neu() => TapetenSpiel(tapeteSzene);
  int zettel(TapetenSpiel s) => s.zettel.indexWhere((z) => z.schicht == s.oben);

  /// Zieht von der losen Ecke quer hinüber, [tempo] Einheiten in der Sekunde.
  List<Tapetending> zieh(TapetenSpiel s, double tempo, {double bis = 1}) {
    final b = s.bogen!, von = b.finger, nach = b.feld.center * 2 - b.ecken, weg = (nach - von).distance * bis, was = <Tapetending>[];
    s.fass(von);
    for (var x = 0.0; x < weg && identical(s.bogen, b); x += tempo * 0.02) {
      s.zieh(von + (nach - von) / (nach - von).distance * x);
      was.addAll(s.schritt(0.02));
      if (was.contains(Tapetending.ritsch)) break;
    }
    s.lass();
    return was..addAll(s.schritt(0.02));
  }

  group('Regeln', () {
    test('ohne den richtigen Zettel löst sich nichts', () {
      final s = neu(), fremd = s.zettel.indexWhere((z) => z.schicht < 0);
      expect(s.zettel.first.schicht, isNot(0));
      for (final i in [fremd, s.zettel.indexWhere((z) => z.schicht == 2)]) {
        expect(s.haenge(i), isFalse);
        expect(s.schritt(0.02), [Tapetending.falsch]);
      }
      expect((s.fehler, s.lose, s.oben), (2, false, 0));
      expect(s.haenge(zettel(s)), isTrue);
      expect(s.lose, isTrue);
      expect(s.schritt(0.02), [Tapetending.haengt]);
    });

    test('langsam gezogen kommt der Bogen ganz herunter, unter der letzten steht die Schrift', () {
      final s = neu();
      while (!s.ganzUnten) {
        final n = s.oben;
        s.haenge(zettel(s));
        s.lege(feld.deflate(n * 2));
        final was = zieh(s, 60);
        expect((s.oben, s.lose, s.risse), (n + 1, false, 0));
        expect(was, contains(s.ganzUnten ? Tapetending.blau : Tapetending.ab));
      }
      final was = [for (var i = 0; i < 400; i++) ...s.schritt(0.02)];
      expect(was.where((x) => x == Tapetending.marke).length, s.marken.length);
      expect(was.last, Tapetending.geschafft);
      expect((s.fertig, s.ergebnis.guete), (true, 3));
    });

    test('zu schnell reißt es, und an der Kante geht es weiter', () {
      final s = neu()..haenge(zettel(neu()));
      if (!s.lose) s.haenge(zettel(s));
      s.lege(feld);
      expect(zieh(s, 400), contains(Tapetending.ritsch));
      expect((s.oben, s.lose, s.risse), (0, true, 1));
      final frei = s.bogen!.frei;
      expect(frei, inExclusiveRange(0.02, TapetenSpiel.faelltImZug + 0.2));
      zieh(s, 60);
      expect(s.oben, 1);
    });

    test('nur ein Stück gezogen und losgelassen bleibt alles hängen', () {
      final s = neu();
      s
        ..haenge(zettel(s))
        ..lege(feld);
      zieh(s, 60, bis: 0.5);
      expect((s.oben, s.lose), (0, true));
      expect(s.bogen!.frei, inExclusiveRange(0.05, TapetenSpiel.faelltLos));
    });

    test('mit Tipps kommt jeder ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 60 && !s.ganzUnten; i++) {
        s.tipp();
        if (s.lose && s.bogen == null) s.lege(feld);
        for (var k = 0; k < 100; k++) {
          s.schritt(0.02);
        }
      }
      expect((s.ganzUnten, s.ergebnis.guete), (true, 1));
    });

    test('in den Geschichten gehört zu jeder Tapete genau ein Zettel', () {
      for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
        final roh = f.readAsStringSync();
        if (!roh.contains('"tapete"')) continue;
        void suche(Object? x) {
          if (x is Map) {
            if (x['handgriff'] == 'tapete') {
              final s = TapetenSpiel(x.cast());
              expect(s.schichten.length, inInclusiveRange(4, 7), reason: f.path);
              expect(s.schichten.map((x) => x.muster).toSet().length, s.schichten.length, reason: f.path);
              expect([for (final (i, x) in s.schichten.indexed) x.zettel.isEmpty == (i == s.schichten.length - 1)], everyElement(isTrue), reason: f.path);
            }
            x.values.forEach(suche);
          } else if (x is List) {
            x.forEach(suche);
          }
        }

        suche(jsonDecode(roh));
      }
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('PC', Size(1280, 720))]) {
    testWidgets('$name: Zettel hinziehen oder antippen, Papier abziehen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, tapeteSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(Tapete)) as dynamic;
      final spiel = z.spiel as TapetenSpiel, u = z.einheit as double;
      Future<void> warte(int n) async {
        for (var k = 0; k < n; k++) {
          await t.pump(const Duration(milliseconds: 20));
        }
      }

      await warte(5);
      while (!spiel.ganzUnten) {
        final n = spiel.oben, zettelort = (z.plaetze[zettel(spiel)] as Rect).center * u, wand = (z.loch[n] as Rect).center * u;
        expect((Offset.zero & groesse).contains(zettelort) && (Offset.zero & groesse).contains(wand), isTrue);
        if (n.isEven) {
          await t.tapAt(zettelort);
          await t.pump(const Duration(milliseconds: 40));
          await t.tapAt(wand);
        } else {
          final g = await t.startGesture(zettelort);
          for (var k = 1; k <= 6; k++) {
            await g.moveTo(Offset.lerp(zettelort, wand, k / 6)!);
            await warte(1);
          }
          await g.up();
        }
        await warte(40);
        expect(spiel.lose, isTrue, reason: 'Zettel $n');
        final b = spiel.bogen!, von = b.finger * u, nach = (b.feld.center * 2 - b.ecken) * u, g = await t.startGesture(von);
        for (var k = 1; k <= 70 && spiel.lose; k++) {
          await g.moveTo(Offset.lerp(von, nach, k / 70)!);
          await warte(1);
        }
        await g.up();
        await warte(5);
        expect((spiel.oben, spiel.risse), (n + 1, 0), reason: 'Tapete $n');
      }
      await warte(320);
      expect((spiel.fertig, t.takeException()), (true, null));
      await t.tap(find.byKey(const Key('tapete-fertig')));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Weiter').last);
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('mit Pfeiltasten und Leertaste', (t) async {
    await zeigeHandgriff(t, tapeteSzene, groesse: const Size(1280, 720));
    final z = t.state(find.byType(Tapete)) as dynamic;
    final spiel = z.spiel as TapetenSpiel;
    Future<void> lauf(LogicalKeyboardKey taste, bool Function() bis) async {
      await t.sendKeyDownEvent(taste);
      for (var k = 0; k < 400 && !bis(); k++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.sendKeyUpEvent(taste);
      await t.pump(const Duration(milliseconds: 40));
    }

    await lauf(LogicalKeyboardKey.arrowRight, () => z.dingBei(z.zeiger as Offset) != null);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump(const Duration(milliseconds: 60));
    expect(z.gewaehlt, isNotNull);
    await lauf(LogicalKeyboardKey.arrowLeft, () => (z.loch.first as Rect).contains(z.zeiger as Offset));
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump(const Duration(milliseconds: 60));
    expect(spiel.fehler + (spiel.lose ? 1 : 0), 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
