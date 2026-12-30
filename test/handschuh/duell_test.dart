// Die Regeln eines Duells, der Handschuh als Wort und was davon im Spielstand bleibt.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/monokel.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/handschuh/duell.dart';
import 'package:mordakte/handschuh/stand.dart';
import 'package:mordakte/handschuh/waffe.dart';
import 'package:mordakte/meta/meta_store.dart';

const mira = Fechter('Mira', Loadout(coat: 2, hat: 'beret', gesicht: Gesicht(weich: true, haar: 4, frisur: 'zopf', brille: true)));
const ole = Fechter('Ole Übermut', Loadout(coat: 1, hat: 'none', gesicht: Gesicht(haut: 5, haar: 0, frisur: 'locken', bart: 2, schal: false)));

Duell neu() => const Duell(nummer: 123456789, a: mira, spitze: 7);

/// Eine Runde, in der [sieger] gewinnt. `null` ist unentschieden.
Duell runde(Duell d, Waffe w, int? sieger) {
  final x = switch (sieger) { null => (4000, 4000), 0 => (4000, 7000), _ => (7000, 4000) }, saat = 77 + w.index;
  final offen = d.waehle(w, saat), erster = offen.dran!;
  expect(erster, Duell.eroeffnet(d.runden.length));
  return offen.schlage(erster, erster == 0 ? x.$1 : x.$2).schlage(1 - erster, erster == 0 ? x.$2 : x.$1);
}

void main() {
  test('Reihum aussuchen, und wer nicht mehr einzuholen ist, hat gewonnen', () {
    var d = neu();
    expect((d.dran, d.braucht, d.vorbei), (0, true, false));
    d = d.waehle(Waffe.lampe, 5);
    expect((d.dran, d.braucht), (0, false));
    d = d.schlage(0, 3100);
    expect((d.dran, d.braucht, d.vorbei), (1, false, false));
    d = d.schlage(1, 9000);
    expect((d.siege(0), d.siege(1), d.dran, d.braucht), (1, 0, 1, true));
    d = runde(runde(d, Waffe.etui, 0), Waffe.lampe, 0);
    expect((d.vorbei, d.sieger, d.dran, d.runden.length), (true, 0, null, 3));

    // Zwei Siege und zwei Unentschieden: Einer Runde ist das nicht mehr zu nehmen.
    d = runde(runde(runde(neu(), Waffe.lampe, 1), Waffe.etui, null), Waffe.lampe, 1);
    expect(d.vorbei, isFalse);
    d = runde(d, Waffe.etui, null);
    expect((d.vorbei, d.sieger), (true, 1));

    // Alles gleich: fünf Finger, kein Sieger.
    d = neu();
    for (var i = 0; i < 5; i++) {
      expect(d.vorbei, isFalse);
      d = runde(d, i.isEven ? Waffe.lampe : Waffe.etui, null);
    }
    expect((d.vorbei, d.sieger), (true, null));
  });

  test('Wer wegläuft, verliert die Runde', () {
    const r = Duellrunde(Waffe.uhr, 9);
    expect(r.mit(0, Duellrunde.weg).mit(1, -9000).sieger, 1);
    expect(r.mit(0, 50).mit(1, Duellrunde.weg).sieger, 0);
    expect(r.mit(0, Duellrunde.weg).mit(1, Duellrunde.weg).sieger, isNull);
    expect(r.mit(0, -300).mit(1, 200).sieger, 1);
    expect(r.mit(0, Duellrunde.weg).punkte(0), 0);
  });

  test('Der Handschuh übersteht die Reise als Adresse', () {
    final z = math.Random(4);
    var d = neu(), laengster = 0;
    void hinUndHer() {
      final code = d.code, wieder = Duell.lies(code);
      laengster = math.max(laengster, code.length);
      expect(code, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
      expect(Duell.codeIn('Klatsch! https://mordakte.example/#/handschuh?h=$code\nBis gleich'), code);
      expect(Duell.codeIn('  $code '), code);
      expect((wieder.nummer, wieder.spitze, wieder.a.name, wieder.b?.name, wieder.stand), (d.nummer, d.spitze, 'Mira', d.b?.name, d.stand));
      expect(wieder.a.look.toJson(), d.a.look.toJson());
      expect(wieder.b?.look.toJson(), d.b?.look.toJson());
      for (final (i, r) in d.runden.indexed) {
        expect((wieder.runden[i].waffe, wieder.runden[i].saat, wieder.runden[i].werte), (r.waffe, r.saat, r.werte));
      }
      expect(wieder.code, code);
    }

    hinUndHer();
    d = d.mit(b: ole);
    hinUndHer();
    for (final w in [Waffe.monokel, Waffe.uhr, Waffe.torte, Waffe.glocke, Waffe.sanduhr]) {
      final saat = Waffe.neueSaat(z);
      d = d.waehle(w, saat);
      hinUndHer();
      for (var i = 0; i < 2; i++) {
        d = d.schlage(d.dran ?? 1, w == Waffe.torte && i == 1 ? Duellrunde.weg : w.ausgedacht(saat, z.nextInt(100), z));
        hinUndHer();
      }
      if (d.vorbei) break;
    }
    expect(laengster, lessThan(200));
  });

  test('Was unterwegs verloren geht, fällt auf', () {
    final code = neu().code;
    for (final kaputt in ['', 'abc', code.substring(0, code.length - 2), '${code.substring(0, 8)}x${code.substring(9)}', 'ö$code']) {
      expect(() => Duell.lies(kaputt), throwsA(isA<Fehlpost>()), reason: kaputt);
    }
    expect(Duell.codeIn('Kommst du heute?'), isNull);
  });

  test('Der Fechtclub spielt so gut, wie er soll', () {
    final z = math.Random(11);
    for (final w in Waffe.values) {
      for (var i = 0; i < 40; i++) {
        final saat = Waffe.neueSaat(z), soll = i * 100 ~/ 39, x = w.ausgedacht(saat, soll, z);
        expect(w.punkte(x, saat), closeTo(soll, w == Waffe.sanduhr ? 8 : (w == Waffe.glocke ? 14 : 5)), reason: '$w $soll $x');
        switch (w) {
          case Waffe.torte:
            expect(Torte.gueltig(x), isTrue);
          case Waffe.monokel:
            expect(Monokel.gueltig(x), isTrue);
          case Waffe.glocke:
            expect(Klingelsturm.gueltig(x), isTrue);
          default:
        }
      }
      // Besser gespielt heißt nie weiter daneben.
      final saat = Waffe.neueSaat(z);
      expect(w.daneben(w.ausgedacht(saat, 95, z), saat), lessThan(w.daneben(w.ausgedacht(saat, 30, z), saat)), reason: '$w');
    }
  });

  test('Der Spielstand merkt sich Duelle, alte Rechnungen und den Club', () {
    Map<String, Object?> j = {};
    Handschuhstand stand() => Handschuhstand(j, (neu) => j = neu);
    final offen = neu().mit(b: ole).waehle(Waffe.lampe, 3).schlage(0, 3000);
    stand().leg(Hausduell(duell: offen, ich: 1), jetzt: DateTime(2026, 5, 1));
    expect((stand().duelle.single.dran, stand().wartend, stand().fertig), (true, 1, 0));

    var d = offen.schlage(1, 2600);
    for (final w in [Waffe.etui, Waffe.uhr]) {
      d = runde(d, w, 1);
    }
    stand().leg(Hausduell(duell: d, ich: 1), jetzt: DateTime(2026, 5, 2));
    // Noch einmal abgelegt zählt nicht doppelt.
    stand().leg(stand().duelle.single.mit(geworfen: true), jetzt: DateTime(2026, 5, 3));
    expect((stand().fertig, stand().gewonnen, stand().freunde, stand().wartend), (1, 1, 1, 0));
    expect(stand().feinde, [('Mira', (siege: 1, pleiten: 0, remis: 0))]);

    stand().leg(Hausduell(duell: Duell(nummer: 5, a: ole, b: mira, runden: d.runden), ich: 1, gegner: 'zwist', staerke: 2), jetzt: DateTime(2026, 5, 4));
    stand().leg(Hausduell(duell: Duell(nummer: 6, a: ole, b: mira, runden: d.runden), ich: 1, gegner: 'zwist'), jetzt: DateTime(2026, 5, 5));
    expect((stand().besiegt('zwist'), stand().clubsterne, stand().freunde, stand().fertig), (2, 2, 1, 3));

    for (var i = 0; i < 60; i++) {
      stand().leg(Hausduell(duell: Duell(nummer: 100 + i, a: ole), ich: 0), jetzt: DateTime(2026, 6, 1, 0, i));
    }
    expect(stand().duelle.length, Handschuhstand.platz);
    expect(stand().duelle.first.duell.nummer, 159);
    stand().wegwerfen(159);
    expect(stand().duell(159), isNull);
    for (var i = 0; i < 30; i++) {
      stand().merkeGesagt(i);
    }
    stand().merkeGesagt(10);
    expect((stand().gesagt.length, stand().gesagt.last, stand().gesagt.first), (24, 10, 6));
  });
}
