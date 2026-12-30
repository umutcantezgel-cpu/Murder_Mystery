import 'dart:math' as math;

import 'flucht.dart';

/// Ein Weg, den die Elster genommen haben könnte, vom Ende her gelesen.
class _Spur {
  _Spur(this.stadt, this.nacht, this.davor, this.gewicht);
  final String stadt;
  final int nacht;
  final _Spur? davor;
  final double gewicht;

  /// Wann dieser Weg bis Nacht [bis] zuletzt durch [s] ging.
  int? zuletzt(String s, int bis) {
    for (_Spur? x = this; x != null; x = x.davor) {
      if (x.nacht <= bis && x.stadt == s) return x.nacht;
    }
    return null;
  }

  /// Wohin es nach Nacht [n] weiterging.
  String? nach(int n) {
    for (_Spur? x = this; x != null; x = x.davor) {
      if (x.nacht == n + 1) return x.stadt;
    }
    return null;
  }
}

/// Wo die Elster sein könnte, nur aus dem, was alle wissen: Fahrkartenschalter, Zeitung und Auskünfte.
///
/// Damit denkt die Polizei, wenn das Programm sie spielt, und daraus kommt auch das Notizbuch, das die möglichen Städte
/// auf der Karte markiert. Kniffe rechnet es nur zum Teil mit ein: Eine falsche Feder führt auch das Notizbuch in die Irre.
class Ahnung {
  Ahnung(this.t);
  final Flucht t;

  static const _hoechstens = 6000;
  List<_Spur> _spuren = [];
  int _spiel = -1, _tag = 0, _antwort = 0;

  /// Ab welcher Nacht die Wege stimmen. Davor weiß man nur, wo sie zuschlug.
  int _anker = 0;
  String? _tatort;

  void lies() {
    if (_spiel != t.spiel || _tag > t.tage.length) {
      _spiel = t.spiel;
      _tag = _antwort = 0;
      _spuren = [];
      _tatort = null;
    }
    while (_tag < t.tage.length || _tag > 0 && _antwort < t.tage[_tag - 1].auskuenfte.length) {
      if (_tag > 0 && _antwort < t.tage[_tag - 1].auskuenfte.length) {
        _hoere(t.tage[_tag - 1], t.tage[_tag - 1].auskuenfte[_antwort++]);
      } else {
        _nacht(t.tage[_tag++]);
        _antwort = 0;
      }
    }
  }

  static (String, String) _s(String a, String b) => Flucht.strecke(a, b);

  bool _offen(Morgen m, String a, String b) => !m.gesperrt.contains(_s(a, b)) && !(m.wetter == Wetter.sturm && t.netz.uebersWasser(a, b)) && !m.besetzt.contains(b);

  /// Wohin es in dieser Nacht von [von] aus gegangen sein kann, und wie gern sie so fährt.
  Map<String, double> _weiter(Morgen m, String von, {bool genau = true}) {
    final g = genau ? m.gesehen : null, aus = <String, double>{};
    // Bei Nebel hat niemand gesehen, womit sie fuhr: Dann ist alles möglich, das Übliche zuerst.
    if (g == null || g == Fahrart.nachtzug) {
      for (final a in t.netz.nachbarn(von)) {
        if (!_offen(m, von, a)) continue;
        for (final b in t.netz.nachbarn(a)) {
          if (b != von && _offen(m, a, b)) aus[b] = g == null ? 0.25 : 1;
        }
      }
    }
    if (g == null || g == Fahrart.bahn || g == Fahrart.schiff) {
      for (final a in t.netz.nachbarn(von)) {
        if (_offen(m, von, a) && (g == null || (g == Fahrart.schiff) == t.netz.uebersWasser(von, a))) aus[a] = 1;
      }
    }
    if (m.richtung case final r?) aus.removeWhere((z, _) => t.netz.richtung(von, z) != r);
    if (g == null || g == Fahrart.nirgends) aus[von] = g == null ? 0.15 : 1;
    return aus;
  }

  List<_Spur> _verlaengere(List<_Spur> alt, Morgen m, {bool genau = true}) {
    final aus = <_Spur>[];
    for (final s in alt) {
      final wohin = _weiter(m, s.stadt, genau: genau), summe = wohin.values.fold(0.0, (a, b) => a + b);
      for (final MapEntry(key: z, value: gern) in wohin.entries) {
        aus.add(_Spur(z, m.nacht, s, s.gewicht * gern / summe * _zug(z)));
      }
    }
    return _knapp(aus);
  }

  /// Wer etwas braucht, fährt eher dorthin, wo etwas liegt.
  double _zug(String z) {
    final d = t.offeneZiele.isEmpty ? 3 : t.offeneZiele.map((x) => t.abstand(z, x)).reduce(math.min);
    return const [1.8, 1.5, 1.0, 0.8][math.min(d, 3)];
  }

  List<_Spur> _knapp(List<_Spur> alle) {
    var rest = alle;
    if (rest.length > _hoechstens) {
      rest = [...rest]..sort((a, b) => b.gewicht.compareTo(a.gewicht));
      rest = rest.sublist(0, _hoechstens);
    }
    final summe = rest.fold(0.0, (n, s) => n + s.gewicht);
    return summe <= 0 ? rest : [for (final s in rest) _Spur(s.stadt, s.nacht, s.davor, s.gewicht / summe)];
  }

  /// Entwischt: Von dort aus ist sie bis zu drei Strecken weit gesprungen.
  List<_Spur> _sprung(Morgen m, String von) {
    _anker = m.nacht;
    return _knapp([
      for (final s in t.netz.lage.keys)
        if (!m.besetzt.contains(s) && t.abstand(von, s) >= 1 && t.abstand(von, s) <= 3 && m.besetzt.every((x) => t.abstand(x, s) >= 2)) _Spur(s, m.nacht, null, _zug(s)),
    ]);
  }

  void _nacht(Morgen m) {
    if (m.nacht == 1) {
      _anker = 1;
      _tatort = m.diebstahl.firstOrNull;
      _spuren = [if (_tatort case final o?) _Spur(o, 1, null, 1)];
      return;
    }
    if (m.gesehen == Fahrart.sprung) {
      _spuren = _sprung(m, _tatort = t.tage.lastWhere((x) => x.fast != null).fast!);
      return;
    }
    var neu = _verlaengere(_spuren, m);
    if (neu.isEmpty) neu = _verlaengere(_spuren, m, genau: false);
    for (final o in m.diebstahl) {
      // Meistens war sie selbst dort. Manchmal war es die Taube, und sie sitzt nebenan.
      final dort = [for (final s in neu) if (s.stadt == o) s], nebenan = [for (final s in neu) if (t.netz.verbunden(s.stadt, o)) _Spur(s.stadt, s.nacht, s.davor, s.gewicht * 0.06)];
      final war = [for (final s in neu) if (s.davor?.stadt == o) _Spur(s.stadt, s.nacht, s.davor, s.gewicht * 0.2)];
      final aus = [...dort, ...nebenan, ...war];
      if (aus.isNotEmpty) {
        neu = aus;
        if (dort.isNotEmpty && nebenan.isEmpty && war.isEmpty) _anker = m.nacht;
      } else {
        neu = [_Spur(o, m.nacht, null, 1)];
        _anker = m.nacht;
      }
      _tatort = o;
    }
    _spuren = neu.isEmpty ? _ratlos(m.nacht) : _knapp(neu);
  }

  /// Nichts passt mehr zusammen: Sie kann überall sein, wohin man seit dem letzten Tatort kommt.
  List<_Spur> _ratlos(int nacht) {
    final weit = math.max(1, nacht - _anker + 1), hier = _tatort;
    _anker = nacht;
    return _knapp([
      for (final s in t.netz.lage.keys)
        if (!t.steht.contains(s) && (hier == null || t.abstand(hier, s) <= weit)) _Spur(s, nacht, null, _zug(s)),
    ]);
  }

  void _hoere(Morgen m, Auskunft a) {
    bool passt(_Spur s) => switch (a.art) {
      Fragart.umhoeren || Fragart.telegramm => switch (a.vor) {
        0 => s.stadt == a.stadt,
        final v? when m.nacht - v >= _anker => s.zuletzt(a.stadt, m.nacht) == m.nacht - v,
        _ => s.zuletzt(a.stadt, m.nacht) == null,
      },
      Fragart.dackel => a.wohin == null || _nachher(s, a.stadt, m.nacht, a.wohin!),
      Fragart.fernrohr => (t.abstand(a.stadt, s.stadt) <= 2) == a.ja,
      Fragart.blatt => (t.netz.lage[s.stadt]!.y < t.netz.lage[a.stadt]!.y) == a.ja,
    };
    final neu = [for (final s in _spuren) if (passt(s) && !t.steht.contains(s.stadt)) s];
    if (neu.isNotEmpty) {
      _spuren = _knapp(neu);
      return;
    }
    final rat = _ratlos(m.nacht).where((s) => switch (a.art) {
      Fragart.fernrohr || Fragart.blatt => passt(s),
      Fragart.dackel => true,
      _ => a.vor == 0 ? s.stadt == a.stadt : a.vor == 1 ? t.netz.verbunden(s.stadt, a.stadt) : s.stadt != a.stadt,
    }).toList();
    _spuren = rat.isEmpty ? _ratlos(m.nacht) : _knapp(rat);
  }

  /// Ging es nach dem letzten Besuch in [stadt] über [wohin] weiter? Ein Nachtzug kann dort nur durchgefahren sein.
  bool _nachher(_Spur s, String stadt, int bis, String wohin) {
    final n = s.zuletzt(stadt, bis);
    if (n == null) return n == null && _anker > 1;
    final z = s.nach(n);
    return z == null || z == wohin || t.netz.verbunden(wohin, z) && t.tage.any((m) => m.nacht == n + 1 && (m.gesehen == Fahrart.nachtzug || m.gesehen == null));
  }

  /// Mit welcher Wahrscheinlichkeit sie jetzt wo ist.
  Map<String, double> get jetzt => _verteilt(_spuren);

  static Map<String, double> _verteilt(List<_Spur> spuren) {
    final aus = <String, double>{};
    for (final s in spuren) {
      aus[s.stadt] = (aus[s.stadt] ?? 0) + s.gewicht;
    }
    return aus;
  }

  /// Was man dächte, wenn morgens [gesehen] und [diebstahl] bekannt würden. Damit überlegt die Elster, wie sie sich verrät.
  Map<String, double> nachDemMorgen(Morgen m, String? diebstahl) {
    final neu = _verlaengere(_spuren, m);
    if (diebstahl != null) return {diebstahl: 1};
    return _verteilt(neu);
  }

  /// Wo sie nach der nächsten Nacht sein dürfte.
  Map<String, double> get morgen {
    final aus = <String, double>{};
    for (final MapEntry(key: von, value: p) in jetzt.entries) {
      final wohin = [for (final z in t.netz.nachbarn(von)) if (!t.steht.contains(z)) z];
      if (wohin.isEmpty) {
        aus[von] = (aus[von] ?? 0) + p;
        continue;
      }
      final summe = wohin.fold(0.0, (n, z) => n + _zug(z));
      for (final z in wohin) {
        aus[z] = (aus[z] ?? 0) + p * _zug(z) / summe;
      }
    }
    return aus;
  }

  /// Wie viel eine Nachfrage in [stadt] verraten würde.
  double wertTelegramm(String stadt) {
    final teile = <int, double>{};
    for (final s in _spuren) {
      final n = s.zuletzt(stadt, t.nacht) ?? 0;
      teile[n] = (teile[n] ?? 0) + s.gewicht;
    }
    return ungewiss(teile.values);
  }

  static double ungewiss(Iterable<double> p) => p.fold(0, (n, x) => x <= 0 ? n : n - x * math.log(x));
}
