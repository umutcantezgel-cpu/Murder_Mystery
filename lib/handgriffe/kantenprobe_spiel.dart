import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Womit man Papier kleiner macht. Jedes Werkzeug lässt eine eigene Kante zurück.
enum Kantenart {
  /// Glatt und gerade, nur zwischen zwei Schnitten hopst es.
  schere(krumm: 0.12, hopser: true),

  /// Glatt und gerade, ohne alles.
  messer(krumm: 0.02),

  /// Am Lineal gerissen: gerade, ein kurzer Pelz, und oben ein Bleistiftpunkt.
  lineal(krumm: 0.05, pelz: 1, punkt: true),

  /// Mit der Hand gerissen: krumm und mit einem breiten Pelz.
  hand(krumm: 1.5, pelz: 2),

  /// Gefaltet, glattgestrichen, abgerissen: gerade, ein kurzer Pelz und eine glänzende Falte.
  falz(krumm: 0.09, pelz: 1, falte: true),

  /// Mit Wasser aufgeweicht und auseinandergezogen: lange, weiche Fasern.
  wasser(krumm: 0.5, pelz: 3),

  /// Mit dem Zackenrad: wie eine Briefmarke.
  zacken(krumm: 0.02, zaehne: true),

  /// Eine Schere, die aussieht wie ein Kranich: gerade wie am Lineal, nur die Scharte im Schnabel hüpft, immer an derselben Stelle.
  kranich(krumm: 0.03, scharte: true),

  /// Die schwere Schere aus der Küche: große krumme Bögen, und überall kleben Schuppen.
  fisch(krumm: 1.6, schuppen: true),

  /// Die Stickschere: ein zierlicher kleiner Bogen neben dem anderen.
  stick(krumm: 0.25, boegen: true),

  /// Abgebissen: große Bissen, kleine Zähne, und feucht ist es auch.
  gebiss(krumm: 2.2, pelz: 2, biss: true);

  const Kantenart({
    required this.krumm,
    this.pelz = 0,
    this.hopser = false,
    this.punkt = false,
    this.falte = false,
    this.zaehne = false,
    this.scharte = false,
    this.schuppen = false,
    this.boegen = false,
    this.biss = false,
  });

  /// Wie weit die Kante von einer Geraden abweicht, in Millimetern.
  final double krumm;

  /// Null ist glatt, drei sind lange Fasern.
  final int pelz;
  final bool hopser, punkt, falte, zaehne, scharte, schuppen, boegen, biss;

  /// So oft klappt es auf dem Weg über das Blatt zu. Null: Es reißt.
  int get schnipps => switch (this) {
    schere => 6,
    zacken => 14,
    kranich => 2,
    fisch => 4,
    stick => 18,
    gebiss => 3,
    _ => 0,
  };

  bool get gerade => krumm < 0.3;
}

/// Woran man sieht, dass zwei Kanten nicht von demselben Werkzeug sind. Immer von der Probe aus gesagt.
enum Kantenunterschied { zuGlatt, zuPelzig, zuKrumm, zuGerade, zacken, keineZacken, schuppen, keineSchuppen, biss, keinBiss, boegen, keineBoegen, scharte, keineScharte, falte, keineFalte, hopser, keinHopser, faserLang, faserKurz }

/// Eine Kante, [breit] Millimeter lang. Derselbe [samen] gibt immer dieselbe.
class Kantenform {
  Kantenform(this.art, int samen, {this.hand}) : _z = math.Random(samen * 31 + art.index) {
    _phase = [for (var i = 0; i < 9; i++) _z.nextDouble() * 2 * math.pi];
    var x = 0.0;
    while (x < breit) {
      schnitte.add((x, (_z.nextDouble() - 0.5) * 0.12, schnitte.isEmpty ? 0 : (schnitte.length.isEven ? 1 : -1) * (0.26 + _z.nextDouble() * 0.2)));
      x += 9 + _z.nextDouble() * 3.4;
    }
    for (var x = 5.0 + _z.nextDouble() * 5; x < breit; x += 13 + _z.nextDouble() * 5) {
      punkte.add(x);
    }
    _koernung = Float32List.fromList([for (var i = 0; i < breit * 12 + 2; i++) _z.nextDouble() * 2 - 1]);
    if (art.boegen || art.biss) {
      for (var x = -_z.nextDouble() * (art.biss ? 9 : 2); x < breit;) {
        final b = art.biss ? 15 + _z.nextDouble() * 5 : 2.7 + _z.nextDouble() * 1.3;
        boegen.add((x, b));
        x += b;
      }
    }
  }

  static const breit = 60.0;
  final Kantenart art;
  final math.Random _z;

  /// So ist die Hand wirklich gefahren: eine Abweichung je Millimeter.
  final List<double>? hand;
  late final List<double> _phase;
  late final Float32List _koernung;

  /// Anfang, Neigung und Versatz jedes Scherenschnitts.
  final schnitte = <(double, double, double)>[];

  /// Anfang und Breite jedes kleinen Bogens oder jedes Bissens.
  final boegen = <(double, double)>[];

  /// Hier hüpft die Scharte. Immer hier, bei jedem Blatt.
  static const scharten = [14.5, 46.5];

  /// Hier liegen die Bleistiftpunkte.
  final punkte = <double>[];

  double korn(double x) {
    final i = (x * 12).clamp(0, _koernung.length - 2).toDouble(), n = i.floor();
    return _koernung[n] + (_koernung[n + 1] - _koernung[n]) * (i - n);
  }

  double _welle(double x, double k) => math.sin(x * 0.21 * k + _phase[0]) * 0.55 + math.sin(x * 0.47 * k + _phase[1]) * 0.3 + math.sin(x * 1.1 * k + _phase[2]) * 0.15;

  /// Wie weit das Papier an der Stelle [x] über die gedachte Linie hinausreicht.
  double tiefe(double x) => switch (art) {
    Kantenart.schere => _schnitt(x),
    Kantenart.messer => 0.015 * _welle(x, 1),
    Kantenart.lineal => 0.05 * _welle(x, 2) + 0.07 * korn(x),
    Kantenart.falz => 0.05 * _welle(x, 1.4) + 0.08 * korn(x) + (korn(x * 0.37) > 0.8 ? -0.3 : 0),
    Kantenart.hand => (hand == null ? 1.5 * _welle(x, 1) : _handweg(x)) + 0.4 * _welle(x, 4) + 0.2 * korn(x),
    Kantenart.wasser => 0.5 * _welle(x, 1.6) + 0.16 * korn(x),
    Kantenart.kranich => 0.02 * _welle(x, 1) + _hopser(x),
    Kantenart.fisch => 2.5 * (math.sin(x * 0.17 + _phase[3]).abs() - 0.5) + 0.35 * _welle(x, 1.5),
    Kantenart.stick => _bogen(x, (u) => 0.58 * math.sin(u * math.pi) - 0.14),
    Kantenart.gebiss => _bogen(x, (u) => 1.8 - 3.9 * math.sqrt(math.max(0, 1 - math.pow(u * 2 - 1, 2))) + 0.34 * math.sin(u * 8 * math.pi).abs()) + 0.12 * korn(x),
    Kantenart.zacken => 0.62 - 1.24 * math.sqrt(math.max(0, 1 - math.pow(((x / 1.9) % 1 - 0.5) * 2 / 0.74, 2))),
  };

  double _hopser(double x) {
    for (final s in scharten) {
      final u = x - s;
      if (u > -0.3 && u < 2.1) return u < 0 ? -0.22 * (u / 0.3 + 1) : 0.54 * (1 - u / 2.1);
    }
    return 0;
  }

  double _bogen(double x, double Function(double u) wie) {
    final (a, b) = boegen.lastWhere((w) => w.$1 <= x, orElse: () => boegen.first);
    return wie(((x - a) / b).clamp(0, 1).toDouble());
  }

  double _handweg(double x) {
    final h = hand!, i = (x / breit * (h.length - 1)).clamp(0, h.length - 1.001).toDouble(), n = i.floor();
    return h[n] + (h[n + 1] - h[n]) * (i - n) + 0.7 * _welle(x, 1);
  }

  double _schnitt(double x) {
    var y = 0.0;
    for (final (i, (a, neigung, versatz)) in schnitte.indexed) {
      if (x < a) break;
      final e = i + 1 < schnitte.length ? schnitte[i + 1].$1 : breit;
      y = versatz * (1 - (x - a) / (e - a)) + neigung * math.sin((x - a) / (e - a) * math.pi);
    }
    return y;
  }
}

/// Ein Stück Papier, von dem man wissen will, womit es abgetrennt wurde.
class Beweiskante {
  Beweiskante(this.nr, Map<String, Object?> j)
    : art = Kantenart.values.asNameMap()[j['art']] ?? Kantenart.schere,
      name = '${j['name'] ?? ''}',
      zeile = '${j['zeile'] ?? ''}',
      text = '${j['text'] ?? ''}';

  final int nr;
  final Kantenart art;

  /// Schild, der Rest einer Zeile, der noch darauf steht, und was man liest, wenn man es weiß.
  final String name, zeile, text;
  late final form = Kantenform(art, 7 + nr * 5);
  bool erkannt = false;
}

enum Kantending { schnipp, hopst, reisst, probe, passt, anders, ohneProbe, alle, zettel, letzter, fertig }

/// Mit jedem Werkzeug selbst eine Kante machen und unter der Lupe vergleichen, bis man weiß, womit ein altes Papier abgetrennt wurde.
class KantenSpiel extends ChangeNotifier {
  KantenSpiel(this.szene) {
    kanten = [for (final (i, k) in szene.liste('kanten').indexed) Beweiskante(i, k)];
    werkzeuge = [for (final w in szene.worte('werkzeuge')) Kantenart.values.byName(w)];
    nochmal = szene.worte('nochmal');
  }

  final Map<String, Object?> szene;
  late final List<Beweiskante> kanten;
  late final List<Kantenart> werkzeuge;

  /// Danach macht man es noch ein paar Mal genauso, und auf jedem Blatt steht etwas.
  late final List<String> nochmal;
  int gemacht = 0;

  /// Womit man gerade arbeitet, und wie weit das Papier schon getrennt ist.
  Kantenart? werkzeug;
  double fort = 0;
  final _weg = <double>[];
  int _schnipp = 0;
  bool _reisst = false;

  /// Die eigenen Kanten, je Werkzeug eine.
  final proben = <Kantenart, Kantenform>{};
  int _samen = 100;

  /// Diese Kante liegt gerade unter der Lupe neben der alten.
  Kantenart? daneben;
  bool falsch = false;
  double seitProbe = 9, seitDaneben = 9, seitGanz = 0;
  int tipps = 0, hilfe = 0, fehler = 0;

  static const vergleicht = 1.5;

  Beweiskante? get jetzt => kanten.where((k) => !k.erkannt).firstOrNull;
  int get erkannt => kanten.where((k) => k.erkannt).length;
  bool get alleErkannt => kanten.every((k) => k.erkannt);
  bool get geschafft => alleErkannt && gemacht >= nochmal.length;
  bool get fertig => geschafft && seitGanz > 1.6;

  /// Die alte Kante ist erkannt, jetzt noch ein paar Zettel auf dieselbe Weise.
  bool get wiederholt => alleErkannt && !geschafft;
  bool get laeuft => seitDaneben < vergleicht;
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));

  /// [w] in die Hand nehmen. Ein angefangener Schnitt beginnt von vorn.
  bool nimm(Kantenart w) {
    if (geschafft || laeuft || wiederholt && w != kanten.last.art) return false;
    if (werkzeug == w) return true;
    werkzeug = w;
    _vonVorn();
    hilfe = 0;
    notifyListeners();
    return true;
  }

  void _vonVorn() {
    fort = 0;
    _weg.clear();
    _schnipp = 0;
    _reisst = false;
  }

  /// Das Werkzeug ist bei [x] (0 bis 1) und um [y] Millimeter neben der Linie.
  Kantending? fahre(double x, double y) {
    final w = werkzeug;
    if (w == null || geschafft || laeuft || seitProbe < 0.7) return null;
    // Es geht nur weiter, wo es aufgehört hat.
    if (x <= fort || x > fort + 0.3) return null;
    final vorher = fort;
    fort = math.min(1, x);
    while (_weg.length < fort * 60) {
      _weg.add(y.clamp(-3, 3));
    }
    hilfe = 0;
    notifyListeners();
    if (fort >= 0.985) return _durch();
    if (w.scharte && Kantenform.scharten.any((s) => vorher * Kantenform.breit < s && fort * Kantenform.breit >= s)) return Kantending.hopst;
    if (w.schnipps > 0) {
      final n = (fort * w.schnipps + 0.5).floor();
      if (n > _schnipp) {
        _schnipp = n;
        return Kantending.schnipp;
      }
    } else if (!_reisst && fort > 0.05) {
      _reisst = true;
      return Kantending.reisst;
    }
    return null;
  }

  Kantending _durch() {
    final w = werkzeug!;
    seitProbe = 0;
    if (wiederholt) {
      gemacht++;
      _vonVorn();
      notifyListeners();
      return geschafft ? Kantending.letzter : Kantending.zettel;
    }
    proben[w] = Kantenform(w, _samen++, hand: w == Kantenart.hand && _weg.length > 10 ? [..._weg] : null);
    _vonVorn();
    notifyListeners();
    return Kantending.probe;
  }

  /// Die eigene Kante neben die alte legen.
  Kantending? lege(Kantenart w) {
    final j = jetzt;
    if (j == null || laeuft) return null;
    if (!proben.containsKey(w)) return Kantending.ohneProbe;
    daneben = w;
    seitDaneben = 0;
    hilfe = 0;
    falsch = w != j.art;
    if (falsch) {
      fehler++;
      notifyListeners();
      return Kantending.anders;
    }
    j.erkannt = true;
    werkzeug = alleErkannt && nochmal.isNotEmpty ? w : null;
    _vonVorn();
    notifyListeners();
    return alleErkannt ? Kantending.alle : Kantending.passt;
  }

  /// Woran man sieht, dass [probe] nicht dieselbe Kante ist wie [alt].
  static Kantenunterschied unterschied(Kantenart alt, Kantenart probe) {
    if (probe.zaehne) return Kantenunterschied.zacken;
    if (alt.zaehne) return Kantenunterschied.keineZacken;
    if (probe.schuppen) return Kantenunterschied.schuppen;
    if (alt.schuppen) return Kantenunterschied.keineSchuppen;
    if (probe.biss) return Kantenunterschied.biss;
    if (alt.biss) return Kantenunterschied.keinBiss;
    if (probe.boegen) return Kantenunterschied.boegen;
    if (alt.boegen) return Kantenunterschied.keineBoegen;
    if (probe.scharte) return Kantenunterschied.scharte;
    if (alt.scharte) return Kantenunterschied.keineScharte;
    if (alt.pelz > 0 && probe.pelz == 0) return Kantenunterschied.zuGlatt;
    if (alt.pelz == 0 && probe.pelz > 0) return Kantenunterschied.zuPelzig;
    if (alt.pelz != probe.pelz && (alt.pelz == 3 || probe.pelz == 3)) return probe.pelz == 3 ? Kantenunterschied.faserLang : Kantenunterschied.faserKurz;
    if (alt.gerade && !probe.gerade) return Kantenunterschied.zuKrumm;
    if (!alt.gerade && probe.gerade) return Kantenunterschied.zuGerade;
    if (probe.falte) return Kantenunterschied.falte;
    if (alt.falte) return Kantenunterschied.keineFalte;
    return probe.hopser ? Kantenunterschied.hopser : Kantenunterschied.keinHopser;
  }

  /// Die Kante, die gerade noch unter der Lupe zu sehen ist.
  Beweiskante get gezeigt => laeuft && !falsch ? kanten.lastWhere((k) => k.erkannt && k.art == daneben, orElse: () => kanten.last) : (jetzt ?? kanten.last);

  Kantending? tipp() {
    final j = jetzt;
    if (geschafft || laeuft || seitProbe < 0.7) return null;
    if (hilfe == 0) {
      tipps++;
      hilfe = 1;
      notifyListeners();
      return null;
    }
    if (j == null) {
      fort = 1;
      return _durch();
    }
    if (proben.containsKey(j.art)) return lege(j.art);
    werkzeug = j.art;
    _vonVorn();
    fort = 1;
    return _durch();
  }

  bool schritt(double dt, void Function(Kantending was) melde) {
    final lief = laeuft;
    seitProbe += dt;
    seitDaneben += dt;
    if (lief && !laeuft && falsch) daneben = null;
    if (geschafft && seitGanz < 5) {
      final zu = fertig;
      if (!laeuft) seitGanz += dt;
      if (fertig && !zu) melde(Kantending.fertig);
    }
    notifyListeners();
    return true;
  }
}
