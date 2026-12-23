import 'dart:math' as math;

import '../game/scene/figure_painter.dart' show fnv32;
import 'auftrag.dart';

/// Leute, die an diesem Tag auch unterwegs sind. Wer wohin geht, hängt nur von
/// der Kennung ab: Bei jedem Versuch sind es dieselben.
abstract final class Passanten {
  static const _maentel = ['#6b5a48', '#4a5568', '#7a4a42', '#58606a', '#8a7a5c', '#5c4a66', '#3f5a5c', '#7c6a70', '#94643c', '#39424e'];
  static const _haut = ['#e8c2a4', '#d8a882', '#b98563', '#8e5e40', '#f0cdb4', '#6e4630'];
  static const _haare = ['#2a1d14', '#5a3b1e', '#151214', '#8a5a2e', '#b8a27a', '#cfcac2'];
  static const _statur = ['normal', 'slim', 'broad', 'tall', 'small', 'normal'];
  static const _haende = ['tuete', 'korb', 'aktentasche', 'buecher', 'paket', 'blumen'];

  /// Orte, an denen man eine Weile steht, und was man dort tut.
  static const _bleiben = {'markt_west': 'umsehen', 'markt_ost': 'umsehen', 'halt': 'uhr', 'brunnen': 'reden', 'teich': 'umsehen', 'kai_mitte': 'umsehen', 'park_tor': 'zeitung'};

  static List<Strassenperson> erzeuge(String saat, {required int anzahl, required bool regen, required Iterable<String> orte}) {
    final r = math.Random(fnv32(saat));
    T aus<T>(List<T> l) => l[r.nextInt(l.length)];
    final alle = [for (final o in orte) if (!o.startsWith('im_') && !o.startsWith('tuer_')) o]..sort();
    final tueren = [for (final o in orte) if (o.startsWith('tuer_')) o]..sort();
    return [
      for (var i = 0; i < anzahl; i++)
        () {
          final frau = r.nextBool();
          final weg = <Map<String, Object?>>[];
          final n = 4 + r.nextInt(3);
          for (var k = 0; k < n; k++) {
            // Hin und wieder geht jemand hinein und kommt eine Weile nicht wieder.
            if (tueren.isNotEmpty && r.nextInt(4) == 0) {
              weg.add({'ort': aus(tueren), 'drin': 8.0 + r.nextInt(20)});
              continue;
            }
            final o = aus(alle), tut = _bleiben[o];
            weg.add({'ort': o, if (tut != null && r.nextInt(3) > 0) ...{'pause': 4.0 + r.nextInt(9), 'tut': tut}});
          }
          return Strassenperson({
            'id': 'passant_$i',
            'name': '',
            'look': {
              'coat': aus(_maentel),
              'skin': aus(_haut),
              'hair': aus(_haare),
              'build': aus(_statur),
              'hat': frau ? aus(const ['none', 'none', 'bun', 'beret', 'kopftuch']) : aus(const ['none', 'none', 'cap', 'fedora', 'none']),
              'outfit': frau && r.nextInt(3) == 0 ? 'dress' : 'suit',
              'gender': frau ? 'w' : 'm',
            },
            'start': aus(alle),
            'weg': weg,
            'kreis': true,
            'tempo': 1.0 + r.nextDouble() * 0.5,
            if (regen && r.nextInt(3) > 0) 'traegt': 'schirm' else if (r.nextInt(3) == 0) 'traegt': aus(_haende),
          });
        }(),
    ];
  }
}
