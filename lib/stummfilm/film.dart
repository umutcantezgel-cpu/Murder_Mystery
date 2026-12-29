import 'dart:math' as math;

import '../ohrenzeuge/band.dart' show Satz;
import 'noten.dart' show satz;

/// Was jemand (oder etwas) in einem Film von [ab] bis [bis] tut. Danach bleibt es dabei.
class Aktion {
  const Aktion(this.ab, this.bis, {this.was, this.x, this.y, this.links, this.g, this.dreh});
  final double ab, bis;

  /// Haltung; null lässt die alte.
  final String? was;

  /// Wohin, in Bildbreiten; [y] in Bildhöhen über dem Boden.
  final double? x, y;
  final bool? links;
  final double? g, dreh;
}

/// Eine Figur oder ein Ding im Bild.
class Darsteller {
  Darsteller(this.id, this.wer, {this.x = 0.5, this.y = 0, this.links = false, this.g = 1, this.ding = false, this.vorn = false});
  final String id, wer;
  final double x, y, g;
  final bool links, ding, vorn;
  final List<Aktion> aktionen = [];

  /// Wer es hält, ab wann und bis wann.
  final List<(double, double, String)> gehalten = [];

  /// Wann es im Bild ist; leer heißt immer.
  double von = -1e9, bis = 1e9;
}

/// Der Augenblick eines Darstellers.
typedef Stand = ({double x, double y, bool links, double g, double dreh, String was, String vorher, double misch, double fahrt});

extension Jetzt on Darsteller {
  Stand bei(double t) {
    var ox = x, oy = y, og = g, od = 0.0, ol = links, was = 'steht', vorher = 'steht', seit = -9.0, fahrt = 0.0;
    for (final a in aktionen) {
      if (t < a.ab) break;
      final n = a.bis <= a.ab ? 1.0 : ((t - a.ab) / (a.bis - a.ab)).clamp(0.0, 1.0);
      if (a.x case final zx?) {
        final von = ox;
        ox = von + (zx - von) * n;
        if (n < 1) {
          fahrt = (zx - von) / (a.bis - a.ab);
          if (a.links == null && zx != von) ol = zx < von;
        } else {
          fahrt = 0;
          if (a.links == null && zx != von) ol = zx < von;
        }
      }
      if (a.y case final zy?) oy = oy + (zy - oy) * (a.was == 'springt' ? math.sin(n * math.pi / 2) : n);
      if (a.g case final zg?) og = og + (zg - og) * n;
      if (a.dreh case final zd?) od = od + (zd - od) * n;
      if (a.links case final l?) ol = l;
      if (a.was case final w?) {
        if (w != was) {
          vorher = was;
          seit = a.ab;
        }
        was = w;
      }
    }
    return (x: ox, y: oy, links: ol, g: og, dreh: od, was: was, vorher: vorher, misch: ((t - seit) / 0.45).clamp(0.0, 1.0), fahrt: fahrt);
  }
}

/// Eine Szene: ein Bild, seine Leute und alles, was darin nach Schlägen geschieht.
class Szene {
  Szene(this.kulisse, this.ton);
  final String kulisse;

  /// Farbe des Films: `nacht`, `gold`, `rot`, `gruen`, `rosa`, `sepia`, `lila`.
  final String ton;

  /// Der Zwischentitel davor.
  Satz karte = Satz.leer;

  /// Länge in Schlägen.
  double laenge = 64;

  /// Wofür Musik gebraucht wird: Stimmung → 1 bis 3.
  final Map<String, int> will = {};

  /// Die drei Blätter auf dem Notenpult.
  List<String> pult = [];

  /// Wunschtempo ab einem Schlag, 1 ist das Tempo auf dem Blatt.
  final List<(double, double)> fahrt = [(0, 1.0)];
  final List<Darsteller> leute = [];

  /// Schlag, Geräusch hinter der Leinwand.
  final List<(double, String)> akzente = [];

  /// Generalpausen und Wirbel, von bis.
  final List<(double, double)> pausen = [], wirbel = [];

  /// Schwenk der Kamera: ab, bis, wohin.
  final List<(double, double, double)> kamera = [];

  /// Nahaufnahme: ab, bis, wen, wie nah.
  final List<(double, double, String, double)> nah = [];

  /// Farbe ab einem Schlag.
  final List<(double, String)> licht = [];

  /// Regen, Schnee, Funken, Federn: was, ab, bis.
  final List<(String, double, double)> wetter = [];

  /// Wer am Ende in der Blende bleibt.
  String? blende;

  /// Hier fehlen Bilder: Schlag, an dem der Film springt.
  double? schnitt;

  /// Dasselbe Bild mit einer anderen Tafel davor und anderen Blättern auf dem Pult.
  Szene umgeklebt(Satz karte, List<String> pult, {String? ton, Map<String, int>? will, List<(double, double)>? fahrt}) => Szene(kulisse, ton ?? this.ton)
    ..karte = karte
    ..pult = pult
    ..laenge = laenge
    ..will.addAll(will ?? this.will)
    ..fahrt.setAll(0, (fahrt ?? this.fahrt).take(1))
    ..fahrt.addAll((fahrt ?? this.fahrt).skip(1))
    ..leute.addAll(leute)
    ..akzente.addAll(akzente)
    ..pausen.addAll(pausen)
    ..wirbel.addAll(wirbel)
    ..kamera.addAll(kamera)
    ..nah.addAll(nah)
    ..licht.addAll(licht)
    ..wetter.addAll(wetter)
    ..blende = blende;

  int passung(Set<String> tags) => tags.fold(0, (m, t) => math.max(m, will[t] ?? 0));

  double kameraBei(double t) {
    var x = 0.0;
    for (final (a, b, z) in kamera) {
      if (t < a) break;
      x += (z - x) * (b <= a ? 1 : ((t - a) / (b - a)).clamp(0.0, 1.0));
    }
    return x;
  }

  double fahrtBei(double t) => fahrt.lastWhere((f) => f.$1 <= t, orElse: () => fahrt.first).$2;
  String tonBei(double t) => licht.lastWhere((l) => l.$1 <= t, orElse: () => (0, ton)).$2;
}

/// Liest eine Szene aus ihren Zeilen (`docs/STUMMFILM.md` erklärt sie).
class Szenenleser {
  Szenenleser(this.szene);
  final Szene szene;

  static final _zeit = RegExp(r'^(\d+(?:\.\d+)?)(?:-(\d+(?:\.\d+)?))?$');

  Darsteller _wer(String id) => szene.leute.firstWhere((l) => l.id == id, orElse: () => throw FormatException('Wer ist „$id“?'));

  void lies(String zeile) {
    final t = zeile.split(RegExp(r'\s+'));
    final m = _zeit.firstMatch(t.first);
    if (m != null) return _aktion(double.parse(m[1]!), m[2] == null ? null : double.parse(m[2]!), t.sublist(1), zeile);
    final rest = zeile.substring(t.first.length).trim();
    (double, double) spanne(String s) {
      final m = _zeit.firstMatch(s) ?? (throw FormatException(zeile));
      return (double.parse(m[1]!), double.parse(m[2] ?? m[1]!));
    }

    switch (t.first) {
      case 'karte':
        szene.karte = satz(rest);
      case 'laenge':
        szene.laenge = double.parse(rest);
      case 'will':
        for (var i = 1; i < t.length; i += 2) {
          szene.will[t[i]] = int.parse(t[i + 1]);
        }
      case 'pult':
        szene.pult = t.sublist(1);
      case 'tempo':
        // `tempo 1.1` gilt von Anfang an, `tempo 40 1.3` ab Schlag 40.
        if (t.length == 2) {
          szene.fahrt[0] = (0, double.parse(t[1]));
        } else {
          szene.fahrt.add((double.parse(t[1]), double.parse(t[2])));
        }
      case 'figur' || 'ding':
        // figur <kennung>[=<puppe>] x [y] [<|>] [g 1.2] [vorn]
        final n = t[1].split('=');
        var x = 0.5, y = 0.0, g = 1.0, links = false, vorn = false;
        for (var i = 2; i < t.length; i++) {
          switch (t[i]) {
            case '<':
              links = true;
            case '>':
              links = false;
            case 'vorn':
              vorn = true;
            case 'x':
              x = double.parse(t[++i]);
            case 'y':
              y = double.parse(t[++i]);
            case 'g':
              g = double.parse(t[++i]);
            default:
              x = double.parse(t[i]);
          }
        }
        szene.leute.add(Darsteller(n.first, n.last, x: x, y: y, links: links, g: g, ding: t.first == 'ding', vorn: vorn));
      case '!':
        szene.akzente.add((double.parse(t[1]), t[2]));
      case 'pause':
        szene.pausen.add(spanne(t[1]));
      case 'wirbel':
        szene.wirbel.add(spanne(t[1]));
      case 'kamera':
        final (a, b) = spanne(t[1]);
        szene.kamera.add((a, b, double.parse(t[2])));
      case 'nah':
        final (a, b) = spanne(t[1]);
        szene.nah.add((a, b, t[2], t.length > 3 ? double.parse(t[3]) : 2.2));
      case 'licht':
        szene.licht.add((double.parse(t[1]), t[2]));
      case 'regen' || 'schnee' || 'funken' || 'federn' || 'voegel' || 'konfetti' || 'rauch':
        final (a, b) = t.length > 1 ? spanne(t[1]) : (0.0, 1e9);
        szene.wetter.add((t.first, a, b));
      case 'blende':
        szene.blende = t[1];
      case 'schnitt':
        szene.schnitt = double.parse(t[1]);
      default:
        throw FormatException('Film: $zeile');
    }
  }

  void _aktion(double ab, double? bis, List<String> t, String zeile) {
    final d = _wer(t.first);
    String? was;
    double? x, y, g, dreh;
    bool? links;
    for (var i = 1; i < t.length; i++) {
      switch (t[i]) {
        case 'x':
          x = double.parse(t[++i]);
        case 'y':
          y = double.parse(t[++i]);
        case 'g':
          g = double.parse(t[++i]);
        case 'dreh':
          dreh = double.parse(t[++i]);
        case '<':
          links = true;
        case '>':
          links = false;
        case 'haelt':
          // 8-20 spatz haelt laterne
          _wer(t[++i]).gehalten.add((ab, bis ?? 1e9, d.id));
          return;
        case 'da':
          d.von = ab;
          return;
        case 'weg':
          d.bis = ab;
          return;
        default:
          if (was != null) throw FormatException('Film: $zeile');
          was = t[i];
      }
    }
    final a = Aktion(ab, bis ?? ab, was: was, x: x, y: y, links: links, g: g, dreh: dreh);
    if (d.aktionen.isNotEmpty && d.aktionen.last.ab > ab) throw FormatException('Film: „$zeile“ steht nicht in der Reihe');
    d.aktionen.add(a);
  }
}
