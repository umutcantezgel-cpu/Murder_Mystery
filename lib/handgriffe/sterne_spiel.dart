import 'dart:math' as math;
import 'dart:ui';

import 'handgriff.dart';

/// Ein Sternbild: Sterne als (Stunde, Grad, Helligkeit) und die Linien dazwischen.
class Sternbild {
  const Sternbild(this.sterne, this.linien, {this.karte = 0});

  final List<(double, double, double)> sterne;
  final List<(int, int)> linien;

  /// So weit ist das Bild auf der Karte gedreht (Grad), sonst ist dort Norden oben. Am Himmel steht es anders.
  final double karte;
}

/// Ein Schritt: ein Bild nachziehen, den Polarstern finden oder eine Richtung nennen.
class SternSchritt {
  SternSchritt(Map<String, Object?> d) : bild = d.text('bild'), pol = d.ja('pol'), richtung = d.text('richtung'), name = d.text('name'), text = d.text('text'), warum = d.text('warum');

  final String bild, richtung, name, text, warum;
  final bool pol;
}

enum SternZug { neu, schon, falsch }

/// Der Nordhimmel im August. Koordinaten in Grad um den Punkt über dem Schiff;
/// oben im Bild ist der Bug. [nord] sagt, wo vom Bug aus Norden liegt (im Uhrzeigersinn).
class SterneSpiel {
  SterneSpiel(Map<String, Object?> szene) : schritte = [for (final s in szene.liste('schritte')) SternSchritt(s)], nord = szene.zahl('nord', 135) {
    for (final e in bilder.entries) {
      _erster[e.key] = sterne.length;
      for (final s in e.value.sterne) {
        sterne.add((ort(s.$1, s.$2), s.$3));
      }
    }
    // Sterne, die zu nichts gehören, was man sucht.
    final z = math.Random(20120812);
    for (var i = 0; i < 4000 && sterne.length < 215; i++) {
      final p = _drehe(Offset.fromDirection(z.nextDouble() * 2 * math.pi, 84 * math.sqrt(z.nextDouble())));
      if (sterne.every((s) => (s.$1 - p).distance > 3.3)) sterne.add((p, 2.7 + z.nextDouble() * 1.3));
    }
  }

  static const bilder = {
    'wagen': Sternbild([(11.06, 61.75, 1.8), (11.03, 56.38, 2.3), (11.90, 53.69, 2.4), (12.26, 57.03, 3.1), (12.90, 55.96, 1.8), (13.40, 54.93, 2.1), (13.79, 49.31, 1.9)], [(0, 1), (1, 2), (2, 3), (3, 0), (3, 4), (4, 5), (5, 6)], karte: 10),
    'kassiopeia': Sternbild([(0.153, 59.15, 2.3), (0.675, 56.54, 2.2), (0.945, 60.72, 2.4), (1.43, 60.24, 2.7), (1.907, 63.67, 3.2)], [(0, 1), (1, 2), (2, 3), (3, 4)], karte: 28),
    'schwan': Sternbild([(20.69, 45.28, 1.3), (20.37, 40.26, 2.2), (19.94, 35.08, 3.2), (19.51, 27.96, 3.0), (20.77, 33.97, 2.5), (19.75, 45.13, 2.9)], [(0, 1), (1, 2), (2, 3), (1, 4), (1, 5)], karte: 40),
    'leier': Sternbild([(18.615, 38.78, 0.6), (18.746, 37.61, 3.4), (18.908, 36.90, 3.3), (18.98, 32.69, 3.2), (18.83, 33.36, 3.3)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 1)], karte: 0),
    'kepheus': Sternbild([(21.31, 62.59, 2.5), (21.48, 70.56, 3.2), (23.66, 77.63, 3.2), (22.83, 66.2, 3.4), (22.18, 58.2, 3.3)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 0), (1, 3)], karte: 0),
    'kleiner_wagen': Sternbild([(2.53, 89.26, 2.0), (17.54, 86.59, 3.6), (16.77, 82.04, 3.7), (15.73, 77.79, 3.6), (14.85, 74.16, 2.1), (15.35, 71.83, 3.0), (16.29, 75.76, 3.7)], [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 3)], karte: 0),
  };

  /// So viele Winkel des Kompasses gibt es zur Auswahl.
  static const winkel = 8;

  final List<SternSchritt> schritte;
  final double nord;

  /// Alle Sterne, die man anfassen kann: Ort und Helligkeit (klein ist hell).
  final List<(Offset, double)> sterne = [];
  final Map<String, int> _erster = {};

  int schritt = 0;

  /// Schon gezogene Linien des laufenden Bildes.
  final Set<int> gezogen = {};

  SternSchritt? get jetzt => schritt < schritte.length ? schritte[schritt] : null;
  bool get fertig => jetzt == null;
  Sternbild? get bild => bilder[jetzt?.bild];

  /// Um den Himmelspol herum, von unten gesehen: Die Stunden laufen im Uhrzeigersinn.
  static Offset _pol(double stunde, double grad) => Offset.fromDirection(stunde * math.pi / 12, 90 - grad);

  /// Um diese Zeit steht der Schwan genau über einem.
  static final Offset _zenit = _pol(20.4, 47.5);

  Offset _drehe(Offset p) => Offset.fromDirection(p.direction + (nord - 90) * math.pi / 180 - (-_zenit).direction, p.distance);

  Offset ort(double stunde, double grad) => _drehe(_pol(stunde, grad) - _zenit);

  /// Punkt aus dem Polarbild (für die Milchstraße).
  Offset stelle(double stunde, double grad) => ort(stunde, grad);

  /// Das Bild [name], wie es auf der Karte steht: Norden oben, dazu etwas gerade gerückt.
  static List<Offset> aufKarte(String name) {
    final b = bilder[name]!, roh = [for (final s in b.sterne) _pol(s.$1, s.$2)];
    final mitte = roh.reduce((a, b) => a + b) / roh.length.toDouble(), w = -math.pi / 2 - (-mitte).direction + b.karte * math.pi / 180;
    return [for (final p in roh) Offset.fromDirection((p - mitte).direction + w, (p - mitte).distance)];
  }

  int stern(String name, int i) => _erster[name]! + i;
  Offset get polarstern => sterne[stern('kleiner_wagen', 0)].$1;
  int get polar => stern('kleiner_wagen', 0);

  /// Die zwei hinteren Sterne des Wagens zeigen auf den Polarstern.
  (Offset, Offset) get zeiger => (sterne[stern('wagen', 1)].$1, sterne[stern('wagen', 0)].$1);

  /// Verbindet zwei Sterne (Nummern in [sterne]).
  SternZug verbinde(int a, int b) {
    final n = jetzt?.bild, i = welche(a, b);
    if (n == null || i < 0) return SternZug.falsch;
    return gezogen.add(i) ? SternZug.neu : SternZug.schon;
  }

  /// Nummer der Linie zwischen zwei Sternen, oder −1.
  int welche(int a, int b) {
    final n = jetzt?.bild, v = bild;
    if (n == null || v == null) return -1;
    final e = _erster[n]!;
    return v.linien.indexWhere((l) => (l.$1 + e == a && l.$2 + e == b) || (l.$2 + e == a && l.$1 + e == b));
  }

  bool get ganz => bild != null && gezogen.length == bild!.linien.length;

  /// Wo das Bild endet, wenn man die Zeigersterne [mal] so weit verlängert.
  Offset verlaengert(double mal) {
    final (a, b) = zeiger;
    return b + (b - a) * mal;
  }

  /// So oft passt der Abstand der Zeigersterne bis zum Polarstern.
  double get bisPolar {
    final (a, b) = zeiger;
    return (polarstern - b).distance / (b - a).distance;
  }

  bool polGetroffen(double mal) => (mal - bisPolar).abs() < 0.75;

  /// Die gesuchte Richtung als Nummer am Kompassring, null ist der Bug.
  int get gesucht {
    const wo = {'nord': 0, 'ost': 90, 'sued': 180, 'west': 270};
    // Von unten gesehen liegt Osten links von Norden.
    return ((nord - (wo[jetzt?.richtung] ?? 0)) / (360 / winkel)).round() % winkel;
  }

  void weiter() {
    schritt++;
    gezogen.clear();
  }

  List<int> get stand => [schritt, ...gezogen];
  void uebernimm(Object? v) {
    if (v is! List || v.isEmpty || v.any((x) => x is! num)) return;
    final z = [for (final x in v) (x as num).toInt()];
    if (z.first < 0 || z.first > schritte.length) return;
    schritt = z.first;
    final n = bild?.linien.length ?? 0;
    gezogen
      ..clear()
      ..addAll(z.skip(1).where((i) => i >= 0 && i < n));
  }
}
