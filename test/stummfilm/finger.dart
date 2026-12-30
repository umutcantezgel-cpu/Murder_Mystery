import 'package:mordakte/stummfilm/noten.dart';
import 'package:mordakte/stummfilm/partie.dart';
import 'package:mordakte/stummfilm/spielwerk.dart';

/// Spielt eine Partie ohne Seite: drückt die Tasten in einem gewünschten Tempo.
class Finger implements Kinoohr {
  Finger(Partie partie, {bool geduldig = false, bool selbst = false, Kurbel? kurbel, bool hakt = false}) {
    werk = Spielwerk(partie, this, geduldig: geduldig, selbst: selbst, kurbel: kurbel, hakt: hakt);
  }

  late final Spielwerk werk;
  final List<String> gehoert = [];
  double dauer = 0;
  int toene = 0;

  /// [tempo] macht aus dem Wunschtempo das gespielte. Bei [schlaeftBei] lässt er sechs Sekunden die Hände sinken.
  void spiele({required double Function(double wunsch) tempo, double? schlaeftBei}) {
    const dt = 1 / 120;
    final p = werk.partie;
    double? faellig;
    var schlief = false;
    while (!werk.fertig && dauer < 900) {
      werk.ticke(dt);
      dauer += dt;
      final g = werk.naechster;
      if (g == null || werk.haelt != null || werk.brand > 0) {
        faellig = null;
        continue;
      }
      if (schlaeftBei != null && !schlief && werk.pos >= schlaeftBei - 0.01) {
        schlief = true;
        for (var i = 0; i < 6 * 120; i++) {
          werk.ticke(dt);
          dauer += dt;
        }
        faellig = null;
        continue;
      }
      if (faellig == null) {
        if (werk.pos >= g.schlag - 0.02) {
          _druecke(g);
          faellig = _nach(g, tempo, p);
        }
        continue;
      }
      if (dauer >= faellig) {
        _druecke(g);
        faellig = _nach(g, tempo, p);
      }
    }
  }

  double? _nach(Griff g, double Function(double) tempo, Partie p) {
    final n = werk.naechster;
    if (n == null || g.halten > 0) return null;
    return dauer + (n.schlag - g.schlag) / tempo(p.wunsch((n.schlag + g.schlag) / 2));
  }

  void _druecke(Griff g) => werk.druecke(g.bahn);

  @override
  void klinge(int midi, double laut) => toene++;
  @override
  void anschlag(Griff g, Guete was) {
    if (g.akzent case final a?) gehoert.add(a);
  }

  @override
  void daneben(int bahn) => gehoert.add('daneben');
  @override
  void inDieStille() => gehoert.add('stille');
  @override
  void brennt() => gehoert.add('brennt');
  @override
  void weiter() => gehoert.add('weiter');
  @override
  void klemmt() => gehoert.add('klemmt');
}

/// Zwei am Kino: eine Person dreht, eine spielt. [hand] macht aus dem Wunschtempo das gekurbelte.
class Zwei extends Finger {
  Zwei(super.partie, {super.geduldig, super.selbst, this.tasten = false}) : super(kurbel: Kurbel(), hakt: true);

  /// Mit Pfeiltasten statt mit dem Finger.
  final bool tasten;

  /// Spielt den Film. Der Mensch am Klavier trifft um [daneben] Sekunden verschoben, beim Klemmen dreht einer zurück,
  /// aber erst nach [schreck] Sekunden.
  void drehe({double hand = 1, double daneben = 0, double schreck = 0.8, bool spielt = true}) {
    const dt = 1 / 120;
    final p = werk.partie, k = werk.kurbel!, grund = p.blatt.tempo / 60;
    var seit = 0.0, seitTaste = 0.0, wohin = 0, bahn = 0;
    while (!werk.fertig && dauer < 900) {
      final soll = Kurbel.soll * p.wunsch(werk.pos) / grund * hand;
      seit = k.klemmt ? seit + dt : 0;
      if (tasten) {
        seitTaste += dt;
        if (k.klemmt ? seit > schreck && seitTaste > 0.25 : seitTaste >= 0.31 / soll) {
          wohin += k.klemmt ? -1 : 1;
          k.richtung(wohin % 4);
          seitTaste = 0;
        }
      } else {
        k.drehe(k.klemmt ? (seit > schreck ? -0.8 * dt : 0.3 * dt) : soll * dt);
      }
      // Hält den Saal beim Klemmen bei Laune.
      if (spielt && k.klemmt && (seit * 4).floor() != ((seit - dt) * 4).floor()) werk.druecke(bahn = 1 - bahn);
      werk.ticke(dt);
      dauer += dt;
      final g = werk.naechster;
      if (!spielt || g == null || k.klemmt || werk.haelt != null || werk.brand > 0) continue;
      if (werk.pos >= g.schlag + daneben * werk.tempo - 0.001) werk.druecke(g.bahn);
    }
  }
}
