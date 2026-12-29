import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Kartending { nimmt, falsch, leer, nirgends, los, eins, da, rest, kante, alle, fetzen, fertig }

/// Ein Zeichen aus der Legende: eine Linie, auf der etwas fährt, oder ein oder mehrere Orte. Ohne beides kommt es auf der Karte nicht vor.
class Zeichen {
  Zeichen(Map<String, Object?> d) : id = d.text('id'), art = d.text('art', d.text('id')), text = d.text('text'), name = _name(d.text('text')), da = d.text('da') {
    final wo = d.text('wo');
    if (wo.isEmpty) return;
    final p = [
      for (final x in wo.split(';'))
        if (x.split(',') case [final a, final b]) Offset(double.parse(a), double.parse(b)),
    ];
    linien.contains(art) ? weg.addAll(glatt(p)) : orte.addAll(p);
  }

  static const linien = {'zug', 'wanderer', 'boot', 'seilbahn'}, stellen = {'huette', 'ente', 'kirche', 'hirsch'};

  /// `Dicke Linie: Eisenbahn` heißt auf der Karte nur `Eisenbahn`, und `Ente: Badesee, im Winter geschlossen` nur `Badesee`.
  static String _name(String t) => t.split(':').last.split(',').first.trim();

  final String id, art, text, name, da;

  /// Dicht gesetzte Punkte, alle gleich weit auseinander ([je]).
  final weg = <Offset>[], orte = <Offset>[];
  static const je = 0.5;

  bool get fehlt => weg.isEmpty && orte.isEmpty;
  double get lang => (weg.length - 1) * je;

  Offset bei(double s) {
    final i = (s / je).clamp(0.0, weg.length - 1.0), a = i.floor(), b = math.min(a + 1, weg.length - 1);
    return Offset.lerp(weg[a], weg[b], i - a)!;
  }

  /// Wie weit es von [p] bis zu diesem Zeichen ist.
  double abstand(Offset p) => [...weg, ...orte].fold(1e9, (m, x) => math.min(m, (x - p).distance));

  /// Wo auf der Linie [p] am nächsten liegt.
  double stelle(Offset p) {
    var aus = 0, am = 1e9;
    for (final (i, x) in weg.indexed) {
      if ((x - p).distance < am) (aus, am) = (i, (x - p).distance);
    }
    return aus * je;
  }

  /// Eine weiche Kurve durch alle Punkte.
  static List<Offset> glatt(List<Offset> p) {
    if (p.length < 2) return p;
    final roh = <Offset>[];
    for (var i = 0; i < p.length - 1; i++) {
      final a = p[math.max(0, i - 1)], b = p[i], c = p[i + 1], d = p[math.min(p.length - 1, i + 2)];
      for (var k = 0; k < 40; k++) {
        final t = k / 40, t2 = t * t, t3 = t2 * t;
        roh.add((b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) * 0.5);
      }
    }
    roh.add(p.last);
    final aus = [roh.first];
    var rest = je;
    for (var i = 1; i < roh.length; i++) {
      var von = roh[i - 1];
      for (var l = (roh[i] - von).distance; l >= rest; l = (roh[i] - von).distance) {
        von = Offset.lerp(von, roh[i], rest / l)!;
        aus.add(von);
        rest = je;
      }
      rest -= (roh[i] - von).distance;
    }
    return aus;
  }
}

/// Eine alte Karte und ihre Legende. Jedes Zeichen gehört irgendwohin: Wer es dort hinlegt, macht es lebendig, und wo etwas fährt oder geht,
/// kommt die Farbe zurück. Eines bleibt übrig, und das gehört dorthin, wo die Karte abgeschnitten ist.
class LandkarteSpiel extends ChangeNotifier {
  LandkarteSpiel(this.szene) {
    zeichen = [for (final d in szene.liste('zeichen')) Zeichen(d)];
  }

  final Map<String, Object?> szene;
  late final List<Zeichen> zeichen;

  /// So groß ist die Karte. Oben, bei null, ist sie abgeschnitten.
  static const breit = 64.0, hoch = 58.0;

  /// Was man in der Hand hat, was gerade unterwegs ist, wie weit, und bis wohin es soll.
  String? hand, unterwegs;
  double weg = 0, _soll = 0;

  /// Was schon seinen Platz hat, und bei Orten, welche davon schon.
  final fertige = <String>{};
  final an = <(String, int)>{};

  /// Wo die Karte wieder Farbe hat.
  final farbe = <(Offset, double)>[];

  /// Wo das übrige Zeichen über die Kante gegangen ist, und wie weit der Fetzen schon heraushängt.
  double? kante;
  double fetzen = 0;
  bool geschafft = false;
  double seit = 0;
  int fehler = 0, tipps = 0;
  String? glimmt;

  Zeichen das(String id) => zeichen.firstWhere((z) => z.id == id);
  Zeichen get uebrig => zeichen.firstWhere((z) => z.fehlt);
  bool get alle => fertige.length == zeichen.length;
  bool get nurRest => fertige.length == zeichen.length - 1 && !fertige.contains(uebrig.id);
  bool get fertig => geschafft && seit > 3;

  Kartending? nimm(String id) {
    if (geschafft || unterwegs != null || fertige.contains(id)) return null;
    glimmt = null;
    hand = id;
    notifyListeners();
    return Kartending.nimmt;
  }

  void lass() {
    hand = null;
    notifyListeners();
  }

  /// Legt das Zeichen aus der Hand auf die Karte.
  Kartending? leg(Offset p, {double nah = 5}) {
    if (hand == null) return null;
    final z = das(hand!);
    notifyListeners();
    if (z.fehlt) {
      if (p.dy > 6.5) {
        if (p.dy > hoch + 3) return Kartending.leer;
        hand = null;
        return Kartending.nirgends;
      }
      hand = null;
      kante = p.dx.clamp(9.0, breit - 9);
      fertige.add(z.id);
      farbe.add((Offset(kante!, 2), 11));
      return alle ? Kartending.alle : Kartending.kante;
    }
    final d = z.abstand(p), anderes = zeichen.any((x) => x != z && !x.fehlt && x.abstand(p) < math.min(d, nah));
    if (d > nah) {
      if (!anderes) return Kartending.leer;
      fehler++;
      hand = null;
      return Kartending.falsch;
    }
    if (z.weg.isNotEmpty) {
      hand = null;
      unterwegs = z.id;
      weg = _soll = 0;
      farbe.add((z.weg.first, 8));
      return Kartending.los;
    }
    var i = 0;
    for (final (k, o) in z.orte.indexed) {
      if ((o - p).distance < (z.orte[i] - p).distance) i = k;
    }
    if (!an.add((z.id, i))) return Kartending.leer;
    farbe.add((z.orte[i], 11));
    if ([for (var k = 0; k < z.orte.length; k++) an.contains((z.id, k))].every((x) => x)) {
      hand = null;
      return _da(z);
    }
    return Kartending.eins;
  }

  Kartending _da(Zeichen z) {
    fertige.add(z.id);
    return alle
        ? Kartending.alle
        : nurRest
        ? Kartending.rest
        : Kartending.da;
  }

  /// Zieht das, was unterwegs ist, nach [p].
  void fahr(Offset p) {
    if (unterwegs case final id?) _soll = das(id).stelle(p);
  }

  /// Zieht am Fetzen, der unter dem Rahmen klemmt.
  Kartending? zieh(double wie) {
    if (!alle || geschafft) return null;
    fetzen = math.max(fetzen, wie.clamp(0.0, 1.0));
    notifyListeners();
    if (fetzen < 1) return null;
    geschafft = true;
    glimmt = null;
    return Kartending.fetzen;
  }

  /// Was unterwegs ist, fährt nicht schneller, als es kann.
  static const tempo = 17.0;

  /// Geht weiter. [hoere] bekommt, was dabei ankommt.
  void schritt(double dt, void Function(Kartending, Zeichen?) hoere) {
    if (unterwegs case final id?) {
      final z = das(id), vorher = weg;
      weg += (_soll - weg).clamp(-tempo * dt, tempo * dt);
      if ((weg / 2.4).floor() > (vorher / 2.4).floor() && (z.bei(weg) - farbe.last.$1).distance > 2) farbe.add((z.bei(weg), 7.5));
      if (weg >= z.lang - 0.8) {
        weg = z.lang;
        unterwegs = null;
        hoere(_da(z), z);
      }
    }
    if (geschafft) {
      final war = fertig;
      seit += dt;
      if (fertig && !war) hoere(Kartending.fertig, null);
    }
    notifyListeners();
  }

  /// Was zu tun ist. Beim ersten Mal leuchtet es, beim zweiten Mal geschieht es.
  Kartending? tipp() {
    if (geschafft) return null;
    tipps++;
    notifyListeners();
    if (unterwegs case final id?) {
      _soll = das(id).lang;
      return null;
    }
    if (alle) {
      if (glimmt == 'fetzen') return zieh(1);
      glimmt = 'fetzen';
      return null;
    }
    final z = zeichen.firstWhere((z) => !z.fehlt && !fertige.contains(z.id), orElse: () => uebrig);
    if (glimmt != z.id) {
      hand = null;
      glimmt = z.id;
      return null;
    }
    hand = z.id;
    if (z.fehlt) {
      glimmt = null;
      return leg(const Offset(breit * 0.44, 1));
    }
    final aus = leg(z.weg.isNotEmpty ? z.weg.first : z.orte[[for (var k = 0; k < z.orte.length; k++) k].firstWhere((k) => !an.contains((z.id, k)))]);
    if (z.weg.isNotEmpty) _soll = z.lang;
    if (hand == null) glimmt = null;
    return aus;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 2 ? 1 : 0) - (tipps > 3 ? 1 : 0)));
}
