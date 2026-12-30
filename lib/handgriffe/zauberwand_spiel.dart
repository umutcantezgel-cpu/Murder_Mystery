import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Zeichen an der Wand. [bild] ändert sich, sobald etwas mit ihm geschieht.
class Zauberzeichen {
  Zauberzeichen(Map<String, Object?> j) : id = j.text('id'), bild = j.text('bild'), text = j.text('text'), reihe = j.zahl('reihe').toInt();

  final String id;

  /// Was einem dazu einfällt, wenn es sonst zu nichts gut ist.
  final String text;
  final int reihe;
  String bild;

  /// Lebt es schon? Dann hat es seine Farbe wieder.
  bool bunt = false, weg = false;

  /// Sekunden, seit es zuletzt anders wurde, und wie oft man daran schon etwas getan hat.
  double seit = 99;
  int stufe = 0;
}

/// Was geschieht, wenn man [was] auf [auf] zieht. Ohne [was] genügt es, [auf] anzutippen.
class Zauberregel {
  Zauberregel(Map<String, Object?> j)
    : was = j.text('was'),
      auf = j.text('auf'),
      wird = j.text('wird'),
      rest = j.text('rest'),
      texte = [for (final x in j.liste('texte')) x.text('text')],
      mal = j.zahl('mal', 1).toInt(),
      zeile = j.zahl('zeile').toInt(),
      malt = [for (final x in j.text('malt').split(',')) if (x.isNotEmpty) x];

  final String was, auf;

  /// Was man beim ersten, zweiten, dritten Mal denkt.
  final List<String> texte;

  /// Was aus dem Ziel wird, und was von dem übrig bleibt, das man gezogen hat (leer: alles, `weg`: nichts).
  final String wird, rest;

  /// So oft, bis [zeile] im Heft steht (von eins an, null: das steht nirgends).
  final int mal, zeile;

  /// Diese Zeichen bekommen dann auch ihre Farbe zurück.
  final List<String> malt;
  int getan = 0;

  String get text => texte.isEmpty ? '' : texte[(getan - 1).clamp(0, texte.length - 1)];
}

/// Eine Zeile im Heft: die kleinen Zeichen davor und was sie wirklich heißen.
class Zauberzeile {
  Zauberzeile(Map<String, Object?> j) : bilder = j.text('bilder').split(','), text = j.text('text'), zeigt = j.zahl('zeigt', 9).toInt();

  final List<String> bilder;

  /// So viele davon verrät das Heft, bevor die Zeile dasteht.
  final int zeigt;
  final String text;
  bool da = false;
  double seit = 0;
}

enum Zaubersagt { nimmt, legt, passt, nichts, ansehen, tipp, geschafft }

/// Eine Wand voller Bilderschrift, die mitspielt: Zieht man ein Zeichen auf das richtige andere, werden beide lebendig, und im Heft steht, was die Zeile bedeutet. Siehe docs/HANDGRIFFE.md, `zauberwand`.
class ZauberSpiel extends ChangeNotifier {
  ZauberSpiel(Map<String, Object?> szene)
    : zeichen = [for (final j in szene.liste('zeichen')) Zauberzeichen(j)],
      regeln = [for (final j in szene.liste('regeln')) Zauberregel(j)],
      zeilen = [for (final j in szene.liste('zeilen')) Zauberzeile(j)];

  final List<Zauberzeichen> zeichen;
  final List<Zauberregel> regeln;
  final List<Zauberzeile> zeilen;

  /// Was man in der Hand hat, und womit zuletzt etwas geschah.
  int? hand;
  int ziel = -1, fehler = 0, tipps = 0;
  double seitEnde = 0, stille = 0;

  /// Zuletzt gewirkt, für Klang und Text.
  Zauberregel? regel;
  bool glimmt = false;

  int get erledigt => zeilen.where((z) => z.da).length;
  bool get fertig => zeilen.isNotEmpty && erledigt == zeilen.length;

  void _neu() => notifyListeners();

  Zauberregel? _passt(String was, String auf) => regeln.where((r) => r.was == was && r.auf == auf).firstOrNull;

  /// Lässt sich an [i] etwas tun, ohne etwas anderes in der Hand zu haben?
  bool laesstSichTippen(int i) => !zeichen[i].weg && _passt('', zeichen[i].bild) != null;

  void nimm(int i, void Function(Zaubersagt) sag) {
    if (fertig || zeichen[i].weg) return;
    hand = i;
    stille = 0;
    sag(Zaubersagt.nimmt);
    _neu();
  }

  void legeHin(void Function(Zaubersagt) sag) {
    if (hand == null) return;
    hand = null;
    sag(Zaubersagt.legt);
    _neu();
  }

  /// Antippen: tut etwas, wo es etwas zu tun gibt, legt das aus der Hand hierher, oder nimmt dieses in die Hand.
  void tippe(int i, void Function(Zaubersagt) sag) {
    if (fertig || zeichen[i].weg) return;
    stille = 0;
    final h = hand;
    if (h == i) return legeHin(sag);
    if (h != null) return ziehe(h, i, sag);
    if (_passt('', zeichen[i].bild) case final r?) return _wirke(r, null, i, sag);
    ziel = i;
    if (zeichen[i].text.isNotEmpty) {
      sag(Zaubersagt.ansehen);
      return _neu();
    }
    nimm(i, sag);
  }

  /// Zieht [von] auf [nach].
  void ziehe(int von, int nach, void Function(Zaubersagt) sag) {
    if (fertig || von == nach || zeichen[von].weg || zeichen[nach].weg) return;
    stille = 0;
    hand = null;
    // Was auf dem anderen liegt, ist gleich: Das Messer auf die Zwiebel oder die Zwiebel auf das Messer.
    if (_passt(zeichen[von].bild, zeichen[nach].bild) case final r?) return _wirke(r, von, nach, sag);
    if (_passt(zeichen[nach].bild, zeichen[von].bild) case final r?) return _wirke(r, nach, von, sag);
    ziel = nach;
    fehler++;
    sag(Zaubersagt.nichts);
    _neu();
  }

  void _wirke(Zauberregel r, int? von, int nach, void Function(Zaubersagt) sag) {
    final z = zeichen[nach];
    ziel = nach;
    regel = r;
    glimmt = false;
    r.getan++;
    z
      ..bunt = true
      ..seit = 0
      ..stufe += 1;
    // Wer etwas mehrmals tun muss, ändert es entweder jedes Mal an einem anderen (drei Zwiebeln) oder am Ende an demselben (kneten).
    if (r.wird.isNotEmpty && (r.was.isNotEmpty || r.getan >= r.mal)) {
      z
        ..bild = r.wird
        ..stufe = 0;
    }
    if (von != null) {
      final v = zeichen[von]..bunt = true;
      if (r.rest == 'weg') {
        v.weg = true;
      } else if (r.rest.isNotEmpty) {
        v
          ..bild = r.rest
          ..seit = 0;
      }
    }
    if (r.getan == r.mal) {
      for (final x in zeichen) {
        if (r.malt.contains(x.id) && !x.bunt) {
          x
            ..bunt = true
            ..seit = 0;
        }
      }
      if (r.zeile > 0 && r.zeile <= zeilen.length) {
        zeilen[r.zeile - 1]
          ..da = true
          ..seit = 0;
      }
    }
    if (fertig) seitEnde = 0;
    sag(Zaubersagt.passt);
    _neu();
  }

  /// Was als Nächstes geht: Regel, woher (null beim Antippen) und wohin. Was im Heft fehlt, kommt zuerst dran, der Rest ist nur Spaß.
  (Zauberregel, int?, int)? get naechstes {
    for (final r in regeln) {
      if (r.getan >= r.mal || (r.zeile == 0 && !_noetig(r))) continue;
      final nach = zeichen.indexWhere((z) => !z.weg && z.bild == r.auf);
      if (nach < 0) continue;
      if (r.was.isEmpty) return (r, null, nach);
      final von = zeichen.indexWhere((z) => !z.weg && z.bild == r.was);
      if (von >= 0) return (r, von, nach);
    }
    return null;
  }

  /// Führt [r] auf Umwegen zu einer Zeile, die noch fehlt?
  bool _noetig(Zauberregel r, [int tief = 0]) =>
      tief < 8 && regeln.any((x) => x != r && x.getan < x.mal && ((r.wird.isNotEmpty && (x.was == r.wird || x.auf == r.wird)) || (r.rest.isNotEmpty && r.rest != 'weg' && x.was == r.rest)) && (x.zeile > 0 || _noetig(x, tief + 1)));

  /// Der erste Tipp lässt leuchten, was zusammengehört, der zweite tut es.
  void tipp(void Function(Zaubersagt) sag) {
    final n = naechstes;
    if (fertig || n == null) return;
    tipps++;
    stille = 0;
    hand = null;
    if (!glimmt) {
      glimmt = true;
      sag(Zaubersagt.tipp);
      return _neu();
    }
    _wirke(n.$1, n.$2, n.$3, sag);
  }

  void schritt(double dt, void Function(Zaubersagt) sag) {
    stille += dt;
    for (final z in zeichen) {
      z.seit += dt;
    }
    for (final z in zeilen) {
      if (z.da) z.seit += dt;
    }
    if (!fertig) return;
    final vorher = seitEnde;
    seitEnde += dt;
    if (vorher < 1.6 && seitEnde >= 1.6) sag(Zaubersagt.geschafft);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - fehler ~/ (zeilen.length * 2 + 2) - tipps ~/ 5).clamp(1, 3));
}
