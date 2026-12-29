import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Deckding { fenster, teller, weg, zuwenig, mitte, hocker, stimmt, loeffel, alleLoeffel, serviette, gedeckt, fertig }

enum Deckphase { teller, loeffel, servietten, gedeckt }

/// Ein Fenster im Haus: wer dahinter wohnt, und was dort sonst noch steht.
class Deckfenster {
  Deckfenster(Map<String, Object?> d) : id = d.text('id'), leute = d.worte('leute'), ding = d.text('ding'), text = d.text('text');

  /// Auch das Stockwerk: `dritter`, `zweiter`, `links`, `rechts`, `unten`, `keller`.
  final String id;
  final List<String> leute;
  final String ding, text;
}

/// Einen Tisch decken, ohne dass jemand sagt, für wie viele. Es gibt mehr Plätze als Teller, die gebraucht werden, und wer wissen will, wie viele
/// kommen, sieht in die Fenster. Danach die Löffel und die Servietten, einmal um den Tisch herum.
class DeckSpiel extends ChangeNotifier {
  DeckSpiel(this.szene) {
    fenster = [for (final d in szene.liste('fenster')) Deckfenster(d)];
    gaeste = szene.worte('gaeste');
  }

  final Map<String, Object?> szene;
  late final List<Deckfenster> fenster;

  /// Wer an welchem Stuhl sitzt, der Reihe nach.
  late final List<String> gaeste;

  static const stuehle = 8, mitte = 8, hocker = 9, plaetze = 10;

  final offen = <int>{};
  final teller = <int>{}, loeffel = <int>[], servietten = <int>[];
  Deckphase phase = Deckphase.teller;
  int fehler = 0, tipps = 0;

  /// Worauf der Tipp zeigt: ein Fenster (`f`), ein Platz (`p`) oder die Glocke (`g`).
  (String, int)? glimmt;
  double seit = 0;

  Set<int> get richtig => {for (var i = 0; i < gaeste.length; i++) i, mitte};
  bool get geschafft => phase == Deckphase.gedeckt;
  static const stille = 3.2;
  bool get fertig => geschafft && seit > stille;

  Deckding? oeffne(int i) {
    if (geschafft) return null;
    offen.add(i);
    if (glimmt == ('f', i)) glimmt = null;
    notifyListeners();
    return Deckding.fenster;
  }

  Deckding? stelle(int platz) {
    if (phase != Deckphase.teller || !teller.add(platz)) return null;
    if (glimmt == ('p', platz)) glimmt = null;
    notifyListeners();
    return Deckding.teller;
  }

  Deckding? nimm(int platz) {
    if (phase != Deckphase.teller || !teller.remove(platz)) return null;
    if (glimmt == ('p', platz)) glimmt = null;
    notifyListeners();
    return Deckding.weg;
  }

  /// Die Tischglocke: Jetzt wird nachgezählt.
  Deckding? laeute() {
    if (phase != Deckphase.teller) return null;
    notifyListeners();
    if (setEquals(teller, richtig)) {
      phase = Deckphase.loeffel;
      glimmt = null;
      return Deckding.stimmt;
    }
    fehler++;
    return teller.contains(hocker) ? Deckding.hocker : (teller.containsAll([for (var i = 0; i < gaeste.length; i++) i]) ? Deckding.mitte : Deckding.zuwenig);
  }

  /// Legt einen Löffel oder eine Serviette zu einem Teller.
  Deckding? lege(int platz) {
    if (!teller.contains(platz)) return null;
    if (phase == Deckphase.loeffel && !loeffel.contains(platz)) {
      loeffel.add(platz);
      notifyListeners();
      if (loeffel.length < teller.length) return Deckding.loeffel;
      phase = Deckphase.servietten;
      return Deckding.alleLoeffel;
    }
    if (phase == Deckphase.servietten && !servietten.contains(platz)) {
      servietten.add(platz);
      notifyListeners();
      if (servietten.length < teller.length) return Deckding.serviette;
      phase = Deckphase.gedeckt;
      return Deckding.gedeckt;
    }
    return null;
  }

  Deckding? schritt(double dt) {
    if (!geschafft) return null;
    final war = fertig;
    seit += dt;
    notifyListeners();
    return fertig && !war ? Deckding.fertig : null;
  }

  Deckding? tipp() {
    if (geschafft) return null;
    tipps++;
    notifyListeners();
    if (phase != Deckphase.teller) {
      final schon = phase == Deckphase.loeffel ? loeffel : servietten;
      return lege(teller.firstWhere((p) => !schon.contains(p)));
    }
    if (glimmt case (final was, final i)) return was == 'f' ? oeffne(i) : (was == 'g' ? laeute() : (teller.contains(i) ? nimm(i) : stelle(i)));
    for (var i = 0; i < fenster.length; i++) {
      if (!offen.contains(i)) {
        glimmt = ('f', i);
        return null;
      }
    }
    final falsch = teller.difference(richtig).firstOrNull ?? richtig.difference(teller).firstOrNull;
    glimmt = falsch == null ? ('g', 0) : ('p', falsch);
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler > 0 ? 1 : 0) - (tipps > 2 ? 1 : 0)));
}
