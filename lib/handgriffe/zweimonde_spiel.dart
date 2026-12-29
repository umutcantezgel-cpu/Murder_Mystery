import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Monding { gestellt, falsch, seite, gedreht, zugleich, doppelt, nein, geschafft, fertig }

/// Wer den Mond wann, wo und wie gesehen hat.
class Sichtung {
  Sichtung(Map<String, Object?> d) : id = d.text('id'), um = d.text('um'), ort = d.text('ort'), links = d.text('bauch') == 'links', text = d.text('text'), gut = d.text('gut');

  /// Wer es gesehen hat. Davon hängt das Gesicht auf dem Zettel ab.
  final String id;
  final String um, ort, text;

  /// Der Bauch zeigt nach links, wie bei einem C.
  final bool links;

  /// Was man denkt, wenn er richtig steht.
  final String gut;

  int get minute {
    final t = um.split('.').map(int.parse).toList();
    return t.first * 60 + t.last;
  }
}

/// Eine Pappfigur wandert durch ein aufgeschnittenes Haus, von einer Beobachtung zur nächsten. Bei der letzten müsste sie zur selben Zeit an zwei
/// Orten sein. Wer dann noch einmal fest zieht, merkt: Die Pappe ist doppelt. Zum Schluss sagt man, wo der andere vorher schon war.
class MondSpiel extends ChangeNotifier {
  MondSpiel(this.szene) {
    sichtungen = [for (final d in szene.liste('sichtungen')) Sichtung(d)];
    links = !sichtungen.first.links;
  }

  final Map<String, Object?> szene;
  late final List<Sichtung> sichtungen;

  /// Welche Beobachtung gerade dran ist.
  int n = 0;

  /// Wo die erste Figur steht, und wohin ihr Bauch zeigt.
  String? ort;
  late bool links;

  /// Man hat gemerkt, dass sie nicht an zwei Orten zugleich sein kann.
  bool klebt = false;

  /// Die zweite Figur ist abgezogen und steht hier.
  String? ort2;

  bool geschafft = false;
  double seit = 0;
  int fehler = 0, tipps = 0;

  /// Der Ort, auf den der Tipp zeigt.
  String? glimmt;

  Sichtung get dran => sichtungen[math.min(n, sichtungen.length - 1)];
  bool get letzte => n == sichtungen.length - 1;
  bool get zwei => ort2 != null;

  /// Die Zeit auf der Uhr am Giebel.
  int get minute => dran.minute;

  Monding _passt() {
    n++;
    glimmt = null;
    return Monding.gestellt;
  }

  Monding? stelle(String o) {
    if (geschafft || zwei) return null;
    notifyListeners();
    final s = dran;
    if (letzte) {
      if (o == ort) return null;
      if (o != s.ort) {
        fehler++;
        return Monding.falsch;
      }
      if (!klebt) {
        klebt = true;
        return Monding.zugleich;
      }
      ort2 = o;
      n++;
      glimmt = null;
      return Monding.doppelt;
    }
    if (o == ort && o != s.ort) return null;
    ort = o;
    if (o != s.ort) {
      fehler++;
      return Monding.falsch;
    }
    return links == s.links ? _passt() : Monding.seite;
  }

  Monding? drehe() {
    if (geschafft || zwei || letzte) return null;
    links = !links;
    notifyListeners();
    return ort == dran.ort && links == dran.links ? _passt() : Monding.gedreht;
  }

  /// Welche der früheren Beobachtungen auch schon der andere war.
  Monding? waehle(String o) {
    if (geschafft || !zwei) return null;
    final s = sichtungen.where((s) => s.ort == o).firstOrNull;
    if (s == null || s == sichtungen.last) return null;
    notifyListeners();
    if (s.links != sichtungen.last.links) {
      fehler++;
      return Monding.nein;
    }
    geschafft = true;
    glimmt = null;
    return Monding.geschafft;
  }

  static const stille = 3.4;
  bool get fertig => geschafft && seit > stille;

  Monding? schritt(double dt) {
    if (!geschafft) return null;
    final war = fertig;
    seit += dt;
    notifyListeners();
    return fertig && !war ? Monding.fertig : null;
  }

  /// Erst leuchtet der Ort, dann geht die Figur hin, und wenn nötig, dreht sie sich.
  Monding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (zwei) {
      final o = sichtungen.firstWhere((s) => s.links == sichtungen.last.links).ort;
      if (glimmt == o) return waehle(o);
      glimmt = o;
    } else if (!letzte && ort == dran.ort) {
      return drehe();
    } else if (glimmt == dran.ort) {
      return stelle(dran.ort);
    } else {
      glimmt = dran.ort;
    }
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 1 ? 1 : 0) - (tipps > 2 ? 1 : 0)));
}
