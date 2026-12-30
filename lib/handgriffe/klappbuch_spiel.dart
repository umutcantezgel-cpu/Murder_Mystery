import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Eine ganze Figur: ein Gesicht, was es trägt und was es tut. Im Buch sind die drei Teile auf drei Streifen verteilt.
class Klappfigur {
  Klappfigur(this.nr, Map<String, Object?> j)
    : id = j.text('id'),
      kopf = j.text('kopf', j.text('id')),
      kleid = j.text('kleid'),
      beine = j.text('beine'),
      look = switch (j['look']) { final Map<Object?, Object?> m => m.cast<String, Object?>(), _ => null },
      texte = [(j.text('name'), j.text('dazu')), (j.text('als'), j.text('alsdazu')), (j.text('tut'), j.text('tutdazu'))],
      ja = j.text('text'),
      wer = j.text('wer');

  final int nr;

  /// Wessen Gesicht, welches Kostüm, welche Beine.
  final String id, kopf, kleid, beine;
  final Map<String, Object?>? look;

  /// Was auf den drei Streifen steht: eine Zeile und, kleiner, was dazugehört.
  final List<(String, String)> texte;

  /// Was jemand ([wer]) sagt, wenn die Figur beisammen ist.
  final String ja, wer;
  bool fertig = false;
  double seitFertig = 0;
}

/// Ein Drittel aller Seiten. [lage] zählt durch und läuft im Kreis: Bei 2,4 ist das dritte Blatt fast halb umgeschlagen.
class Klappstreifen {
  Klappstreifen(this.nr, this.blatt);

  final int nr;
  final List<int> blatt;
  double lage = 0, ziel = 0;
  bool gehalten = false;

  int blattBei(int i) => blatt[i % blatt.length];

  /// Was obenauf liegt, wenn das Blatt ausgeschwungen hat.
  int get offen => blattBei((gehalten ? lage : ziel).round());
  bool get ruht => !gehalten && (lage - ziel).abs() < 0.02;
}

enum Klappding {
  /// Ein Blatt ist umgeschlagen, alle drei Teile gehören zusammen, es war die letzte Figur.
  gewendet,
  passt,
  alle,

  /// Zwei der drei gehören zusammen, oder gar nichts.
  zwei,
  keins,
  geschafft,
}

typedef Klappmelder = void Function(Klappding was, {Klappfigur? figur});

/// Ein Buch, dessen Seiten in drei Streifen geschnitten sind. Man blättert jeden für sich, bis Gesicht, Kostüm und Beine zusammengehören, und klammert sie dann fest.
class KlappbuchSpiel extends ChangeNotifier {
  KlappbuchSpiel(this.szene) {
    for (final (i, j) in szene.liste('figuren').indexed) {
      figuren.add(Klappfigur(i, j));
    }
    final w = math.Random(szene.text('id').codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0xFFFFFF)), n = figuren.length;
    for (var i = 0; i < 3; i++) {
      final l = [for (var k = 0; k < n; k++) k];
      if (i > 0) l.shuffle(w);
      // Die ersten Seiten sollen noch nicht passen.
      for (var k = 0; k < n && n > 1 && streifen.any((s) => s.blatt.first == l.first); k++) {
        l.add(l.removeAt(0));
        if (n == 2) break;
      }
      streifen.add(Klappstreifen(i, l));
    }
  }

  final Map<String, Object?> szene;
  final figuren = <Klappfigur>[];
  final streifen = <Klappstreifen>[];
  int irrtum = 0, tipps = 0, gewendet = 0;
  double seitKlammer = 99, seitNein = 99, seitEnde = 0;

  /// In welcher Reihenfolge sie fertig wurden: So stehen sie am Ende auf der Bühne.
  final reihe = <int>[];
  bool _hilft = false;

  int get uebrig => figuren.length - reihe.length;
  bool get geschafft => figuren.isNotEmpty && uebrig == 0;

  /// Die Verbeugung dauert einen Augenblick.
  bool get fertig => geschafft && seitEnde > 2.4;

  /// Die drei Teile, die gerade obenauf liegen.
  List<int> get offen => geschafft ? List.filled(3, reihe.last) : [for (final s in streifen) s.offen];
  bool get ruht => streifen.every((s) => s.ruht);

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  /// Ein Satz für genau diese falsche Mischung, wenn es ihn gibt.
  Map<String, Object?>? einwand() {
    final o = offen;
    for (final j in szene.liste('irrt')) {
      final teile = [j.text('kopf'), j.text('kleid'), j.text('beine')];
      if ([for (var i = 0; i < 3; i++) teile[i].isEmpty || teile[i] == figuren[o[i]].id].every((x) => x)) return j;
    }
    return null;
  }

  // ------------------------------------------------------------------ Blättern

  void halte(int s, {required bool an}) {
    if (geschafft) return;
    streifen[s].gehalten = an;
    notifyListeners();
  }

  /// Zieht das Blatt um [d] Seiten weiter, solange man es hält.
  void ziehe(int s, double d) {
    final x = streifen[s];
    if (!x.gehalten || x.blatt.length < 2) return;
    x.lage += d;
    notifyListeners();
  }

  /// Lässt los: Mit [schwung] fällt das Blatt auf die Seite, zu der es wollte. Gibt an, ob sich etwas geändert hat.
  bool lasse(int s, double schwung) {
    final x = streifen[s]..gehalten = false, alt = x.ziel.round();
    x.ziel = (x.lage + schwung.clamp(-0.45, 0.45)).roundToDouble();
    if (x.ziel.round() != alt) gewendet++;
    notifyListeners();
    return x.ziel.round() != alt;
  }

  void blaettere(int s, int d) {
    final x = streifen[s];
    if (geschafft || x.blatt.length < 2) return;
    x
      ..gehalten = false
      ..ziel = x.ziel.roundToDouble() + d;
    gewendet++;
    notifyListeners();
  }

  // ------------------------------------------------------------------ Klammern

  Klappding? klammere() {
    if (geschafft) return null;
    seitKlammer = 0;
    notifyListeners();
    final o = offen;
    if (o[0] == o[1] && o[1] == o[2]) return _heraus(o[0]);
    irrtum++;
    seitNein = 0;
    return o.toSet().length == 2 ? Klappding.zwei : Klappding.keins;
  }

  Klappding _heraus(int f) {
    figuren[f].fertig = true;
    reihe.add(f);
    for (final s in streifen) {
      final i = s.blatt.indexOf(f);
      s
        ..blatt.removeAt(i)
        ..gehalten = false;
      if (s.blatt.isEmpty) continue;
      // Darunter liegt das nächste Blatt.
      s.lage = s.ziel = (i % s.blatt.length).toDouble();
    }
    // Es soll nicht von selbst weitergehen: Liegt darunter schon die nächste ganze Figur, rutscht das mittlere Blatt mit.
    if (uebrig > 1) {
      for (var k = 0; k < uebrig && offen.toSet().length == 1; k++) {
        streifen[1].lage = ++streifen[1].ziel;
      }
    }
    return geschafft ? Klappding.alle : Klappding.passt;
  }

  /// Sucht zu dem Gesicht, das gerade da ist, den Rest zusammen und klammert ihn fest.
  void tipp() {
    if (geschafft || _hilft) return;
    tipps++;
    final f = offen[0];
    for (final s in streifen.skip(1)) {
      s.gehalten = false;
      final n = s.blatt.length, jetzt = s.ziel.round(), da = jetzt % n, soll = s.blatt.indexOf(f);
      var d = (soll - da) % n;
      if (d > n / 2) d -= n;
      s.ziel = (jetzt + d).toDouble();
    }
    _hilft = true;
    notifyListeners();
  }

  void schritt(double dt, Klappmelder melde) {
    seitKlammer += dt;
    seitNein += dt;
    for (final s in streifen) {
      if (s.gehalten) continue;
      final vorher = s.lage.floor(), d = s.ziel - s.lage;
      s.lage = d.abs() < 0.004 ? s.ziel : s.lage + d.sign * math.min(d.abs(), dt * (1.6 + 5 * d.abs()));
      if (s.lage.floor() != vorher || s.lage == s.ziel && d != 0) melde(Klappding.gewendet);
    }
    if (_hilft && ruht) {
      _hilft = false;
      final f = figuren[offen[0]], was = klammere();
      if (was != null) melde(was, figur: f);
    }
    for (final f in figuren) {
      if (f.fertig) f.seitFertig += dt;
    }
    if (geschafft) {
      final vorher = fertig;
      seitEnde += dt;
      if (fertig && !vorher) melde(Klappding.geschafft);
    }
  }
}
