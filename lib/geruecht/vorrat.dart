import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Wer etwas tut, was, und wo: je eine Nummer aus dem Vorrat.
class Satz {
  const Satz(this.wer, this.tut, this.wo);

  /// Aus einem Zug; `null`, wenn etwas davon nicht zu [fassung] passt.
  static Satz? lies(List<Object?> j, List<int> fassung) => switch (j) {
    [final int a, final int b, final int c] when a >= 0 && b >= 0 && c >= 0 && a < fassung[0] && b < fassung[1] && c < fassung[2] => Satz(a, b, c),
    _ => null,
  };

  final int wer, tut, wo;
  List<int> get teile => [wer, tut, wo];
  Satz mit(int walze, int teil) => Satz(walze == 0 ? teil : wer, walze == 1 ? teil : tut, walze == 2 ? teil : wo);

  /// Welche der drei Teile gleich geblieben sind.
  List<bool> gleich(Satz s) => [wer == s.wer, tut == s.tut, wo == s.wo];
  int treffer(Satz s) => gleich(s).where((x) => x).length;

  @override
  bool operator ==(Object other) => other is Satz && other.wer == wer && other.tut == tut && other.wo == wo;
  @override
  int get hashCode => Object.hash(wer, tut, wo);
}

/// Die Bausteine aller Gerüchte (`content/geruecht/`, geschrieben in `tool/geruecht/`).
class Geruechtvorrat {
  Geruechtvorrat(Map<String, dynamic> j, this.sprache)
    : _walzen = [
        for (final w in ['wer', 'tut', 'wo']) [for (final f in j[w] as List) for (final e in f as List) (e as Map)[sprache == 'de' ? 'de' : 'en'] as String],
      ],
      _familie = ((j['wer'] as List).first as List).length,
      _unter = [for (final e in j['unter'] as List) (e as Map)[sprache == 'de' ? 'de' : 'en'] as String];

  static Future<Geruechtvorrat> laden(String sprache, [AssetBundle? bundle]) async => Geruechtvorrat(jsonDecode(await (bundle ?? rootBundle).loadString('content/geruecht/vorrat.json')) as Map<String, dynamic>, sprache);

  final String sprache;
  final List<List<String>> _walzen;
  final List<String> _unter;

  /// So viele Dinge hintereinander sehen gezeichnet ähnlich aus.
  final int _familie;

  /// Woran zwei Geräte merken, dass sie denselben Vorrat haben.
  List<int> get fassung => [for (final w in _walzen) w.length];

  /// Ein Baustein, wie er auf dem Knopf steht.
  String teil(int walze, int i) => _walzen[walze][i].replaceFirst(' *', '').trim();

  /// Der ganze Satz, ohne Punkt. Im Deutschen steht der Ort mitten im Tun.
  String satz(Satz s) => stuecke(s).map((x) => x.$1).join(' ');

  /// Der Satz in Stücken, je mit der Walze, aus der es stammt.
  List<(String, int)> stuecke(Satz s) {
    final wer = _walzen[0][s.wer], tut = _walzen[1][s.tut].split('*'), wo = _walzen[2][s.wo];
    return [(wer[0].toUpperCase() + wer.substring(1), 0), (tut[0].trim(), 1), (wo, 2), if (tut.length > 1 && tut[1].trim().isNotEmpty) (tut[1].trim(), 1)];
  }

  /// Der Satz unter der Schlagzeile.
  String unter(int saat, String name) => _unter[saat % _unter.length].replaceAll('{name}', name);

  /// Was auf den drei Walzen zur Wahl steht: das Richtige, drei Dinge, die gezeichnet ähnlich aussehen, und vier ganz andere.
  List<List<int>> auswahl(Satz richtig, int saat) {
    final w = math.Random(saat);
    return [
      for (final (i, r) in richtig.teile.indexed)
        () {
          final ab = r - r % _familie, aehnlich = [for (var k = ab; k < ab + _familie; k++) if (k != r) k]..shuffle(w);
          final andere = [for (var k = 0; k < _walzen[i].length; k++) if (k < ab || k >= ab + _familie) k]..shuffle(w);
          return [r, ...aehnlich.take(3), ...andere.take(4)]..shuffle(w);
        }(),
    ];
  }

  /// Sätze, in denen sich lange nichts wiederholt.
  static Satz Function() geber(List<int> fassung, math.Random w) {
    final stapel = [for (final _ in fassung) <int>[]];
    int zieh(int i) {
      if (stapel[i].isEmpty) stapel[i].addAll([for (var k = 0; k < fassung[i]; k++) k]..shuffle(w));
      return stapel[i].removeLast();
    }

    return () => Satz(zieh(0), zieh(1), zieh(2));
  }
}
