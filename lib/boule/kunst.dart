import 'dart:math' as math;

import 'regeln.dart';

/// Ein Kunststück von Emils Karten: So liegen die Kugeln, und das soll mit einem Wurf (oder zweien) geschehen.
/// Was gilt, steht in `ziel`; alles davon muss stimmen.
class Kunststueck {
  Kunststueck(this._j);
  final Map<String, Object?> _j;

  String get id => _j['id']! as String;
  String get name => _j['name']! as String;
  String get text => _j['text']! as String;

  /// Was Emil dazu auf die Rückseite geschrieben hat. Zu lesen, wenn es geschafft ist.
  String get rueck => _j['rueck']! as String;
  int get wuerfe => _j['wuerfe'] as int? ?? 1;
  Map<String, Object?> get _ziel => (_j['ziel']! as Map).cast();

  static List<double> _zahlen(Object? l) => [for (final n in l! as List) (n as num).toDouble()];

  late final List<double> sau = _zahlen(_j['sau']);
  late final List<(Seite, double, double)> kugeln = [
    for (final k in _j['kugeln']! as List) (Seite.values.byName((k as List).first as String), (k[1] as num).toDouble(), (k[2] as num).toDouble()),
  ];

  /// So hat Emil es gemacht: ein Wurf je Kugel, für den Hinweis nach einigen Versuchen.
  late final List<Wurfziel> loesung = [
    for (final w in _j['loesung']! as List) (art: Wurfart.values.byName((w as List).first as String), x: (w[1] as num).toDouble(), y: (w[2] as num).toDouble()),
  ];

  /// Die Stelle, an der die Kugel liegen soll: ein Kreidekreis auf dem Kies.
  ({double x, double y, double r})? get kreis => switch (_ziel['nah']) { null => null, final n => switch (_zahlen(n)) { [final x, final y, final r] => (x: x, y: y, r: r), _ => null } };

  static const erste = 100;

  /// Die Kugeln, um die es geht.
  Set<int> get gemeint => {
    for (final w in _ziel['weg'] as List? ?? const []) erste + ((w as List).first as int),
    if (_ziel['heran'] case final List h) erste + (h.first as int),
  };

  Boulewelt welt(Platz platz) => Boulewelt(platz, [
    Kugel(erste - 1, null, x: sau[0], y: sau[1]),
    for (final (i, (s, x, y)) in kugeln.indexed) Kugel(erste + i, s, x: x, y: y),
  ]);

  static double _weg(Kugel k, double x, double y) => math.sqrt((k.x - x) * (k.x - x) + (k.y - y) * (k.y - y));

  /// Liegt jetzt alles so, wie es soll? [wurf] ist die zuletzt geworfene Kugel, [gehoert], was dabei zusammenstieß.
  bool geschafft(Boulewelt w, Kugel wurf, Set<Stoss> gehoert) {
    final z = _ziel, s = w.sau!;
    Kugel nr(Object? i) => w.kugeln.firstWhere((k) => k.nr == erste + (i! as int));
    double gerollt(int i) => _weg(nr(i), kugeln[i].$2, kugeln[i].$3);
    if (z['punkte'] case final int n) {
      final st = w.stand;
      if (st == null || st.seite != Seite.ich || st.punkte < n) return false;
    }
    if (kreis case final k? when _weg(wurf, k.x, k.y) > k.r) return false;
    if (z['sauNah'] case final num r when wurf.bis(s) > r) return false;
    for (final e in z['weg'] as List? ?? const []) {
      if (gerollt((e as List).first as int) < (e[1] as num)) return false;
    }
    if (z['heran'] case [final int i, final num r] when nr(i).bis(s) > r) return false;
    if (z['still'] == true && ([for (var i = 0; i < kugeln.length; i++) gerollt(i)].any((d) => d > 0.03) || _weg(s, sau[0], sau[1]) > 0.03)) return false;
    if (z['bande'] == true && !gehoert.contains(Stoss.balken)) return false;
    return true;
  }
}
