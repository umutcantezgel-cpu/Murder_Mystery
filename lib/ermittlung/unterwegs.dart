import 'dart:math' as math;
import 'dart:ui' show Offset;

/// Wer nach einem Ereignis gerade zu seinem neuen Platz geht. Früher stand er im nächsten Bild einfach dort.
class Unterwegs {
  final Map<String, ({Offset wo, List<Offset> weg, double tempo, bool fort})> _wege = {};

  bool get leer => _wege.isEmpty;
  Iterable<String> get wer => _wege.keys;

  /// Wo jemand eben ist; `null`, wenn er nicht geht.
  Offset? ort(String person) => _wege[person]?.wo;

  /// Verlässt gerade das Bild und gehört danach nicht mehr dazu.
  Iterable<String> get gehenFort => [for (final e in _wege.entries) if (e.value.fort) e.key];

  /// [weg] beginnt, wo die Person steht. Ein langer Weg geht schneller: Niemand wartet länger als ein paar Sekunden.
  void gehe(String person, List<Offset> weg, {bool fort = false}) {
    if (weg.length < 2) return;
    _wege[person] = (wo: weg.first, weg: weg.sublist(1), tempo: math.max(_tempo, laenge(weg) / _hoechstens), fort: fort);
  }

  static const _tempo = 2.2, _hoechstens = 4.5;

  static double laenge(List<Offset> weg) => [for (var i = 1; i < weg.length; i++) (weg[i] - weg[i - 1]).distance].fold(0, (a, b) => a + b);

  /// Höchstens [lang] Kacheln von [weg], vom Anfang oder vom Ende.
  static List<Offset> stueck(List<Offset> weg, double lang, {bool vonHinten = false}) {
    if (laenge(weg) <= lang + 4) return weg;
    final seite = vonHinten ? weg.reversed.toList() : weg;
    var bis = 1, weit = 0.0;
    while (bis < seite.length && weit < lang) {
      weit += (seite[bis] - seite[bis - 1]).distance;
      bis++;
    }
    final aus = seite.sublist(0, bis);
    return vonHinten ? aus.reversed.toList() : aus;
  }

  void zuEnde([String? person]) => person == null ? _wege.clear() : _wege.remove(person);

  /// Ein Stück weiter; `true`, wenn jemand angekommen ist.
  bool schritt(double sekunden) {
    var da = false;
    for (final MapEntry(key: p, value: w) in _wege.entries.toList()) {
      var wo = w.wo, weg = w.weg, rest = sekunden * w.tempo;
      while (rest > 0 && weg.isNotEmpty) {
        final hin = weg.first - wo, weit = hin.distance;
        if (weit > rest) {
          wo += hin / weit * rest;
          break;
        }
        wo = weg.first;
        weg = weg.sublist(1);
        rest -= weit;
      }
      if (weg.isEmpty) {
        _wege.remove(p);
        da = true;
      } else {
        _wege[p] = (wo: wo, weg: weg, tempo: w.tempo, fort: w.fort);
      }
    }
    return da;
  }
}
