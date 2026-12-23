import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/nahaufnahme_spiel.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

import 'szenen.dart';

const _flaeche = Size(57, 124), _frei = Rect.fromLTRB(2, 15, 55, 107);

NahaufnahmeSpiel spiel(Map<String, Object?> szene) => NahaufnahmeSpiel(szene)..vermesse(_flaeche, _frei);

SuchDing fund(NahaufnahmeSpiel s, String id) => s.funde.firstWhere((f) => f.id == id);

Future<void> zeige(WidgetTester t, Map<String, Object?> szene, {ValueChanged<HandgriffErgebnis>? onFertig, VoidCallback? onZurueck, Size groesse = const Size(390, 844)}) async {
  t.view.physicalSize = groesse;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildMordakteTheme(),
    locale: const Locale('de'),
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    home: Scaffold(body: HandgriffSzene(szene: szene, onFertig: onFertig ?? (_) {}, onZurueck: onZurueck ?? () {})),
  ));
  await t.pump(const Duration(milliseconds: 50));
}

/// Punkt in Hundertsteln der freien Fläche.
Offset stelle(WidgetTester t, double x, double y) {
  final s = t.view.physicalSize;
  return Offset(16 + (s.width - 32) * x / 100, 104 + (s.height - 104 - 112) * y / 100);
}

Future<void> warte(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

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
    await zeige(t, schreibtischSzene, onFertig: (r) => e = r);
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

  testWidgets('Nur mit Tasten: lenken, greifen, sichern, zurück', (t) async {
    var zurueck = false;
    await zeige(t, const {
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
}
