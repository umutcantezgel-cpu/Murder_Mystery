// Sucht für jeden Abend eine Stelle im Film, an der man einen Schnitt gut sieht, und zwei Stücke, die nicht passen:
//   FOLGE=3 flutter test --no-pub tool/bild/stummfilm_schnitt_test.dart   (ohne FOLGE alle Abende)
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/abend.dart';
import 'package:mordakte/stummfilm/filmbild.dart';

const _bilder = 16, _fehlt = 3;

double _anders(Uint8List x, Uint8List y) {
  var n = 0;
  for (var i = 0; i < x.length; i += 4) {
    if ((x[i] - y[i]).abs() + (x[i + 1] - y[i + 1]).abs() + (x[i + 2] - y[i + 2]).abs() > 90) n++;
  }
  return n / (x.length / 4) * 100;
}

void main() {
  final folge = int.tryParse(Platform.environment['FOLGE'] ?? '');
  testWidgets('Schnitte', (t) async {
    await t.runAsync(() async {
      for (var nr = folge ?? 1; nr <= (folge ?? 12); nr++) {
        final a = Abend.lies(nr, File('content/stummfilm/${'$nr'.padLeft(2, '0')}.txt').readAsStringSync());
        final funde = <(double, String)>[];
        for (final (i, sz) in a.film.indexed) {
          final f = Filmbild(sz, schaerfe: 0.4), bilder = <Uint8List>[];
          for (var b = 0; b < sz.laenge - 3; b++) {
            final rec = ui.PictureRecorder(), c = ui.Canvas(rec)..scale(0.4);
            f.male(c, b.toDouble());
            bilder.add((await (await rec.endRecording().toImage(160, 120)).toByteData())!.buffer.asUint8List());
          }
          final n = bilder.length, schritt = [for (var b = 1; b < n; b++) _anders(bilder[b - 1], bilder[b])];
          for (var ab = 3; ab + _bilder < n; ab++) {
            for (var s = 5; s <= 9; s++) {
              final vor = ab + s - 1, nach = vor + _fehlt + 1, naht = _anders(bilder[vor], bilder[nach]);
              if (naht < 7) continue;
              var sonst = 0.0;
              for (var k = 1; k < _bilder; k++) {
                if (k < s || k > s + _fehlt) sonst = math.max(sonst, schritt[ab + k - 1]);
              }
              final gut = schritt[vor] + schritt[nach - 1];
              if (naht < sonst * 1.7) continue;
              // Zwei Stücke aus derselben Szene, die ähnlich aussehen und trotzdem springen.
              final falsche = <(double, String, int)>[];
              for (var k = 2; k + _fehlt < n - 3; k += 2) {
                if ((k - vor - 1).abs() < 5) continue;
                falsche.add((_anders(bilder[vor], bilder[k]) + _anders(bilder[k + _fehlt - 1], bilder[nach]), 'falsch ${i + 1} $k', k));
              }
              falsche.sort((x, y) => x.$1.compareTo(y.$1));
              final taugt = falsche.where((x) => x.$1 > math.max(gut * 1.7, 14)).toList();
              if (taugt.length < 2) continue;
              final zweites = taugt.firstWhere((x) => (x.$3 - taugt.first.$3).abs() >= 6, orElse: () => taugt[1]);
              funde.add((naht / math.max(sonst, 2) * math.min(1, naht / 12), 'leuchttisch ${i + 1} $ab 1 $_bilder $s $_fehlt\n${taugt.first.$2}\n${zweites.$2}   // Naht ${naht.toStringAsFixed(1)} sonst ${sonst.toStringAsFixed(1)} passt ${gut.toStringAsFixed(1)} falsch ${taugt.first.$1.toStringAsFixed(1)} ${zweites.$1.toStringAsFixed(1)}'));
            }
          }
        }
        funde.sort((x, y) => y.$1.compareTo(x.$1));
        final gezeigt = <String>{};
        // ignore: avoid_print
        print('--- Abend $nr: ${funde.length}');
        for (final f in funde) {
          if (gezeigt.length < 3 && gezeigt.add(f.$2.split(' ')[1])) print(f.$2); // ignore: avoid_print
        }
      }
    });
  });
}
