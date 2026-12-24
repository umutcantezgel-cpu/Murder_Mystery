import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was da aufgeschnitten wird.
enum Schnittgut {
  /// Ein zugeklebter Brief, der nach Lavendel duftet.
  lavendel,

  /// Ein alter Umschlag mit einem Siegel, das heil bleiben soll.
  kranich,

  /// Ein Buch, noch in Folie.
  folie;

  static Schnittgut von(Object? wort) => values.firstWhere((s) => s.name == wort, orElse: () => lavendel);
}

/// Warum die Schere gerade nicht weitergeht.
enum Schnitthindernis { zuSchnell, daneben }

/// Mit einer Schere an einer Kante entlang, langsam und ohne abzurutschen. Sie schneidet nur auf, nie ab.
///
/// Gerechnet wird in den Maßen des Dings, seine Mitte liegt im Ursprung.
class AufschneidenSpiel extends ChangeNotifier {
  AufschneidenSpiel(this.szene) : was = Schnittgut.von(szene['was']) {
    bahn = switch (was) {
      Schnittgut.lavendel => _dicht(const [Offset(-29, -18.6), Offset(29, -18.6)]),
      // Unter dem Siegel hindurch: außen gerade, in der Mitte ein Bogen darum herum.
      Schnittgut.kranich => _dicht([
        const Offset(-28, -4),
        const Offset(-11, 6.2),
        for (var i = 0; i <= 10; i++) const Offset(0, 5.4) + Offset.fromDirection(math.pi - 0.1 - (math.pi - 0.2) * i / 10, 9.2),
        const Offset(11, 6.2),
        const Offset(28, -4),
      ]),
      Schnittgut.folie => _dicht(const [Offset(-20.5, 27), Offset(-20.5, -27), Offset(20.5, -27)]),
    };
    var weit = 0.0;
    _weg.add(0);
    for (var i = 1; i < bahn.length; i++) {
      _weg.add(weit += (bahn[i] - bahn[i - 1]).distance);
    }
  }

  final Map<String, Object?> szene;
  final Schnittgut was;

  /// Die Kante in kleinen Schritten, dazu, wie weit es bis zu jedem ist.
  late final List<Offset> bahn;
  final _weg = <double>[];

  double get laenge => _weg.last;

  /// So weit neben der Kante greift die Schere noch, und so weit darf die Hand vorauslaufen.
  static const breit = 5.5, voraus = 11.0;

  /// So viel schneidet sie höchstens je Sekunde.
  static const tempo = 17.0;

  static List<Offset> _dicht(List<Offset> p) => [
    p.first,
    for (var i = 1; i < p.length; i++)
      for (var k = 1, n = math.max(1, ((p[i] - p[i - 1]).distance / 0.8).ceil()); k <= n; k++) Offset.lerp(p[i - 1], p[i], k / n)!,
  ];

  /// Wie weit schon geschnitten ist, und bis wohin die Hand sie führt.
  double geschnitten = 0, _ziel = 0;

  /// Wächst nach dem letzten Schnitt bis 1: Es geht auf.
  double offen = 0;
  int tipps = 0, fehler = 0;
  double _seitFehler = 9;

  bool get durch => geschnitten >= laenge;
  bool get fertig => durch && offen >= 1;

  /// Wo die Schere steht und wohin sie zeigt.
  Offset get ort => stelle(geschnitten);
  double get richtung => (stelle(math.min(laenge, geschnitten + 1.6)) - stelle(math.max(0, geschnitten - 1.6))).direction;

  Offset stelle(double weit) {
    final w = weit.clamp(0.0, laenge);
    var i = 1;
    while (i < _weg.length - 1 && _weg[i] < w) {
      i++;
    }
    return Offset.lerp(bahn[i - 1], bahn[i], ((w - _weg[i - 1]) / math.max(1e-6, _weg[i] - _weg[i - 1])).clamp(0, 1))!;
  }

  /// Die Hand zieht nach [p]. Meldet, wenn die Schere dabei stockt.
  Schnitthindernis? fuehre(Offset p) {
    if (durch) return null;
    // Der nächste Punkt der Kante, ein Stück voraus.
    var nah = double.infinity, wo = geschnitten;
    for (var i = 0; i < bahn.length; i++) {
      if (_weg[i] < geschnitten - 2 || _weg[i] > geschnitten + 30) continue;
      final d = (bahn[i] - p).distance;
      if (d < nah) (nah, wo) = (d, _weg[i]);
    }
    if (nah > breit) {
      _ziel = geschnitten;
      return nah > breit * 1.7 ? _stockt(Schnitthindernis.daneben) : null;
    }
    if (wo - geschnitten > voraus) {
      _ziel = geschnitten;
      return _stockt(Schnitthindernis.zuSchnell);
    }
    _ziel = math.max(_ziel, wo);
    return null;
  }

  Schnitthindernis? _stockt(Schnitthindernis h) {
    if (_seitFehler < 1.6) return null;
    _seitFehler = 0;
    fehler++;
    notifyListeners();
    return h;
  }

  /// Losgelassen: Die Schere bleibt, wo sie ist.
  void halte() => _ziel = geschnitten;

  /// Ein Stück geht von allein.
  void tipp() {
    if (durch) return;
    tipps++;
    _ziel = math.min(laenge, math.max(_ziel, geschnitten) + laenge * 0.34);
    notifyListeners();
  }

  /// Ein Bild weiter; wahr, solange sich etwas bewegt.
  bool schritt(double dt) {
    _seitFehler += dt;
    var lebt = false;
    if (!durch && _ziel > geschnitten) {
      geschnitten = math.min(_ziel, geschnitten + tempo * dt);
      if (laenge - geschnitten < 0.6) geschnitten = laenge;
      lebt = true;
    } else if (durch && offen < 1) {
      offen = math.min(1, offen + dt * 0.75);
      lebt = true;
    }
    if (lebt) notifyListeners();
    return lebt || _seitFehler < 1.6;
  }

  void beruehre() => notifyListeners();

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: durch,
    guete: !durch
        ? 0
        : tipps == 0 && fehler < 3
        ? 3
        : tipps < 2
        ? 2
        : 1,
    gefunden: {if (durch && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
