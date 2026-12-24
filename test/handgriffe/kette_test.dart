import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PictureRecorder;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kette.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kette.dart';
import 'package:mordakte/handgriffe/kette_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void _stelle(KettenSpiel s, int glied, int platz) {
  s.halte(glied, platz);
  s.stelle();
}

void _bis(KettenSpiel s, bool Function() fertig) {
  for (var i = 0; i < 3000 && !fertig(); i++) {
    s.schritt(1 / 60);
  }
  expect(fertig(), isTrue);
}

void main() {
  setUpAll(echteSchriften);

  test('In den Kapiteln sagt jeder, wo er stehen will, und jede Figur ist gezeichnet', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, Object?>>()) {
        final szene = r['szene'];
        if (szene is! Map || szene['handgriff'] != 'kette') continue;
        n++;
        final s = KettenSpiel(szene.cast<String, Object?>()), schacht = Kettenart.aus(szene['bild']! as String) == Kettenart.schacht;
        expect(s.glieder.length, inInclusiveRange(4, 8));
        for (final (i, g) in s.glieder.indexed) {
          expect(g.name, isNotEmpty);
          expect(g.wunsch, isNotEmpty, reason: g.id);
          // Der Vorderste ist nie der Erste, der falsch steht: Dann steht ja ein anderer an seinem Platz.
          expect(g.falsch, i == 0 ? isEmpty : isNotEmpty, reason: g.id);
          if (schacht) expect(Kettenbild.figurenArten, contains(g.figur), reason: g.id);
        }
        expect({for (final g in s.glieder) g.id}, hasLength(s.glieder.length));
      }
    }
    expect(n, greaterThan(1));
  });

  test('Am Anfang steht niemand richtig, und beim Umstellen rücken die anderen nach', () {
    final s = KettenSpiel(kettenSzene);
    for (final (platz, i) in s.folge.indexed) {
      expect(i, isNot(platz));
    }
    final vorher = [...s.folge], h = vorher.last;
    s.halte(h, 0);
    expect(s.sicht, [h, ...vorher.take(4)]);
    expect(s.folge, vorher);
    s.stelle();
    expect(s.folge, [h, ...vorher.take(4)]);
  });

  test('Beim Anpacken hält es bis zum Ersten, der falsch steht, und die davor bleiben', () {
    final s = KettenSpiel(kettenSzene);
    _stelle(s, 0, 0);
    _stelle(s, 1, 1);
    if (s.folge[2] == 2) _stelle(s, 2, 4);
    s.packtAn();
    expect(s.beweglich(4), isFalse, reason: 'solange gehoben wird');
    _bis(s, () => !s.hebt);
    expect((s.fest, s.stolper, s.fehler, s.geschafft), (2, 2, 1, false));
    expect(s.beweglich(0), isFalse);
    _stelle(s, 4, 0);
    expect(s.folge.take(2), [0, 1], reason: 'Niemand drängelt sich vor die, die schon halten');
    for (var i = 2; i < 5; i++) {
      _stelle(s, i, i);
    }
    s.packtAn();
    _bis(s, () => s.fertig);
    expect(s.ergebnis.geschafft, isTrue);
    expect([for (var i = 0; i < 5; i++) s.griff(i)], everyElement(1));
  });

  test('Tipps führen bis zum Ende', () {
    final s = KettenSpiel(kettenSzene);
    for (int? t; (t = s.tipp()) != null;) {
      _stelle(s, t!, t);
      expect(s.folge[t], t);
    }
    s.packtAn();
    _bis(s, () => s.fertig);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer, große Schrift', Size(844, 390), 1.3), ('PC', Size(1600, 900), 1.0)]) {
    for (final schacht in const [false, true]) {
      testWidgets('Mit dem Finger: fragen, umstellen, anpacken ($name, ${schacht ? 'Schacht' : 'Kabel'})', (t) async {
        final fertig = <HandgriffErgebnis>[], figuren = ['turm', 'bauer', 'springer-dunkel', 'dame', 'koenig'];
        final szene = {
          ...kettenSzene,
          if (schacht) 'bild': 'schacht',
          if (schacht) 'leute': [for (final (i, g) in (kettenSzene['leute']! as List).cast<Map<String, Object?>>().indexed) {...g, 'gruppe': false, 'figur': figuren[i]}],
        };
        await zeigeHandgriff(t, szene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
        await warte(t, 4);
        final z = t.state(find.byType(Menschenkette)) as dynamic, s = z.spiel as KettenSpiel, p = z.plan as Kettenplan, u = z.einheit as double;
        Offset an(int platz) => (p.platz(platz) - Offset(0, 12 * p.mass)) * u;
        for (var i = 0; i < 5; i++) {
          expect((Offset.zero & groesse).contains(an(i)), isTrue);
          await t.tapAt(an(i));
          await warte(t, 2);
          expect(find.text(s.glieder[s.folge[i]].wunsch), findsOneWidget);
        }
        expect(s.gefragt, hasLength(5));
        for (var i = 0; i < 5; i++) {
          if (s.folge[i] == i) continue;
          final g = await t.startGesture(an(s.folge.indexOf(i)));
          await warte(t, 1);
          await g.moveTo(an(i) + const Offset(3, 3));
          await warte(t, 3);
          await g.up();
          await warte(t, 5);
          expect(s.folge[i], i);
        }
        await t.tap(find.byKey(const Key('kette-anpacken')));
        for (var i = 0; i < 200 && !s.fertig; i++) {
          await t.pump(const Duration(milliseconds: 40));
        }
        await warte(t, 2);
        await t.tap(find.byKey(const Key('kette-fertig')));
        await warte(t, 2);
        expect(fertig.single.guete, 3);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 7));
      });
    }
  }

  testWidgets('Mit den Tasten geht es auch, und ohne Bewegung steht alles still', (t) async {
    await zeigeHandgriff(t, kettenSzene, groesse: const Size(1280, 720), ruhig: true);
    await warte(t, 4);
    final z = t.state(find.byType(Menschenkette)) as dynamic, s = z.spiel as KettenSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(s.gefragt, {s.folge.first});
    final erster = s.folge.first;
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 60 && s.sicht.indexOf(erster) < 2; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 10);
    expect(s.folge.indexOf(erster), 2);
    await warte(t, 80);
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
  });

  test('Jede Schachfigur und jeder Schatten lässt sich malen', () {
    final r = PictureRecorder(), c = Canvas(r);
    for (final f in Kettenbild.figurenArten) {
      Kettenbild.figur(c, f);
      Kettenbild.schatten(c, f, erste: true);
      expect(Kettenbild.hoehe(f), greaterThan(20));
    }
    r.endRecording().dispose();
  });
}
