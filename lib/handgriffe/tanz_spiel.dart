import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was in einem Takt des Tanzes geschieht: ein Fuß, beide Füße, gar nichts, oder man verbeugt sich.
enum Tanzschritt {
  rechts,
  links,
  huepfer,
  pause,
  verbeugung;

  static Tanzschritt aus(String z) => switch (z) {
    'r' => rechts,
    'l' => links,
    'h' => huepfer,
    'v' => verbeugung,
    '-' => pause,
    _ => throw FormatException('Diesen Schritt gibt es nicht: $z'),
  };

  bool get tut => this != pause;

  /// Dabei kommt man weiter.
  bool get geht => this == rechts || this == links || this == huepfer;
}

/// Ein Stück des Tanzes mit seinem Weg über das Parkett.
class Tanzfigur {
  Tanzfigur(Map<String, Object?> d)
    : id = d.text('id'),
      titel = d.text('titel'),
      text = d.text('text'),
      gut = d.text('gut'),
      nochmal = d.text('nochmal'),
      bahn = d.text('bahn', 'gerade'),
      schritte = [for (final z in d['schritte']! as List) Tanzschritt.aus('$z')];

  final String id, titel, text, gut, nochmal;

  /// `gerade`, `bogen`, `kreis` oder `acht`.
  final String bahn;
  final List<Tanzschritt> schritte;

  int get zahl => schritte.where((s) => s.tut).length;
  int get wege => schritte.where((s) => s.geht).length;
}

/// Ein Fußabdruck: wo und wohin er zeigt.
typedef Tritt = ({Offset ort, double dreht});

/// Wo in einem Rechteck jeder Schritt landet.
class Tanzweg {
  Tanzweg(this.figur, Rect feld, this.m) {
    final hoch = feld.height > feld.width, a = (hoch ? feld.height : feld.width) / 2, b = (hoch ? feld.width : feld.height) / 2;
    // Der längere Weg liegt immer in der längeren Richtung.
    Offset lage(double x, double y) => feld.center + (hoch ? Offset(-y, -x) : Offset(x, y));
    final lang = math.min(a, 44 * m), breit = math.min(b, 21 * m);
    _bei = switch (figur.bahn) {
      'bogen' => (t) => lage(-math.cos(t * math.pi) * lang * 0.82, breit * 0.72 - math.sin(t * math.pi) * breit * 1.5),
      'kreis' => (t) => feld.center + Offset(-math.sin(t * 2 * math.pi) * math.min(feld.width / 2, 29 * m), math.cos(t * 2 * math.pi) * math.min(feld.height / 2, (hoch ? 27 : 20) * m)),
      'acht' => (t) {
        final w = t * 2 * math.pi, n = 1 + math.sin(w) * math.sin(w);
        return lage(math.sin(w) * lang / math.sqrt(n), math.sin(w) * math.cos(w) * breit * 2.1 / n);
      },
      _ => (t) => lage((t * 2 - 1) * lang * 0.8, math.sin(t * math.pi * 2) * breit * 0.16),
    };
    // Gleich lange Schritte, auch wo sich der Weg krümmt.
    const n = 240;
    var summe = 0.0;
    final laenge = [0.0];
    for (var i = 1; i <= n; i++) {
      summe += (_bei(i / n) - _bei((i - 1) / n)).distance;
      laenge.add(summe);
    }
    double zeit(double s) {
      final ziel = s * summe;
      var i = 1;
      while (i < n && laenge[i] < ziel) {
        i++;
      }
      return (i - 1 + (ziel - laenge[i - 1]) / math.max(1e-6, laenge[i] - laenge[i - 1])) / n;
    }

    Tritt fuss(double s, double seite) {
      final t = zeit(s), d = _bei(math.min(1, t + 0.004)) - _bei(math.max(0, t - 0.004)), w = math.atan2(d.dy, d.dx) + math.pi / 2;
      return (ort: _bei(t) + Offset.fromDirection(w, seite * 2.7 * m), dreht: w + seite * 0.09);
    }

    final geschlossen = figur.bahn == 'kreis' || figur.bahn == 'acht', w = figur.wege;
    var k = 0;
    // Auf einem offenen Weg steht man am Anfang, auf einem Rundweg auch, nur kommt man dort wieder an.
    double s(int k) => geschlossen ? (k / w) % 1 : (k / math.max(1, w)).clamp(0.0, 1.0);
    start = (links: fuss(0, -1), rechts: fuss(0, 1));
    for (final x in figur.schritte) {
      if (x.geht) k++;
      final links = fuss(s(k), -1), rechts = fuss(s(k), 1);
      tritte.add(switch (x) {
        Tanzschritt.links => (links: links, rechts: null),
        Tanzschritt.rechts => (links: null, rechts: rechts),
        Tanzschritt.pause => (links: null, rechts: null),
        _ => (links: links, rechts: rechts),
      });
    }
    linie = [for (var i = 0; i <= n; i++) _bei(i / n)];
  }

  final Tanzfigur figur;
  final double m;
  late final Offset Function(double t) _bei;
  late final List<Offset> linie;
  late final ({Tritt links, Tritt rechts}) start;
  final tritte = <({Tritt? links, Tritt? rechts})>[];

  /// Wohin man tippt: auf den Schuh, bei beiden dazwischen.
  Offset ziel(int i) {
    final t = tritte[i];
    return t.links == null ? t.rechts!.ort : (t.rechts == null ? t.links!.ort : (t.links!.ort + t.rechts!.ort) / 2);
  }
}

enum Tanzphase { ansage, vormachen, dran, danach }

enum Tanzereignis {
  /// Ein Schlag der Spieluhr.
  schlag,

  /// Jemand hat vorgetanzt.
  vor,

  /// Ein Schritt sitzt, genau im Takt oder gerade noch, oder er kam zu spät.
  genau,
  gut,
  spaet,

  /// Zu früh, oder der falsche Fuß.
  gestolpert,

  /// Die Verbeugung war zu kurz.
  zukurz,
  ansage,
  dran,
  gelobt,
  nochmal,
  geschafft,
}

/// Einen Tanz lernen, Figur für Figur: Erst tanzt jemand vor, dann ist man selbst dran. Die Spieluhr wartet, bis man
/// tritt; wer zu früh tritt, stolpert.
class TanzSpiel extends ChangeNotifier {
  TanzSpiel(this.szene) : figuren = [for (final f in szene.liste('figuren')) Tanzfigur(f)], sekunden = szene.zahl('takt', 0.62);

  final Map<String, Object?> szene;
  final List<Tanzfigur> figuren;

  /// So lang ist ein Schlag.
  final double sekunden;

  /// So weit neben dem Schlag darf ein Schritt liegen (in Schlägen), und so weit, wenn er ganz genau sitzen soll.
  static const breit = 0.4, genau = 0.17;

  /// Von so vielen Schritten muss einer im Takt sein, sonst tanzt man die Figur noch einmal.
  static const reicht = 0.6;

  int stand = 0, versuch = 0, tipps = 0, fehler = 0;
  Tanzphase phase = Tanzphase.ansage;

  /// Schläge seit dem Anfang der Figur, und welcher Schritt als Nächstes kommt.
  double uhr = 0;
  int naechster = 0;

  /// Sekunden in dieser Phase, seit dem letzten Stolpern, und wie lange das Lob stehen bleibt.
  double seit = 0, seitStolpern = 9, _bleibt = 3;
  double _wartet = 0, beugt = 0;
  bool _haelt = false, gefuehrt = false, _langsam = false;
  int imTakt = 0, _gesamt = 0, _treffer = 0;
  final _faellig = <(Tanzereignis, int)>[];

  bool get geschafft => stand >= figuren.length;
  bool get fertig => geschafft && seit > 1.4;
  Tanzfigur get figur => figuren[math.min(stand, figuren.length - 1)];
  Tanzschritt? get jetzt => phase == Tanzphase.dran && naechster < figur.schritte.length ? figur.schritte[naechster] : null;
  double get tempo => sekunden * (_langsam ? 1.45 : (versuch > 0 ? 1.15 : 1));

  /// Der nächste Schritt, bei dem man etwas tun muss.
  int? get ziel {
    if (phase != Tanzphase.dran) return null;
    for (var i = naechster; i < figur.schritte.length; i++) {
      if (figur.schritte[i].tut) return i;
    }
    return null;
  }

  /// 1 genau auf dem Schlag, dann abklingend.
  double get puls => uhr < -3 ? 0 : math.exp(-(uhr - uhr.floorToDouble()) * 4);

  void _phase(Tanzphase p) {
    phase = p;
    seit = 0;
    uhr = p == Tanzphase.dran ? -3.01 : -0.6;
    naechster = 0;
    _wartet = beugt = 0;
    _haelt = false;
    if (p == Tanzphase.dran) {
      imTakt = 0;
      _faellig.add((Tanzereignis.dran, stand));
    }
    if (p == Tanzphase.ansage) _faellig.add((Tanzereignis.ansage, stand));
  }

  /// Etwas überspringen: die Ansage, das Vortanzen oder das Lob.
  bool weiter() {
    if (geschafft) return false;
    switch (phase) {
      case Tanzphase.ansage when seit > 0.5:
        _phase(Tanzphase.vormachen);
      case Tanzphase.vormachen when uhr > 1:
        _phase(Tanzphase.dran);
      case Tanzphase.danach when seit > 1:
        _naechste();
      default:
        return false;
    }
    notifyListeners();
    return true;
  }

  /// Der Fuß geht hinunter. [seite] ist der Fuß, wenn man ihn selbst wählt: -1 links, 1 rechts, 0 beide.
  void tritt({int? seite}) {
    if (phase != Tanzphase.dran || geschafft) {
      weiter();
      return;
    }
    var i = naechster;
    if (i >= figur.schritte.length) return;
    // Am Ende einer Pause gilt der Tritt schon dem Schritt danach.
    if (!figur.schritte[i].tut) {
      if (i + 1 < figur.schritte.length && figur.schritte[i + 1].tut && uhr >= i + 1 - breit) {
        i = naechster = i + 1;
      } else {
        return _stolpere(i);
      }
    }
    final s = figur.schritte[i], ab = uhr - i + _wartet;
    if (seite != null && s != Tanzschritt.verbeugung && seite != (s == Tanzschritt.links ? -1 : s == Tanzschritt.rechts ? 1 : 0)) return _stolpere(i);
    if (ab < -breit) return _stolpere(i);
    if (s == Tanzschritt.verbeugung) {
      _haelt = true;
      return notifyListeners();
    }
    _sitzt(i, ab);
  }

  void _stolpere(int i) {
    if (seitStolpern > 0.35) {
      fehler++;
      _faellig.add((Tanzereignis.gestolpert, i));
    }
    seitStolpern = 0;
    notifyListeners();
  }

  void _sitzt(int i, double ab) {
    // Auf den ersten Schritt wartet die Musik, so lange man will.
    final recht = ab.abs() <= breit || i == 0;
    if (recht) imTakt++;
    _faellig.add((
      ab.abs() <= genau
          ? Tanzereignis.genau
          : recht
          ? Tanzereignis.gut
          : Tanzereignis.spaet,
      i,
    ));
    if (_wartet > 0 || uhr > i + breit * 0.5) uhr = i.toDouble() + 0.02;
    _wartet = beugt = 0;
    _haelt = false;
    naechster = i + 1;
    notifyListeners();
  }

  /// Der Fuß geht wieder hoch.
  void hoch() {
    if (!_haelt) return;
    _haelt = false;
    if (beugt < 0.9) {
      if (beugt > 0.12) _faellig.add((Tanzereignis.zukurz, naechster));
      beugt = 0;
    }
    notifyListeners();
  }

  /// Erst wird die Spieluhr langsamer. Beim zweiten Mal wird man geführt.
  void tipp() {
    if (geschafft) return;
    tipps++;
    if (phase != Tanzphase.dran) _phase(Tanzphase.dran);
    if (_langsam) gefuehrt = true;
    _langsam = true;
    notifyListeners();
  }

  void _naechste() {
    final anteil = imTakt / figur.zahl;
    if (anteil < reicht && !gefuehrt && versuch == 0) {
      versuch = 1;
      _phase(Tanzphase.dran);
      return;
    }
    _gesamt += figur.zahl;
    _treffer += gefuehrt ? 0 : imTakt;
    versuch = 0;
    gefuehrt = false;
    stand++;
    if (geschafft) {
      seit = 0;
      _faellig.add((Tanzereignis.geschafft, stand));
    } else {
      _phase(Tanzphase.ansage);
    }
  }

  List<(Tanzereignis, int)> schritt(double dt) {
    seit += dt;
    seitStolpern += dt;
    if (!geschafft) {
      switch (phase) {
        case Tanzphase.ansage:
          if (seit > 1.6) _phase(Tanzphase.vormachen);
        case Tanzphase.vormachen:
          final vor = uhr;
          uhr += dt / sekunden;
          if (uhr.floor() != vor.floor() && uhr >= 0) {
            final i = uhr.floor();
            _faellig.add((Tanzereignis.schlag, i));
            if (i < figur.schritte.length && figur.schritte[i].tut) _faellig.add((Tanzereignis.vor, i));
          }
          if (uhr > figur.schritte.length + 0.4) _phase(Tanzphase.dran);
        case Tanzphase.dran:
          _dran(dt / tempo);
        case Tanzphase.danach:
          if (seit > _bleibt) _naechste();
      }
    }
    final raus = [..._faellig];
    _faellig.clear();
    notifyListeners();
    return raus;
  }

  void _dran(double dt) {
    final vor = uhr, n = figur.schritte.length;
    if (_haelt) {
      beugt = math.min(1, beugt + dt / 1.1);
      if (beugt >= 1) {
        final i = naechster;
        _sitzt(i, 0);
      }
    }
    var weit = uhr + dt;
    if (naechster < n && figur.schritte[naechster].tut) {
      final grenze = naechster + 0.32;
      if (weit > grenze) {
        if (!_haelt) _wartet += weit - math.max(grenze, uhr);
        weit = math.max(grenze, uhr);
      }
    }
    uhr = weit;
    if (uhr.floor() != vor.floor() && uhr >= -3 && uhr < n + 1) _faellig.add((Tanzereignis.schlag, uhr.floor()));
    // Eine Pause vergeht von allein.
    if (naechster < n && !figur.schritte[naechster].tut && uhr >= naechster + 0.6) naechster++;
    if (gefuehrt && naechster < n && figur.schritte[naechster].tut && uhr >= naechster) {
      figur.schritte[naechster] == Tanzschritt.verbeugung && beugt < 1 ? _haelt = true : _sitzt(naechster, 0);
    }
    if (naechster >= n && uhr >= n - 0.3) {
      final gut = imTakt / figur.zahl >= reicht || gefuehrt || versuch > 0;
      phase = Tanzphase.danach;
      seit = 0;
      final sagt = gut ? figur.gut : figur.nochmal;
      _bleibt = sagt.isEmpty ? 1.4 : 1.6 + sagt.length / 17;
      _faellig.add((gut ? Tanzereignis.gelobt : Tanzereignis.nochmal, stand));
    }
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && _treffer >= _gesamt * 0.85 && fehler < 5
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );

  /// Ein kleines Menuett, das noch keiner kennt: acht Takte, dann von vorn.
  static const melodie = [
    [79, 83, 86], [84, 81, 78], [79, 74, 79], [76, 79, 84], //
    [83, 86, 91], [90, 86, 81], [84, 83, 81], [79, 78, 79],
  ];
  static const _grund = [55, 50, 55, 60, 55, 50, 57, 55];

  static int ton(int schlag) => melodie[(schlag ~/ 3) % 8][schlag % 3];

  /// Die Begleitung: auf die Eins der Grundton, dann zweimal leise darüber.
  static int bass(int schlag) => schlag < 0 ? 67 : _grund[(schlag ~/ 3) % 8] + (schlag % 3 == 0 ? 12 : 19);
}
