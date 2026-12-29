// „Gesucht!“ ohne Oberfläche: Begriffe, Regeln, Spielstand und das Nicken.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geraet/schwerkraft.dart';
import 'package:mordakte/gesucht/spiel.dart';
import 'package:mordakte/gesucht/stand.dart';
import 'package:mordakte/gesucht/stirn.dart';
import 'package:mordakte/gesucht/teile.dart';

import 'gesucht_hilfe.dart';

void main() {
  final v = gesuchtvorrat();

  Gesuchtspiel spiel({List<int> banden = const [0, 1], int durchgaenge = 2, bool auftraege = true, Set<int> Function(String)? kennt, int saat = 1}) =>
      Gesuchtspiel(vorrat: v, banden: banden, durchgaenge: durchgaenge, faecher: v.faecher, mitAuftraegen: auftraege, kennt: kennt ?? (_) => const {}, zufall: math.Random(saat));
  Beute beute(Gesuchtspiel s, int richtige, {int? auftrag}) => Beute(bande: s.amZug, fach: s.angebot.first, treffer: [for (var i = 0; i < richtige + 1; i++) (nr: i, richtig: i < richtige)], auftrag: auftrag);

  test('Beide Sprachen haben dieselben Schubladen, jede mit eigenem Zeichen', () {
    final en = gesuchtvorrat('en');
    expect([for (final f in v.faecher) f.begriffe.length], [for (final f in en.faecher) f.begriffe.length]);
    expect({for (final f in v.faecher) fachbild(f.id).bild}, hasLength(v.faecher.length));
    expect(v.auftraege, hasLength(en.auftraege.length));
  });

  test('Die Banden wechseln sich ab, jede ist gleich oft dran', () {
    final s = spiel(banden: [3, 1, 5], durchgaenge: 2);
    final reihe = <int>[];
    while (!s.vorbei) {
      reihe.add(s.amZug);
      expect(s.angebot.toSet(), hasLength(Gesuchtspiel.auswahl), reason: 'Drei verschiedene zur Wahl');
      s.trageEin(beute(s, 1));
    }
    expect(reihe, [0, 1, 2, 0, 1, 2]);
  });

  test('Mit Sonderauftrag zählt jeder Treffer doppelt, bei Gleichstand gewinnen mehrere', () {
    final s = spiel(durchgaenge: 1);
    s.trageEin(beute(s, 3, auftrag: 0));
    s.trageEin(beute(s, 6));
    expect([s.punkte(0), s.punkte(1)], [6, 6]);
    expect(s.sieger, [0, 1]);
    expect(s.richtige(0), 3);
  });

  test('Geredet wird nur, wo man reden darf: sonst kein Sonderauftrag', () {
    final s = spiel();
    for (final f in v.faecher) {
      expect(s.geht(f), !{'vormachen', 'geraeusche', 'mienen'}.contains(f.id), reason: f.id);
    }
    expect(spiel(auftraege: false).auftrag, isNull);
  });

  test('Zuerst kommt, was hier noch niemand auf der Stirn hatte', () {
    final f = v.faecher.first, bekannt = {for (var i = 0; i < 50; i++) i}, s = spiel(kennt: (_) => bekannt);
    expect(s.stapel(f).take(10).toSet().intersection(bekannt), isEmpty);
    s.trageEin(Beute(bande: 0, fach: f, treffer: const [(nr: 55, richtig: true)]));
    expect(s.stapel(f).last, 55, reason: 'Heute schon dran gewesen');
    expect(s.stapel(f).toSet(), hasLength(f.begriffe.length));
  });

  test('Der Spielstand merkt sich Bestleistung je Dauer und fängt eine leere Schublade von vorn an', () {
    var j = <String, Object?>{};
    Gesuchtstand stand() => Gesuchtstand(j, (neu) => j = neu);
    final f = v.faecher.first;
    stand().merkeRunde(Beute(bande: 0, fach: f, treffer: const [(nr: 1, richtig: true), (nr: 2, richtig: true)]), 60);
    stand().merkeRunde(Beute(bande: 0, fach: f, treffer: const [(nr: 3, richtig: true)]), 60);
    expect(stand().bestes(f.id, 60), 2);
    expect(stand().bestes(f.id, 90), isNull);
    expect(stand().gesehen(f.id), {1, 2, 3});
    stand().merkeRunde(Beute(bande: 0, fach: f, treffer: [for (var i = 0; i < f.begriffe.length; i++) (nr: i, richtig: false)]), 60);
    expect(stand().gesehen(f.id), isEmpty);
    stand().merkeEnde('2026-12-29');
    stand().merkeEnde('2026-12-29');
    expect((stand().spiele, stand().sterne), (2, 3));
  });

  group('Nicken', () {
    List<Wink> winke(Stirnlage l, List<(Oben, int)> wie) => [
      for (final (oben, mal) in wie)
        for (var i = 0; i < mal; i++) ?l.messung(oben),
    ];

    test('Nicken ist richtig, Kopf in den Nacken heißt weiter, je Bewegung einmal', () {
      final l = Stirnlage();
      expect(winke(l, [(Handy.aufrecht, 20), (Handy.boden, 40), (Handy.aufrecht, 20), (Handy.decke, 40), (Handy.aufrecht, 20)]), [Wink.richtig, Wink.weiter]);
    });

    test('Wer nicht erst wieder geradeaus sieht, sagt nichts Neues', () {
      final l = Stirnlage();
      expect(winke(l, [(Handy.aufrecht, 20), (Handy.boden, 20), ((x: 0.85, y: 0.0, z: -0.5), 20), (Handy.boden, 20)]), [Wink.richtig]);
    });

    test('Vom Tisch an die Stirn ist noch kein Wink, ein Wackler auch nicht', () {
      final l = Stirnlage();
      expect(winke(l, [((x: 0.0, y: 0.0, z: 1.0), 30), (Handy.hand, 30), (Handy.aufrecht, 20), (Handy.boden, 2), (Handy.aufrecht, 20)]), isEmpty);
    });

    test('Die Schrift steht für die anderen gerade, wie herum man das Handy auch hält', () {
      final l = Stirnlage();
      for (final (oben, drehung) in const [((x: 1.0, y: 0.0, z: 0.0), 1), ((x: -1.0, y: 0.0, z: 0.0), 3), ((x: 0.0, y: 1.0, z: 0.0), 0), ((x: 0.0, y: -1.0, z: 0.0), 2)]) {
        winke(l, [(oben, 10)]);
        expect(l.drehung, drehung);
      }
    });
  });
}
