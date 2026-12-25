import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier, Offset, Rect;

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Was man in einem Bild tut. Gemessen wird in Bildeinheiten: Ein Bild ist [breit] mal [hoch].
sealed class Comicgriff {
  const Comicgriff();

  static const breit = 40.0, hoch = 30.0;
}

/// Etwas von hier nach da führen, auch in mehreren Zügen. [leise]: Zu schnell geht es daneben.
class Fuehren extends Comicgriff {
  const Fuehren(this.zuege, {this.leise = false});
  final List<(Offset, Offset)> zuege;
  final bool leise;
}

/// So oft antippen.
class Antippen extends Comicgriff {
  const Antippen(this.mal);
  final int mal;
}

/// Hin und her über [wo].
class Reiben extends Comicgriff {
  const Reiben(this.wo, this.weit);
  final Rect wo;
  final double weit;
}

/// Festhalten, so viele [sekunden].
class Halten extends Comicgriff {
  const Halten(this.wo, this.sekunden);
  final Rect wo;
  final double sekunden;
}

/// Alle Bilder, die es gibt, und was man darin tut.
enum Comicmotiv {
  // Der Weg des halben Zettels
  schaukasten(Fuehren([(Offset(11, 9.5), Offset(28, 9.5)), (Offset(11, 14), Offset(28, 14)), (Offset(11, 18.5), Offset(23, 18.5))])),
  brief(Fuehren([(Offset(20, 17), Offset(20, 5))])),
  einstecken(Fuehren([(Offset(20, 7), Offset(20, 17))])),
  schere(Fuehren([(Offset(5, 16.5), Offset(35, 16.5))])),
  einwurf(Fuehren([(Offset(9, 21), Offset(9.5, 9)), (Offset(9.5, 9), Offset(29, 15))])),
  wiegen(Halten(Rect.fromLTRB(4, 2, 36, 29), 2.4)),
  komma(Fuehren([(Offset(10, 9), Offset(30, 9)), (Offset(10, 14), Offset(30, 14)), (Offset(10, 19), Offset(24.5, 19))])),
  // Der Weg einer Dame, die nie da war
  taschentuch(Reiben(Rect.fromLTRB(8, 6, 32, 30), 90)),
  zehen(Antippen(6)),
  kuchen(Antippen(10)),
  tuer(Fuehren([(Offset(12, 16), Offset(25.5, 16))], leise: true)),
  liste(Fuehren([(Offset(31, 11.5), Offset(9, 11.5)), (Offset(31, 11.5), Offset(9, 11.5)), (Offset(31, 11.5), Offset(9, 11.5))])),
  seilbahn(Halten(Rect.fromLTRB(2, 2, 38, 29), 2.8));

  const Comicmotiv(this.griff);
  final Comicgriff griff;

  static Comicmotiv aus(String t) => values.firstWhere((m) => m.name == t);
}

/// Ein Bild der Geschichte. Sie stehen in der richtigen Reihenfolge in der Szene, gemischt wird erst hier.
class Comicbild {
  Comicbild(Map<String, Object?> d) : id = d.text('id'), motiv = Comicmotiv.aus(d.text('was')), text = d.text('text'), gut = d.text('gut'), frueh = d.text('frueh');

  final String id;
  final Comicmotiv motiv;

  /// Was im Kasten unter dem Bild steht.
  final String text;

  /// Was jemand sagt, wenn es fertig ist, und was, wenn es noch nicht dran war.
  final String gut, frueh;
}

enum Comicphase { waehlen, spielen, schauen, fertig }

/// Was beim Spielen eines Bilds gerade passiert ist, damit es zu hören ist.
enum Comicding { tipp, zug, quietscht, geschafft }

/// Eine leere Comicseite und ein Stapel loser Bilder: Man klebt das nächste ein und spielt es gleich nach. Ein Bild ist grau, solange
/// nichts geschieht, und bekommt Farbe, je weiter man darin ist.
class ComicSpiel extends ChangeNotifier {
  ComicSpiel(this.szene) {
    bilder = [for (final d in szene.liste('bilder')) Comicbild(d)];
    stapel = mischeFest(bilder.length, '${szene.text('id')} comic');
  }

  final Map<String, Object?> szene;
  late final List<Comicbild> bilder;

  /// Wie die losen Bilder daliegen.
  late final List<int> stapel;

  /// So viele kleben schon.
  int geklebt = 0;
  int? gewaehlt;
  Comicphase phase = Comicphase.waehlen;

  /// Wie weit das Bild ist, das gerade gespielt wird.
  double t = 0;
  int zug = 0;
  bool greift = false, _unten = false;
  Offset hand = Offset.zero;
  double _tempo = 0, _weg = 0, _schau = 0, vorbei = 0;

  /// Nach einem Tipp geht es in diesem Bild von allein weiter.
  bool selbst = false;
  int fehler = 0, tipps = 0, quietscher = 0;

  static const nah = 7.5, zuSchnell = 26.0, schauzeit = 1.5, schluss = 2.0;

  /// Das Bild, das dran ist, am Ende das letzte.
  Comicbild get bild => bilder[math.min(geklebt, bilder.length - 1)];
  bool get geschafft => phase == Comicphase.fertig;
  bool get fertig => geschafft && vorbei >= schluss;

  void nimm(int? i) {
    if (phase != Comicphase.waehlen || i != null && i < geklebt) return;
    gewaehlt = i;
    notifyListeners();
  }

  /// Das gewählte Bild einkleben. Wahr, wenn es das nächste ist.
  bool klebe() {
    final i = gewaehlt;
    if (phase != Comicphase.waehlen || i == null) return false;
    gewaehlt = null;
    if (i != geklebt) {
      fehler++;
      notifyListeners();
      return false;
    }
    phase = Comicphase.spielen;
    t = 0;
    zug = 0;
    greift = selbst = false;
    _tempo = _weg = 0;
    notifyListeners();
    return true;
  }

  /// Wo das ist, was man in diesem Bild führt.
  Offset? get ort => switch (bild.motiv.griff) {
    Fuehren(:final zuege) => Offset.lerp(zuege[zug].$1, zuege[zug].$2, _anteil(zuege.length))!,
    _ => null,
  };
  double _anteil(int n) => (t * n - zug).clamp(0.0, 1.0);

  Comicding? druecke(Offset p) {
    if (phase != Comicphase.spielen) return null;
    hand = p;
    _unten = true;
    switch (bild.motiv.griff) {
      case Antippen(:final mal):
        return _voran(1 / mal) ?? Comicding.tipp;
      case Halten(:final wo):
        greift = wo.contains(p);
      case Fuehren():
        greift = (p - ort!).distance < nah;
      case Reiben():
        greift = true;
    }
    notifyListeners();
    return null;
  }

  Comicding? bewege(Offset p) {
    final a = hand;
    hand = p;
    // Den Anfang des nächsten Zugs findet die Hand auch, ohne noch einmal loszulassen.
    if (phase == Comicphase.spielen && _unten && !greift && bild.motiv.griff is Fuehren && !(bild.motiv.griff as Fuehren).leise && (p - ort!).distance < nah * 0.8) greift = true;
    if (phase != Comicphase.spielen || !greift) return null;
    switch (bild.motiv.griff) {
      case Reiben(:final wo, :final weit):
        return wo.contains(p) ? _voran(math.min((p - a).distance, 4) / weit) : null;
      case Fuehren(:final zuege, :final leise):
        final (von, nach) = zuege[zug];
        final d = nach - von, n = zuege.length;
        final f = (((p - von).dx * d.dx + (p - von).dy * d.dy) / d.distanceSquared).clamp(0.0, 1.0), war = _anteil(n);
        // Weit daneben zählt nicht, und zurück geht es nicht.
        if ((p - Offset.lerp(von, nach, f)!).distance > nah * 1.4 || f <= war) return null;
        _weg += (f - war) * d.distance;
        if (f < 0.985) return _voran((f - war) / n);
        final ganz = _voran((1 - war) / n);
        if (ganz != null) return ganz;
        t = (zug + 1) / n;
        zug++;
        greift = (p - zuege[zug].$1).distance < nah || leise;
        notifyListeners();
        return Comicding.zug;
      default:
        return null;
    }
  }

  void lasse() {
    greift = _unten = false;
    notifyListeners();
  }

  Comicding? _voran(double d) {
    t = math.min(1, t + d);
    notifyListeners();
    if (t < 0.9995) return null;
    t = 1;
    greift = false;
    _schau = 0;
    phase = Comicphase.schauen;
    return Comicding.geschafft;
  }

  Comicding? schritt(double dt) {
    switch (phase) {
      case Comicphase.spielen:
        final g = bild.motiv.griff;
        if (selbst) {
          final n = g is Fuehren ? g.zuege.length : 1, r = _voran(dt / 1.4);
          if (r == null && g is Fuehren) zug = math.min(n - 1, (t * n).floor());
          return r;
        }
        if (g is Halten) {
          if (greift) return _voran(dt / g.sekunden);
          if (t > 0) {
            t = math.max(0, t - dt * 0.35);
            notifyListeners();
          }
        }
        if (g is Fuehren && g.leise) {
          _tempo += (_weg / dt - _tempo) * math.min(1, dt * 12);
          _weg = 0;
          if (_tempo > zuSchnell) {
            _tempo = 0;
            quietscher++;
            greift = false;
            t = math.max(0, t - 0.4);
            notifyListeners();
            return Comicding.quietscht;
          }
        }
      case Comicphase.schauen:
        _schau += dt;
        if (_schau >= schauzeit) {
          geklebt++;
          phase = geklebt == bilder.length ? Comicphase.fertig : Comicphase.waehlen;
        }
        notifyListeners();
      case Comicphase.fertig:
        if (!fertig) {
          vorbei += dt;
          notifyListeners();
        }
      case Comicphase.waehlen:
    }
    return null;
  }

  /// Wie lange das fertige Bild schon zu sehen ist (null bis eins).
  double get schau => phase == Comicphase.schauen ? (_schau / schauzeit).clamp(0.0, 1.0) : 0;

  /// Beim Wählen legt der erste Tipp das richtige Bild bereit, der zweite klebt es ein. Beim Spielen geht es dann von allein.
  void tipp() {
    tipps++;
    if (phase == Comicphase.waehlen) {
      gewaehlt == geklebt ? klebe() : nimm(geklebt);
    } else if (phase == Comicphase.spielen) {
      selbst = true;
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1) + quietscher ~/ 3;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 5 ? 2 : 1));
  }
}
