import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Jemand ruft an.
class Leitung {
  Leitung(Map<String, Object?> m) : id = m.text('id'), name = m.text('name'), ruf = m.text('ruf'), nach = m.text('nach'), gut = m.text('gut');

  /// [name] steht auf dem Schild, [ruf] hört man, wenn man hineinhorcht, [nach] ist der richtige Anschluss, [gut] geschieht, wenn es stimmt.
  /// Ohne [nach] will der Anrufer nirgendwohin: Er wartet, sobald ihm jemand zugehört hat.
  final String id, name, ruf, nach, gut;

  bool blinkt = false, gehoert = false;

  /// Wohin sie verbunden ist, und seit wann.
  int? ziel;
  double seit = 0;

  bool get wartet => nach.isEmpty;
  bool get versorgt => ziel != null || wartet && gehoert;
}

/// Wohin man verbinden kann.
class Anschluss {
  Anschluss(Map<String, Object?> m) : id = m.text('id'), name = m.text('name'), falsch = m.text('falsch');

  /// [falsch] hört man, wenn dort jemand Falsches ankommt.
  final String id, name, falsch;
}

/// Eine alte Telefonvermittlung: Lämpchen blinken, man horcht hinein und steckt jeden dorthin, wo er hinwill.
/// Danach muss man manchmal noch selbst jemanden anrufen, dafür gibt es eine Kurbel.
class VermittlungSpiel extends ChangeNotifier {
  VermittlungSpiel(this.szene)
    : leitungen = [for (final l in szene['leitungen']! as List) Leitung((l as Map).cast())],
      ziele = [for (final z in szene['anschluesse']! as List) Anschluss((z as Map).cast())] {
    _naechste(2);
  }

  final Map<String, Object?> szene;
  final List<Leitung> leitungen;
  final List<Anschluss> ziele;

  /// So oft muss man die Kurbel drehen.
  static const umdrehungen = 3.0;

  bool get mitKurbel => szene.text('kurbel').isNotEmpty;

  /// Wie weit die Kurbel schon gedreht ist, im Bogenmaß.
  double gedreht = 0;
  int tipps = 0, fehler = 0;
  double _nach = -1, ruhe = 0, _schwung = 0;

  int get verbunden => leitungen.where((l) => l.versorgt).length;
  bool get alleVerbunden => verbunden == leitungen.length;
  bool get kurbelDran => mitKurbel && alleVerbunden && !gekurbelt;
  bool get gekurbelt => gedreht >= umdrehungen * math.pi * 2;
  bool get geschafft => alleVerbunden && (!mitKurbel || gekurbelt);
  bool get fertig => geschafft && ruhe >= 0.7;

  void _naechste(int n) {
    for (final l in leitungen.where((l) => !l.blinkt).take(n).toList()) {
      l.blinkt = true;
    }
  }

  /// Der Nächste ruft gleich an; wer schon unterwegs war, sofort.
  void _gleich(double sekunden) {
    if (_nach > 0) _naechste(1);
    _nach = sekunden;
  }

  /// Hineinhorchen. Null, wenn dort niemand ist.
  String? horche(int l) {
    final x = leitungen[l];
    if (!x.blinkt || x.ziel != null) return null;
    if (x.wartet && !x.gehoert) {
      x.seit = 0;
      _gleich(0.5);
    }
    x.gehoert = true;
    notifyListeners();
    return x.ruf;
  }

  bool darfZiehen(int l) => leitungen[l].blinkt && !leitungen[l].versorgt && !leitungen[l].wartet;

  /// Steckt Leitung [l] in den Anschluss [z]. Wahr, wenn sie dort hingehört.
  bool stecke(int l, int z) {
    final x = leitungen[l];
    if (x.nach != ziele[z].id) {
      fehler++;
      x.gehoert = true;
      notifyListeners();
      return false;
    }
    x
      ..ziel = z
      ..seit = 0;
    // Kaum ist einer versorgt, blinkt es schon woanders.
    _gleich(0.9);
    notifyListeners();
    return true;
  }

  /// Dreht die Kurbel; zurück geht sie nicht. Wahr nach jeder halben Drehung.
  bool drehe(double w) {
    if (!kurbelDran || w <= 0) return false;
    final war = gedreht ~/ math.pi;
    gedreht += w;
    notifyListeners();
    return gedreht ~/ math.pi > war;
  }

  /// Ein Stoß mit der Taste: Sie läuft eine halbe Drehung weiter.
  void stosse() => kurbelDran ? _schwung = math.min(_schwung + math.pi, math.pi * 2) : null;

  /// Welche Leitung wohin: das Nächste, was zu tun ist.
  ({int leitung, int ziel})? get naechstes {
    for (final (i, l) in leitungen.indexed) {
      if (l.blinkt && !l.versorgt) return (leitung: i, ziel: l.wartet ? -1 : ziele.indexWhere((z) => z.id == l.nach));
    }
    return null;
  }

  /// Ein Bild weiter. [halb] geschieht nach jeder halben Drehung der Kurbel.
  bool schritt(double dt, {VoidCallback? halb}) {
    var lebt = false;
    if (_schwung > 0) {
      final w = math.min(_schwung, dt * 7);
      _schwung -= w;
      if (drehe(w)) halb?.call();
    }
    for (final l in leitungen) {
      l.seit += dt;
      if (l.ziel != null && l.seit < 1) lebt = true;
      if (l.blinkt && !l.versorgt) lebt = true;
    }
    if (_nach > 0) {
      _nach -= dt;
      lebt = true;
      if (_nach <= 0) _naechste(1);
    }
    if (geschafft && ruhe < 0.7) {
      ruhe += dt;
      lebt = true;
    }
    if (lebt) notifyListeners();
    return lebt || kurbelDran;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && fehler < 2
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
