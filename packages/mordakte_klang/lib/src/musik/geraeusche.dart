import 'dart:math' as math;
import 'dart:typed_data';

import '../namen.dart' show kinotastenMitte, summtastenMitte, tastenMitte, umgedrehteNamen;
import '../zufall.dart';
import 'atmosphaeren.dart' show donnerGrollen;
import 'grund.dart';
import 'instrumente.dart';
import 'menge.dart';
import 'partitur.dart';
import 'pult.dart';
import 'szenen.dart' show chorton, gansRegung, heddaRegung, vossRegung;

part 'ankunft.dart';
part 'auftakt.dart';
part 'buehne.dart';
part 'geruecht.dart';
part 'boule.dart';
part 'butler.dart';
part 'gesucht.dart';
part 'passagiere.dart';
part 'kalender.dart';
part 'kino.dart';
part 'koffer.dart';
part 'griffe.dart';
part 'hand.dart';
part 'maulwurf.dart';
part 'stammrunde.dart';
part 'elstern.dart';
part 'ohr.dart';
part 'tisch.dart';
part 'unruh.dart';
part 'vogelfrei.dart';
part 'nachtwerk.dart';
part 'fallzeichen.dart';
part 'handarbeit.dart';

/// Fassung [v] (ab 1) des Geräuschs [name], auf seinen Pegel gebracht. Alles
/// sind kleine physikalische Modelle: ein Anstoß (Rauschen, Klick) trifft auf
/// Körper aus gedämpften Schwingungen (Moden), dazu ein wenig Raum.
Bus geraeusch(String name, int v) {
  final (klang, pegel) = _katalog[name]!;
  return klang(v)
    ..obertoene()
    ..pegele(pegel);
}

/// Erzeuger und Lautheit (LUFS über 400 ms). Gleiche Zahl heißt gleich laut,
/// ob spitzer Klick oder weiches Rauschen.
final Map<String, (Bus Function(int v), double)> _katalog = {
  'knopf': (_knopf, -23.5),
  'blatt': (_blatt, -18.5),
  'karte': (_karte, -20),
  'stempel': (_stempel, -18),
  'tippen': (_tippen, -26),
  'glocke': (_glocke, -17),
  'siegel': (_siegel, -20),
  'feder': (_feder, -24),
  'schritt_stein': (_stein, -22.5),
  'schritt_kies': (_kies, -20.5),
  'schritt_schnee': (_schnee, -21.5),
  'schritt_holz': (_holz, -21.5),
  'schritt_sand': (_sand, -23.5),
  'schritt_gras': (_gras, -23.5),
  'schritt_teppich': (_teppich, -24.5),
  'tuer': (_tuer, -19),
  'klopfen': (_klopfen, -20),
  'felsklopf': (_felsklopf, -20),
  'felsdrueben': (_felsdrueben, -22),
  'donner': (_donnerschlag, -15.5),
  'knall': (_knall, -18.5),
  'scheppern': (_scheppern, -17),
  'licht': (_licht, -22),
  'wuerfel': (_wuerfel, -21),
  'streichholz': (_streichholz, -20),
  'telefon': (_telefon, -17),
  'foto': (_foto, -20),
  'dia': (_dia, -21),
  'nadel': (_nadel, -24),
  'turmglocke': (_turmglocke, -20),
  'ticken': (_ticken, -25),
  'wecker': (_wecker, -18.5),
  'erfolg': (_erfolg, -14.5),
  'pech': (_pech, -14.5),
  ..._griffe,
  ..._geruechte,
  ..._kino,
  ..._gesucht,
  ..._butler,
  ..._boule,
  ..._passagiere,
  ..._maulwurf,
  ..._stammrunde,
  ..._elstern,
  ..._kalender,
  ..._ohr,
  ..._koffer,
  ..._auftakt,
  ..._ankunft,
  ..._vogelfrei,
  ..._tisch,
  ..._buehne,
  ..._unruh,
  ..._hand,
  ..._nachtwerk,
  ..._fallzeichen,
  ..._handarbeit,
};

typedef _Moden = List<(double f, double a, double t60)>;

int _n(double s) => (s * musikRate).round();

/// Rauschstoß ab [ab] Sekunden: Anstieg [an], Abklingen [tau], durch [filter].
void _stoss(Float64List p, KlangZufall z, double ab, double a, double tau, List<Filter> filter, {double an = 0.0004, bool rosa = false}) {
  final r = RosaRauschen(z);
  final i0 = _n(ab), n = math.min(p.length - i0, _n(an + tau * 8));
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    var x = rosa ? r.schritt() * 2 : z.rauschen();
    for (final f in filter) {
      x = f.schritt(x);
    }
    p[i0 + i] += x * a * (t < an ? t / an : math.exp(-(t - an) / tau));
  }
}

/// Stößt einen Körper an: alle Moden ab [ab], leicht verstimmt um [streu].
void _koerper(Float64List p, KlangZufall z, double ab, double a, _Moden moden, {double streu = 0.03}) {
  for (final (f, k, t60) in moden) {
    mode(p, f * (1 + streu * z.rauschen()), a * k * (0.85 + 0.3 * z.naechste()), t60, ab: _n(ab), phase: 0.3 * z.naechste());
  }
}

/// Ein Korn: winziger Bruch oder Knacks.
void _korn(Float64List p, KlangZufall z, double ab, double a, double fMin, double fMax, double t60) =>
    mode(p, fMin * math.pow(fMax / fMin, z.naechste()), a, t60 * (0.5 + z.naechste()), ab: _n(ab), phase: 6.28 * z.naechste());

/// Mono-Puffer in den Raum stellen: [hall] Anteil, Spitze [ziel].
Bus _raum(Float64List p, {Raum Function()? raum, double hall = 0.12, double nach = 0.25, double ziel = 0.8, double lage = 0}) {
  // Einseitige Stöße heben den Mittelwert an: Gleichanteil entfernen.
  Filter.hoch(35).lauf(p);
  final q = Probe.mono(p);
  kanten(q, ein: 0.0006, aus: 0.012);
  final b = Bus(p.length + (raum == null ? 0 : _n(nach)), ring: false)..mische(q, 0, lage: lage);
  if (raum != null) b.addiere(raum().hall(b), hall);
  return _fertig(b, ziel, aus: raum == null ? 0.01 : nach * 0.6);
}

Bus _fertig(Bus b, double ziel, {double aus = 0.02}) {
  b.blende(ein: 0.0006, aus: aus);
  b.staerke(ziel / math.max(1e-9, b.spitze));
  return b;
}

Raum _kammer() => Raum.neu(0.35, vor: 0.004, dumpf: 0.5, samen: 911);
Raum _fels() => Raum.neu(2.1, vor: 0.02, dumpf: 0.7, samen: 913);
Raum _gang() => Raum.neu(1.3, vor: 0.01, dumpf: 0.5, samen: 912);

// --- Bedienung -------------------------------------------------------------------

/// Messingtaste: Druckpunkt, kleiner Metallkörper, leiser Rücksprung.
Bus _knopf(int v) {
  final z = KlangZufall(1100 + v);
  final p = Float64List(_n(0.2));
  const messing = [(1820.0, 0.32, 0.09), (2750.0, 0.24, 0.07), (4120.0, 0.16, 0.05), (5480.0, 0.08, 0.035)];
  const sockel = [(210.0, 0.55, 0.06), (405.0, 0.4, 0.045), (930.0, 0.2, 0.03)];
  _stoss(p, z, 0.002, 0.5, 0.0016, [Filter.hoch(1400), Filter.tief(9000)]);
  _koerper(p, z, 0.002, 0.45, messing);
  _koerper(p, z, 0.002, 0.7, sockel);
  final zurueck = 0.052 + 0.008 * z.naechste();
  _stoss(p, z, zurueck, 0.22, 0.001, [Filter.hoch(2200)]);
  _koerper(p, z, zurueck, 0.16, messing, streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.7);
}

/// Papier in Bewegung: Schwung aus Luftrauschen, darin Knittern und Knicke.
void _papier(Float64List p, KlangZufall z, double ab, double dauer, {double a = 1, double knitter = 1, double hoch = 3800, double tief = 1300}) {
  final n = _n(dauer), i0 = _n(ab);
  final luft = Filter.band(2000, q: 0.8), hp = Filter.hoch(500), glanz = Filter.hochRegal(5000, -3);
  final w = Wanderer(z, 22);
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final x = i / n;
    // Das Blatt hebt an, zieht hell durch die Luft und fällt dunkler zurück.
    if (i % 48 == 0) luft.stimme(Filter.band(tief + (hoch - tief) * math.sin(math.pi * math.pow(x, 0.8)), q: 0.8));
    final h = math.pow(math.sin(math.pi * math.pow(x, 0.7)), 1.6) * (0.65 + 0.35 * w.schritt());
    p[i0 + i] += glanz.schritt(hp.schritt(luft.schritt(z.rauschen()))) * h * a * 0.7;
  }
  final zahl = (dauer * 260 * knitter).round();
  for (var k = 0; k < zahl; k++) {
    final x = z.naechste();
    final h = math.sin(math.pi * x);
    _korn(p, z, ab + dauer * x, a * 0.34 * h * math.pow(z.naechste(), 4), 900, 7500, 0.007);
  }
}

/// Ein Blatt wird umgeschlagen und legt sich.
Bus _blatt(int v) {
  final z = KlangZufall(1200 + v);
  final dauer = 0.3 + 0.07 * z.naechste();
  final p = Float64List(_n(dauer + 0.16));
  _papier(p, z, 0, dauer, hoch: 3400 + 900 * z.naechste(), knitter: 0.8 + 0.6 * z.naechste());
  // Es landet: ein weicher Luftstoß auf dem Stapel.
  _stoss(p, z, dauer - 0.02, 0.4, 0.016, [Filter.tief(900), Filter.hoch(90)], an: 0.004);
  _koerper(p, z, dauer - 0.02, 0.1, const [(150, 1, 0.06), (260, 0.6, 0.05)]);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.08, ziel: 0.6);
}

/// Spielkarte aus steifem Karton: schnippt um und liegt auf dem Tisch.
Bus _karte(int v) {
  final z = KlangZufall(1300 + v);
  final p = Float64List(_n(0.3));
  _papier(p, z, 0, 0.1, hoch: 5200, tief: 2200, knitter: 0.5, a: 0.8);
  final um = 0.045 + 0.01 * z.naechste();
  _stoss(p, z, um, 0.7, 0.0018, [Filter.band(3300, q: 0.9)]);
  _koerper(p, z, um, 0.25, const [(1500, 0.7, 0.018), (2600, 0.5, 0.012)]);
  final auf = 0.115 + 0.015 * z.naechste();
  _stoss(p, z, auf, 0.9, 0.004, [Filter.tief(2600), Filter.hoch(160)]);
  _koerper(p, z, auf, 0.5, const [(170, 1, 0.07), (330, 0.7, 0.05), (720, 0.35, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.7);
}

/// Gummistempel auf Akte und Schreibtisch, danach löst er sich vom Papier.
Bus _stempel(int v) {
  final z = KlangZufall(1400 + v);
  final p = Float64List(_n(0.42));
  const tisch = [(68.0, 1.0, 0.2), (117.0, 0.8, 0.17), (188.0, 0.55, 0.12), (305.0, 0.35, 0.09), (520.0, 0.15, 0.06)];
  _stoss(p, z, 0.004, 1.3, 0.009, [Filter.tief(1100), Filter.hoch(50)]);
  _koerper(p, z, 0.004, 0.8, tisch);
  // Holzgriff.
  _koerper(p, z, 0.006, 0.22, const [(640, 1, 0.045), (1130, 0.7, 0.03), (1890, 0.4, 0.02)]);
  final los = 0.15 + 0.03 * z.naechste();
  _stoss(p, z, los, 0.16, 0.012, [Filter.band(2100, q: 1.1)], an: 0.01);
  for (var k = 0; k < 9; k++) {
    _korn(p, z, los + 0.03 * z.naechste(), 0.05 * z.naechste(), 1200, 4500, 0.008);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.14, ziel: 0.88);
}

/// Schreibmaschine: Taste geht nieder, der Typenhebel schlägt auf die Walze.
Bus _tippen(int v) {
  final z = KlangZufall(1500 + v);
  final p = Float64List(_n(0.2));
  _stoss(p, z, 0.001, 0.2, 0.0015, [Filter.band(1500, q: 1)]);
  final auf = 0.017 + 0.005 * z.naechste();
  _stoss(p, z, auf, 1.1, 0.0016, [Filter.hoch(900), Filter.tief(9500)]);
  _koerper(p, z, auf, 0.42, const [(1480, 0.7, 0.05), (2310, 0.6, 0.06), (3170, 0.45, 0.045), (4420, 0.3, 0.035), (6100, 0.16, 0.025)], streu: 0.05);
  // Walze und Gehäuse.
  _koerper(p, z, auf, 0.6, const [(142, 1, 0.06), (263, 0.8, 0.05), (610, 0.45, 0.035)]);
  final zurueck = auf + 0.05 + 0.012 * z.naechste();
  _stoss(p, z, zurueck, 0.18, 0.0012, [Filter.band(2400, q: 0.9)]);
  _koerper(p, z, zurueck, 0.1, const [(1480, 0.7, 0.03), (3170, 0.5, 0.03)], streu: 0.06);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.1, ziel: 0.75);
}

/// Die kleine Glocke am Zeilenende.
Bus _glocke(int v) {
  final z = KlangZufall(1600 + v);
  final p = Float64List(_n(1.5));
  _stoss(p, z, 0.001, 0.4, 0.0012, [Filter.hoch(2500)]);
  for (final (r, a, t) in const [(1.0, 1.0, 1.9), (1.004, 0.5, 1.7), (2.0, 0.32, 1.1), (2.74, 0.42, 0.8), (4.1, 0.16, 0.45), (5.42, 0.14, 0.3)]) {
    mode(p, 2349.3 * r, a * 0.4, t, ab: _n(0.001));
  }
  return _raum(p, raum: Raum.zimmer, hall: 0.2, nach: 0.4, ziel: 0.55);
}

/// Ein Schlag der Turmuhr, über den Hof gehört. Die Teiltöne einer
/// Kirchenglocke: Unterton, Prime, kleine Terz, Quinte, Oktave und darüber.
Bus _turmglocke(int v) {
  final z = KlangZufall(1650 + v);
  final p = Float64List(_n(5.5));
  _stoss(p, z, 0.002, 0.5, 0.004, [Filter.band(1500, q: 0.7)]);
  for (final (r, a, t) in const [(0.5, 0.55, 7.0), (1.0, 0.7, 4.6), (1.003, 0.35, 4.2), (1.19, 0.8, 3.6), (1.5, 0.3, 2.4), (2.0, 1.0, 2.6), (2.006, 0.4, 2.3), (2.52, 0.3, 1.3), (3.0, 0.42, 1.2), (4.02, 0.3, 0.8), (5.4, 0.14, 0.5)]) {
    mode(p, 392 * r, a * 0.3, t, phase: 6.28 * z.naechste(), ab: _n(0.002));
  }
  // Die Entfernung nimmt den Glanz.
  final fern = Filter.tief(2300, q: 0.5);
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]) * weich((p.length - i) / _n(1.8));
  }
  return _raum(p, raum: Raum.saal, hall: 0.55, nach: 0.8, ziel: 0.6);
}

/// Siegellack bricht, der Umschlag geht auf.
Bus _siegel(int v) {
  final z = KlangZufall(1700 + v);
  final p = Float64List(_n(0.85));
  for (var k = 0; k < 7; k++) {
    final ab = 0.004 + 0.075 * z.naechste() * (k == 0 ? 0 : 1);
    final a = k == 0 ? 1.0 : 0.2 + 0.5 * z.naechste();
    _stoss(p, z, ab, a, 0.0014, [Filter.hoch(1500), Filter.tief(9000)]);
    _koerper(p, z, ab, a * 0.3, const [(1900, 0.8, 0.014), (3100, 0.6, 0.01), (780, 0.6, 0.02)], streu: 0.2);
  }
  // Der Umschlag reißt auf: viele kleine Faserrisse, die schneller werden.
  var t = 0.13;
  while (t < 0.42) {
    _stoss(p, z, t, 0.16 + 0.2 * z.naechste(), 0.0022, [Filter.band(2200 + 2600 * z.naechste(), q: 1.2)]);
    t += 0.0035 + 0.007 * z.naechste() * (1.3 - (t - 0.13) / 0.29);
  }
  _papier(p, z, 0.36, 0.4, a: 0.75, hoch: 3000, knitter: 1.5);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.7);
}

/// Füllfeder: einige rasche Striche auf rauem Papier.
Bus _feder(int v) {
  final z = KlangZufall(1800 + v);
  const dauer = 0.75;
  final p = Float64List(_n(dauer + 0.05));
  var t = 0.01;
  while (t < dauer - 0.06) {
    final d = 0.045 + 0.07 * z.naechste();
    final f = 2600 + 2200 * z.naechste();
    final bp = Filter.band(f, q: 1.4), hp = Filter.hoch(900);
    final i0 = _n(t), n = _n(d);
    final a = 0.5 + 0.5 * z.naechste();
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final x = i / n;
      // Papierfasern bremsen die Feder: rau, nicht glatt.
      final rau = z.naechste() < 0.02 ? 2.4 : 1.0;
      p[i0 + i] += hp.schritt(bp.schritt(z.rauschen() * rau)) * math.sin(math.pi * math.pow(x, 0.6)) * a;
    }
    // Aufsetzen.
    _korn(p, z, t, 0.12 * a, 700, 1800, 0.012);
    t += d + 0.01 + 0.035 * z.naechste();
  }
  return _raum(p, ziel: 0.4);
}

// --- Schritte ----------------------------------------------------------------------

/// Schuh auf Stein: Ledersohle, Absatz zuerst, dann der Ballen.
Bus _stein(int v) {
  final z = KlangZufall(2100 + v);
  final p = Float64List(_n(0.3));
  const boden = [(92.0, 0.8, 0.05), (176.0, 0.6, 0.04), (420.0, 0.25, 0.03)];
  const absatz = [(1180.0, 0.35, 0.022), (2050.0, 0.25, 0.016), (3400.0, 0.12, 0.01)];
  _stoss(p, z, 0.002, 1.1, 0.0035, [Filter.tief(3200), Filter.hoch(120)]);
  _koerper(p, z, 0.002, 0.55, boden, streu: 0.08);
  _koerper(p, z, 0.002, 0.5, absatz, streu: 0.08);
  final ballen = 0.085 + 0.025 * z.naechste();
  // Dazwischen schleift die Sohle.
  _stoss(p, z, 0.03, 0.16, 0.03, [Filter.band(2600, q: 0.7)], an: 0.02);
  _stoss(p, z, ballen, 0.55, 0.006, [Filter.tief(2000), Filter.hoch(150)]);
  _koerper(p, z, ballen, 0.28, boden, streu: 0.1);
  for (var k = 0; k < 10; k++) {
    _korn(p, z, ballen + 0.05 * z.naechste(), 0.06 * z.naechste(), 2000, 7000, 0.006);
  }
  return _raum(p, raum: _gang, hall: 0.2, nach: 0.45, ziel: 0.7);
}

/// Kies: Der Fuß sinkt ein, Steinchen reiben und springen.
Bus _kies(int v) {
  final z = KlangZufall(2200 + v);
  final p = Float64List(_n(0.36));
  _stoss(p, z, 0.004, 0.35, 0.014, [Filter.tief(300)], an: 0.004);
  void schub(double ab, double dauer, double a, int zahl) {
    for (var k = 0; k < zahl; k++) {
      final x = math.pow(z.naechste(), 1.4).toDouble();
      final st = a * math.pow(z.naechste(), 2.2) * (1 - 0.6 * x);
      final t = ab + dauer * x;
      _korn(p, z, t, st * 0.5, 1300, 6500, 0.011);
      _stoss(p, z, t, st * 0.55, 0.0016, [Filter.band(1800 + 3200 * z.naechste(), q: 1)]);
    }
  }

  schub(0.002, 0.11, 0.9, 80);
  schub(0.12 + 0.02 * z.naechste(), 0.13, 0.65, 65);
  return _raum(p, ziel: 0.65);
}

/// Trockener Schnee: dichtes Knirschen, das beim Einsinken tiefer wird.
Bus _schnee(int v) {
  final z = KlangZufall(2300 + v);
  final p = Float64List(_n(0.42));
  void druck(double ab, double dauer, double a) {
    var t = 0.0;
    while (t < dauer) {
      final x = t / dauer;
      final h = math.sin(math.pi * math.pow(x, 0.6)) * a;
      final f = 2600 - 1500 * x;
      _stoss(p, z, ab + t, h * (0.2 + 0.4 * z.naechste()), 0.0028, [Filter.band(f * (0.6 + 0.9 * z.naechste()), q: 1.3)]);
      _korn(p, z, ab + t, h * 0.11 * z.naechste(), f * 0.5, f * 1.5, 0.014);
      // Haftgleiten: etwa 180 kleine Brüche in der Sekunde, unregelmäßig.
      t += 0.0025 + 0.006 * z.naechste();
    }
  }

  _stoss(p, z, 0.01, 0.22, 0.03, [Filter.tief(220)], an: 0.012);
  druck(0, 0.17, 1);
  druck(0.17 + 0.02 * z.naechste(), 0.17, 0.6);
  return _raum(p, ziel: 0.55);
}

/// Wüstensand: Der Fuß sinkt weich ein, dann rieselt es nach.
Bus _sand(int v) {
  final z = KlangZufall(2500 + v);
  final p = Float64List(_n(0.5));
  _stoss(p, z, 0.006, 0.3, 0.03, [Filter.tief(190)], an: 0.014);
  // Einsinken: ein dichtes, dunkles Zischen; der Ballen folgt leiser.
  for (final (ab, a, dauer) in [(0.0, 0.5, 0.1), (0.13 + 0.03 * z.naechste(), 0.32, 0.12)]) {
    _stoss(p, z, ab, a, dauer * 0.42, [Filter.band(1300 + 500 * z.naechste(), q: 0.5), Filter.tief(4200)], an: dauer * 0.35);
  }
  for (var k = 0; k < 150; k++) {
    final x = math.pow(z.naechste(), 1.5).toDouble();
    _korn(p, z, 0.03 + 0.38 * x, 0.05 * math.pow(z.naechste(), 2) * (1 - 0.8 * x), 2400, 7000, 0.004);
  }
  return _raum(p, ziel: 0.5);
}

/// Nasses Gras: Halme streifen den Schuh, der Boden darunter gibt nach, ein
/// paar Tropfen springen ab.
Bus _gras(int v) {
  final z = KlangZufall(2600 + v);
  final p = Float64List(_n(0.46));
  _stoss(p, z, 0.03, 0.34, 0.026, [Filter.tief(210)], an: 0.012);
  for (final (ab, a, dauer) in [(0.0, 0.42, 0.13), (0.15 + 0.03 * z.naechste(), 0.3, 0.14)]) {
    _stoss(p, z, ab, a, dauer * 0.4, [Filter.band(2700 + 1200 * z.naechste(), q: 0.6), Filter.hoch(700), Filter.tief(6000)], an: dauer * 0.45);
    // Einzelne Halme schnellen zurück.
    for (var k = 0; k < 26; k++) {
      _korn(p, z, ab + dauer * z.naechste(), 0.12 * math.pow(z.naechste(), 2), 1500, 6000, 0.009);
    }
  }
  for (var k = 0; k < 4; k++) {
    final t = 0.12 + 0.24 * z.naechste();
    _koerper(p, z, t, 0.05 * z.naechste(), [(1500 + 1400 * z.naechste(), 1, 0.012)]);
  }
  return _raum(p, ziel: 0.5);
}

/// Teppich: ein dumpfer Tritt, die Sohle schleift kurz über den Flor.
Bus _teppich(int v) {
  final z = KlangZufall(2700 + v);
  final p = Float64List(_n(0.34));
  const boden = [(78.0, 1.0, 0.07), (131.0, 0.7, 0.05), (212.0, 0.3, 0.03)];
  _stoss(p, z, 0.004, 0.7, 0.012, [Filter.tief(520)], an: 0.003);
  _koerper(p, z, 0.004, 0.5, boden, streu: 0.08);
  _stoss(p, z, 0.04, 0.1, 0.03, [Filter.band(1100 + 500 * z.naechste(), q: 0.7), Filter.tief(2600)], an: 0.03);
  final ballen = 0.095 + 0.025 * z.naechste();
  _stoss(p, z, ballen, 0.36, 0.014, [Filter.tief(430)], an: 0.004);
  _koerper(p, z, ballen, 0.24, boden, streu: 0.1);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.12, ziel: 0.5);
}

/// Dielen: hohl, mit ein wenig Spiel; manche knarren.
Bus _holz(int v) {
  final z = KlangZufall(2400 + v);
  final p = Float64List(_n(v >= 4 ? 0.5 : 0.32));
  const diele = [(104.0, 1.0, 0.11), (172.0, 0.8, 0.1), (268.0, 0.6, 0.07), (415.0, 0.4, 0.05), (690.0, 0.22, 0.035), (1120.0, 0.12, 0.02)];
  _stoss(p, z, 0.002, 0.8, 0.004, [Filter.tief(2400), Filter.hoch(80)]);
  _koerper(p, z, 0.002, 0.62, diele, streu: 0.07);
  final ballen = 0.09 + 0.025 * z.naechste();
  _stoss(p, z, ballen, 0.35, 0.007, [Filter.tief(1700)]);
  _koerper(p, z, ballen, 0.34, diele, streu: 0.09);
  if (v >= 4) _angel(p, z, 0.1, 0.3, 0.16, 30, 60, const [(510, 1, 0.05), (870, 0.7, 0.035), (1560, 0.4, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.18, nach: 0.16, ziel: 0.7);
}

// --- Welt ------------------------------------------------------------------------------

/// Haftgleiten: Es ruckt [von] bis [bis] Mal je Sekunde und stößt dabei die
/// Körper [moden] an. Knarrende Angeln, Dielen, Schubladen.
void _angel(Float64List p, KlangZufall z, double ab, double dauer, double a, double von, double bis, _Moden moden) {
  var t = 0.0;
  while (t < dauer) {
    final x = t / dauer;
    final h = a * math.sin(math.pi * math.pow(x, 0.8)) * (0.6 + 0.4 * z.naechste());
    final f = 1 + 0.12 * math.sin(3 * x) + 0.02 * z.rauschen();
    for (final (m, k, t60) in moden) {
      mode(p, m * f, h * k, t60, ab: _n(ab + t));
    }
    final rate = von + (bis - von) * math.sin(math.pi * x) + 6 * z.rauschen();
    t += 1 / math.max(8, rate);
  }
}

/// Schwere Tür: Die Falle springt auf, die Angel klagt, sie schlägt an.
Bus _tuer(int v) {
  final z = KlangZufall(3100 + v);
  final dauer = 0.75 + 0.3 * z.naechste();
  final p = Float64List(_n(dauer + 0.45));
  const schloss = [(780.0, 0.6, 0.05), (1460.0, 0.5, 0.06), (2380.0, 0.4, 0.045), (3900.0, 0.2, 0.03)];
  _stoss(p, z, 0.002, 0.5, 0.002, [Filter.band(2000, q: 0.7)]);
  _koerper(p, z, 0.002, 0.3, schloss);
  _stoss(p, z, 0.06, 0.4, 0.003, [Filter.band(1500, q: 0.7)]);
  _koerper(p, z, 0.06, 0.24, schloss, streu: 0.06);
  final tief = 330.0 + 90 * v;
  _angel(p, z, 0.12, dauer, 0.2, 55 + 12.0 * v, 150 + 25.0 * v, [(tief, 1, 0.03), (tief * 1.93, 0.8, 0.028), (tief * 3.12, 0.5, 0.02), (tief * 5.4, 0.22, 0.012)]);
  final an = dauer + 0.14;
  _stoss(p, z, an, 0.5, 0.012, [Filter.tief(500)], an: 0.003);
  _koerper(p, z, an, 0.4, const [(74, 1, 0.16), (131, 0.8, 0.12), (224, 0.5, 0.08), (410, 0.2, 0.05)]);
  return _raum(p, raum: _gang, hall: 0.22, nach: 0.7, ziel: 0.62);
}

/// Drückt die Spitzen weich zusammen: Der Körper trägt, nicht der erste Knacks.
void _saettige(Float64List p, double grad) {
  var hoechst = 1e-9;
  for (final x in p) {
    hoechst = math.max(hoechst, x.abs());
  }
  for (var i = 0; i < p.length; i++) {
    final x = p[i] / hoechst * grad * 1.6;
    p[i] = x / (1 + x.abs());
  }
}

/// Die Sicherung fliegt heraus: ein Schlag, ein Funkenregen, dann sinkt das
/// Brummen aller Geräte in sich zusammen.
Bus _knall(int v) {
  final z = KlangZufall(3150 + v);
  final p = Float64List(_n(2.3));
  _stoss(p, z, 0.002, 1.6, 0.006, [Filter.hoch(500)]);
  _stoss(p, z, 0.003, 1.5, 0.045, [Filter.tief(900)]);
  _koerper(p, z, 0.003, 0.9, const [(52, 1, 0.5), (83, 0.8, 0.34), (139, 0.5, 0.2), (610, 0.25, 0.08), (1340, 0.16, 0.06)]);
  for (var t = 0.03; t < 0.7; t += 0.008 + 0.05 * z.naechste()) {
    _korn(p, z, t, 0.5 * math.exp(-t / 0.22) * z.naechste(), 1800, 9000, 0.006);
  }
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, fall = math.exp(-math.max(0, s - 0.12) / 0.45);
    ph += zweiPi * 100 * (0.25 + 0.75 * fall) / musikRate;
    p[i] += 0.16 * weich(s / 0.02) * fall * (math.sin(ph) + 0.5 * math.sin(2 * ph) + 0.35 * math.sin(3 * ph) + 0.2 * math.sin(5 * ph));
  }
  _saettige(p, 2.6);
  return _raum(p, raum: Raum.gewoelbe, hall: 0.28, nach: 1.6, ziel: 0.85);
}

/// An der Theke: ein dumpfer Schlag, Poltern, dann springt der
/// Messingleuchter über den Steinboden und rollt aus.
Bus _scheppern(int v) {
  final z = KlangZufall(3170 + v);
  final p = Float64List(_n(3.1));
  _stoss(p, z, 0.003, 1.1, 0.014, [Filter.tief(420)]);
  _koerper(p, z, 0.003, 0.9, const [(66, 1, 0.22), (112, 0.8, 0.16), (190, 0.4, 0.1)]);
  for (final t in const [0.24, 0.37, 0.46]) {
    _stoss(p, z, t, 0.5, 0.01, [Filter.band(380, q: 0.6)]);
    _koerper(p, z, t, 0.45, const [(96, 1, 0.14), (174, 0.7, 0.1), (330, 0.5, 0.07), (720, 0.2, 0.04)], streu: 0.1);
  }
  // Der Leuchter springt: Die Abstände schrumpfen, zuletzt rasselt er.
  const messing = [(742.0, 0.8, 0.55), (1183.0, 0.7, 0.42), (1968.0, 0.6, 0.32), (2874.0, 0.5, 0.22), (4130.0, 0.35, 0.15), (5920.0, 0.2, 0.09)];
  var t = 0.58, d = 0.36, a = 1.0;
  while (t < 2.5 && a > 0.03) {
    _stoss(p, z, t, 0.35 * a, 0.0016, [Filter.hoch(1800)]);
    _koerper(p, z, t, 0.42 * a, messing, streu: 0.035);
    t += d;
    d = math.max(0.035, d * 0.80);
    a *= d > 0.05 ? 0.84 : 0.90;
  }
  _saettige(p, 1.8);
  return _raum(p, raum: Raum.gewoelbe, hall: 0.2, nach: 1.8, ziel: 0.8);
}

/// Das Licht geht wieder an: Der Hauptschalter rastet ein, Röhren flackern.
Bus _licht(int v) {
  final z = KlangZufall(3190 + v);
  final p = Float64List(_n(2.4));
  _stoss(p, z, 0.003, 0.9, 0.004, [Filter.band(1500, q: 0.6)]);
  _koerper(p, z, 0.003, 0.7, const [(148, 1, 0.09), (312, 0.8, 0.07), (690, 0.5, 0.05), (1520, 0.3, 0.03)]);
  for (final t in const [0.34, 0.47, 0.71, 0.92, 1.0]) {
    _korn(p, z, t, 0.35, 3000, 5200, 0.05);
    _stoss(p, z, t, 0.12, 0.012, [Filter.band(3600, q: 1.5)]);
  }
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    final an = s > 1.0 ? 1.0 : ((s > 0.34 && s < 0.40) || (s > 0.47 && s < 0.55) || (s > 0.71 && s < 0.84) ? 0.8 : 0.0);
    final h = an * 0.05 * weich((2.4 - s) / 1.0);
    p[i] += h * (math.sin(zweiPi * 100 * s) + 0.7 * math.sin(zweiPi * 200 * s + 0.5) + 0.4 * math.sin(zweiPi * 400 * s) + 0.25 * math.sin(zweiPi * 700 * s));
  }
  return _raum(p, raum: _gang, hall: 0.2, nach: 0.7, ziel: 0.6);
}

/// Es klopft an der Tür.
Bus _klopfen(int v) {
  final z = KlangZufall(3200 + v);
  final zeiten = v == 1 ? const [0.005, 0.235, 0.455] : const [0.005, 0.18, 0.62];
  final p = Float64List(_n(1.0));
  for (final t in zeiten) {
    final a = 0.8 + 0.2 * z.naechste();
    _stoss(p, z, t, a * 0.9, 0.0035, [Filter.tief(2300), Filter.hoch(110)]);
    _koerper(p, z, t, a * 0.7, const [(118, 1, 0.13), (204, 0.9, 0.11), (327, 0.6, 0.08), (486, 0.4, 0.06), (890, 0.2, 0.03)], streu: 0.02);
  }
  return _raum(p, raum: _gang, hall: 0.2, nach: 0.6, ziel: 0.75);
}

/// Ein einziger Schlag an den Fels, mit der eigenen Hand. Wer in Buchstaben
/// klopft, muss zählen können.
Bus _felsklopf(int v) {
  final z = KlangZufall(3230 + v), p = Float64List(_n(0.4));
  _stoss(p, z, 0.004, 0.8, 0.0028, [Filter.tief(3400), Filter.hoch(140)]);
  _koerper(p, z, 0.004, 0.8, const [(132, 1, 0.09), (262, 0.7, 0.07), (540, 0.6, 0.045), (1240, 0.4, 0.028), (2750, 0.2, 0.014)], streu: 0.02);
  return _raum(p, raum: _fels, hall: 0.22, nach: 0.9, ziel: 0.75);
}

/// Derselbe Schlag, von drüben: zwei Meter Stein nehmen alles weg, was hell war.
Bus _felsdrueben(int v) {
  final z = KlangZufall(3240 + v), p = Float64List(_n(0.5));
  _stoss(p, z, 0.004, 0.9, 0.006, [Filter.tief(620), Filter.hoch(70)]);
  _koerper(p, z, 0.004, 0.9, const [(104, 1, 0.14), (196, 0.8, 0.11), (330, 0.5, 0.07), (560, 0.2, 0.04)], streu: 0.02);
  return _raum(p, raum: _fels, hall: 0.6, nach: 1.3, ziel: 0.75);
}

/// Donner: 1 schlägt nah ein, 2 rollt, 3 grollt in der Ferne.
Bus _donnerschlag(int v) {
  final z = KlangZufall(3300 + v);
  final dauer = [6.5, 7.5, 7.0][v - 1];
  final b = Bus(_n(dauer), ring: false);
  if (v < 3) {
    // Der Blitzkanal reißt auf: gestaffelte Schläge, jede Seite für sich.
    final p = Probe.neu(1.6);
    for (final x in [p.l, p.r]) {
      var t = v == 1 ? 0.004 : 0.12;
      for (var k = 0; k < (v == 1 ? 16 : 9) && t < 1.2; k++) {
        final a = (v == 1 ? 1.0 : 0.4) * math.exp(-t * 2.6) * (0.5 + 0.5 * z.naechste());
        _stoss(x, z, t, a, 0.02 + 0.05 * z.naechste(), [Filter.tief(v == 1 ? 3800 - 2400 * math.min(1, t) : 1100), Filter.hoch(70)], an: 0.002);
        t += 0.015 + 0.09 * z.naechste();
      }
    }
    b.mische(p, 0, g: v == 1 ? 1.3 : 0.8);
  }
  if (v == 1) {
    // Unter dem Reißen gleich der tiefe Druck.
    final druck = Probe.neu(3);
    for (final x in [druck.l, druck.r]) {
      _stoss(x, z, 0.03, 5, 0.34, [Filter.tief(210), Filter.tief(420), Filter.hoch(32)], an: 0.05, rosa: true);
    }
    b.mische(druck, 0);
  }
  b.mische(donnerGrollen(z, dauer - 0.1, fern: [0.7, 1.0, 1.9][v - 1]), 0, g: [0.5, 0.9, 1.3][v - 1]);
  b.addiere(Raum.neu(2.6, vor: 0.05, dumpf: 0.8, samen: 913).hall(b), 0.25);
  return _fertig(b, 0.85, aus: 1.6);
}

/// Würfel: aus der Hand auf das Holz, springt, kippelt, liegt.
Bus _wuerfel(int v) {
  final z = KlangZufall(3400 + v);
  final p = Float64List(_n(1.1));
  const kunststoff = [(2650.0, 0.6, 0.014), (3780.0, 0.5, 0.011), (5200.0, 0.3, 0.008)];
  const brett = [(182.0, 0.8, 0.06), (311.0, 0.7, 0.05), (540.0, 0.5, 0.035), (980.0, 0.3, 0.022)];
  void auf(double t, double a) {
    _stoss(p, z, t, a * 0.7, 0.0013, [Filter.hoch(1100), Filter.tief(9000)]);
    _koerper(p, z, t, a * 0.4, kunststoff, streu: 0.12);
    _koerper(p, z, t, a * 0.5, brett, streu: 0.05);
  }

  var t = 0.004, d = 0.15 + 0.05 * z.naechste(), a = 1.0;
  while (d > 0.02 && t < 0.72) {
    auf(t, a);
    // Er trifft oft mit zwei Kanten kurz hintereinander auf.
    if (z.naechste() < 0.6) auf(t + 0.006 + 0.012 * z.naechste(), a * 0.45);
    t += d * (0.8 + 0.4 * z.naechste());
    d *= 0.72;
    a *= 0.76;
  }
  // Auskippeln.
  for (var k = 0; k < 5; k++) {
    auf(t, 0.13 * (1 - k / 6));
    t += 0.028 - 0.003 * k;
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.14, ziel: 0.78);
}

/// Ein Streichholz: Reiben, Zischen, die Flamme beruhigt sich.
Bus _streichholz(int v) {
  final z = KlangZufall(3500 + v);
  const dauer = 1.7;
  final p = Float64List(_n(dauer));
  final reib = Filter.band(3600, q: 0.9), flamme = Filter.band(1600, q: 0.6), zisch = Filter.hoch(3500);
  final w = Wanderer(z, 30), w2 = Wanderer(z, 9);
  final rosa = RosaRauschen(z);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    final x = z.rauschen();
    var y = 0.0;
    if (t < 0.2) y += reib.schritt(x * (z.naechste() < 0.05 ? 2.5 : 1)) * math.sin(math.pi * math.pow(t / 0.2, 0.7)) * 0.7;
    if (t > 0.15) {
      final u = t - 0.15;
      final h = weich(u / 0.05);
      y += zisch.schritt(x) * h * math.exp(-u / 0.16) * 0.55;
      y += flamme.schritt(rosa.schritt()) * h * (0.35 + 1.2 * math.exp(-u / 0.25)) * (0.8 + 0.3 * w.schritt() + 0.2 * w2.schritt()) * (1 - weich((u - 0.9) / 0.6)) * 1.1;
    }
    p[i] += y;
  }
  for (var k = 0; k < 26; k++) {
    _korn(p, z, 0.17 + 0.8 * math.pow(z.naechste(), 1.8), 0.22 * math.pow(z.naechste(), 2), 1500, 6000, 0.006);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.1, ziel: 0.55);
}

/// Taschenuhr: Fassung 1 tickt, Fassung 2 tackt.
Bus _ticken(int v) {
  final z = KlangZufall(3900 + v);
  final p = Float64List(_n(0.16));
  final um = v == 1 ? 1.0 : 0.84;
  _Moden werk(double a) => [(2350 * um, 0.5 * a, 0.022), (3900 * um, 0.4 * a, 0.014), (6100 * um, 0.18 * a, 0.008), (820 * um, 0.3 * a, 0.03)];
  // Anker und Hemmrad treffen kurz hintereinander.
  _stoss(p, z, 0.001, 0.5, 0.0008, [Filter.hoch(1800)]);
  _koerper(p, z, 0.001, 0.5, werk(1), streu: 0.01);
  _koerper(p, z, 0.012, 0.3, werk(0.7), streu: 0.01);
  return _raum(p, raum: Raum.zimmer, hall: 0.12, nach: 0.2, ziel: 0.5);
}

/// Die Zeit ist um: Der Klöppel schnarrt zwischen zwei kleinen Glocken und
/// läuft aus, während die Feder nachlässt.
Bus _wecker(int v) {
  final z = KlangZufall(3950 + v);
  final p = Float64List(_n(2.3));
  _Moden schale(double f) => [(f, 0.5, 0.6), (f * 1.008, 0.3, 0.5), (f * 2.42, 0.35, 0.32), (f * 4.1, 0.2, 0.18), (f * 6.2, 0.1, 0.1)];
  final a = schale(1780), c = schale(2110);
  var t = 0.01;
  for (var k = 0; t < 1.5; k++) {
    final kraft = 0.24 * (1 - 0.6 * weich((t - 0.7) / 0.8));
    _koerper(p, z, t, kraft, k.isEven ? a : c, streu: 0.0006);
    _stoss(p, z, t, 0.35 * kraft, 0.001, [Filter.hoch(2500)]);
    t += 1 / (27 - 13 * weich((t - 0.6) / 0.9));
  }
  return _raum(p, raum: Raum.zimmer, hall: 0.2, nach: 0.5, ziel: 0.55);
}

/// Altes Tischtelefon: Der Klöppel springt zwischen zwei Schalen.
Bus _telefon(int v) {
  final z = KlangZufall(3600 + v);
  final p = Float64List(_n(2.2));
  _Moden schale(double f) => [(f, 0.5, 0.9), (f * 1.006, 0.25, 0.8), (f * 2.31, 0.4, 0.55), (f * 3.94, 0.25, 0.3), (f * 5.8, 0.12, 0.16)];
  final a = schale(1010), c = schale(1275);
  var t = 0.01;
  for (var k = 0; t < 1.25; k++) {
    _koerper(p, z, t, 0.22, k.isEven ? a : c, streu: 0.0004);
    _stoss(p, z, t, 0.1, 0.001, [Filter.hoch(2500)]);
    t += 1 / 46;
  }
  _koerper(p, z, 0.01, 0.2, const [(240, 1, 0.08), (430, 0.6, 0.05)]);
  return _raum(p, raum: Raum.zimmer, hall: 0.22, nach: 0.5, ziel: 0.55);
}

/// Plattenkamera: Verschluss auf, zu, und das Blitzlicht verpufft.
Bus _foto(int v) {
  final z = KlangZufall(3700 + v);
  final p = Float64List(_n(0.9));
  const blech = [(1250.0, 0.6, 0.03), (2140.0, 0.5, 0.028), (3600.0, 0.35, 0.02), (5300.0, 0.18, 0.012)];
  _stoss(p, z, 0.002, 0.8, 0.0014, [Filter.hoch(900)]);
  _koerper(p, z, 0.002, 0.4, blech);
  // Blitz: weicher Knall und verglimmendes Zischen.
  _stoss(p, z, 0.008, 1.2, 0.022, [Filter.tief(1300), Filter.hoch(80)], an: 0.002);
  _stoss(p, z, 0.012, 0.18, 0.11, [Filter.hoch(3800)], an: 0.008);
  _stoss(p, z, 0.085, 0.65, 0.0014, [Filter.hoch(700)]);
  _koerper(p, z, 0.085, 0.35, blech, streu: 0.05);
  _koerper(p, z, 0.085, 0.3, const [(170, 1, 0.05), (340, 0.6, 0.04)]);
  return _raum(p, raum: Raum.zimmer, hall: 0.14, nach: 0.3, ziel: 0.7);
}

/// Diaprojektor: Der Schieber zieht das Bild aus dem Magazin, das nächste
/// fällt in den Schacht; dazu das Gebläse.
Bus _dia(int v) {
  final z = KlangZufall(3800 + v);
  final p = Float64List(_n(1.0));
  const blech = [(540.0, 0.6, 0.05), (1130.0, 0.5, 0.045), (1870.0, 0.4, 0.035), (3050.0, 0.25, 0.025)];
  const gehaeuse = [(128.0, 1.0, 0.08), (246.0, 0.7, 0.06), (390.0, 0.4, 0.045)];
  void klack(double t, double a) {
    _stoss(p, z, t, a * 0.7, 0.002, [Filter.hoch(500), Filter.tief(7000)]);
    _koerper(p, z, t, a * 0.35, blech, streu: 0.06);
    _koerper(p, z, t, a * 0.5, gehaeuse, streu: 0.03);
  }

  klack(0.004, 0.6);
  // Der Schieber gleitet hinaus und zurück.
  _angel(p, z, 0.03, 0.13, 0.05, 90, 210, const [(820, 1, 0.012), (1740, 0.7, 0.01)]);
  _stoss(p, z, 0.03, 0.12, 0.05, [Filter.band(2300, q: 0.8)], an: 0.04);
  klack(0.2 + 0.015 * z.naechste(), 0.55);
  _stoss(p, z, 0.23, 0.1, 0.05, [Filter.band(1900, q: 0.8)], an: 0.04);
  klack(0.375 + 0.02 * z.naechste(), 1);
  klack(0.395 + 0.02 * z.naechste(), 0.35);
  final wind = Filter.band(420, q: 0.6), rosa = RosaRauschen(z);
  for (var i = 0; i < p.length; i++) {
    final x = i / p.length;
    p[i] += wind.schritt(rosa.schritt()) * 0.09 * weich(x / 0.15) * weich((1 - x) / 0.5);
  }
  return _raum(p, raum: Raum.zimmer, hall: 0.12, nach: 0.25, ziel: 0.7);
}

/// Die Nadel setzt auf: ein weicher Stoß im Tonarm, dann knistert die leere
/// Rille, bis die Musik beginnt.
Bus _nadel(int v) {
  final z = KlangZufall(3850 + v);
  final p = Float64List(_n(2.4));
  _koerper(p, z, 0.01, 0.16, const [(74, 1, 0.16), (131, 0.6, 0.1), (212, 0.3, 0.07)], streu: 0.05);
  _stoss(p, z, 0.01, 0.2, 0.006, [Filter.band(1500, q: 0.7)]);
  _koerper(p, z, 0.16 + 0.03 * z.naechste(), 0.07, const [(88, 1, 0.12), (160, 0.5, 0.08)], streu: 0.05);
  // Staub in der Rille: dicht nach dem Aufsetzen, dann einzelne Knackser.
  var t = 0.05;
  while (t < 2.2) {
    _stoss(p, z, t, 0.05 + 0.4 * math.pow(z.naechste(), 4), 0.0005, [Filter.band(2200 + 2600 * z.naechste(), q: 0.9)]);
    t += 0.008 + 0.11 * z.naechste() * (0.5 + t);
  }
  final rille = Filter.band(3200, q: 0.5), rumpeln = Filter.tief(90), rosa = RosaRauschen(z);
  for (var i = 0; i < p.length; i++) {
    final x = i / p.length, r = rosa.schritt();
    p[i] += (rille.schritt(r) * 0.05 + rumpeln.schritt(r) * 0.12) * weich(x / 0.04) * weich((1 - x) / 0.6);
  }
  return _raum(p, raum: Raum.zimmer, hall: 0.06, nach: 0.2, ziel: 0.7);
}

// --- Würfelproben -------------------------------------------------------------------------

/// Geschafft: Harfe und Vibraphon laufen nach oben in den hellen Akkord.
Bus _erfolg(int v) {
  final p = Partitur(tempo: 132, zaehler: 4, takte: 1, raum: Raum.saal, ring: false, nachklang: 1.6, samen: 4101);
  p.stimme('harfe', klang: harfe, pegel: -21, hall: 0.3, lage: -0.15, locker: 0.002).spiele('D4:.25 F#4:.25 A4:.25 C#5:.25 E5:3 |', v: 0.65);
  p.stimme('vibraphon', klang: vibraphon, pegel: -23, hall: 0.35, lage: 0.15).spiele('r:1 F#4+C#5+E5:3 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -26, hall: 0.1).spiele('r:1 D2:3 |', v: 0.6);
  return _fertig(p.mischen(ziel: -18)['basis']!, 0.6, aus: 1);
}

/// Pech gehabt: Klarinette und Kontrabass rutschen einen Halbton zu tief.
Bus _pech(int v) {
  final p = Partitur(tempo: 104, zaehler: 4, takte: 1, raum: Raum.saal, ring: false, nachklang: 1.3, samen: 4102);
  p.stimme('klarinette', linie: LinienArt.klarinette, pegel: -20, hall: 0.3, lage: 0.12).spiele('F4:.5 E4:.5 Eb4:.5 G#3:2 r:.5 |', v: 0.55);
  p.stimme('bass', klang: kontrabass, pegel: -23, hall: 0.12, lage: -0.1).spiele('D2:1.5 Ab1:2.5 |', v: 0.7);
  p.stimme('pizz', klang: pizzicato, pegel: -27, hall: 0.25, lage: -0.2).spiele('r:1.5 F3+B3+D4:2.5 |', v: 0.5);
  return _fertig(p.mischen(ziel: -18)['basis']!, 0.55, aus: 0.9);
}
