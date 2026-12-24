// Was man sieht, kann man auch nehmen: Dinge der Nahaufnahme zählen mit ihrer wirklichen Form.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/umriss.dart';
import 'package:mordakte/handgriffe/bild/umrisse.g.dart';
import 'package:mordakte/handgriffe/nahaufnahme_spiel.dart';

import 'umriss_hilfe.dart';

void main() {
  test('Ein Harkenstiel quer über dem Goldenen Spaten versteckt ihn nicht', () {
    final akte = (jsonDecode(File('content/handgriffe/abendfrieden.json').readAsStringSync()) as Map)['stellen'] as Map;
    final szene = ((akte['e2_3_spaten'] as List).first as Map).cast<String, Object?>();
    final s = NahaufnahmeSpiel(szene)..vermesse(const Size(105, 59), const Rect.fromLTWH(2, 8, 101, 46));
    final spaten = s.funde.single;
    expect(s.verdeckt(spaten), isTrue, reason: 'Am Anfang liegen Säcke darauf');
    for (final sack in s.decken.where((d) => d.was == 'sack').toList()) {
      expect(s.druecke(sack.ort), isTrue);
      s.bewege(Offset(sack.ort.dx < 52 ? 6 : 99, 56));
      s.lasse();
    }
    expect(s.decken.where((d) => d.was == 'harke'), hasLength(2));
    expect(s.verdeckt(spaten), isFalse);
    // Ein Tipp auf das goldene Blatt nimmt ihn auf.
    final c = Offset.fromDirection(spaten.dreh, spaten.halbeBreite * 0.7);
    expect(s.tippe(spaten.ort + c).ding, spaten);
  });

  test('Neben dem Stiel greift man ins Leere, am Stiel fasst man zu', () {
    final s = NahaufnahmeSpiel({
      'titel': 'Probe',
      'auftrag': 'Nur eine Harke.',
      'grund': 'stein',
      'funde': [
        {'id': 'ring', 'was': 'ring', 'x': 90, 'y': 90, 'name': 'Ring', 'text': 'Er glänzt.'},
      ],
      'dinge': [
        {'was': 'harke', 'lose': true, 'x': 50, 'y': 50, 'dreh': 0, 'gross': 1.4},
      ],
    })..vermesse(const Size(105, 59), const Rect.fromLTWH(2, 8, 101, 46));
    final harke = s.decken.single;
    expect(harke.trifft(harke.ort - const Offset(10, 0)), isTrue);
    expect(harke.trifft(harke.ort - const Offset(10, 6)), isFalse);
    expect(s.druecke(harke.ort - const Offset(10, 6)), isFalse);
    expect(s.druecke(harke.ort - const Offset(10, 2)), isTrue, reason: 'ein dünner Stiel ist auch knapp daneben greifbar');
  });

  testWidgets('Die Umrisse passen zu den Zeichnungen', (t) async {
    await t.runAsync(() async {
      for (final was in fundstuecke.keys) {
        final neu = await misstUmriss(was), alt = umrisse[was];
        final wer = '$was: „flutter test tool/bild/umrisse_test.dart“ misst neu';
        // Knapp an der Grenze zum vollen Rechteck darf es kippen.
        if (neu == null || alt == null) {
          final da = neu ?? alt;
          if (da != null) expect(_voll(da), greaterThan(Umriss.seite * Umriss.seite * 0.66), reason: wer);
          continue;
        }
        var anders = 0;
        for (var i = 0; i < Umriss.seite; i++) {
          anders += _bits(int.parse(neu.substring(i * 4, i * 4 + 4), radix: 16) ^ int.parse(alt.substring(i * 4, i * 4 + 4), radix: 16));
        }
        expect(anders, lessThan(20), reason: wer);
      }
    });
  });
}

int _bits(int n) => n.toRadixString(2).split('').where((z) => z == '1').length;
int _voll(String felder) => [for (var i = 0; i < Umriss.seite; i++) _bits(int.parse(felder.substring(i * 4, i * 4 + 4), radix: 16))].fold(0, (a, b) => a + b);
