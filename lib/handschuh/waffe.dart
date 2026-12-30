import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../bunterabend/monokel.dart';
import '../bunterabend/nummer.dart';
import '../bunterabend/nummern/loesung.dart' show abgabewort;
import '../bunterabend/torte.dart';
import '../bunterabend/zwischen.dart';
import '../generalprobe/probe.dart';
import '../kabinett/runde.dart' show Aufgabe;
import '../kabinett/verschicken.dart' show uhrzeit;
import '../l10n/lookup.dart';

/// Womit man sich duelliert. Wehtun kann damit niemand. Die Nummer steht in jedem verschickten Handschuh, darum kommen neue
/// Waffen nur hinten dazu.
enum Waffe {
  monokel(Nummernart.monokel),
  torte(Nummernart.teilen),
  uhr(Nummernart.zwoelf),
  glas(Nummernart.glas),
  klatsche(Nummernart.applaus),
  etui(Nummernart.fehlt),
  lampe(Nummernart.tat),
  glocke(Nummernart.butler),
  sanduhr(null),
  buch(null);

  const Waffe(this.nummer);

  /// Die kurze Nummer aus dem bunten Abend dahinter. Sanduhr (Überstunden beim Butler) und Buch (Rätselkabinett) haben eigene.
  final Nummernart? nummer;

  /// Für alle gleich schwer, sonst wäre es kein Duell.
  static const stufe = 2;

  /// Nur Rätsel, die in ein, zwei Minuten gelöst sind.
  static const raetsel = ['lampen', 'klopfen', 'blinken', 'reihe', 'sterne', 'rohrpost', 'dietrich', 'gitter', 'magnet', 'schloss'];
  static Aufgabe aufgabe(int saat) => (art: raetsel[saat % raetsel.length], stufe: stufe, saat: saat);

  /// Gelöst in so vielen Sekunden, und wie sauber (eins bis drei). Wer sich helfen lässt, bezahlt das mit Zeit.
  static int geloest(int sekunden, int guete) => math.min(sekunden, 5999) * 10 + guete.clamp(1, 3);
  static int _sekunden(int x) => x ~/ 10 + 20 * (3 - x % 10);

  /// Wie weit daneben. Je kleiner, desto besser; nur das entscheidet, wer die Runde gewinnt.
  int daneben(int x, int saat) => switch (this) {
    monokel => Monokel.daneben(x),
    torte => Torte.daneben(x),
    uhr => x.abs(),
    glas => (x - Glas(saat).zahl).abs(),
    sanduhr => -x,
    buch => _sekunden(x),
    _ => x,
  };

  /// Von null bis hundert, für die Länge der Klinge im Bild.
  int punkte(int x, int saat) => switch (this) {
    sanduhr => (x * 2.5).round().clamp(0, 100),
    buch => ((240 - _sekunden(x)) / 225 * 100).round().clamp(0, 100),
    _ => Probe.bewerte(nummer!, x, saat),
  };

  /// Was geschafft wurde, in Worten.
  String wort(L l, int x) => switch (this) {
    sanduhr => l.hand_klingeln(x),
    buch => uhrzeit(_sekunden(x)),
    _ => abgabewort(l, nummer!, x),
  };

  /// Ein Ergebnis, das ungefähr [punkte] wert ist: So spielen die Mitglieder des Fechtclubs.
  int ausgedacht(int saat, int punkte, math.Random z) {
    final p = punkte.clamp(0, 100) / 100;
    int fall(num voll, num leer) => (leer - p * (leer - voll)).round();
    final links = z.nextBool() ? -1 : 1;
    switch (this) {
      case monokel:
        final weg = fall(15, 220), schief = weg / 1000, wo = z.nextDouble() * math.pi;
        return Monokel.ausgedacht(weg, [for (var i = 0; i < 8; i++) 1 + math.cos(i * math.pi / 2 + wo) * schief * 1.4]);
      case torte:
        final t = Torte(saat), winkel = z.nextDouble() * 2 * math.pi, soll = 500 + links * fall(5, 160);
        // Der Anteil fällt, je weiter der Schnitt nach außen rückt.
        var a = -0.9, b = 0.9;
        for (var i = 0; i < 24; i++) {
          final m = (a + b) / 2;
          t.tausendstel((winkel: winkel, stelle: m)) > soll ? a = m : b = m;
        }
        return t.packe((winkel: winkel, stelle: (a + b) / 2));
      case uhr:
        return links * fall(80, 1500);
      case glas:
        final n = Glas(saat).zahl, weg = (n * (0.6 - p * 0.57)).round();
        return n + weg > Glas.hoechstens ? n - weg : n + links * weg;
      case klatsche:
        return fall(25, 260);
      case etui:
        return fall(3000, 18000);
      case lampe:
        return fall(2500, 9000);
      case glocke:
        final patzer = p > 0.8 ? 0 : ((0.9 - p) * 5).round();
        return Klingelsturm.packe(patzer, ((480 - (p * 100 + 4 * patzer) / 100 * 330) / 10).clamp(12, 60));
      case sanduhr:
        return math.max(3, (p * 40).round());
      case buch:
        return geloest((240 - p * 225).round(), 3);
    }
  }

  /// Der Same einer Runde ist klein genug für einen kurzen Link.
  static int neueSaat(math.Random z) => z.nextInt(1 << 24);

  static Iterable<Waffe> gemischt(int saat) => [...values]..shuffle(RngRandom(Rng(saat)));
}
