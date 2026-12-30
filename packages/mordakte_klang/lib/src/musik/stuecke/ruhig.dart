import '../grund.dart';
import '../instrumente.dart';
import '../partitur.dart';
import '../pult.dart';
import 'abendfrieden.dart';
import 'blue_palm.dart';
import 'gewoelbe.dart';
import 'maskenball.dart';
import 'nachtexpress.dart';
import 'ravensmoor.dart';
import 'schlosskeller.dart';
import 'sendeschluss.dart';
import 'siegel.dart';
import 'zartbitter.dart';

// Ruhige Fassungen für die Gesprächsrunden: dieselben Harmonien und Melodien
// wie im Stück der Akte, aber langsamer, in anderer Folge und mit anderen
// Instrumenten. Am Tisch wird geredet, darum fehlen Schlagzeug und Dichte.

/// Baut aus dem Stück [aus] eine neue Partitur, deren Abschnitte [folge] nennt:
/// je Paar der erste und der letzte Takt im Stück. Ein Paar mit einer Null
/// als erstem Takt ist Stille, die zweite Zahl ihre Länge in Takten.
class _Fassung {
  _Fassung(this.aus, this.folge, {required double tempo, required int samen, double glanz = 1, double swing = 0.5, Raum Function()? raum})
      : p = Partitur(tempo: tempo, zaehler: aus.zaehler, takte: folge.fold(0, (n, a) => n + _laenge(a)), raum: raum ?? aus.raum, samen: samen, glanz: glanz, swing: swing);

  final Partitur aus, p;
  final List<(int, int)> folge;

  static int _laenge((int, int) a) => a.$1 == 0 ? a.$2 : a.$2 - a.$1 + 1;

  /// Gibt [ziel] die Töne der Stimme [name], in allen Abschnitten oder nur in
  /// denen mit den Nummern [teile] (ab 1). [nur] siebt nach Zählzeit im Takt.
  void nimm(Stimme ziel, String name, {List<int>? teile, int um = 0, double v = 1, double laenge = 1, bool Function(double zeit)? nur, double? dauer}) {
    final quelle = aus.stimmen.where((s) => s.name == name).expand((s) => s.noten);
    var takt = 0;
    for (final (i, a) in folge.indexed) {
      if (a.$1 > 0 && (teile == null || teile.contains(i + 1))) {
        final ab = (a.$1 - 1) * p.zaehler.toDouble(), bis = a.$2 * p.zaehler.toDouble();
        for (final n in quelle) {
          if (n.schlag < ab - 1e-6 || n.schlag > bis - 1e-6) continue;
          if (nur != null && !nur((n.schlag - ab) % p.zaehler)) continue;
          ziel.noten.add(Note(n.schlag - ab + takt * p.zaehler, dauer ?? n.dauer * laenge, n.midi + um, klemme(n.v * v, 0.05, 1)));
        }
      }
      takt += _laenge(a);
    }
  }
}

bool _eins(double z) => z < 1e-6;
bool _aufSchlag(double z) => (z - z.round()).abs() < 1e-6;
bool _halbe(double z) => _aufSchlag(z) && z.round().isEven;

/// Schlosskeller: Der Walzer aus einer alten Spieluhr, die jemand im Dunkeln
/// aufgezogen hat. Später singt ein Cello, was sonst das Theremin singt.
Partitur schlosskellerRuhig() {
  final f = _Fassung(schlosskeller(), const [(1, 16), (33, 48), (17, 32)], tempo: 84, samen: 121, glanz: 2), p = f.p;
  f.nimm(p.stimme('bass', klang: pizzicato, pegel: -27, hall: 0.25, locker: 0.012), 'bass', um: 12, v: 0.8, laenge: 1.5);
  f.nimm(p.stimme('uhr', klang: spieluhr, pegel: -25, hall: 0.4, lage: 0.2, locker: 0.014), 'celesta', teile: const [1], um: -12, v: 0.85);
  f.nimm(p.stimme('harfe', klang: harfe, pegel: -28, hall: 0.35, lage: -0.25, locker: 0.016), 'pizzicato', v: 0.75, laenge: 2);
  f.nimm(p.stimme('cello', linie: LinienArt.cello, pegel: -24.5, hall: 0.4, lage: 0.1, locker: 0.025), 'theremin', um: -12, v: 0.9);
  f.nimm(p.stimme('streicher', klang: gedaempfteStreicher, pegel: -29, hall: 0.4), 'orgel', v: 0.8);
  f.nimm(p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.2, locker: 0.02, nach: (b) => b.tremolo(4.2, 0.25)), 'klarinette', v: 0.8, laenge: 1.6);
  return p;
}

/// Gewölbe: Die Passacaglia am erloschenen Kamin. Harfe statt Cembalo, das
/// Cello übernimmt die Flöte und umgekehrt.
Partitur gewoelbeRuhig() {
  final f = _Fassung(gewoelbe(), const [(1, 8), (17, 24), (9, 16), (25, 32)], tempo: 58, samen: 131, glanz: 1.5), p = f.p;
  f.nimm(p.stimme('gambe', klang: bassStreicher, pegel: -26, hall: 0.3, lage: 0.1), 'gambe', v: 0.85);
  f.nimm(p.stimme('harfe', klang: harfe, pegel: -25.5, hall: 0.35, lage: -0.2, locker: 0.014), 'cembalo', v: 0.7, laenge: 1.8, nur: _aufSchlag);
  f.nimm(p.stimme('floete', linie: LinienArt.altflote, pegel: -25, hall: 0.5, lage: 0.25, locker: 0.025), 'cello', um: 12, v: 0.8);
  f.nimm(p.stimme('cello', linie: LinienArt.cello, pegel: -24.5, hall: 0.4, lage: 0.05, locker: 0.025), 'floete', um: -12, v: 0.8);
  f.nimm(p.stimme('streicher', klang: gedaempfteStreicher, pegel: -27, hall: 0.45), 'chor', v: 0.8);
  return p;
}

/// Ravensmoor: Das Haus nach Mitternacht. Die Uhr geht langsamer, die Melodie
/// liegt in der Celesta, nur jeder zweite Ton des Klaviers bleibt.
Partitur ravensmoorRuhig() {
  final f = _Fassung(ravensmoor(), const [(9, 16), (1, 8), (17, 24)], tempo: 48, samen: 141, glanz: 3), p = f.p;
  f.nimm(p.stimme('uhr', klang: uhrtick, pegel: -40, hall: 0.35, lage: 0.45, locker: 0, streuung: 0.03), 'uhr');
  f.nimm(p.stimme('klavier', klang: pedalklavier, pegel: -26, hall: 0.32, lage: -0.12, locker: 0.02), 'klavier', v: 0.8, laenge: 2, nur: _aufSchlag);
  f.nimm(p.stimme('celesta', klang: celesta, pegel: -25.5, hall: 0.45, lage: 0.2, locker: 0.025), 'melodie', v: 0.75);
  f.nimm(p.stimme('floete', linie: LinienArt.altflote, pegel: -25.5, hall: 0.5, lage: -0.2, locker: 0.03), 'cello', um: 12, v: 0.75);
  f.nimm(p.stimme('chor', klang: chorUh, pegel: -29, hall: 0.5), 'streicher', v: 0.7);
  return p;
}

/// Nachtexpress: Der Barwagen, wenn alle anderen schlafen. Der Swing wird zur
/// Ballade, E-Piano statt Gitarren, Vibraphon statt Klarinette.
Partitur nachtexpressRuhig() {
  final f = _Fassung(nachtexpress(), const [(1, 16), (25, 40)], tempo: 66, samen: 151, glanz: 1, swing: 0.62), p = f.p;
  f.nimm(p.stimme('bass', klang: kontrabass, pegel: -24.5, hall: 0.1, locker: 0.014), 'bass', v: 0.75, nur: _halbe, laenge: 1.1);
  f.nimm(p.stimme('epiano', klang: epiano, pegel: -27, hall: 0.25, lage: -0.25, locker: 0.02, nach: (b) => b.chor()), 'gitarre', v: 0.7, nur: _eins, dauer: 3.4);
  f.nimm(p.stimme('vibraphon', klang: vibraphon, pegel: -24.5, hall: 0.35, lage: 0.15, locker: 0.022, nach: (b) => b.tremolo(4.6, 0.3)), 'klarinette', v: 0.75, laenge: 1.5);
  f.nimm(p.stimme('trompete', linie: LinienArt.trompete, pegel: -27.5, hall: 0.4, lage: 0.3, locker: 0.02, kette: [() => Filter.tief(3400)]), 'akkordeon', teile: const [2], v: 0.55, nur: _eins, dauer: 2.6);
  p.stimme('besen', klang: besenKreis, pegel: -35, hall: 0.12, lage: 0.1).muster('5.4.', anzahl: p.takte, dauer: 1.9);
  p.stimme('gleis', klang: gleisstoss, pegel: -34, hall: 0.15, locker: 0.003).muster('5... ....', anzahl: p.takte, takteJeMuster: 2);
  return p;
}

/// Blue Palm: Der Strom schwankt, das Neon bleibt. Nur Flächen, E-Piano und
/// die Gitarre, die weit weg spielt.
Partitur bluePalmRuhig() {
  final f = _Fassung(bluePalm(), const [(17, 24), (1, 8), (9, 16), (25, 32)], tempo: 64, samen: 161), p = f.p;
  f.nimm(p.stimme('bass', klang: synthbass, pegel: -26, hall: 0.05, locker: 0.004), 'bass', v: 0.7, nur: _eins, dauer: 3.6);
  f.nimm(p.stimme('flaeche', klang: flaeche, pegel: -26, hall: 0.45, nach: (b) => b.chor()), 'flaeche', v: 0.8);
  f.nimm(p.stimme('epiano', klang: epiano, pegel: -26, hall: 0.35, lage: -0.25, locker: 0.02, nach: (b) => b.chor()), 'epiano', v: 0.7, laenge: 1.8, nur: _aufSchlag);
  f.nimm(p.stimme('gitarre', klang: twanggitarre, pegel: -26, hall: 0.6, lage: 0.25, locker: 0.02, nach: (b) => b.tremolo(5.2, 0.4)), 'gitarre', v: 0.7, laenge: 1.4);
  return p;
}

/// Sendeschluss: Das Orchester ist heimgegangen, der Pianist noch nicht. Aus
/// dem Krimi-Swing wird eine Nummer für ein leeres Studio.
Partitur sendeschlussRuhig() {
  final f = _Fassung(sendeschluss(), const [(5, 20), (21, 28), (29, 36)], tempo: 72, samen: 171, glanz: 1, swing: 0.62), p = f.p;
  f.nimm(p.stimme('bass', klang: kontrabass, pegel: -24.5, hall: 0.1, locker: 0.014), 'bass', v: 0.75, nur: _halbe, laenge: 1.6);
  f.nimm(p.stimme('klavier', klang: barklavier, pegel: -24, hall: 0.25, lage: 0.1, locker: 0.02), 'trompete', v: 0.7, laenge: 1.2);
  f.nimm(p.stimme('vibraphon', klang: vibraphon, pegel: -28.5, hall: 0.4, lage: -0.3, locker: 0.02, nach: (b) => b.tremolo(5.4, 0.3)), 'vibraphon', v: 0.7, laenge: 2);
  f.nimm(p.stimme('orgel', klang: orgel, pegel: -31, hall: 0.3, lage: -0.1, kette: [() => Filter.tief(1800)]), 'orgel', v: 0.7);
  f.nimm(p.stimme('celesta', klang: celesta, pegel: -27, hall: 0.45, lage: 0.2, locker: 0.01), 'celesta', v: 0.7);
  p.stimme('besen', klang: besenKreis, pegel: -36, hall: 0.12, lage: -0.05).muster('5.4.', anzahl: p.takte, dauer: 1.9);
  return p;
}

/// Abendfrieden: Der Walzer, wenn die Lampions ausgehen. Zupfgitarre wird zur
/// Harfe, die Klarinette singt eine Oktave tiefer, die Stricknadeln bleiben.
Partitur abendfriedenRuhig() {
  final f = _Fassung(abendfrieden(), const [(17, 32), (1, 16), (33, 48)], tempo: 100, samen: 181, glanz: 1), p = f.p;
  f.nimm(p.stimme('bass', klang: pizzicato, pegel: -26, hall: 0.2, locker: 0.01), 'bass', um: 12, v: 0.7, laenge: 1.3);
  f.nimm(p.stimme('harfe', klang: harfe, pegel: -28, hall: 0.3, lage: -0.3, locker: 0.014), 'gitarre', v: 0.65, laenge: 2);
  f.nimm(p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -25, hall: 0.35, lage: 0.12, locker: 0.018, kette: [() => Filter.tief(3800)]), 'geige', um: -12, v: 0.75);
  f.nimm(p.stimme('vibraphon', klang: vibraphon, pegel: -25.5, hall: 0.4, lage: 0.2, locker: 0.018), 'klarinette', teile: const [2], v: 0.7, laenge: 1.5);
  f.nimm(p.stimme('akkordeon', klang: akkordeon, pegel: -31, hall: 0.3, lage: 0.35, locker: 0.02), 'akkordeon', v: 0.6, nur: _eins, dauer: 2.7);
  f.nimm(p.stimme('nadeln', klang: randschlag, pegel: -39, hall: 0.12, lage: 0.5, locker: 0.01, kette: [() => Filter.hoch(1400)]), 'nadeln', v: 0.7);
  f.nimm(p.stimme('glocke', klang: spieluhr, pegel: -29, hall: 0.5, lage: 0.1), 'glocke', v: 0.7);
  return p;
}

/// Das rote Siegel: Die Glut am Lagerfeuer. Die Oud spielt für sich, das Cello
/// nimmt den Hörnern das Thema ab.
Partitur siegelRuhig() {
  final f = _Fassung(siegel(), const [(1, 16), (17, 24), (25, 32)], tempo: 70, samen: 191, glanz: 1), p = f.p;
  f.nimm(p.stimme('oud', klang: oud, pegel: -22.5, hall: 0.3, lage: -0.2, locker: 0.02), 'oud', v: 0.75, laenge: 1.3, nur: _aufSchlag);
  f.nimm(p.stimme('bordun', klang: bassStreicher, pegel: -29, hall: 0.3), 'bordun', v: 0.6);
  f.nimm(p.stimme('floete', linie: LinienArt.altflote, pegel: -24.5, hall: 0.5, lage: 0.22, locker: 0.025), 'floete', v: 0.75);
  f.nimm(p.stimme('cello', linie: LinienArt.cello, pegel: -25, hall: 0.4, lage: 0.05, locker: 0.025), 'geige', um: -24, v: 0.8);
  f.nimm(p.stimme('streicher', klang: gedaempfteStreicher, pegel: -28, hall: 0.4), 'streicher', v: 0.7);
  f.nimm(p.stimme('nacht', klang: gedaempfteStreicher, pegel: -31, hall: 0.45), 'nacht', v: 0.8);
  f.nimm(p.stimme('dum', klang: trommelDum, pegel: -31, hall: 0.25, lage: 0.05, locker: 0.008), 'dum', v: 0.6, nur: _eins);
  return p;
}

/// Zartbitter: Der Walzer im Kühlraum. Die Spieluhr dreht sich langsamer, das
/// Cello summt, was sonst der Meister summt, und niemand schabt.
Partitur zartbitterRuhig() {
  final f = _Fassung(zartbitter(), const [(1, 16), (33, 48), (17, 32)], tempo: 96, samen: 201, glanz: 1.5), p = f.p;
  f.nimm(p.stimme('bass', klang: pizzicato, pegel: -26, hall: 0.22, locker: 0.012), 'bass', um: 12, v: 0.75, laenge: 1.4);
  f.nimm(p.stimme('harfe', klang: harfe, pegel: -27.5, hall: 0.32, lage: -0.3, locker: 0.014), 'harfe', v: 0.75, laenge: 1.6);
  f.nimm(p.stimme('cello', linie: LinienArt.cello, pegel: -24.5, hall: 0.36, lage: 0.05, locker: 0.025), 'summen', v: 0.85);
  f.nimm(p.stimme('uhr', klang: spieluhr, pegel: -28.5, hall: 0.45, lage: 0.3, locker: 0.014), 'spieluhr', v: 0.8);
  f.nimm(p.stimme('floete', linie: LinienArt.altflote, pegel: -25, hall: 0.42, lage: 0.18, locker: 0.02), 'klarinette', teile: const [2], v: 0.75);
  f.nimm(p.stimme('vibraphon', klang: vibraphon, pegel: -25.5, hall: 0.4, lage: 0.2, locker: 0.018), 'geige', teile: const [3], v: 0.75, laenge: 1.4);
  f.nimm(p.stimme('streicher', klang: gedaempfteStreicher, pegel: -29.5, hall: 0.4), 'streicher', v: 0.8);
  return p;
}

/// Letzter Tanz 1764 „Wer tanzt da?“: Dieselbe Spieluhr, aber jetzt hört man sie durch drei Türen. Das Trio singt ein Cello,
/// als hätte es die Sonne nur vom Hörensagen.
Partitur maskenballRuhig() {
  final f = _Fassung(maskenball(), const [(1, 16), (33, 48), (17, 32)], tempo: 84, samen: 1766, glanz: 1.4), p = f.p;
  f.nimm(p.stimme('bass', klang: pizzicato, pegel: -26.5, hall: 0.24, locker: 0.012), 'kiel', teile: const [1], um: 12, v: 0.8, laenge: 1.4);
  f.nimm(p.stimme('bass2', klang: pizzicato, pegel: -27, hall: 0.24, locker: 0.012), 'bass', teile: const [3], um: 12, v: 0.7, laenge: 1.4);
  f.nimm(p.stimme('fagott', klang: pizzicato, pegel: -28, hall: 0.24, locker: 0.012), 'fagott', teile: const [2], v: 0.7, laenge: 1.3);
  f.nimm(p.stimme('uhr', klang: spieluhr, pegel: -26.5, hall: 0.48, lage: 0.3, locker: 0.016), 'spieluhr', teile: const [1], um: -12, v: 0.75);
  f.nimm(p.stimme('uhr2', klang: spieluhr, pegel: -30, hall: 0.5, lage: 0.3, locker: 0.016), 'spieluhr', teile: const [3], v: 0.7);
  f.nimm(p.stimme('cello', linie: LinienArt.cello, pegel: -24.5, hall: 0.36, lage: -0.05, locker: 0.026), 'mandoline', teile: const [2], um: -12, v: 0.75);
  f.nimm(p.stimme('floete', linie: LinienArt.altflote, pegel: -25.5, hall: 0.42, lage: 0.2, locker: 0.02), 'floete', teile: const [3], v: 0.75);
  f.nimm(p.stimme('zweite', linie: LinienArt.klarinette, pegel: -28, hall: 0.4, lage: -0.25, locker: 0.02), 'geige', teile: const [3], v: 0.7);
  f.nimm(p.stimme('harfe', klang: harfe, pegel: -27.5, hall: 0.34, lage: -0.35, locker: 0.016), 'harfe', v: 0.85);
  f.nimm(p.stimme('cembalo', klang: cembalo, pegel: -33, hall: 0.4, lage: -0.4, locker: 0.014), 'cembalo', teile: const [3], v: 0.6, nur: _eins);
  f.nimm(p.stimme('streicher', klang: gedaempfteStreicher, pegel: -30, hall: 0.4, locker: 0.02), 'streicher', teile: const [2, 3], v: 0.75);
  return p;
}
