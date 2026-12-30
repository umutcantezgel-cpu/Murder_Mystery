import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zeichensprache.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zeichensprache.dart';
import 'package:mordakte/handgriffe/zeichensprache_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

/// Macht mit [h] das Wort [z], wie es gehört.
Zeichending? _mache(ZeichenspracheSpiel s, Zeichen z, {bool rechts = true}) {
  final h = s.haende[rechts ? 1 : 0], n = s.andere(h);
  Zeichending? was;
  void lege(Eigenhand x, Handform f, Handort o) {
    s
      ..waehle(x, f)
      ..fasse(x);
    x.tipps = 0;
    was = s.ziehe(x, s.koerper.griff(f, o, x.rechts, s.andere(x).ort).$1) ?? was;
  }

  if (z.unter case final f?) {
    lege(n, f, Handort.brust);
    s.lasse(n);
  }
  if (z.beide) {
    lege(n, z.form, z.ort);
    s.lasse(n);
  }
  lege(h, z.form, z.ort);
  final von = h.ort;
  for (final o in handspur(z.zug, rechts: rechts)) {
    if (was == Zeichending.gut) break;
    was = s.ziehe(h, von + o) ?? was;
  }
  if (z.zug == Handzug.still) {
    for (var i = 0; i < 30 && was != Zeichending.gut; i++) {
      s.schritt(0.05, (w) => was = w, gefasst: h);
    }
  }
  was = s.lasse(h) ?? was;
  for (var i = 0; i < 2 && z.zug == Handzug.tippen; i++) {
    was = s.fasse(h) ?? was;
    s.lasse(h);
  }
  return was;
}

void _warte(ZeichenspracheSpiel s, [List<Zeichending>? danach]) {
  for (var i = 0; i < 60; i++) {
    s.schritt(0.05, (w) => danach?.add(w));
  }
}

void main() {
  group('Regeln', () {
    test('keine zwei Zeichen sind gleich', () {
      expect({for (final z in zeichenschatz.values) '${z.form} ${z.ort} ${z.zug}'}, hasLength(zeichenschatz.length));
    });

    for (final MapEntry(:key, value: z) in zeichenschatz.entries) {
      for (final rechts in const [true, false]) {
        test('$key, ${rechts ? 'rechts' : 'links'}', () {
          final s = ZeichenspracheSpiel({
            'zeichen': [
              {'id': key, 'name': key},
            ],
          });
          expect(_mache(s, z, rechts: rechts), Zeichending.gut);
          _warte(s);
          expect(s.spricht, isTrue);
          expect(_mache(s, z, rechts: rechts), Zeichending.gut);
          _warte(s);
          expect((s.fertig, s.fehler, s.ergebnis.guete), (true, 0, 3));
        });
      }
    }

    test('beim Lernen steht da, was noch nicht stimmt', () {
      final s = ZeichenspracheSpiel(zeichenspracheSzene), h = s.haende[1];
      expect(s.formen, hasLength(6));
      // Die richtige Stelle, aber die falschen Finger.
      s
        ..waehle(h, Handform.faust)
        ..fasse(h)
        ..ziehe(h, s.koerper.griff(Handform.faust, Handort.mund, true, Offset.zero).$1)
        ..lasse(h)
        ..fasse(h);
      expect(s.fasse(h), Zeichending.form);
      // Die richtigen Finger, aber oben neben dem Kopf.
      s
        ..waehle(h, Handform.schnabel)
        ..fasse(h)
        ..ziehe(h, s.koerper.griff(Handform.schnabel, Handort.oben, true, Offset.zero).$1)
        ..lasse(h);
      h.tipps = 1;
      expect(s.fasse(h), Zeichending.stelle);
      // Nur hinlegen reicht nicht.
      s.ziehe(h, s.koerper.griff(Handform.schnabel, Handort.mund, true, Offset.zero).$1);
      Zeichending? was;
      for (var i = 0; i < 30; i++) {
        s.schritt(0.05, (w) => was = w, gefasst: h);
      }
      expect(was, Zeichending.zug);
      expect(s.fehler, 0, reason: 'Beim Lernen zählt nichts.');
    });

    test('beim Sprechen zählt das Gedächtnis', () {
      final s = ZeichenspracheSpiel(zeichenspracheSzene), danach = <Zeichending>[];
      for (final w in [...s.worte]) {
        expect(_mache(s, zeichenschatz[w.id]!), Zeichending.gut, reason: w.id);
        _warte(s, danach);
      }
      expect(danach, [Zeichending.alle]);
      expect(s.haende.every((h) => h.form == null && h.ruht), isTrue);
      // Der erste Satz beginnt mit dem Vogel. „Danke“ ist auch ein Wort, nur nicht dieses.
      expect(_mache(s, zeichenschatz['danke']!), Zeichending.anderes);
      expect(_mache(s, zeichenschatz['klopfen']!), Zeichending.unsinn);
      expect(s.fehler, 2);
      for (final i in [...s.satz]) {
        expect(_mache(s, zeichenschatz[s.worte[i].id]!, rechts: false), Zeichending.gut);
        _warte(s, danach);
      }
      expect(danach.last, Zeichending.geschafft);
      expect((s.fertig, s.ergebnis.geschafft), (true, true));
    });

    test('vier Tipps machen ein Wort ganz allein', () {
      final s = ZeichenspracheSpiel(zeichenspracheSzene);
      expect([for (var i = 0; i < 4; i++) s.tipp()], [1, 2, 3, 4]);
      expect(s.pause, greaterThan(0));
    });

    test('Karten und Block liegen nie übereinander', () {
      for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63), Size(63, 112), Size(84, 84)]) {
        for (var n = 6; n <= 8; n++) {
          final p = Zeichenplan(Rect.fromLTRB(2, g.height > g.width * 0.9 ? 22 : 9, g.width - 2, g.height - 2), g, n), grund = '$g $n';
          for (final (i, r) in p.karten.indexed) {
            expect(p.karten.skip(i + 1).any((q) => q.overlaps(r)), isFalse, reason: grund);
            expect(r.deflate(0.2).overlaps(p.scheibe), isFalse, reason: grund);
            expect((Offset.zero & g).contains(r.topLeft) && (Offset.zero & g).contains(r.bottomRight), isTrue, reason: grund);
            expect(r.shortestSide, greaterThan(4.4), reason: grund);
          }
          expect(p.block.overlaps(p.scheibe), isFalse, reason: grund);
        }
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, zeichenspracheSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Zeichensprache)) as dynamic, s = z.spiel as ZeichenspracheSpiel, p = z.plan as Zeichenplan, u = z.einheit as double;
      expect(find.text('Schau genau hin.'), findsOneWidget);
      Future<void> mache(Handform form, Handort ort, Handzug? zug) async {
        final i = s.formen.indexOf(form), von = p.karten[i].center, rechts = (z.handFuer(i) as Eigenhand).rechts, hin = z.ziel(form, ort, rechts) as Offset, f = await t.startGesture(von * u);
        for (var k = 1; k <= 6; k++) {
          await f.moveTo(Offset.lerp(von, hin, k / 6)! * u);
          await warte(t, 1);
        }
        for (final o in zug == null ? const <Offset>[] : handspur(zug, rechts: rechts)) {
          if (!s.frei) break;
          await f.moveTo((z.ziel(form, ort, rechts, o) as Offset) * u);
          await t.pump(const Duration(milliseconds: 16));
        }
        if (zug == Handzug.still) await warte(t, 24);
        await f.up();
        await warte(t, 2);
        for (var i = 0; i < 2 && zug == Handzug.tippen; i++) {
          await t.tapAt((z.ortVon(s.haende[rechts ? 1 : 0]) as Offset) * u);
          await warte(t, 3);
        }
      }

      for (var i = 0; i < 10; i++) {
        final x = s.jetzt, stelle = s.stelle;
        if (x.unter case final f?) await mache(f, Handort.brust, null);
        if (x.beide) await mache(x.form, x.ort, null);
        await mache(x.form, x.ort, x.zug);
        expect(s.pause, greaterThan(0), reason: '${s.worte[s.wort].id} $i');
        await warte(t, 60);
        expect(s.stelle != stelle || s.fertig, isTrue);
      }
      expect((s.fertig, s.fehler), (true, 0));
      await t.tap(find.byKey(const Key('zeichensprache-fertig')));
      await warte(t, 4);
      expect((ergebnis!.geschafft, ergebnis!.guete), (true, 3));
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, zeichenspracheSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Zeichensprache)) as dynamic, s = z.spiel as ZeichenspracheSpiel;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        final taste = wert(z.zeiger as Offset) > wert(ziel) ? minus : plus;
        await t.sendKeyDownEvent(taste);
        for (var i = 0; i < 400 && (wert(z.zeiger as Offset) - wert(ziel)).abs() > 1.6; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        await t.sendKeyUpEvent(taste);
        await warte(t, 1);
      }
    }

    // Die erste Karte ist gleich unter dem Zeiger: gedrückt halten, zum Mund führen, loslassen, zweimal drücken.
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 1);
    await hin(z.ziel(Handform.schnabel, Handort.mund, false) as Offset);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(s.haende.first.form, Handform.schnabel);
    for (var i = 0; i < 2; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
    }
    expect(s.pause, greaterThan(0), reason: 'Der Vogel ist gelernt.');
  });

  testWidgets('wer nur Tipps nimmt, kommt auch ans Ziel', (t) async {
    await zeigeHandgriff(t, zeichenspracheSzene, groesse: const Size(390, 844), onFertig: (_) {});
    final s = (t.state(find.byType(Zeichensprache)) as dynamic).spiel as ZeichenspracheSpiel;
    for (var i = 0; i < 600 && !s.fertig; i++) {
      s.tipp();
      await warte(t, 2);
    }
    expect(s.fertig, isTrue);
  });
}
