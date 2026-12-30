import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Was an einer Leitung hängen kann. Für jedes gibt es ein Zimmer in `bild/stromgeraete.dart`.
enum Stromgeraet {
  kuehlschrank('quelle_kuehlung'),
  fahrstuhl('quelle_brummen'),
  laterne('quelle_neon'),
  heizkessel('quelle_kessel'),
  klingel(''),
  radio('quelle_rauschen'),
  waschmaschine('quelle_waschmaschine'),
  ventilator('quelle_laufband'),
  aquarium('quelle_brunnen'),
  eisenbahn('quelle_umspulen'),
  fernseher('quelle_fernseher'),
  baum('');

  const Stromgeraet(this.klang);

  /// Was man im Haus hört, solange es läuft.
  final String klang;
}

enum Dreh { drin, draussen, zurueck, fort }

/// Eine Sicherung aus Porzellan, ihr Zettel und was an ihrer Leitung hängt.
class Leitung {
  Leitung(this.nr, Map<String, Object?> j)
    : geraet = Stromgeraet.values.asNameMap()[j.text('geraet')] ?? Stromgeraet.laterne,
      name = j.text('name'),
      zettel = j.text('zettel'),
      aus = j.text('aus');

  final int nr;
  final Stromgeraet geraet;

  /// Was auf dem Schild steht, was auf dem Zettel steht, und was man sieht, wenn die Sicherung draußen ist.
  final String name, zettel, aus;

  /// Wie weit herausgedreht: null sitzt fest, eins ist draußen.
  double dreh = 0;
  Dreh lage = Dreh.drin;

  /// Wie lange niemand mehr daran gedreht hat, und wie lange sie schon draußen ist.
  double ruht = 9, draussen = 0;

  /// Welches Schild daran hängt: die Nummer seiner Leitung. [fest], wenn es stimmt.
  int? schild;
  bool fest = false;

  /// Hat man schon gesehen, was ausgeht?
  bool gesehen = false;

  /// Wie hell es im Zimmer ist. Es flackert, wenn die Sicherung nur noch halb sitzt.
  double hell = 1, seitAus = 99, seitFest = 99, seitNein = 99;
}

enum Stromding { rastet, falschherum, haengt, heim, gesehen, passt, nein, zurueck, zuletzt, falsche, geschafft }

/// Der Sicherungskasten eines Hauses. Man hängt die Schilder dorthin, wo man sie vermutet, dreht die Sicherung heraus und sieht
/// nach, wo es im Haus dunkel wird. Stimmt es, bleibt das Schild hängen. Zum Schluss bleibt eine Sicherung draußen.
class HausstromSpiel extends ChangeNotifier {
  HausstromSpiel(this.szene) {
    leitungen = [for (final (i, j) in szene.liste('leitungen').indexed) Leitung(i, j)];
    final namen = [for (final n in szene.text('haus').split(',')) n.trim()], alle = [for (final l in leitungen) l.geraet.name];
    zimmer = namen.length == alle.length && namen.toSet().containsAll(alle) ? [for (final n in namen) alle.indexOf(n)] : _gemischt(leitungen.length);
    final z = Stromgeraet.values.asNameMap()[szene.text('zuletzt')];
    ziel = z == null ? null : leitungen.where((l) => l.geraet == z).firstOrNull;
  }

  /// Nie dieselbe Reihenfolge wie im Kasten.
  static List<int> _gemischt(int n) => switch (n) {
    2 => const [1, 0],
    3 => const [1, 2, 0],
    4 => const [2, 0, 3, 1],
    5 => const [3, 0, 4, 2, 1],
    6 => const [2, 4, 0, 5, 1, 3],
    _ => [for (var i = 0; i < n; i++) (i + 1) % n],
  };

  final Map<String, Object?> szene;
  late final List<Leitung> leitungen;

  /// Welche Leitung in welchem Zimmer endet, von links oben nach rechts unten.
  late final List<int> zimmer;

  /// Diese Sicherung bleibt am Ende draußen.
  late final Leitung? ziel;

  /// So weit muss man insgesamt drehen, bis sie draußen ist.
  static const ganz = 2.3 * math.pi;

  /// Ab hier wackelt der Kontakt.
  static const lose = 0.5;

  /// So lange bleibt sie draußen, bis sie von selbst wieder hineingeht.
  static const schauzeit = 2.4;

  int irrtum = 0, blicke = 0, tipps = 0;
  bool geschafft = false, sucht = false;
  double vorbei = 0;
  double _rechts = 0;

  /// Was ein Tipp gerade vormacht.
  Leitung? vorgemacht;

  bool get alleFest => leitungen.every((l) => l.fest);
  bool get fertig => geschafft && vorbei > 1.4;
  int get gefunden => leitungen.where((l) => l.fest).length;

  /// Wo hängt das Schild von [s]? Null, wenn noch im Zimmer.
  Leitung? traeger(Leitung s) => leitungen.where((l) => l.schild == s.nr).firstOrNull;

  /// Eine Sicherung, die gerade draußen oder auf dem Weg zurück ist.
  Leitung? get offene => leitungen.where((l) => l.lage != Dreh.drin && l.lage != Dreh.fort).firstOrNull;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + math.max(0, blicke - 1) + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  /// Hängt das Schild von [s] an die Sicherung [an], oder zurück in sein Zimmer.
  Stromding? haenge(Leitung s, Leitung? an) {
    final alt = traeger(s);
    if (geschafft || s.fest && alt != null || (an?.fest ?? false)) return null;
    if (an == alt && an != null) return null;
    final dort = an?.schild;
    alt?.schild = null;
    an?.schild = s.nr;
    // Was dort hing, tauscht den Platz.
    if (dort != null) alt?.schild = dort;
    notifyListeners();
    return an == null ? Stromding.heim : Stromding.haengt;
  }

  /// Dreht an [l], links herum ist auf. [w] im Bogenmaß, nach links negativ wie auf dem Bildschirm.
  void drehe(Leitung l, double w, void Function(Stromding was, Leitung l) melde) {
    if (geschafft || l.lage != Dreh.drin) return;
    // Es ist immer nur eine draußen.
    for (final o in leitungen) {
      if (o.lage != Dreh.draussen) continue;
      o.lage = Dreh.zurueck;
      melde(Stromding.zurueck, o);
    }
    if (w > 0 && l.dreh <= 0) {
      _rechts += w;
      if (_rechts > 2.4) {
        _rechts = -9;
        melde(Stromding.falschherum, l);
      }
      return;
    }
    if (w < 0) _rechts = math.min(_rechts, 0);
    final vorher = l.dreh;
    l
      ..dreh = (l.dreh - w / ganz).clamp(0.0, 1.0)
      ..ruht = 0;
    if ((vorher * 12).floor() != (l.dreh * 12).floor()) melde(Stromding.rastet, l);
    if (l.dreh >= 1) _heraus(l, melde);
    notifyListeners();
  }

  void _heraus(Leitung l, void Function(Stromding was, Leitung l) melde) {
    l
      ..lage = Dreh.draussen
      ..draussen = 0
      ..seitAus = 0;
    if (sucht) {
      if (l == ziel) {
        l.lage = Dreh.fort;
        geschafft = true;
        return melde(Stromding.geschafft, l);
      }
      irrtum++;
      return melde(Stromding.falsche, l);
    }
    if (l.fest) return melde(Stromding.gesehen, l);
    final s = l.schild;
    if (s == null) {
      if (!l.gesehen) blicke++;
      l.gesehen = true;
      return melde(Stromding.gesehen, l);
    }
    l.gesehen = true;
    if (s == l.nr) {
      l
        ..fest = true
        ..seitFest = 0;
      return melde(Stromding.passt, l);
    }
    irrtum++;
    l.schild = null;
    leitungen[s].seitNein = 0;
    melde(Stromding.nein, l);
  }

  /// Der nächste Schritt wird vorgemacht: erst das richtige Schild, dann das Drehen.
  Leitung? tipp() {
    if (geschafft || offene != null || vorgemacht != null) return null;
    tipps++;
    final l = sucht ? ziel! : leitungen.where((l) => !l.fest).firstOrNull;
    if (l == null) return null;
    if (sucht || l.schild == l.nr) {
      vorgemacht = l;
    } else {
      haenge(l, l);
    }
    notifyListeners();
    return l;
  }

  static double _flackern(double t, int i) => math.sin(t * 31 + i * 2.1) * math.sin(t * 47.3 + i) > 0.1 ? 1 : 0.15;

  void schritt(double dt, double t, void Function(Stromding was, Leitung l) melde, {Leitung? gefasst}) {
    if (geschafft) vorbei += dt;
    if (vorgemacht case final v?) {
      drehe(v, -dt * 6.5, melde);
      if (v.lage != Dreh.drin) vorgemacht = null;
    }
    for (final l in leitungen) {
      l
        ..seitAus += dt
        ..seitFest += dt
        ..seitNein += dt
        ..ruht += dt;
      switch (l.lage) {
        case Dreh.draussen:
          l.draussen += dt;
          if (l.draussen > schauzeit && gefasst != l) {
            l.lage = Dreh.zurueck;
            melde(Stromding.zurueck, l);
          }
        case Dreh.zurueck:
          l.dreh = math.max(0, l.dreh - dt * 1.7);
          if (l.dreh == 0) {
            l.lage = Dreh.drin;
            if (alleFest && !sucht && offene == null) {
              if (ziel == null) {
                geschafft = true;
                melde(Stromding.geschafft, l);
              } else {
                sucht = true;
                melde(Stromding.zuletzt, l);
              }
            }
          }
        case Dreh.drin:
          // Halb lose bleibt sie nicht lange.
          if (l.dreh > 0 && l.ruht > 3.5 && gefasst != l && vorgemacht != l) l.dreh = math.max(0, l.dreh - dt * 0.7);
        case Dreh.fort:
      }
      final soll = switch (l.lage) {
        Dreh.draussen || Dreh.fort => 0.0,
        _ => l.dreh <= lose ? 1.0 : _flackern(t, l.nr) * (1 - 0.6 * (l.dreh - lose) / (1 - lose)),
      };
      l.hell += (soll - l.hell) * (1 - math.exp(-dt * (soll < l.hell ? 34 : 12)));
    }
  }
}
