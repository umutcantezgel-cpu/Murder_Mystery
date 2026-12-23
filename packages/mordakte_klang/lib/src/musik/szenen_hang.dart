part of 'szenen.dart';

// Eine Nacht im Haus am Hang, in dem alle so tun, als schliefen sie: vier
// Messingrohre, ein Wäschewagen mit Husten, eine Uhr und ein Klavier, dem seit
// heute Abend ein C fehlt.

/// Das C von Herrn Habicht. Es klingt wie ein H und ist deshalb beleidigt.
Bus _schiefesC(KlangZufall z, double v, {double lang = 3.4}) {
  final b = Bus(_n(lang + 0.6), ring: false), f = _hz(60);
  // Drei Saiten je Ton, und jede ist anderer Meinung.
  for (final (cent, g) in const [(-78.0, 0.5), (-91.0, 0.42), (-66.0, 0.3)]) {
    b.mische(barklavier(f * math.pow(2, cent / 1200), lang, v, z), _n(0.01), g: g);
  }
  return b;
}

/// Weiter hinten im Haus spielt jemand einen einzigen Ton.
Bus _einton(KlangZufall z) {
  final b = _schiefesC(z, 0.42)..filtere([() => Filter.tief(1300)]);
  b.addiere(Raum.neu(2.2, vor: 0.05, dumpf: 0.6, samen: 1701).hall(b), 0.9);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// „Dieses C. Hören Sie das?“ Er drückt noch einmal, etwas fester.
Bus _schiefesCnah(KlangZufall z) {
  final b = Bus(_n(4.2), ring: false)
    ..mische(Probe.mono(_schiefesC(z, 0.5, lang: 1.3).l), 0)
    ..mische(Probe.mono(_schiefesC(z, 0.66, lang: 2.0).l), _n(1.35));
  b.addiere(Raum.neu(1.0, vor: 0.012, dumpf: 0.5, samen: 1702).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 1.0);
}

/// Er summt vier Töne, jeden ein bisschen zu tief, und es macht ihm nichts aus.
Bus _viertoene(KlangZufall z) {
  final p = _stimme(z, const [(48, 1.6, 'm'), (57, 1.6, 'm'), (53, 1.6, 'm'), (52, 2.6, 'm')], 0.62, tuer: 1900);
  // Alles ein Drittel zu tief: langsamer abgelesen.
  final q = Float64List(p.length);
  for (var i = 0; i < q.length; i++) {
    final s = i * 0.981, k = s.floor();
    q[i] = p[k] + (s - k) * (p[math.min(k + 1, p.length - 1)] - p[k]);
  }
  return _raum(q, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.5, samen: 1703), hall: 0.3, nach: 0.8);
}

/// Der Deckel über den Tasten geht zu, sehr vorsichtig. Alle Saiten merken es.
Bus _klavierdeckel(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _moden(p, z, 0.03, 0.06, const [(410, 1, 0.05), (980, 0.5, 0.03)]);
  _wusch(p, z, 0.05, 0.42, 0.05, Filter.band(900, q: 0.8), ein: 0.6);
  _stoss(p, z, 0.5, 0.7, 0.012, Filter.tief(340));
  _moden(p, z, 0.5, 0.35, const [(96, 1, 0.12), (188, 0.7, 0.08), (420, 0.3, 0.04)]);
  _moden(p, z, 0.5, 0.035, const [(65.4, 1, 1.7), (98, 0.9, 1.6), (130.8, 0.8, 1.5), (164.8, 0.6, 1.3), (246.9, 0.5, 1.1), (392, 0.3, 0.8)]);
  return _raum(p, raum: Raum.neu(1.1, vor: 0.014, dumpf: 0.5, samen: 1704), hall: 0.35, nach: 1.2);
}

/// Etwas fährt durch ein Messingrohr: Je näher, desto lauter und heller, und bei
/// jeder Muffe klackt es. [weg] dreht es um.
void _rohrfahrt(Float64List p, KlangZufall z, double ab, double lang, double a, {bool weg = false}) {
  final roll = Filter.band(240, q: 0.9), rohr = Filter.band(610, q: 3.2), hell = Filter.band(1750, q: 1.4), ruck = Wanderer(z, 9);
  for (var i = 0; i < _n(lang); i++) {
    final s = i / musikRate, u = weg ? 1 - s / lang : s / lang, nah = math.pow(u, 2.6), x = z.rauschen(), w = 0.75 + 0.25 * ruck.schritt();
    p[_n(ab) + i] += a * weich(s / 0.05) * w * (0.75 * roll.schritt(x) * (0.12 + 0.88 * nah) + 0.6 * rohr.schritt(x) * nah + 0.22 * hell.schritt(x) * nah * nah);
  }
  // Muffen, alle paar Meter eine. Was näher kommt, kommt dichter.
  for (var t = 0.18; t < lang - 0.05; t += 0.13 + 0.09 * z.naechste()) {
    final u = weg ? 1 - t / lang : t / lang, nah = math.pow(u, 2.2).toDouble();
    _moden(p, z, ab + t, 0.16 * a * (0.06 + nah), [(690 + 80 * z.naechste(), 1, 0.06), (1540, 0.6, 0.045), (2870, 0.35 * nah, 0.03)]);
  }
}

/// „Plopp“, und die Büchse liegt im Korb.
void _ploppt(Float64List p, KlangZufall z, double t, double a, {bool korb = true}) {
  var ph = 0.0;
  for (var i = 0; i < _n(0.12); i++) {
    final s = i / musikRate;
    ph += (210 + 1500 * s) / musikRate;
    p[_n(t) + i] += 0.9 * a * math.sin(zweiPi * ph) * weich(s / 0.002) * math.exp(-s / 0.028);
  }
  _stoss(p, z, t, 0.5 * a, 0.012, Filter.band(700, q: 0.8));
  if (!korb) return;
  for (final (dt, g) in const [(0.21, 1.0), (0.33, 0.5), (0.41, 0.3), (0.46, 0.18)]) {
    _moden(p, z, t + dt, 0.3 * a * g, [(830 + 40 * z.naechste(), 1, 0.12), (2140, 0.6, 0.08), (3920, 0.35, 0.05)]);
    _stoss(p, z, t + dt, 0.25 * a * g, 0.02, Filter.band(1500, q: 0.6));
  }
}

/// Rohrpost: Es rumpelt, wird lauter und macht Plopp.
Bus _rohrpost(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _rohrfahrt(p, z, 0.02, 3.1, 0.9);
  _ploppt(p, z, 3.14, 0.75);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.016, dumpf: 0.45, samen: 1705), hall: 0.4, nach: 1.0);
}

/// Elfhundert Meter hinauf. Man hört ihr nach, bis nichts mehr zu hören ist.
Bus _rohrhinauf(KlangZufall z) {
  final p = Float64List(_n(8.2));
  // Klappe auf, Büchse hinein, Klappe zu, und die Luft nimmt sie.
  _moden(p, z, 0.03, 0.3, const [(520, 1, 0.09), (1310, 0.6, 0.06), (2700, 0.3, 0.04)]);
  _moden(p, z, 0.46, 0.26, const [(790, 1, 0.12), (2090, 0.6, 0.08), (3800, 0.3, 0.05)]);
  _moden(p, z, 0.98, 0.42, const [(480, 1, 0.1), (1240, 0.6, 0.06), (2600, 0.3, 0.04)]);
  _wusch(p, z, 1.05, 0.7, 0.35, Filter.band(1300, q: 0.6), ein: 0.12);
  _ploppt(p, z, 1.12, 0.5, korb: false);
  _rohrfahrt(p, z, 1.2, 6.8, 0.8, weg: true);
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.45, samen: 1706), hall: 0.45, nach: 1.4);
}

/// Ein Rad quietscht, die anderen drei schämen sich. [husten]: Aus den Laken
/// kommt noch etwas.
Float64List _wagen(KlangZufall z, double lang) {
  final p = Float64List(_n(lang + 0.4)), roll = Filter.band(170, q: 0.7), gummi = Filter.band(520, q: 1), ruck = Wanderer(z, 2.4);
  const runde = 0.86;
  for (var i = 0; i < _n(lang); i++) {
    final s = i / musikRate, x = z.rauschen();
    p[i] = weich(s / 0.5) * weich((lang - s) / 0.5) * (0.55 * roll.schritt(x) + 0.12 * gummi.schritt(x)) * (0.7 + 0.3 * ruck.schritt());
  }
  for (var k = 0; k * runde < lang - 0.5; k++) {
    final ab = 0.14 + k * runde, a = 0.055 * weich((k + 1) / 1.5), hoch = 1 + 0.02 * z.rauschen();
    var ph = 0.0;
    for (var i = 0; i < _n(0.34); i++) {
      final s = i / musikRate;
      ph += hoch * (1420 + 380 * math.sin(math.pi * s / 0.34) - 120 * s) / musikRate;
      p[_n(ab) + i] += a * math.pow(math.sin(math.pi * s / 0.34), 0.7) * (math.sin(zweiPi * ph) + 0.4 * math.sin(2 * zweiPi * ph) + 0.18 * math.sin(3 * zweiPi * ph));
    }
  }
  return p;
}

Bus _waeschewagen(KlangZufall z) => _raum(_wagen(z, 4.0), raum: Raum.neu(1.6, vor: 0.018, dumpf: 0.45, samen: 1707), hall: 0.4, nach: 1.0);

/// Durch das Radio hört man ein Zimmer: Rauschen, ein Stuhl, eine Seite, ein
/// Schluck, und die Tasse auf Holz. [ab] verschiebt alles.
void _zimmerImRadio(Float64List p, KlangZufall z, double ab) {
  // Der Stuhl.
  for (var k = 0; k < 9; k++) {
    _moden(p, z, ab + 0.9 + 0.045 * k + 0.02 * z.naechste(), 0.05 + 0.03 * z.naechste(), [(310.0 + 25 * k, 1, 0.03), (740.0 + 40 * k, 0.6, 0.02)]);
  }
  // Umblättern.
  _wusch(p, z, ab + 2.7, 0.42, 0.16, Filter.band(2600, q: 0.6), ein: 0.35);
  for (var t = 2.75; t < 3.15; t += 0.02 + 0.03 * z.naechste()) {
    _stoss(p, z, ab + t, 0.07 * z.naechste(), 0.002, Filter.hoch(3000));
  }
  // Die Tasse hebt ab, ein Schluck, und wieder hin, sehr leise.
  _moden(p, z, ab + 4.4, 0.05, const [(2150, 1, 0.07), (3480, 0.5, 0.05)]);
  _stoss(p, z, ab + 5.35, 0.1, 0.03, Filter.band(620, q: 2.4));
  _stoss(p, z, ab + 5.5, 0.07, 0.025, Filter.band(410, q: 2.6));
  _moden(p, z, ab + 6.5, 0.11, const [(420, 1, 0.05), (1180, 0.6, 0.05), (2150, 0.35, 0.08)]);
}

void _durchsRadio(Float64List p, KlangZufall z, {double rauschen = 0.016}) {
  final unten = Filter.hoch(240), oben = Filter.tief(3300), wand = Wanderer(z, 0.6);
  for (var i = 0; i < p.length; i++) {
    p[i] = oben.schritt(unten.schritt(p[i] + rauschen * (1 + 0.25 * wand.schritt()) * z.rauschen()));
  }
}

Bus _zimmerradio(KlangZufall z) {
  final p = Float64List(_n(7.6));
  _zimmerImRadio(p, z, 0);
  _durchsRadio(p, z);
  for (var i = 0; i < p.length; i++) {
    p[i] *= weich(i / musikRate / 0.4) * weich((7.6 - i / musikRate) / 0.8);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 1708), hall: 0.2, nach: 0.6);
}

/// Dreißig Leute in Bademänteln jubeln, so leise, wie es die Hausordnung
/// verlangt. Alle klatschen in Fäustlingen.
Bus _leiserjubel(KlangZufall z) {
  final b = Bus(_n(4.8), ring: false);
  for (var k = 0; k < 30; k++) {
    final p = Float64List(_n(1.5)), hell = 900 + 900 * z.naechste(), f = Filter.band(hell, q: 1.4), g = Filter.band(2.3 * hell, q: 1.2), lang = 0.7 + 0.6 * z.naechste();
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = z.rauschen();
      p[i] = 0.5 * math.pow(math.sin(math.pi * u), 0.8) * (f.schritt(x) + 0.5 * g.schritt(x)) * (0.75 + 0.25 * math.sin(zweiPi * 11 * i / musikRate));
    }
    b.mische(Probe.mono(p), _n(0.04 + 0.7 * math.pow(z.naechste(), 1.5)), g: 0.2, lage: 0.95 * z.rauschen());
    // Fäustlinge.
    final h = Float64List(_n(3.4)), takt = 0.19 + 0.09 * z.naechste();
    for (var t = 0.2 * z.naechste(); t < 2.4 + 0.8 * z.naechste(); t += takt * (0.92 + 0.16 * z.naechste())) {
      _stoss(h, z, t, 0.5 * (0.5 + 0.5 * z.naechste()), 0.012, Filter.band(330 + 120 * z.naechste(), q: 0.8));
    }
    b.mische(Probe.mono(h), _n(0.4 + 0.5 * z.naechste()), g: 0.32, lage: 0.95 * z.rauschen());
  }
  b.addiere(Raum.neu(1.3, vor: 0.015, dumpf: 0.55, samen: 1709).hall(b), 0.35);
  return b..blende(ein: 0.001, aus: 1.0);
}

/// Hinter der angelehnten Tür lachen zwei alte Damen, beinahe gleichzeitig.
Bus _zweilachen(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false)
    ..mische(gelaechter(z, 205, 5), _n(0.05), g: 0.4, lage: -0.2)
    ..mische(gelaechter(z, 232, 6), _n(0.2), g: 0.36, lage: 0.2)
    ..mische(gelaechter(z, 198, 3), _n(1.5), g: 0.2, lage: -0.2);
  b.filtere([() => Filter.tief(1250), () => Filter.tief(2400)]);
  b.addiere(Raum.neu(1.6, vor: 0.02, dumpf: 0.6, samen: 1710).hall(b), 0.6);
  return b..blende(ein: 0.001, aus: 0.9);
}

/// Sie schüttelt den Umschlag am Ohr, wie ein Ei: ein Blatt, und etwas Kleines
/// aus Metall mit einem Gelenk.
Bus _schuettelt(KlangZufall z) {
  final p = Float64List(_n(1.3));
  for (final (t, a) in const [(0.03, 1.0), (0.24, 0.85)]) {
    _wusch(p, z, t, 0.13, 0.26 * a, Filter.band(2300, q: 0.7), ein: 0.4);
    _stoss(p, z, t + 0.1, 0.3 * a, 0.005, Filter.band(1300, q: 0.8));
    _moden(p, z, t + 0.09, 0.1 * a, const [(3150, 1, 0.05), (5230, 0.7, 0.035), (7900, 0.3, 0.02)]);
    _moden(p, z, t + 0.12, 0.05 * a, const [(3420, 1, 0.04), (5700, 0.5, 0.03)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 1711), hall: 0.18, nach: 0.5);
}

/// Die Wählscheibe: aufziehen, loslassen, zurückschnurren. [ziffern] ist die Nummer.
Bus _waehlscheibe(KlangZufall z) {
  const ziffern = [4, 1, 7, 2];
  final p = Float64List(_n(6.4)), schnurr = Filter.band(1250, q: 0.9);
  var t = 0.05;
  for (final d in ziffern) {
    final auf = 0.16 + 0.045 * d, zu = 0.12 + 0.1 * d;
    for (var i = 0; i < _n(auf); i++) {
      final s = i / musikRate;
      p[_n(t) + i] += 0.05 * schnurr.schritt(z.rauschen()) * weich(s / 0.02) * weich((auf - s) / 0.02) * (0.7 + 0.3 * math.sin(zweiPi * 46 * s));
    }
    _moden(p, z, t + auf, 0.16, const [(1650, 1, 0.03), (3400, 0.5, 0.02)]);
    t += auf + 0.09;
    for (var k = 0; k < (zu / 0.033).round(); k++) {
      _moden(p, z, t + 0.033 * k, 0.055, [(980.0 + 30 * (k % 3), 1, 0.012), (2350, 0.6, 0.009)]);
    }
    for (var k = 0; k < d; k++) {
      _stoss(p, z, t + 0.04 + 0.1 * k, 0.09, 0.002, Filter.band(2700, q: 1));
    }
    _moden(p, z, t + zu, 0.2, const [(1420, 1, 0.05), (2980, 0.5, 0.03), (640, 0.5, 0.04)]);
    t += zu + 0.42;
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 1712), hall: 0.2, nach: 0.6);
}

/// Die Uhr tickt viermal, auf einem Band von neunzehnhunderteinundsechzig.
Bus _viermalticken(KlangZufall z) {
  final p = Float64List(_n(4.5));
  for (var k = 0; k < 4; k++) {
    _moden(p, z, 0.3 + k, 0.2, [(k.isEven ? 1340 : 1120, 1, 0.02), (2900, 0.5, 0.012), (410, 0.6, 0.03)]);
    _stoss(p, z, 0.3 + k, 0.1, 0.0015, Filter.hoch(2600));
  }
  _durchsRadio(p, z, rauschen: 0.022);
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 1713), hall: 0.2, nach: 0.5);
}

/// Es schnieft, und zwar auf beiden Seiten.
Bus _schniefen(KlangZufall z) {
  final b = Bus(_n(2.2), ring: false);
  for (final (t, hoch, telefon) in const [(0.03, 1.0, false), (0.85, 1.25, true)]) {
    final p = Float64List(_n(0.75));
    for (final (dt, lang, a) in const [(0.0, 0.26, 1.0), (0.36, 0.17, 0.7)]) {
      final f = Filter.band(1500 * hoch, q: 1.3), nass = Filter.band(3300 * hoch, q: 1.8);
      for (var i = 0; i < _n(lang); i++) {
        final u = i / _n(lang), x = z.rauschen();
        p[_n(dt) + i] += 0.5 * a * math.pow(u, 0.6) * weich((1 - u) / 0.12) * (f.schritt(x) + 0.6 * nass.schritt(x) * (0.6 + 0.4 * math.sin(zweiPi * 38 * i / musikRate)));
      }
    }
    if (telefon) {
      final schmal = [Filter.hoch(400), Filter.tief(2900)];
      for (var i = 0; i < p.length; i++) {
        for (final f in schmal) {
          p[i] = f.schritt(p[i]);
        }
      }
    }
    b.mische(Probe.mono(p), _n(t), g: telefon ? 0.8 : 0.6, lage: telefon ? 0.35 : -0.25);
  }
  b.addiere(Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 1714).hall(b), 0.2);
  return b..blende(ein: 0.001, aus: 0.5);
}

/// Zwei Münzen fallen aus einer Büchse in eine Hand. Ein Cent. Und noch ein Cent.
Bus _zweicent(KlangZufall z) {
  final p = Float64List(_n(2.6));
  void cent(double t, double a, double h) {
    _moden(p, z, t, 0.22 * a, [(4100 * h, 1, 0.16), (6950 * h, 0.7, 0.1), (9800 * h, 0.35, 0.06)]);
    _stoss(p, z, t, 0.05 * a, 0.001, Filter.hoch(5000));
  }

  // Sie klimpern noch in der Büchse.
  for (final (t, a, h) in const [(0.03, 0.5, 1.0), (0.13, 0.4, 1.06), (0.2, 0.45, 1.0), (0.34, 0.3, 1.06)]) {
    cent(t, a, h);
    _moden(p, z, t, 0.05 * a, const [(860, 1, 0.09), (2180, 0.5, 0.06)]);
  }
  for (final (t, h) in const [(1.0, 1.0), (1.75, 1.06)]) {
    _stoss(p, z, t, 0.3, 0.012, Filter.band(420, q: 0.8));
    cent(t, 0.35, h);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.02, dumpf: 0.8, samen: 1715), hall: 0.12, nach: 0.5);
}

// --- Was im Haus läuft -------------------------------------------------------------------

/// Herr Habicht gibt Bescheid, wo man gerade ist: einzelne Töne in großen
/// Abständen, und dazwischen tut er, als arbeite das Holz.
Bus einzeltoene() {
  final n = _n(52), z = KlangZufall(5611), b = Bus(n);
  for (final (t, midi, v) in const [(2.0, 45, 0.42), (13.5, 84, 0.34), (21.0, 60, 0.46), (22.6, 60, 0.36), (34.0, 66, 0.38), (44.5, 60, 0.44)]) {
    if (midi == 60) {
      b.mische(Probe.mono(_schiefesC(z, v, lang: 3.0).l), _n(t));
    } else {
      b.mische(barklavier(_hz(midi), 3.2, v, z), _n(t), g: 0.8);
    }
  }
  return _mono(b, -30);
}

/// Aus Heddas Radio kommt kein Programm. Es ist ein Zimmer.
Bus marcysZimmer() {
  final n = _n(38), z = KlangZufall(5613), b = Bus(n), p = Float64List(n);
  _zimmerImRadio(p, z, 1.5);
  _zimmerImRadio(p, z, 19.0);
  // Sie atmet. Alle vier Sekunden, und sie hat keine Eile.
  for (var t = 0.6; t < 36; t += 3.9 + 0.5 * z.naechste()) {
    _wusch(p, z, t, 1.1, 0.05, Filter.band(1250, q: 0.9), ein: 0.6);
    _wusch(p, z, t + 1.4, 1.4, 0.06, Filter.band(780, q: 0.9), ein: 0.25);
  }
  // Rauschen, das an der Naht nicht springt.
  final unten = Filter.hoch(240), oben = Filter.tief(3300), nn = _n(1.5), lang = n + nn, roh = Float64List(lang);
  for (var i = 0; i < lang; i++) {
    roh[i] = oben.schritt(unten.schritt((i < n ? p[i] : p[i - n]) + 0.014 * z.rauschen()));
  }
  for (var i = 0; i < n; i++) {
    final u = i < nn ? i / nn : 1.0;
    p[i] = i < nn ? roh[i] * math.sqrt(u) + roh[n + i] * math.sqrt(1 - u) : roh[i];
  }
  b.mische(Probe.mono(p), 0, g: 0.9);
  return _mono(b, -33);
}

/// Vier Rohre in der Kellerwand. Eins geht hinauf bis auf den Berg, und wenn
/// dort Wind ist, atmet es hier unten.
Bus rohrwand() {
  final n = _n(34), z = KlangZufall(5615), b = Bus(n);
  for (final (f, a, zug, versatz) in const [(98.0, 0.5, 2, 0.0), (147.0, 0.26, 3, 0.3), (220.5, 0.2, 5, 0.6), (131.0, 0.3, 1, 0.8)]) {
    final p = Float64List(n), rohr = Filter.band(f, q: 26), ober = Filter.band(3 * f, q: 20);
    // Zweimal herum, damit die Filter am Anfang schon schwingen.
    final rausch = [for (var i = 0; i < n; i++) z.rauschen()];
    for (var runde = 0; runde < 2; runde++) {
      for (var i = 0; i < n; i++) {
        final u = i / n, h = math.pow(0.5 + 0.5 * math.sin(zweiPi * (zug * u + versatz)), 2);
        p[i] = a * (0.12 + 0.88 * h) * (rohr.schritt(rausch[i]) + 0.35 * ober.schritt(rausch[i]));
      }
    }
    b.mische(Probe.mono(p), 0, g: 1.4);
  }
  // Weit oben klackt etwas, wie eine Büchse, die es sich anders überlegt.
  final k = Float64List(_n(1.2));
  _moden(k, z, 0.01, 0.12, const [(690, 1, 0.2), (1540, 0.5, 0.12)]);
  _moden(k, z, 0.3, 0.06, const [(690, 1, 0.2), (1540, 0.5, 0.12)]);
  b.mische(Probe.mono(k), _n(11.3), g: 0.6);
  b.mische(Probe.mono(k), _n(26.8), g: 0.35);
  return _mono(b, -31);
}
