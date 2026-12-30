import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';
import 'atmosphaeren.dart' show RingKurve, quelleAquarium, quelleBach, quelleBarkasse, quelleBleche, quelleBratpfanne, quelleBrummer, quelleDachrinne, quelleDruckmesser, quelleEierkocher, quelleEisketten, quelleFahrstuhl, quelleFegen, quelleFoyer, quelleFrachter, quelleFritteuse, quelleFuellfeder, quelleGeige, quelleGondel, quelleGulasch, quelleHaartrockner, quelleHaltestelle, quelleHoererpendelt, quelleHuestuhr, quelleKanal, quelleKasper, quelleKessel, quelleKinder, quelleKlapptafel, quelleKopierer, quelleKugelstoss, quelleLahmuhr, quelleLaufband, quelleLichtpult, quelleLoeffel, quelleMarktbrunnen, quelleMarktstand, quelleMueller, quelleNaehmaschine, quelleNeuneimer, quelleNotstrom, quellePfau, quellePumpen, quelleRadiokind, quelleRohratem, quelleRohrklopfen, quelleRositippt, quelleSchlaflager, quelleSchlafradio, quelleSchluesselbein, quelleSchokobrunnen, quelleSchokokessel, quelleSchwan, quelleTeich, quelleTischtennis, quelleTorwerk, quelleTrueffel, quelleVermittlung, quelleWalze, quelleWalzerschritte, quelleWalzwerk, quelleWasserpilz, quelleWassertor, quelleWerkstatt, quelleZimmerneun;
import 'grund.dart';
import 'instrumente.dart';
import 'pult.dart';
import 'rubylied.dart';
import 'stuecke/freibad.dart' show kioskband;
import 'szenen.dart' show bahnhofsuhr, einzeltoene, gansImKasten, grammophonSeite, hauskonzert, herrenSummen, marcysZimmer, marliesSummt, rohrwand, seilradSummt, viertakt;

part 'tischquellen.dart';

/// Klänge mit einem Ort auf der Karte: Kamin, Standuhr, Fernseher … Nahtlose
/// Schleifen in Mono, ohne Raum und ohne Hintergrund, denn Nähe und Richtung
/// gibt die App dazu (Dateiname ohne Endung → Erzeuger).
final Map<String, Bus Function()> klangQuellen = {
  'quelle_kamin': quelleKamin,
  'quelle_standuhr': quelleStanduhr,
  'quelle_uhren': quelleUhren,
  'quelle_nachtradio': quelleNachtradio,
  'quelle_klavier': () => _rubysKlavier(tempo: 132, hell: true, hart: 0.62, pegel: -24),
  'quelle_klaviertief': () => _rubysKlavier(tempo: 60, hell: false, hart: 0.46, pegel: -27),
  'quelle_klavierdunkel': () => _rubysKlavier(tempo: 60, hell: false, hart: 0.8, pegel: -21),
  'quelle_taschenuhren': quelleTaschenuhren,
  'quelle_tippen': quelleTippen,
  'quelle_fernseher': quelleFernseher,
  'quelle_neon': quelleNeon,
  'quelle_kuehlung': quelleKuehlung,
  'quelle_herd': quelleHerd,
  'quelle_hahn': quelleHahn,
  'quelle_brunnen': quelleBrunnen,
  'quelle_band': quelleBand,
  'quelle_brummen': quelleBrummen,
  'quelle_umspulen': quelleUmspulen,
  'quelle_generator': quelleGenerator,
  'quelle_funk': quelleFunk,
  'quelle_rauschen': quelleRauschen,
  'quelle_pfeifton': quellePfeifton,
  'quelle_glas': quelleGlas,
  'quelle_grammophon': quelleGrammophon,
  'quelle_jukebox': quelleJukebox,
  'quelle_waschmaschine': quelleWaschmaschine,
  'quelle_trockner': quelleTrockner,
  'quelle_bienen': quelleBienen,
  'quelle_regentonne': quelleRegentonne,
  'quelle_kurbel': quelleKurbel,
  'quelle_projektor': quelleProjektor,
  'quelle_puls': quellePuls,
  'quelle_faden': quelleFaden,
  'quelle_seilrad': seilradSummt,
  'quelle_gans': gansImKasten,
  'quelle_bahnhofsuhr': bahnhofsuhr,
  // Die freie Altstadt: Orte, und Leute, die man hört, bevor man sie sieht.
  'quelle_marktbrunnen': quelleMarktbrunnen,
  'quelle_marktstand': quelleMarktstand,
  'quelle_teich': quelleTeich,
  'quelle_kanal': quelleKanal,
  'quelle_haltestelle': quelleHaltestelle,
  'quelle_geige': quelleGeige,
  'quelle_fegen': quelleFegen,
  'quelle_walzerschritte': quelleWalzerschritte,
  'quelle_kasper': quelleKasper,
  'quelle_kinder': quelleKinder,
  // Das Haus an Heiligabend: fünf Wohnungen und ein Fahrstuhl, dann eine Tafel
  'quelle_bleche': quelleBleche,
  'quelle_viertakt': viertakt,
  'quelle_schluesselbein': quelleSchluesselbein,
  'quelle_radiokind': quelleRadiokind,
  'quelle_brummer': quelleBrummer,
  'quelle_summen': marliesSummt,
  'quelle_kessel': quelleKessel,
  'quelle_loeffel': quelleLoeffel,
  'quelle_hauskonzert': hauskonzert,
  'quelle_fahrstuhl': quelleFahrstuhl,
  // Das Haus am Hang
  'quelle_aquarium': quelleAquarium,
  'quelle_einzeltoene': einzeltoene,
  'quelle_marcyszimmer': marcysZimmer,
  'quelle_rohrwand': rohrwand,
  // Die Kammerspiele am Markt
  'quelle_foyer': quelleFoyer,
  'quelle_huestuhr': quelleHuestuhr,
  'quelle_naehmaschine': quelleNaehmaschine,
  'quelle_rohrklopfen': quelleRohrklopfen,
  'quelle_lichtpult': quelleLichtpult,
  'quelle_hoererpendelt': quelleHoererpendelt,
  // Die Tannenhöhe
  'quelle_vermittlung': quelleVermittlung,
  'quelle_notstrom': quelleNotstrom,
  'quelle_schlafradio': quelleSchlafradio,
  'quelle_rositippt': quelleRositippt,
  'quelle_dachrinne': quelleDachrinne,
  'quelle_klapptafel': quelleKlapptafel,
  'quelle_bratpfanne': quelleBratpfanne,
  'quelle_barkasse': quelleBarkasse,
  'quelle_bach': quelleBach,
  'quelle_pumpen': quellePumpen,
  'quelle_fritteuse': quelleFritteuse,
  'quelle_haartrockner': quelleHaartrockner,
  'quelle_wasserpilz': quelleWasserpilz,
  'quelle_verstaerker': quelleVerstaerker,
  'quelle_mueller': quelleMueller,
  'quelle_eierkocher': quelleEierkocher,
  'quelle_schwan': quelleSchwan,
  'quelle_herren': herrenSummen,
  'quelle_tischtennis': quelleTischtennis,
  'quelle_kugelstoss': quelleKugelstoss,
  'quelle_kopierer': quelleKopierer,
  'quelle_gulasch': quelleGulasch,
  // Zartbitter 1908
  'quelle_schokokessel': quelleSchokokessel,
  'quelle_laufband': quelleLaufband,
  'quelle_schokobrunnen': quelleSchokobrunnen,
  'quelle_walzwerk': quelleWalzwerk,
  'quelle_trueffel': quelleTrueffel,
  'quelle_torwerk': quelleTorwerk,
  'quelle_druckmesser': quelleDruckmesser,
  'quelle_walze': quelleWalze,
  'quelle_pfau': quellePfau,
  'quelle_gondel': quelleGondel,
  'quelle_wassertor': quelleWassertor,
  'quelle_werkstatt': quelleWerkstatt,
  'quelle_neuneimer': quelleNeuneimer,
  'quelle_fuellfeder': quelleFuellfeder,
  'quelle_rohratem': quelleRohratem,
  'quelle_lahmuhr': quelleLahmuhr,
  'quelle_eisketten': quelleEisketten,
  'quelle_schlaflager': quelleSchlaflager,
  'quelle_frachter': quelleFrachter,
  'quelle_zimmerneun': quelleZimmerneun,
  'quelle_neununddreissig': () => quelleUhren(eineSteht: true),
  'quelle_schnarchen': () => quelleSchnarchen(58, 1),
  'quelle_schlafatem': () => quelleSchnarchen(142, 0.25),
  // Der Tisch des Geräuschemachers
  'quelle_tisch_erbsen': tischErbsen,
  'quelle_tisch_kurbel': tischWind,
  'quelle_tisch_zello': tischFeuer,
  'quelle_tisch_bretter': tischZug,
  'quelle_tisch_muehle': tischMotor,
  'quelle_tisch_wecker': tischWecker,
  'quelle_tisch_telefon': tischTelefon,
  'quelle_tisch_saege': tischSaege,
  // Das Haus Unruh
  'quelle_unruh_werk': unruhWerk,
  'quelle_unruh_eile': unruhEile,
};

int _n(double s) => (s * musikRate).round();

/// Rauschen in Mono durch [kette], mit der Lautstärke [huelle].
void _bett(Bus b, KlangZufall z, List<Filter Function()> kette, double Function(int i) huelle) {
  final r = RosaRauschen(z);
  final teil = Bus(b.n);
  for (var i = 0; i < b.n; i++) {
    teil.l[i] = r.schritt();
  }
  teil.filtere(kette);
  for (var i = 0; i < b.n; i++) {
    final x = teil.l[i] * huelle(i);
    b.l[i] += x;
    b.r[i] += x;
  }
}

/// Ein Knacken im Holz: kurzer Rauschstoß mit etwas Körper.
Probe _knack(KlangZufall z, double a, {double f = 2600, double t60 = 0.012, double stoss = 16}) {
  final p = Float64List(_n(math.max(0.04, t60 * 2)));
  mode(p, f, 0.4 * a, t60);
  for (var i = 0; i < stoss * 6 && i < p.length; i++) {
    p[i] += z.rauschen() * a * 0.7 * math.exp(-i / stoss);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0002, aus: 0.01);
  return q;
}

/// Blase im Wasser: Der Ton steigt, während sie platzt.
Probe _blase(KlangZufall z, num f0, num a, double tau) {
  final p = Float64List(_n(tau * 6));
  final steig = 0.6 + 1.6 * z.naechste();
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    ph += zweiPi * f0 * (1 + steig * t / (tau * 6)) / musikRate;
    p[i] = math.sin(ph) * a * weich(t / 0.002) * math.exp(-t / tau);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0005, aus: 0.004);
  return q;
}

/// Kaminfeuer aus der Nähe: dumpfes Lodern, Knistern in Schüben, dann und
/// wann bricht ein Scheit.
Bus quelleKamin() {
  const dauer = 19.0;
  final n = _n(dauer), z = KlangZufall(5101), b = Bus(n);
  final flamme = RingKurve(z, n, 60);
  _bett(b, z, [() => Filter.tief(300), () => Filter.hoch(95)], (i) => 0.3 * (0.3 + 0.7 * flamme.bei(i)));
  _bett(b, z, [() => Filter.band(900, q: 0.6)], (i) => 0.07 * flamme.bei(i));
  var t = 0.0;
  while (t < dauer) {
    final a = math.pow(z.naechste(), 3.0) * 0.9;
    b.mische(_knack(z, a.toDouble(), f: 900 + 3800 * z.naechste(), t60: 0.006 + 0.012 * z.naechste()), _n(t), g: 0.55);
    t += 0.006 + math.pow(z.naechste(), 2.1) * 0.26 * (1.7 - flamme.bei(_n(t)));
  }
  for (final x in [5.3, 13.8]) {
    for (var k = 0; k < 10; k++) {
      b.mische(_knack(z, 0.5, f: 420 + 700 * z.naechste(), t60: 0.03, stoss: 40), _n(x + 0.24 * z.naechste()), g: 0.4 * z.naechste());
    }
  }
  return b..pegele(-24, decke: 0.8);
}

/// Standuhr: Tick und Tack im Sekundentakt, im Kasten schwingt es leise nach.
Bus quelleStanduhr() {
  const dauer = 12.0;
  final n = _n(dauer), z = KlangZufall(5111), b = Bus(n);
  for (var s = 0; s < dauer; s++) {
    // Jede Uhr hinkt ein wenig, nur im ganzen Takt geht sie genau.
    final um = s.isOdd ? 0.018 : 0.0;
    b.mische(uhrtick(s.isEven ? 440 : 352, 0.3, 0.8, z), _n(s + um), g: s.isEven ? 0.8 : 0.72);
    final kasten = Float64List(_n(0.5));
    mode(kasten, s.isEven ? 196 : 174, 0.10, 0.35);
    mode(kasten, s.isEven ? 311 : 287, 0.05, 0.22);
    final q = Probe.mono(kasten);
    kanten(q, ein: 0.004, aus: 0.05);
    b.mische(q, _n(s + um));
  }
  return b..pegele(-29, decke: 0.8);
}

/// Das Klavier im Salonwagen. Es spielt immer dasselbe Lied, siehe
/// [rubyspiel]: am ersten Abend wild und hell, nach der Tat tief und langsam,
/// und als sie die Nacht noch einmal spielen, so laut, dass es keiner überhört.
Bus _rubysKlavier({required double tempo, required bool hell, required double hart, required double pegel}) {
  final b = Bus(_n(rubyTakte * 4 * 60 / tempo));
  rubyspiel(b, KlangZufall(5181), hell: hell, tempo: tempo, hart: hart);
  for (var i = 0; i < b.n; i++) {
    b.l[i] = b.r[i] = 0.5 * (b.l[i] + b.r[i]);
  }
  return b..pegele(pegel, decke: 0.8);
}

/// Achtundvierzig Taschenuhren in einem Postsack. Jede tickt fünfmal in der
/// Sekunde, keine wie die andere. Von weitem klingt es wie Regen, von nahem
/// wie ein Uhrmacher, der etwas verschweigt.
Bus quelleTaschenuhren() {
  const dauer = 8.0;
  final n = _n(dauer), z = KlangZufall(5183), b = Bus(n);
  for (var u = 0; u < 48; u++) {
    final f = 1500 * math.pow(2.3, z.naechste()).toDouble(), ab = z.naechste() / 2.5, g = 0.5 * (0.35 + 0.65 * z.naechste()), hinkt = 0.012 * z.naechste();
    final tick = uhrtick(f, 0.08, 0.7, z), tack = uhrtick(f * 0.88, 0.08, 0.6, z);
    for (var i = 0; i < 40; i++) {
      b.mische(i.isEven ? tick : tack, _n(ab + i / 5 + (i.isOdd ? hinkt : 0)), g: g);
    }
  }
  // Der Sack und der schwarze Kasten schlucken den Glanz.
  b.filtere([() => Filter.tief(4200), () => Filter.glocke(620, 5, q: 1.1)]);
  return b..pegele(-27, decke: 0.8);
}

/// Ein Faden, an dem jemand zieht: Er summt auf d, ganz leise, und die Wolle
/// schabt. Die App stimmt ihn höher, je weiter man zieht.
Bus quelleFaden() {
  final z = KlangZufall(5231), b = Bus(_n(6));
  // Ganze Schwingungen je Schleife, damit sie nahtlos bleibt.
  final f0 = (146.83 * 6).round() / 6;
  for (final (k, a) in const [(1, 1.0), (2, 0.55), (3, 0.42), (4, 0.2), (5, 0.16), (7, 0.07)]) {
    final ph = zweiPi * z.naechste(), schweb = 1 + k % 3, dreh = zweiPi * z.naechste();
    for (var i = 0; i < b.n; i++) {
      final t = i / b.n;
      final x = a * math.sin(zweiPi * f0 * k * i / musikRate + ph) * (0.72 + 0.28 * math.sin(zweiPi * schweb * t + dreh));
      b.l[i] += x;
      b.r[i] += x;
    }
  }
  final wolle = Bus(b.n);
  _bett(wolle, z, [() => Filter.band(1500, q: 0.8), () => Filter.tief(3800)], (i) => 0.5 + 0.5 * math.sin(zweiPi * 11 * i / b.n) * math.sin(zweiPi * 3 * i / b.n));
  b.addiere(wolle, 1.1);
  return b..pegele(-31, decke: 0.6);
}

/// Jemand tippt ab, mit zehn Fingern, sehr gleichmäßig, Zeile für Zeile. Nur
/// einmal hört die Maschine mitten in der Zeile auf und überlegt.
Bus quelleTippen() {
  final z = KlangZufall(5197), b = Bus(_n(24));
  var t = 0.2;
  for (final (zeile, anschlaege) in const [38, 41, 17, 39, 36].indexed) {
    for (var k = 0; k < anschlaege; k++) {
      // Die Leertaste klingt hohler als die anderen.
      final leer = k % 6 == 5;
      b.mische(schreibtaste(0, 0.1, leer ? 0.5 : 0.62 + 0.1 * z.naechste(), z), _n(t + 0.004 * z.rauschen()), g: 0.8);
      t += 0.105;
    }
    if (zeile == 2) {
      t += 1.5;
      continue;
    }
    b.mische(zeilenende(0, 1, 0.5, z), _n(t + 0.02), g: 0.8);
    t += 0.86;
  }
  return b..pegele(-26, decke: 0.8);
}

/// Der Saal der vierzig Uhren: erst hört man eine, dann alle und nach einer
/// Weile keine mehr. Standuhren gehen im Sekundentakt, Wanduhren doppelt so
/// schnell, Taschenuhren fünfmal, und jede sitzt ein wenig anders im Takt.
Bus quelleUhren({bool eineSteht = false}) {
  const dauer = 20.0;
  final n = _n(dauer), z = KlangZufall(5115), b = Bus(n);
  // (wie viele, Schläge je Sekunde, tiefste und höchste Stimme, Lautstärke)
  for (final (zahl, takt, tief, hoch, laut) in const [(7, 1.0, 250.0, 420.0, 0.8), (5, 0.8, 200.0, 300.0, 0.7), (12, 2.0, 480.0, 900.0, 0.24), (8, 2.5, 700.0, 1200.0, 0.14), (8, 5.0, 1300.0, 2100.0, 0.05)]) {
    for (var u = 0; u < zahl; u++) {
      final f = tief * math.pow(hoch / tief, z.naechste()).toDouble(), ab = z.naechste(), hinkt = 0.05 * z.naechste() / takt, g = laut * (0.45 + 0.55 * z.naechste());
      final schlaege = (dauer * takt).round();
      final tick = uhrtick(f, 0.3, 0.7, z), tack = uhrtick(f * 0.84, 0.3, 0.6, z);
      // Die Rathausuhr hat die tiefste Stimme im Saal. Man hört erst, dass sie fehlt, wenn sie fehlt.
      if (eineSteht && takt == 0.8 && u == 0) continue;
      for (var i = 0; i < schlaege; i++) {
        b.mische(i.isEven ? tick : tack, _n((ab + i) / takt + (i.isOdd ? hinkt : 0)), g: g);
      }
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Das Radio in der Wächterstube, sehr leise gestellt: Marcys Walzer aus einem
/// kleinen Lautsprecher, dazwischen das Rauschen der Nacht.
Bus quelleNachtradio() {
  const dauer = 24.0;
  final n = _n(dauer), z = KlangZufall(5117), b = Bus(n);
  // Sechzehn Takte zu anderthalb Sekunden, d-Moll.
  const bass = [146.8, 116.5, 98.0, 110.0], akkord = [(220.0, 293.7, 349.2), (233.1, 293.7, 349.2), (233.1, 293.7, 392.0), (220.0, 277.2, 392.0)];
  const lied = [
    (0, 587.3, 1.0), (1, 698.5, 0.5), (2, 880.0, 1.2), (4, 932.3, 0.5), (5, 784.0, 0.6), (6, 659.3, 1.4), (9, 587.3, 1.4),
    (12, 587.3, 0.5), (13, 698.5, 0.5), (14, 1108.7, 1.0), (16, 880.0, 0.9), (18, 784.0, 0.5), (19, 659.3, 0.5), (21, 587.3, 1.6),
    (24, 880.0, 0.9), (26, 784.0, 0.5), (27, 698.5, 0.9), (29, 587.3, 0.5), (30, 932.3, 0.9), (32, 880.0, 0.5), (33, 784.0, 0.9), (35, 587.3, 0.5),
    (36, 1108.7, 0.9), (38, 932.3, 0.5), (39, 784.0, 0.5), (40, 659.3, 0.5), (42, 587.3, 2.2),
  ];
  for (var t = 0; t < 16; t++) {
    final a = t % 4, um = t * 1.5;
    b.mische(kontrabass(bass[a], 0.5, 0.5, z), _n(um), g: 0.5);
    for (final s in const [0.5, 1.0]) {
      final (x, y, w) = akkord[a];
      for (final f in [x, y, w]) {
        b.mische(epiano(f, 0.3, 0.34, z), _n(um + s), g: 0.2);
      }
    }
  }
  for (final (s, f, d) in lied) {
    b.mische(vibraphon(f, d, 0.5, z), _n(s * 0.5), g: 0.42);
  }
  // Durch zehn Zentimeter Pappe.
  b.filtere([() => Filter.hoch(330), () => Filter.hoch(260), () => Filter.tief(3100), () => Filter.glocke(1250, 5, q: 1.1)]);
  _bett(b, z, [() => Filter.hoch(900), () => Filter.tief(3600)], (i) => 0.035 + 0.02 * math.sin(zweiPi * 3 * i / n));
  return b..pegele(-30, decke: 0.8);
}

/// Der Fernseher läuft für sich: Eine Stimme erzählt, was niemand versteht,
/// eine zweite fällt ihr ins Wort, dahinter das Orchester vom Band.
Bus quelleFernseher() {
  const dauer = 21.0;
  final n = _n(dauer), z = KlangZufall(5121), b = Bus(n);
  // Vokale (F1, F2) der gemurmelten Silben.
  const vokale = [(680.0, 1150.0), (420.0, 1950.0), (330.0, 2150.0), (460.0, 880.0), (350.0, 760.0), (560.0, 1500.0)];
  for (final (grund, ab, bis, laut) in [(112.0, 0.4, 7.6, 1.0), (178.0, 8.1, 11.9, 0.8), (112.0, 12.3, 19.6, 1.0)]) {
    var t = ab;
    var melodie = 1.12;
    final f1 = Filter.band(500, q: 6), f2 = Filter.band(1500, q: 9), f3 = Filter.band(2600, q: 9);
    final o = Schwinger(z.naechste());
    while (t < bis) {
      // Ein Satz: vier bis elf Silben, die Stimme sinkt zum Ende.
      final silben = 4 + (z.naechste() * 8).floor();
      melodie = 1.16;
      for (var s = 0; s < silben && t < bis; s++) {
        final (a, c) = vokale[(z.naechste() * vokale.length).floor() % vokale.length];
        f1.stimme(Filter.band(a, q: 6));
        f2.stimme(Filter.band(c, q: 9));
        final lang = 0.11 + 0.12 * z.naechste() + (s == silben - 1 ? 0.09 : 0);
        final p = Float64List(_n(lang));
        final hoehe = grund * melodie * (1 + 0.09 * z.rauschen()), betont = 0.55 + 0.45 * z.naechste();
        for (var i = 0; i < p.length; i++) {
          final x = i / p.length;
          final q = o.saege(hoehe * (1 - 0.05 * x));
          p[i] = (f1.schritt(q) + 0.45 * f2.schritt(q) + 0.12 * f3.schritt(q)) * math.pow(math.sin(math.pi * x), 0.6) * betont;
        }
        final y = Probe.mono(p);
        kanten(y, ein: 0.008, aus: 0.012);
        b.mische(y, _n(t), g: 0.5 * laut);
        // Zischlaut zwischen manchen Silben.
        if (z.naechste() < 0.3) {
          final zisch = Float64List(_n(0.05));
          final h = Filter.band(4200, q: 1.2);
          for (var i = 0; i < zisch.length; i++) {
            zisch[i] = h.schritt(z.rauschen()) * math.sin(math.pi * i / zisch.length) * 0.16;
          }
          b.mische(Probe.mono(zisch), _n(t + lang - 0.02), g: laut);
        }
        melodie *= 0.975;
        t += lang + 0.012 + 0.03 * z.naechste();
      }
      t += 0.28 + 0.6 * z.naechste();
    }
  }
  // Orchester vom Band, weit hinten: vier lange Akkorde.
  const akkorde = [(146.83, 174.61, 220.0), (138.59, 174.61, 220.0), (130.81, 174.61, 220.0), (146.83, 185.0, 233.08)];
  for (var k = 0; k < 4; k++) {
    final (x, y, w) = akkorde[k];
    for (final f in [x * 2, y * 2, w * 2]) {
      b.mische(chorAh(f, 4.4, 0.4, z), _n(k * dauer / 4), g: 0.028);
    }
  }
  // Der kleine Lautsprecher: keine Tiefen, keine Höhen, etwas Blech. Dazu das
  // Brummen der Röhre (ganze Schwingungen je Schleife).
  b.filtere([() => Filter.hoch(280), () => Filter.hoch(280), () => Filter.tief(3300), () => Filter.glocke(1250, 5, q: 1.2)]);
  _bett(b, z, [() => Filter.hoch(2000), () => Filter.tief(5200)], (i) => 0.012);
  for (var i = 0; i < n; i++) {
    final s = math.sin(zweiPi * 100 * i / musikRate) * 0.012 + math.sin(zweiPi * 300 * i / musikRate) * 0.006;
    b.l[i] += s;
    b.r[i] = b.l[i];
  }
  return b..pegele(-27, decke: 0.8);
}

/// Neonschild: Summen der Röhre mit zitternden Obertönen, manchmal zündet
/// sie neu und knistert.
Bus quelleNeon() {
  const dauer = 16.0;
  final n = _n(dauer), z = KlangZufall(5131), b = Bus(n);
  final zittern = RingKurve(z, n, 90);
  const aus = [(4.2, 0.06), (4.34, 0.10), (4.52, 0.05), (11.7, 0.08), (11.86, 0.16)];
  var g = 1.0;
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    g += ((aus.any((f) => t >= f.$1 && t < f.$1 + f.$2) ? 0.05 : 1) - g) * 0.02;
    var x = 0.0;
    for (var k = 1; k <= 14; k++) {
      final a = (k.isOdd ? 1.0 : 0.65) / math.pow(k, 0.6) * (k > 5 ? 0.5 + 0.9 * zittern.bei(i + k * 9001) : 1);
      x += math.sin(zweiPi * 100 * k * t + k * 0.7) * a;
    }
    b.l[i] += x * g * 0.05;
    b.r[i] = b.l[i];
  }
  for (final (ab, lang) in aus) {
    for (var k = 0; k < 7; k++) {
      b.mische(_knack(z, 0.5 * z.naechste(), f: 3200 + 3000 * z.naechste(), t60: 0.004, stoss: 8), _n(ab + lang * z.naechste()), g: 0.5);
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Kühlschrank oder Getränkeautomat: Der Kompressor brummt, das Blech
/// schwingt mit, in den Rohren gluckst es.
Bus quelleKuehlung() {
  const dauer = 17.0;
  final n = _n(dauer), z = KlangZufall(5141), b = Bus(n);
  final last = RingKurve(z, n, 6);
  // Leicht gegeneinander schwebende Töne, je Schleife ganze Schwingungen.
  final toene = [for (final (f, a) in [(49.0, 0.16), (98.0, 0.30), (98.35, 0.18), (147.0, 0.16), (196.0, 0.15), (294.1, 0.12), (392.3, 0.09), (588.0, 0.06), (735.2, 0.04)]) ((f * dauer).round() / dauer, a)];
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    var x = 0.0;
    for (final (f, a) in toene) {
      x += math.sin(zweiPi * f * t + f) * a;
    }
    b.l[i] += x * 0.3 * (0.8 + 0.25 * last.bei(i));
    b.r[i] = b.l[i];
  }
  _bett(b, z, [() => Filter.band(420, q: 0.7)], (i) => 0.16 * (0.7 + 0.4 * last.bei(i)));
  for (final x in [3.1, 9.6, 14.2]) {
    var t = x;
    for (var k = 0; k < 7; k++) {
      b.mische(_blase(z, 260 + 260 * z.naechste(), 0.12 * (0.4 + 0.6 * z.naechste()), 0.018), _n(t));
      t += 0.05 + 0.11 * z.naechste();
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Herd: Im Topf blubbert es, der Deckel klappert, Dampf zieht ab.
Bus quelleHerd() {
  const dauer = 18.0;
  final n = _n(dauer), z = KlangZufall(5151), b = Bus(n);
  final hitze = RingKurve(z, n, 14);
  _bett(b, z, [() => Filter.hoch(2400), () => Filter.tief(7500)], (i) => 0.10 * (0.5 + 0.6 * hitze.bei(i)));
  _bett(b, z, [() => Filter.band(240, q: 0.8)], (i) => 0.22 * (0.5 + 0.6 * hitze.bei(i)));
  var t = 0.0;
  while (t < dauer) {
    final a = 0.06 + 0.22 * math.pow(z.naechste(), 2);
    b.mische(_blase(z, 210 + 520 * math.pow(z.naechste(), 1.6), a, 0.010 + 0.016 * z.naechste()), _n(t));
    t += 0.012 + 0.085 * z.naechste() * (1.5 - hitze.bei(_n(t)));
  }
  // Der Deckel hebt sich und fällt zurück.
  for (final x in [2.6, 6.9, 7.3, 12.4, 15.8]) {
    for (var k = 0; k < 4; k++) {
      final p = Float64List(_n(0.12));
      final a = 0.05 * (1 - k * 0.2) * (0.6 + 0.4 * z.naechste());
      mode(p, 1720, a, 0.07);
      mode(p, 2960, a * 0.7, 0.05);
      mode(p, 4480, a * 0.4, 0.03);
      final q = Probe.mono(p);
      kanten(q, ein: 0.0003, aus: 0.02);
      b.mische(q, _n(x + k * (0.075 - 0.009 * k)));
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Der Wasserhahn, den niemand ganz zudreht.
Bus quelleHahn() {
  const dauer = 23.0;
  final n = _n(dauer), z = KlangZufall(5161), b = Bus(n);
  var t = 0.35;
  while (t < dauer - 0.6) {
    // Der Tropfen schlägt auf Blech, dann klingt die Luftblase nach.
    final p = Float64List(_n(0.12));
    mode(p, 780 + 60 * z.rauschen(), 0.05, 0.06);
    mode(p, 1930 + 90 * z.rauschen(), 0.03, 0.03);
    for (var i = 0; i < 50; i++) {
      p[i] += z.rauschen() * 0.10 * (1 - i / 50);
    }
    final q = Probe.mono(p);
    kanten(q, ein: 0.0003, aus: 0.02);
    b.mische(q, _n(t));
    b.mische(_blase(z, 900 + 500 * z.naechste(), 0.16, 0.016), _n(t + 0.014));
    if (z.naechste() < 0.25) b.mische(_blase(z, 1300 + 500 * z.naechste(), 0.06, 0.01), _n(t + 0.09));
    t += 1.35 + 0.75 * z.naechste();
  }
  b.addiere(Raum.zimmer().hall(b), 0.25);
  return b..pegele(-31, decke: 0.7);
}

/// Brunnen: Ein dünner Strahl fällt ins Becken und plätschert.
Bus quelleBrunnen() {
  const dauer = 16.0;
  final n = _n(dauer), z = KlangZufall(5171), b = Bus(n);
  final strahl = RingKurve(z, n, 40);
  _bett(b, z, [() => Filter.band(1700, q: 0.5), () => Filter.hoch(500)], (i) => 0.13 * (0.7 + 0.5 * strahl.bei(i)));
  var t = 0.0;
  while (t < dauer) {
    final a = 0.03 + 0.16 * math.pow(z.naechste(), 2.4);
    b.mische(_blase(z, 480 + 1900 * math.pow(z.naechste(), 1.4), a, 0.006 + 0.012 * z.naechste()), _n(t));
    t += 0.004 + 0.026 * z.naechste() * (1.5 - strahl.bei(_n(t)));
  }
  return b..pegele(-28, decke: 0.8);
}

/// Tonband ohne Aufnahme: Bandrauschen, der Motor läuft, einmal je Umdrehung
/// streift die Spule. Der Takt der Spulen geht in der Schleife auf.
Bus quelleBand() {
  const dauer = 9.6;
  final n = _n(dauer), z = KlangZufall(5181), b = Bus(n);
  _bett(b, z, [() => Filter.hoch(1800), () => Filter.tief(9000)], (i) => 0.5);
  _bett(b, z, [() => Filter.band(420, q: 0.7)], (i) => 0.12);
  _bett(b, z, [() => Filter.band(2600, q: 1.4)], (i) => 0.5 * math.pow(0.5 + 0.5 * math.sin(zweiPi * 6 * i / n), 14));
  return b..pegele(-34, decke: 0.8);
}

/// Netzbrummen mit seinen Obertönen, genau 50 Hz: Läuft ein Band zu schnell
/// oder zu langsam, verrät es sich hier zuerst.
Bus quelleBrummen() {
  const dauer = 4.0;
  final n = _n(dauer), b = Bus(n);
  for (var i = 0; i < n; i++) {
    final w = zweiPi * 50 * i / musikRate, atem = 1 + 0.06 * math.sin(zweiPi * 2 * i / n);
    final x = (0.5 * math.sin(w) + 0.8 * math.sin(2 * w + 0.4) + 0.42 * math.sin(3 * w + 1.1) + 0.5 * math.sin(4 * w + 2.0) + 0.16 * math.sin(6 * w) + 0.12 * math.sin(8 * w + 0.7) + 0.05 * math.sin(14 * w)) * atem;
    b.l[i] += 0.2 * x;
    b.r[i] += 0.2 * x;
  }
  return b..pegele(-30, decke: 0.8);
}

/// Der Kinoprojektor: sechzehnmal in der Sekunde greift die Klaue in den Film,
/// dazu Zahnräder und die Lüftung der Lampe. Läuft so schnell, wie gespielt wird.
Bus quelleProjektor() {
  const dauer = 3.0, takt = 16;
  final n = _n(dauer), z = KlangZufall(5197), b = Bus(n);
  _bett(b, z, [() => Filter.tief(420)], (i) => 0.42);
  _bett(b, z, [() => Filter.band(2300, q: 0.8)], (i) => 0.1 + 0.5 * math.pow(0.5 + 0.5 * math.sin(zweiPi * takt * dauer * i / n), 9));
  const zahl = takt * 3;
  for (var k = 0; k < zahl; k++) {
    final p = Float64List(_n(0.05)), a = 0.3 * (k.isEven ? 1 : 0.8) * (0.9 + 0.2 * z.naechste());
    for (final (f, g, t60) in const [(430.0, 1.0, 0.03), (1050.0, 0.6, 0.018), (2350.0, 0.4, 0.01)]) {
      mode(p, f * (1 + 0.02 * z.rauschen()), a * g, t60);
    }
    // Der Greifer zieht, dann setzt der Film auf.
    b.mische(Probe.mono(p), (n * k / zahl).round(), lage: 0.1);
    b.mische(Probe.mono(p), (n * (k + 0.38) / zahl).round() % n, g: 0.35, lage: -0.1);
  }
  return b..pegele(-31, decke: 0.8);
}

/// Umspulen, solange die Taste gedrückt ist: Das Band sirrt vorbei.
Bus quelleUmspulen() {
  const dauer = 3.0;
  final n = _n(dauer), z = KlangZufall(5191), b = Bus(n);
  _bett(b, z, [() => Filter.band(5000, q: 1.1)], (i) => 0.75 + 0.25 * math.sin(zweiPi * 48 * i / n));
  _bett(b, z, [() => Filter.band(1700, q: 0.6)], (i) => 0.5);
  for (var i = 0; i < n; i++) {
    final w = zweiPi * 420 * i / musikRate + 0.6 * math.sin(zweiPi * 48 * i / n);
    final x = 0.05 * math.sin(w) + 0.03 * math.sin(2 * w + 0.6) + 0.015 * math.sin(3 * w);
    b.l[i] += x;
    b.r[i] += x;
  }
  return b..pegele(-29, decke: 0.8);
}

/// Der Generator im Lager: ein Zylinder, der sich jede Umdrehung einzeln
/// überlegt, und dahinter das Summen der Lampen, die an ihm hängen.
Bus quelleGenerator() {
  const dauer = 16.0;
  final n = _n(dauer), z = KlangZufall(5171), b = Bus(n);
  final last = RingKurve(z, n, 5);
  // Zündungen: 9 in der Sekunde, jede fünfte etwa fällt matter aus.
  const zahl = 144;
  for (var k = 0; k < zahl; k++) {
    final ab = (k * n / zahl + 260 * z.rauschen()).round() % n, g = (z.naechste() < 0.2 ? 0.55 : 1.0) * (0.8 + 0.3 * last.bei(ab));
    final p = Float64List(_n(0.2)), f = Filter.band(330, q: 0.8);
    mode(p, 58, 0.8, 0.14);
    mode(p, 97, 0.6, 0.10);
    mode(p, 214, 0.35, 0.05);
    mode(p, 640, 0.10, 0.03);
    for (var i = 0; i < p.length; i++) {
      p[i] += 1.3 * f.schritt(z.rauschen()) * math.exp(-i / (0.02 * musikRate));
    }
    b.mische(Probe.mono(p), ab, g: 0.3 * g);
  }
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    final x = 0.05 * math.sin(zweiPi * 100 * t) + 0.03 * math.sin(zweiPi * 200 * t) + 0.012 * math.sin(zweiPi * 600 * t);
    b.l[i] += x;
    b.r[i] += x;
  }
  // Etwas Blechernes klappert mit, wenn er sich anstrengt.
  for (var k = 0; k < zahl; k += 2) {
    final ab = k * n ~/ zahl + 900, m = last.bei(ab);
    if (m < 0.55) continue;
    final p = Float64List(_n(0.06));
    mode(p, 2350, 0.3, 0.03);
    mode(p, 3720, 0.2, 0.02);
    b.mische(Probe.mono(p), ab, g: 0.10 * m);
  }
  return b..pegele(-27, decke: 0.8);
}

/// Das Funkgerät: Rauschen, eine Pfeifstelle, die langsam durch die Tonleiter
/// kriecht, und sehr weit weg morst jemand. Es ist das Wetter.
Bus quelleFunk() {
  const dauer = 18.0;
  final n = _n(dauer), z = KlangZufall(5179), b = Bus(n);
  final schwund = RingKurve(z, n, 9), krabbeln = RingKurve(z, n, 60);
  _bett(b, z, [() => Filter.band(1500, q: 0.5), () => Filter.tief(3200)], (i) => 0.34 * (0.35 + 0.65 * schwund.bei(i)) * (0.7 + 0.5 * krabbeln.bei(i)));
  var ph = 0.0;
  for (var i = 0; i < n; i++) {
    // Beginnt und endet auf derselben Tonhöhe, dazwischen still.
    final u = i / n, f = 900 + 520 * math.sin(zweiPi * u) + 130 * math.sin(3 * zweiPi * u);
    ph += f / musikRate;
    final x = 0.028 * math.sin(zweiPi * ph) * math.pow(math.sin(math.pi * u), 2) * schwund.bei(i);
    b.l[i] += x;
    b.r[i] += x;
  }
  // WETTER, langsam gegeben.
  const zeichen = '.-- . - - . .-.';
  var t = 5.2;
  for (final c in zeichen.split('')) {
    if (c == ' ') {
      t += 0.24;
      continue;
    }
    final d = c == '.' ? 0.08 : 0.24, p = Float64List(_n(d));
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      p[i] = math.sin(zweiPi * 740 * s) * weich(s / 0.006) * weich((d - s) / 0.006);
    }
    b.mische(Probe.mono(p), _n(t), g: 0.05);
    b.mische(Probe.mono(p), _n(t + 8.1), g: 0.03);
    t += d + 0.08;
  }
  return b..pegele(-30, decke: 0.8);
}

/// Kurzwelle zwischen den Sendern: Rauschen, das atmet, mit Knistern von
/// fernen Gewittern. Ohne Töne, denn wer sucht, soll jeden Ton für eine Spur halten.
Bus quelleRauschen() {
  final n = _n(9), b = Bus(n, ring: true), z = KlangZufall(8871);
  final schwund = RingKurve(z, n, 7), krabbeln = RingKurve(z, n, 70);
  _bett(b, z, [() => Filter.band(1700, q: 0.45), () => Filter.tief(3400), () => Filter.hoch(280)], (i) => 0.3 * (0.6 + 0.4 * schwund.bei(i)) * (0.75 + 0.4 * krabbeln.bei(i)));
  for (var k = 0; k < 46; k++) {
    b.mische(_knack(z, 0.05 + 0.2 * math.pow(z.naechste(), 3), f: 1400 + 1500 * z.naechste(), t60: 0.02), (z.naechste() * n).floor());
  }
  return b..pegele(-26, decke: 0.8);
}

/// Der Überlagerungston, wenn man neben einem Sender steht. Die Tonhöhe stellt
/// die App: Je näher, desto tiefer.
Bus quellePfeifton() {
  final n = _n(2), b = Bus(n, ring: true), z = KlangZufall(8872);
  final zittern = RingKurve(z, n, 24);
  for (var i = 0; i < n; i++) {
    // 2000 volle Schwingungen, dazu ein leiser Oberton: nahtlos.
    final w = zweiPi * 2000 * i / n, x = (0.3 * math.sin(w) + 0.05 * math.sin(2 * w)) * (0.86 + 0.14 * zittern.bei(i));
    b.l[i] = x;
    b.r[i] = x;
  }
  return b..pegele(-26, decke: 0.8);
}

/// Ein Glas am Ohr: Es rauscht wie eine Muschel, und das Haus brummt darin mit.
Bus quelleGlas() {
  final n = _n(8), b = Bus(n, ring: true), z = KlangZufall(8873);
  final atem = RingKurve(z, n, 5);
  _bett(b, z, [() => Filter.band(620, q: 3.2)], (i) => 0.5 * (0.7 + 0.3 * atem.bei(i)));
  _bett(b, z, [() => Filter.band(1480, q: 3.6)], (i) => 0.22 * (0.7 + 0.3 * atem.bei(i)));
  _bett(b, z, [() => Filter.tief(140)], (i) => 0.5);
  return b..pegele(-30, decke: 0.8);
}

/// Das Grammophon im Zeichenzelt: „Der Mond zieht seine Runde“, drei Strophen.
/// Dann ist die Seite zu Ende, jemand kurbelt, und es fängt wieder an. Wer
/// darauf achtet, hört die Pause.
Bus quelleGrammophon() {
  const dauer = 44.0;
  final n = _n(dauer), b = Bus(n), seite = grammophonSeite(KlangZufall(5231), dauer);
  for (var i = 0; i < n; i++) {
    b.l[i] = b.r[i] = 0.5 * (seite.l[i] + seite.r[i]);
  }
  return b..pegele(-26, decke: 0.8);
}

/// Die Jukebox am Blue Palm: eine langsame Ballade in A, Gitarre und Chor, wie
/// sie schon aus der Mode war, als der Kasten aufgestellt wurde. Danach legt
/// der Arm die Platte zurück, der Kasten brummt vor sich hin, und bei der
/// nächsten Stromschwankung holt er dieselbe Platte noch einmal.
Bus quelleJukebox() {
  const achtel = 0.34, takte = 8, lied = 12 * takte * achtel, dauer = lied + 17.4;
  final n = _n(dauer), z = KlangZufall(5237), b = Bus(n), band = Bus(n);
  const bass = [45, 42, 38, 40, 45, 49, 38, 40];
  const griffe = [[57, 61, 64], [57, 61, 66], [57, 62, 66], [56, 59, 64], [57, 61, 64], [56, 61, 65], [57, 62, 66], [56, 62, 64]];
  const ab0 = 1.6;
  for (var t = 0; t < takte; t++) {
    final ab = ab0 + 12 * t * achtel;
    // Klavier in Triolen, der Bass auf eins und drei, der Besen auf zwei und vier.
    for (var k = 0; k < 12; k++) {
      for (final m in griffe[t]) {
        band.mische(barklavier(frequenz(m + 12), achtel * 0.8, k % 3 == 0 ? 0.55 : 0.4, z), _n(ab + k * achtel + 0.006 * z.naechste()), g: 0.20);
      }
    }
    for (final (k, um) in const [(0, 0), (5, 0), (6, 7), (11, 0)]) {
      band.mische(kontrabass(frequenz(bass[t] + um - (bass[t] + um > 47 ? 12 : 0)), achtel * (k == 0 || k == 6 ? 3.4 : 0.9), 0.75, z), _n(ab + k * achtel), g: 0.8);
    }
    for (final k in const [3, 9]) {
      band.mische(randschlag(0, 0.2, 0.5, z), _n(ab + k * achtel), g: 0.5);
      band.mische(besenTipp(0, 0.3, 0.6, z), _n(ab + k * achtel), g: 0.5);
    }
    for (final m in griffe[t]) {
      band.mische((t % 4 == 3 ? chorAh : chorUh)(frequenz(m + 12), achtel * 11.4, 0.55, z), _n(ab), g: 0.16);
    }
  }
  // Die Gitarre erzählt, was der Sänger verschweigt.
  const melodie = [
    (0, 3, 76), (3, 3, 73), (6, 5, 69), (11, 1, 71), //
    (12, 3, 73), (15, 3, 69), (18, 6, 66), //
    (24, 3, 69), (27, 3, 74), (30, 4, 78), (34, 2, 76), //
    (36, 9, 71), (45, 3, 68), //
    (48, 3, 76), (51, 3, 73), (54, 5, 81), (59, 1, 80), //
    (60, 6, 77), (66, 3, 73), (69, 3, 76), //
    (72, 3, 74), (75, 3, 78), (78, 6, 74), //
    (84, 3, 71), (87, 3, 74), (90, 5, 73),
  ];
  for (final (k, lang, m) in melodie) {
    band.mische(twanggitarre(frequenz(m - 12), lang * achtel * 1.05, 0.7, z), _n(ab0 + k * achtel + 0.01 * z.naechste()), g: 0.62);
  }
  band.mische(vibraphon(frequenz(69), 3, 0.5, z), _n(ab0 + 95 * achtel), g: 0.4);
  // Ein Lautsprecher in einem Schrank aus Chrom und Pressholz.
  band
    ..filtere([() => Filter.hoch(110), () => Filter.tief(4200), () => Filter.glocke(190, 4, q: 1.1), () => Filter.glocke(1500, 2.5, q: 0.8)])
    ..saettige(1.6);
  for (var i = 0; i < n; i++) {
    b.l[i] = b.r[i] = 0.5 * (band.l[i] + band.r[i]);
  }
  // Knistern, solange die Nadel aufliegt; Röhren und Trafo brummen immer.
  final knister = Filter.band(2600, q: 0.8);
  for (var i = 0; i < n; i++) {
    final t = i / musikRate, auf = weich((t - 0.9) / 0.05) * weich((ab0 + lied + 1.6 - t) / 0.05);
    final x = knister.schritt(z.naechste() < 0.0004 ? 1.5 * z.rauschen() : 0.05 * z.rauschen()) * 0.05 * auf + 0.006 * math.sin(zweiPi * 60 * t) + 0.009 * math.sin(zweiPi * 120 * t) + 0.004 * math.sin(zweiPi * 240 * t);
    b.l[i] += x;
    b.r[i] += x;
  }
  // Die Mechanik: Arm hoch, Platte zurück ins Magazin, Schlitten, Platte auf den Teller.
  for (final (t, a, f) in const [(lied + 3.3, 0.5, 620.0), (lied + 3.9, 0.8, 340.0), (lied + 5.6, 0.7, 410.0), (dauer - 2.6, 0.7, 190.0), (dauer - 1.1, 0.9, 300.0), (0.35, 0.6, 520.0), (0.88, 0.5, 900.0)]) {
    b.mische(_knack(z, 0.20 * a, f: f, t60: 0.05, stoss: 60), _n(t));
    b.mische(_knack(z, 0.09 * a, f: f * 3.7, t60: 0.02), _n(t + 0.03));
  }
  final schlitten = Float64List(_n(1.3)), f = Filter.band(900, q: 2);
  final s = Schwinger(0);
  for (var i = 0; i < schlitten.length; i++) {
    final u = i / schlitten.length;
    schlitten[i] = 0.045 * f.schritt(s.saege(74 + 14 * math.sin(math.pi * u)) + 0.3 * z.rauschen()) * weich(u / 0.1) * weich((1 - u) / 0.1);
  }
  b.mische(Probe.mono(schlitten), _n(lied + 4.1));
  b.mische(Probe.mono(schlitten), _n(dauer - 2.5));
  return b..pegele(-26, decke: 0.8);
}

/// Der Verstärker am Kiosk, so groß wie ein Kühlschrank. Bei jedem tiefen Ton
/// scheppert etwas, das innen lose ist, und das ist nach Meinung der Besitzerin
/// das Beste daran.
Bus quelleVerstaerker() {
  final band = kioskband().mischen()['basis']!, n = band.n, z = KlangZufall(5251), b = Bus(n);
  band
    ..filtere([() => Filter.hoch(150), () => Filter.tief(3600), () => Filter.glocke(210, 5, q: 1.2), () => Filter.glocke(1250, 4, q: 0.9)])
    ..saettige(2.6);
  final bauch = Filter.band(118, q: 1.1), blechteil = Filter.band(1720, q: 3.5), blechteil2 = Filter.band(2900, q: 4);
  var druck = 0.0;
  for (var i = 0; i < n; i++) {
    final x = 0.5 * (band.l[i] + band.r[i]), t = i / musikRate, tief = bauch.schritt(x), r = z.rauschen();
    druck += (tief.abs() - druck) * 0.004;
    // Nur wenn der Bass weit genug ausschlägt, stößt das lose Blech an.
    final stoss = math.max(0.0, tief.abs() - 0.7 * druck) * (tief > 0 ? 1 : 0);
    final schepper = blechteil.schritt(stoss * r) + 0.6 * blechteil2.schritt(stoss * r);
    b.l[i] = b.r[i] = x + 1.5 * schepper + 0.007 * math.sin(zweiPi * 50 * t) + 0.009 * math.sin(zweiPi * 100 * t) + 0.003 * r;
  }
  return b..pegele(-24, decke: 0.8);
}

/// Die Waschmaschine wäscht: Die Trommel dreht hin, hält, dreht zurück, und
/// nasse Laken fallen von oben ins Wasser.
Bus quelleWaschmaschine() {
  const dauer = 21.0;
  final n = _n(dauer), z = KlangZufall(5243), b = Bus(n);
  // Drei Drehungen je Schleife, dazwischen steht sie.
  double dreht(double t) {
    final u = t % 7.0;
    return weich(u / 0.5) * weich((5.4 - u) / 0.4);
  }

  final motor = Schwinger(0), kasten = Filter.band(150, q: 1.4), blech = Filter.band(480, q: 1.2);
  for (var i = 0; i < n; i++) {
    final t = i / musikRate, h = dreht(t), x = h > 0 ? motor.saege(48 * (0.4 + 0.6 * h)) : 0.0;
    final y = h * (0.35 * kasten.schritt(x) + 0.12 * blech.schritt(x));
    b.l[i] += y;
    b.r[i] += y;
  }
  _bett(b, z, [() => Filter.band(650, q: 0.6)], (i) => 0.16 * dreht(i / musikRate) * (0.7 + 0.3 * math.sin(zweiPi * 0.9 * i / musikRate)));
  for (var runde = 0; runde < 3; runde++) {
    for (var k = 0; k < 5; k++) {
      final t = 7.0 * runde + 0.7 + 0.95 * k, p = Float64List(_n(0.4)), f = Filter.band(300, q: 0.7), g = Filter.band(1300, q: 0.6);
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate, w = z.rauschen();
        p[i] = 0.9 * f.schritt(w) * math.exp(-s / 0.05) + 0.35 * g.schritt(w) * weich(s / 0.03) * math.exp(-s / 0.09);
      }
      b.mische(Probe.mono(p), _n(t), g: 0.5 * (0.7 + 0.3 * z.naechste()));
      for (var j = 0; j < 5; j++) {
        b.mische(_blase(z, 300 + 500 * z.naechste(), 0.10 * z.naechste(), 0.014), _n(t + 0.1 + 0.35 * z.naechste()));
      }
    }
    b.mische(_knack(z, 0.22, f: 780, t60: 0.02), _n(7.0 * runde + 5.6));
  }
  return b..pegele(-28, decke: 0.8);
}

/// Der Trockner: ein warmes Rauschen, die Trommel rumpelt, und bei jeder
/// Runde schlägt ein Knopf gegen das Blech. Irgendjemand vermisst ihn.
Bus quelleTrockner() {
  const dauer = 18.0, runden = 15;
  final n = _n(dauer), z = KlangZufall(5249), b = Bus(n);
  for (var i = 0; i < n; i++) {
    final t = i / musikRate, um = 0.75 + 0.25 * math.sin(zweiPi * runden / dauer * t);
    final x = um * (0.05 * math.sin(zweiPi * 60 * t) + 0.06 * math.sin(zweiPi * 120 * t) + 0.025 * math.sin(zweiPi * 180 * t));
    b.l[i] += x;
    b.r[i] += x;
  }
  _bett(b, z, [() => Filter.band(520, q: 0.5), () => Filter.tief(1800)], (i) => 0.28 * (0.8 + 0.2 * math.sin(zweiPi * runden / dauer * i / musikRate)));
  for (var k = 0; k < runden; k++) {
    final t = k * dauer / runden;
    // Die Wäsche fällt, weich und schwer.
    final p = Float64List(_n(0.3)), f = Filter.band(170, q: 0.8);
    for (var i = 0; i < p.length; i++) {
      p[i] = f.schritt(z.rauschen()) * weich(i / 300) * math.exp(-i / (0.055 * musikRate));
    }
    b.mische(Probe.mono(p), _n(t + 0.12), g: 0.75 * (0.7 + 0.3 * z.naechste()));
    // Und der Knopf.
    final ab = t + 0.46 + 0.05 * z.naechste();
    b.mische(_knack(z, 0.30, f: 2350, t60: 0.035, stoss: 8), _n(ab));
    b.mische(_knack(z, 0.16, f: 3100, t60: 0.03, stoss: 8), _n(ab + 0.09 + 0.03 * z.naechste()));
    if (z.naechste() < 0.6) b.mische(_knack(z, 0.08, f: 2700, t60: 0.03, stoss: 8), _n(ab + 0.2));
  }
  return b..pegele(-28, decke: 0.8);
}

/// Ein Bienenkasten: Hunderte Flügel im Holz, ein tiefes, freundliches Summen.
/// Ab und zu kommt eine heim, und eine andere fliegt los.
Bus quelleBienen() {
  const dauer = 19.0;
  final n = _n(dauer), z = KlangZufall(5261), b = Bus(n);
  // Das Volk: viele Stimmen dicht beieinander, jede mit ganzen Schwingungen je Schleife.
  for (var k = 0; k < 16; k++) {
    final f = ((215 + 40 * z.naechste()) * dauer).round() / dauer, atem = RingKurve(z, n, 7 + k % 5), a = 0.05 * (0.5 + 0.5 * z.naechste()), start = zweiPi * z.naechste();
    for (var i = 0; i < n; i++) {
      final w = zweiPi * f * i / musikRate + start, x = a * (0.35 + 0.65 * atem.bei(i)) * (math.sin(w) + 0.5 * math.sin(2 * w) + 0.28 * math.sin(3 * w) + 0.12 * math.sin(5 * w));
      b.l[i] += x;
      b.r[i] += x;
    }
  }
  b.filtere([() => Filter.glocke(240, 4, q: 1), () => Filter.tief(1500)]);
  _bett(b, z, [() => Filter.band(2400, q: 0.6)], (i) => 0.02);
  // Einzelne: Der Ton steigt, wenn sie auf uns zukommen, und bricht am Flugloch ab.
  for (final (ab, lang, heim) in const [(1.8, 1.5, true), (5.4, 1.1, false), (8.9, 1.9, true), (13.1, 1.3, true), (16.2, 1.6, false)]) {
    final p = Float64List(_n(lang)), s = Schwinger(z.naechste()), w = Wanderer(z, 8), hell = Filter.band(1100, q: 0.8);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, nah = heim ? u : 1 - u, h = math.pow(nah, 1.8) * weich((heim ? 1 - u : u) / 0.05);
      final x = s.saege(228 * (1 + 0.05 * w.schritt() + 0.06 * nah));
      p[i] = (0.3 * x + hell.schritt(x)) * h;
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.10);
  }
  return b..pegele(-31, decke: 0.8);
}

/// Die Regentonne unter der Rinne: ein dünner Faden Wasser und dicke Tropfen,
/// die im vollen Fass nachklingen.
Bus quelleRegentonne() {
  const dauer = 17.0;
  final n = _n(dauer), z = KlangZufall(5273), b = Bus(n);
  final faden = RingKurve(z, n, 11);
  _bett(b, z, [() => Filter.band(1900, q: 0.6)], (i) => 0.07 * (0.3 + 0.7 * faden.bei(i)));
  for (var t = 0.0; t < dauer - 0.1; t += 0.035 + 0.06 * z.naechste()) {
    b.mische(_blase(z, 520 + 620 * z.naechste(), 0.10 * faden.bei(_n(t)) * (0.3 + 0.7 * z.naechste()), 0.010), _n(t));
  }
  for (var t = 0.3; t < dauer - 0.6; t += 0.55 + 0.75 * z.naechste()) {
    final f = 230 + 90 * z.naechste(), a = 0.5 + 0.5 * z.naechste();
    b.mische(_blase(z, f, 0.42 * a, 0.045), _n(t));
    b.mische(_blase(z, f * 2.6, 0.14 * a, 0.016), _n(t + 0.004));
    // Die Tonne antwortet.
    final p = Float64List(_n(0.5));
    mode(p, 118, 0.12 * a, 0.3);
    mode(p, 187, 0.07 * a, 0.22);
    final q = Probe.mono(p);
    kanten(q, ein: 0.006, aus: 0.05);
    b.mische(q, _n(t + 0.01));
  }
  return b..pegele(-29, decke: 0.8);
}

/// Konrad an der Handkurbel: Das Getriebe jault im Takt der Arme. Es darf
/// nicht aufhören, sonst wird es drüben dunkel.
Bus quelleKurbel() {
  const dauer = 16.0, runden = 28;
  final n = _n(dauer), z = KlangZufall(5281), b = Bus(n);
  final kasten = Filter.band(240, q: 1.3), surr = Filter.band(760, q: 2.2), muede = RingKurve(z, n, 6);
  final p = Float64List(n);
  for (var i = 0; i < n; i++) {
    // Der Arm drückt und zieht; die Zahl der Runden je Schleife ist ganz.
    final arm = runden * i / n, phase = arm + 0.035 * math.sin(zweiPi * arm);
    final x = 2 * ((phase * 38) % 1) - 1, y = 2 * ((phase * 152) % 1) - 1;
    p[i] = (0.55 * kasten.schritt(x) + 0.28 * surr.schritt(x + 0.5 * y)) * (0.75 + 0.25 * math.sin(zweiPi * arm)) * (0.8 + 0.3 * muede.bei(i));
  }
  // Die Filter sind am Ende eingeschwungen, am Anfang nicht: kurz überblenden.
  final naht = _n(0.05);
  for (var i = 0; i < naht; i++) {
    p[i] *= weich(i / naht);
    p[n - 1 - i] *= weich(i / naht);
  }
  b.mische(Probe.mono(p), 0, g: 0.5);
  for (var k = 0; k < runden; k++) {
    b.mische(_knack(z, 0.13, f: 940, t60: 0.02, stoss: 24), _n(k * dauer / runden));
    b.mische(_knack(z, 0.10, f: 330, t60: 0.03, stoss: 24), _n((k + 0.5) * dauer / runden));
  }
  // Atem: Es ist keine leichte Arbeit.
  for (var k = 0; k < 9; k++) {
    final t = 0.4 + 1.75 * k, q = Float64List(_n(0.55)), f = Filter.band(k.isEven ? 1500 : 900, q: 0.8);
    for (var i = 0; i < q.length; i++) {
      q[i] = f.schritt(z.rauschen()) * math.pow(math.sin(math.pi * i / q.length), 2);
    }
    if (t < dauer - 0.7) b.mische(Probe.mono(q), _n(t), g: 0.07);
  }
  return b..pegele(-28, decke: 0.8);
}

/// Das eigene Herz, wenn es im Verhör eng wird. Zwölf Schläge, keiner ganz wie
/// der andere; schneller wird es über die Abspielgeschwindigkeit.
Bus quellePuls() {
  const schlaege = 12, takt = 0.86;
  final z = KlangZufall(5391), b = Bus(_n(schlaege * takt));
  for (var k = 0; k < schlaege; k++) {
    final a = 0.86 + 0.14 * math.sin(zweiPi * k / 4 + 0.7) * (0.6 + 0.4 * z.naechste());
    b.mische(herzschlag(440, 0.9, a, z), _n(k * takt + 0.012 * z.rauschen().abs()));
  }
  return b
    ..filtere([() => Filter.tief(260)])
    ..pegele(-27, decke: 0.8);
}

/// Jemand schläft auf seinem Posten: drei Atemzüge, keiner gleich. [f] ist die
/// Lage des Gaumens, [rau] geht vom leisen Pusten (0) bis zum Sägewerk (1).
/// Solange das zu hören ist, wacht niemand auf.
Bus quelleSchnarchen(double f, double rau) {
  const zug = 3.7;
  final z = KlangZufall(5400 + f.round()), b = Bus(_n(3 * zug)), p = Float64List(b.n);
  final s1 = Schwinger(0), gaumen = Filter.band(330 + f, q: 1.1), nase = Filter.band(1250 + 3 * f, q: 0.9), aus = Filter.band(720 + 4 * f, q: 0.7), wand = Wanderer(z, 9);
  for (var k = 0; k < 3; k++) {
    final ab = k * zug + 0.12 * z.naechste(), stark = const [1.0, 0.8, 1.12][k], ein = 1.15 + 0.2 * z.naechste();
    for (var i = 0; i < _n(ein); i++) {
      final u = i / _n(ein), x = s1.saege(f * (1 + 0.22 * u + 0.12 * rau * wand.schritt()));
      final h = stark * math.pow(math.sin(math.pi * math.pow(u, 0.8)), 1.3);
      p[(_n(ab) + i) % p.length] += h * (rau * gaumen.schritt(x) + (0.16 + 0.3 * (1 - rau)) * nase.schritt(z.rauschen() * (0.55 + 0.45 * rau * x)));
    }
    // Aus geht es mit einem Pusten durch die Lippen, die dabei flattern.
    final start = ab + ein + 0.32, lang = 0.85 + 0.2 * z.naechste();
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), flattern = 1 - 0.45 * rau * (0.5 + 0.5 * math.sin(zweiPi * (21 - 6 * u) * i / musikRate));
      p[(_n(start) + i) % p.length] += 0.3 * stark * aus.schritt(z.rauschen()) * weich(u / 0.12) * math.pow(1 - u, 1.4) * flattern;
    }
  }
  return b
    ..mische(Probe.mono(p), 0)
    ..filtere([() => Filter.hoch(48), () => Filter.tief(rau > 0.5 ? 3200 : 5200)])
    ..pegele(rau > 0.5 ? -26 : -31, decke: 0.8);
}
