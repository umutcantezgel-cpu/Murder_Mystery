import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'scherenmotive.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Scherending { schild, loch, falschherum, gezaehlt, los, schnipp, abgesetzt, heraus, fertig }

enum Scherenphase { reihe, schnitt, schatten }

/// Erst (wenn es eine Reihe gibt) auf einem alten Foto von links nach rechts abzählen, wer da sitzt, dann mit der Schere einmal um einen Umriss
/// herum. Was man schneidet, bleibt so: Jedes Zittern und jedes Absetzen sieht man am Ende am Schatten an der Wand.
class ScherenSpiel extends ChangeNotifier {
  ScherenSpiel(this.szene) {
    motiv = Scherenmotiv.alle[szene.text('motiv')] ?? Scherenmotiv.alle.values.first;
    umriss = motiv.umriss(je);
    final n = umriss.length;
    normale = [
      for (var i = 0; i < n; i++)
        if (umriss[(i + 2) % n] - umriss[(i - 2 + n) % n] case final t) Offset(t.dy, -t.dx) / math.max(1e-6, t.distance),
    ];
    abweichung = List.filled(n, 0);
    final reihe = szene.text('reihe');
    namen = reihe.isEmpty ? const [] : [for (final x in reihe.split(',')) x.trim() == '?' ? '' : x.trim()];
    phase = namen.isEmpty ? Scherenphase.schnitt : Scherenphase.reihe;
  }

  final Map<String, Object?> szene;
  late final Scherenmotiv motiv;

  /// Der Umriss in gleich großen Schritten, und wo an jedem davon draußen ist.
  late final List<Offset> umriss, normale;
  static const je = 1.0;

  /// Wie weit der eigene Schnitt an jeder Stelle danebenliegt (nach außen über null).
  late final List<double> abweichung;

  /// Weiter weg von der Linie kommt die Schere nicht.
  static const spiel = 3.0;

  /// Die Namen von links, ein leerer dort, wo das Loch ist.
  late final List<String> namen;
  int gezaehlt = 0;

  late Scherenphase phase;

  /// Wie weit herum die Schere ist, und wo man abgesetzt hat.
  double weg = 0;
  final absaetze = <double>[];
  bool schneidet = false;
  Offset? _ziel;
  double _auto = 0, _schnipp = 0, _los = 0;
  double seit = 0;
  int fehler = 0, tipps = 0;
  bool glimmt = false;

  double get lang => umriss.length * je;
  int get loch => namen.indexOf('');
  bool get geschafft => phase == Scherenphase.schatten;
  bool get fertig => geschafft && seit > 4.2;

  /// Wie weit man im Mittel neben der Linie war.
  double get zittern => abweichung.fold(0.0, (m, x) => m + x.abs()) / abweichung.length;

  /// Wo die Schere gerade ist, und wohin sie zeigt.
  Offset get schere {
    final i = (weg / je).floor() % umriss.length;
    return umriss[i] + normale[i] * abweichung[i];
  }

  Offset get richtung {
    final i = (weg / je).floor() % umriss.length, t = umriss[(i + 3) % umriss.length] - umriss[(i - 1 + umriss.length) % umriss.length];
    return t / math.max(1e-6, t.distance);
  }

  /// Tippt jemanden in der Reihe an.
  Scherending? zaehle(int i) {
    if (phase != Scherenphase.reihe || i < gezaehlt) return null;
    glimmt = false;
    notifyListeners();
    if (i > gezaehlt) {
      fehler++;
      return Scherending.falschherum;
    }
    gezaehlt++;
    if (gezaehlt == namen.length) {
      phase = Scherenphase.schnitt;
      return Scherending.gezaehlt;
    }
    return i == loch ? Scherending.loch : Scherending.schild;
  }

  /// Setzt die Schere an. [nah]: So weit daneben darf der Finger sein.
  bool setzeAn(Offset p, {double nah = 16}) {
    if (phase != Scherenphase.schnitt || (p - schere).distance > nah) return false;
    schneidet = true;
    glimmt = false;
    _ziel = p;
    _los = weg;
    _auto = 0;
    notifyListeners();
    return true;
  }

  void fuehre(Offset p) => _ziel = schneidet ? p : null;

  /// Hebt die Schere. Mitten im Schnitt sieht man das für immer.
  Scherending? hebe() {
    if (!schneidet) return null;
    schneidet = false;
    _ziel = null;
    notifyListeners();
    if (weg < 3 || weg > lang - 4 || weg - _los < 1.5) return null;
    absaetze.add(weg);
    return Scherending.abgesetzt;
  }

  /// Schneller schneidet niemand.
  static const tempo = 44.0;

  /// Geht weiter. [hoere] bekommt, was dabei geschieht.
  void schritt(double dt, void Function(Scherending) hoere) {
    if (phase == Scherenphase.schnitt) {
      final n = umriss.length;
      var bis = weg, soll = 0.0;
      if (_auto > weg) {
        bis = math.min(_auto, weg + tempo * dt);
      } else if (_ziel case final p? when schneidet) {
        // Der nächste Punkt der Linie, ein Stück voraus gesucht, damit niemand abkürzt. Voraus zählt ein wenig mehr, sonst hängt man in engen Ecken fest.
        var am = 1e9, wo = weg;
        for (var s = weg; s <= math.min(lang, weg + 16); s += je) {
          final d = (umriss[(s / je).floor() % n] - p).distance - (s - weg) * 0.3;
          if (d < am) (am, wo) = (d, s);
        }
        if (am < 26) bis = math.min(wo, weg + tempo * dt);
        final i = (bis / je).floor() % n, ab = p - umriss[i];
        soll = (ab.dx * normale[i].dx + ab.dy * normale[i].dy).clamp(-spiel, spiel);
      }
      if (bis > weg) {
        final von = (weg / je).floor(), nach = (bis / je).floor();
        for (var i = von + 1; i <= nach; i++) {
          // Die Klingen folgen der Hand ein wenig träge. Am Ende trifft der Schnitt wieder seinen Anfang.
          final rest = ((n - i) / 10).clamp(0.0, 1.0);
          abweichung[i % n] = (abweichung[(i - 1) % n] + (soll - abweichung[(i - 1) % n]) * 0.24) * rest;
        }
        if ((bis / 13).floor() > (_schnipp / 13).floor()) hoere(Scherending.schnipp);
        _schnipp = weg = bis;
        if (weg >= lang - 1.5) {
          weg = lang;
          schneidet = false;
          phase = Scherenphase.schatten;
          hoere(Scherending.heraus);
        }
      }
    } else if (geschafft) {
      final war = fertig;
      seit += dt;
      if (fertig && !war) hoere(Scherending.fertig);
    }
    notifyListeners();
  }

  /// Beim ersten Mal leuchtet es, danach geschieht es: ein Name mehr, oder ein Viertel des Weges.
  Scherending? tipp() {
    if (geschafft) return null;
    tipps++;
    notifyListeners();
    if (!glimmt) {
      glimmt = true;
      return null;
    }
    if (phase == Scherenphase.reihe) return zaehle(gezaehlt);
    _auto = math.min(lang, weg + lang / 4 + 1);
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (absaetze.length > 1 || zittern > 1.3 ? 1 : 0) - (absaetze.length > 5 || tipps > 4 ? 1 : 0)));
}
