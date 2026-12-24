import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/blitz.dart';
import 'package:mordakte/handgriffe/blitz.dart';
import 'package:mordakte/handgriffe/blitz_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

const _dt = 1 / 60;

/// Lässt den Abend laufen und drückt ab, sobald [wann] es sagt. Liefert die Sekunden.
double _spiele(BlitzSpiel s, bool Function() wann) {
  var t = 0.0;
  for (; !s.fertig && t < 600; t += _dt) {
    s.schritt(_dt);
    if (s.lade >= 1 && s.jetzt != null && wann()) s.loeseAus(ort: Offset.zero, trifft: s.stand(s.jetzt!, s.zeit).weg > 0.6);
  }
  return t;
}

bool _offen(BlitzSpiel s) => s.stand(s.jetzt!, s.zeit).gut && !s.fotos.containsKey(s.jetzt);

void main() {
  setUpAll(echteSchriften);

  test('In den Kapiteln steht auf jedem Bild etwas, und der Abend läuft vorwärts', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, Object?>>()) {
        final szene = r['szene'];
        if (szene is! Map || szene['handgriff'] != 'blitz') continue;
        n++;
        final s = BlitzSpiel(szene.cast<String, Object?>());
        expect(s.gesucht, inInclusiveRange(3, 6));
        for (final (i, g) in s.gaenge.indexed) {
          expect(g.text, isNotEmpty);
          expect(Directory('assets/klang').listSync().any((f) => f.path.contains('/gang_${g.schuhe}')), isTrue, reason: g.schuhe);
          if (i > 0) expect(g.uhr[0] * 60 + g.uhr[1], greaterThanOrEqualTo(s.gaenge[i - 1].uhr[0] * 60 + s.gaenge[i - 1].uhr[1]));
        }
      }
    }
    expect(n, greaterThan(0));
  });

  test('Wer wartet, bis die Tür aufgeht, ist in einer Runde fertig', () {
    final s = BlitzSpiel(blitzSzene);
    _spiele(s, () => _offen(s));
    expect((s.fertig, s.fotos.length), (false, 0), reason: 'Bei Licht passiert nichts');
    s.los();
    final t = _spiele(s, () => _offen(s));
    expect((s.fertig, s.runde, s.fehler, s.ergebnis.guete), (true, 0, 0, 3));
    expect(s.fotos.keys, [0, 1, 2, 4, 5]);
    expect(t, inInclusiveRange(40, 80));
  });

  test('Blindes Dauerblitzen reicht nicht für eine Runde, kommt aber irgendwann ans Ziel', () {
    final s = BlitzSpiel(blitzSzene)..los();
    _spiele(s, () => true);
    expect(s.fertig, isTrue);
    expect(s.fehler, greaterThan(6));
    expect(s.ergebnis.guete, 1);
  });

  test('Ein zu früher Blitz hält an, und wer nur vorbeikommt, zählt nie', () {
    final s = BlitzSpiel(blitzSzene)..los();
    while (s.stand(0, s.zeit).weg < 0.7) {
      s.schritt(_dt);
    }
    expect(s.loeseAus(ort: Offset.zero, trifft: true), Blitzbild.frueh);
    final t = s.zeit;
    for (var i = 0; i < 60; i++) {
      s.schritt(_dt);
    }
    expect(s.zeit, t);
    expect(s.loeseAus(ort: Offset.zero, trifft: true), Blitzbild.laedt);
    while (s.jetzt != 3 || s.stand(3, s.zeit).weg < 0.9) {
      s.schritt(_dt);
    }
    expect(s.loeseAus(ort: Offset.zero, trifft: true), Blitzbild.stoerer);
    expect(s.fotos, isEmpty);
  });

  test('In der nächsten Runde kommen nur noch die, die fehlen, und langsamer', () {
    final s = BlitzSpiel(blitzSzene)..los();
    while (s.runde == 0) {
      s.schritt(_dt);
      if (s.jetzt case final i? when i < 2 && s.lade >= 1 && _offen(s)) s.loeseAus(ort: Offset.zero, trifft: true);
    }
    expect(s.reihe, [2, 4, 5]);
    expect((s.zwischen, s.tempo < 1), (true, true));
  });

  test('Nach zwei Tipps drückt bei der nächsten Tür jemand anders ab', () {
    final s = BlitzSpiel(blitzSzene)..los();
    expect(s.tipp(), isFalse);
    expect(s.tipp(), isTrue);
    for (var i = 0; i < 3000 && s.fotos.isEmpty; i++) {
      s.schritt(_dt);
      if (s.jetztSelbst) s.loeseAus(ort: Offset.zero, trifft: true);
    }
    expect((s.fotos.keys.single, s.selbst), (0, false));
  });

  for (final (name, groesse, schrift, ruhig) in const [('Handy', Size(390, 844), 1.0, false), ('Handy quer, große Schrift', Size(844, 390), 1.3, false), ('PC, ohne Bewegung', Size(1600, 900), 1.0, true)]) {
    testWidgets('Mit dem Finger: Licht aus, warten, abdrücken ($name)', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, blitzSzene, groesse: groesse, schrift: schrift, ruhig: ruhig, onFertig: fertig.add);
      await warte(t, 4);
      final z = t.state(find.byType(Blitzkamera)) as dynamic, s = z.spiel as BlitzSpiel, p = z.plan as Blitzplan, u = z.einheit as double;
      await t.tapAt(p.tuer.center * u);
      await warte(t, 2);
      expect((s.dunkel, s.blitze), (false, 0));
      await t.tap(find.byKey(const Key('blitz-los')));
      await warte(t, 2);
      expect(p.trifftSuppe(p.suppe), isTrue);
      await t.tapAt(p.suppe * u);
      await warte(t, 1);
      expect(find.text('Suppe.'), findsOneWidget);
      for (var i = 0; i < 2600 && !s.geschafft; i++) {
        await t.pump(const Duration(milliseconds: 50));
        if (s.jetzt case final i? when s.lade >= 1 && _offen(s)) {
          final o = p.brust(s.stand(i, s.zeit)) * u;
          expect((Offset.zero & groesse).contains(o), isTrue);
          await t.tapAt(o);
          await t.pump(const Duration(milliseconds: 50));
          expect(s.fotos.keys.last, i);
          expect(find.text(s.gaenge[i].text), findsOneWidget);
        }
      }
      for (var i = 0; i < 200 && !s.fertig; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await warte(t, 2);
      expect((s.runde, s.fehler), (0, 1));
      await t.tap(find.byKey(const Key('blitz-fertig')));
      await warte(t, 2);
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 7));
    });
  }

  testWidgets('Mit den Tasten: Der Sucher wartet schon vor der Tür', (t) async {
    await zeigeHandgriff(t, blitzSzene, groesse: const Size(1280, 720));
    await warte(t, 4);
    final z = t.state(find.byType(Blitzkamera)) as dynamic, s = z.spiel as BlitzSpiel;
    await t.tap(find.byKey(const Key('blitz-los')));
    await warte(t, 1);
    for (var i = 0; i < 400 && !(s.jetzt == 0 && _offen(s)); i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 1);
    expect(s.fotos.keys, [0]);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 7));
  });
}
