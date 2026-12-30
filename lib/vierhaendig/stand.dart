/// Was man zu zweit gefunden hat: je Kapitel die Antwort, die darunter steht, oder minus eins, wo keine gefragt war.
class Handstand {
  Handstand(this._j, this._merke);
  final Map<String, Object?> _j;
  final void Function(Map<String, Object?> stand) _merke;

  /// So viele Kapitel hat die lange Geschichte, und jedes hat eine Stelle.
  static const alle = 105;

  bool gefunden(String kapitel) => _j.containsKey(kapitel);
  int? antwort(String kapitel) => switch (_j[kapitel]) { final int a when a >= 0 => a, _ => null };
  Iterable<String> get kapitel => _j.keys;
  int get zahl => _j.length;

  /// Wer noch einmal vorbeikommt, darf es sich anders überlegen; ohne neue Antwort bleibt die alte stehen.
  void finde(String kapitel, int? antwort) {
    if (_j.containsKey(kapitel) && (antwort == null || _j[kapitel] == antwort)) return;
    _merke({..._j, kapitel: antwort ?? -1});
  }
}
