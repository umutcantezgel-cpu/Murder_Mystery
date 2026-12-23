import 'dart:math' as math;

import 'figur_rig.dart';

/// Eine stehende oder gehende Figur, wie die Szene sie gerade zeigt.
typedef Stehende = ({String id, double x, double y, bool steht});

/// Wer beieinander steht, unterhält sich: Eine Person redet, die anderen sehen
/// zu ihr und nicken, manchmal lachen alle. Wer allein steht, blickt mal
/// hierhin, mal dorthin, statt starr in die Kamera.
///
/// Alles hängt nur von den Kennungen, der Uhr und dem Ort der Figuren ab, nie
/// vom Täterpfad oder Spielstand. Gesprochen wird nichts, es ist nur Leben.
class Gruppen {
  /// So nah stehen zwei Leute, die miteinander reden (Kacheln).
  static const nah = 2.3;

  /// Mehr Leute gehören nie zu einem Gespräch.
  static const groesste = 4;

  /// Blick in die Kamera, und wie weit sich eine Figur höchstens davon
  /// abwendet: Das Gesicht soll zu sehen bleiben.
  static const kamera = math.pi / 4, hoechstens = 1.2;

  final _je = <String, _Runde>{};
  final _ort = <String, Stehende>{};

  /// Teilt die Figuren neu ein. [verbunden] sagt, ob sich zwei sehen (gleicher
  /// Raum).
  void stelle(List<Stehende> figuren, bool Function(Stehende a, Stehende b) verbunden) {
    _je.clear();
    _ort
      ..clear()
      ..addEntries([for (final f in figuren) MapEntry(f.id, f)]);
    // Die Nächsten finden zuerst zueinander; eine Runde bleibt klein, damit in
    // einem vollen Saal mehrere Gespräche nebeneinander laufen.
    final paare = <({double weit, Stehende a, Stehende b})>[
      for (final a in figuren)
        for (final b in figuren)
          if (a.steht && b.steht && a.id.compareTo(b.id) < 0 && _weit(a, b) <= nah && verbunden(a, b)) (weit: _weit(a, b), a: a, b: b),
    ]..sort((p, q) {
        final w = p.weit.compareTo(q.weit);
        return w != 0 ? w : '${p.a.id}+${p.b.id}'.compareTo('${q.a.id}+${q.b.id}');
      });
    final bei = <String, List<String>>{};
    for (final p in paare) {
      final x = bei[p.a.id] ?? [p.a.id], y = bei[p.b.id] ?? [p.b.id];
      if (identical(x, y) || x.length + y.length > groesste) continue;
      final alle = [...x, ...y];
      for (final id in alle) {
        bei[id] = alle;
      }
    }
    for (final MapEntry(key: id, value: wer) in bei.entries) {
      _je[id] = _je[wer.firstWhere(_je.containsKey, orElse: () => id)] ?? _Runde([...wer]..sort());
    }
  }

  static double _weit(Stehende a, Stehende b) => math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  /// Steht [id] mit anderen zusammen?
  bool inRunde(String id) => _je.containsKey(id);

  /// Alle in der Runde von [id], auch [id] selbst.
  List<String> mitglieder(String id) => _je[id]?.wer ?? [id];

  /// Wohin [id] zur Zeit [zeit] schaut (Radiant auf der Karte).
  double blick(String id, double zeit) {
    final hier = _ort[id], runde = _je[id];
    if (hier == null) return kamera;
    if (runde == null) {
      final lang = 9.0 + fnv32(id) % 6;
      final k = ((zeit + fnv32(id) % 13) / lang).floor();
      return kamera + ((fnv32('blick:$id:$k') % 101) / 100 - 0.5) * 1.7;
    }
    // Zu der Person, die redet; wer selbst redet, zur Mitte der anderen.
    final redet = runde.stand(zeit).redet;
    var x = 0.0, y = 0.0, n = 0;
    for (final w in runde.wer) {
      final o = _ort[w];
      if (w == id || o == null || redet != null && redet != id && w != redet) continue;
      x += o.x;
      y += o.y;
      n++;
    }
    if (n == 0) return kamera;
    return _zurKamera(math.atan2(y / n - hier.y, x / n - hier.x));
  }

  /// Was [id] in der Runde gerade tut, wie weit es eingeblendet ist und seit
  /// wann; `null`, wenn niemand redet.
  (Taetigkeit, double, double)? plausch(String id, double zeit) {
    final runde = _je[id];
    if (runde == null) return null;
    final s = runde.stand(zeit);
    if (s.still) return null;
    final rein = math.min(1.0, math.min(s.tz, s.lang - s.tz) / 0.45);
    final grad = rein * rein * (3 - 2 * rein);
    final tat = s.redet == null ? Taetigkeit.lachen : s.redet == id ? Taetigkeit.reden : Taetigkeit.zuhoeren;
    // Nicht alle nicken im Gleichtakt.
    return (tat, grad, s.tz + (tat == Taetigkeit.reden ? 0 : fnv32(id) % 7 * 0.21));
  }

  static double _zurKamera(double w) {
    final d = math.atan2(math.sin(w - kamera), math.cos(w - kamera));
    return kamera + d.clamp(-hoechstens, hoechstens) * 0.8;
  }
}

class _Runde {
  _Runde(this.wer) : _name = wer.join('+');

  final List<String> wer;
  final String _name;

  late final double _lang = 4.2 + fnv32(_name) % 5 * 0.4;
  late final double _versatz = fnv32('versatz:$_name') % 29 * 1.0;

  /// Wer gerade redet (`null`: alle lachen) und wie lange schon.
  ({String? redet, bool still, double tz, double lang}) stand(double zeit) {
    final t = zeit + _versatz;
    final k = (t / _lang).floor();
    final h = fnv32('$_name:$k');
    final art = h % 9;
    return (
      redet: art == 6 ? null : wer[(h ~/ 9) % wer.length],
      still: art > 6,
      tz: t - k * _lang,
      lang: _lang,
    );
  }
}
