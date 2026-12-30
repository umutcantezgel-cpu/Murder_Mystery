import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';
import 'grund.dart';
import 'instrumente.dart';
import 'menge.dart';
import 'pult.dart';
import 'stuecke/altstadt.dart' show iljasGeige;

part 'burg.dart';
part 'dampfer.dart';
part 'freibad.dart';
part 'fruehling.dart';
part 'gipfel.dart';
part 'haus.dart';
part 'orte.dart';
part 'herbst.dart';
part 'martin.dart';
part 'palazzo.dart';
part 'schokohaus.dart';
part 'schokolade.dart';
part 'schule.dart';
part 'see.dart';
part 'stadt.dart';
part 'theater.dart';
part 'winter.dart';

/// Atmosphären der Akten: nahtlose Stereo-Schleifen, lang genug, dass sich
/// kein Muster einprägt (Dateiname ohne Endung → Erzeuger).
final Map<String, Bus Function()> stereoAtmosphaeren = {
  'atmo_buero': atmoBuero,
  'atmo_keller': atmoKellerStereo,
  'atmo_wind': atmoWindStereo,
  'atmo_regen': atmoRegenStereo,
  'atmo_salon': atmoSalon,
  'atmo_zug': atmoZugStereo,
  'atmo_neon': atmoNeonStereo,
  'atmo_studio': atmoStudio,
  'atmo_garten': atmoGarten,
  'atmo_wueste': atmoWueste,
  'atmo_schokolade': atmoSchokolade,
  'atmo_palazzo': atmoPalazzo,
  'atmo_kanal': atmoKanal,
  'atmo_hochwasser': atmoHochwasser,
  'atmo_kanaltag': atmoKanaltag,
  'atmo_palazzotag': atmoPalazzotag,
  'atmo_schokotag': atmoSchokotag,
  'atmo_schokonacht': atmoSchokonacht,
  'atmo_schokonebel': atmoSchokonebel,
  'atmo_schokofrueh': atmoSchokofrueh,
  'atmo_schokokalt': atmoSchokokalt,
  'atmo_russfenster': atmoRussfenster,
  'atmo_morgen': atmoMorgen,
  'atmo_moor': atmoMoor,
  'atmo_schnee': atmoSchnee,
  'atmo_gefaengnis': atmoGefaengnis,
  'atmo_grabung': atmoGrabung,
  'atmo_grab': atmoGrab,
  'atmo_bahnsteig': atmoBahnsteig,
  'atmo_schneezug': atmoSchneezug,
  // Fünf vor eins, zum zweiten Mal: kein Licht, keine Heizung, und alle halten die Luft an.
  'atmo_zugdunkel': () => atmoSchneezug(dunkel: true),
  'atmo_regie': atmoRegie,
  'atmo_pool': atmoPool,
  'atmo_hurrikan': atmoHurrikan,
  'atmo_auge': atmoAuge,
  'atmo_wagen': atmoWagen,
  'atmo_nachsturm': atmoNachsturm,
  'atmo_sonntag': atmoSonntag,
  'atmo_sandsturm': atmoSandsturm,
  'atmo_kairo': atmoKairo,
  'atmo_gartenfest': atmoGartenfest,
  'atmo_gartennacht': atmoGartennacht,
  'atmo_gartenfrueh': atmoGartenfrueh,
  'atmo_museum': atmoMuseum,
  'atmo_bahnhof': atmoBahnhof,
  'atmo_sendepause': atmoSendepause,
  'atmo_probe': atmoProbe,
  'atmo_depot': atmoDepot,
  'atmo_paris': atmoParis,
  'atmo_parisabend': () => atmoParis(abend: true),
  'atmo_passage': atmoPassage,
  'atmo_cafe': atmoCafe,
  'atmo_tauwetter': atmoTauwetter,
  'atmo_blech': atmoBlech,
  'atmo_spiegel': atmoSpiegel,
  // Die Birnen sind herausgedreht.
  'atmo_dunkelmaske': () => atmoSpiegel(dunkel: true),
  'atmo_lautlos': atmoLautlos,
  // Die freie Altstadt
  'atmo_altstadt': atmoAltstadt,
  'atmo_altstadt_abend': () => atmoAltstadt(abend: true),
  'atmo_altstadt_regen': () => atmoAltstadt(regen: true),
  'atmo_altstadt_schnee': () => atmoAltstadt(schnee: true),
  'atmo_lichterfest': atmoLichterfest,
  'atmo_buchladen': atmoBuchladen,
  // Heiligabend und das Haus am Hang
  'atmo_haus': atmoHaus,
  'atmo_hanghaus': atmoHanghaus,
  // Die Kammerspiele am Markt
  'atmo_saal': atmoSaal,
  'atmo_saalstill': atmoSaalstill,
  'atmo_leerbuehne': atmoLeerbuehne,
  // Silvester auf der Tannenhöhe
  'atmo_tannenhoehe': atmoTannenhoehe,
  'atmo_hundert': atmoHundert,
  'atmo_rotlicht': atmoRotlicht,
  'atmo_mast': atmoMast,
  'atmo_neujahr': atmoNeujahr,
  'atmo_hundertschlafen': atmoHundertschlafen,
  'atmo_neujahrsmorgen': atmoNeujahrsmorgen,
  'atmo_brueckenstrasse': atmoBrueckenstrasse,
  'atmo_taustube': atmoTaustube,
  'atmo_hafen': atmoHafen,
  'atmo_hafenebbe': atmoHafenebbe,
  'atmo_hafenabend': atmoHafenabend,
  'atmo_unterdeck': atmoUnterDeck,
  'atmo_burgjuni': atmoBurgjuni,
  'atmo_burgnacht': atmoBurgnacht,
  'atmo_stollen': atmoStollen,
  'atmo_freibad': atmoFreibad,
  'atmo_freibadstill': atmoFreibadstill,
  'atmo_freibadabend': atmoFreibadabend,
  'atmo_see': atmoSee,
  'atmo_seestill': atmoSeestill,
  'atmo_seefrueh': atmoSeefrueh,
  'atmo_pensionsgarten': atmoPensionsgarten,
  'atmo_schiffsbauch': atmoSchiffsbauch,
  'atmo_pension': atmoPension,
  'atmo_schule': atmoSchule,
  'atmo_schulhof': atmoSchulhof,
  'atmo_klasse': atmoKlasse,
  'atmo_turnhalle': atmoTurnhalle,
  'atmo_sternwarte': atmoSternwarte,
  'atmo_sternnacht': atmoSternnacht,
  'atmo_museumtag': atmoMuseumtag,
  'atmo_saalvier': atmoSaalvier,
  'atmo_herbsthof': atmoHerbsthof,
  'atmo_martinshaus': atmoMartinshaus,
  'atmo_rohrgang': atmoRohrgang,
  'atmo_schneemorgen': atmoSchneemorgen,
  'atmo_hafenwinter': atmoHafenwinter,
  'atmo_hafennacht': atmoHafennacht,
  'atmo_speichernacht': atmoSpeichernacht,
  'atmo_laengsseits': atmoLaengsseits,
  'atmo_dampfer': atmoDampfer,
  'atmo_dampfersaal': atmoDampfersaal,
  'atmo_dampfersturm': () => atmoDampfersaal(sturm: true),
  'atmo_dampfernebel': () => atmoDampfersaal(nebel: true),
  'atmo_omakueche': atmoOmakueche,
  'atmo_schlafhaus': atmoSchlafhaus,
};

/// Zufallskurve in [0, 1], deren Ende an den Anfang anschließt.
class RingKurve {
  RingKurve(KlangZufall z, this.n, int punkte) : _p = Float64List(punkte) {
    for (var i = 0; i < punkte; i++) {
      _p[i] = z.naechste();
    }
  }
  final int n;
  final Float64List _p;
  double bei(int i) {
    final x = (i % n) / n * _p.length;
    final k = x.floor(), t = x - k;
    final a = _p[k % _p.length], b = _p[(k + 1) % _p.length];
    return a + (b - a) * (t * t * (3 - 2 * t));
  }
}

int _n(double s) => (s * musikRate).round();

/// Rauschbett mit eigenem Rauschen je Kanal; [gleich] mischt Gemeinsames zu.
Bus _bett(int n, KlangZufall z, List<Filter Function()> kette, {double gleich = 0.3, bool rosa = true, double Function(int i)? huelle}) {
  final b = Bus(n);
  final a = RosaRauschen(z), c = RosaRauschen(z), m = RosaRauschen(z);
  double q(RosaRauschen r) => rosa ? r.schritt() : z.rauschen() * 0.5;
  for (var i = 0; i < n; i++) {
    final g = q(m) * gleich;
    b.l[i] = q(a) * (1 - gleich) + g;
    b.r[i] = q(c) * (1 - gleich) + g;
  }
  b.filtere(kette);
  if (huelle != null) {
    for (var i = 0; i < n; i++) {
      final h = huelle(i);
      b.l[i] *= h;
      b.r[i] *= h;
    }
  }
  return b;
}

/// Regentropfen: viele winzige, gedämpfte Schwingungen, wenige laute.
void _tropfen(Bus b, KlangZufall z, {required double jeSekunde, required double fMin, required double fMax, required double staerke, double t60 = 0.03, double haerte = 3}) {
  final zahl = (b.n / musikRate * jeSekunde).round();
  final puffer = Float64List(_n(t60 * 1.6));
  for (var k = 0; k < zahl; k++) {
    puffer.fillRange(0, puffer.length, 0);
    final a = staerke * math.pow(z.naechste(), haerte);
    if (a < staerke * 0.004) continue;
    final f = fMin * math.pow(fMax / fMin, z.naechste());
    mode(puffer, f, a.toDouble(), t60 * (0.4 + 0.8 * z.naechste()), phase: 6.28 * z.naechste());
    for (var i = 0; i < 12; i++) {
      puffer[i] *= i / 12;
    }
    b.mische(Probe.mono(puffer), (z.naechste() * b.n).floor(), lage: z.rauschen());
  }
}

/// Ferner Donner: Grollen in mehreren Schüben, je Kanal etwas anders.
Probe donnerGrollen(KlangZufall z, double dauer, {double fern = 1}) {
  final p = Probe.neu(dauer);
  final schuebe = [for (var i = 0; i < 6; i++) (z.naechste() * dauer * 0.5, 0.4 + 0.6 * z.naechste(), 0.35 + 0.7 * z.naechste())];
  for (final x in [p.l, p.r]) {
    final f1 = Filter.tief(170 + 90 / fern, q: 0.5), f2 = Filter.tief(520 / fern + 120, q: 0.5), hp = Filter.hoch(42);
    final rosa = RosaRauschen(z);
    final knurr = Wanderer(z, 14);
    for (var i = 0; i < x.length; i++) {
      final t = i / musikRate;
      var h = 0.0;
      for (final (ab, a, tau) in schuebe) {
        if (t > ab) h += a * weich((t - ab) / 0.12) * math.exp(-(t - ab) / tau);
      }
      x[i] = hp.schritt(f2.schritt(f1.schritt(rosa.schritt()))) * h * (0.75 + 0.25 * knurr.schritt()) * 5;
    }
  }
  kanten(p, ein: 0.05, aus: 0.8);
  return p;
}

/// Wassertropfen in eine Pfütze: kurzer Knack, dann die steigende Luftblase.
Probe _pfuetze(KlangZufall z) {
  final p = Float64List(_n(0.16));
  final f0 = 620 + 900 * z.naechste(), st = 1.5 + 2.2 * z.naechste();
  var ph = 0.0;
  final ab = _n(0.012);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    if (i < 60) p[i] += z.rauschen() * 0.18 * (1 - i / 60);
    if (i > ab) {
      final u = t - 0.012;
      ph += f0 * (1 + st * u * 6) / musikRate;
      p[i] += math.sin(zweiPi * ph) * math.exp(-u / 0.022) * 0.7;
    }
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0005, aus: 0.02);
  return q;
}

/// Knarrendes Holz: Haftgleiten, das eine Resonanz anstößt.
Probe _knarren(KlangZufall z, double dauer, double f) {
  final p = Float64List(_n(dauer + 0.2));
  var naechster = 0.0;
  while (naechster < dauer) {
    final x = naechster / dauer;
    final a = math.sin(math.pi * x) * (0.5 + 0.5 * z.naechste());
    final ab = _n(naechster);
    mode(p, f * (1 + 0.1 * x), 0.35 * a, 0.05, ab: ab);
    mode(p, f * 2.7, 0.18 * a, 0.03, ab: ab);
    mode(p, f * 5.1, 0.07 * a, 0.015, ab: ab);
    naechster += 0.012 + 0.03 * z.naechste() * (1.4 - x);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.004, aus: 0.05);
  return q;
}

/// Vorbeifahrendes Auto auf nasser Straße, mit wandernder Seite und Doppler.
void _auto(Bus b, KlangZufall z, double mitte, {double tempo = 1, double laut = 1}) {
  final n = _n(9);
  final p = Probe.neu(9);
  final reifen = [Filter.band(900, q: 0.5), Filter.band(940, q: 0.5)];
  final motor = Schwinger(z.naechste()), tp = Filter.tief(240);
  final von = z.naechste() < 0.5 ? -1.0 : 1.0;
  for (var i = 0; i < n; i++) {
    final u = (i / musikRate - 4.5) * tempo;
    final d = math.sqrt(0.35 + u * u);
    final g = 0.6 / (d * d + 0.25);
    final v = -u / d;
    if (i & 63 == 0) {
      for (final f in reifen) {
        f.stimme(Filter.band(820 * (1 + 0.16 * v), q: 0.5));
      }
    }
    final lage = klemme(0.5 + 0.45 * von * u / 1.6, 0.03, 0.97);
    final m = tp.schritt(motor.saege(58 * (1 + 0.07 * v))) * 0.25;
    p.l[i] = (reifen[0].schritt(z.rauschen()) + m) * g * math.cos(lage * math.pi / 2);
    p.r[i] = (reifen[1].schritt(z.rauschen()) + m) * g * math.sin(lage * math.pi / 2);
  }
  kanten(p, ein: 0.6, aus: 0.8);
  b.mische(p, _n(mitte - 4.5), g: laut);
}

Bus _fertig(Bus b, double lufs) => b..pegele(lufs, decke: 0.8);

/// Regen am Herrenhaus: dichter Schauer, Traufe, zwei ferne Donner.
Bus atmoRegenStereo() {
  final n = _n(36), z = KlangZufall(1221);
  final dichte = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.hoch(420), () => Filter.tief(9000), () => Filter.glocke(2600, 2, q: 0.6)], gleich: 0.15, huelle: (i) => 0.24 * (0.75 + 0.35 * dichte.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.tief(300), () => Filter.hoch(50)], gleich: 0.4, huelle: (i) => 0.16));
  _tropfen(b, z, jeSekunde: 420, fMin: 1500, fMax: 8200, staerke: 0.17, t60: 0.012, haerte: 5);
  _tropfen(b, z, jeSekunde: 26, fMin: 700, fMax: 2600, staerke: 0.14, t60: 0.03, haerte: 3);
  final traufe = Bus(n);
  for (var t = 0.0; t < 35.8; t += 0.42 + 0.5 * z.naechste()) {
    traufe.mische(_pfuetze(z), _n(t), g: 0.10 + 0.12 * z.naechste(), lage: 0.55 + 0.1 * z.rauschen());
  }
  b.addiere(traufe);
  final fern = Bus(n)
    ..mische(donnerGrollen(z, 7), _n(5.5), g: 0.17, lage: -0.35)
    ..mische(donnerGrollen(z, 8, fern: 1.6), _n(22), g: 0.2, lage: 0.4);
  b.addiere(fern);
  final h = Raum.saal().hall(traufe..addiere(fern, 0.5));
  b.addiere(h, 0.35);
  return _fertig(b, -27);
}

/// Fernsehstudio nach dem Abbruch: Die Scheinwerfer knacken beim Abkühlen, ein
/// Bildschirm brummt vor sich hin, und Eisregen prasselt in Böen ans Fenster.
Bus atmoStudio() {
  final n = _n(37), z = KlangZufall(1281);
  final boe = RingKurve(z, n, 8), wind = RingKurve(z, n, 5);
  // Lüftung und leere Halle.
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(55), () => Filter.glocke(190, 3, q: 1.4)], gleich: 0.35, huelle: (i) => 0.21 * (0.8 + 0.3 * wind.bei(i)));
  // Netzbrummen: ganze Schwingungen je Schleife, damit der Ring schließt.
  for (final (f, a, lage) in const [(50.0, 0.020, 0.0), (100.0, 0.018, 0.4), (200.0, 0.008, 0.45), (300.0, 0.006, 0.5), (500.0, 0.003, 0.5)]) {
    final w = zweiPi * (f * n / musikRate).round() / n;
    for (var i = 0; i < n; i++) {
      final x = a * math.sin(w * i);
      b.l[i] += x * (1 - lage);
      b.r[i] += x * (1 + lage);
    }
  }
  // Eiskörner an der Scheibe, dichter in den Böen.
  final eis = Bus(n);
  for (var t = 0.0; t < 37; t += 0.0016 + 0.02 * math.pow(z.naechste(), 1.6)) {
    final d = boe.bei(_n(t));
    if (z.naechste() > 0.12 + d * d) continue;
    final p = Float64List(_n(0.02));
    final a = math.min(0.42, math.pow(z.naechste(), 3)) * (0.35 + 0.65 * d);
    mode(p, 2200 + 5200 * z.naechste(), 0.5 * a, 0.007, phase: 6.28 * z.naechste());
    mode(p, 640 + 300 * z.naechste(), 0.12 * a, 0.012);
    for (var i = 0; i < 20; i++) {
      p[i] *= i / 20;
    }
    eis.mische(Probe.mono(p), _n(t), g: 1.5, lage: -0.55 + 0.5 * z.rauschen());
  }
  b.addiere(eis);
  // Scheinwerfer: Blech zieht sich zusammen, erst rasch, dann seltener.
  final blech = Bus(n);
  for (final (ab, f0, lage) in const [(1.5, 1180.0, 0.5), (9.0, 1540.0, -0.1), (16.5, 1010.0, 0.7), (23.0, 1370.0, 0.2), (30.5, 1690.0, -0.45)]) {
    var t = ab, d = 0.22;
    for (var k = 0; k < 9; k++) {
      final p = Float64List(_n(0.25));
      final a = 0.4 + 0.6 * z.naechste();
      for (final (r, st, t60) in const [(1.0, 0.5, 0.09), (1.83, 0.4, 0.07), (2.94, 0.3, 0.05), (4.4, 0.16, 0.03)]) {
        mode(p, f0 * r * (1 + 0.02 * z.rauschen()), st * a, t60);
      }
      for (var i = 0; i < 60; i++) {
        p[i] += z.rauschen() * 0.5 * a * math.exp(-i / 14);
      }
      kanten(Probe.mono(p), ein: 0.0002, aus: 0.02);
      blech.mische(Probe.mono(p), _n(t), g: 0.055, lage: lage);
      t += d * (0.6 + 0.9 * z.naechste());
      d *= 1.32;
    }
  }
  b.addiere(blech);
  b.addiere(Raum.saal().hall(blech..addiere(eis, 0.25)), 0.5);
  return _fertig(b, -28.5);
}

/// Kleingarten in der Gewitternacht: Regen auf dem Glasdach des Gewächshauses,
/// eine tropfende Rinne, zwei Grillen unter der Bank und fernes Grollen.
Bus atmoGarten() {
  final n = _n(38), z = KlangZufall(1301);
  final schauer = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(2600), () => Filter.hoch(260), () => Filter.glocke(900, -4, q: 0.8)], gleich: 0.2, huelle: (i) => 0.16 * (0.55 + 0.7 * schauer.bei(i)));
  // Glasscheiben klingen kurz und hell, Blätter dumpf.
  final glas = Bus(n);
  _tropfen(glas, z, jeSekunde: 130, fMin: 1500, fMax: 4200, staerke: 0.20, t60: 0.045, haerte: 3.4);
  _tropfen(glas, z, jeSekunde: 60, fMin: 420, fMax: 1100, staerke: 0.16, t60: 0.03, haerte: 2.6);
  for (var i = 0; i < n; i++) {
    final h = 0.45 + 0.8 * schauer.bei(i);
    glas.l[i] *= h;
    glas.r[i] *= h;
  }
  b.addiere(glas);
  // Die Rinne tropft in die Regentonne: ein kleiner Ton, der nach oben rutscht.
  final rinne = Bus(n);
  for (var t = 0.7; t < 37.4; t += 1.15 + 0.5 * z.naechste()) {
    final p = Float64List(_n(0.16));
    final f0 = 520 + 260 * z.naechste(), a = 0.5 + 0.5 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      ph += zweiPi * f0 * (1 + 2.6 * s) / musikRate;
      p[i] = a * math.sin(ph) * math.exp(-s / 0.028) * math.min(1, i / 60);
    }
    rinne.mische(Probe.mono(p), _n(t), g: 0.085, lage: 0.55);
  }
  b.addiere(rinne);
  // Grillen: Dreierzirpen, jede in ihrer Tonhöhe und ihrem Takt.
  for (final (f, takt, lage, g) in const [(4350.0, 0.62, -0.7, 0.020), (4720.0, 0.76, 0.65, 0.014)]) {
    final mal = (38 / takt).round();
    final mut = RingKurve(z, n, 9);
    for (var k = 0; k < mal; k++) {
      final ab = k * n ~/ mal, m = mut.bei(ab);
      if (m < 0.3) continue;
      final p = Float64List(_n(0.15));
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate, h = math.sin(math.pi * klemme((s % 0.05) / 0.034, 0, 1));
        p[i] = h * h * math.sin(zweiPi * f * s);
      }
      b.mische(Probe.mono(p), ab, g: g * (m - 0.2), lage: lage);
    }
  }
  b.mische(donnerGrollen(z, 7, fern: 1.5), _n(9), g: 0.14, lage: -0.3);
  b.mische(donnerGrollen(z, 8, fern: 2), _n(26), g: 0.12, lage: 0.35);
  b.addiere(Raum.saal().hall(rinne..addiere(glas, 0.2)), 0.35);
  return _fertig(b, -28);
}

/// Ein Ton des Rotkehlchens: gleitet von [f0] nach [f1], auf Wunsch getrillert.
Probe _pfiff(double dauer, double f0, double f1, {double triller = 0, double hub = 0, double a = 1}) {
  final p = Float64List(_n(dauer));
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, s = i / musikRate;
    final f = f0 * math.pow(f1 / f0, u) * (1 + hub * math.sin(zweiPi * triller * s));
    ph += zweiPi * f / musikRate;
    p[i] = a * math.pow(math.sin(math.pi * u), 0.7) * (math.sin(ph) + 0.06 * math.sin(2 * ph));
  }
  return Probe.mono(p);
}

/// Der Ruf einer Dohle: kurz, hell, im Fallen rau.
Probe _dohle(KlangZufall z) {
  final p = Float64List(_n(0.17 + 0.05 * z.naechste()));
  final f0 = 1050 + 180 * z.naechste();
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    final f = f0 * (1 + 0.35 * math.sin(math.pi * math.min(1, u * 1.6)) - 0.3 * u);
    ph += zweiPi * f * (1 + 0.03 * z.rauschen()) / musikRate;
    final h = math.min(1, u * 14) * math.pow(1 - u, 1.4);
    p[i] = h * (math.sin(ph) + 0.6 * math.sin(2 * ph) + 0.4 * math.sin(3 * ph) + 0.2 * math.sin(4 * ph) + 0.12 * z.rauschen());
  }
  return Probe.mono(p);
}

/// Novembermorgen am Schloss: kaum Wind, Raureif tropft von den Zinnen, ein
/// Rotkehlchen singt in der Hecke, ein zweites antwortet, Dohlen am Turm.
Bus atmoMorgen() {
  final n = _n(41), z = KlangZufall(1361);
  final hauch = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(900), () => Filter.hoch(140)], gleich: 0.25, huelle: (i) => 0.10 * (0.4 + 0.9 * hauch.bei(i)));
  final voegel = Bus(n);
  // Strophen aus kurzen Motiven: hohe Pfiffe, Triller, ein perlender Fall.
  void strophe(double ab, double g, double lage, double hoehe) {
    var t = ab;
    final motive = 4 + (3 * z.naechste()).floor();
    for (var m = 0; m < motive; m++) {
      final f = hoehe * (0.75 + 0.65 * z.naechste()), a = 0.5 + 0.5 * z.naechste();
      switch ((4 * z.naechste()).floor()) {
        case 0: // zwei lange, dünne Pfiffe
          for (var k = 0; k < 2; k++) {
            voegel.mische(_pfiff(0.19, f * 1.35, f * (k == 0 ? 1.3 : 1.42), a: 0.6 * a), _n(t), g: g, lage: lage);
            t += 0.21;
          }
        case 1: // Triller
          voegel.mische(_pfiff(0.30 + 0.2 * z.naechste(), f, f * 0.92, triller: 26 + 8 * z.naechste(), hub: 0.11, a: a), _n(t), g: g, lage: lage);
          t += 0.46;
        case 2: // perlender Fall
          final zahl = 6 + (5 * z.naechste()).floor();
          for (var k = 0; k < zahl; k++) {
            final x = f * 1.3 * math.pow(0.93, k);
            voegel.mische(_pfiff(0.055, x * 1.12, x * 0.94, a: a * (1 - 0.05 * k)), _n(t), g: g, lage: lage);
            t += 0.062 + 0.012 * z.naechste();
          }
        default: // Schleifer nach oben und zurück
          voegel.mische(_pfiff(0.11, f * 0.82, f * 1.2, a: a), _n(t), g: g, lage: lage);
          voegel.mische(_pfiff(0.13, f * 1.25, f * 0.8, a: 0.8 * a), _n(t + 0.115), g: g, lage: lage);
          t += 0.27;
      }
      t += 0.03 + 0.09 * z.naechste();
    }
  }

  for (final (ab, nah) in const [(1.4, true), (6.2, false), (9.8, true), (15.1, true), (18.9, false), (24.0, true), (30.6, true), (34.4, false)]) {
    strophe(ab + 0.6 * z.naechste(), nah ? 0.085 : 0.028, nah ? -0.55 : 0.7, nah ? 3900 : 4300);
  }
  // Dohlen ziehen um den Turm.
  for (final (ab, lage) in const [(4.3, 0.2), (12.6, 0.55), (21.7, -0.15), (28.2, 0.35)]) {
    var t = ab;
    for (var k = 0; k < 3 + (3 * z.naechste()).floor(); k++) {
      voegel.mische(_dohle(z), _n(t), g: 0.05 * (0.5 + 0.5 * z.naechste()), lage: lage + 0.2 * z.rauschen());
      t += 0.22 + 0.5 * z.naechste();
    }
  }
  b.addiere(voegel);
  final tau = Bus(n);
  for (var t = 0.9; t < 40.2; t += 1.3 + 2.4 * z.naechste()) {
    tau.mische(_pfuetze(z), _n(t), g: 0.03 + 0.03 * z.naechste(), lage: 0.3 + 0.5 * z.rauschen());
  }
  b.addiere(tau);
  b.addiere(Raum.saal().hall(voegel..addiere(tau, 0.5)), 0.5);
  return _fertig(b, -29);
}

/// Das Moor am Tag nach dem Sturm: Wind im Schilf, Wasser schwappt gegen den
/// Steg, vom Dach tropft es noch. Weit draußen steigt ein Brachvogel auf, und
/// im Röhricht brummt eine Rohrdommel wie jemand, der in eine Flasche bläst.
Bus atmoMoor() {
  final n = _n(42), z = KlangZufall(1371);
  final boe = RingKurve(z, n, 9), boe2 = RingKurve(z, n, 14), schwapp = RingKurve(z, n, 34);
  final b = _bett(n, z, [() => Filter.hoch(1700), () => Filter.tief(6200)], gleich: 0.12, huelle: (i) => 0.15 * (0.15 + 1.1 * math.pow(boe.bei(i), 1.8)));
  b.addiere(_bett(n, z, [() => Filter.tief(420), () => Filter.hoch(70)], gleich: 0.35, huelle: (i) => 0.17 * (0.4 + 0.8 * boe2.bei(i))));
  // Schwappen: ein schmales, dunkles Rauschen, das alle anderthalb Sekunden kommt.
  b.addiere(_bett(n, z, [() => Filter.band(520, q: 1.4)], gleich: 0.5, huelle: (i) => 0.16 * math.pow(schwapp.bei(i), 3)));
  final nass = Bus(n);
  for (var t = 0.6; t < 41.4; t += 0.9 + 1.7 * z.naechste()) {
    nass.mische(_pfuetze(z), _n(t), g: 0.04 + 0.04 * z.naechste(), lage: -0.5 + 0.12 * z.rauschen());
  }
  b.addiere(nass);
  final voegel = Bus(n);
  for (final (ab, lage, g) in const [(5.2, 0.6, 0.055), (24.8, -0.35, 0.04)]) {
    // Der Brachvogel: lange Rufe, die am Ende hochschnappen, dann ein Triller, der steigt und fällt.
    var t = ab;
    for (var k = 0; k < 4; k++) {
      voegel.mische(_pfiff(0.42 - 0.05 * k, 1150.0 + 60 * k, 1780.0 + 110 * k, a: 0.7 + 0.08 * k), _n(t), g: g, lage: lage);
      t += 0.56 - 0.07 * k;
    }
    for (var k = 0; k < 16; k++) {
      final x = k / 15, f = 1750 + 620 * math.sin(math.pi * math.min(1, x * 1.15));
      voegel.mische(_pfiff(0.085, f * 0.9, f * 1.08, a: math.sin(math.pi * (0.12 + 0.8 * x))), _n(t), g: g, lage: lage);
      t += 0.098 + 0.03 * x;
    }
  }
  for (final (ab, lage) in const [(14.3, -0.7), (33.0, -0.7)]) {
    for (var k = 0; k < 3; k++) {
      // Erst zieht sie Luft, dann der Ton: tief, rund, ohne Kante.
      final p = Float64List(_n(1.1));
      var ph = 0.0;
      for (var i = 0; i < p.length; i++) {
        final t = i / musikRate, h = weich(t / 0.16) * math.exp(-math.max(0, t - 0.2) / 0.22);
        ph += (158 - 12 * t) / musikRate;
        p[i] = (math.sin(zweiPi * ph) + 0.18 * math.sin(zweiPi * 2 * ph)) * h;
      }
      voegel.mische(Probe.mono(p), _n(ab + 2.1 * k), g: 0.038 + 0.008 * k, lage: lage);
    }
  }
  for (final (ab, lage) in const [(10.9, 0.3), (20.4, 0.15), (38.2, 0.5)]) {
    for (var k = 0; k < 2 + (2 * z.naechste()).floor(); k++) {
      voegel.mische(_dohle(z), _n(ab + 0.55 * k + 0.1 * z.naechste()), g: 0.035, lage: lage);
    }
  }
  b.addiere(voegel, 0.6);
  b.addiere(Raum.saal().hall(voegel..addiere(nass, 0.3)), 0.75);
  return _fertig(b, -29);
}

/// Vier Uhr früh im Schnee: Die Luft steht, alles klingt wie unter einer Decke.
/// Flocken rieseln gegen den Ärmel, Eis knackt in der Mauer, und ab und zu
/// rutscht eine Ladung vom Dach.
Bus atmoSchnee() {
  final n = _n(41), z = KlangZufall(1381);
  final hauch = RingKurve(z, n, 6), fall = RingKurve(z, n, 11);
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(45)], gleich: 0.4, huelle: (i) => 0.24 * (0.6 + 0.5 * hauch.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(780, q: 1.3)], gleich: 0.15, huelle: (i) => 0.13 * math.pow(hauch.bei(i), 2.4)));
  b.addiere(_bett(n, z, [() => Filter.hoch(5200), () => Filter.tief(11000)], gleich: 0.05, huelle: (i) => 0.022 * (0.3 + 0.9 * fall.bei(i))));
  _tropfen(b, z, jeSekunde: 34, fMin: 4200, fMax: 10500, staerke: 0.05, t60: 0.005, haerte: 4);
  final fern = Bus(n);
  for (final (ab, lage) in const [(6.4, -0.6), (17.1, 0.5), (19.0, 0.55), (31.6, -0.2)]) {
    // Eis in der Mauer: ein heller Knacks und sein Nachbar.
    for (var k = 0; k < 3; k++) {
      final p = Float64List(_n(0.12)), f = 1500 + 1700 * z.naechste();
      mode(p, f, 0.5, 0.035);
      mode(p, f * 2.3, 0.25, 0.018);
      p[0] += 0.4;
      kanten(Probe.mono(p), ein: 0.0002, aus: 0.02);
      fern.mische(Probe.mono(p), _n(ab + 0.09 * k * (1 + z.naechste())), g: 0.09 * (1 - 0.28 * k), lage: lage);
    }
  }
  for (final (ab, lage) in const [(11.8, 0.45), (27.3, -0.5)]) {
    // Schnee rutscht: erst zischelt es, dann fällt es weich.
    final p = Float64List(_n(2.4));
    final zisch = Filter.band(1900, q: 0.6), plumps = Filter.tief(170, q: 0.8);
    for (var i = 0; i < p.length; i++) {
      final t = i / musikRate, r = z.rauschen();
      p[i] = zisch.schritt(r) * 0.3 * weich(t / 0.9) * (t < 1.35 ? 1 : math.exp(-(t - 1.35) / 0.06)) + (t > 1.42 ? plumps.schritt(r) * 5 * weich((t - 1.42) / 0.012) * math.exp(-(t - 1.42) / 0.11) : 0);
    }
    fern.mische(Probe.mono(p), _n(ab), g: 0.16, lage: lage);
  }
  fern.mische(_knarren(z, 1.1, 170), _n(23.5), g: 0.05, lage: 0.7);
  b.addiere(fern, 0.7);
  b.addiere(Raum.zimmer().hall(fern)..filtere([() => Filter.tief(2600)]), 0.5);
  return _fertig(b, -31);
}

/// Ein altes Gefängnis am Vormittag: ein langer Gang aus Stein, in dem jeder
/// Laut noch einmal vorbeikommt. An der Pforte geht eine Standuhr, in der
/// Waschküche tropfen Hemden, jemand macht mit dem Schlüsselbund seine Runde,
/// weit hinten fällt eine Tür ins Schloss, und in einer Zelle summt einer.
Bus atmoGefaengnis() {
  final n = _n(44), z = KlangZufall(1391);
  final zug = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(190), () => Filter.hoch(48)], gleich: 0.45, huelle: (i) => 0.26);
  b.addiere(_bett(n, z, [() => Filter.band(610, q: 1.6)], gleich: 0.2, huelle: (i) => 0.14 * math.pow(zug.bei(i), 2)));
  final gang = Bus(n);
  // Die Standuhr: Tick und Tack, je eine Sekunde.
  for (var k = 0; k < 44; k++) {
    final p = Float64List(_n(0.09));
    mode(p, k.isEven ? 1240 : 980, 0.5, 0.03);
    mode(p, k.isEven ? 2900 : 2350, 0.25, 0.015);
    mode(p, 310, 0.35, 0.05);
    gang.mische(Probe.mono(p), _n(k + 0.2), g: 0.045, lage: -0.75);
  }
  // Hemden auf der Leine, jedes in seinem Takt.
  for (final (abstand, lage, g) in const [(3.7, 0.55, 0.05), (5.9, 0.7, 0.07)]) {
    for (var t = abstand * z.naechste(); t < 43.5; t += abstand * (0.9 + 0.2 * z.naechste())) {
      gang.mische(_pfuetze(z), _n(t), g: g * (0.6 + 0.5 * z.naechste()), lage: lage);
    }
  }
  // Die Runde: Schritte auf Stein, der Bund klingelt mit, von links nach rechts.
  for (var k = 0; k < 17; k++) {
    final x = k / 16, nah = math.sin(math.pi * (0.1 + 0.8 * x)), t = 12.5 + 0.66 * k + 0.03 * z.naechste(), lage = -0.7 + 1.4 * x;
    final p = Float64List(_n(0.16));
    mode(p, k.isEven ? 132 : 141, 0.7, 0.07);
    mode(p, 415, 0.25, 0.03);
    final sohle = Filter.band(1700, q: 0.8);
    for (var i = 0; i < p.length; i++) {
      p[i] += sohle.schritt(z.rauschen()) * 0.5 * math.exp(-i / (0.012 * musikRate));
    }
    gang.mische(Probe.mono(p), _n(t), g: 0.15 * nah, lage: lage);
    for (var m = 0; m < 4; m++) {
      final q = Float64List(_n(0.2)), f = 3300 + 3600 * z.naechste();
      mode(q, f, 0.4, 0.09 + 0.08 * z.naechste());
      mode(q, f * 1.51, 0.2, 0.06);
      gang.mische(Probe.mono(q), _n(t + 0.05 + 0.13 * z.naechste()), g: 0.028 * nah * (0.4 + 0.6 * z.naechste()), lage: lage);
    }
  }
  // Eisentüren, weit hinten: Schlag, Scheppern, Riegel.
  for (final (ab, lage, g) in const [(6.3, 0.35, 0.13), (31.4, -0.2, 0.17)]) {
    final p = Float64List(_n(1.4));
    for (final (f, a, t60) in const [(71.0, 1.0, 0.5), (118.0, 0.7, 0.42), (263.0, 0.4, 0.6), (447.0, 0.26, 0.7), (912.0, 0.12, 0.45), (1530.0, 0.06, 0.3)]) {
      mode(p, f, a * 0.5, t60);
    }
    mode(p, 1900, 0.16, 0.05, ab: _n(0.46));
    mode(p, 640, 0.22, 0.06, ab: _n(0.47));
    gang.mische(Probe.mono(p), _n(ab), g: g, lage: lage);
  }
  // Eine Zelle weiter summt jemand. Es wollte mal etwas Fröhliches werden.
  final summ = Filter.tief(700, q: 0.7);
  var ab = 34.6, ph = 0.0;
  for (final (midi, dauer) in const [(50, 0.7), (54, 0.35), (57, 0.7), (55, 0.35), (54, 0.7), (52, 0.35), (50, 1.5)]) {
    final p = Float64List(_n(dauer + 0.12)), f = 440 * math.pow(2, (midi - 69) / 12);
    for (var i = 0; i < p.length; i++) {
      final t = i / musikRate;
      ph += f * (1 + 0.006 * math.sin(zweiPi * 5.1 * t) - 0.03 * math.exp(-t / 0.04)) / musikRate;
      final h = weich(t / 0.09) * weich((dauer + 0.12 - t) / 0.16);
      p[i] = summ.schritt(math.sin(zweiPi * ph) + 0.6 * math.sin(2 * zweiPi * ph) + 0.35 * math.sin(3 * zweiPi * ph) + 0.03 * z.rauschen()) * h;
    }
    gang.mische(Probe.mono(p), _n(ab), g: 0.017, lage: 0.4);
    ab += dauer;
  }
  b.addiere(gang, 0.45);
  b.addiere(Raum.gewoelbe().hall(gang)..filtere([() => Filter.tief(3600)]), 0.85);
  return _fertig(b, -30);
}

/// Nacht im Ausgrabungslager nach dem Sturm: Wind über den Dünen, Sand rieselt
/// gegen die Zeltbahn, das Tuch schlägt, und weit weg ruft ein Schakal.
Bus atmoWueste() {
  final n = _n(40), z = KlangZufall(1327);
  final boe = RingKurve(z, n, 9), feiner = RingKurve(z, n, 31);
  double zug(int i) => math.pow(boe.bei(i), 1.6).toDouble();
  final b = _bett(n, z, [() => Filter.tief(620), () => Filter.hoch(110), () => Filter.glocke(330, 4, q: 0.9)], gleich: 0.25, huelle: (i) => 0.34 * (0.2 + 1.1 * zug(i)));
  // Sand: feines Zischen, das jeder Böe ein wenig nachläuft.
  final spaet = _n(0.7);
  b.addiere(_bett(n, z, [() => Filter.hoch(2600), () => Filter.tief(6500)], gleich: 0.1, rosa: false, huelle: (i) => 0.26 * zug((i - spaet + n) % n) * (0.35 + 0.65 * feiner.bei(i))));
  final koerner = Bus(n);
  _tropfen(koerner, z, jeSekunde: 90, fMin: 1900, fMax: 5200, staerke: 0.2, t60: 0.012, haerte: 3.2);
  for (var i = 0; i < n; i++) {
    final h = 0.15 + 1.1 * zug((i - spaet + n) % n);
    koerner.l[i] *= h;
    koerner.r[i] *= h;
  }
  b.addiere(koerner);
  // Zeltbahn: In starken Böen flattert das Tuch in Schüben.
  for (var t = 0.6; t < 39; t += 0.7 + 1.1 * z.naechste()) {
    final ab = _n(t), g = zug(ab);
    if (g < 0.22) continue;
    final schlaege = 2 + (5 * z.naechste()).floor(), hz = 9 + 5 * z.naechste();
    final p = Float64List(_n(schlaege / hz + 0.2));
    final f = Filter.band(240 + 160 * z.naechste(), q: 0.8), hell = Filter.band(1500, q: 0.6);
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, k = (s * hz).floor(), im = s * hz - k;
      if (k >= schlaege) break;
      final x = z.rauschen();
      p[i] = (f.schritt(x) + 0.25 * hell.schritt(x)) * math.exp(-im * 5) * math.min(1, im * 14) * math.exp(-k * 0.22);
    }
    b.mische(Probe.mono(p), ab, g: 1.7 * g, lage: 0.6 * z.rauschen());
  }
  // Ein Halteseil knarrt an seinem Pflock.
  for (final t in const [5.2, 17.8, 31.4]) {
    final p = Float64List(_n(0.7));
    var ph = 0.0;
    final r1 = Filter.band(520, q: 6), r2 = Filter.band(1180, q: 7);
    for (var i = 0; i < p.length; i++) {
      final s = i / p.length;
      ph += (26 + 34 * math.sin(math.pi * s)) / musikRate;
      if (ph >= 1) ph -= 1;
      final x = (ph < 0.04 ? 1.0 : 0.0) * math.sin(math.pi * s);
      p[i] = r1.schritt(x) + 0.7 * r2.schritt(x);
    }
    b.mische(Probe.mono(p), _n(t), g: 0.42, lage: 0.35);
  }
  // Schakal: ein Ruf, der hochzieht, kippt und in kurzen Lauten endet.
  final ruf = Bus(n);
  for (final (t, um, lage) in const [(11.5, 1.0, -0.6), (13.6, 1.12, -0.35), (27.0, 0.94, 0.7)]) {
    final p = Float64List(_n(2.0));
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      final f = um * (s < 1.25 ? 520 + 430 * weich(s / 0.45) + 25 * math.sin(zweiPi * 5.5 * s) - 120 * weich((s - 0.8) / 0.45) : 700 + 160 * math.sin(math.pi * klemme(((s - 1.25) % 0.24) / 0.16, 0, 1)));
      final h = s < 1.25 ? weich(s / 0.12) * weich((1.25 - s) / 0.2) : 0.7 * math.sin(math.pi * klemme(((s - 1.25) % 0.24) / 0.16, 0, 1)) * weich((2.0 - s) / 0.3);
      ph += zweiPi * f / musikRate;
      p[i] = (math.sin(ph) + 0.35 * math.sin(2 * ph) + 0.12 * math.sin(3 * ph)) * h * 0.3;
    }
    ruf.mische(Probe.mono(p), _n(t), g: 0.12, lage: lage);
  }
  b.addiere(ruf, 0.12);
  b.addiere(Raum.gewoelbe().hall(ruf), 0.45);
  return _fertig(b, -28);
}

/// Salon in Ravensmoor: Kaminfeuer, der Regen bleibt hinter dem Fenster.
Bus atmoSalon() {
  final n = _n(34), z = KlangZufall(1231);
  final boe = RingKurve(z, n, 7), flamme = RingKurve(z, n, 90);
  final b = _bett(n, z, [() => Filter.hoch(160), () => Filter.tief(1500), () => Filter.tief(2200)], gleich: 0.3, huelle: (i) => 0.2 * (0.6 + 0.5 * boe.bei(i)));
  // Feuer: dumpfes Lodern, darüber Knistern in Schüben.
  b.addiere(_bett(n, z, [() => Filter.tief(210), () => Filter.hoch(45)], gleich: 0.6, huelle: (i) => 0.42 * (0.35 + 0.65 * flamme.bei(i))));
  final feuer = Bus(n);
  var t = 0.0;
  while (t < 34) {
    final p = Float64List(_n(0.05));
    final a = math.pow(z.naechste(), 3.2) * 0.9;
    final f = 900 + 3800 * z.naechste();
    mode(p, f, 0.4 * a, 0.006 + 0.012 * z.naechste());
    for (var i = 0; i < 90; i++) {
      p[i] += z.rauschen() * a * 0.7 * math.exp(-i / 16);
    }
    kanten(Probe.mono(p), ein: 0.0002, aus: 0.01);
    feuer.mische(Probe.mono(p), _n(t), g: 0.5, lage: -0.25 + 0.3 * z.rauschen());
    // Mal dicht, mal fast still.
    t += 0.006 + math.pow(z.naechste(), 2.2) * 0.24 * (1.7 - flamme.bei(_n(t)));
  }
  for (final x in [3.7, 14.2, 26.9]) {
    // Ein Scheit bricht.
    for (var k = 0; k < 9; k++) {
      final p = Float64List(_n(0.09));
      mode(p, 420 + 700 * z.naechste(), 0.3, 0.03);
      for (var i = 0; i < 200; i++) {
        p[i] += z.rauschen() * 0.5 * math.exp(-i / 40);
      }
      feuer.mische(Probe.mono(p), _n(x + 0.22 * z.naechste()), g: 0.35 * z.naechste(), lage: -0.3 + 0.2 * z.rauschen());
    }
  }
  b.addiere(feuer);
  final fern = Bus(n)..mische(donnerGrollen(z, 8, fern: 2), _n(18), g: 0.16, lage: 0.3);
  b.addiere(fern);
  b.addiere(Raum.zimmer().hall(feuer), 0.25);
  return _fertig(b, -28);
}

/// Wind über dem Burgfels: zwei wandernde Ströme, Böen, Pfeifen im Gemäuer.
Bus atmoWindStereo() {
  final n = _n(38), z = KlangZufall(1211);
  final b = Bus(n);
  for (var k = 0; k < 2; k++) {
    final ziel = k == 0 ? b.l : b.r;
    final anders = k == 0 ? b.r : b.l;
    for (var s = 0; s < 2; s++) {
      final weg = RingKurve(z, n, 11 + 3 * s), boe = RingKurve(z, n, 15 + 2 * s);
      final rauschen = Float64List(n);
      final rosa = RosaRauschen(z);
      for (var i = 0; i < n; i++) {
        rauschen[i] = rosa.schritt();
      }
      final f = Filter.band(400, q: 1.1);
      for (var i = -2 * musikRate; i < n; i++) {
        final j = i < 0 ? i + n : i;
        if (i & 63 == 0) f.stimme(Filter.band((s == 0 ? 220 : 480) * (1 + 1.5 * weg.bei(j)), q: 1.2 + s * 0.5));
        final y = f.schritt(rauschen[j]);
        if (i < 0) continue;
        final g = math.pow(boe.bei(j), 1.7) * (s == 0 ? 1.0 : 0.8) + 0.12;
        ziel[i] += y * g * 0.8;
        anders[i] += y * g * 0.25;
      }
    }
  }
  // Pfeifen: ein schmaler Ton in der Mauer, nur in starken Böen.
  final pf = Bus(n);
  final staerke = RingKurve(z, n, 13), hoehe = RingKurve(z, n, 21);
  final f1 = Filter.band(900, q: 26), f2 = Filter.band(1350, q: 30);
  for (var i = -musikRate; i < n; i++) {
    final j = i < 0 ? i + n : i;
    if (i & 63 == 0) {
      f1.stimme(Filter.band(720 + 420 * hoehe.bei(j), q: 26));
      f2.stimme(Filter.band((720 + 420 * hoehe.bei(j)) * 1.52, q: 30));
    }
    final x = z.rauschen();
    final y = f1.schritt(x), w = f2.schritt(x);
    if (i < 0) continue;
    final g = math.pow(math.max(0, staerke.bei(j) - 0.45) / 0.55, 1.5).toDouble();
    pf.l[i] = (y + 0.3 * w) * g * 0.4;
    pf.r[i] = (0.6 * y + 0.5 * w) * g * 0.4;
  }
  b.addiere(pf);
  b.addiere(Raum.gewoelbe().hall(pf), 0.6);
  b.addiere(_bett(n, z, [() => Filter.tief(120), () => Filter.hoch(32)], gleich: 0.5, huelle: (i) => 0.22));
  return _fertig(b, -28);
}

/// Kellergewölbe: tiefer Raumton, Tropfen mit langem Echo, fernes Knarren
/// und ein Luftzug, der fast wie ein Atem klingt.
Bus atmoKellerStereo() {
  final n = _n(40), z = KlangZufall(1201);
  final zug = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.tief(210), () => Filter.hoch(58)], gleich: 0.45, huelle: (i) => 0.34);
  b.addiere(_bett(n, z, [() => Filter.band(430, q: 2.2)], gleich: 0.2, huelle: (i) => 0.34 * math.pow(zug.bei(i), 2.2)));
  final nass = Bus(n);
  // Drei Stellen tropfen im eigenen, leicht schwankenden Takt.
  for (final (abstand, lage, g) in [(2.9, -0.5, 0.30), (4.7, 0.45, 0.22), (7.9, 0.1, 0.36)]) {
    var t = abstand * z.naechste();
    while (t < 39.8) {
      nass.mische(_pfuetze(z), _n(t), g: g * (0.6 + 0.5 * z.naechste()), lage: lage);
      t += abstand * (0.82 + 0.36 * z.naechste());
    }
  }
  nass.mische(_knarren(z, 1.3, 210), _n(11.4), g: 0.10, lage: 0.6);
  nass.mische(_knarren(z, 0.9, 260), _n(29.7), g: 0.08, lage: -0.6);
  // Fernes Türschlagen, zweimal je Schleife kaum hörbar.
  nass.mische(grossetrommel(0, 0.5, 0.6, z), _n(19.3), g: 0.22, lage: -0.3);
  b.addiere(nass, 0.4);
  final h = Raum.gewoelbe().hall(nass)..filtere([() => Filter.tief(4200)]);
  b.addiere(h, 0.9);
  return _fertig(b, -29);
}

/// Schlafwagen in Fahrt: Rollen, gedämpfte Schienenstöße, Knarzen, Lüftung.
Bus atmoZugStereo() {
  final n = _n(33), z = KlangZufall(1241);
  final schwanken = RingKurve(z, n, 24);
  final b = _bett(n, z, [() => Filter.tief(140), () => Filter.hoch(34), () => Filter.glocke(72, 5, q: 2)], gleich: 0.55, huelle: (i) => 0.9 * (0.75 + 0.35 * schwanken.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(640, q: 0.6), () => Filter.tief(2600)], gleich: 0.3, huelle: (i) => 0.36 * (0.7 + 0.5 * schwanken.bei(i + n ~/ 3))));
  b.addiere(_bett(n, z, [() => Filter.hoch(3200), () => Filter.tief(8000)], gleich: 0.2, huelle: (i) => 0.04));
  final stoesse = Bus(n);
  var t = 0.6;
  while (t < 32.6) {
    stoesse.mische(gleisstoss(0, 0.5, 0.7, z), _n(t), g: 0.42 + 0.14 * z.naechste(), lage: 0.1 * z.rauschen());
    // Der Nachbarwagen rollt etwas später über denselben Stoß.
    stoesse.mische(gleisstoss(0, 0.5, 0.5, z), _n(t + 0.62), g: 0.14, lage: 0.4);
    t += 2.12 + 0.05 * z.rauschen();
  }
  stoesse.filtere([() => Filter.tief(1900)]);
  b.addiere(stoesse);
  final innen = Bus(n);
  for (final (ab, d, f, l) in [(4.1, 0.6, 340.0, -0.5), (9.8, 0.4, 420.0, 0.6), (17.2, 0.8, 300.0, 0.3), (24.4, 0.5, 380.0, -0.4), (29.6, 0.4, 450.0, 0.5)]) {
    innen.mische(_knarren(z, d, f), _n(ab), g: 0.055, lage: l);
  }
  // Gläser im Speisewagen klirren leise.
  for (var k = 0; k < 16; k++) {
    final p = Float64List(_n(0.3));
    final f = 2900 + 1700 * z.naechste();
    mode(p, f, 0.05, 0.22);
    mode(p, f * 2.32, 0.025, 0.1);
    kanten(Probe.mono(p), ein: 0.0006, aus: 0.05);
    innen.mische(Probe.mono(p), _n((k < 8 ? 7.0 : 21.0) + 0.9 * z.naechste()), g: 0.16 + 0.2 * z.naechste(), lage: -0.6 + 0.2 * z.rauschen());
  }
  b.addiere(innen);
  b.addiere(Raum.zimmer().hall(innen..addiere(stoesse, 0.4)), 0.4);
  return _fertig(b, -28);
}

/// Motel am Highway: summendes Neon mit Aussetzern, Grillen, Palmen im
/// auffrischenden Wind, Autos auf nasser Straße.
Bus atmoNeonStereo() {
  final n = _n(38), z = KlangZufall(1251);
  final wind = RingKurve(z, n, 12);
  final b = _bett(n, z, [() => Filter.hoch(700), () => Filter.tief(7000)], gleich: 0.2, huelle: (i) => 0.075);
  // Palmwedel: trockenes Rascheln in Böen.
  b.addiere(_bett(n, z, [() => Filter.band(3400, q: 0.6)], gleich: 0.1, huelle: (i) => 0.20 * math.pow(wind.bei(i), 2.4)));
  b.addiere(_bett(n, z, [() => Filter.band(330, q: 0.8)], gleich: 0.3, huelle: (i) => 0.26 * math.pow(wind.bei(i), 1.6)));
  // Neonröhre: 120 Hz mit Obertönen, zweimal flackert sie. Ganze Schwingungen je Schleife.
  final flacker = <(double, double)>[(9.1, 0.07), (9.3, 0.05), (9.46, 0.12), (26.0, 0.05), (26.15, 0.09)];
  final sum = Float64List(n);
  for (var k = 1; k <= 9; k++) {
    final a = (k.isOdd ? 1.0 : 0.7) / math.pow(k, 1.25) * 0.05;
    for (var i = 0; i < n; i++) {
      sum[i] += math.sin(zweiPi * 120 * k * i / musikRate + k * 0.7) * a;
    }
  }
  var g = 1.0;
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    final aus = flacker.any((f) => t >= f.$1 && t < f.$1 + f.$2);
    g += ((aus ? 0.08 : 1) - g) * 0.02;
    sum[i] *= g;
  }
  b.mische(Probe.mono(sum), 0, g: 0.6, lage: -0.45);
  // Grillen: zwei Sänger mit eigenem Takt.
  for (final (f, pause, lage, laut) in [(4350.0, 0.74, 0.6, 0.030), (4780.0, 0.93, -0.2, 0.018)]) {
    var t = pause * z.naechste();
    while (t < 37.4) {
      final p = Float64List(_n(0.30));
      for (var s = 0; s < 4; s++) {
        final ab = _n(0.062 * s);
        for (var i = 0; i < _n(0.04); i++) {
          p[ab + i] += math.sin(zweiPi * f * i / musikRate) * math.sin(math.pi * i / _n(0.04)) * (0.7 + 0.1 * s);
        }
      }
      b.mische(Probe.mono(p), _n(t), g: laut, lage: lage);
      t += pause * (0.94 + 0.12 * z.naechste());
    }
  }
  _auto(b, z, 6.0, laut: 0.16);
  _auto(b, z, 18.5, tempo: 1.3, laut: 0.11);
  _auto(b, z, 31.0, tempo: 0.8, laut: 0.18);
  b.mische(donnerGrollen(z, 8, fern: 2.4), _n(20), g: 0.1, lage: 0.5);
  return _fertig(b, -29);
}

/// Detektei bei Nacht: Regen am Fenster, Wanduhr, die Stadt weit unten und
/// einmal je Schleife ein Nebelhorn vom Fluss.
Bus atmoBuero() {
  final n = _n(40), z = KlangZufall(1261);
  final dichte = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.hoch(260), () => Filter.tief(4600, q: 0.5), () => Filter.tief(7000, q: 0.5)], gleich: 0.25, huelle: (i) => 0.17 * (0.65 + 0.5 * dichte.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.tief(170), () => Filter.hoch(55)], gleich: 0.5, huelle: (i) => 0.2));
  // Tropfen an der Scheibe.
  final scheibe = Bus(n);
  _tropfen(scheibe, z, jeSekunde: 34, fMin: 900, fMax: 3600, staerke: 0.2, t60: 0.02, haerte: 2.8);
  b.addiere(scheibe);
  final innen = Bus(n);
  for (var s = 0; s < 40; s++) {
    innen.mische(uhrtick(s.isEven ? 440 : 350, 0.3, 0.55, z), _n(s.toDouble()), g: 0.2, lage: 0.5);
  }
  b.addiere(innen);
  // Nebelhorn, weit weg.
  final horn = Bus(n);
  final p = Float64List(_n(3.4));
  final o = Schwinger(0), tp = Filter.tief(320);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    p[i] = tp.schritt(o.saege(87.3)) * weich(t / 0.5) * weich((3.4 - t) / 0.9) * 0.3;
  }
  horn.mische(Probe.mono(p), _n(27), g: 0.14, lage: -0.5);
  b.addiere(horn, 0.4);
  _auto(b, z, 11.5, tempo: 0.7, laut: 0.05);
  final h = Raum.gewoelbe().hall(horn)..filtere([() => Filter.tief(500)]);
  b.addiere(h, 1.2);
  b.addiere(Raum.zimmer().hall(innen), 0.5);
  return _fertig(b, -29);
}

/// Das Museum um Mitternacht: hohe Säle, Schnee vor den Fenstern, und die
/// Heizung knackt. Von irgendwo kommt das Ticken, immer aus dem anderen Saal.
Bus atmoMuseum() {
  final n = _n(40), z = KlangZufall(1431);
  final zug = RingKurve(z, n, 7);
  // Raumton: Man hört, wie hoch die Decke ist.
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(48), () => Filter.glocke(92, 4, q: 1.6)], gleich: 0.4, huelle: (i) => 0.26 + 0.05 * zug.bei(i));
  b.addiere(_bett(n, z, [() => Filter.band(900, q: 0.7), () => Filter.tief(2400)], gleich: 0.15, huelle: (i) => 0.035 + 0.05 * math.pow(zug.bei(i + n ~/ 3), 2)));
  final nass = Bus(n);
  // Drei der großen Uhren, durch zwei offene Türen.
  for (final (f, takt, ab, lage, g) in const [(300.0, 1.0, 0.0, 0.35, 0.20), (238.0, 0.8, 0.31, 0.6, 0.15), (520.0, 2.0, 0.17, 0.1, 0.05)]) {
    final tick = uhrtick(f, 0.3, 0.7, z), tack = uhrtick(f * 0.84, 0.3, 0.6, z);
    for (var i = 0; i < (40 * takt).round(); i++) {
      nass.mische(i.isEven ? tick : tack, _n((ab + i) / takt), g: g, lage: lage);
    }
  }
  // Der Heizkörper knackt, erst dicht, dann weiter auseinander: Er kühlt ab.
  for (final (ab, zahl, lage) in const [(6.2, 5, -0.6), (24.8, 4, -0.45)]) {
    var t = ab;
    for (var i = 0; i < zahl; i++) {
      final p = Float64List(_n(0.3)), f = 620 + 240 * z.naechste();
      mode(p, f, 0.3, 0.09);
      mode(p, f * 2.7, 0.16, 0.05);
      mode(p, f * 4.6, 0.07, 0.03);
      final q = Probe.mono(p);
      kanten(q, ein: 0.0004, aus: 0.05);
      nass.mische(q, _n(t), g: 0.34 * (0.6 + 0.4 * z.naechste()), lage: lage);
      t += 0.22 + 0.34 * i + 0.2 * z.naechste();
    }
  }
  nass.mische(_knarren(z, 1.1, 230), _n(15.3), g: 0.07, lage: -0.2);
  nass.mische(_knarren(z, 0.8, 280), _n(34.4), g: 0.06, lage: 0.5);
  nass.filtere([() => Filter.tief(3000)]);
  b.addiere(nass, 0.9);
  b.addiere(Raum.saal().hall(nass), 2.2);
  return _fertig(b, -30);
}

/// Der Wartesaal im Schnee: ein Eisenofen, der bollert, Wind an der Tür, und
/// draußen am Vordach klappert ein Schild. Fahrplan hängt hier keiner mehr.
Bus atmoBahnhof() {
  final n = _n(42), z = KlangZufall(1451);
  final boe = RingKurve(z, n, 8), zug = RingKurve(z, n, 26);
  // Wind um ein Haus, das allein steht. Er kommt durch jede Ritze.
  final b = _bett(n, z, [() => Filter.tief(320), () => Filter.hoch(50)], gleich: 0.4, huelle: (i) => 0.24 * (0.55 + 0.6 * boe.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(690, q: 2.2)], gleich: 0.2, huelle: (i) => 0.1 * math.pow(boe.bei(i), 2.6)));
  // Der Ofen zieht: tiefes Bollern, das im Rohr hochgeht.
  final ofen = _bett(n, z, [() => Filter.tief(150), () => Filter.glocke(74, 6, q: 2.2), () => Filter.hoch(40)], gleich: 0.8, huelle: (i) => 0.3 * (0.4 + 0.6 * zug.bei(i)));
  var t = 0.2;
  while (t < 41.5) {
    final p = Float64List(_n(0.12)), f = 700 + 2600 * z.naechste(), a = math.pow(z.naechste(), 3);
    mode(p, f, 0.5 * a, 0.01);
    // Es knackt im Eisen, nicht im Holz.
    if (z.naechste() < 0.12) {
      mode(p, 1130 + 500 * z.naechste(), 0.35, 0.06);
      mode(p, 2740, 0.14, 0.04);
    }
    p[0] += 0.3 * a;
    final q = Probe.mono(p);
    kanten(q, ein: 0.0002, aus: 0.02);
    ofen.mische(q, _n(t), g: 0.42, lage: -0.35 + 0.1 * z.rauschen());
    t += 0.05 + 0.9 * math.pow(z.naechste(), 2);
  }
  b.addiere(ofen, 0.9);
  final fern = Bus(n);
  // Das Schild an zwei Ketten, wenn eine Bö kommt.
  for (final (ab, zahl) in const [(7.8, 4), (21.6, 3), (33.9, 5)]) {
    for (var k = 0; k < zahl; k++) {
      final p = Float64List(_n(0.5)), f = 540 + 30 * z.rauschen();
      mode(p, f, 0.4, 0.14);
      mode(p, f * 2.31, 0.24, 0.09);
      mode(p, f * 4.2, 0.1, 0.05);
      final q = Probe.mono(p);
      kanten(q, ein: 0.0006, aus: 0.05);
      fern.mische(q, _n(ab + 0.56 * k + 0.09 * z.naechste()), g: 0.22 * (1 - 0.13 * k), lage: 0.6);
    }
  }
  fern.mische(_knarren(z, 1.2, 180), _n(14.4), g: 0.09, lage: 0.2);
  fern.mische(_knarren(z, 0.9, 240), _n(29.2), g: 0.08, lage: -0.6);
  fern.filtere([() => Filter.tief(1700)]);
  b.addiere(fern, 0.8);
  b.addiere(Raum.saal().hall(fern), 0.9);
  b.addiere(Raum.zimmer().hall(ofen), 0.3);
  return _fertig(b, -29);
}

/// Das Depot im Keller: Eine alte Röhre summt über den Regalen, ein Rohr
/// gluckert, und oben gehen vierzig Uhren durch die Decke.
Bus atmoDepot() {
  final n = _n(36), z = KlangZufall(1441);
  final b = _bett(n, z, [() => Filter.tief(170), () => Filter.hoch(52)], gleich: 0.5, huelle: (i) => 0.3);
  final flackern = RingKurve(z, n, 30);
  final brumm = Bus(n);
  for (final (f, g) in const [(100.0, 0.030), (200.0, 0.018), (300.0, 0.013), (400.0, 0.006), (600.0, 0.004)]) {
    for (var i = 0; i < n; i++) {
      final x = g * math.sin(zweiPi * f * i / musikRate) * (0.8 + 0.3 * flackern.bei(i));
      brumm.l[i] += x * 0.7;
      brumm.r[i] += x;
    }
  }
  b.addiere(brumm);
  final oben = Bus(n);
  for (final (f, takt, ab, g) in const [(280.0, 1.0, 0.0, 0.5), (230.0, 1.0, 0.37, 0.4), (350.0, 1.0, 0.71, 0.3), (640.0, 2.0, 0.1, 0.2)]) {
    final tick = uhrtick(f, 0.3, 0.7, z), tack = uhrtick(f * 0.84, 0.3, 0.6, z);
    for (var i = 0; i < (36 * takt).round(); i++) {
      oben.mische(i.isEven ? tick : tack, _n((ab + i) / takt), g: g);
    }
  }
  // Eine Kellerdecke lässt nur das Pochen durch.
  oben.filtere([() => Filter.tief(420), () => Filter.tief(520)]);
  b.addiere(oben, 0.5);
  final nass = Bus(n);
  for (final (ab, lage) in const [(9.4, 0.6), (22.7, 0.55), (30.1, 0.65)]) {
    for (var i = 0; i < 4; i++) {
      final p = Float64List(_n(0.22));
      final f = 240 + 130 * z.naechste();
      for (var k = 0; k < p.length; k++) {
        final s = k / musikRate;
        p[k] = 0.3 * math.sin(zweiPi * (f * s + 900 * s * s)) * math.exp(-s / 0.05) * weich(s / 0.006);
      }
      nass.mische(Probe.mono(p), _n(ab + i * (0.13 + 0.05 * z.naechste())), g: 0.22, lage: lage);
    }
  }
  nass.mische(_knarren(z, 1.0, 190), _n(17.0), g: 0.09, lage: -0.5);
  b.addiere(nass, 0.4);
  b.addiere(Raum.zimmer().hall(nass), 0.7);
  return _fertig(b, -31);
}

/// Sendepause: Auf jedem Bildschirm im Haus steht „Bitte warten“, und aus jedem
/// Lautsprecher kommen alle elf Sekunden dieselben vier Töne. Jeder Apparat ist
/// ein wenig anders verstimmt. Oben kühlen die Scheinwerfer ab.
Bus atmoSendepause() {
  final n = _n(44), z = KlangZufall(1457);
  final wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(380), () => Filter.hoch(55)], gleich: 0.35, huelle: (i) => 0.17 * (0.8 + 0.3 * wind.bei(i)));
  // Die Apparate selbst: Netz und Zeilenton, ganze Schwingungen je Schleife.
  for (final (f, a, lage) in const [(50.0, 0.016, -0.2), (100.0, 0.02, 0.3), (200.0, 0.009, 0.4), (300.0, 0.006, -0.4), (450.0, 0.003, 0.2)]) {
    final w = zweiPi * (f * n / musikRate).round() / n;
    for (var i = 0; i < n; i++) {
      final x = a * math.sin(w * i);
      b.l[i] += x * (1 - lage);
      b.r[i] += x * (1 + lage);
    }
  }
  final apparate = Bus(n);
  for (final (verzug, stimmung, laut, lage) in const [(0.0, 1.0, 1.0, -0.15), (0.045, 0.997, 0.5, 0.6), (0.12, 1.004, 0.32, -0.7)]) {
    for (var runde = 0; runde < 4; runde++) {
      for (final (k, midi) in const [72, 81, 77, 76].indexed) {
        final f = 440 * math.pow(2, (midi - 69) / 12) * stimmung;
        apparate.mische(spieluhr(f.toDouble(), 1.6, 0.42, z), _n(1.2 + 11.0 * runde + 0.78 * k + verzug), g: 0.5 * laut, lage: lage);
      }
    }
  }
  // Aus kleinen Lautsprechern hinter Holz und Stoff.
  apparate.filtere([() => Filter.hoch(340), () => Filter.tief(2600, q: 0.7), () => Filter.glocke(1150, 5, q: 1.5)]);
  b.addiere(apparate, 0.42);
  final blech = Bus(n);
  for (final (ab, f0, lage) in const [(8.2, 1180.0, 0.5), (18.9, 1540.0, -0.3), (29.7, 1010.0, 0.7), (40.4, 1370.0, 0.1)]) {
    var t = ab, d = 0.35;
    for (var k = 0; k < 4; k++) {
      final p = Float64List(_n(0.25)), a = 0.4 + 0.6 * z.naechste();
      for (final (r, st, t60) in const [(1.0, 0.5, 0.09), (1.83, 0.4, 0.07), (2.94, 0.3, 0.05)]) {
        mode(p, f0 * r * (1 + 0.02 * z.rauschen()), st * a, t60);
      }
      final q = Probe.mono(p);
      kanten(q, ein: 0.0002, aus: 0.02);
      blech.mische(q, _n(t), g: 0.13, lage: lage);
      t += d * (0.7 + 0.6 * z.naechste());
      d *= 1.5;
    }
  }
  b.addiere(blech);
  b.addiere(Raum.saal().hall(blech..addiere(apparate, 0.4)), 0.4);
  return _fertig(b, -30);
}

/// Probe im Fernsehstudio, am Tag: Hundert Glühbirnen summen, hinten nagelt
/// jemand England zusammen, ein Kamerawagen rollt, und auf der Leiter pfeift
/// einer eine Filmmusik, die es nicht gibt.
Bus atmoProbe() {
  final n = _n(46), z = KlangZufall(1461);
  final haus = RingKurve(z, n, 7), rede = RingKurve(z, n, 150), wer = RingKurve(z, n, 11);
  final b = _bett(n, z, [() => Filter.tief(430), () => Filter.hoch(55)], gleich: 0.35, huelle: (i) => 0.18 * (0.8 + 0.3 * haus.bei(i)));
  for (final (f, a, lage) in const [(100.0, 0.020, 0.1), (200.0, 0.012, -0.3), (300.0, 0.010, 0.3), (400.0, 0.006, -0.1), (600.0, 0.004, 0.4), (900.0, 0.002, -0.4)]) {
    final w = zweiPi * (f * n / musikRate).round() / n;
    for (var i = 0; i < n; i++) {
      final x = a * math.sin(w * i);
      b.l[i] += x * (1 - lage);
      b.r[i] += x * (1 + lage);
    }
  }
  final leute = Bus(n);
  // Leute reden, zu weit weg für Wörter.
  leute.addiere(_bett(n, z, [() => Filter.band(520, q: 2.4), () => Filter.tief(1300)], gleich: 0.5, huelle: (i) => 0.42 * math.pow(rede.bei(i).clamp(0, 1), 1.6) * math.pow(wer.bei(i).clamp(0, 1), 1.5)));
  // Vier Schläge und einer zur Sicherheit.
  for (final (ab, zahl, lage) in const [(2.4, 5, -0.6), (11.6, 4, -0.6), (13.9, 3, -0.6), (27.2, 5, -0.55), (38.8, 4, -0.6)]) {
    for (var k = 0; k < zahl; k++) {
      final p = Float64List(_n(0.3)), h = 0.7 + 0.3 * z.naechste();
      for (final (f, g, t60) in [(212.0, 0.5, 0.09), (430.0 + 14 * k, 0.45, 0.07), (1020.0 + 30 * k, 0.35, 0.045), (2360.0, 0.2, 0.03)]) {
        mode(p, f, g * h, t60);
      }
      for (var i = 0; i < 160; i++) {
        p[i] += z.rauschen() * 0.4 * h * math.exp(-i / 34);
      }
      leute.mische(Probe.mono(p), _n(ab + 0.43 * k + 0.02 * z.rauschen()), g: 0.5, lage: lage);
    }
  }
  // Der Kamerawagen: Gummi auf Linoleum, von rechts nach links.
  for (final (ab, dauer) in const [(7.2, 3.4), (32.6, 2.8)]) {
    final p = Float64List(_n(dauer)), tief = Filter.band(240, q: 0.8), gummi = Filter.band(1450, q: 3);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length;
      p[i] = math.sin(math.pi * u) * (0.8 * tief.schritt(z.rauschen()) + 0.10 * gummi.schritt(z.rauschen()));
    }
    leute.mische(Probe.mono(p), _n(ab), g: 0.45, lage: 0.35);
  }
  // Einer auf der Leiter pfeift.
  final pfiff = Bus(n), luft = Filter.band(1900, q: 1.5);
  for (final (ab, lied) in const [
    (17.4, [(0.42, 74), (0.21, 77), (0.21, 79), (0.84, 81), (0.42, 79), (0.42, 77), (0.84, 74), (0.21, 72), (0.21, 74), (1.2, 77)]),
    (41.0, [(0.42, 74), (0.21, 77), (0.21, 79), (0.84, 81), (0.21, 82), (0.21, 81), (1.0, 79)]),
  ]) {
    final dauer = lied.fold(0.0, (s, t) => s + t.$1), p = Float64List(_n(dauer + 0.2));
    var ph = 0.0, hoehe = lied.first.$2 - 1.0, t = 0.0;
    for (final (d, midi) in lied) {
      for (var i = 0; i < _n(d) && _n(t) + i < p.length; i++) {
        final s = i / musikRate;
        hoehe += (midi - hoehe) * (1 - math.exp(-1 / (0.022 * musikRate)));
        final f = 440 * math.pow(2, (hoehe - 69 + 0.22 * math.sin(zweiPi * 5.6 * (t + s)) * math.min(1, s / 0.3)) / 12);
        ph += f / musikRate;
        final h = math.min(1.0, s / 0.03) * math.min(1.0, (d - s) / 0.05 + 0.25);
        p[_n(t) + i] = h * (0.30 * math.sin(zweiPi * ph) + 0.05 * luft.schritt(z.rauschen()));
      }
      t += d;
    }
    final q = Probe.mono(p);
    kanten(q, ein: 0.01, aus: 0.08);
    pfiff.mische(q, _n(ab), g: 0.2, lage: 0.5);
  }
  leute.addiere(pfiff);
  // Ein Schalter, eine Kiste, noch ein Schalter.
  for (final (t, f, g, lage) in const [(5.5, 1500.0, 0.2, 0.4), (15.2, 180.0, 0.5, -0.2), (24.6, 1500.0, 0.2, 0.4), (25.1, 1420.0, 0.16, 0.4), (36.9, 160.0, 0.4, 0.1)]) {
    final p = Float64List(_n(0.25));
    mode(p, f, 0.5, 0.05);
    mode(p, f * 2.4, 0.3, 0.035);
    for (var i = 0; i < 90; i++) {
      p[i] += z.rauschen() * 0.4 * math.exp(-i / 18);
    }
    leute.mische(Probe.mono(p), _n(t), g: g, lage: lage);
  }
  b.addiere(leute, 0.4);
  b.addiere(Raum.saal().hall(leute), 0.45);
  return _fertig(b, -29);
}
