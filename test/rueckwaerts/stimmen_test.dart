// Oma, die Nachbarn und die Zeitung reden wirklich. Wer an `content/rueckwaerts/vorrat.json` einen Satz ändert, muss ihn neu
// aufnehmen (`werkstatt/stimme.py rueckwaerts`), sonst bleibt er still.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/pinsel.dart' show gaeste;
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/aufgaben/foto.dart';
import 'package:mordakte/rueckwaerts/gespann.dart';
import 'package:mordakte/rueckwaerts/leute.dart';
import 'package:mordakte/rueckwaerts/vorrat.dart';
import 'package:mordakte/rueckwaerts/werkstatt.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import 'mitspieler.dart';

void main() {
  for (final s in ['de', 'en']) {
    final ordner = 'assets/klang/stimme/${s == 'de' ? '' : 'en/'}';
    Kapitelstimme band(String n) => Kapitelstimme.aus(n, File('$ordner$n/zeilen.band').readAsBytesSync());
    final v = Nachtvorrat(jsonDecode(File('content/rueckwaerts/vorrat.json').readAsStringSync()) as Map<String, Object?>, s);

    test('Jede Nacht wird erzählt, auch die gewürfelten ($s)', () {
      final b = band('rueckwaerts'), oma = <String>{...v.ruhe}, bote = <String>{};
      final plaene = [
        for (var i = 0; i < Nachtvorrat.naechte; i++) v.nacht(i, 5),
        for (var i = 0; i < 400; i++) ...[v.tag(DateTime(2026, 12, 1 + i)), v.frei(i * 71, i % 4)],
        for (final art in Art.values)
          for (var i = 0; i < 20; i++) Nachtvorrat.uebung(art, 1, i),
      ];
      for (final p in plaene) {
        final a = v.auftrag(p);
        oma.addAll([...a.vor, a.da, ...a.warum, a.foto, a.mann, for (final x in a.stationen) x.text].where((x) => x.isNotEmpty));
        bote.addAll(a.morgen);
      }
      expect(oma.length, greaterThan(200));
      expect([for (final t in oma) if (!b.hat('oma', t)) t], isEmpty);
      expect([for (final t in bote) if (!b.hat('bote', t)) t], isEmpty);
      b.dispose();
    });

    test('Wer aufwacht oder ans Telefon geht, hat eine Stimme ($s)', () {
      final b = band('rueckwaerts_haus');
      final wach = [for (final w in v.wach) ...[w.frage, for (final a in w.antworten) a.dann]];
      expect([for (var i = 0; i < wirte.length; i++) for (final t in wach) if (!b.hat('wirt$i', t)) (i, t)], isEmpty);
      for (var i = 0; i < Nachtvorrat.naechte; i++) {
        final p = v.nacht(i, 5), a = v.auftrag(p);
        if (!a.stationen.any((x) => x.art == Art.telefon)) continue;
        final wirt = 'wirt${wirte.indexOf(a.gesicht)}';
        expect([for (final f in v.gespraech(p.kennung, 5).fragen) if (!b.hat(wirt, f.frage)) f.frage], isEmpty, reason: a.titel);
      }
      b.dispose();
    });

    test('Was Oma ins Funkgerät ruft, ist aufgenommen ($s)', () {
      final b = band('rueckwaerts'), gesagt = <String>{};
      for (final art in Art.values) {
        for (var saat = 0; saat < 24; saat++) {
          gesagt.addAll(_funkt(v, art, 900 + saat * 41, saat % 4, saat ~/ 4 % 2));
        }
      }
      for (final was in ['los', 'geschafft', 'wach']) {
        gesagt.addAll(_jeder(v, was));
      }
      expect(gesagt.length, greaterThan(100));
      expect([for (final t in gesagt) if (!b.hat('oma', t)) t], isEmpty);
      b.dispose();
    });
  }
}

class _Der implements math.Random {
  _Der(this.n);
  final int n;
  @override
  int nextInt(int max) => n % max;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

Iterable<String> _jeder(Nachtvorrat v, String satz, [Map<String, String> mit = const {}]) => {for (var i = 0; i < 6; i++) v.satz(satz, mit, _Der(i))}.where((x) => x.isNotEmpty);

/// Was sie in einem Zimmer alles sagt, während ein Mensch die andere Hälfte spielt.
Set<String> _funkt(Nachtvorrat v, Art art, int saat, int stufe, int rolle) {
  final a = baueAufgabe(art, saat, stufe, () => v.gespraech('n${saat % Nachtvorrat.naechte}', saat)), gesagt = <String>{};
  late final Gespann g;
  late final Kopf mensch;
  g = Gespann(
    aufgabe: a,
    rolle: rolle,
    onTu: (r, was) {
      if (was.first != 'laut' && a.darf(r, was)) a.tu(r, was);
    },
    onSag: (satz, mit) => gesagt.addAll(_jeder(v, satz, mit)),
    onRuf: (r) {
      gesagt.add(g.posten.rufworte(r) ?? v.ruf(r));
      mensch.gerufen(r);
    },
    onKlang: (_, _) {},
    look: const [LookDef(), LookDef()],
    wirt: gaeste.first,
  );
  mensch = g.posten is FotoPosten ? Fotomensch(g.posten as FotoPosten, saat) : baueKopf(g.posten, saat + 1);
  for (var t = 0.0; !a.fertig && t < 400; t += 1 / 60) {
    g.vergeht(1 / 60);
    mensch.vergeht(1 / 60);
  }
  return gesagt;
}
