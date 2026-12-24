import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'frage_spiel.dart';
import 'handgriff.dart';

/// Ein Satz, der drüben fällt.
class Wandsatz {
  Wandsatz(this.nr, Map<String, Object?> s, this.ort, this.ziel, this.dauer)
      : wer = s.text('wer'),
        name = s.text('name'),
        text = s.text('text'),
        wichtig = s.ja('wichtig'),
        lautstaerke = s.zahl('laut', 1).clamp(0.4, 1.6),
        stoerung = s.text('stoerung'),
        worte = s.text('text').split(RegExp(r'\s+'));

  final int nr;
  final String wer, name, text, stoerung;
  final bool wichtig;

  /// Wer flüstert, ist nur ganz nah zu verstehen.
  final double lautstaerke;
  final List<String> worte;

  /// Wo die Person zu Beginn und am Ende des Satzes steht, 0 bis 1.
  final (double, double) ort, ziel;

  /// Sekunden.
  final double dauer;

  /// Mitte des Worts [i] als Anteil am Satz: Lange Wörter dauern länger.
  double wann(int i) {
    double gewicht(String w) => w.length + 2.5;
    final alle = worte.fold(0.0, (a, w) => a + gewicht(w));
    var vor = 0.0;
    for (var k = 0; k < i; k++) {
      vor += gewicht(worte[k]);
    }
    return (vor + gewicht(worte[i]) / 2) / alle;
  }
}

enum WandPhase { bereit, lauschen, frage, geschafft }

/// Regeln an der Wand: Nebenan wird geredet, und wer redet, geht dabei umher.
/// Mit dem Glas am Ohr folgt man der Stimme. Jedes Wort versteht man nur, wenn
/// man im richtigen Augenblick nah genug war. Was wichtig ist und nicht
/// ankam, sagen sie noch einmal: Leute wiederholen sich, wenn sie streiten.
class WandSpiel extends ChangeNotifier {
  WandSpiel(this.szene, {required Duration Function(String wer, String text) dauer}) {
    final z = MaterialZufall(samenAus(szene.text('id', 'wand')));
    // Wer nichts anderes dazu schreibt, bleibt in der Nähe seines letzten Platzes und geht ein wenig umher.
    final orte = <String, (double, double)>{};
    double nah(double x, double um) => (x + z.zwischen(-um, um)).clamp(0.08, 0.92);
    (double, double) punkt(Object? roh, (double, double) sonst) => roh is List && roh.length == 2 && roh.every((e) => e is num) ? ((roh[0] as num).toDouble().clamp(0.0, 1.0), (roh[1] as num).toDouble().clamp(0.0, 1.0)) : sonst;
    saetze = [
      for (final (i, s) in szene.liste('gespraech').indexed)
        () {
          final wer = s.text('wer'), alt = orte[wer] ?? (z.zwischen(0.12, 0.88), z.zwischen(0.2, 0.8));
          final ab = punkt(s['wo'], alt), bis = punkt(s['bis'], (nah(ab.$1, 0.3), nah(ab.$2, 0.2)));
          orte[wer] = bis;
          return Wandsatz(i, s, ab, bis, dauer(wer, s.text('text')).inMilliseconds / 1000);
        }(),
    ];
    glas = saetze.isEmpty ? (0.5, 0.5) : (1 - saetze.first.ort.$1, 0.5);
    frage = SchlussFrage(szene);
    _reihe = [for (final s in saetze) s.nr];
  }

  final Map<String, Object?> szene;
  late final List<Wandsatz> saetze;
  late final SchlussFrage frage;

  /// Wo das Glas an der Wand sitzt, 0 bis 1.
  late (double, double) glas;

  WandPhase phase = WandPhase.bereit;

  /// Was noch gesagt wird, der erste Eintrag gerade jetzt.
  late List<int> _reihe;

  /// Sekunden im laufenden Satz; darunter null, solange Pause ist.
  double stelle = -pause;
  int runde = 1, tipps = 0;

  /// Verstandene Wörter: Satz → Nummern.
  final Map<int, Set<int>> verstanden = {};
  bool tippAn = false;

  static const pause = 0.8;

  /// So viel eines wichtigen Satzes muss man verstanden haben.
  static const genug = 0.7;

  Wandsatz? get satz => _reihe.isEmpty ? null : saetze[_reihe.first];
  bool get redet => phase == WandPhase.lauschen && stelle >= 0;

  /// Wo die Stimme gerade ist, 0 bis 1. In der Pause geht sie zum nächsten Platz.
  (double, double) get stimme {
    final s = satz;
    if (s == null) return (0.5, 0.5);
    final k = (stelle / s.dauer).clamp(0.0, 1.0);
    return (s.ort.$1 + (s.ziel.$1 - s.ort.$1) * k, s.ort.$2 + (s.ziel.$2 - s.ort.$2) * k);
  }

  /// Abstand zwischen Glas und Stimme; die Wand ist doppelt so breit wie hoch.
  double get abstand {
    final (x, y) = stimme;
    return math.sqrt(math.pow((x - glas.$1) * 1.6, 2) + math.pow(y - glas.$2, 2));
  }

  /// Wie klar man gerade etwas hört, 0 bis 1.
  double get klar {
    final s = satz;
    if (s == null) return 0;
    final weite = 0.2 * s.lautstaerke * (s.stoerung.isNotEmpty ? 0.7 : 1) * (1 + 0.14 * (runde - 1)), d = abstand / weite;
    return math.exp(-0.5 * d * d);
  }

  void setze(double x, double y) {
    glas = (x.clamp(0, 1), y.clamp(0, 1));
    notifyListeners();
  }

  void beginne() {
    phase = WandPhase.lauschen;
    stelle = -pause;
    notifyListeners();
  }

  /// Ein Bild weiter. Liefert den Satz, der jetzt beginnt.
  Wandsatz? schritt(double dt) {
    final s = satz;
    if (phase != WandPhase.lauschen || s == null) return null;
    final vorher = stelle;
    stelle += dt;
    if (stelle >= 0) {
      final da = verstanden.putIfAbsent(s.nr, () => {});
      for (var i = 0; i < s.worte.length; i++) {
        final t = s.wann(i) * s.dauer;
        if (t >= vorher && t < stelle && klar > 0.5) da.add(i);
      }
    }
    if (stelle >= s.dauer) {
      _reihe.removeAt(0);
      stelle = -pause;
      if (_reihe.isEmpty) _rundeVorbei();
      notifyListeners();
      return null;
    }
    return vorher < 0 && stelle >= 0 ? s : null;
  }

  /// Anteil der verstandenen Wörter.
  double anteil(Wandsatz s) => (verstanden[s.nr]?.length ?? 0) / math.max(1, s.worte.length);
  bool sitzt(Wandsatz s) => anteil(s) >= genug;

  /// Was davon im Notizbuch steht: Lücken sind Striche.
  String mitschrieb(Wandsatz s) {
    final da = verstanden[s.nr] ?? const <int>{};
    return [for (final (i, w) in s.worte.indexed) da.contains(i) || sitzt(s) && phase != WandPhase.lauschen ? w : w.replaceAll(RegExp(r'[^\s.,?!…]'), '–')].join(' ');
  }

  void _rundeVorbei() {
    final fehlt = [for (final s in saetze) if (s.wichtig && !sitzt(s)) s.nr];
    if (fehlt.isEmpty) {
      phase = frage.gestellt ? WandPhase.frage : WandPhase.geschafft;
      return;
    }
    // Sie fangen wieder davon an, mit dem Satz davor als Anlauf.
    runde++;
    tippAn = false;
    _reihe = [
      for (final s in saetze)
        if (fehlt.contains(s.nr) || fehlt.contains(s.nr + 1) && !s.wichtig) s.nr,
    ];
    phase = WandPhase.bereit;
  }

  bool lege() {
    final gut = frage.lege();
    if (gut) phase = WandPhase.geschafft;
    notifyListeners();
    return gut;
  }

  void waehle(int i) {
    frage.waehle(i);
    notifyListeners();
  }

  void blaettere(int um) {
    frage.blaettere(um);
    notifyListeners();
  }

  /// Beim Lauschen schimmert die Stimme eine Runde lang durch die Tapete.
  void tipp() {
    // Der Umriss des besten Platzes bleibt, noch einmal danach zu fragen kostet nichts.
    if (phase == WandPhase.frage || !tippAn) tipps++;
    phase == WandPhase.frage ? frage.tipp() : tippAn = true;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final muehe = tipps + frage.fehler + math.max(0, runde - 2);
    return HandgriffErgebnis(
      geschafft: phase == WandPhase.geschafft,
      guete: phase != WandPhase.geschafft ? 0 : (muehe == 0 ? 3 : (muehe < 3 ? 2 : 1)),
      gefunden: {if (phase == WandPhase.geschafft && szene.text('id').isNotEmpty) szene.text('id')},
    );
  }
}
