import 'handgriff.dart';

/// Ein Schotstek: Er verbindet ein dickes Tau mit einem dünnen, und das dünne
/// macht die ganze Arbeit. Das Ende läuft einen festen Weg, aber an jeder der
/// sieben Kreuzungen entscheidet man, ob es drüber oder drunter liegt.
class KnotenSpiel {
  KnotenSpiel(Map<String, Object?> szene)
      : spruch = szene.worte('spruch'),
        fehler = {for (final f in szene.liste('fehler')) f.text('id'): f.text('text')},
        geruettelt = szene.ganz('zuege', 3);

  /// Drei Zeilen, die sagen, wie es geht: eine je [gruppen].
  final List<String> spruch;

  /// Was schiefgeht, je Gruppe.
  final Map<String, String> fehler;

  /// Wie oft man festziehen muss.
  final int geruettelt;

  /// Durch den Teich, um die Bäume, unter sich selbst: welche Kreuzungen dazugehören.
  static const gruppen = {'teich': [0, 1], 'baeume': [2, 3], 'selbst': [4, 5, 6]};

  /// Wahr: Das dünne Ende liegt unten.
  static const loesung = [true, false, true, true, false, true, false];

  final List<bool> unter = List.filled(loesung.length, false);

  /// Ist das Ende ganz durchgeführt, und wie oft wurde schon gezogen?
  bool gefuehrt = false;
  int zuege = 0;

  bool get fertig => zuege >= geruettelt;

  /// Andersherum ist es derselbe Knoten, nur im Spiegel, und er hält genauso.
  List<bool> get _ziel {
    final daneben = [for (var i = 0; i < unter.length; i++) if (unter[i] != loesung[i]) i].length;
    return daneben * 2 > unter.length ? [for (final x in loesung) !x] : loesung;
  }

  /// Die erste Kreuzung, die nicht stimmt.
  int? get falsch {
    final z = _ziel;
    for (var i = 0; i < unter.length; i++) {
      if (unter[i] != z[i]) return i;
    }
    return null;
  }

  static String gruppe(int kreuzung) => gruppen.entries.firstWhere((g) => g.value.contains(kreuzung)).key;

  void kippe(int i) {
    if (zuege == 0) unter[i] = !unter[i];
  }

  void zieh() => zuege++;

  /// Geführt, die Kreuzungen als Zahl, die Züge.
  List<int> get stand => [gefuehrt ? 1 : 0, [for (final (i, u) in unter.indexed) u ? 1 << i : 0].fold(0, (a, b) => a | b), zuege];
  void uebernimm(Object? v) {
    if (v is! List || v.length != 3 || v.any((x) => x is! num)) return;
    final [g, bits, z] = [for (final x in v) (x as num).toInt()];
    if (bits < 0 || bits >= 1 << unter.length || z < 0 || z > geruettelt) return;
    gefuehrt = g == 1;
    for (var i = 0; i < unter.length; i++) {
      unter[i] = bits & (1 << i) != 0;
    }
    zuege = gefuehrt && falsch == null ? z : 0;
  }
}
