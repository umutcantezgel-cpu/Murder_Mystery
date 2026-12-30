import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import '../bunterabend/monokel.dart';
import '../bunterabend/nummer.dart';
import '../bunterabend/torte.dart';
import '../bunterabend/zwischen.dart';

/// Die kurzen Nummern, für die niemand sonst dabei sein muss.
const probenNummern = [Nummernart.glas, Nummernart.zwoelf, Nummernart.tat, Nummernart.butler, Nummernart.teilen, Nummernart.fehlt, Nummernart.monokel, Nummernart.applaus];

/// Was bei einer Probe auf dem Zettel steht.
class Probenplan {
  const Probenplan._(this.nummern, this.saat, this.stufe, {this.tag});

  /// Für alle dasselbe. Unter der Woche ist es leichter als am Wochenende.
  factory Probenplan.fuerTag(String tag) => Probenplan._gemischt(Rng.hashString('generalprobe:$tag'), const [1, 1, 2, 2, 2, 3, 3][DateTime.parse(tag).weekday - 1], tag: tag);
  factory Probenplan.frei(int saat, int stufe) => Probenplan._gemischt(saat, stufe);
  factory Probenplan.uebung(Nummernart art, int saat, int stufe) => Probenplan._([art], saat, stufe);

  factory Probenplan._gemischt(int saat, int stufe, {String? tag}) => Probenplan._(([...probenNummern]..shuffle(RngRandom(Rng(saat)))).take(nummernzahl).toList(), saat, stufe, tag: tag);

  static const nummernzahl = 6;
  final List<Nummernart> nummern;
  final int saat, stufe;

  /// Nur beim Programm des Tages, als „2026-12-30“.
  final String? tag;
  bool get uebung => nummern.length == 1;
  int saatFuer(int nr) => (saat + nr * 104729) & 0x3fffffff;
}

/// Eine Probe, so weit sie gekommen ist.
class Probe {
  Probe(this.plan, [List<int> werte = const []]) : beifall = {for (final (i, w) in werte.take(plan.nummern.length).indexed) plan.nummern[i]: w};
  final Probenplan plan;

  /// Je Nummer von null bis hundert, in der Reihenfolge des Zettels.
  final Map<Nummernart, int> beifall;
  int get nr => beifall.length;
  bool get fertig => nr >= plan.nummern.length;
  Nummernart get art => plan.nummern[nr];
  int get saat => plan.saatFuer(nr);

  /// Zu jeder Nummer sitzen zehn Mäuse im Saal. So viele davon klatschen.
  static const jeNummer = 10;
  static int maeuseFuer(int beifall) => (beifall / jeNummer).round();
  int get maeuse => beifall.values.fold(0, (s, b) => s + maeuseFuer(b));
  int get plaetze => plan.nummern.length * jeNummer;

  void gib(int antwort) => beifall[art] = bewerte(art, antwort, saat);

  /// Von null (ein Abend zum Vergessen) bis vier (ein Triumph).
  static int guete(int maeuse, int plaetze) => switch (maeuse / plaetze) { < 0.25 => 0, < 0.5 => 1, < 0.7 => 2, < 0.87 => 3, _ => 4 };

  /// Wie gut eine Antwort war. Bei [voll] klatschen alle, bei [leer] niemand, dazwischen geht es gleichmäßig.
  static int bewerte(Nummernart art, int x, int saat) {
    int fall(num wert, num voll, num leer) => ((leer - wert) / (leer - voll) * 100).round().clamp(0, 100);
    return switch (art) {
      Nummernart.glas => switch (Glas(saat).zahl) { final n => fall((x - n).abs() / n, 0.03, 0.6) },
      Nummernart.zwoelf => fall(x.abs(), 80, 1500),
      Nummernart.butler => (fall(Klingelsturm.zehntel(x), 150, 480) - 4 * Klingelsturm.patzer(x)).clamp(0, 100),
      Nummernart.teilen => fall(Torte.daneben(x), 5, 160),
      Nummernart.fehlt => fall(x, 3000, 18000),
      Nummernart.monokel => fall(Monokel.daneben(x), 15, 220),
      Nummernart.applaus => fall(x, 25, 260),
      _ => fall(x, 2500, 9000),
    };
  }
}
