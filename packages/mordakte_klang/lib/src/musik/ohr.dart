part of 'geraeusche.dart';

// Für den Ohrenzeugen (`lib/ohrenzeuge`): Gänge, an denen man Leute erkennt,
// Türen, die man auseinanderhält, und was jemand tut, ohne es zu merken.
// Jeder Schritt ist einzeln: Tempo, Hinken und Weg macht das Spiel.

final Map<String, (Bus Function(int v), double)> _ohr = {
  'gang_absatz': (_gangAbsatz, -22.5),
  'gang_stiefel': (_gangStiefel, -20.5),
  'gang_schlappen': (_gangSchlappen, -23.5),
  'gang_gummi': (_gangGummi, -23),
  'gang_holz': (_gangHolz, -21),
  'gang_schlurf': (_gangSchlurf, -23.5),
  'gang_nagel': (_gangNagel, -22),
  'gang_barfuss': (_gangBarfuss, -26),
  'gang_pfote': (_gangPfote, -27),
  'gang_sandale': (_gangSandale, -23),
  'gang_leder': (_gangLeder, -22.5),
  'gang_sporn': (_gangSporn, -22),
  'gang_rad': (_gangRad, -24),
  'gang_socke': (_gangSocke, -29),
  'tuer_quietsch': (_tuerQuietsch, -20),
  'tuer_glocke': (_tuerGlocke, -19),
  'tuer_pendel': (_tuerPendel, -21),
  'tuer_schieb': (_tuerSchieb, -20.5),
  'tuer_eisen': (_tuerEisen, -18.5),
  'eigen_schluessel': (_eigenSchluessel, -24),
  'eigen_reif': (_eigenReif, -26),
  'eigen_raeusper': (_eigenRaeusper, -23),
  'eigen_pfiff': (_eigenPfiff, -25),
  'eigen_schnief': (_eigenSchnief, -26),
  'eigen_summt': (_eigenSummt, -26),
  'eigen_kicher': (_eigenKicher, -25),
  'eigen_kleingeld': (_eigenKleingeld, -26),
  'eigen_deckel': (_eigenDeckel, -26),
  'eigen_seufzt': (_eigenSeufzt, -27),
  'eigen_knie': (_eigenKnie, -26),
  'eigen_bonbon': (_eigenBonbon, -27),
  'ding_lade': (_dingLade, -20),
  'ding_koffer': (_dingKoffer, -22),
  'ding_tasse': (_dingTasse, -24),
  'ding_korken': (_dingKorken, -20),
  'ding_buch': (_dingBuch, -21),
  'ding_leiter': (_dingLeiter, -23),
  'ding_fenster': (_dingFenster, -21),
  'ding_kiste': (_dingKiste, -20.5),
  'ding_hahn': (_dingHahn, -24),
  'ding_pendel': (_dingPendel, -27),
  'ding_schnitt': (_dingSchnitt, -22),
};

const _dielen = [(104.0, 1.0, 0.09), (172.0, 0.8, 0.08), (268.0, 0.6, 0.06), (415.0, 0.4, 0.045), (690.0, 0.22, 0.03)];

/// Der Boden unter jedem Gang ist derselbe, damit nur der Schuh zählt.
void _boden(Float64List p, KlangZufall z, double ab, double a) {
  _stoss(p, z, ab, 0.55 * a, 0.004, [Filter.tief(1500), Filter.hoch(70)]);
  _koerper(p, z, ab, 0.5 * a, _dielen, streu: 0.06);
}

Bus _fuss(Float64List p) => _raum(p, raum: _kammer, hall: 0.17, nach: 0.16, ziel: 0.7);

/// Pfennigabsätze: ein spitzer Klick, die Sohle tippt nach.
Bus _gangAbsatz(int v) {
  final z = KlangZufall(8000 + v);
  final p = Float64List(_n(0.3)), f = 1 + 0.03 * z.rauschen();
  _stoss(p, z, 0.002, 0.9, 0.0011, [Filter.hoch(1500)]);
  _koerper(p, z, 0.002, 0.6, [(1240 * f, 1, 0.022), (2150 * f, 0.9, 0.018), (3480 * f, 0.55, 0.012)], streu: 0.03);
  _boden(p, z, 0.002, 0.32);
  final sohle = 0.075 + 0.012 * z.naechste();
  _stoss(p, z, sohle, 0.32, 0.0022, [Filter.band(1900, q: 0.8)]);
  _koerper(p, z, sohle, 0.16, const [(860, 1, 0.02), (1500, 0.6, 0.014)]);
  return _fuss(p);
}

/// Schwere Stiefel: Der Boden gibt nach, das Leder ächzt.
Bus _gangStiefel(int v) {
  final z = KlangZufall(8020 + v);
  final p = Float64List(_n(0.42));
  _stoss(p, z, 0.002, 1.2, 0.011, [Filter.tief(620), Filter.hoch(45)]);
  _koerper(p, z, 0.002, 1, const [(66, 1, 0.13), (108, 0.9, 0.11), (181, 0.6, 0.08), (300, 0.3, 0.05)], streu: 0.05);
  final sohle = 0.13 + 0.02 * z.naechste();
  _stoss(p, z, sohle, 0.6, 0.012, [Filter.tief(900), Filter.hoch(90)]);
  _koerper(p, z, sohle, 0.4, _dielen, streu: 0.08);
  _angel(p, z, 0.16, 0.13, 0.07, 60, 110, const [(620, 1, 0.012), (1130, 0.6, 0.01)]);
  return _fuss(p);
}

/// Pantoffeln: Die Ferse löst sich und klatscht gegen die Sohle.
Bus _gangSchlappen(int v) {
  final z = KlangZufall(8040 + v);
  final p = Float64List(_n(0.34));
  _stoss(p, z, 0.0, 0.28, 0.05, [Filter.band(1500, q: 0.6), Filter.tief(3600)], an: 0.03);
  _boden(p, z, 0.05, 0.4);
  final klatsch = 0.16 + 0.02 * z.naechste();
  _stoss(p, z, klatsch, 0.8, 0.006, [Filter.band(850, q: 0.7)]);
  _stoss(p, z, klatsch, 0.35, 0.0025, [Filter.hoch(1800), Filter.tief(5200)]);
  return _fuss(p);
}

/// Neue Gummisohlen, nass: Jeder Schritt quietscht, jeder zweite tiefer.
Bus _gangGummi(int v) {
  final z = KlangZufall(8060 + v);
  final p = Float64List(_n(0.4));
  _boden(p, z, 0.002, 0.5);
  final s = Schwinger(), t = Schwinger(), bp = Filter.band(2300, q: 1.6);
  final f0 = (v.isOdd ? 760.0 : 640.0) * (1 + 0.05 * z.rauschen()), lang = 0.1 + 0.03 * z.naechste(), i0 = _n(0.06), n = _n(lang);
  for (var i = 0; i < n; i++) {
    final u = i / n, f = f0 * (1 + 0.55 * math.sin(math.pi * 0.7 * u));
    p[i0 + i] += 0.5 * math.pow(math.sin(math.pi * u), 0.7) * (bp.schritt(s.saege(f) + 0.7 * t.saege(2.02 * f)) + 0.12 * z.rauschen());
  }
  return _fuss(p);
}

/// Holzpantinen: hohl, zwei Töne, wie zwei Kochlöffel.
Bus _gangHolz(int v) {
  final z = KlangZufall(8080 + v);
  final p = Float64List(_n(0.34)), f = v.isOdd ? 1.0 : 0.86;
  _stoss(p, z, 0.002, 0.7, 0.0018, [Filter.band(1400, q: 0.6)]);
  _koerper(p, z, 0.002, 1, [(430 * f, 1, 0.06), (905 * f, 0.7, 0.045), (1630 * f, 0.4, 0.03), (2600 * f, 0.18, 0.018)], streu: 0.02);
  _boden(p, z, 0.002, 0.4);
  final vorn = 0.1 + 0.015 * z.naechste();
  _stoss(p, z, vorn, 0.4, 0.0018, [Filter.band(1700, q: 0.6)]);
  _koerper(p, z, vorn, 0.5, [(520 * f, 1, 0.045), (1090 * f, 0.6, 0.03), (1900 * f, 0.3, 0.02)], streu: 0.03);
  return _fuss(p);
}

/// Jemand hebt die Füße nicht: Die Sohle schleift und setzt kaum auf.
Bus _gangSchlurf(int v) {
  final z = KlangZufall(8100 + v);
  final lang = 0.3 + 0.06 * z.naechste(), p = Float64List(_n(lang + 0.16));
  final bp = Filter.band(1700, q: 0.5), hp = Filter.hoch(500), w = Wanderer(z, 55), n = _n(lang);
  for (var i = 0; i < n; i++) {
    final u = i / n;
    p[i] = 0.55 * hp.schritt(bp.schritt(z.rauschen())) * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.8) * (0.55 + 0.45 * w.schritt());
  }
  for (var k = 0; k < 14; k++) {
    _korn(p, z, lang * z.naechste(), 0.09 * z.naechste(), 700, 2600, 0.006);
  }
  _boden(p, z, lang - 0.03, 0.3);
  return _fuss(p);
}

/// Genagelte Sohlen: Eisen auf Holz, und ein Kratzen beim Abrollen.
Bus _gangNagel(int v) {
  final z = KlangZufall(8120 + v);
  final p = Float64List(_n(0.36));
  for (var k = 0; k < 4; k++) {
    final ab = 0.002 + 0.007 * k + 0.004 * z.naechste();
    _stoss(p, z, ab, 0.4, 0.0009, [Filter.hoch(2800)]);
    _koerper(p, z, ab, 0.3, const [(3120, 1, 0.03), (4870, 0.8, 0.024), (6900, 0.45, 0.016)], streu: 0.08);
  }
  _boden(p, z, 0.004, 0.75);
  final ballen = 0.12 + 0.02 * z.naechste();
  _boden(p, z, ballen, 0.3);
  for (var k = 0; k < 9; k++) {
    _korn(p, z, ballen + 0.05 * z.naechste(), 0.16 * z.naechste(), 2600, 6800, 0.01);
  }
  return _fuss(p);
}

/// Nackte Füße: weich, ein wenig klebrig.
Bus _gangBarfuss(int v) {
  final z = KlangZufall(8140 + v);
  final p = Float64List(_n(0.28));
  _stoss(p, z, 0.002, 0.9, 0.013, [Filter.tief(520), Filter.hoch(60)], an: 0.003);
  _koerper(p, z, 0.004, 0.3, const [(92, 1, 0.07), (150, 0.7, 0.06)]);
  final auf = 0.085 + 0.01 * z.naechste();
  _stoss(p, z, auf, 0.3, 0.008, [Filter.band(900, q: 0.7)], an: 0.004);
  _stoss(p, z, auf + 0.09, 0.09, 0.005, [Filter.band(2300, q: 0.9)], an: 0.002);
  return _fuss(p);
}

/// Hundepfoten: Krallen, immer zwei beinahe zugleich.
Bus _gangPfote(int v) {
  final z = KlangZufall(8160 + v);
  final p = Float64List(_n(0.18));
  for (final ab in [0.002, 0.026 + 0.02 * z.naechste()]) {
    for (var k = 0; k < 3; k++) {
      final t = ab + 0.0045 * k * z.naechste();
      _stoss(p, z, t, 0.4, 0.0008, [Filter.hoch(2200)]);
      _koerper(p, z, t, 0.2, const [(2450, 1, 0.012), (3900, 0.6, 0.009)], streu: 0.1);
    }
    _stoss(p, z, ab, 0.4, 0.007, [Filter.tief(700)]);
  }
  return _fuss(p);
}

/// Kindersandalen: leicht und schnell, die Schnalle klickt mit.
Bus _gangSandale(int v) {
  final z = KlangZufall(8180 + v);
  final p = Float64List(_n(0.24));
  _stoss(p, z, 0.002, 0.9, 0.0035, [Filter.band(1150, q: 0.6)]);
  _koerper(p, z, 0.002, 0.4, const [(330, 1, 0.035), (610, 0.7, 0.028), (1180, 0.4, 0.02)], streu: 0.06);
  final schnalle = 0.05 + 0.02 * z.naechste();
  _koerper(p, z, schnalle, 0.13, const [(4200, 1, 0.05), (6350, 0.7, 0.04)], streu: 0.03);
  return _fuss(p);
}

/// Neue Lederschuhe: ordentlich aufgesetzt, und dann knarzen sie.
Bus _gangLeder(int v) {
  final z = KlangZufall(8200 + v);
  final p = Float64List(_n(0.46));
  _stoss(p, z, 0.002, 0.7, 0.0025, [Filter.tief(3200), Filter.hoch(200)]);
  _boden(p, z, 0.002, 0.6);
  _boden(p, z, 0.095, 0.22);
  final tief = v.isOdd ? 540.0 : 610.0;
  _angel(p, z, 0.13, 0.2, 0.34, 55, 130, [(tief, 1, 0.014), (tief * 1.9, 0.8, 0.012), (tief * 3.3, 0.4, 0.008)]);
  return _fuss(p);
}

/// Stiefel mit Schnallen: Es klirrt bei jedem Schritt ein wenig nach.
Bus _gangSporn(int v) {
  final z = KlangZufall(8220 + v);
  final p = Float64List(_n(0.5));
  _boden(p, z, 0.002, 0.8);
  _boden(p, z, 0.11, 0.3);
  for (var k = 0; k < 5; k++) {
    _koerper(p, z, 0.02 + 0.042 * k + 0.02 * z.naechste(), 0.3 * math.exp(-k / 2.6), const [(2310, 1, 0.12), (3720, 0.8, 0.09), (5480, 0.5, 0.06)], streu: 0.05);
  }
  return _fuss(p);
}

/// Ein Handwagen: Das Rad quietscht einmal je Umdrehung, der Boden rumpelt darunter.
Bus _gangRad(int v) {
  final z = KlangZufall(8240 + v);
  const lang = 0.62;
  final p = Float64List(_n(lang)), tief = Filter.tief(260), w = Wanderer(z, 18), s = Schwinger(), bp = Filter.band(1900, q: 2);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, kante = math.min(1.0, math.min(u, 1 - u) * 9);
    final q = math.max(0.0, math.sin(math.pi * (u - 0.15) / 0.4));
    p[i] = kante * (2.4 * tief.schritt(z.rauschen()) * (0.6 + 0.4 * w.schritt()) + (u > 0.15 && u < 0.55 ? 0.16 * q * bp.schritt(s.saege(930 + (v.isOdd ? 90 : 0) + 210 * q)) : 0));
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.1, ziel: 0.6);
}

/// Auf Socken: beinahe nichts, nur die Diele merkt es.
Bus _gangSocke(int v) {
  final z = KlangZufall(8260 + v);
  final p = Float64List(_n(0.32));
  _stoss(p, z, 0.0, 0.7, 0.022, [Filter.tief(340), Filter.hoch(50)], an: 0.01);
  _stoss(p, z, 0.05, 0.12, 0.04, [Filter.band(1300, q: 0.6)], an: 0.03);
  if (v == 4) _angel(p, z, 0.08, 0.16, 0.16, 40, 80, const [(470, 1, 0.03), (820, 0.6, 0.02)]);
  return _fuss(p);
}

// --- Türen ---------------------------------------------------------------------------------

/// Eine Tür, die man nicht heimlich öffnet.
Bus _tuerQuietsch(int v) {
  final z = KlangZufall(8300 + v);
  final p = Float64List(_n(1.35)), tief = v == 1 ? 690.0 : 560.0;
  _stoss(p, z, 0.002, 0.4, 0.002, [Filter.band(1700, q: 0.7)]);
  _angel(p, z, 0.05, 0.72, 0.3, 120, 330, [(tief, 1, 0.02), (tief * 2.02, 0.9, 0.018), (tief * 3.05, 0.6, 0.014), (tief * 4.9, 0.3, 0.008)]);
  _stoss(p, z, 0.95, 0.6, 0.012, [Filter.tief(600)], an: 0.002);
  _koerper(p, z, 0.95, 0.5, const [(82, 1, 0.14), (146, 0.8, 0.1), (260, 0.5, 0.07)]);
  return _raum(p, raum: _gang, hall: 0.18, nach: 0.5, ziel: 0.62);
}

/// Die Ladentür mit der Glocke an der Feder.
Bus _tuerGlocke(int v) {
  final z = KlangZufall(8320 + v);
  final p = Float64List(_n(1.7));
  _stoss(p, z, 0.002, 0.4, 0.002, [Filter.band(1900, q: 0.7)]);
  var t = 0.05;
  for (var k = 0; k < 6; k++) {
    _koerper(p, z, t, 0.5 * math.exp(-k / 2.4), const [(2093, 1, 0.75), (4190, 0.5, 0.5), (5580, 0.35, 0.35), (7900, 0.15, 0.2)], streu: 0.004);
    t += 0.085 + 0.02 * k + 0.02 * z.naechste();
  }
  _stoss(p, z, 0.98, 0.45, 0.01, [Filter.tief(900)], an: 0.002);
  _koerper(p, z, 0.98, 0.35, const [(118, 1, 0.1), (212, 0.7, 0.07), (390, 0.4, 0.05)]);
  return _raum(p, raum: _gang, hall: 0.14, nach: 0.5, ziel: 0.6);
}

/// Eine Pendeltür: Sie schwingt dreimal nach, immer kürzer.
Bus _tuerPendel(int v) {
  final z = KlangZufall(8340 + v);
  final p = Float64List(_n(1.6));
  var t = 0.03, a = 1.0;
  for (var k = 0; k < 5; k++) {
    _stoss(p, z, t, 0.26 * a, 0.05, [Filter.band(420, q: 0.6)], an: 0.05, rosa: true);
    _stoss(p, z, t + 0.08, 0.42 * a, 0.005, [Filter.tief(1300)]);
    _koerper(p, z, t + 0.08, 0.36 * a, const [(134, 1, 0.07), (251, 0.7, 0.05), (520, 0.35, 0.03)], streu: 0.05);
    t += 0.33 - 0.035 * k;
    a *= 0.66;
  }
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.35, ziel: 0.6);
}

/// Eine Abteiltür: Rollen in der Schiene, dann rastet sie ein.
Bus _tuerSchieb(int v) {
  final z = KlangZufall(8360 + v);
  final p = Float64List(_n(0.95)), bp = Filter.band(700, q: 0.5), hell = Filter.band(2600, q: 0.8), w = Wanderer(z, 70);
  _stoss(p, z, 0.002, 0.5, 0.002, [Filter.band(2300, q: 0.7)]);
  final n = _n(0.52);
  for (var i = 0; i < n; i++) {
    final u = i / n, x = z.rauschen();
    p[_n(0.05) + i] += (0.8 * bp.schritt(x) + 0.2 * hell.schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 1.3)), 0.7) * (0.5 + 0.5 * w.schritt()) * (0.8 + 0.2 * math.sin(2 * math.pi * 31 * i / musikRate));
  }
  _stoss(p, z, 0.59, 0.9, 0.004, [Filter.band(1500, q: 0.6)]);
  _koerper(p, z, 0.59, 0.6, const [(188, 1, 0.08), (420, 0.7, 0.06), (1260, 0.4, 0.04), (2450, 0.3, 0.03)]);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.3, ziel: 0.65);
}

/// Eine Kellertür aus Eisen: ein Griff, viel Gewicht.
Bus _tuerEisen(int v) {
  final z = KlangZufall(8380 + v);
  final p = Float64List(_n(1.7));
  const blech = [(61.0, 1.0, 0.7), (97.0, 0.8, 0.6), (163.0, 0.7, 0.5), (274.0, 0.5, 0.4), (431.0, 0.4, 0.3), (742.0, 0.25, 0.22), (1310.0, 0.15, 0.14)];
  _stoss(p, z, 0.002, 0.5, 0.003, [Filter.band(1300, q: 0.7)]);
  _koerper(p, z, 0.002, 0.25, const [(640, 1, 0.09), (1480, 0.7, 0.06), (2790, 0.4, 0.04)]);
  _angel(p, z, 0.12, 0.6, 0.12, 28, 60, const [(210, 1, 0.05), (390, 0.8, 0.04), (820, 0.4, 0.03)]);
  _stoss(p, z, 0.92, 1, 0.012, [Filter.tief(800)]);
  _koerper(p, z, 0.92, 0.8, blech, streu: 0.03);
  return _raum(p, raum: _gang, hall: 0.24, nach: 0.9, ziel: 0.7);
}

// --- Was jemand tut, ohne es zu merken ----------------------------------------------------------

/// Ein Schlüsselbund, der am Gürtel schaukelt.
Bus _eigenSchluessel(int v) {
  final z = KlangZufall(8400 + v);
  final p = Float64List(_n(0.75));
  for (var k = 0; k < 13; k++) {
    final ab = 0.01 + 0.42 * math.pow(z.naechste(), 1.2);
    _stoss(p, z, ab, 0.14, 0.0008, [Filter.hoch(3000)]);
    _koerper(p, z, ab, 0.2 * (0.4 + 0.6 * z.naechste()), const [(2740, 1, 0.11), (4310, 0.8, 0.08), (6120, 0.5, 0.05), (1630, 0.25, 0.06)], streu: 0.12);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.55);
}

/// Drei dünne Armreifen am selben Handgelenk.
Bus _eigenReif(int v) {
  final z = KlangZufall(8420 + v);
  final p = Float64List(_n(0.9));
  for (final (k, t) in [0.005, 0.09, 0.15, 0.27, 0.36].indexed) {
    _koerper(p, z, t + 0.02 * z.naechste(), 0.34 * math.exp(-k / 3.5), [(3350.0 + 260 * (k % 3), 1, 0.42), (6900.0 + 410 * (k % 3), 0.5, 0.25), (9400, 0.2, 0.12)], streu: 0.006);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.25, ziel: 0.45);
}

const _mundO = [(430.0, 1.0), (880.0, 0.55), (2500.0, 0.14)], _mundM = [(260.0, 1.0), (1000.0, 0.16), (2200.0, 0.07)], _mundI = [(320.0, 0.8), (2050.0, 0.6), (2800.0, 0.35)];

/// Ein Laut aus einem Mund: Stimmbänder von [von] nach [bis] Hertz, dazu [hauch] Luft.
void _kehle(Float64List p, KlangZufall z, double ab, double dauer, double a, double von, double bis, List<(double, double)> mund, {double hauch = 0.15, double rau = 0, double beben = 0}) {
  final s = Schwinger(), filter = [for (final (f, _) in mund) Filter.band(f, q: 5)], w = Wanderer(z, 30), luft = Filter.hoch(700);
  final i0 = _n(ab), n = _n(dauer);
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final u = i / n, t = i / musikRate;
    final f = (von + (bis - von) * u) * (1 + 0.012 * w.schritt() + beben * math.sin(2 * math.pi * 5.6 * t));
    var x = s.saege(f) * (1 - rau + rau * (math.sin(math.pi * f * t) > 0 ? 1 : 0.15)) + hauch * z.rauschen();
    var y = 0.05 * luft.schritt(hauch * z.rauschen());
    for (final (k, (_, g)) in mund.indexed) {
      y += g * filter[k].schritt(x);
    }
    x = y;
    p[i0 + i] += a * x * math.min(1, math.min(u / 0.12, (1 - u) / 0.25));
  }
}

/// Jemand räuspert sich, kurz und doppelt.
Bus _eigenRaeusper(int v) {
  final z = KlangZufall(8440 + v);
  final p = Float64List(_n(0.85)), tief = v == 1 ? 104.0 : 118.0;
  _kehle(p, z, 0.02, 0.2, 0.8, tief, tief * 0.86, _mundO, hauch: 0.8, rau: 0.8);
  _kehle(p, z, 0.31, 0.34, 1, tief * 1.05, tief * 0.78, _mundO, hauch: 0.7, rau: 0.85);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.6);
}

/// Ein kleiner Pfiff durch die Zähne, zwei Töne hinauf.
Bus _eigenPfiff(int v) {
  final z = KlangZufall(8460 + v);
  final p = Float64List(_n(0.9)), luft = Filter.band(2100, q: 2.4);
  var phase = 0.0;
  for (final (ab, dauer, von, bis) in v == 1 ? const [(0.02, 0.22, 1175.0, 1175.0), (0.27, 0.42, 1568.0, 1585.0)] : const [(0.02, 0.16, 1568.0, 1568.0), (0.2, 0.16, 1319.0, 1319.0), (0.38, 0.4, 1760.0, 1745.0)]) {
    final n = _n(dauer);
    for (var i = 0; i < n; i++) {
      final u = i / n, t = i / musikRate;
      phase += 2 * math.pi * (von + (bis - von) * u) * (1 + 0.006 * math.sin(2 * math.pi * 5.4 * t) - 0.05 * math.exp(-t / 0.018)) / musikRate;
      p[_n(ab) + i] += math.min(1, math.min(u / 0.08, (1 - u) / 0.2)) * (0.6 * math.sin(phase) + 0.05 * math.sin(2 * phase) + 0.3 * luft.schritt(z.rauschen()));
    }
  }
  return _raum(p, raum: _kammer, hall: 0.2, nach: 0.25, ziel: 0.5);
}

/// Ein Schnupfen, der nicht weggeht.
Bus _eigenSchnief(int v) {
  final z = KlangZufall(8480 + v);
  final p = Float64List(_n(0.6)), bp = Filter.band(1500, q: 0.9), hp = Filter.hoch(600);
  for (final (ab, dauer, a) in v == 1 ? const [(0.01, 0.2, 0.8), (0.26, 0.26, 1.0)] : const [(0.01, 0.34, 1.0)]) {
    final n = _n(dauer);
    for (var i = 0; i < n; i++) {
      final u = i / n;
      if (i % 64 == 0) bp.stimme(Filter.band(1100 + 1700 * u, q: 0.9));
      p[_n(ab) + i] += a * hp.schritt(bp.schritt(z.rauschen())) * math.pow(math.sin(math.pi * u), 0.8) * (0.75 + 0.25 * math.sin(2 * math.pi * 46 * i / musikRate));
    }
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.1, ziel: 0.5);
}

/// Drei Töne mit geschlossenem Mund, immer dieselben drei.
Bus _eigenSummt(int v) {
  final z = KlangZufall(8500 + v);
  final p = Float64List(_n(1.35)), f = v == 1 ? 196.0 : 220.0;
  for (final (k, (ab, dauer, st)) in const [(0.02, 0.3, 0.0), (0.34, 0.26, 4.0), (0.62, 0.62, 2.0)].indexed) {
    final h = f * math.pow(2, st / 12);
    _kehle(p, z, ab, dauer, 0.9, h * (k == 0 ? 0.96 : 0.99), h, _mundM, hauch: 0.05, beben: k == 2 ? 0.008 : 0);
  }
  return _raum(p, raum: _kammer, hall: 0.18, nach: 0.2, ziel: 0.55);
}

/// Jemand kichert und hält sich die Hand vor den Mund.
Bus _eigenKicher(int v) {
  final z = KlangZufall(8520 + v);
  final p = Float64List(_n(0.95));
  var t = 0.02;
  for (var k = 0; k < 5; k++) {
    final f = (v == 1 ? 410.0 : 365.0) * (1 + 0.09 * math.sin(1.7 * k)) * (1 - 0.03 * k);
    _kehle(p, z, t, 0.085, 0.9 * math.exp(-k / 5), f * 1.08, f * 0.9, _mundI, hauch: 0.7);
    t += 0.13 + 0.015 * z.naechste();
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.5);
}

/// Kleingeld in einer tiefen Tasche.
Bus _eigenKleingeld(int v) {
  final z = KlangZufall(8540 + v);
  final p = Float64List(_n(0.6)), stoff = Filter.tief(5200);
  for (var k = 0; k < 11; k++) {
    final ab = 0.01 + 0.36 * z.naechste();
    _koerper(p, z, ab, 0.3 * (0.3 + 0.7 * z.naechste()), const [(3900, 1, 0.045), (5650, 0.8, 0.035), (7400, 0.4, 0.02)], streu: 0.1);
  }
  stoff.lauf(p);
  _stoss(p, z, 0.0, 0.2, 0.12, [Filter.band(900, q: 0.6)], an: 0.08);
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.08, ziel: 0.5);
}

/// Der Deckel einer Taschenuhr: auf, ein Blick, zu.
Bus _eigenDeckel(int v) {
  final z = KlangZufall(8560 + v);
  final p = Float64List(_n(1.1));
  const silber = [(3480.0, 1.0, 0.09), (5230.0, 0.8, 0.07), (8100.0, 0.4, 0.04)];
  _stoss(p, z, 0.004, 0.6, 0.0009, [Filter.hoch(2400)]);
  _koerper(p, z, 0.004, 0.3, silber);
  for (var k = 0; k < 3; k++) {
    _stoss(p, z, 0.16 + 0.2 * k, 0.07, 0.0009, [Filter.band(4200, q: 1)]);
  }
  final zu = v == 1 ? 0.78 : 0.84;
  _stoss(p, z, zu, 1, 0.0016, [Filter.band(2600, q: 0.6)]);
  _koerper(p, z, zu, 0.5, silber, streu: 0.04);
  _koerper(p, z, zu, 0.3, const [(720, 1, 0.03), (1340, 0.6, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.13, nach: 0.16, ziel: 0.55);
}

/// Ein Seufzer: viel Luft, wenig Stimme.
Bus _eigenSeufzt(int v) {
  final z = KlangZufall(8580 + v);
  final p = Float64List(_n(1.1)), f = v == 1 ? 210.0 : 132.0;
  _stoss(p, z, 0.0, 0.16, 0.05, [Filter.band(1900, q: 0.7)], an: 0.16);
  _kehle(p, z, 0.3, 0.68, 0.8, f * 1.12, f * 0.74, _mundO, hauch: 1.1);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.18, ziel: 0.45);
}

/// Ein Knie, das beim Aufstehen knackt, zweimal.
Bus _eigenKnie(int v) {
  final z = KlangZufall(8600 + v);
  final p = Float64List(_n(0.4));
  for (final (ab, a) in [(0.004, 1.0), (0.13 + 0.03 * v, 0.6)]) {
    _stoss(p, z, ab, a, 0.0012, [Filter.band(1500, q: 0.8)]);
    _koerper(p, z, ab, 0.7 * a, const [(980, 1, 0.012), (1720, 0.7, 0.009), (410, 0.5, 0.016)], streu: 0.05);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.1, ziel: 0.6);
}

/// Ein Bonbon wird ausgewickelt, sehr leise, also sehr laut.
Bus _eigenBonbon(int v) {
  final z = KlangZufall(8620 + v);
  final p = Float64List(_n(1.05));
  for (var k = 0; k < 85; k++) {
    final u = z.naechste(), ab = 0.02 + 0.9 * u;
    _korn(p, z, ab, 0.4 * math.pow(z.naechste(), 2.5) * (0.5 + 0.5 * math.sin(2 * math.pi * 2.6 * u + v)).abs(), 3200, 9800, 0.004);
  }
  return _raum(p, raum: _kammer, hall: 0.07, nach: 0.08, ziel: 0.5);
}

// --- Dinge -------------------------------------------------------------------------------------

/// Die Ladenkasse: eine Taste, eine Glocke, die Lade springt vor.
Bus _dingLade(int v) {
  final z = KlangZufall(8700 + v);
  final p = Float64List(_n(1.35));
  _stoss(p, z, 0.002, 0.7, 0.003, [Filter.band(1200, q: 0.6)]);
  _koerper(p, z, 0.002, 0.4, const [(310, 1, 0.05), (820, 0.7, 0.04), (1900, 0.4, 0.03)]);
  _koerper(p, z, 0.12, 0.6, const [(2637, 1, 0.8), (5290, 0.45, 0.5), (7100, 0.2, 0.3)], streu: 0.003);
  _stoss(p, z, 0.17, 0.3, 0.05, [Filter.band(800, q: 0.6)], an: 0.03);
  _stoss(p, z, 0.29, 0.8, 0.005, [Filter.tief(2000)]);
  _koerper(p, z, 0.29, 0.6, const [(122, 1, 0.09), (240, 0.8, 0.07), (560, 0.5, 0.04)]);
  for (var k = 0; k < 9; k++) {
    _korn(p, z, 0.3 + 0.14 * z.naechste(), 0.16 * z.naechste(), 3400, 7600, 0.04);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.3, ziel: 0.62);
}

/// Zwei Schnappschlösser eines Koffers.
Bus _dingKoffer(int v) {
  final z = KlangZufall(8720 + v);
  final p = Float64List(_n(0.7));
  for (final (ab, a) in [(0.004, 1.0), (0.2 + 0.05 * v, 0.85)]) {
    _stoss(p, z, ab, 0.9 * a, 0.0014, [Filter.band(2300, q: 0.6)]);
    _koerper(p, z, ab, 0.5 * a, const [(1310, 1, 0.05), (2240, 0.8, 0.045), (3960, 0.5, 0.03)], streu: 0.05);
    _koerper(p, z, ab, 0.4 * a, const [(168, 1, 0.06), (322, 0.6, 0.04)]);
  }
  return _raum(p, raum: _kammer, hall: 0.13, nach: 0.16, ziel: 0.62);
}

/// Eine Tasse kommt auf ihre Untertasse.
Bus _dingTasse(int v) {
  final z = KlangZufall(8740 + v);
  final p = Float64List(_n(0.6));
  for (final (ab, a) in [(0.004, 1.0), (0.055 + 0.01 * v, 0.45), (0.095 + 0.01 * v, 0.2)]) {
    _stoss(p, z, ab, 0.4 * a, 0.001, [Filter.hoch(2200)]);
    _koerper(p, z, ab, 0.5 * a, const [(1870, 1, 0.13), (3240, 0.8, 0.1), (5070, 0.5, 0.07), (7300, 0.25, 0.04)], streu: 0.02);
  }
  return _raum(p, raum: _kammer, hall: 0.13, nach: 0.16, ziel: 0.55);
}

/// Ein Korken verlässt eine Flasche.
Bus _dingKorken(int v) {
  final z = KlangZufall(8760 + v);
  final p = Float64List(_n(0.75));
  _angel(p, z, 0.01, 0.2, 0.12, 90, 190, const [(1450, 1, 0.008), (2300, 0.6, 0.006)]);
  final ab = 0.26, n = _n(0.09), s = Schwinger();
  _stoss(p, z, ab, 1, 0.003, [Filter.tief(2600)]);
  for (var i = 0; i < n; i++) {
    final u = i / n;
    p[_n(ab) + i] += 0.28 * math.exp(-u * 3.4) * s.saege(330 + 420 * u);
  }
  _koerper(p, z, ab, 1, const [(410, 1, 0.09), (820, 0.35, 0.05)], streu: 0.02);
  for (var k = 0; k < 8; k++) {
    _koerper(p, z, 0.42 + 0.028 * k, 0.1 * math.exp(-k / 6), [(520.0 + 34 * k, 1, 0.02)], streu: 0.05);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.7);
}

/// Ein dickes Buch wird zugeklappt.
Bus _dingBuch(int v) {
  final z = KlangZufall(8780 + v);
  final p = Float64List(_n(0.5));
  _papier(p, z, 0.0, 0.14, a: 0.35, knitter: 0.3);
  _stoss(p, z, 0.13, 1.2, 0.008, [Filter.tief(1500), Filter.hoch(60)]);
  _stoss(p, z, 0.13, 0.35, 0.02, [Filter.band(700, q: 0.5)], an: 0.002);
  _koerper(p, z, 0.13, 0.7, const [(92, 1, 0.1), (164, 0.8, 0.08), (290, 0.4, 0.05)]);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.75);
}

/// Eine Holzleiter wird angelehnt: zwei Holme, einer nach dem anderen.
Bus _dingLeiter(int v) {
  final z = KlangZufall(8800 + v);
  final p = Float64List(_n(0.9));
  _stoss(p, z, 0.0, 0.2, 0.14, [Filter.band(600, q: 0.5)], an: 0.1);
  for (final (ab, a) in [(0.34, 0.8), (0.43, 1.0), (0.52, 0.3)]) {
    _stoss(p, z, ab, 0.7 * a, 0.0025, [Filter.band(1200, q: 0.6)]);
    _koerper(p, z, ab, 0.7 * a, const [(236, 1, 0.1), (478, 0.8, 0.08), (930, 0.5, 0.05), (1720, 0.25, 0.03)], streu: 0.05);
  }
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.3, ziel: 0.62);
}

/// Ein Schiebefenster geht hoch, und draußen ist Luft.
Bus _dingFenster(int v) {
  final z = KlangZufall(8820 + v);
  final p = Float64List(_n(1.5)), bp = Filter.band(520, q: 0.5), n = _n(0.42), draussen = Filter.band(700, q: 0.4);
  for (var i = 0; i < n; i++) {
    final u = i / n;
    p[i] += 0.6 * bp.schritt(z.rauschen()) * math.sin(math.pi * u) * (0.7 + 0.3 * math.sin(2 * math.pi * 38 * i / musikRate));
  }
  _stoss(p, z, 0.42, 0.8, 0.004, [Filter.tief(2200)]);
  _koerper(p, z, 0.42, 0.5, const [(174, 1, 0.08), (356, 0.7, 0.06), (1480, 0.4, 0.05), (2620, 0.3, 0.04)]);
  final m = _n(1.05);
  for (var i = 0; i < m; i++) {
    final u = i / m;
    p[_n(0.4) + i] += 0.3 * draussen.schritt(z.rauschen()) * math.min(1, u / 0.15) * (1 - u);
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.6);
}

/// Eine schwere Kiste rutscht ein Stück über die Dielen.
Bus _dingKiste(int v) {
  final z = KlangZufall(8840 + v);
  final p = Float64List(_n(0.95)), bp = Filter.band(300, q: 0.5), mitte = Filter.band(1100, q: 0.6), w = Wanderer(z, 60), n = _n(0.62);
  for (var i = 0; i < n; i++) {
    final u = i / n, x = z.rauschen();
    p[i] += (1.2 * bp.schritt(x) + 0.35 * mitte.schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 0.8)), 0.6) * (0.45 + 0.55 * w.schritt());
  }
  _angel(p, z, 0.05, 0.5, 0.1, 35, 70, const [(240, 1, 0.03), (520, 0.7, 0.02)]);
  _stoss(p, z, 0.63, 0.8, 0.009, [Filter.tief(700)]);
  _koerper(p, z, 0.63, 0.6, _dielen);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.68);
}

/// Ein Wasserhahn: auf, kurz laufen, zu.
Bus _dingHahn(int v) {
  final z = KlangZufall(8860 + v);
  final p = Float64List(_n(1.9)), bp = Filter.band(2400, q: 0.5), becken = Filter.band(480, q: 0.8), n = _n(1.35), w = Wanderer(z, 24);
  _angel(p, z, 0.0, 0.12, 0.2, 90, 160, const [(1900, 1, 0.01), (3100, 0.6, 0.008)]);
  for (var i = 0; i < n; i++) {
    final u = i / n, x = z.rauschen();
    p[_n(0.1) + i] += (0.4 * bp.schritt(x) + 0.9 * becken.schritt(x)) * math.min(1, math.min(u / 0.06, (1 - u) / 0.05)) * (0.75 + 0.25 * w.schritt());
  }
  for (final (k, ab) in [1.52, 1.72].indexed) {
    _koerper(p, z, ab, 0.4 - 0.15 * k, [(1150.0 + 160 * k, 1, 0.05), (2100, 0.4, 0.03)], streu: 0.02);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.55);
}

/// Ein Pendelschlag der Wanduhr: 1 ist Tick, 2 ist Tack.
Bus _dingPendel(int v) {
  final z = KlangZufall(8880 + v);
  final p = Float64List(_n(0.24)), f = v == 1 ? 1.0 : 0.8;
  _stoss(p, z, 0.002, 0.7, 0.0014, [Filter.band(1700 * f, q: 0.8)]);
  _koerper(p, z, 0.002, 0.6, [(640 * f, 1, 0.045), (1420 * f, 0.7, 0.035), (2510 * f, 0.35, 0.02), (215 * f, 0.6, 0.07)], streu: 0.01);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.16, ziel: 0.5);
}

/// Eine Klebestelle läuft über den Tonkopf.
Bus _dingSchnitt(int v) {
  final z = KlangZufall(8900 + v);
  final p = Float64List(_n(0.12));
  _stoss(p, z, 0.001, 0.7, 0.0012, [Filter.tief(5200)]);
  _stoss(p, z, 0.004, 0.3, 0.012, [Filter.tief(240)]);
  return _raum(p, ziel: 0.6);
}
