import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Haelftending { gelegt, getauscht, abgelegt, vollstaendig, licht, naht, spalt, zurueck, ganz, fertig }

enum Haelftenphase { legen, licht, ganz }

/// Zwei Hälften eines Satzes.
class Satzpaar {
  Satzpaar(Map<String, Object?> d) : links = d.text('links'), rechts = d.text('rechts');

  /// Wie es im Kapitel steht, mit Anführungszeichen und Pünktchen.
  final String links, rechts;

  static final _vorn = RegExp(r'^[„“”"…\s]+'), _hinten = RegExp(r'[„“”"…\s]+$'), _pause = RegExp(r'[…\s]+$'), _zitat = RegExp(r'.[„“].*[“”]$');

  /// Was auf dem Papier steht: ohne Anführungszeichen und ohne Pünktchen.
  static String blank(String t) {
    final a = t.replaceFirst(_vorn, '');
    // Geht mitten in der Zeile ein Zitat auf, geht es auch wieder zu.
    return a.replaceFirst(a == t && _zitat.hasMatch(t) ? _pause : _hinten, '');
  }
}

/// Links liegen halbe Sätze unter einer Glasplatte, rechts liegen lose die anderen Hälften. Man legt sie Schnitt an Schnitt, und zuletzt geht unter dem Glas
/// das Licht an: Wo es durch den Schnitt fällt, gehören die beiden nicht zusammen.
class HaelftenSpiel extends ChangeNotifier {
  HaelftenSpiel(this.szene) {
    paare = [for (final d in szene.liste('paare')) Satzpaar(d)];
    final zufall = math.Random(szene.ganz('saat', 7)), n = paare.length;
    stapel = List.generate(n, (i) => i)..shuffle(zufall);
    // Keine Hälfte liegt am Anfang neben ihrer eigenen.
    for (var i = 0; i < n; i++) {
      if (stapel[i] == i) {
        final j = (i + 1) % n;
        final weg = stapel[i];
        stapel[i] = stapel[j];
        stapel[j] = weg;
      }
    }
    an = List.filled(n, null);
    fest = List.filled(n, false);
  }

  final Map<String, Object?> szene;
  late final List<Satzpaar> paare;

  /// An welchem Platz auf dem Tisch welche rechte Hälfte zu Hause ist.
  late final List<int> stapel;

  /// Welche rechte Hälfte neben jeder linken liegt, und was schon zusammengewachsen ist.
  late final List<int?> an;
  late final List<bool> fest;

  Haelftenphase phase = Haelftenphase.legen;

  /// Wie lange das Licht schon brennt, und welche Zeile es zuletzt geprüft hat.
  double seit = 0;
  int geprueft = -1;
  int fehler = 0, tipps = 0;
  int? glimmt;

  /// So lange dauert eine Zeile.
  static const je = 0.62, vorher = 0.7;

  bool get alleDran => !an.contains(null);
  int get stimmt => fest.where((f) => f).length;
  bool get geschafft => phase == Haelftenphase.ganz;
  bool get fertig => geschafft && seit > 2.2;
  bool passt(int zeile) => an[zeile] == zeile;
  int? zeileVon(int rechts) => an.contains(rechts) ? an.indexOf(rechts) : null;

  /// Was man liest, wenn die beiden nebeneinanderliegen.
  String satz(int zeile) => '${Satzpaar.blank(paare[zeile].links)} ${Satzpaar.blank(paare[an[zeile] ?? zeile].rechts)}';

  /// Legt die rechte Hälfte [r] neben die linke [zeile]. Liegt dort schon eine, tauschen die beiden.
  Haelftending? lege(int r, int zeile) {
    if (phase != Haelftenphase.legen || fest[zeile] || an[zeile] == r) return null;
    final her = zeileVon(r), war = an[zeile];
    if (her != null) {
      if (fest[her]) return null;
      an[her] = war;
    }
    an[zeile] = r;
    if (glimmt == r) glimmt = null;
    notifyListeners();
    return alleDran ? Haelftending.vollstaendig : (war == null ? Haelftending.gelegt : Haelftending.getauscht);
  }

  /// Nimmt eine Hälfte wieder weg.
  Haelftending? nimm(int r) {
    final z = zeileVon(r);
    if (phase != Haelftenphase.legen || z == null || fest[z]) return null;
    an[z] = null;
    notifyListeners();
    return Haelftending.abgelegt;
  }

  /// Zieht an der Kette.
  Haelftending? leuchte() {
    if (phase != Haelftenphase.legen || !alleDran) return null;
    phase = Haelftenphase.licht;
    seit = 0;
    geprueft = -1;
    notifyListeners();
    return Haelftending.licht;
  }

  void schritt(double dt, void Function(Haelftending, int) hoere) {
    if (phase == Haelftenphase.legen) return;
    final war = fertig;
    seit += dt;
    if (phase == Haelftenphase.licht) {
      if (geprueft + 1 < paare.length) {
        if (seit > vorher + (geprueft + 1) * je) {
          geprueft++;
          if (passt(geprueft)) {
            final neu = !fest[geprueft];
            fest[geprueft] = true;
            if (neu) hoere(Haelftending.naht, geprueft);
          } else {
            fehler++;
            hoere(Haelftending.spalt, geprueft);
          }
        }
      } else if (seit > vorher + paare.length * je + 0.9) {
        if (!fest.contains(false)) {
          phase = Haelftenphase.ganz;
          seit = 0;
          hoere(Haelftending.ganz, 0);
        } else {
          for (var i = 0; i < paare.length; i++) {
            if (!fest[i]) an[i] = null;
          }
          phase = Haelftenphase.legen;
          hoere(Haelftending.zurueck, 0);
        }
      }
    } else if (fertig && !war) {
      hoere(Haelftending.fertig, 0);
    }
    notifyListeners();
  }

  /// Der erste Tipp zeigt zwei, die zusammengehören, der zweite legt sie zusammen. Liegt alles richtig, zieht er an der Kette.
  Haelftending? tipp() {
    if (phase != Haelftenphase.legen) return null;
    tipps++;
    notifyListeners();
    if (alleDran && [for (var i = 0; i < paare.length; i++) i].every(passt)) return leuchte();
    final r = glimmt ?? [for (var i = 0; i < paare.length; i++) i].firstWhere((i) => !passt(i));
    if (glimmt == null) {
      glimmt = r;
      return null;
    }
    glimmt = null;
    return lege(r, r);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 2 ? 1 : 0) - (fehler > 6 || tipps > 3 ? 1 : 0)));
}
