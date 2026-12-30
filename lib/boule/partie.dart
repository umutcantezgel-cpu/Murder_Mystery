import 'dart:math' as math;

import 'regeln.dart';

/// Wie gut jemand wirft. [streuung] ist die übliche Abweichung in Metern, [mut] sagt, wie gern geschossen wird (0 bis 1).
class Hand {
  const Hand({required this.streuung, this.mut = 0.5, this.blick = 1});
  final double streuung, mut;

  /// Wie viel vom Gefälle er einrechnet: 0 heißt, er hat es noch nie bemerkt.
  final double blick;
}

/// Eine Partie bis [bis] Punkte mit je [jeder] Kugeln. Kennt weder Bild noch Text.
class Boulepartie {
  Boulepartie(this.platz, {this.bis = 7, this.jeder = 3, required this.anwurf, math.Random? zufall}) : zufall = zufall ?? math.Random() {
    welt = Boulewelt(platz);
    rest = {Seite.ich: jeder, Seite.gegner: jeder};
    dran = anwurf;
  }

  final Platz platz;
  final int bis, jeder;
  final math.Random zufall;
  final Map<Seite, int> punkte = {Seite.ich: 0, Seite.gegner: 0};

  late Boulewelt welt;
  late Map<Seite, int> rest;

  /// Wer in dieser Runde das Schweinchen wirft.
  Seite anwurf;
  late Seite dran;
  int runde = 1, _nr = 0;

  static Seite andere(Seite s) => s == Seite.ich ? Seite.gegner : Seite.ich;

  /// Das Schweinchen muss zwischen fünf und neuneinhalb Metern liegen.
  static const sauVon = 5.0, sauBis = 9.5;

  bool get ohneSau => welt.sau == null;
  bool get rundeAus => !ohneSau && rest.values.every((n) => n == 0) && welt.ruhig;
  Seite? get sieger => punkte.entries.where((e) => e.value >= bis).firstOrNull?.key;

  /// Wirft das Schweinchen oder die nächste Kugel. Danach lässt man [welt] laufen, bis alles liegt, und ruft [liegt].
  Kugel wirf(Wurfziel z) {
    final k = Kugel(_nr++, ohneSau ? null : dran);
    if (!k.istSau) rest[dran] = rest[dran]! - 1;
    welt.wirf(k, z);
    return k;
  }

  /// Alles liegt. Gibt `false` zurück, wenn das Schweinchen ungültig lag und auf seinen Platz gelegt wurde.
  bool liegt() {
    final sau = welt.sau!;
    if (welt.kugeln.length == 1) {
      dran = anwurf;
      if (sau.y >= sauVon && sau.y <= sauBis && sau.x.abs() < Platz.breite / 2 - 0.4) return true;
      sau
        ..x = 0
        ..y = 7;
      return false;
    }
    // Es wirft, wer nicht vorn liegt. Hat er keine Kugel mehr, wirft der andere seine restlichen.
    final hinten = switch (welt.stand) { null => dran, final s => andere(s.seite) };
    dran = rest[hinten]! > 0 ? hinten : andere(hinten);
    return true;
  }

  /// Zählt die Runde und räumt den Platz. Wer punktet, wirft das nächste Schweinchen.
  ({Seite seite, int punkte}) zaehle() {
    final s = welt.stand!;
    punkte[s.seite] = math.min(bis, punkte[s.seite]! + s.punkte);
    anwurf = dran = s.seite;
    return s;
  }

  void naechsteRunde() {
    runde++;
    welt = Boulewelt(platz);
    rest = {Seite.ich: jeder, Seite.gegner: jeder};
    dran = anwurf;
  }

  Map<String, Object?> toJson() => {
    'ich': punkte[Seite.ich],
    'gegner': punkte[Seite.gegner],
    'anwurf': anwurf.name,
    'runde': runde,
  };
}

/// Sucht einen Wurf: probiert viele, sieht nach, wie sie ausgehen, und nimmt den, der im Schnitt am meisten bringt.
class Boulekopf {
  Boulekopf(this.partie, this.hand);
  final Boulepartie partie;
  final Hand hand;

  math.Random get _r => partie.zufall;

  /// Normalverteilt um null.
  static double glocke(math.Random r) => math.sqrt(-2 * math.log(1 - r.nextDouble())) * math.cos(2 * math.pi * r.nextDouble());

  /// Wie gut [w] für [s] steht: gezählte Punkte, dazu ein wenig, wie nah die beste Kugel liegt.
  static double wert(Boulewelt w, Seite s) {
    final z = w.sau!, st = w.stand;
    if (st == null) return 0;
    final meine = w.reihe(s).firstOrNull, seine = w.reihe(Boulepartie.andere(s)).firstOrNull;
    return (st.seite == s ? 1 : -1) * st.punkte - 0.5 * math.min(meine?.bis(z) ?? 3, 3) + 0.2 * math.min(seine?.bis(z) ?? 3, 3);
  }

  Wurfziel _daneben(Wurfziel z, double wieviel) => (art: z.art, x: z.x + glocke(_r) * wieviel * 0.55, y: math.max(1.5, z.y + glocke(_r) * wieviel));

  double _probe(Wurfziel z, Seite s) {
    final w = partie.welt.kopie()
      ..wirf(Kugel(99, s), z)
      ..zuEnde();
    return wert(w, s);
  }

  /// Überlegt in Häppchen, damit das Bild nicht stehen bleibt: Nach jedem Schritt kommt [pause].
  Future<Wurfziel> denke({Future<void> Function()? pause}) async {
    final s = partie.dran, w = partie.welt, sau = w.sau;
    if (sau == null) {
      return _daneben((art: Wurfart.legen, x: (_r.nextDouble() - 0.5) * 1.2, y: 6 + _r.nextDouble() * 2.6), hand.streuung * 0.4);
    }
    final ideen = <Wurfziel>[];
    // Wer das Gefälle kennt, hält dagegen: Die Kugel rollt nach links, also zielt er nach rechts.
    final gegen = -partie.platz.neigung.sign * hand.blick;
    for (final art in const [Wurfart.legen, Wurfart.rollen]) {
      for (final dy in const [-0.35, -0.1, 0.1]) {
        for (final dx in const [-0.2, 0.0, 0.2]) {
          ideen.add((art: art, x: sau.x + dx + gegen * (art == Wurfart.rollen ? 0.34 : 0.14), y: sau.y + dy));
        }
      }
    }
    final er = w.reihe(Boulepartie.andere(s));
    if (w.stand?.seite != s) {
      for (final k in er.take(2)) {
        if (k.bis(sau) > 1.2 || _r.nextDouble() > hand.mut) continue;
        ideen.add((art: Wurfart.schiessen, x: k.x, y: k.y));
      }
    }
    var beste = ideen.first, bester = double.negativeInfinity;
    for (final z in ideen) {
      // Wer schlecht trifft, soll das auch wissen: Jeder Wurf wird mit der eigenen Streuung geprobt.
      var summe = 0.0;
      for (var i = 0; i < 4; i++) {
        summe += _probe(i == 0 ? z : _daneben(z, hand.streuung), s);
      }
      await pause?.call();
      if (summe > bester) (beste, bester) = (z, summe);
    }
    return _daneben(beste, hand.streuung);
  }
}
