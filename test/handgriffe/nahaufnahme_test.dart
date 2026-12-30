import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/untergrund.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/nahaufnahme.dart';
import 'package:mordakte/handgriffe/nahaufnahme_spiel.dart';
import 'package:mordakte/handgriffe/zustand.dart';

import 'probe.dart';
import 'szenen.dart';

const _flaeche = Size(57, 124), _frei = Rect.fromLTRB(2, 15, 55, 107);

NahaufnahmeSpiel spiel(Map<String, Object?> szene) => NahaufnahmeSpiel(szene)..vermesse(_flaeche, _frei);

SuchDing fund(NahaufnahmeSpiel s, String id) => s.funde.firstWhere((f) => f.id == id);

void main() {
  group('Regeln', () {
    test('Verdecktes findet man erst, wenn die Papiere weg sind', () {
      final s = spiel(schreibtischSzene), f = fund(s, 'halbes_blatt');
      expect(s.verdeckt(f), isTrue);
      expect(s.tippe(f.ort).folge, isNot(Tippfolge.fund));
      expect(s.druecke(f.ort), isTrue);
      s.bewege(f.ort + const Offset(28, 10));
      s.lasse();
      expect(s.verdeckt(f), isFalse);
      expect(s.tippe(f.ort).ding, f);
    });

    test('Winziges zeigt nur die Lupe, Weggewischtes nur das UV-Licht', () {
      final s = spiel(schreibtischSzene);
      for (final (id, w) in const [('haar', Suchwerkzeug.lupe), ('fingerabdruck', Suchwerkzeug.uv)]) {
        final f = fund(s, id);
        for (final v in Suchwerkzeug.values) {
          s.waehle(v);
          expect(s.tippe(f.ort).folge == Tippfolge.fund, v == w, reason: '$id mit $v');
        }
      }
    });

    test('Abdrücke treten im Streiflicht hervor und bleiben dann greifbar', () {
      final s = spiel(gartenSzene), f = fund(s, 'schuh');
      expect(s.werkzeug, Suchwerkzeug.lampe, reason: 'im Dunkeln hält man die Lampe');
      s.bewege(f.ort + const Offset(0, 60));
      expect(s.sichtbar(f), isFalse);
      s.bewege(f.ort + const Offset(0, 9));
      expect(s.sichtbar(f), isTrue);
      s.waehle(Suchwerkzeug.hand);
      expect(s.tippe(f.ort).ding, f, reason: 'die Lampe liegt noch da');
    });

    test('Ein Abdruck im Licht lässt sich ohne Umweg antippen, im Dunkeln erst beim zweiten Mal', () {
      for (final (weit, gleich) in const [(9.0, true), (60.0, false)]) {
        final s = spiel(gartenSzene), f = fund(s, 'schuh');
        // Die Lampe liegt schon da, bewegt wurde noch nichts.
        s.lampe = f.ort + Offset(0, weit);
        expect(s.tippe(f.ort).folge == Tippfolge.fund, gleich);
        // Spätestens jetzt steht sie genau darüber.
        expect(s.tippe(f.ort).ding, f);
      }
    });

    test('Unter Sand wird frei, was man wirklich gepinselt hat', () {
      final s = spiel(grabungSzene), f = fund(s, 'papyrus');
      s.waehle(Suchwerkzeug.pinsel);
      s.druecke(f.ort);
      expect(f.frei, lessThan(0.55));
      expect(s.sichtbar(f), isFalse);
      for (var y = -8.0; y <= 8; y += 4) {
        s.wische(f.ort + Offset(-10, y));
        s.wische(f.ort + Offset(10, y));
      }
      expect(f.frei, greaterThan(0.9));
      expect(s.tippe(f.ort).ding, f);
      expect(fund(s, 'scherbe').frei, 0);
    });

    test('Was unter dem Belag liegt, sieht auch die Lupe erst nach dem Pinsel, der Rest liegt obenauf', () {
      final s = NahaufnahmeSpiel({
        'handgriff': 'nahaufnahme',
        'belag': 'sand',
        'funde': [
          {'id': 'stempel', 'was': 'kratzer', 'x': 30, 'y': 40, 'sicht': 'lupe', 'unter': true},
          {'id': 'faden', 'was': 'faden', 'x': 70, 'y': 40, 'sicht': 'lupe'},
          {'id': 'karte', 'was': 'fahrkarte', 'x': 50, 'y': 80},
        ],
      })..vermesse(const Size(105, 59), const Rect.fromLTWH(2, 8, 101, 44));
      final [stempel, faden, karte] = s.funde;
      expect(s.sichtbar(karte), isTrue);
      s
        ..waehle(Suchwerkzeug.lupe)
        ..bewege(faden.ort);
      expect(s.sichtbar(faden), isTrue);
      s.bewege(stempel.ort);
      expect(s.sichtbar(stempel), isFalse);
      s
        ..waehle(Suchwerkzeug.pinsel)
        ..druecke(stempel.ort - const Offset(9, 0))
        ..wische(stempel.ort + const Offset(9, 0));
      expect(s.begraben(stempel), isFalse);
      s
        ..waehle(Suchwerkzeug.lupe)
        ..bewege(stempel.ort);
      expect(s.tippe(stempel.ort).ding, stempel);
    });

    test('Ohne Tipp volle Güte, Freiwilliges muss nicht sein', () {
      final s = spiel(schreibtischSzene);
      expect(s.ergebnis.guete, 0);
      for (final f in s.funde.where((f) => f.noetig)) {
        s.sichere(f);
      }
      expect(s.genug, isTrue);
      expect(s.alles, isFalse);
      expect(s.ergebnis.guete, 3);
      expect(s.ergebnis.gefunden, {'halbes_blatt', 'haar', 'fingerabdruck'});
      s.tipp();
      s.tipp();
      expect(s.tipps, 1, reason: 'zweimal dieselbe Spur ist ein Tipp');
      expect(s.ergebnis.guete, 2);
    });

    test('Beim Drehen des Geräts wandert alles mit', () {
      final s = spiel(schreibtischSzene), f = fund(s, 'halbes_blatt');
      s.vermesse(const Size(112, 63), const Rect.fromLTRB(1, 9, 111, 53));
      expect(s.verdeckt(f), isTrue);
      for (final d in [...s.funde, ...s.beiwerk]) {
        expect(s.frei.inflate(0.1).contains(d.ort), isTrue, reason: d.was);
      }
    });

    test('Streugut liegt nie auf einer Spur', () {
      final s = spiel(gartenSzene);
      expect(s.beiwerk.length, greaterThan(8));
      for (final f in s.funde) {
        for (final b in s.beiwerk.where((b) => b.samen > 300)) {
          expect((b.x - f.x).abs() >= 11 || (b.y - f.y).abs() >= 9, isTrue);
        }
      }
    });

    test('Jeder Gegenstand lässt sich malen', () {
      for (final e in fundstuecke.entries) {
        expect(e.value.breite, greaterThan(0), reason: e.key);
      }
    });
  });

  testWidgets('Mit dem Finger: Papiere weg, Blatt antippen, sichern', (t) async {
    HandgriffErgebnis? e;
    await zeigeHandgriff(t, schreibtischSzene, onFertig: (r) => e = r);
    expect(find.text('0 von 4'), findsOneWidget);
    await t.dragFrom(stelle(t, 34, 40), const Offset(150, 60));
    await t.pump();
    await t.tapAt(stelle(t, 34, 40));
    await warte(t);
    expect(find.text('Ein halbes Blatt'), findsOneWidget);
    await t.tap(find.text('Sichern'));
    await warte(t);
    expect(find.text('1 von 4'), findsOneWidget);
    await t.tap(find.text('Lupe'));
    await t.pump();
    await t.tapAt(stelle(t, 74, 22));
    await warte(t);
    await t.tap(find.text('Sichern'));
    await warte(t);
    await t.tap(find.text('UV-Licht'));
    await t.pump();
    await t.tapAt(stelle(t, 72, 74));
    await warte(t);
    await t.tap(find.text('Sichern'));
    await warte(t);
    await t.tap(find.text('Fertig'));
    expect(e!.gefunden, {'halbes_blatt', 'haar', 'fingerabdruck'});
    expect(e!.guete, 3);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Wer an einem Fund zieht oder ihn lange drückt, nimmt ihn auf', (t) async {
    await zeigeHandgriff(t, schreibtischSzene);
    await t.dragFrom(stelle(t, 34, 40), const Offset(150, 60));
    await t.pump();
    await t.dragFrom(stelle(t, 34, 40), const Offset(-60, 40));
    await warte(t);
    expect(find.text('Ein halbes Blatt'), findsOneWidget);
    await t.pumpWidget(const SizedBox());

    await zeigeHandgriff(t, schreibtischSzene, schluessel: const ValueKey('lang'));
    await t.dragFrom(stelle(t, 34, 40), const Offset(150, 60));
    await t.pump();
    final finger = await t.startGesture(stelle(t, 34, 40));
    await t.pump(const Duration(milliseconds: 900));
    await finger.up(timeStamp: const Duration(seconds: 2));
    await warte(t);
    expect(find.text('Ein halbes Blatt'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Nur mit Tasten: lenken, greifen, sichern, zurück', (t) async {
    var zurueck = false;
    await zeigeHandgriff(t, const {
      'handgriff': 'nahaufnahme',
      'titel': 'Boden',
      'auftrag': 'Heb den Ring auf.',
      'grund': 'dielen',
      'funde': [
        {'id': 'ring', 'was': 'ring', 'x': 50, 'y': 60, 'name': 'Ein Ring', 'text': ''},
        {'id': 'muenze', 'was': 'muenze', 'x': 10, 'y': 10, 'name': 'Eine Münze', 'text': ''},
      ],
    }, onZurueck: () => zurueck = true, groesse: const Size(1280, 720));
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t);
    expect(find.text('Ein Ring'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t);
    expect(find.text('1 von 2'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(zurueck, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Fadenkreuz: Neben einer Kleinigkeit losgelassen, rückt es auf sie, und man kommt wieder weg', (t) async {
    await zeigeHandgriff(t, const {
      'handgriff': 'nahaufnahme',
      'titel': 'Boden',
      'auftrag': 'Heb die Münze auf.',
      'grund': 'dielen',
      'funde': [
        {'id': 'muenze', 'was': 'muenze', 'x': 60, 'y': 55, 'gross': 0.7, 'name': 'Eine Münze', 'text': ''},
        {'id': 'ring', 'was': 'ring', 'x': 10, 'y': 10, 'name': 'Ein Ring', 'text': ''},
      ],
    }, groesse: const Size(1280, 720));
    final z = t.state<HandgriffZustand>(find.byType(Nahaufnahme));
    // Bis kurz vor die Münze, nicht darauf.
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    var vorher = z.zeiger;
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (z.raste(z.zeiger) case final Offset o when z.zeiger.dx < o.dx) break;
      vorher = z.zeiger;
    }
    final ziel = z.raste(z.zeiger)!;
    expect((ziel - vorher).distance, greaterThan(2));
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect((z.zeiger - ziel).distance, lessThan(0.05));
    // Ein kurzer Schritt weg bleibt weg.
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 30));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect((z.zeiger - ziel).distance, greaterThan(1));
    await t.pumpWidget(const SizedBox());
  });

  test('Im Regal steht alles auf einem Brett, auch nach dem Verschieben', () {
    final s = NahaufnahmeSpiel({
      'handgriff': 'nahaufnahme',
      'titel': 'Regal',
      'grund': 'regal',
      'funde': [
        {'id': 'zettel', 'was': 'zettel', 'x': 40, 'y': 40, 'name': 'Zettel', 'text': 'Unter dem Glas.'},
      ],
      'dinge': [
        {'was': 'einmachglas', 'lose': true, 'ueber': 'zettel', 'gross': 1.4},
      ],
    });
    const f = Size(105, 59);
    s.vermesse(f, const Rect.fromLTWH(2, 8, 101, 42));
    final bretter = [for (final a in Untergrund.borde) a * f.height];
    double unten(SuchDing d) => d.ort.dy + d.halbeHoehe;
    expect(unten(s.funde.single), closeTo(bretter[1], 0.5));
    final glas = s.decken.single;
    expect(unten(glas), closeTo(bretter[1], 0.5));
    expect(s.verdeckt(s.funde.single), isTrue);
    // Zur Seite und etwas hoch: Es fällt auf dasselbe Brett zurück, der Zettel liegt frei.
    expect(s.druecke(glas.ort), isTrue);
    s.bewege(glas.ort + const Offset(40, -4));
    s.lasse();
    expect(unten(glas), closeTo(bretter[1], 0.5));
    expect(s.verdeckt(s.funde.single), isFalse);
  });

  test('Im Schrank hängen Mäntel an der Stange, der Fund liegt darunter auf dem Boden', () {
    for (final f in const [Size(105, 59), Size(60, 130)]) {
      final s = NahaufnahmeSpiel({
        'handgriff': 'nahaufnahme',
        'titel': 'Schrank',
        'grund': 'schrank',
        'funde': [
          {'id': 'buendel', 'was': 'buendel', 'x': 40, 'y': 60, 'name': 'Bündel', 'text': 'Papier.'},
        ],
        'dinge': [
          {'was': 'pelzmantel', 'lose': true, 'ueber': 'buendel'},
        ],
      });
      s.vermesse(f, Rect.fromLTWH(2, f.height * 0.14, f.width - 4, f.height * 0.7));
      final fund = s.funde.single, mantel = s.decken.single;
      expect(fund.ort.dy + fund.halbeHoehe, closeTo(f.height * Untergrund.schrankboden, 0.5));
      expect(s.verdeckt(fund), isTrue, reason: '$f');
      final hoehe = mantel.ort.dy;
      expect(s.druecke(mantel.ort), isTrue);
      s.bewege(mantel.ort + const Offset(30, 12));
      s.lasse();
      expect(mantel.ort.dy, hoehe, reason: 'Er gleitet auf der Stange.');
      expect(s.verdeckt(fund), isFalse, reason: '$f');
    }
  });
}
