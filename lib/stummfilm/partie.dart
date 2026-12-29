import 'dart:math' as math;

import 'film.dart';
import 'noten.dart';

/// Ein Notenblatt zu einer Szene gelegt: Das Blatt wiederholt sich, bis der Film zu
/// Ende ist, und was im Film geschieht, fällt genau auf einen Anschlag. Pausen und
/// Wirbel der Szene verdrängen die Noten.
class Partie {
  Partie._(this.szene, this.blatt, this.stufe, this.griffe, this.mit, this.laenge, this._anker);

  final Szene szene;
  final Blatt blatt;
  final Stufe stufe;
  final List<Griff> griffe;

  /// Alles, was von selbst mitläuft, der Reihe nach.
  final List<Ton> mit;

  /// In Schlägen der Musik.
  final double laenge;

  /// (Musik, Film): dazwischen läuft es gleichmäßig.
  final List<(double, double)> _anker;

  /// Wie gut die Musik zur Szene passt, 0 bis 3.
  int get passung => szene.passung(blatt.passt);

  factory Partie(Szene szene, Blatt blatt, Stufe stufe) {
    // Auf ganze Takte: so viele, dass die Szene etwa so lange dauert wie gedacht.
    final takte = math.max(4, (szene.laenge / blatt.takt).round()), laenge = takte * blatt.takt;
    final teil = grade(blatt, stufe);
    final alle = <Griff>[], mit = <Ton>[];
    for (var ab = 0.0; ab < laenge - 0.01; ab += blatt.laenge) {
      for (final g in teil.griffe) {
        if (ab + g.schlag < laenge - 0.01) alle.add(Griff(ab + g.schlag, g.bahn, g.toene));
      }
      for (final t in [...teil.mit, ...blatt.links]) {
        if (ab + t.schlag < laenge - 0.01) mit.add(Ton(ab + t.schlag, t.midi, t.dauer, t.laut * (blatt.links.contains(t) ? 0.7 : 1)));
      }
    }
    final masse = laenge / szene.laenge;
    final anker = <(double, double)>[(0, 0)];
    double musik(double film) => film * masse;

    void ankere(double m, double f) {
      if (m > anker.last.$1 + 0.05 && f > anker.last.$2 + 0.05 && m < laenge - 0.05 && f < szene.laenge - 0.05) anker.add((m, f));
    }

    // Alles Besondere der Reihe nach.
    final marken = <(double, void Function(double))>[];
    for (final (f, ton) in szene.akzente) {
      marken.add((
        f,
        (f) {
          final ziel = musik(f);
          Griff? nah;
          for (final g in alle) {
            if (g.akzent == null && g.halten == 0 && g.schlag > anker.last.$1 + 0.1 && (nah == null || (g.schlag - ziel).abs() < (nah.schlag - ziel).abs())) nah = g;
          }
          if (nah == null || (nah.schlag - ziel).abs() > math.max(3, blatt.takt)) return;
          nah.akzent = ton;
          ankere(nah.schlag, f);
        }
      ));
    }
    for (final (a, b) in szene.pausen) {
      marken.add((
        a,
        (_) {
          final ma = musik(a), mb = musik(b);
          alle.removeWhere((g) => g.schlag >= ma - 0.05 && g.schlag < mb - 0.05);
          mit.removeWhere((t) => t.schlag >= ma - 0.05 && t.schlag < mb - 0.05);
          ankere(ma, a);
        }
      ));
    }
    for (final (a, b) in szene.wirbel) {
      marken.add((
        a,
        (_) {
          final ma = musik(a), mb = musik(b);
          final toene = alle.where((g) => g.schlag >= ma - 0.05 && g.schlag < mb - 0.05).toList();
          alle.removeWhere(toene.contains);
          mit.removeWhere((t) => t.schlag >= ma - 0.05 && t.schlag < mb - 0.05);
          final i = alle.indexWhere((g) => g.schlag >= mb - 0.05);
          final griff = Griff(ma, toene.isEmpty ? 0 : toene.first.bahn, toene.isEmpty ? [Ton(ma, 48, 1)] : toene.first.toene, halten: mb - ma);
          i < 0 ? alle.add(griff) : alle.insert(i, griff);
          ankere(ma, a);
          ankere(mb, b);
        }
      ));
    }
    marken.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (f, tu) in marken) {
      tu(f);
    }
    anker.add((laenge, szene.laenge));
    // Zum Schluss ein Akkord, der stehen bleibt.
    return Partie._(szene, blatt, stufe, alle, mit..sort((a, b) => a.schlag.compareTo(b.schlag)), laenge, anker);
  }

  /// Welcher Schlag des Films zum Schlag [m] der Musik gehört.
  double film(double m) {
    if (m <= 0) return m;
    for (var i = 1; i < _anker.length; i++) {
      final (b, fb) = _anker[i];
      if (m > b && i < _anker.length - 1) continue;
      final (a, fa) = _anker[i - 1];
      return fa + (fb - fa) * ((m - a) / (b - a));
    }
    return szene.laenge;
  }

  double musik(double f) {
    if (f <= 0) return f;
    for (var i = 1; i < _anker.length; i++) {
      final (b, fb) = _anker[i];
      if (f > fb && i < _anker.length - 1) continue;
      final (a, fa) = _anker[i - 1];
      return a + (b - a) * ((f - fa) / (fb - fa));
    }
    return laenge;
  }

  /// Schläge in der Sekunde, die die Szene bei [m] haben will.
  double wunsch(double m) => blatt.tempo / 60 * szene.fahrtBei(film(m));
}
