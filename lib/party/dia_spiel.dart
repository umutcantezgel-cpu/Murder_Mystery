import 'package:mordakte_core/mordakte_core.dart';

/// Was eine Person in einem Bild aus der Spielwelt tut.
class DiaRolle {
  /// Steht schon da.
  const DiaRolle.steht(this.tut, {this.traegt, this.zu, this.geht, this.tempo = 1.7}) : herein = false, ab = 0;

  /// Kommt aus der Nähe ins Bild gegangen.
  const DiaRolle.kommt(this.tut, {this.traegt, this.zu, this.geht, this.tempo = 1.7, this.ab = 0}) : herein = true;

  final bool herein;

  /// Sekunde, in der sie losgeht.
  final double ab;

  /// Kacheln je Sekunde. Wer schleicht, geht mit 1.1.
  final double tempo;

  /// Was sie an ihrem Platz tut, reihum: Namen aus `Taetigkeit`, dazu [bueckt]; leer für nichts.
  final List<String> tut;

  /// Was sie in der Hand hat (Name aus `Last`).
  final String? traegt;

  /// Die Person, die sie ansieht, [moebel] oder leer für die Kamera. Ohne Angabe die andere Person im Bild,
  /// allein das nächste Möbelstück.
  final String? zu;

  /// Sekunde, in der sie wieder geht.
  final double? geht;

  static const bueckt = 'bueckt', moebel = 'moebel';
}

/// Ein Bild mit Regie: Wer kommt, wen sieht er an, was tut er? Wer in [spiel] fehlt,
/// bekommt eine Rolle nach der Lage: Allein kommt man, sieht sich um und greift nach etwas. Zu zweit
/// kommt die erste Person, und beide reden. Nach der Tat bückt sich, wer steht, und geht dann.
class SpielDia extends Dia {
  const SpielDia({required super.baustein, required super.kamera, super.figuren, super.liegt, super.stimmung, this.spiel = const {}});

  final Map<String, DiaRolle> spiel;

  DiaRolle rolle(String person) => spiel[person] ?? switch (figuren.indexOf(person)) {
        _ when liegt.contains(person) => const DiaRolle.steht([]),
        _ when liegt.isNotEmpty => const DiaRolle.steht([DiaRolle.bueckt, 'umsehen'], geht: 7),
        0 when figuren.length == 1 => const DiaRolle.kommt(['geben', 'umsehen']),
        0 => const DiaRolle.kommt(['reden', 'zuhoeren']),
        final i => plausch(i),
      };

  /// Wer in einer Runde dabeisteht: hört zu, lacht oder sagt auch etwas.
  static DiaRolle plausch(int platz) => switch (platz % 3) {
        1 => const DiaRolle.steht(['zuhoeren', 'reden']),
        2 => const DiaRolle.steht(['lachen', 'zuhoeren']),
        _ => const DiaRolle.steht(['zuhoeren', 'zuhoeren', 'lachen']),
      };
}
