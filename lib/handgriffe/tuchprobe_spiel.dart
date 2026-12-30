import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was eine Hand mit geschlossenen Augen merkt, in dieser Reihenfolge.
enum Tuchgefuehl { waerme, gewicht, faden, ende }

/// Tücher und wie sie sich anfühlen.
enum Tuchart {
  boa(waerme: 'warm', gewicht: 'leicht', faden: 'federn', ende: 'flaum', spalten: 1, reihen: 22),
  seide(waerme: 'kuehl', gewicht: 'leicht', faden: 'glatt', ende: 'saum', spalten: 11, reihen: 20),
  tischdecke(waerme: 'kuehl', gewicht: 'schwer', faden: 'grob', ende: 'quaste', spalten: 12, reihen: 17, fransen: 4, strang: 3),
  stola(waerme: 'warm', gewicht: 'leicht', faden: 'gedreht', ende: 'knoten', spalten: 13, reihen: 15, fransen: 7),
  strickschal(waerme: 'warm', gewicht: 'schwer', faden: 'rippen', ende: 'bommel', spalten: 9, reihen: 18, fransen: 3, strang: 4),
  spitze(waerme: 'kuehl', gewicht: 'leicht', faden: 'loecher', ende: 'bogen', spalten: 12, reihen: 20),
  samt(waerme: 'warm', gewicht: 'schwer', faden: 'flor', ende: 'quaste', spalten: 11, reihen: 17, fransen: 4, strang: 5),
  netz(waerme: 'kuehl', gewicht: 'schwer', faden: 'loecher', ende: 'knoten', spalten: 9, reihen: 18, fransen: 3);

  const Tuchart({required this.waerme, required this.gewicht, required this.faden, required this.ende, required this.spalten, required this.reihen, this.fransen = 0, this.strang = 1});

  final String waerme, gewicht, faden, ende;

  /// Aus so vielen Kettfäden und so vielen Gliedern besteht es im Bild, unten hängen noch [fransen] Glieder an jedem [strang]ten Faden.
  final int spalten, reihen, fransen, strang;
  int get glieder => reihen + fransen;

  String wie(Tuchgefuehl g) => switch (g) {
    Tuchgefuehl.waerme => waerme,
    Tuchgefuehl.gewicht => gewicht,
    Tuchgefuehl.faden => faden,
    Tuchgefuehl.ende => ende,
  };

  /// Zwischen diesen Teilen der Länge spürt man [g].
  (double, double) wo(Tuchgefuehl g) => switch (g) {
    Tuchgefuehl.waerme => (0.06, 0.28),
    Tuchgefuehl.gewicht => (0.28, 0.5),
    Tuchgefuehl.faden => this == stola ? (0.7, 0.86) : (0.5, 0.76),
    Tuchgefuehl.ende => (0.86, 1.01),
  };
}

/// Was jemand gespürt hat, auf einem Zettel.
class Tuchsatz {
  Tuchsatz(this.nr, Map<String, Object?> j) : gefuehl = Tuchgefuehl.values.byName('${j['gefuehl']}'), soll = '${j['soll']}', text = '${j['text']}';

  final int nr;
  final Tuchgefuehl gefuehl;
  final String soll, text;
}

class Tuch {
  Tuch(this.nr, Map<String, Object?> j) : art = Tuchart.values.byName('${j['art']}'), name = '${j['name'] ?? ''}', text = '${j['text'] ?? ''}';

  final int nr;
  final Tuchart art;

  /// Schildchen, und was man hört, wenn es einmal ganz über der Hand war.
  final String name, text;
  final gespuert = <Tuchgefuehl>{};
  bool passt(Tuchsatz s) => art.wie(s.gefuehl) == s.soll;
}

enum Tuchding { nimmt, beruehrt, gespuert, zuSchnell, ganz, gefunden, fertig }

/// Tücher eins nach dem anderen langsam über eine Hand ziehen, bis eines sich so anfühlt wie damals.
class TuchSpiel extends ChangeNotifier {
  TuchSpiel(this.szene) {
    tuecher = [for (final (i, t) in szene.liste('tuecher').indexed) Tuch(i, t)];
    saetze = [for (final (i, s) in szene.liste('saetze').indexed) Tuchsatz(i, s)];
  }

  final Map<String, Object?> szene;
  late final List<Tuch> tuecher;
  late final List<Tuchsatz> saetze;

  /// Glieder sind so lang, Fäden liegen so weit auseinander, und um die Hand herum spürt man etwas.
  static const glied = 1.2, abstand = 1.3, umkreis = 4.6;

  /// Schneller darf es über der Hand nicht gehen, in Einheiten je Sekunde.
  static const hoechstens = 26.0;

  Tuch? da;

  /// Wo die Hand liegt, und wo gerade die vordere Kante ist.
  Offset hand = const Offset(28, 28), vorn = Offset.zero, _vorher = Offset.zero, _ziel = Offset.zero;

  /// In diese Richtung zieht man gerade.
  double richtung = 0;

  /// Die Kettfäden, jeder von vorn nach hinten.
  var faeden = <List<Offset>>[];

  /// Welches Stück gerade auf der Hand liegt, null bis eins. Sonst minus eins.
  double auf = -1;
  double tempo = 0, seitDa = 9, seitGefuehl = 9, seitSchnell = 9, seitGanz = 0;
  Tuchgefuehl? zuletzt;
  final _dauer = <Tuchgefuehl, double>{};
  bool _gefunden = false, zieht = false;
  int tipps = 0, hilfe = 0, zuSchnell = 0;

  /// Nach zwei Tipps führt eine zweite Hand das Tuch.
  double? _fuehrt;

  bool get liegtAuf => auf >= 0;
  bool get geschafft => _gefunden;
  bool get fertig => geschafft && seitGanz > 1.8;
  bool get gefuehrt => _fuehrt != null;
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (zuSchnell + tipps > 3 ? 1 : 0) - (zuSchnell + tipps > 8 ? 1 : 0)));

  Tuch get gesucht => tuecher.firstWhere((t) => saetze.every(t.passt));
  bool? stand(Tuch t, Tuchsatz s) => t.gespuert.contains(s.gefuehl) ? t.passt(s) : null;

  /// Ganz über der Hand gewesen: Alles, wonach gefragt ist, wurde gespürt.
  bool bekannt(Tuch t) => saetze.every((s) => t.gespuert.contains(s.gefuehl));

  /// [ab] ist der Platz, an dem die vordere Kante anfangs liegt.
  Tuchding? nimm(int i, Offset ab) {
    if (geschafft || i < 0 || i >= tuecher.length) return null;
    final t = tuecher[i];
    if (t == da && (gefuehrt || seitDa < 0.6)) return null;
    da = t;
    _lege(ab);
    seitDa = 0;
    hilfe = 0;
    notifyListeners();
    return Tuchding.nimmt;
  }

  void _lege(Offset ab) {
    final a = da!.art;
    vorn = _vorher = _ziel = ab;
    richtung = 0;
    _fuehrt = null;
    _dauer.clear();
    auf = -1;
    faeden = [
      for (var s = 0; s < a.spalten; s++) [for (var g = 0; g < a.glieder; g++) ab + Offset(-g * glied, (s - (a.spalten - 1) / 2) * abstand)],
    ];
  }

  /// Die vordere Kante soll nach [p]. Ein schweres Tuch kommt langsamer nach.
  void ziehe(Offset p) {
    if (da == null || geschafft || gefuehrt) return;
    _ziel = p;
    hilfe = 0;
  }

  /// Rückt die Fäden nach: Jedes Glied folgt seinem Vordermann, wie ein Tuch, das man über einen Tisch zieht.
  void _folge() {
    final a = da!.art, weg = vorn - _vorher;
    if (weg.distance > 0.02) {
      var d = weg.direction - richtung;
      while (d > math.pi) {
        d -= 2 * math.pi;
      }
      while (d < -math.pi) {
        d += 2 * math.pi;
      }
      richtung += d * math.min(1, weg.distance * 0.09);
    }
    final quer = Offset(-math.sin(richtung), math.cos(richtung));
    for (final (s, f) in faeden.indexed) {
      f[0] = vorn + quer * ((s - (a.spalten - 1) / 2) * abstand);
      for (var g = 1; g < f.length; g++) {
        final d = f[g] - f[g - 1], l = d.distance;
        if (l > glied) f[g] = f[g - 1] + d / l * glied;
      }
    }
    // Quer hält das Gewebe zusammen, die Fransen sind frei.
    for (var g = 1; g < a.reihen; g++) {
      for (var s = 1; s < faeden.length; s++) {
        final d = faeden[s][g] - faeden[s - 1][g], l = d.distance;
        if (l < 0.01) continue;
        final k = (l - abstand) / l * 0.5;
        if (l > abstand * 1.05 || l < abstand * 0.5) {
          faeden[s][g] -= d * k * 0.6;
          faeden[s - 1][g] += d * k * 0.6;
        }
      }
    }
  }

  void _fuehle(double dt, void Function(Tuchding was) melde) {
    final t = da!, a = t.art;
    var nah = umkreis, wo = -1.0;
    for (final (s, f) in faeden.indexed) {
      for (var g = 0; g < f.length; g++) {
        if (g >= a.reihen && s % a.strang != 0) break;
        // Eine Hand ist länger als breit.
        final d = Offset(f[g].dx - hand.dx, (f[g].dy - hand.dy - 1) * 0.55).distance;
        if (d < nah) {
          nah = d;
          wo = g / (a.glieder - 1);
        }
      }
    }
    final vorher = auf;
    auf = wo;
    if (auf < 0) return;
    if (vorher < 0) melde(Tuchding.beruehrt);
    if (tempo > hoechstens) {
      if (seitSchnell > 1.6) {
        seitSchnell = 0;
        zuSchnell++;
        melde(Tuchding.zuSchnell);
      }
      return;
    }
    if (tempo < 0.8) return;
    for (final g in Tuchgefuehl.values) {
      if (t.gespuert.contains(g)) continue;
      final (von, bis) = a.wo(g);
      if (auf < von || auf > bis) continue;
      final d = _dauer[g] = (_dauer[g] ?? 0) + dt;
      if (d < 0.11) continue;
      final war = bekannt(t);
      t.gespuert.add(g);
      zuletzt = g;
      seitGefuehl = 0;
      melde(Tuchding.gespuert);
      if (!war && bekannt(t)) {
        if (t == gesucht) {
          _gefunden = true;
          melde(Tuchding.gefunden);
        } else {
          melde(Tuchding.ganz);
        }
      }
    }
  }

  Tuchding? tipp(Offset ab) {
    if (geschafft || gefuehrt) return null;
    if (hilfe == 0) {
      tipps++;
      hilfe = 1;
      notifyListeners();
      return null;
    }
    hilfe = 0;
    if (da != gesucht) return nimm(gesucht.nr, ab);
    _lege(ab);
    _fuehrt = 0;
    notifyListeners();
    return Tuchding.nimmt;
  }

  bool schritt(double dt, void Function(Tuchding was) melde) {
    seitDa += dt;
    seitGefuehl += dt;
    seitSchnell += dt;
    if (da != null) {
      if (_fuehrt case final f?) {
        _fuehrt = f + dt;
        vorn = Offset(vorn.dx + 17 * dt, vorn.dy + (hand.dy - vorn.dy) * math.min(1, dt * 3));
        if (vorn.dx > hand.dx + da!.art.glieder * glied + 3) _fuehrt = null;
        _ziel = vorn;
      } else if ((_ziel - vorn).distance > 0.01) {
        vorn += (_ziel - vorn) * (1 - math.exp(-dt * (da!.art.gewicht == 'schwer' ? 8 : 22)));
      }
      final v = (vorn - _vorher).distance / math.max(0.001, dt);
      tempo += (v - tempo) * math.min(1, dt * 14);
      if (vorn != _vorher || seitDa < 1) _folge();
      if (!geschafft) _fuehle(dt, melde);
      _vorher = vorn;
    }
    if (geschafft && seitGanz < 5) {
      final zu = fertig;
      seitGanz += dt;
      if (fertig && !zu) melde(Tuchding.fertig);
    }
    notifyListeners();
    return true;
  }
}
