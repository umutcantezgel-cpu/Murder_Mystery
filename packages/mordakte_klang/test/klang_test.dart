import 'dart:io';
import 'dart:typed_data';

import 'package:mordakte_klang/mordakte_klang.dart';
import 'package:mordakte_klang/musik.dart';
import 'package:test/test.dart';

const _ordner = '../../assets/klang';

/// Länge einer OGG-Datei in Sekunden (letzte Granulatposition, 44,1 kHz).
double _dauer(File f) {
  final b = f.readAsBytesSync();
  final d = ByteData.sublistView(b);
  for (var i = b.length - 14; i >= 0; i--) {
    if (b[i] == 0x4f && b[i + 1] == 0x67 && b[i + 2] == 0x67 && b[i + 3] == 0x53) return d.getUint64(i + 6, Endian.little) / musikRate;
  }
  throw FormatException('${f.path} ist kein OGG');
}

void main() {
  test('Jedes Geräusch ist kurz, übersteuert nicht und beginnt und endet ohne Knacken', () {
    for (final e in geraeuschNamen.entries) {
      for (var v = 1; v <= e.value; v++) {
        final b = geraeusch(e.key, v);
        expect(b.n / musikRate, lessThan(9), reason: '${e.key} $v');
        expect(b.spitze, inInclusiveRange(0.1, 0.9), reason: '${e.key} $v');
        expect(b.l.first.abs() + b.r.first.abs(), lessThan(0.01), reason: '${e.key} $v beginnt mit einem Knacken');
        expect(b.l.last.abs() + b.r.last.abs(), lessThan(0.01), reason: '${e.key} $v endet mit einem Knacken');
      }
    }
  });

  test('Gleicher Samen, gleicher Klang; andere Fassung, anderer Klang', () {
    expect(geraeusch('blatt', 1).l, geraeusch('blatt', 1).l);
    expect(geraeusch('blatt', 1).l, isNot(geraeusch('blatt', 2).l));
  });

  test('Alle Geräusche, Einsätze und Atmosphären sind gebacken, nichts liegt herum', () {
    // Stimmen und Einladungen backt eine eigene Werkstatt mit eigenem Verzeichnis, und was die Wachen rufen, steht in wachrufe.json.
    final da = {for (final f in Directory(_ordner).listSync(recursive: true).whereType<File>()) f.path.substring(_ordner.length + 1)}..removeWhere((d) => d.startsWith('stimme/') && !d.startsWith('stimme/schauplatz/') || d.startsWith('einladung/') || d == 'wachrufe.json');
    final soll = {
      for (final n in geraeuschNamen.keys) ...[for (final d in geraeuschDateien(n)) '$d.ogg'],
      for (final n in [...stereoAtmosphaeren.keys, ...stichKatalog.keys, ...klangQuellen.keys]) musikDatei(n),
      for (final n in [...szenenNamen, ...gaesteNamen]) musikDatei(n),
      for (final e in fernNamen.entries) ...[for (var v = 1; v <= e.value; v++) 'musik/fern_${e.key}$v.ogg'],
      for (final n in musikKatalog.keys) musikDatei('musik_$n'),
      for (final n in {...musikZweispurig, ...musikSchichten.keys}) for (final d in weitereSpuren(n, zweispurig: true)) musikDatei(d),
      // Aus Silben gesprochener Sätze geschnitten (werkstatt/gemurmel.py), nicht gerechnet.
      for (final n in const ['paar', 'frauen', 'maenner']) 'musik/quelle_gemurmel_$n.ogg',
      for (final n in liederMitWorten) ...[for (final s in liedSprachen) musikDatei('musik_${n}_$s')],
    };
    expect(da, soll);
  });

  test('Beide Spuren einer Akte sind auf die Probe gleich lang', () {
    for (final n in {...musikZweispurig, ...musikSchichten.keys}) {
      for (final d in weitereSpuren(n, zweispurig: true)) {
        expect(_dauer(File('$_ordner/${musikDatei(d)}')), _dauer(File('$_ordner/${musikDatei('musik_$n')}')), reason: d);
      }
    }
  });

  test('Das Ei braucht zweimal zwei Minuten, und das Tamtam schlägt genau einmal in der Minute', () {
    for (final n in const ['vier_minuten_ei', 'einmal_je_minute']) {
      expect(_dauer(File('$_ordner/${musikDatei('musik_$n')}')), closeTo(120, 0.01), reason: n);
    }
    final tamtam = musikKatalog['einmal_je_minute']!().stimmen.firstWhere((s) => s.name == 'tamtam').noten;
    expect([for (final n in tamtam) n.schlag], [0, 60]);
  });
}
