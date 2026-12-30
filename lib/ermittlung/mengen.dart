import '../game/scene/menge.dart';
import '../game/szenen_erweiterung.dart';

/// Viele Leute auf einmal, solange der Text von ihnen erzählt. Sie gehören zum Bild: Man spricht nicht mit ihnen, und sie
/// stehen dort, wo man selbst nicht hinläuft.
class Menschenmenge {
  Menschenmenge(this.id, {required this.wenn, required Iterable<(double x, double y)> plaetze, bool Function(int i)? fehlt})
      : leute = [
          for (final (i, (x, y)) in plaetze.indexed)
            if (!(fehlt?.call(i) ?? false)) Kleines('menge/$id/$i', 'menge', x, y, schritt: (i == plaetze.length - 1 ? Menge.junge : i % Menge.junge) + 0.0),
        ];

  final String id;
  final List<String> wenn;
  final List<Kleines> leute;
}

/// Kapitel → wer dort in Reihen sitzt.
final mengen = <String, List<Menschenmenge>>{
  'siegel_04': [
    // Sechzig Arbeiter in sechs geraden Reihen. Am Zahltag wird es nach und nach leerer.
    Menschenmenge('sechzig', wenn: const ['ereignis:e_arbeiter', '!ereignis:e_lohn'], plaetze: _sechzig),
    Menschenmenge('rest', wenn: const ['ereignis:e_lohn', '!ereignis:e_brunnen'], plaetze: _sechzig, fehlt: (i) => i < 20 || i * 7 % 5 < 2),
  ],
};

final _sechzig = Menge.reihen(31, -1.2, reihen: 6, je: 10).toList();
