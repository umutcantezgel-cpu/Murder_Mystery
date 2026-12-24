import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Blatt, das in Streifen vorliegt. Zwei, die zusammengehören, haben dieselbe Kante, und wer sie aneinanderlegt, hört es.
/// In der Szene stehen die Zeilen richtig, gemischt wird hier. Verbundenes bleibt verbunden.
class StreifenSpiel extends ChangeNotifier {
  StreifenSpiel(this.szene) {
    zeilen = szene.worte('zeilen');
    gespiegelt = szene.ja('spiegel');
    heikel = szene.ja('heikel');
    final n = zeilen.length, f = mischeFest(n, szene.text('id'));
    // Am Anfang liegt nichts schon richtig untereinander.
    for (var runde = 0; runde < n; runde++) {
      for (var i = 0; i + 1 < n; i++) {
        if (f[i + 1] == f[i] + 1) f.insert(i, f.removeAt(i + 1));
      }
    }
    gruppen = [
      for (final i in f) [i],
    ];
    if (gespiegelt) verkehrt.addAll(f);
  }

  final Map<String, Object?> szene;
  late final List<String> zeilen;

  /// Die Streifen liegen mit der falschen Seite oben, und ob sie brechen, wenn man sie reißt.
  late final bool gespiegelt, heikel;

  /// Von oben nach unten, was schon zusammenhängt.
  late final List<List<int>> gruppen;

  /// Was noch in Spiegelschrift daliegt.
  final verkehrt = <int>{};

  int? _hand, _platz;

  /// Zwei Streifen, die ein Tipp hervorhebt.
  (int, int)? gezeigt;
  int fehler = 0, tipps = 0, vergeblich = 0;

  bool get geschafft => gruppen.length == 1 && verkehrt.isEmpty;

  /// Die Ordnung, wie man sie gerade sieht: Die Gruppe in der Hand rückt schon an ihren Platz.
  List<List<int>> get sicht => switch ((_hand, _platz)) {
    (final h?, final p?) => _mit(h, p),
    _ => gruppen,
  };

  List<List<int>> _mit(int von, int nach) {
    final l = [...gruppen], g = l.removeAt(von);
    return l..insert(nach.clamp(0, l.length), g);
  }

  int gruppeVon(int streifen) => gruppen.indexWhere((g) => g.contains(streifen));

  /// Dreht einen Streifen um. Wahr, wenn er jetzt lesbar ist.
  bool wende(int streifen) {
    if (!gespiegelt || geschafft) return false;
    final lesbar = verkehrt.remove(streifen);
    if (!lesbar && gruppen[gruppeVon(streifen)].length == 1) verkehrt.add(streifen);
    notifyListeners();
    return lesbar;
  }

  /// Die Gruppe [g] schwebt über [platz]. Wahr, wenn die anderen dafür rücken.
  bool halte(int g, int platz) {
    final p = platz.clamp(0, gruppen.length - 1);
    if (_hand == g && _platz == p) return false;
    _hand = g;
    _platz = p;
    notifyListeners();
    return true;
  }

  void lasse() {
    _hand = _platz = null;
    notifyListeners();
  }

  bool _passt(List<int> oben, List<int> unten) => oben.last + 1 == unten.first && !verkehrt.contains(oben.last) && !verkehrt.contains(unten.first);

  /// Losgelassen. Zurück kommen die Nähte, die dabei zugegangen sind: jeweils der Streifen darüber.
  List<int> lege() {
    final h = _hand, p = _platz;
    _hand = _platz = null;
    if (h == null || p == null) return const [];
    final neu = _mit(h, p), rueckt = p != h;
    gruppen
      ..clear()
      ..addAll(neu);
    final naehte = fuege();
    if (rueckt && naehte.isEmpty) vergeblich++;
    notifyListeners();
    return naehte;
  }

  /// Schließt, was passt und nebeneinanderliegt.
  List<int> fuege() {
    final naehte = <int>[];
    for (var i = 0; i + 1 < gruppen.length;) {
      if (_passt(gruppen[i], gruppen[i + 1])) {
        naehte.add(gruppen[i].last);
        gruppen[i] = [...gruppen[i], ...gruppen.removeAt(i + 1)];
      } else {
        i++;
      }
    }
    if (naehte.isNotEmpty) {
      vergeblich = 0;
      gezeigt = null;
      notifyListeners();
    }
    return naehte;
  }

  /// Zu schnell gezogen: Es bricht ein Stück ab, und man fängt von vorn an.
  void bricht() {
    fehler++;
    lasse();
  }

  /// Zwei, die zusammengehören. Liegt noch etwas verkehrt herum, wird das zuerst umgedreht.
  (int, int)? tipp() {
    if (geschafft) return null;
    tipps++;
    if (gruppen.length == 1) {
      verkehrt.clear();
      notifyListeners();
      return null;
    }
    final oben = gruppen.map((g) => g.last).where((i) => i + 1 < zeilen.length).reduce((a, b) => a < b ? a : b);
    verkehrt
      ..remove(oben)
      ..remove(oben + 1);
    gezeigt = (oben, oben + 1);
    notifyListeners();
    return gezeigt;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps * 2 + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 4 ? 2 : 1));
  }
}
