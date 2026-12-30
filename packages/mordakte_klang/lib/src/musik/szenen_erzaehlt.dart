part of 'szenen.dart';

// Wovon erzählt wird, bevor ein Krimiabend beginnt: kurze Geräusche zwischen zwei Sätzen des Erzählers
// (`werkstatt/einsaetze.json`). Sie sollen so klar sein, dass man sie ohne Bild erkennt.

/// Das Moor gluckst, und zwar im Takt: zweimal kurz, einmal lang.
Bus _gluckst(KlangZufall z) {
  final p = Float64List(_n(2.3));
  for (final (k, (t, f, a)) in const [(0.04, 168.0, 0.8), (0.40, 178.0, 0.75), (0.76, 118.0, 1.0)].indexed) {
    _blubb(p, z, t, 0.9 * a, f, k == 2 ? 0.12 : 0.055);
    _blubb(p, z, t + 0.05, 0.3 * a, 2.3 * f, 0.03);
    // Schlamm schmatzt hinterher.
    _wusch(p, z, t + 0.02, 0.16 + 0.12 * k, 0.24 * a, Filter.band(520 - 90.0 * k, q: 1.4), ein: 0.2);
  }
  for (final (t, f) in const [(1.12, 420.0), (1.23, 510.0), (1.41, 610.0)]) {
    _blubb(p, z, t, 0.16, f, 0.02);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.012, dumpf: 0.65, samen: 4801), hall: 0.2, nach: 0.7);
}

/// Ein Karren und zwei Hüte sind weg. Den Esel hat das Moor zurückgegeben, und er sagt, was er davon hält.
Bus _esel(KlangZufall z) {
  final p = Float64List(_n(2.9));
  var t = 0.03;
  for (final (k, a) in const [0.7, 1.0, 0.8].indexed) {
    // „I“ beim Einatmen, „Ah“ beim Ausatmen: Das eine quietscht, das andere kommt aus dem Keller.
    for (final (aus, lang, f, mund, laut) in [(false, 0.27, 640.0 - 40 * k, 2100.0, 0.34), (true, 0.46 + 0.05 * k, 236.0 - 14 * k, 860.0, 1.0)]) {
      final s = Schwinger(z.naechste()), rau = Wanderer(z, 75), f1 = Filter.band(mund, q: 2.4), f2 = Filter.band(0.42 * mund, q: 1.8), f3 = Filter.band(2.7 * mund, q: 2.0);
      for (var i = 0; i < _n(lang); i++) {
        final u = i / _n(lang), ton = f * (aus ? 1.12 - 0.24 * u : 0.86 + 0.3 * u) * (1 + 0.05 * rau.schritt());
        final q = s.saege(ton) * (0.62 + 0.38 * rau.schritt()) + (aus ? 0.16 : 0.5) * z.rauschen();
        p[_n(t) + i] += 0.8 * a * laut * weich(u / 0.12) * weich((1 - u) / 0.2) * (f1.schritt(q) + 0.8 * f2.schritt(q) + 0.3 * f3.schritt(q));
      }
      t += lang + (aus ? 0.05 : 0.02);
    }
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.04, dumpf: 0.6, samen: 4802), hall: 0.18, nach: 0.7);
}

/// Eine Kuh. Sie steht, wo man sie abgestellt hat.
Bus _kuh(KlangZufall z) {
  final p = Float64List(_n(2.0)), s = Schwinger(), rau = Wanderer(z, 24), brust = Filter.band(210, q: 1.6), dumpf = Filter.tief(2300);
  final mund = Filter.band(300, q: 2.0), nase = Filter.band(920, q: 2.4);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    // Erst mit geschlossenem Maul, dann geht es auf.
    final auf = weich((u - 0.16) / 0.3) * weich((1.02 - u) / 0.4);
    if (i & 63 == 0) {
      mund.stimme(Filter.band(270 + 330 * auf, q: 2.0));
      nase.stimme(Filter.band(860 + 380 * auf, q: 2.4));
    }
    final ton = 104 + 46 * weich((u - 0.08) / 0.3) - 40 * weich((u - 0.62) / 0.38);
    final x = s.saege(ton * (1 + 0.012 * rau.schritt())) * (0.86 + 0.14 * rau.schritt()) + 0.05 * z.rauschen();
    p[i] = 0.8 * weich(u / 0.09) * weich((1 - u) / 0.22) * dumpf.schritt((0.9 - 0.5 * auf) * brust.schritt(x) + mund.schritt(x) * (0.5 + auf) + 0.55 * auf * nase.schritt(x));
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.02, dumpf: 0.6, samen: 4803), hall: 0.2, nach: 0.6);
}

/// Julian lernt Flöte. Der Postbote ist bis zur Kirche gerannt.
Bus _uebtfloete(KlangZufall z) {
  final p = Float64List(_n(3.4)), hauch = Filter.band(1500, q: 0.8), rand = Filter.band(3600, q: 0.7), wand = Wanderer(z, 7);
  var ph = 0.0, t = 0.04;
  // (Ton, wohin er rutscht, Dauer, überblasen)
  for (final (von, bis, lang, kippt) in const [(72.2, 72.0, 0.34, false), (74.4, 73.9, 0.30, false), (75.3, 76.4, 0.42, false), (75.0, 88.1, 0.30, true), (76.6, 71.0, 1.15, false), (83.6, 84.4, 0.16, true)]) {
    for (var i = 0; i < _n(lang) && _n(t) + i < p.length; i++) {
      final u = i / _n(lang), s = i / musikRate;
      final ton = von + (bis - von) * (kippt ? weich((u - 0.3) / 0.1) : weich(u)) + 0.35 * wand.schritt() + 0.25 * math.sin(zweiPi * 6.3 * s) * u;
      ph += frequenz(60) * math.pow(2, (ton - 60) / 12) / musikRate;
      final laut = weich(s / 0.03) * weich((lang - s) / 0.06) * (0.82 + 0.18 * wand.schritt()), x = z.rauschen();
      p[_n(t) + i] += laut * (0.42 * math.sin(zweiPi * ph) + 0.12 * math.sin(2 * zweiPi * ph) + (kippt ? 0.16 : 0.05) * math.sin(3 * zweiPi * ph) + (kippt ? 0.34 : 0.22) * hauch.schritt(x) + 0.1 * rand.schritt(x));
    }
    t += lang + 0.03;
  }
  // Pause. Er holt Luft und gibt nicht auf.
  _atmet(p, z, t + 0.1, 0.42, 0.3, 900, 1700, ein: 0.7);
  return _raum(p, raum: Raum.neu(1.9, vor: 0.03, dumpf: 0.5, samen: 4804), hall: 0.5, nach: 1.1);
}

/// Ein Pudding, der wackelt wie das Moor.
Bus _pudding(KlangZufall z) {
  final p = Float64List(_n(1.8)), haut = Filter.band(700, q: 1.2);
  _porzellan(p, z, 0.03, 0.34, hoch: 0.62);
  _stoss(p, z, 0.05, 0.6, 0.014, Filter.tief(420));
  var ph = 0.0;
  for (var i = 0; i < _n(1.6); i++) {
    final s = i / musikRate, ab = math.exp(-s / 0.42) * weich((1.6 - s) / 0.5), wackelt = math.sin(zweiPi * (6.4 * s + 1.1 * s * s));
    ph += (132 + 52 * wackelt * ab) / musikRate;
    p[_n(0.07) + i] += 0.62 * ab * weich(s / 0.02) * (0.62 + 0.38 * wackelt) * (math.sin(zweiPi * ph) + 0.4 * math.sin(2 * zweiPi * ph)) + 0.24 * ab * wackelt * wackelt * haut.schritt(z.rauschen()) * weich((1.5 - s) / 0.2);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.6, samen: 4805), hall: 0.16, nach: 0.4);
}

/// Ein kleiner Ton aus einem Telefon, das auf einem Tisch liegt. [art] ist das Fabrikat.
void _nachricht(Float64List p, KlangZufall z, double t, double a, int art) {
  switch (art % 4) {
    case 0:
      _moden(p, z, t, 0.26 * a, [(frequenz(88), 1, 0.12), (2 * frequenz(88), 0.2, 0.05)]);
      _moden(p, z, t + 0.09, 0.3 * a, [(frequenz(93), 1, 0.2), (2 * frequenz(93), 0.2, 0.07)]);
    case 1:
      _blubb(p, z, t, 0.42 * a, 720, 0.045);
    case 2:
      _moden(p, z, t, 0.3 * a, [(frequenz(100), 1, 0.3), (2.76 * frequenz(100), 0.3, 0.12)]);
    default:
      // Es liegt auf Holz und brummt nur.
      for (var k = 0; k < 2; k++) {
        for (var i = 0; i < _n(0.13) && _n(t + 0.19 * k) + i < p.length; i++) {
          final s = i / musikRate;
          p[_n(t + 0.19 * k) + i] += 0.34 * a * weich(s / 0.012) * weich((0.13 - s) / 0.02) * (math.sin(zweiPi * 172 * s) + 0.5 * math.sin(zweiPi * 344 * s) + 0.24 * (z.naechste() < 0.03 ? 1 : 0));
        }
      }
  }
}

/// Eine Gruppe von Freunden schreibt sich ungefähr neunzig Nachrichten am Tag. Hier sind fünf davon.
Bus _nachrichten(KlangZufall z) {
  final p = Float64List(_n(2.2));
  for (final (k, t) in const [0.03, 0.42, 0.66, 1.12, 1.34].indexed) {
    _nachricht(p, z, t, 0.8 + 0.2 * z.naechste(), const [0, 1, 3, 2, 1][k]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4806), hall: 0.16, nach: 0.4);
}

/// So viele Ausrufezeichen, dass ein Telefon neu starten muss. Man hört, welches.
Bus _nachrichtenflut(KlangZufall z) {
  final p = Float64List(_n(4.6));
  var t = 0.03;
  for (var k = 0; t < 2.1; k++) {
    _nachricht(p, z, t, (0.55 + 0.3 * z.naechste()) * weich((2.4 - t) / 0.5), (4 * z.naechste()).floor());
    t += math.max(0.045, 0.3 * math.pow(0.82, k)) * (0.8 + 0.4 * z.naechste());
  }
  // Aus.
  for (final (k, m) in const [81, 76, 69].indexed) {
    _moden(p, z, 2.24 + 0.12 * k, 0.24, [(frequenz(m), 1, 0.13), (2 * frequenz(m), 0.2, 0.06)]);
  }
  // Und wieder an.
  for (final (k, m) in const [64, 71, 76, 83].indexed) {
    _moden(p, z, 3.3 + 0.13 * k, 0.24, [(frequenz(m), 1, 0.4), (2 * frequenz(m), 0.24, 0.2), (3.01 * frequenz(m), 0.08, 0.1)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4807), hall: 0.18, nach: 0.5);
}

/// Rojda singt zur Probe in eine leere Regentonne. Es klingt schon sehr nach Burg.
Bus _tonnengesang(KlangZufall z) {
  final p = _stimme(z, const [(62, 1, 'a'), (65, 1, 'a'), (69, 2.6, 'o')], 0.52, tuer: 2600);
  // Die Tonne antwortet: Sie ist unten zu und mag nur die ungeraden Vielfachen.
  final tonne = [for (final (f, g) in const [(146.0, 1.5), (293.0, 1.3), (349.0, 1.0), (440.0, 1.6), (736.0, 0.8), (1030.0, 0.5)]) (Filter.band(f, q: 22), g)];
  final q = Float64List(p.length + _n(0.5));
  for (var i = 0; i < q.length; i++) {
    final x = i < p.length ? p[i] : 0.0;
    q[i] = 0.5 * x + tonne.fold(0.0, (s, t) => s + t.$2 * t.$1.schritt(x));
  }
  return _raum(q, raum: Raum.neu(1.5, vor: 0.004, dumpf: 0.35, samen: 4808), hall: 0.8, nach: 1.2);
}

/// Der Stab eines Haushofmeisters auf Marmor, dreimal. Man steht gerade, ob man will oder nicht.
Bus _stabdrei(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (k, t) in const [0.03, 0.42, 0.81].indexed) {
    final a = const [0.86, 0.9, 1.0][k];
    _stoss(p, z, t, 0.9 * a, 0.0035, Filter.band(1500, q: 0.6));
    _moden(p, z, t, 0.7 * a, const [(118, 1, 0.09), (274, 0.8, 0.07), (655, 0.5, 0.045), (1480, 0.35, 0.03), (2900, 0.2, 0.014)]);
    // Am oberen Ende sitzt ein Knauf mit einem Ring.
    _moden(p, z, t + 0.012, 0.07 * a, const [(3420, 1, 0.12), (5130, 0.6, 0.08)]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.022, dumpf: 0.35, samen: 4809), hall: 0.55, nach: 1.6);
}

/// Drei Tauben. Eine davon sitzt auf dem Doktor.
Bus _tauben(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false);
  for (final (ab, f, a, lage) in const [(0.04, 1.0, 1.0, -0.3), (1.08, 1.13, 0.7, 0.55), (1.9, 0.94, 0.85, 0.1)]) {
    final p = Float64List(_n(1.4));
    var ph = 0.0, t = 0.0;
    // „Gu-guuu-gu“, mit einem Rollen in der Mitte.
    for (final (lang, hoehe, rollt) in const [(0.16, 392.0, 0.0), (0.52, 468.0, 1.0), (0.24, 402.0, 0.4)]) {
      for (var i = 0; i < _n(lang); i++) {
        final u = i / _n(lang), s = i / musikRate;
        ph += f * hoehe * (0.94 + 0.09 * math.sin(math.pi * u)) / musikRate;
        final roll = 1 - 0.55 * rollt * (0.5 + 0.5 * math.sin(zweiPi * 21 * s));
        p[_n(t) + i] += 0.5 * roll * weich(u / 0.15) * weich((1 - u) / 0.25) * (math.sin(zweiPi * ph) + 0.18 * math.sin(2 * zweiPi * ph) + 0.05 * z.rauschen());
      }
      t += lang + 0.035;
    }
    b.mische(Probe.mono(p), _n(ab), g: a, lage: lage);
  }
  // Und eine setzt sich um.
  final q = Float64List(_n(0.7));
  for (var k = 0; k < 6; k++) {
    _wusch(q, z, 0.02 + 0.085 * k, 0.07, 0.3 * (1 - 0.1 * k), Filter.band(1300 + 90.0 * k, q: 0.7), ein: 0.3);
  }
  b.mische(Probe.mono(q), _n(2.62), g: 0.8, lage: 0.1);
  b.addiere(Raum.neu(1.3, vor: 0.015, dumpf: 0.55, samen: 4810).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 0.4);
}

/// Zuerst kommt ein Tablett durch die Tür, dann noch ein Tablett.
Bus _tabletts(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (t, f, a) in const [(0.03, 1.0, 1.0), (0.86, 1.16, 0.9)]) {
    _stoss(p, z, t, 0.5 * a, 0.006, Filter.band(900, q: 0.6));
    _moden(p, z, t, 0.34 * a, [(238 * f, 1, 0.22), (611 * f, 0.7, 0.18), (1130 * f, 0.5, 0.13), (1980 * f, 0.35, 0.09), (3240 * f, 0.2, 0.06)]);
    for (var k = 0; k < 5; k++) {
      _porzellan(p, z, t + 0.03 + 0.3 * z.naechste(), 0.12 + 0.12 * z.naechste(), hoch: 0.8 + 0.4 * z.naechste());
    }
    _rutscht(p, z, t + 0.3, 0.3, 0.2 * a, f: 1150);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 4811), hall: 0.22, nach: 0.6);
}

/// Ein Zahn aus dem Kamm der großen Spieluhr.
void _walzenzahn(Float64List p, KlangZufall z, double t, int m, double a) {
  final f = frequenz(m);
  _moden(p, z, t, 0.3 * a, [(f, 1, 1.1), (2.0 * f, 0.16, 0.5), (5.9 * f, 0.14, 0.05), (0.5 * f, 0.1, 0.4)]);
  _stoss(p, z, t, 0.05 * a, 0.0012, Filter.band(4200, q: 0.8));
}

/// Die Spieluhr, so groß wie ein Schrank, spielt den Anfang ihres Menuetts.
Bus _walzespielt(KlangZufall z) {
  const schlag = 0.4;
  final p = Float64List(_n(4.4));
  for (final (t, m) in const [(0.0, 79), (1.0, 82), (1.5, 81), (2.0, 79), (3.0, 78), (4.0, 81), (5.0, 86), (6.0, 87), (7.0, 86), (7.5, 84), (8.0, 82), (9.0, 81)]) {
    _walzenzahn(p, z, 0.04 + schlag * t, m, t % 3 == 0 ? 1.0 : 0.75);
  }
  for (final (t, m) in const [(0.0, 55), (1.0, 62), (2.0, 62), (3.0, 54), (4.0, 62), (5.0, 62), (6.0, 60), (7.0, 63), (8.0, 63), (9.0, 62)]) {
    _walzenzahn(p, z, 0.045 + schlag * t, m, 0.6);
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.45, samen: 4812), hall: 0.5, nach: 1.6);
}

/// Sie läuft ab. Der letzte Zahn überlegt sehr lange.
Bus _walzeaus(KlangZufall z) {
  final p = Float64List(_n(4.8));
  var t = 0.04, schlag = 0.36;
  for (final (k, m) in const [86, 84, 82, 81, 78, 79].indexed) {
    _walzenzahn(p, z, t, m, 1 - 0.08 * k);
    // Zwischen zwei Tönen hört man die Räder.
    _stoss(p, z, t + 0.5 * schlag, 0.12, 0.002, Filter.band(1700, q: 0.9));
    t += schlag;
    schlag *= k == 4 ? 1.9 : 1.28;
  }
  _moden(p, z, t - 0.1, 0.16, const [(640, 1, 0.03), (1730, 0.6, 0.02)]);
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.45, samen: 4813), hall: 0.5, nach: 1.3);
}

/// Tazio zählt beim Reden mit, immer bis drei: ein Absatz und zwei Spitzen auf Marmor.
Bus _tanzschritt(KlangZufall z) {
  final p = Float64List(_n(2.7));
  for (var k = 0; k < 6; k++) {
    final t = 0.03 + 0.4 * k, eins = k % 3 == 0;
    _absaetze(p, z, t, 1, 0.3, eins ? 1.5 : 0.75, f: eins ? 1050 : 1900);
    _wusch(p, z, t + 0.12, 0.2, eins ? 0.1 : 0.06, Filter.band(2300, q: 0.7), ein: 0.4);
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.4, samen: 4814), hall: 0.4, nach: 1.0);
}

/// Ruby bringt einem Kind einen Stepptanz bei. Der Pfarrer kann ihn auch schon fast.
Bus _stepptanz(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false);
  void platte(Float64List p, double t, double a) {
    _stoss(p, z, t, 0.5 * a, 0.0016, Filter.band(3100, q: 0.7));
    _moden(p, z, t, 0.3 * a, const [(1420, 1, 0.022), (2870, 0.8, 0.018), (4630, 0.5, 0.012), (190, 0.7, 0.05)]);
  }

  final sie = Float64List(_n(2.8)), kind = Float64List(_n(2.8));
  // „Shave and a haircut“ kennt jeder, also etwas Eigenes: zwei Achtel, drei Sechzehntel, stampf.
  for (final (t, a) in const [(0.0, 0.9), (0.18, 0.5), (0.36, 0.8), (0.48, 0.45), (0.6, 0.55), (0.72, 1.0)]) {
    platte(sie, 0.03 + t, a);
  }
  for (final (t, a) in const [(0.0, 0.8), (0.21, 0.6), (0.4, 0.7), (0.56, 0.5), (0.78, 0.4), (0.97, 1.0)]) {
    platte(kind, 1.24 + t, 0.8 * a);
  }
  b
    ..mische(Probe.mono(sie), 0, lage: -0.3)
    ..mische(Probe.mono(kind), 0, lage: 0.35)
    ..addiere(Raum.neu(0.45, vor: 0.006, dumpf: 0.65, samen: 4815).hall(b), 0.22);
  return b..blende(ein: 0.001, aus: 0.4);
}

/// Schlittenfahrt in Petrograd, mit Glöckchen. Bei jedem Erzählen wird der Schlitten ein Pferd länger.
Bus _schlittenfahrt(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _wusch(p, z, 0.02, 2.8, 0.05, Filter.band(2600, q: 0.5), ein: 0.4);
  for (var k = 0; k < 11; k++) {
    final t = 0.05 + 0.245 * k, a = math.sin(math.pi * (k + 1.5) / 14);
    for (var g = 0; g < 7; g++) {
      final f = 2500 + 260.0 * g + 70 * z.rauschen();
      _moden(p, z, t + 0.03 * z.naechste(), 0.07 * a * (k.isEven ? 1 : 0.7), [(f, 1, 0.12), (1.52 * f, 0.6, 0.08), (2.3 * f, 0.3, 0.05)]);
    }
    // Hufe im Schnee: kein Klappern, nur ein weiches Pochen.
    _stoss(p, z, t, 0.34 * a, 0.012, Filter.tief(190));
    _wusch(p, z, t, 0.09, 0.1 * a, Filter.band(1200, q: 0.6), ein: 0.2);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.02, dumpf: 0.6, samen: 4816), hall: 0.2, nach: 0.7);
}

/// Auf Knopfdruck zittert das Bett zwei Minuten lang. Danach zittert man von allein weiter.
Bus _ruettelbett(KlangZufall z) {
  final p = Float64List(_n(2.4)), feder = [Filter.band(410, q: 9), Filter.band(690, q: 8), Filter.band(1130, q: 7)], rau = Wanderer(z, 30);
  _moden(p, z, 0.02, 0.3, const [(2100, 1, 0.05), (3700, 0.7, 0.04)]);
  _klackt(p, z, 0.16, 0.5);
  var ph = 0.0;
  for (var i = 0; i < _n(1.9); i++) {
    final s = i / musikRate, an = weich(s / 0.25) * weich((1.9 - s) / 0.16);
    ph += (23.5 * weich(s / 0.3) + 0.6 * rau.schritt()) / musikRate;
    final motor = math.sin(zweiPi * ph), schlag = math.pow(math.max(0, motor), 6) * z.rauschen();
    p[_n(0.34) + i] += an * (0.34 * math.sin(2 * zweiPi * ph) + 0.18 * math.sin(4 * zweiPi * ph) + 0.9 * feder.fold(0.0, (x, f) => x + f.schritt(schlag)));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.7, samen: 4817), hall: 0.14, nach: 0.4);
}

/// Im Fernsehen läuft eine Gameshow, die keiner versteht: richtig, richtig, falsch, und alle klatschen.
Bus _gameshow(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final t in const [0.04, 0.3]) {
    _moden(p, z, t, 0.3, const [(1318, 1, 0.3), (2637, 0.4, 0.2), (3560, 0.2, 0.1)]);
  }
  final s1 = Schwinger(), s2 = Schwinger(0.3), eng = Filter.band(900, q: 0.5);
  for (var i = 0; i < _n(0.5); i++) {
    final s = i / musikRate;
    p[_n(0.78) + i] += 0.36 * weich(s / 0.01) * weich((0.5 - s) / 0.02) * eng.schritt(s1.saege(116) + s2.saege(123));
  }
  for (var k = 0; k < 70; k++) {
    final t = 1.36 + 1.4 * z.naechste();
    _stoss(p, z, t, 0.16 * weich((2.9 - t) / 0.7) * (0.5 + z.naechste()), 0.004, Filter.band(1200 + 900 * z.naechste(), q: 0.9));
  }
  // Aus einem kleinen Lautsprecher mit Staub darauf.
  final hoch = Filter.hoch(330, q: 0.7), tief = Filter.tief(3300, q: 0.7);
  for (var i = 0; i < p.length; i++) {
    p[i] = tief.schritt(hoch.schritt(p[i] + 0.006 * z.rauschen()));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.6, samen: 4818), hall: 0.2, nach: 0.4);
}

/// Ein Rasenmäher. Beim dritten Zug läuft er, und die Nachbarschaft weiß Bescheid.
Bus _rasenmaeher(KlangZufall z) {
  final p = Float64List(_n(3.9)), topf = Filter.band(150, q: 1.3), blech = Filter.band(620, q: 0.8), messer = Filter.band(1900, q: 0.6);
  void laeuft(double ab, double lang, double Function(double s) touren, double Function(double s) laut) {
    var ph = 0.0;
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate;
      ph += touren(s) / musikRate;
      final u = ph - ph.floorToDouble(), puff = math.exp(-u * 7) * (ph.floor() % 7 == 0 ? 0.7 : 1), x = z.rauschen();
      p[_n(ab) + i] += laut(s) * (1.5 * topf.schritt(puff * (0.7 + 0.5 * x)) + 0.7 * blech.schritt(puff * x) + 0.1 * messer.schritt(x));
    }
  }

  for (final ab in const [0.03, 0.74]) {
    // Das Seil schnurrt heraus und schnappt zurück.
    _wusch(p, z, ab, 0.3, 0.5, Filter.band(1300, q: 0.7), ein: 0.4);
    laeuft(ab, 0.42, (s) => 26 * math.exp(-3 * s), (s) => 0.8 * weich(s / 0.03) * weich((0.42 - s) / 0.12));
  }
  _wusch(p, z, 1.46, 0.3, 0.5, Filter.band(1500, q: 0.7), ein: 0.4);
  laeuft(1.48, 2.3, (s) => 20 + 30 * weich(s / 0.7), (s) => weich(s / 0.05) * weich((2.3 - s) / 0.7));
  return _raum(p, raum: Raum.neu(0.8, vor: 0.02, dumpf: 0.6, samen: 4819), hall: 0.12, nach: 0.5);
}

/// Knäckebrot, Salzstange, Mohrrübe: Jemand beißt hinein, und dann kaut er.
Bus _knaecke(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _knackt(p, z, 0.04, 1.0, hell: 0.9, risse: 9, lang: 0.09);
  for (final (k, t) in const [0.52, 0.82, 1.1, 1.4].indexed) {
    final a = 0.42 - 0.07 * k;
    _knackt(p, z, t, a, hell: 0.62, risse: 6, lang: 0.1);
    _knistert(p, z, t, 0.13, 60, 0.4 * a, hoch: 1500);
    _wusch(p, z, t, 0.16, 0.18 * a, Filter.band(700, q: 0.8), ein: 0.4);
  }
  return _raum(p, raum: Raum.neu(0.35, vor: 0.004, dumpf: 0.7, samen: 4820), hall: 0.1, nach: 0.3);
}

/// Frank kaut Kaugummi, als hätte es etwas angestellt. Am Ende steht eine Blase, und dann nicht mehr.
Bus _kaugummi(KlangZufall z) {
  final p = Float64List(_n(2.2));
  for (final (k, t) in const [0.03, 0.34, 0.66].indexed) {
    _wusch(p, z, t, 0.13, 0.34 - 0.04 * k, Filter.band(1150 + 120.0 * k, q: 1.5), ein: 0.5);
    _blubb(p, z, t + 0.09, 0.14, 480 + 60.0 * k, 0.016);
  }
  // Die Blase wächst.
  _atmet(p, z, 0.98, 0.56, 0.16, 700, 1900, ein: 0.6);
  _stoss(p, z, 1.62, 1.0, 0.0018, Filter.band(1700, q: 0.6));
  _moden(p, z, 1.62, 0.3, const [(610, 1, 0.02), (1240, 0.6, 0.012)]);
  _wusch(p, z, 1.66, 0.1, 0.2, Filter.band(900, q: 1.2), ein: 0.2);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.65, samen: 4821), hall: 0.16, nach: 0.35);
}
