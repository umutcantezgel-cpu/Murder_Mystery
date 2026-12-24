import 'package:flutter/foundation.dart';

import 'loeser.dart';
import 'nacht.dart';

/// Was beim Knobeln schon steht: für jede Stunde, welche Puppe in welchem Zimmer ist.
class Aufstellung extends ChangeNotifier {
  Aufstellung(this.nacht)
      : wege = [for (var p = 0; p < nacht.puppen; p++) List<int?>.filled(Haus.zeiten, null)],
        _zeit = nacht.wann.first,
        _nachbarn = Haus.nachbarn(nacht.offen);

  final Nacht nacht;
  final List<List<int?>> wege;
  final List<int> _nachbarn;

  /// Sätze, die man nicht glaubt.
  final unglaube = <Satz>{};

  /// Puppen, die nach einem Tipp oder einem falschen Verdacht nicht mehr infrage kommen.
  final entlastet = <int>{};

  int _zeit;
  int get zeit => _zeit;
  set zeit(int t) {
    if (t == _zeit || t < 0 || t >= Haus.zeiten) return;
    _zeit = t;
    notifyListeners();
  }

  int? _gewaehlt;
  int? get gewaehlt => _gewaehlt;
  void waehle(int? puppe) {
    _gewaehlt = _gewaehlt == puppe ? null : puppe;
    notifyListeners();
  }

  void stelle(int puppe, int? zimmer) {
    wege[puppe][_zeit] = zimmer;
    _gewaehlt = null;
    notifyListeners();
  }

  void glaube(Satz s) {
    if (!unglaube.remove(s)) unglaube.add(s);
    notifyListeners();
  }

  void entlaste(int puppe) {
    entlastet.add(puppe);
    notifyListeners();
  }

  /// Die Zimmer, in denen [puppe] jetzt sein kann, wenn die Stunden davor und danach stimmen; als Bitmuster.
  int erreichbar(int puppe, [int? stunde]) {
    final t = stunde ?? _zeit;
    var aus = Haus.alleZimmer;
    if (t > 0) {
      if (wege[puppe][t - 1] case final r?) aus &= _nachbarn[r];
    }
    if (t < Haus.zeiten - 1) {
      if (wege[puppe][t + 1] case final r?) aus &= _nachbarn[r];
    }
    return aus;
  }

  /// Schafft [puppe] den Weg von der Stunde [t] zur nächsten nicht?
  bool zuWeit(int puppe, int t) => switch ((wege[puppe][t], wege[puppe][t + 1])) {
        (final a?, final b?) => _nachbarn[a] >> b & 1 == 0,
        _ => false,
      };

  /// Der erste Weg, den eine Puppe nicht schafft; Wege rund um [zeit] zuerst.
  ({int puppe, int von})? get zuWeiterWeg {
    final stunden = [for (var t = 0; t < Haus.zeiten - 1; t++) t]..sort((a, b) => (a - _zeit).abs() - (b - _zeit).abs());
    for (final t in stunden) {
      for (var p = 0; p < wege.length; p++) {
        if (zuWeit(p, t)) return (puppe: p, von: t);
      }
    }
    return null;
  }

  /// Wer gerade allein am Tatort steht, wenn die Uhrzeit feststeht.
  int? get verdacht {
    if (nacht.wann case [final t]) {
      final da = [for (var p = 0; p < wege.length; p++) if (wege[p][t] == nacht.ort) p];
      if (da.length == 1) return da.single;
    }
    return null;
  }

  /// Passt der Satz zu dem, was steht? `null`, solange man es nicht sagen kann.
  bool? passt(Satz s) => stimmt(s, wege, dieb: verdacht, zeit: nacht.wann.length == 1 ? nacht.wann.single : null);

  /// Ein Tipp auf einen Satz: Die Uhr springt zu seiner Stunde, und wer sich danach richten lässt, stellt sich auf.
  void folge(Satz s) {
    _gewaehlt = null;
    switch (s.art) {
      case Art.war:
        _zeit = s.t;
        wege[s.wer][s.t] = s.a;
      case Art.sah:
        _zeit = s.t;
        wege[s.wer][s.t] = s.b;
        wege[s.a][s.t] = s.b;
      case Art.mit:
        _zeit = s.t;
        final ich = wege[s.wer][s.t], andere = wege[s.a][s.t];
        if (ich == null && andere == null) {
          _gewaehlt = s.wer;
        } else {
          wege[s.wer][s.t] = ich ?? andere;
          wege[s.a][s.t] = andere ?? ich;
        }
      case Art.blieb:
        final vorher = wege[s.wer][s.t], nachher = wege[s.wer][s.t + 1];
        if (_zeit != s.t && _zeit != s.t + 1) _zeit = s.t;
        if (vorher == null && nachher == null) {
          _gewaehlt = s.wer;
        } else {
          wege[s.wer][s.t] = vorher ?? nachher;
          wege[s.wer][s.t + 1] = nachher ?? vorher;
        }
      case Art.allein || Art.zahl:
        _zeit = s.t;
        if (wege[s.wer][s.t] == null) _gewaehlt = s.wer;
      case Art.nie:
        _gewaehlt = s.wer;
      case Art.leer || Art.tassen:
        _zeit = s.t;
      case Art.kamAus:
        if (nacht.wann case [final t]) _zeit = t - 1;
      case Art.gingNach:
        if (nacht.wann case [final t]) _zeit = t + 1;
      case Art.zu:
        break;
    }
    notifyListeners();
  }

  /// Die nächste Puppe, die sich leicht ausschließen lässt, mit den Sätzen dazu.
  ({int puppe, List<Satz> saetze})? tipp() {
    ({int puppe, List<Satz> saetze})? beste;
    for (var p = 0; p < nacht.puppen; p++) {
      if (p == nacht.dieb || entlastet.contains(p)) continue;
      final s = entlastung(nacht, p)!;
      if (beste == null || s.length < beste.saetze.length) beste = (puppe: p, saetze: s);
    }
    return beste;
  }

  Map<String, Object?> alsJson() => {
        'wege': wege,
        'zeit': _zeit,
        'unglaube': [for (final (i, s) in nacht.saetze.indexed) if (unglaube.contains(s)) i],
        'entlastet': entlastet.toList(),
      };
}
