part of 'szenen.dart';

// Die gespielten Anfänge der Kapitel 2 bis 12 (`lib/geschichte/ankunft/geschichte_….dart`): Jedes Geräusch läuft genau im
// Takt des Bilds. Wer dort eine Zeit ändert, zieht hier mit.

/// Papier, das sich einen Moment lang bewegt.
void _papierzug(Float64List p, KlangZufall z, double ab, double lang, double a, {double hell = 3400}) {
  _wusch(p, z, ab, lang, 0.5 * a, Filter.band(hell, q: 0.6), ein: 0.4);
  final n = (lang * 60).ceil();
  for (var k = 0; k < n; k++) {
    final t = ab + lang * z.naechste(), g = a * math.sin(math.pi * (t - ab) / lang) * z.naechste();
    _stoss(p, z, t, 0.5 * g, 0.0012, Filter.hoch(2600));
    _moden(p, z, t, 0.05 * g, [(2100 + 3200 * z.naechste(), 1, 0.012)]);
  }
}

/// Kapitel 2: In der Manteltasche liegt schwarzes Papier. Ein einzelner tiefer Ton, die erste Note des Motivs, und Luft
/// darum herum.
Bus _schwarzpapier(KlangZufall z) {
  final p = Float64List(_n(1.6)), b = Bus(_n(5.6), ring: false);
  _stoffreibt(p, z, 0.02, 0.4, 0.4);
  _papierzug(p, z, 0.36, 0.42, 0.6, hell: 2300);
  b.mische(Probe.mono(p), 0);
  b.mische(filzklavier(_hz(38), 3.6, 0.5, z), _n(0.72), g: 0.8, lage: -0.1);
  b.mische(filzklavier(_hz(50), 3.6, 0.36, z), _n(0.735), g: 0.5, lage: 0.1);
  b.mische(harmonium(_hz(62), 2.6, 0.22, z), _n(1.2), g: 0.16);
  b.addiere(Raum.neu(2.4, vor: 0.03, dumpf: 0.6, samen: 2101).hall(b), 0.5);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Kapitel 3: „Verzeihung.“ Auf der Säule wackelt eine Büste aus Gips, hin und her und immer schneller, und überlegt es
/// sich dann doch.
Bus _bueste(KlangZufall z) {
  final p = Float64List(_n(3.0));
  const gips = [(182.0, 1.0, 0.09), (371.0, 0.7, 0.06), (840.0, 0.4, 0.035), (1730.0, 0.2, 0.02)];
  _stoss(p, z, 0.42, 1.2, 0.02, Filter.tief(520));
  _moden(p, z, 0.42, 0.8, const [(96, 1, 0.16), (205, 0.8, 0.12), (520, 0.4, 0.06)]);
  var t = 0.78, d = 0.3;
  for (var k = 0; k < 13; k++) {
    final a = 0.62 * math.pow(0.86, k);
    _moden(p, z, t, a, [for (final (f, g, l) in gips) (f * (k.isEven ? 1 : 1.12), g, l)]);
    _stoss(p, z, t, 0.4 * a, 0.004, Filter.band(1300, q: 0.7));
    t += d;
    d *= 0.82;
  }
  // Zwei Hände halten sie fest, und ein bisschen Gips rieselt.
  _stoffreibt(p, z, t - 0.06, 0.2, 0.3);
  for (var k = 0; k < 9; k++) {
    _moden(p, z, t + 0.08 + 0.4 * z.naechste(), 0.03 * z.naechste(), [(3200 + 2500 * z.naechste(), 1, 0.01)]);
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.014, dumpf: 0.5, samen: 2102), hall: 0.3, nach: 0.9);
}

/// Kapitel 3: am Radio nach dem Sender drehen. Es pfeift, es rauscht, und dazwischen ist für einen Augenblick jemand da.
/// Beim vierten Mal ist es eine Frau, die gleich etwas sagen will.
Bus _sendersuche(KlangZufall z, int nr) {
  final lang = nr == 4 ? 2.2 : 1.5, p = Float64List(_n(lang)), wand = Wanderer(z, 5);
  final rausch = Filter.band(1900, q: 0.5), tief = Filter.tief(2900);
  final (treff, breit) = const [(0.75, 0.16), (0.9, 0.2), (0.62, 0.18), (1.35, 0.8)][nr - 1];
  double da(double s) => weich(1 - (s - treff).abs() / breit);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, w = tief.schritt(rausch.schritt(z.rauschen()));
    p[i] += 0.5 * w * (1 - 0.8 * da(s)) * (0.8 + 0.3 * wand.schritt());
  }
  // Der Überlagerungspfiff läuft durch null, genau auf dem Sender.
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, f = 2600 * (s - treff).abs() * (nr.isEven ? 1.3 : 0.9);
    ph += f / musikRate;
    p[i] += 0.065 * math.sin(zweiPi * ph) * weich(f / 90) * weich((2300 - f) / 900) * (1 - 0.6 * da(s));
  }
  final wer = Float64List(p.length);
  switch (nr) {
    case 1:
      for (final (k, m) in const [62, 65, 69, 74].indexed) {
        final q = akkordeon(_hz(m), 0.5, 0.6, z).l;
        for (var i = 0; i < q.length && _n(0.45 + 0.09 * k) + i < wer.length; i++) {
          wer[_n(0.45 + 0.09 * k) + i] += 0.5 * q[i];
        }
      }
    case 3:
      for (final (k, m) in const [81, 79, 77].indexed) {
        final q = celesta(_hz(m), 0.4, 0.7, z).l;
        for (var i = 0; i < q.length && _n(0.4 + 0.15 * k) + i < wer.length; i++) {
          wer[_n(0.4 + 0.15 * k) + i] += 0.7 * q[i];
        }
      }
    default:
      final q = murmeln(z, lang - 0.3, nr == 2 ? 118 : 205).l;
      for (var i = 0; i < q.length && _n(0.2) + i < wer.length; i++) {
        wer[_n(0.2) + i] += 0.8 * q[i];
      }
  }
  final eng = Filter.band(1100, q: 0.45), hoch = Filter.hoch(260);
  for (var i = 0; i < p.length; i++) {
    p[i] += 1.4 * hoch.schritt(eng.schritt(wer[i])) * da(i / musikRate);
  }
  for (var i = 0; i < _n(0.03); i++) {
    p[i] *= i / _n(0.03);
    p[p.length - 1 - i] *= i / _n(0.03);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.6, samen: 2103), hall: 0.12, nach: 0.35);
}

/// Kapitel 3: Zwei Schattenrisse liegen nebeneinander. Einmal ist ein Fund, D. Zweimal ist ein Muster, D und F.
Bus _muster(KlangZufall z) {
  final p = Float64List(_n(1.2)), b = Bus(_n(5.2), ring: false);
  _papierzug(p, z, 0.0, 0.34, 0.6, hell: 2400);
  _stoss(p, z, 0.32, 0.4, 0.008, Filter.tief(700));
  b.mische(Probe.mono(p), 0);
  for (final (t, m, a) in const [(0.34, 50, 0.6), (0.92, 53, 0.7)]) {
    b.mische(filzklavier(_hz(m), 3.4, a, z), _n(t), g: 0.8, lage: t < 0.5 ? -0.25 : 0.25);
    b.mische(filzklavier(_hz(m + 12), 3.0, 0.6 * a, z), _n(t + 0.012), g: 0.4, lage: t < 0.5 ? -0.2 : 0.2);
  }
  b.addiere(Raum.neu(2.4, vor: 0.03, dumpf: 0.6, samen: 2101).hall(b), 0.45);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Kapitel 4: Ein Finger auf die Taste. Es klackt, die Musik fällt in sich zusammen, und die Röhren summen noch ein wenig.
Bus _radioaus(KlangZufall z) {
  final p = Float64List(_n(2.9)), wer = Float64List(p.length);
  const aus = 0.42;
  for (final (k, m) in const [57, 62, 65].indexed) {
    final q = akkordeon(_hz(m), 0.6, 0.5, z).l;
    for (var i = 0; i < q.length && _n(0.01 * k) + i < _n(aus + 0.05); i++) {
      wer[_n(0.01 * k) + i] += 0.4 * q[i];
    }
  }
  final eng = Filter.band(900, q: 0.4), hoch = Filter.hoch(200);
  for (var i = 0; i < _n(aus + 0.05); i++) {
    final s = i / musikRate;
    p[i] += (1.1 * hoch.schritt(eng.schritt(wer[i])) + 0.02 * z.rauschen()) * weich(s / 0.12) * weich((aus + 0.045 - s) / 0.045);
  }
  _hebel(p, z, aus, 0.8);
  // Netzbrumm, der langsam vergeht, und warmes Glas, das tickt.
  for (var i = _n(aus); i < p.length; i++) {
    final s = i / musikRate - aus;
    p[i] += 0.05 * math.exp(-s / 0.55) * (math.sin(zweiPi * 100 * s) + 0.5 * math.sin(zweiPi * 200 * s + 0.4) + 0.2 * math.sin(zweiPi * 300 * s));
  }
  for (final t in const [1.15, 1.5, 2.02]) {
    _moden(p, z, t, 0.05, const [(3900, 1, 0.03), (6100, 0.5, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.008, dumpf: 0.5, samen: 2104), hall: 0.18, nach: 0.5);
}

/// Kapitel 5: Ein gerahmtes Bild wird umgedreht. Leinwand, Holz, Aufhängedraht.
Bus _bilddreht(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _wusch(p, z, 0.02, 0.5, 0.5, Filter.band(520, q: 0.8), ein: 0.5);
  _knarzt(p, z, 0.06, 0.36, 24, 0.16, f: 430);
  for (var k = 0; k < 5; k++) {
    _moden(p, z, 0.16 + 0.09 * k + 0.03 * z.naechste(), 0.06, const [(1460, 1, 0.16), (2930, 0.6, 0.1), (4390, 0.3, 0.06)]);
  }
  _stoss(p, z, 0.62, 0.8, 0.012, Filter.tief(640));
  _moden(p, z, 0.62, 0.4, const [(148, 1, 0.12), (322, 0.7, 0.08), (760, 0.4, 0.05)]);
  _moden(p, z, 0.66, 0.05, const [(1460, 1, 0.3), (2930, 0.5, 0.2)]);
  return _raum(p, raum: Raum.neu(2.0, vor: 0.02, dumpf: 0.6, samen: 2105), hall: 0.35, nach: 1.1);
}

/// Kapitel 10: Ein Schritt auf die Güterwaage. Das Blech gibt nach (0,42 s), der Zeiger schlägt aus und überlegt.
Bus _zeugenwaage(KlangZufall z) {
  final p = Float64List(_n(3.1));
  _stapft(p, z, 0.06, 0.5);
  _stoss(p, z, 0.42, 1.3, 0.018, Filter.tief(420));
  _moden(p, z, 0.42, 0.7, const [(71, 1, 0.36), (158, 0.8, 0.26), (402, 0.5, 0.18), (1130, 0.24, 0.1), (2470, 0.1, 0.06)]);
  _knarzt(p, z, 0.46, 0.4, 28, 0.2, f: 520);
  // Die Feder singt, und der Zeiger tickt über die Skala: weit, zurück, weniger weit, zurück.
  for (final (t, a) in const [(0.5, 0.2), (1.12, 0.12), (1.62, 0.07)]) {
    _moden(p, z, t, a, const [(232, 1, 0.7), (466, 0.5, 0.5), (1180, 0.2, 0.25)]);
  }
  for (var k = 0; k < 40; k++) {
    // Schwingung mit Dämpfung: Wo der Zeiger schnell ist, liegen die Ticks dicht.
    final u = k / 40, t = 0.55 + 1.75 * u, tempo = (math.cos(zweiPi * 1.7 * (t - 0.55)) * math.exp(-(t - 0.55) * 1.4)).abs();
    if (tempo < 0.1) continue;
    _moden(p, z, t + 0.008 * z.naechste(), 0.3 * tempo, [(2700 + 300 * z.rauschen(), 1, 0.016), (5200, 0.5, 0.01)]);
  }
  _moden(p, z, 2.42, 0.22, const [(1900, 1, 0.05), (3350, 0.6, 0.035), (760, 0.4, 0.05)]);
  return _raum(p, raum: Raum.neu(1.1, vor: 0.02, dumpf: 0.4, samen: 2106), hall: 0.2, nach: 0.7);
}

/// Kapitel 10: Der Frachtschein. Papier aus der Hand (0,15 s), der Stempel fällt (1,0 s), und ein Bleistift macht sein Kreuz
/// bei „stellt Fragen“ (1,5 bis 1,8 s).
Bus _frachtschein(KlangZufall z) {
  final p = Float64List(_n(2.5));
  _papierzug(p, z, 0.08, 0.4, 0.8);
  _stoss(p, z, 1.0, 1.4, 0.02, Filter.tief(560));
  _moden(p, z, 1.0, 0.7, const [(124, 1, 0.12), (268, 0.8, 0.08), (690, 0.5, 0.04)]);
  _stoss(p, z, 1.004, 0.5, 0.003, Filter.band(1700, q: 0.7));
  _wusch(p, z, 1.12, 0.09, 0.2, Filter.band(1200, q: 0.8), ein: 0.4);
  for (final t in const [1.5, 1.69]) {
    _stoss(p, z, t, 0.25, 0.002, Filter.band(2400, q: 0.8));
    _wusch(p, z, t, 0.13, 0.42, Filter.band(3300, q: 0.9), ein: 0.25);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.02, dumpf: 0.4, samen: 2106), hall: 0.16, nach: 0.6);
}

/// Kapitel 10: genau in der Mitte. Die Rolle schweigt, das Seil singt sehr leise, und von ganz unten kommt eine Glocke herauf.
Bus _inderhoehe(KlangZufall z) {
  final p = Float64List(_n(7.6));
  _seilsummen(p, z, 0, 1.4, (s) => weich((1.3 - s) / 1.1), (s) => 0.7 * weich(s / 0.2) * weich((1.4 - s) / 0.8));
  _hoehenwind(p, z, 0.4, 7.0, 0.17);
  _seilton(p, z, 0.7, 6.4, 73.4, 0.3);
  _seilton(p, z, 1.5, 5.2, 220, 0.09);
  for (final (t, auf, a) in const [(1.5, true, 0.045), (3.1, false, 0.035), (4.8, true, 0.026)]) {
    _quietscht(p, z, t, 0.8, a, auf ? 640 : 790, auf ? 800 : 620);
  }
  final unten = Float64List(_n(5.6));
  for (final (t, a) in const [(0.1, 1.0), (1.55, 0.8), (3.0, 0.65)]) {
    _talglocke(unten, z, t, a);
  }
  final fern = Filter.tief(900);
  for (var i = 0; i < unten.length && _n(1.7) + i < p.length; i++) {
    p[_n(1.7) + i] += 0.22 * fern.schritt(unten[i]);
  }
  return _raum(p, raum: Raum.neu(2.8, vor: 0.04, dumpf: 0.65, samen: 2107), hall: 0.5, nach: 1.2);
}

/// Kapitel 10: oben. Die Gondel läuft ein, bei 1,1 Sekunden rumpelt es, das große Rad dreht noch aus, und irgendwo tropft es
/// auf kaltes Eisen.
Bus _bergstation(KlangZufall z) {
  final p = Float64List(_n(5.6));
  _seilsummen(p, z, 0, 3.6, (s) => s < 1.1 ? 1 : weich((3.6 - s) / 2.5), (s) => 0.34 * weich(s / 0.15) * weich((3.6 - s) / 2.2));
  _quietscht(p, z, 0.45, 0.62, 0.05, 1180, 860);
  _anstoss(p, z, 1.1, 1.3);
  for (final (t, a) in const [(1.36, 0.3), (1.6, 0.18), (1.83, 0.1)]) {
    _moden(p, z, t, a, const [(88, 1, 0.24), (196, 0.6, 0.16), (610, 0.3, 0.1)]);
  }
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 1.3 + 0.13 * k + 0.05 * z.naechste(), 0.07 * (1 - 0.1 * k), [(1650 + 500 * z.naechste(), 1, 0.08), (3400, 0.6, 0.05)]);
  }
  for (final (t, a) in const [(2.7, 0.12), (3.9, 0.1), (4.7, 0.08)]) {
    _moden(p, z, t, a, const [(1240, 1, 0.12), (2090, 0.7, 0.09), (3870, 0.3, 0.05)]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.02, dumpf: 0.4, samen: 2108), hall: 0.45, nach: 1.4);
}

/// Kapitel 11: Neunundneunzig Leute haben abgesprochen, dass keiner hustet. Einer müsste jetzt aber sehr.
Bus _hustenreiz(KlangZufall z, int wer) {
  final p = Float64List(_n(1.2));
  final (mund, hals) = const [(760.0, 150.0), (980.0, 215.0), (640.0, 120.0)][wer - 1];
  final f = Filter.band(mund, q: 1.2), g = Filter.tief(420);
  // Zwei Stöße hinter geschlossenen Lippen, der zweite wird verschluckt.
  for (final (t, a, lang) in const [(0.05, 1.0, 0.12), (0.34, 0.6, 0.08)]) {
    for (var i = 0; i < _n(lang * 2.2) && _n(t) + i < p.length; i++) {
      final s = i / musikRate, x = z.rauschen(), h = math.sin(zweiPi * hals * (1 - 0.4 * s) * s);
      p[_n(t) + i] += a * weich(s / 0.008) * math.exp(-s / (lang * 0.45)) * (0.7 * f.schritt(x) + 0.9 * g.schritt(x * (0.5 + 0.5 * h)) + 0.24 * h);
    }
  }
  _wusch(p, z, 0.5, 0.35, 0.05, Filter.band(1500, q: 0.8), ein: 0.4);
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.55, samen: 2109), hall: 0.35, nach: 1.0);
}

/// Kapitel 11: „Mhm.“ Mit einem Hustenbonbon im Mund. Bei 0,08 Sekunden stößt es an die Zähne.
Bus _bonbonmhm(KlangZufall z, int wer) {
  final (tief, hoch) = const [(45, 49), (57, 62), (40, 43)][wer - 1];
  final p = Float64List(_n(1.1));
  for (final (t, a) in const [(0.0, 0.5), (0.1, 0.3)]) {
    _moden(p, z, 0.02 + t, 0.12 * a, const [(2480, 1, 0.014), (4100, 0.7, 0.01), (1300, 0.6, 0.012)]);
  }
  final q = _stimme(z, [(tief, 0.17, 'm'), (hoch, 0.34, 'm')], 1, tuer: 1800);
  // Zwischen den Silben schließt sich die Kehle.
  for (var i = 0; i < q.length && _n(0.12) + i < p.length; i++) {
    final s = i / musikRate, luecke = weich(((s - 0.17).abs() - 0.012) / 0.03);
    p[_n(0.12) + i] += 5 * q[i] * luecke;
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.55, samen: 2109), hall: 0.3, nach: 0.9);
}

/// Kapitel 11: Zwei Hälften rücken zusammen (bis 0,42 s) und passen. Viermal, und jedes Paar bringt den nächsten Ton des
/// Motivs mit: D, F, Cis, A. Beim letzten läuft ein Faden durch alle acht (0,9 bis 2,6 s).
Bus _haelftenton(KlangZufall z, int nr) {
  const motiv = [62, 65, 73, 69];
  final p = Float64List(_n(1.0)), b = Bus(_n(nr == 4 ? 6.4 : 3.6), ring: false);
  _papierzug(p, z, 0.0, 0.36, 0.55);
  _stoss(p, z, 0.36, 0.22, 0.004, Filter.band(1500, q: 0.7));
  b.mische(Probe.mono(p), 0);
  final lage = const [-0.3, 0.25, 0.35, -0.25][nr - 1];
  b.mische(filzklavier(_hz(motiv[nr - 1]), 2.6, 0.6, z), _n(0.36), g: 0.8, lage: lage);
  b.mische(celesta(_hz(motiv[nr - 1] + 12), 1.6, 0.4, z), _n(0.37), g: 0.26, lage: lage);
  // Was schon liegt, klingt leise mit.
  for (var k = 0; k < nr - 1; k++) {
    b.mische(filzklavier(_hz(motiv[k] - 12), 2.4, 0.3, z), _n(0.4 + 0.02 * k), g: 0.36, lage: -lage * 0.5);
  }
  if (nr == 4) {
    b.mische(filzklavier(_hz(38), 4.2, 0.55, z), _n(0.9), g: 0.7);
    for (var k = 0; k < 8; k++) {
      final m = const [62, 65, 69, 74, 77, 81, 85, 86][k];
      b.mische(celesta(_hz(m), 1.8, 0.4 + 0.02 * k, z), _n(0.95 + 0.2 * k), g: 0.32, lage: 0.7 * math.sin(k * math.pi / 4));
    }
  }
  b.addiere(Raum.neu(2.4, vor: 0.03, dumpf: 0.55, samen: 2110).hall(b), 0.42);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Kapitel 11: Hundert Leute holen Luft und behalten sie. Übrig bleiben eine Wanduhr und dein Herz.
Bus _atemuhr(KlangZufall z) {
  final b = Bus(_n(7.4), ring: false);
  // Alle auf einmal ein.
  for (var k = 0; k < 40; k++) {
    final ab = 0.05 + 0.35 * math.pow(z.naechste(), 1.4), lang = 0.75 + 0.35 * z.naechste(), f = Filter.band(900 + 1300 * z.naechste(), q: 0.9), q = Float64List(_n(lang));
    for (var i = 0; i < q.length; i++) {
      final u = i / q.length;
      q[i] = f.schritt(z.rauschen()) * math.pow(u, 0.8) * weich((1 - u) / 0.12);
    }
    b.mische(Probe.mono(q), _n(ab), g: 0.05 + 0.05 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  final uhr = Float64List(b.n), herz = Float64List(b.n);
  for (var k = 0; k < 6; k++) {
    final t = 1.55 + 1.0 * k, tick = k.isEven;
    if (t > 6.9) break;
    _moden(uhr, z, t, 0.34, [(tick ? 1850 : 1520, 1, 0.028), (tick ? 3300 : 2800, 0.7, 0.02), (620, 0.5, 0.035)]);
    _stoss(uhr, z, t, 0.16, 0.0015, Filter.hoch(2000));
  }
  var t = 1.9, d = 0.92;
  for (var k = 0; t < 6.7; k++) {
    final a = 0.3 + 0.07 * k;
    _moden(herz, z, t, a, const [(52, 1, 0.16), (78, 0.6, 0.1)]);
    _moden(herz, z, t + 0.24, 0.66 * a, const [(60, 1, 0.12), (92, 0.5, 0.08)]);
    t += d;
    d *= 0.95;
  }
  b
    ..mische(Probe.mono(uhr), 0, lage: 0.35)
    ..mische(Probe.mono(herz), 0);
  b.addiere(Raum.neu(1.9, vor: 0.02, dumpf: 0.55, samen: 2109).hall(b), 0.26);
  return b..blende(ein: 0.01, aus: 0.5);
}

/// Kapitel 11: Und alle wieder aus.
Bus _atemlos(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false);
  for (var k = 0; k < 46; k++) {
    final ab = 0.5 * math.pow(z.naechste(), 1.3), lang = 1.0 + 0.8 * z.naechste(), f = Filter.band(560 + 900 * z.naechste(), q: 0.8), q = Float64List(_n(lang));
    for (var i = 0; i < q.length; i++) {
      final u = i / q.length;
      q[i] = f.schritt(z.rauschen()) * weich(u / 0.08) * math.pow(1 - u, 1.5);
    }
    b.mische(Probe.mono(q), _n(ab), g: 0.06 + 0.05 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  final p = Float64List(b.n);
  _stuhlknarrt(p, z, 0.7, 0.25, 360, 0.12);
  _stuhlknarrt(p, z, 1.3, 0.2, 440, 0.07);
  b.mische(Probe.mono(p), 0, lage: -0.4);
  b.addiere(Raum.neu(1.9, vor: 0.02, dumpf: 0.55, samen: 2109).hall(b), 0.3);
  return b..blende(ein: 0.004, aus: 0.7);
}

/// Kapitel 12: Die Hand greift nach der kleinen Glocke (Ärmel 0,1 bis 1,1 s). Sie klingt einmal ganz leise, noch bevor sie
/// jemand läutet.
Bus _glockegreifen(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _stoffreibt(p, z, 0.1, 0.9, 0.36);
  _stoss(p, z, 1.08, 0.3, 0.01, Filter.tief(500));
  _messing(p, z, 1.1, 0.5, hoch: 1.5);
  _moden(p, z, 1.1, 0.1, const [(2093, 1, 2.6), (4210, 0.4, 1.4)]);
  return _raum(p, raum: Raum.neu(2.6, vor: 0.02, dumpf: 0.45, samen: 2111), hall: 0.5, nach: 1.6);
}

/// Kapitel 12: Einer sieht vom Zifferblatt auf und den anderen an. Ein Stuhl, ein Ärmel, ein kleiner Atemzug.
Bus _aufblicken(KlangZufall z) {
  final p = Float64List(_n(1.3));
  _stuhlknarrt(p, z, 0.12, 0.3, 390, 0.18);
  _stoffreibt(p, z, 0.18, 0.34, 0.3);
  _wusch(p, z, 0.42, 0.5, 0.12, Filter.band(1500, q: 0.9), ein: 0.7);
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.55, samen: 2109), hall: 0.3, nach: 0.9);
}
