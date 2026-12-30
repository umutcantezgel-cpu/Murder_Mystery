import 'dart:math' as math;

import 'dienst.dart';
import 'werk.dart';

/// Was von „Der Butler war’s!“ bleibt. Liegt als eine Angabe im Spielstand (`MetaStore.butler`).
class Butlerstand {
  Butlerstand(this._j, [this._sichern]);
  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static const abendzahl = 12;
  int _zahl(String was) => (_j[was] as num?)?.toInt() ?? 0;
  Map<String, Object?> _karte(String was) => switch (_j[was]) { final Map m => m.cast(), _ => const {} };

  /// Bis zu diesem Abend ist die Geschichte erzählt.
  int get abend => _zahl('abend').clamp(0, abendzahl);
  bool get ende => _zahl('ende') > 0;
  int sterneFuer(int nr) => switch (_j['sterne']) { final List l => (l.elementAtOrNull(nr) as num?)?.toInt() ?? 0, _ => 0 };
  int get sterneSumme => [for (var i = 0; i < abendzahl; i++) sterneFuer(i)].fold(0, (a, b) => a + b);

  /// Wie oft der laufende Abend schon daneben ging.
  int get versuche => _zahl('versuche');

  int? tag(String tag) => (_karte('tage')[tag] as num?)?.toInt();
  int get tage => _karte('tage').length;

  /// Die meisten Klingeln in den Überstunden.
  int get rekord => _zahl('rekord');
  int get dienste => _zahl('dienste');

  /// Runden mit mehreren an einem Gerät, reihum und im Duell.
  int get runden => _zahl('runden');

  /// Wie oft eine Aufgabe schon gelang, und die längste Reihe im Übungsraum.
  int konnte(String id) => (_karte('konnte')[id] as num?)?.toInt() ?? 0;
  int reihe(String id) => (_karte('reihe')[id] as num?)?.toInt() ?? 0;
  bool gesehen(String id) => _karte('konnte').containsKey(id);
  int get gekonnt => [for (final id in kleine) if (konnte(id) > 0) id].length;

  bool get gemaechlich => _zahl('gemaechlich') > 0;

  int get sterne => sterneSumme + tage + math.min<int>(20, rekord ~/ 3) + gekonnt ~/ 6 + (ende ? 5 : 0);

  void _setze(Map<String, Object?> neu) => _sichern?.call({..._j, ...neu}..removeWhere((_, v) => v == null));

  void merkeGemaechlich(bool an) => _setze({'gemaechlich': an ? 1 : 0});
  void merkeEnde() => _setze({'ende': 1});

  Map<String, Object?> _gelernt(Iterable<(String, bool)> ergebnis) {
    final k = {..._karte('konnte')};
    for (final (id, gut) in ergebnis) {
      k[id] = math.min(99, ((k[id] as num?)?.toInt() ?? 0) + (gut ? 1 : 0));
    }
    return k;
  }

  void merkeRunde(Iterable<(String, bool)> ergebnis) => _setze({'runden': runden + 1, 'konnte': _gelernt(ergebnis)});

  /// Wie oft man bei einem großen Empfang gedient hat (`gemeinsam/`).
  int get empfaenge => _zahl('empfang');
  void merkeEmpfang() => _setze({'empfang': empfaenge + 1});
  void merkeGelernt(String id, bool gut) => _setze({'konnte': _gelernt([(id, gut)])});

  /// Jemand hat heimlich aufgeräumt: Die Geschichte geht weiter, Sterne gibt es dafür keine.
  void ueberspringe(int nr) => _setze({'abend': math.max(abend, nr + 1), 'versuche': null});

  void merke(Dienst d) {
    final p = d.plan;
    _setze({
      'dienste': dienste + (p.art == Dienstart.uebung ? 0 : 1),
      'konnte': _gelernt(d.ergebnis),
      ...switch (p.art) {
        Dienstart.abend => {
          'sterne': [for (var i = 0; i < abendzahl; i++) i == p.abend ? math.max(sterneFuer(i), d.sterne) : sterneFuer(i)],
          if (d.vollbracht) 'abend': math.max(abend, p.abend + 1),
          'versuche': d.vollbracht ? null : versuche + 1,
        },
        Dienstart.tag => {'tage': _mitTag(p.tag!, d.sterne)},
        Dienstart.ohneende => {'rekord': math.max(rekord, d.geschafft)},
        Dienstart.uebung => {'reihe': {..._karte('reihe'), p.aufgaben!.single: math.max(reihe(p.aufgaben!.single), d.geschafft)}},
      },
    });
  }

  /// Mehr als ein Jahr muss niemand mit sich herumtragen.
  Map<String, Object?> _mitTag(String t, int sterne) {
    final tage = {..._karte('tage')};
    if (sterne > 0) tage[t] = math.max(tag(t) ?? 0, sterne);
    final alle = tage.keys.toList()..sort();
    return {for (final k in alle.skip(math.max(0, alle.length - 400))) k: tage[k]};
  }
}
