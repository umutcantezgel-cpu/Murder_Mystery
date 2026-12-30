import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Stück auf dem Pult, das angeblich nicht hereindarf.
class Schlupfsache {
  Schlupfsache(Map<String, Object?> j)
    : id = j.text('id'),
      bild = j.text('bild'),
      farbe = j.text('farbe'),
      name = j.text('name'),
      sagt = j.text('sagt'),
      vorher = j.text('vorher'),
      nachher = j.text('nachher'),
      gut = j.text('gut');

  final String id, bild, farbe, name;

  /// Was der Wachdienst dagegen hat, und was man antwortet, wenn das Loch gefunden ist.
  final String sagt, gut;

  /// Was auf dem Anhänger steht, bevor und nachdem es durch die Vorschrift geschlüpft ist.
  final String vorher, nachher;
  final versucht = <(int, int)>{};
  bool durch = false, gesagt = false;
}

/// Ein Satz aus den Vorschriften. Was zwischen zwei senkrechten Strichen steht, ist die dünne Stelle.
class Schlupfsatz {
  Schlupfsatz(Map<String, Object?> j) : fuer = j.text('fuer'), gegen = j.text('gegen') {
    final teile = j.text('text').split('|');
    var i = 0;
    for (final (n, t) in teile.indexed) {
      for (final w in t.split(' ')) {
        if (w.isEmpty) continue;
        // Ein Satzzeichen gleich hinter der dünnen Stelle gehört noch zum Wort davor.
        if (n > 0 && worte.isNotEmpty && !t.startsWith(' ') && w == t.split(' ').first && !RegExp(r'^\p{L}', unicode: true).hasMatch(w)) {
          worte.last += w;
          continue;
        }
        worte.add(w);
        if (n.isOdd) loch.add(i);
        i++;
      }
    }
  }

  /// Welches Ding hier hindurchpasst, und welches der Satz verbietet.
  final String fuer, gegen;
  final worte = <String>[];
  final loch = <int>{};
  bool offen = false;

  String get text => worte.join(' ');
}

class Schlupfseite {
  Schlupfseite(Map<String, Object?> j) : titel = j.text('titel'), saetze = [for (final s in j.liste('saetze')) Schlupfsatz(s)];

  final String titel;
  final List<Schlupfsatz> saetze;
}

enum Schlupfsagt { nimmt, blaettert, durch, prallt, tipp, geschafft }

/// Zu jedem Stück gibt es eine Vorschrift, und in jeder Vorschrift ist irgendwo ein Loch: Man wirft das Stück auf den Satz, der es durchlässt. Siehe docs/HANDGRIFFE.md, `schlupfloch`.
class SchlupfSpiel extends ChangeNotifier {
  SchlupfSpiel(Map<String, Object?> szene)
    : sachen = [for (final j in szene.liste('sachen')) Schlupfsache(j)],
      seiten = [for (final j in szene.liste('seiten')) Schlupfseite(j)];

  final List<Schlupfsache> sachen;
  final List<Schlupfseite> seiten;

  /// Welches Stück man in der Hand hat, welche Seite offen liegt und welche davor offen lag.
  int hand = 0, seite = 0, davor = 0, fehler = 0, tipps = 0;

  /// Womit und wohin zuletzt geworfen wurde.
  int flog = -1, traf = -1, trafSeite = -1;
  double seitSeite = 9, seitWurf = 9, seitEnde = 0;
  bool _anfang = true, glueckte = false;

  /// Null: kein Tipp. Eins: die Seite stimmt, der Reiter leuchtet. Zwei: der Satz leuchtet.
  int glimmt = 0;

  /// So lange dauert ein Wurf durch das Papier, und so lange der Rückprall.
  static const fall = 1.5, prall = 0.75, wechsel = 0.4;

  Schlupfsache get sache => sachen[hand];
  int get erledigt => sachen.where((s) => s.durch).length;
  bool get fertig => sachen.isNotEmpty && erledigt == sachen.length;
  bool get fliegt => seitWurf < (glueckte ? fall : prall);

  void _neu() => notifyListeners();

  void beginne(void Function(Schlupfsagt) sag) {
    if (!_anfang || sachen.isEmpty) return;
    _anfang = false;
    nimm(0, sag);
    davor = seite;
    seitSeite = 9;
  }

  /// Wo [id] hindurchpasst (oder, mit [gegen], wo es verboten ist): Seite und Satz.
  (int, int)? wo(String id, {bool gegen = false}) {
    for (final (i, s) in seiten.indexed) {
      for (final (n, z) in s.saetze.indexed) {
        if ((gegen ? z.gegen : z.fuer) == id) return (i, n);
      }
    }
    return null;
  }

  /// Nimmt ein Stück vom Pult. Beim ersten Mal schlägt der Wachdienst gleich auf, warum es nicht hereindarf.
  void nimm(int i, void Function(Schlupfsagt) sag) {
    if (i < 0 || i >= sachen.length || sachen[i].durch || fertig) return;
    if (i != hand) glimmt = 0;
    hand = i;
    if (!sache.gesagt) {
      sache.gesagt = true;
      if (wo(sache.id, gegen: true) case final w?) _schlage(w.$1);
    }
    sag(Schlupfsagt.nimmt);
    _neu();
  }

  void _schlage(int i) {
    if (i == seite) return;
    davor = seite;
    seite = i;
    seitSeite = 0;
    if (glimmt == 1) glimmt = 0;
  }

  void blaettere(int zu, void Function(Schlupfsagt) sag) {
    final i = zu % seiten.length;
    if (fertig || i == seite) return;
    _schlage(i);
    sag(Schlupfsagt.blaettert);
    _neu();
  }

  /// Wirft das Stück aus der Hand auf den Satz [n] der offenen Seite.
  void wirf(int n, void Function(Schlupfsagt) sag) {
    if (fertig || sache.durch || n < 0 || n >= seiten[seite].saetze.length) return;
    final z = seiten[seite].saetze[n];
    flog = hand;
    traf = n;
    trafSeite = seite;
    seitWurf = 0;
    glueckte = z.fuer == sache.id;
    if (!glueckte) {
      if (sache.versucht.add((seite, n))) fehler++;
      sag(Schlupfsagt.prallt);
      return _neu();
    }
    sache.durch = z.offen = true;
    glimmt = 0;
    seitEnde = 0;
    sag(Schlupfsagt.durch);
    _neu();
  }

  /// Fängt ein Stück auf, das gerade zurückprallt.
  void fange() {
    if (!glueckte) seitWurf = 9;
  }

  /// Der erste Tipp schlägt die richtige Seite auf, der zweite zeigt den Satz, der dritte wirft.
  void tipp(void Function(Schlupfsagt) sag) {
    if (fertig) return;
    if (sache.durch) weiter(sag);
    final w = wo(sache.id);
    if (w == null) return;
    tipps++;
    if (glimmt < 1) {
      _schlage(w.$1);
      glimmt = 1;
      sag(Schlupfsagt.tipp);
    } else if (glimmt < 2) {
      _schlage(w.$1);
      glimmt = 2;
      sag(Schlupfsagt.tipp);
    } else {
      _schlage(w.$1);
      wirf(w.$2, sag);
    }
    _neu();
  }

  /// Ist ein Stück durch, liegt das nächste schon bereit.
  void weiter(void Function(Schlupfsagt) sag) {
    for (var d = 1; d < sachen.length; d++) {
      final i = (hand + d) % sachen.length;
      if (!sachen[i].durch) return nimm(i, sag);
    }
  }

  /// Wie lange man lesen darf, bevor das nächste Stück drankommt.
  static const lesen = 3.4;

  void schritt(double dt, void Function(Schlupfsagt) sag) {
    seitSeite += dt;
    seitWurf += dt;
    if (fertig) {
      final vorher = seitEnde;
      seitEnde += dt;
      if (vorher < fall + 0.4 && seitEnde >= fall + 0.4) sag(Schlupfsagt.geschafft);
      return;
    }
    if (sache.durch && seitWurf >= lesen) weiter(sag);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - fehler ~/ (sachen.length + 1) - tipps ~/ 4).clamp(1, 3));
}
