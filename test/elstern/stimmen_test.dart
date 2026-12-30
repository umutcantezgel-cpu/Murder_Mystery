// Was in den Elstern laut gesagt wird. Wer an `tool/elstern/` oder an den Sätzen in den ARB-Dateien etwas ändert, muss es
// neu aufnehmen (`werkstatt/stimme.py elstern`), sonst bleibt es da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/bande.dart';
import 'package:mordakte/elstern/jagd.dart';
import 'package:mordakte/elstern/netz.dart';
import 'package:mordakte/elstern/notizen.dart';
import 'package:mordakte/elstern/steckbrief.dart';
import 'package:mordakte/elstern/vorrat.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';

void main() {
  for (final s in ['de', 'en']) {
    test('Zentrale, Zeugen, Bande und Erzähler haben ihre Stimmen ($s)', () async {
      Kapitelstimme band(String name) => Kapitelstimme.aus(name, File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}$name/zeilen.band').readAsBytesSync());
      final haupt = band('elstern'), zeugen = band('elstern_zeugen'), l = await L.delegate.load(Locale(s));
      final v = Elsternvorrat(jsonDecode(File('content/elstern/vorrat.json').readAsStringSync()) as Map<String, Object?>, s);

      final weichsel = [
        l.els_gruss_neu, l.els_gruss_ende, l.els_verpasst_text, l.els_halt_wartet, l.els_halt_kommt, l.els_halt_bremst,
        for (final g in [l.els_gruss_0, l.els_gruss_1, l.els_gruss_2, l.els_gruss_3]) l.els_gruss(g),
        for (final a in ['zentrale schlecht', 'telegramm ja', 'telegramm nein']) ...v.reden(a),
        for (final x in v.staedte.values)
          for (var n = 0; n < 4; n++) ...[v.rede('zentrale start', n, {'beute': x.beute.name, 'stadt': x.name}), v.rede('zentrale gut', n, {'stadt': x.name})],
      ];
      final erzaehlt = [
        for (final b in v.geschichte) ...b.absaetze,
        for (final b in v.abteil) ...[b.text, for (final w in b.wahl) w.text],
        l.els_halt_vorbei, l.els_halt_steht, v.rede('zu', 0),
      ];
      expect([for (final t in weichsel) if (!haupt.hat('weichsel', t)) t], isEmpty);
      expect([for (final t in erzaehlt) if (!haupt.hat(null, t)) t], isEmpty);
      expect([for (final e in v.bande) for (final t in [e.gestaendnis, ...v.reden('erwischt')]) if (!haupt.hat(elsternstimme(e), t)) (e.name, t)], isEmpty);
      expect([for (final w in ['reisende', 'reisender']) for (final t in v.reden('daneben')) if (!haupt.hat(w, t)) (w, t)], isEmpty);

      final notizen = [
        for (final MapEntry(key: id, value: x) in v.staedte.entries)
          for (var n = 0; n < x.fakten.length; n++) Notiz(Notizart.satz, id, wort: id, a: n, b: n),
        for (final z in Zeichen.values)
          for (var w = 0; w < z.werte.length; w++)
            for (var n = 0; n < 3; n++) Notiz(Notizart.zeichen, 'wien', a: z.index, b: w, c: n),
        for (var r = 0; r < 8; r++)
          for (var h = 1; h <= 30; h++) Notiz(Notizart.richtung, 'wien', a: r, b: h % 2, c: h),
        for (var n = 0; n < 12; n++) ...[Notiz(Notizart.niemand, 'wien', a: n), Notiz(Notizart.eben, 'wien', a: n)],
      ];
      for (final (wer, weiblich) in [('zeugin', true), ('zeuge', false)]) {
        final alle = {
          for (final n in notizen) ...notizstimme(l, v, n),
          for (final o in Ortsart.values)
            for (var n = 0; n < 2; n++) v.zeuge(o, n, weiblich: weiblich).gruss,
          ...v.reden('ertappt'),
        };
        expect(alle.length, greaterThan(350));
        expect([for (final t in alle) if (!zeugen.hat(wer, t)) t], isEmpty, reason: wer);
      }
      haupt.dispose();
      zeugen.dispose();
    });
  }
}
