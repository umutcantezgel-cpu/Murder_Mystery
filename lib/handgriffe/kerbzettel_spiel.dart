import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Kerbding { gedreht, gelegt, beisammen, passtnicht, hell, dunkel, jahr, allejahre, licht, fertig }

enum Kerbphase { legen, farbe, zeit }

/// Ein Stück des zerschnittenen Bogens. [ort] zählt in Feldern: Auf (0.5, 0.5) liegt die Mitte des ersten.
class Kerbstueck {
  Kerbstueck(Map<String, Object?> d, this.platz) : worte = d.text('text'), sagt = d.text('sagt'), dazu = d.text('dazu'), jahr = d['jahr'] == null ? null : d.ganz('jahr'), ort = platz;

  /// Was darauf steht, was man dazu denkt, und was man denkt, wenn man sein Jahr kennt.
  final String worte, sagt, dazu;

  /// Seit wann Licht und Luft daran kommen. 0 heißt: erst jetzt.
  final int? jahr;

  /// Wohin es gehört.
  final Offset platz;

  Offset ort;

  /// Vierteldrehungen. Aufrecht liegt es bei 0.
  int dreh = 0;
  bool liegt = true, datiert = false;
}

/// Ein Bogen, in Wellen zerschnitten. Man dreht jedes Stück und legt es an, bis die Wellen ineinandergreifen. Kennt jedes Stück sein Jahr, kommt danach
/// ein Fächer mit gefärbten Blättern, jedes mit einem Loch: Über dem richtigen Papier sieht man das Loch nicht mehr.
class KerbSpiel extends ChangeNotifier {
  KerbSpiel(this.szene) {
    final alle = szene.liste('stuecke');
    spalten = szene.ganz('spalten', alle.length);
    stuecke = [for (final (i, d) in alle.indexed) Kerbstueck(d, Offset(i % spalten + 0.5, i ~/ spalten + 0.5))];
    jahre = [for (final j in szene.text('jahre').split(',')) ?int.tryParse(j)];
    // Was lose daliegt, ist verdreht, außer im leichtesten Fall.
    final zufall = math.Random(szene.ganz('saat', 5)), lose = szene.ganz('lose', stuecke.length).clamp(1, stuecke.length);
    for (final s in stuecke.skip(stuecke.length - lose)) {
      s
        ..liegt = false
        ..dreh = szene.ja('gerade') ? 0 : 1 + zufall.nextInt(3);
    }
  }

  final Map<String, Object?> szene;
  late final List<Kerbstueck> stuecke;
  late final int spalten;

  /// Die Blätter des Fächers, vom ältesten zum neuesten.
  late final List<int> jahre;

  Kerbphase phase = Kerbphase.legen;
  int fehler = 0, tipps = 0;

  /// Welches Stück und welches Blatt ein Tipp gerade zeigt.
  int? glimmt, glimmtBlatt;

  /// Wie lange die Zeit am Ende schon läuft, und bei welchem Jahr sie steht.
  double seit = 0;
  int stufe = -1;

  /// So lange bleibt die Zeit bei jedem Jahr stehen.
  static const je = 3.2;

  int get zeilen => (stuecke.length - 1) ~/ spalten + 1;
  Iterable<int> get lose => [for (final (i, s) in stuecke.indexed) if (!s.liegt) i];
  int get liegen => stuecke.where((s) => s.liegt).length;
  int get datiert => stuecke.where((s) => s.datiert).length;
  bool get mitJahren => jahre.isNotEmpty && stuecke.any((s) => s.jahr != null);

  /// Die Jahre, in denen etwas ans Licht kam, der Reihe nach. Jetzt kommt zuletzt.
  late final List<int> stationen = {for (final s in stuecke) ?s.jahr}.toList()..sort((a, b) => _alt(a).compareTo(_alt(b)));
  static int _alt(int jahr) => jahr == 0 ? 9999 : jahr;

  bool get geschafft => phase == Kerbphase.zeit;
  bool get fertig => geschafft && seit > (mitJahren ? stationen.length * je + 0.4 : 1.6);

  /// Wie gelb Papier aus diesem Jahr ist: 0 ganz frisch, 1 so alt wie das älteste Blatt im Fächer.
  double ton(int? jahr) {
    final i = jahr == null ? -1 : jahre.indexOf(jahr);
    return i < 0 || jahre.length < 2 ? 0.45 : 1 - i / (jahre.length - 1);
  }

  /// Eine Vierteldrehung im Uhrzeigersinn.
  Kerbding? drehe(int i) {
    if (phase != Kerbphase.legen || stuecke[i].liegt) return null;
    stuecke[i].dreh = (stuecke[i].dreh + 1) % 4;
    notifyListeners();
    return Kerbding.gedreht;
  }

  /// Lässt ein Stück los. Passt es, bleibt es liegen, sonst muss es zurück auf den Tisch.
  Kerbding? lege(int i, Offset ort) {
    final s = stuecke[i];
    if (phase != Kerbphase.legen || s.liegt) return null;
    s.ort = ort;
    notifyListeners();
    bool nah(Offset p) => (ort.dx - p.dx).abs() < 0.46 && (ort.dy - p.dy).abs() < 0.4;
    if (nah(s.platz) && s.dreh == 0) {
      s
        ..liegt = true
        ..ort = s.platz;
      glimmt = null;
      if (liegen < stuecke.length) return Kerbding.gelegt;
      phase = mitJahren ? Kerbphase.farbe : Kerbphase.zeit;
      return Kerbding.beisammen;
    }
    if (!stuecke.any((t) => nah(t.platz))) return null;
    fehler++;
    return Kerbding.passtnicht;
  }

  /// Hält das Blatt mit dem Loch über ein Stück.
  Kerbding? halte(int blatt, int i) {
    final s = stuecke[i];
    if (phase != Kerbphase.farbe || s.datiert || s.jahr == null) return null;
    notifyListeners();
    final d = ton(jahre[blatt]) - ton(s.jahr);
    if (d.abs() > 0.001) {
      fehler++;
      return d > 0 ? Kerbding.dunkel : Kerbding.hell;
    }
    s.datiert = true;
    glimmt = glimmtBlatt = null;
    if (stuecke.any((t) => !t.datiert && t.jahr != null)) return Kerbding.jahr;
    phase = Kerbphase.zeit;
    return Kerbding.allejahre;
  }

  /// Der erste Tipp zeigt, was wohin gehört, der zweite tut es.
  Kerbding? tipp() {
    tipps++;
    notifyListeners();
    switch (phase) {
      case Kerbphase.legen:
        final i = glimmt ?? lose.first;
        if (glimmt == null) {
          glimmt = i;
          return null;
        }
        stuecke[i].dreh = 0;
        return lege(i, stuecke[i].platz);
      case Kerbphase.farbe:
        final i = glimmt ?? stuecke.indexWhere((s) => !s.datiert && s.jahr != null), b = jahre.indexOf(stuecke[i].jahr!);
        if (glimmt == null) {
          glimmt = i;
          glimmtBlatt = b;
          return null;
        }
        return halte(b, i);
      case Kerbphase.zeit:
        return null;
    }
  }

  /// Lässt am Ende die Jahre vergehen.
  void schritt(double dt, void Function(Kerbding) hoere) {
    if (!geschafft) return;
    final war = fertig;
    seit += dt;
    if (mitJahren && stufe + 1 < stationen.length && seit > (stufe + 1) * je + 1.2) {
      stufe++;
      hoere(Kerbding.licht);
    }
    if (fertig && !war) hoere(Kerbding.fertig);
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 2 ? 1 : 0) - (fehler > 6 || tipps > 3 ? 1 : 0)));
}
