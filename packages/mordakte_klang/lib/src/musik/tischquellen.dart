part of 'quellen.dart';

// Was am Tisch des Geräuschemachers läuft, solange jemand es in Gang hält
// (`lib/auf_sendung`): Schleifen ohne Raum, Tempo und Lautstärke kommen von der Hand.

/// Getrocknete Erbsen in einer flachen Trommel, langsam gedreht: Es regnet seit Tagen.
Bus tischErbsen() {
  const dauer = 9.0;
  final n = _n(dauer), z = KlangZufall(9501), b = Bus(n), schwall = RingKurve(z, n, 7);
  _bett(b, z, [() => Filter.hoch(1500), () => Filter.tief(7800)], (i) => 0.05 * (0.5 + 0.6 * schwall.bei(i)));
  _bett(b, z, [() => Filter.band(520, q: 0.5)], (i) => 0.035 * (0.5 + 0.6 * schwall.bei(i)));
  for (var t = 0.0; t < dauer; t += 0.0016 + 0.006 * z.naechste()) {
    final a = 0.07 + 0.5 * math.pow(z.naechste(), 4);
    b.mische(_knack(z, a, f: 1700 + 4300 * z.naechste(), t60: 0.004 + 0.007 * z.naechste(), stoss: 9), _n(t), g: 0.5 * (0.45 + 0.7 * schwall.bei(_n(t))));
  }
  return b..pegele(-24, decke: 0.8);
}

/// Segeltuch über einer Lattentrommel. Je schneller die Kurbel, desto höher heult es;
/// darum steht hier nur ein ruhiges Heulen, und die Hand hebt es.
Bus tischWind() {
  const dauer = 12.0;
  final n = _n(dauer), z = KlangZufall(9511), b = Bus(n), boe = RingKurve(z, n, 5), leise = RingKurve(z, n, 23);
  _bett(b, z, [() => Filter.tief(420), () => Filter.hoch(70)], (i) => 0.32 * (0.5 + 0.5 * boe.bei(i)));
  _bett(b, z, [() => Filter.band(610, q: 5)], (i) => 0.34 * (0.25 + 0.85 * boe.bei(i)));
  _bett(b, z, [() => Filter.band(930, q: 9)], (i) => 0.2 * math.pow(leise.bei(i), 1.6));
  // Die Latten unter dem Tuch.
  _bett(b, z, [() => Filter.band(2300, q: 0.8)], (i) => 0.03 * (0.5 + 0.5 * math.sin(zweiPi * (30 / dauer) * i / musikRate)));
  return b..pegele(-22, decke: 0.8);
}

/// Zellophan, zerknüllt und langsam losgelassen: ein Kaminfeuer, das keiner heizen muss.
Bus tischFeuer() {
  const dauer = 11.0;
  final n = _n(dauer), z = KlangZufall(9521), b = Bus(n), glut = RingKurve(z, n, 19);
  _bett(b, z, [() => Filter.tief(260), () => Filter.hoch(60)], (i) => 0.13 * (0.5 + 0.6 * glut.bei(i)));
  for (var t = 0.0; t < dauer;) {
    final a = 0.12 + 0.88 * math.pow(z.naechste(), 3.5);
    b.mische(_knack(z, a, f: 1300 + 5200 * z.naechste(), t60: 0.003 + 0.009 * z.naechste(), stoss: 11), _n(t), g: 0.62);
    // Mal reißt gleich eine ganze Falte auf.
    if (z.naechste() < 0.05) {
      for (var k = 0; k < 12; k++) {
        b.mische(_knack(z, 0.3 + 0.5 * z.naechste(), f: 2200 + 4400 * z.naechste(), t60: 0.005, stoss: 8), _n(t + 0.006 * k * (0.5 + z.naechste())), g: 0.5);
      }
    }
    t += 0.004 + 0.085 * math.pow(z.naechste(), 1.7) * (1.5 - glut.bei(_n(t)));
  }
  return b..pegele(-23, decke: 0.8);
}

/// Zwei Bretter auf Rollen über vier Kerben: der Nachtzug, vier Achsen, immer dieselben.
Bus tischZug() {
  const takte = 8, takt = 1.05, dauer = takte * takt;
  final n = _n(dauer), z = KlangZufall(9531), b = Bus(n), rollt = RingKurve(z, n, 9);
  _bett(b, z, [() => Filter.tief(300), () => Filter.hoch(45)], (i) => 0.34 * (0.7 + 0.35 * rollt.bei(i)));
  _bett(b, z, [() => Filter.band(1350, q: 0.6)], (i) => 0.035 * (0.7 + 0.4 * rollt.bei(i)));
  for (var k = 0; k < takte; k++) {
    for (final (ab, a, f) in const [(0.0, 1.0, 1.0), (0.15, 0.85, 1.12), (0.47, 0.8, 0.97), (0.62, 0.7, 1.08)]) {
      final p = Float64List(_n(0.24));
      for (final (m, g, t60) in const [(84.0, 1.0, 0.09), (149.0, 0.8, 0.07), (263.0, 0.5, 0.05), (690.0, 0.26, 0.03), (1370.0, 0.14, 0.02)]) {
        mode(p, m * f * (1 + 0.01 * z.rauschen()), 0.34 * a * g, t60);
      }
      for (var i = 0; i < 300; i++) {
        p[i] += 0.3 * a * z.rauschen() * math.exp(-i / 70);
      }
      final q = Probe.mono(p);
      kanten(q, ein: 0.0004, aus: 0.03);
      b.mische(q, _n(k * takt + ab + 0.004 * z.rauschen().abs()));
    }
  }
  return b..pegele(-21, decke: 0.8);
}

/// Omas Kaffeemühle, leer: ein Automobil mit vier Zylindern und einer Meinung.
Bus tischMotor() {
  const dauer = 6.0, runden = 9, zuendung = 21.0;
  final n = _n(dauer), z = KlangZufall(9541), b = Bus(n), p = Float64List(n);
  final mahl = Filter.band(1900, q: 0.7), kasten = Filter.band(310, q: 1.5), tief = Filter.tief(170);
  for (var i = 0; i < n; i++) {
    final t = i / musikRate, um = zweiPi * runden * t / dauer, arm = 1 + 0.13 * math.sin(um), ph = (zuendung * t + 0.5 * math.sin(um)) % 1.0;
    final schlag = math.exp(-ph * 7), r = z.rauschen();
    p[i] = arm * (0.9 * tief.schritt(schlag * (0.7 + 0.3 * r) * 2) + 0.55 * kasten.schritt(schlag * r * 2) + 0.12 * mahl.schritt(r) * (0.5 + 0.5 * schlag));
  }
  Filter.hoch(34).lauf(p);
  final q = Probe.mono(p);
  b.mische(q, 0);
  // Bohnen, die übrig sind.
  for (var t = 0.2; t < dauer - 0.2; t += 0.13 + 0.4 * z.naechste()) {
    b.mische(_knack(z, 0.3 * z.naechste(), f: 900 + 1500 * z.naechste(), t60: 0.02), _n(t));
  }
  return b..pegele(-20, decke: 0.8);
}

/// Ein Wecker unter dem Mikrofon: fünf Schläge in der Sekunde, und jeder zweite hinkt.
Bus tischWecker() {
  const dauer = 8.0;
  final n = _n(dauer), z = KlangZufall(9551), b = Bus(n);
  for (var k = 0; k < dauer * 5; k++) {
    final gerade = k.isEven;
    b.mische(uhrtick(gerade ? 1180 : 940, 0.1, gerade ? 0.8 : 0.66, z), _n(k / 5 + (gerade ? 0 : 0.012)), g: gerade ? 0.8 : 0.7);
  }
  return b..pegele(-25, decke: 0.8);
}

/// Zwei Glockenschalen und ein Klöppel dazwischen. Drückt man die Taste, klingelt es.
Bus tischTelefon() {
  const dauer = 4.0, hiebe = 21;
  final n = _n(dauer), z = KlangZufall(9561), b = Bus(n);
  for (var k = 0; k < dauer * hiebe; k++) {
    final f = k.isEven ? 1.0 : 1.187, p = Float64List(_n(0.5));
    for (final (m, a, t60) in const [(1318.0, 1.0, 0.42), (2790.0, 0.55, 0.3), (4610.0, 0.3, 0.2), (6890.0, 0.12, 0.11)]) {
      mode(p, m * f, 0.16 * a * (0.9 + 0.2 * z.naechste()), t60, phase: 6.28 * z.naechste());
    }
    for (var i = 0; i < 60; i++) {
      p[i] += 0.18 * z.rauschen() * math.exp(-i / 14);
    }
    final q = Probe.mono(p);
    kanten(q, ein: 0.0004, aus: 0.12);
    b.mische(q, _n(k / hiebe));
  }
  return b..pegele(-19, decke: 0.8);
}

/// Eine Säge zwischen den Knien, mit dem Bogen gestrichen. Die Tonhöhe macht die Hand.
Bus tischSaege() {
  const dauer = 6.0, ton = 440.0;
  final n = _n(dauer), z = KlangZufall(9571), b = Bus(n), p = Float64List(n), atem = RingKurve(z, n, 11), bogen = Filter.band(2600, q: 1.2);
  // Das Zittern geht auf, darum schließt sich die Schleife ohne Naht.
  const zittern = 33 / dauer, hub = 0.028;
  for (var i = 0; i < n; i++) {
    final t = i / musikRate, ph = zweiPi * ton * t - ton * hub / zittern * math.cos(zweiPi * zittern * t), a = 0.75 + 0.3 * atem.bei(i);
    p[i] = 0.5 * a * (math.sin(ph) + 0.16 * math.sin(2 * ph + 0.7) + 0.09 * math.sin(3 * ph) + 0.03 * math.sin(5 * ph)) + 0.025 * a * bogen.schritt(z.rauschen());
  }
  b.mische(Probe.mono(p), 0);
  return b..pegele(-21, decke: 0.8);
}

/// Das Uhrwerk im Schrank des Hauses Unruh, ein Schlag je Sekunde. Geht die Uhr schneller,
/// läuft die ganze Schleife schneller und klingt dabei enger.
Bus unruhWerk() {
  const dauer = 8.0;
  final n = _n(dauer), z = KlangZufall(9990), b = Bus(n);
  // Die Räder unter dem Schlag: leise, aber nie ganz still.
  _bett(b, z, [() => Filter.band(2100, q: 0.8)], (i) => 0.012 * (0.7 + 0.3 * math.sin(zweiPi * (16 / dauer) * i / musikRate)));
  for (var k = 0; k < 8; k++) {
    final tick = k.isEven, p = Float64List(_n(0.5));
    for (final (f, a, t60) in tick
        ? const [(196.0, 0.9, 0.11), (412.0, 0.8, 0.09), (1180.0, 0.55, 0.05), (2650.0, 0.3, 0.03)]
        : const [(174.0, 0.9, 0.12), (366.0, 0.8, 0.09), (930.0, 0.5, 0.05), (2100.0, 0.24, 0.03)]) {
      mode(p, f * (1 + 0.004 * z.rauschen()), 0.42 * a, t60);
    }
    for (var i = 0; i < 160; i++) {
      p[i] += 0.5 * z.rauschen() * math.exp(-i / 34);
    }
    // Das Ankerrad fällt in die Raste.
    mode(p, 3100, 0.1, 0.012, ab: _n(0.042));
    final q = Probe.mono(p);
    kanten(q, ein: 0.0004, aus: 0.04);
    b.mische(q, _n(k * 1.0), lage: tick ? -0.12 : 0.12);
  }
  return b..pegele(-25, decke: 0.8);
}

/// Dieselbe Uhr kurz vor Schluss: vier kleine Schläge in der Sekunde, und etwas zittert mit.
Bus unruhEile() {
  const dauer = 4.0;
  final n = _n(dauer), z = KlangZufall(9995), b = Bus(n);
  _bett(b, z, [() => Filter.band(3400, q: 1.1)], (i) => 0.02 * (0.5 + 0.5 * math.sin(zweiPi * 4 * i / musikRate)));
  for (var k = 0; k < 16; k++) {
    final betont = k % 4 == 0;
    b.mische(_knack(z, betont ? 0.9 : 0.62, f: betont ? 1500 : (k.isEven ? 2050 : 1820), t60: 0.02, stoss: 7), _n(k * 0.25), g: 0.7, lage: k.isEven ? 0.1 : -0.1);
    b.mische(_knack(z, 0.22, f: 4600, t60: 0.008, stoss: 10), _n(k * 0.25 + 0.06), g: 0.6);
  }
  return b..pegele(-27, decke: 0.8);
}
