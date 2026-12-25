import 'dart:math' as math;

import 'haus.dart';
import 'werk.dart' show Seite;

/// Was jemand im Haus Unruh aufbekommen hat. Liegt als eine Angabe im Spielstand (`MetaStore.unruh`).
class Unruhstand {
  Unruhstand(this._j, [this._sichern]);

  final Map<String, Object?> _j;
  final void Function(Map<String, Object?>)? _sichern;

  static Map<String, int> _zahlen(Object? v, int hoechstens) => {
    if (v is Map)
      for (final e in v.entries)
        if (e.value case final num n) '${e.key}': n.toInt().clamp(0, hoechstens),
  };

  /// Sterne je Schrank im Haus, je freier Stufe und je Tag, nach [Bauplan.kennung].
  late final Map<String, int> _sterne = _zahlen(_j['sterne'], 3);

  /// Welche Hälften der Briefe man selbst gelesen hat: 1 Anselm, 2 Wilhelmine, 3 beide.
  late final Map<String, int> _briefe = _zahlen(_j['briefe'], 3);

  int sterne(String kennung) => _sterne[kennung] ?? 0;
  int get alleSterne => _sterne.entries.fold(0, (n, e) => n + e.value);
  int get geschafft => _sterne.keys.where((k) => k.startsWith('h')).length;
  bool get ganz => geschafft == Bauplan.haus.length;

  /// Immer die nächsten zwei: An einem Schrank darf man sich die Zähne ausbeißen.
  bool offen(int nummer) => nummer <= geschafft + 1 || sterne('h${nummer + 1}') > 0;

  /// Der erste, der noch zu ist.
  int get naechster => [for (var i = 0; i < Bauplan.haus.length; i++) i].firstWhere((i) => sterne('h${i + 1}') == 0, orElse: () => 0);

  bool gelesen(int nummer, Seite seite) => (_briefe['${nummer + 1}'] ?? 0) & (1 << seite.index) != 0;
  int get briefhaelften => _briefe.values.fold(0, (n, b) => n + (b & 1) + (b >> 1));

  /// Wer die letzte Pflaume gegessen hat, ist geklärt.
  bool get pflaume => _j['pflaume'] == true;

  void merke(String kennung, int sterne) => _sichern?.call({..._j, 'sterne': {..._sterne, kennung: math.max(_sterne[kennung] ?? 0, sterne)}});

  void lies(int nummer, Iterable<Seite> seiten) {
    final alt = _briefe['${nummer + 1}'] ?? 0, neu = seiten.fold(alt, (b, s) => b | (1 << s.index));
    if (neu != alt) _sichern?.call({..._j, 'briefe': {..._briefe, '${nummer + 1}': neu}});
  }

  void merkePflaume() => _sichern?.call({..._j, 'pflaume': true});
}
