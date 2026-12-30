part of 'szenen.dart';

// „Zartbitter 1908“, letztes Kapitel: Der Kessel ist aus. Erst hört man nur, was Menschen tun, die frieren. Dann ein Klonk.

/// „Klonk“: Ein Finger aus Wasser klopft von innen an ein warmes Rohr.
void _klonk(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.3 * a, 0.0014, Filter.band(1900 * f, q: 0.8));
  _stoss(p, z, t + 0.016, 0.55 * a, 0.007, Filter.band(430 * f, q: 0.7));
  _moden(p, z, t + 0.016, 0.5 * a, [(147 * f, 1, 0.4), (294 * f, 0.6, 0.3), (441 * f, 0.4, 0.22), (872 * f, 0.22, 0.12), (1480 * f, 0.1, 0.05)]);
}

/// Trockene Reibung, die in Rucken nachgibt: Eisen in seiner Angel, Holz in fester Schokolade.
void _ruckt(Float64List p, KlangZufall z, double ab, double lang, double a, double von, double bis, double koerper) {
  final s = Schwinger(z.naechste()), k1 = Filter.band(koerper, q: 1.6), k2 = Filter.band(2.3 * koerper, q: 1.2), rau = Wanderer(z, 30);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, w = rau.schritt(), x = s.saege((von + (bis - von) * u) * (1 + 0.2 * w)) * (0.6 + 0.6 * w.abs()) + 0.22 * z.rauschen();
    p[_n(ab) + i] += a * weich(u / 0.1) * weich((1 - u) / 0.08) * (k1.schritt(x) + 0.5 * k2.schritt(x));
  }
}

/// Eine Blase in etwas Dickem: Der Ton steigt, während sie aufgeht.
void _blubb(Float64List p, KlangZufall z, double t, double a, double f, double lang) {
  var ph = 0.0;
  for (var i = 0, n = _n(3.2 * lang); i < n && _n(t) + i < p.length; i++) {
    final s = i / musikRate;
    ph += f * (1 + 1.1 * weich(s / (1.6 * lang))) / musikRate;
    p[_n(t) + i] += a * math.sin(zweiPi * ph) * weich(s / 0.006) * math.exp(-s / lang) * weich((n - i) / _n(0.01));
  }
}

/// Wasser in einem Rohr.
void _rinnt(Float64List p, KlangZufall z, double ab, double lang, double a, {double f = 1, double ein = 0.2}) {
  final r1 = Filter.band(640 * f, q: 2.2), r2 = Filter.band(1420 * f, q: 2.0), welle = Wanderer(z, 11), glucks = Wanderer(z, 5);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, x = z.rauschen();
    p[_n(ab) + i] += a * weich(u / ein) * weich((1 - u) / 0.25) * (0.6 + 0.5 * welle.schritt()) * (r1.schritt(x) + 0.7 * r2.schritt(x));
    if (i % _n(0.06) == 0 && glucks.schritt().abs() > 0.25) _blubb(p, z, ab + i / musikRate, 0.25 * a * weich(u / ein) * weich((1 - u) / 0.25), (330 + 260 * z.naechste()) * f, 0.022);
  }
}

/// Die Ofenklappe klemmt. Dann gibt sie nach, und zwei Kohlen in weißem Papier kommen heraus.
Bus _kohlenklappe(KlangZufall z) {
  final p = Float64List(_n(3.9));
  _ruckt(p, z, 0.03, 0.42, 0.34, 58, 84, 520);
  _ruckt(p, z, 0.62, 0.6, 0.5, 62, 128, 560);
  _stoss(p, z, 1.24, 1.2, 0.006, Filter.band(620, q: 0.6));
  _moden(p, z, 1.24, 0.55, const [(118, 1, 0.34), (263, 0.9, 0.28), (587, 0.6, 0.2), (1240, 0.35, 0.12), (2310, 0.15, 0.06)]);
  _ruckt(p, z, 1.3, 0.3, 0.2, 140, 95, 700);
  for (final (ab, f, a) in const [(1.62, 1.0, 1.0), (1.95, 1.22, 0.8)]) {
    var t = ab;
    for (var k = 0; k < 7; k++) {
      final g = a * math.pow(0.74, k).toDouble();
      _stoss(p, z, t, 0.55 * g, 0.004, Filter.band(520 * f, q: 0.9));
      _moden(p, z, t, 0.22 * g, [(410 * f, 1, 0.035), (980 * f, 0.6, 0.022)]);
      // Papier um den Bauch: Es knistert bei jeder Umdrehung.
      for (var r = 0; r < 4; r++) {
        _stoss(p, z, t + 0.012 * r + 0.02 * z.naechste(), 0.16 * g, 0.0016, Filter.band(3600 + 1800 * z.naechste(), q: 0.9));
      }
      t += 0.12 + 0.03 * k + 0.02 * z.naechste();
    }
  }
  return _raum(p, raum: _rohrkeller(4401), hall: 0.24, nach: 1.0);
}

/// Kreide auf Holz. Beim dritten Strich quietscht sie, und das ist gut so.
Bus _kreidequietscht(KlangZufall z) {
  final p = Float64List(_n(2.5)), rau = Filter.band(2700, q: 0.9), brett = Filter.band(520, q: 1.2);
  var ph = 0.0;
  for (final (nr, (ab, lang, a)) in const [(0.03, 0.34, 0.8), (0.5, 0.28, 0.8), (0.95, 0.52, 1.0), (1.66, 0.2, 0.7), (1.98, 0.3, 0.8)].indexed) {
    _stoss(p, z, ab, 0.34 * a, 0.004, Filter.band(1300, q: 0.8));
    _moden(p, z, ab, 0.1 * a, const [(236, 1, 0.05), (505, 0.6, 0.03)]);
    final zug = Wanderer(z, 16);
    for (var i = 0, n = _n(lang); i < n; i++) {
      final u = i / n, h = weich(u / 0.06) * weich((1 - u) / 0.1) * (0.7 + 0.4 * zug.schritt()), x = z.rauschen();
      var y = 0.36 * rau.schritt(x) + 0.26 * brett.schritt(x);
      if (nr == 2) {
        final q = weich((u - 0.28) / 0.08) * weich((0.86 - u) / 0.08);
        ph += (1720 + 520 * u + 30 * math.sin(zweiPi * 31 * i / musikRate)) / musikRate;
        y += 0.24 * q * (math.sin(zweiPi * ph) + 0.4 * math.sin(2 * zweiPi * ph) + 0.18 * math.sin(3 * zweiPi * ph));
      }
      p[_n(ab) + i] += a * h * y;
    }
  }
  return _raum(p, raum: _rohrkeller(4402), hall: 0.2, nach: 0.9);
}

/// Schritte im Schnee, drei Paar. Eines davon hat drei Nägel. Zuletzt stehen sie auf der Schwelle.
Bus _dreipaar(KlangZufall z) {
  final b = Bus(_n(6.4), ring: false);
  void tritt(double t, double a, double lage, {bool schwer = false}) {
    final p = Float64List(_n(0.5)), fern = Filter.tief(700 + 3600 * a);
    _stapft(p, z, 0.005, schwer ? 1.15 : 0.8);
    if (schwer) {
      _stoss(p, z, 0.02, 0.5, 0.018, Filter.tief(210));
      for (var k = 0; k < 3; k++) {
        _stoss(p, z, 0.05 + 0.013 * k, 0.16, 0.001, Filter.hoch(3800));
      }
    }
    for (var i = 0; i < p.length; i++) {
      p[i] = fern.schritt(p[i]);
    }
    b.mische(Probe.mono(p), _n(t), g: a, lage: lage);
  }

  for (var k = 0; k < 9; k++) {
    final u = k / 8;
    tritt(0.05 + 0.53 * k + 0.02 * z.naechste(), 0.16 + 0.6 * u * u, -0.55 + 0.35 * u);
    tritt(0.17 + 0.54 * k + 0.02 * z.naechste(), 0.14 + 0.52 * u * u, 0.6 - 0.3 * u);
  }
  for (var k = 0; k < 7; k++) {
    final u = k / 6;
    tritt(0.1 + 0.69 * k, 0.2 + 0.75 * u * u, 0.05, schwer: true);
  }
  // Drei Nägel auf Stein.
  final stein = Float64List(_n(0.9));
  _stoss(stein, z, 0.01, 0.7, 0.014, Filter.tief(320));
  for (final (k, f) in const [1.0, 1.13, 0.94].indexed) {
    _stoss(stein, z, 0.02 + 0.021 * k, 0.5, 0.0012, Filter.band(3900 * f, q: 1.2));
    _moden(stein, z, 0.02 + 0.021 * k, 0.08, [(2650 * f, 1, 0.03), (4700 * f, 0.6, 0.02)]);
  }
  b.mische(Probe.mono(stein), _n(5.05), g: 0.8, lage: 0.05);
  b.addiere(_draussen().hall(b), 0.3);
  return b..blende(ein: 0.002, aus: 0.7);
}

/// Ein Streichholz im kalten Kesselhaus. Es geht aus, aus Höflichkeit.
Bus _streichholzhoeflich(KlangZufall z) {
  final p = Float64List(_n(2.3));
  _streicht(p, z, 0.03, 1);
  for (var i = _n(1.25); i < p.length; i++) {
    p[i] *= weich((1.42 - i / musikRate) / 0.17);
  }
  _wusch(p, z, 1.34, 0.22, 0.12, Filter.band(1300, q: 0.7), ein: 0.12);
  return _raum(p, raum: _rohrkeller(4403), hall: 0.26, nach: 0.9);
}

/// Ein Ohr am Rohr, dreimal. Im ersten rinnt es, im zweiten gluckst es, im dritten sitzt Eis.
Bus _dreirohre(KlangZufall z) {
  final p = Float64List(_n(6.2)), hohl = Filter.band(300, q: 0.7), dumpf = Filter.tief(1500);
  void legtan(double t) {
    _wusch(p, z, t - 0.04, 0.1, 0.24, Filter.tief(500), ein: 0.4);
    _stoss(p, z, t, 0.7, 0.02, Filter.tief(190));
    _moden(p, z, t, 0.2, const [(182, 1, 0.12), (430, 0.5, 0.08)]);
  }

  legtan(0.08);
  _rinnt(p, z, 0.24, 1.45, 0.5, f: 0.8);
  legtan(2.05);
  _rinnt(p, z, 2.2, 1.3, 0.22, f: 0.62);
  for (final (t, f) in const [(2.42, 210.0), (2.7, 260.0), (3.05, 190.0)]) {
    _blubb(p, z, t, 0.5, f, 0.05);
  }
  legtan(4.0);
  // Nichts. Nur einmal ein ganz kleiner Sprung im Eis.
  _knackt(p, z, 5.1, 0.12, hell: 1.5, risse: 3, lang: 0.03);
  for (var i = 0; i < p.length; i++) {
    final x = p[i];
    p[i] = dumpf.schritt(0.75 * x + 0.8 * hohl.schritt(x));
  }
  return _raum(p, raum: _fabrikflur(4404), hall: 0.16, nach: 0.9);
}

/// Ganz weit weg, irgendwo hinter dem Kühlraum.
Bus _klonkfern(KlangZufall z) {
  final p = Float64List(_n(1.4)), wand = Filter.tief(720), wand2 = Filter.tief(1100);
  _klonk(p, z, 0.12, 1, f: 1.06);
  for (var i = 0; i < p.length; i++) {
    p[i] = wand2.schritt(wand.schritt(p[i]));
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.05, dumpf: 0.62, samen: 4405), hall: 0.9, nach: 2.0);
}

/// Erst hier, dann hinter der Wand, und zuletzt im ganzen Haus.
Bus _klonkhaus(KlangZufall z) {
  final b = Bus(_n(8.3), ring: false);
  void hier(double t, double a, double lage, double f, double grenze) {
    final p = Float64List(_n(1.3)), wand = Filter.tief(grenze);
    _klonk(p, z, 0.004, 1, f: f);
    for (var i = 0; i < p.length; i++) {
      p[i] = wand.schritt(p[i]);
    }
    b.mische(Probe.mono(p), _n(t), g: a, lage: lage);
  }

  hier(0.12, 1.0, 0, 1, 9000);
  hier(1.5, 0.62, -0.65, 1.12, 900);
  // Das ganze Haus: Töne einer Leiter, denn die Rohre sind verschieden lang und alle verwandt.
  const leiter = [0.75, 1.0, 1.125, 1.26, 1.5, 1.682, 2.0, 2.25];
  var t = 2.75;
  for (var k = 0; k < 17; k++) {
    hier(t, 0.24 + 0.34 * z.naechste(), (k.isEven ? 1 : -1) * (0.25 + 0.7 * z.naechste()), leiter[(k * 5 + 2) % leiter.length], 1200 + 3800 * z.naechste());
    t += 0.13 + 0.12 * z.naechste() + (k < 3 ? 0.22 : 0.0);
  }
  hier(6.0, 0.8, 0, 0.75, 6000);
  // Unten im Haus wird es wieder warm.
  final warm = Float64List(_n(4.4)), tief = Filter.tief(170), atem = Wanderer(z, 2);
  for (var i = 0; i < warm.length; i++) {
    final u = i / warm.length;
    warm[i] = 0.6 * tief.schritt(z.rauschen()) * weich(u / 0.5) * weich((1 - u) / 0.2) * (0.8 + 0.3 * atem.schritt());
  }
  b.mische(Probe.mono(warm), _n(2.7), g: 0.8, lage: 0);
  b.addiere(_fabrikflur(4406).hall(b), 0.34);
  return b..blende(ein: 0.002, aus: 0.9);
}

/// Der große Kessel im Gießsaal nimmt das Rührholz wieder mit: ein tiefes, zufriedenes Schmatzen.
Bus _schmatzen(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _ruckt(p, z, 0.04, 0.5, 0.2, 44, 70, 340);
  for (final (nr, ab) in const [0.5, 1.5, 2.42].indexed) {
    final a = 0.7 + 0.15 * nr;
    _wusch(p, z, ab, 0.52, 0.5 * a, Filter.band(360 + 40.0 * nr, q: 1.1), ein: 0.55);
    _wusch(p, z, ab + 0.4, 0.13, 0.55 * a, Filter.band(980, q: 1.4), ein: 0.15);
    _stoss(p, z, ab + 0.5, 0.5 * a, 0.012, Filter.band(420, q: 0.9));
    for (var k = 0; k < 4; k++) {
      _blubb(p, z, ab + 0.12 + 0.17 * k + 0.05 * z.naechste(), 0.34 * a, 92 + 60 * z.naechste(), 0.06);
    }
    // Holz an Kupfer.
    _moden(p, z, ab + 0.74, 0.12 * a, const [(174, 1, 0.3), (391, 0.7, 0.22), (742, 0.4, 0.14)]);
  }
  return _raum(p, raum: _giesssaal(4407), hall: 0.3, nach: 1.0);
}

/// Ein „Ho“, das lange nicht benutzt worden ist.
void _ho(Float64List p, KlangZufall z, double ab, double lang, double f, double a) {
  final s = Schwinger(z.naechste()), a1 = Filter.band(430, q: 3.4), a2 = Filter.band(820, q: 3.2), a3 = Filter.band(2300, q: 3), hauch = Filter.band(1100, q: 0.6), rau = Wanderer(z, 45);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, r = z.rauschen(), x = s.saege(f * (1.16 - 0.34 * u + 0.03 * rau.schritt())) + 0.12 * r;
    final h = weich(u / 0.18) * math.pow(1 - u, 0.8);
    p[_n(ab) + i] += a * (h * (a1.schritt(x) + 0.7 * a2.schritt(x) + 0.14 * a3.schritt(x)) + 0.1 * weich(u / 0.03) * weich((0.3 - u) / 0.2) * hauch.schritt(r));
  }
}

/// Es klingt, als würde ein altes Rohr warm. Dann merkt man, dass es Kaspar ist, und dass er lacht.
Bus _rohrlacht(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (final (t, f, a) in const [(0.03, 1.3, 0.22), (0.5, 1.16, 0.26), (0.82, 1.42, 0.2)]) {
    _rohrpoch(p, z, t, a, f: f);
  }
  _ruckt(p, z, 1.0, 0.44, 0.12, 40, 62, 300);
  _ho(p, z, 1.5, 0.3, 74, 0.55);
  _ho(p, z, 2.15, 0.26, 80, 0.7);
  _ho(p, z, 2.5, 0.24, 78, 0.65);
  var t = 3.05;
  for (var k = 0; k < 7; k++) {
    _ho(p, z, t, 0.22, 96 - 4.5 * k, 1.0 - 0.09 * k);
    t += 0.235 + 0.012 * k;
  }
  return _raum(p, raum: _rohrkeller(4408), hall: 0.2, nach: 0.9);
}

/// Im Rohr über euch läuft das Wasser vorbei, als hätte es ein Ziel.
Bus _wasserziel(KlangZufall z) {
  final p = Float64List(_n(3.4)), blech = Filter.tief(2600);
  _rinnt(p, z, 0.03, 3.2, 0.7, f: 0.95, ein: 0.3);
  _rohrpoch(p, z, 2.5, 0.2, f: 1.5);
  final b = Bus(p.length, ring: false);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, w = (0.08 + 0.84 * weich(u)) * math.pi / 2, x = blech.schritt(p[i]) * (0.35 + 0.65 * math.sin(math.pi * u));
    b.l[i] = x * math.cos(w);
    b.r[i] = x * math.sin(w);
  }
  b.addiere(_fabrikflur(4409).hall(b), 0.2);
  return b..blende(ein: 0.01, aus: 0.6);
}

/// Klein, braun und aus Guayaquil: Eine Bohne wird auf den Tellerrand gelegt.
Bus _bohneteller(KlangZufall z) {
  final p = Float64List(_n(1.4));
  var t = 0.02;
  for (var k = 0; k < 6; k++) {
    final a = math.pow(0.62, k).toDouble();
    _porzellan(p, z, t, 0.8 * a, hoch: 0.78);
    _stoss(p, z, t, 0.4 * a, 0.0022, Filter.band(1500, q: 0.9));
    t += 0.13 * math.pow(0.78, k);
  }
  return _raum(p, raum: _giesssaal(4410), hall: 0.12, nach: 0.5);
}

/// Unter dem Tisch raschelt es sehr zufrieden: Ein gestempelter Bogen wird kürzer.
Bus _scheinfrisst(KlangZufall z) {
  final p = Float64List(_n(3.2)), tuch = Filter.tief(3400);
  _grunzt(p, z, 0.03, 0.2, 96, 0.34);
  for (var k = 0; k < 9; k++) {
    final t = 0.3 + 0.25 * k + 0.03 * z.naechste();
    for (var r = 0; r < 9; r++) {
      _stoss(p, z, t + 0.1 * z.naechste(), 0.34 * (0.4 + 0.6 * z.naechste()), 0.0018, Filter.band(2300 + 2400 * z.naechste(), q: 0.9));
    }
    _wusch(p, z, t, 0.12, 0.14, Filter.band(1700, q: 0.7), ein: 0.3);
    _stoss(p, z, t + 0.12, 0.16, 0.008, Filter.band(520, q: 1));
  }
  _grunzt(p, z, 2.6, 0.32, 88, 0.42);
  for (var i = 0; i < p.length; i++) {
    p[i] = tuch.schritt(p[i]);
  }
  return _raum(p, raum: _stube(4411), hall: 0.12, nach: 0.4);
}

/// Jemand kaut an gar nichts. Dann hört jemand auf zu kauen.
Bus _kauenstoppt(KlangZufall z) {
  final p = Float64List(_n(2.5));
  for (var k = 0; k < 6; k++) {
    final t = 0.03 + 0.29 * k, a = k == 5 ? 0.45 : 1.0;
    _stoss(p, z, t, 0.3 * a, 0.008, Filter.band(480, q: 1.0));
    _wusch(p, z, t + 0.02, 0.1, 0.32 * a, Filter.band(900 + 200 * z.naechste(), q: 1.5), ein: 0.35);
    if (k < 5) _wusch(p, z, t + 0.15, 0.07, 0.2, Filter.band(1500, q: 1.6), ein: 0.3);
  }
  return _raum(p, raum: _stube(4412), hall: 0.1, nach: 0.4);
}

/// Vier Uhr: Es pfeift über den Hof, über die Brücke und über die ganze Stadt.
Bus _stadtpfiff(KlangZufall z) {
  const lang = 2.9;
  final nah = Float64List(_n(3.6)), b = Bus(_n(8.6), ring: false);
  _dampfpfiff(nah, z, 0.02, lang, 0.6, rohre: const [587, 740, 880]);
  _wusch(nah, z, lang, 0.5, 0.2, Filter.band(3000, q: 0.4), ein: 0.1);
  void weiter(double spaet, double g, double lage, double grenze) {
    final f1 = Filter.tief(grenze), f2 = Filter.tief(1.4 * grenze), q = Float64List(nah.length);
    for (var i = 0; i < q.length; i++) {
      q[i] = f2.schritt(f1.schritt(nah[i]));
    }
    b.mische(Probe.mono(q), _n(spaet), g: g, lage: lage);
  }

  b.mische(Probe.mono(nah), 0, g: 0.8, lage: 0);
  weiter(1.05, 0.42, -0.7, 1500);
  weiter(2.3, 0.3, 0.75, 950);
  weiter(3.9, 0.2, -0.25, 700);
  b.addiere(Raum.neu(3.2, vor: 0.06, dumpf: 0.6, samen: 4413).hall(b), 0.5);
  return b..blende(ein: 0.002, aus: 2.4);
}

/// Und tief unten im Haus, in den warmen Rohren, sagt jemand etwas.
Bus _klonkzuletzt(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _klonk(p, z, 0.35, 1, f: 0.84);
  _moden(p, z, 0.366, 0.2, const [(61.7, 1, 0.9), (123.5, 0.7, 0.8)]);
  return _raum(p, raum: Raum.neu(3.0, vor: 0.03, dumpf: 0.55, samen: 4414), hall: 0.6, nach: 2.6);
}

/// Neun Leute und ein Schwein halten die Luft an. Ein Span rollt sich zusammen, dann der nächste.
Bus _spanfeuer(KlangZufall z) {
  final p = Float64List(_n(4.0)), glut = Filter.band(420, q: 0.6), flacker = Wanderer(z, 9);
  _knistert(p, z, 0.05, 1.2, 6, 0.22, hoch: 2600);
  _knistert(p, z, 1.0, 2.7, 34, 0.42, hoch: 2100);
  _knackt(p, z, 1.7, 0.5, hell: 0.7, risse: 4, lang: 0.05);
  _knackt(p, z, 2.9, 0.7, hell: 0.55, risse: 4, lang: 0.04);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.3 * weich((s - 0.7) / 1.8) * weich((4.0 - s) / 0.7) * (0.6 + 0.5 * flacker.schritt()) * glut.schritt(z.rauschen());
  }
  return _raum(p, raum: _rohrkeller(4415), hall: 0.16, nach: 0.7);
}

/// Es knackt. Etwas rutscht. Und das Wasser weiß sofort, wohin.
Bus _eistaut(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _knackt(p, z, 0.04, 1.0, hell: 0.9, risse: 7, lang: 0.12);
  _moden(p, z, 0.06, 0.3, const [(318, 1, 0.1), (770, 0.7, 0.07)]);
  _knackt(p, z, 0.62, 0.7, hell: 1.2, risse: 5, lang: 0.08);
  _wusch(p, z, 0.86, 0.6, 0.55, Filter.band(880, q: 1.4), ein: 0.7);
  _stoss(p, z, 1.44, 0.8, 0.014, Filter.band(300, q: 0.8));
  _rohrpoch(p, z, 1.45, 0.5, f: 0.8);
  _rinnt(p, z, 1.4, 2.9, 0.75, f: 0.9, ein: 0.12);
  for (final (t, f) in const [(1.62, 180.0), (1.86, 240.0), (2.2, 200.0), (2.75, 290.0)]) {
    _blubb(p, z, t, 0.4, f, 0.045);
  }
  return _raum(p, raum: _fabrikflur(4416), hall: 0.24, nach: 1.0);
}

/// Aus dem Flur kommt Gesang. Er ist hoch, sehr laut und nicht überall richtig: drei Könige, zusammen einundzwanzig Jahre alt.
Bus _sternsinger(KlangZufall z) {
  const weise = [
    (67, 1.0, 'i'), (72, 2.0, 'a'), (72, 1.0, 'e'), (74, 2.0, 'i'), (74, 1.0, 'e'), (76, 2.0, 'o'), (74, 1.0, 'i'), (76, 2.6, 'a'), //
    (76, 1.0, 'i'), (79, 2.0, 'e'), (77, 1.0, 'e'), (76, 2.0, 'i'), (74, 1.0, 'e'), (71, 2.0, 'a'), (74, 1.0, 'e'), (72, 3.0, 'a'),
  ];
  final b = Bus(_n(8.0), ring: false);
  for (final (nr, (cent, spaet, g, lage)) in const [(0.0, 0.0, 0.6, -0.3), (34.0, 0.05, 0.5, 0.1), (-46.0, 0.13, 0.55, 0.45)].indexed) {
    // Der Kleinste weiß die Stelle mit dem hohen Ton nicht, aber er singt sie.
    final noten = [for (final (k, (m, s, v)) in weise.indexed) (nr == 2 && (k == 9 || k == 10) ? 81 - (k - 9) * 3 : m, s, v)];
    final p = _stimme(z, noten, 0.215 * (1 + 0.004 * nr), tuer: 3600);
    final v = 1.12 * math.pow(2, cent / 1200), q = Float64List((p.length / v).floor() - 2);
    for (var i = 0; i < q.length; i++) {
      final x = i * v, k = x.floor();
      q[i] = p[k] + (p[k + 1] - p[k]) * (x - k);
    }
    b.mische(Probe.mono(q), _n(0.03 + spaet), g: g, lage: lage);
  }
  b.addiere(_fabrikflur(4417).hall(b), 0.36);
  return b..blende(ein: 0.004, aus: 0.9);
}

/// Eine Scheibe Kakao fällt vom Messer und zerbricht wie Schiefer.
Bus _kakaoscheibe(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _wusch(p, z, 0.02, 0.1, 0.16, Filter.band(2400, q: 0.8), ein: 0.4);
  _stoss(p, z, 0.24, 0.6, 0.004, Filter.band(800, q: 0.7));
  _knackt(p, z, 0.24, 1.1, hell: 1.25, risse: 9, lang: 0.09);
  for (var k = 0; k < 11; k++) {
    final t = 0.34 + 0.75 * math.pow(z.naechste(), 1.4), f = 1900 + 2600 * z.naechste();
    _moden(p, z, t, 0.13 * (1.2 - t), [(f, 1, 0.03), (1.7 * f, 0.5, 0.018)]);
  }
  return _raum(p, raum: _giesssaal(4418), hall: 0.16, nach: 0.5);
}

/// Das Rührholz steckt in der festen Schokolade wie ein Mast. Valentin zieht mit beiden Füßen.
Bus _ruehrholz(KlangZufall z) {
  final p = Float64List(_n(2.9));
  _ruckt(p, z, 0.04, 0.55, 0.5, 38, 66, 410);
  _wusch(p, z, 0.7, 0.3, 0.14, Filter.band(1500, q: 0.7), ein: 0.5);
  _ruckt(p, z, 1.05, 0.95, 0.75, 40, 104, 450);
  // Es kommt nicht. Es sagt nur Pock.
  _stoss(p, z, 2.05, 0.8, 0.008, Filter.band(380, q: 0.9));
  _moden(p, z, 2.05, 0.4, const [(192, 1, 0.13), (447, 0.7, 0.09), (910, 0.3, 0.05)]);
  return _raum(p, raum: _giesssaal(4419), hall: 0.22, nach: 0.8);
}

/// Man hört neun Leute atmen und ein Schwein. Und dann atmet noch jemand.
Bus _neunatmen(KlangZufall z) {
  final b = Bus(_n(8.4), ring: false);
  void atmet(double ab, double lang, double a, double f, double lage) {
    final p = Float64List(_n(2 * lang + 0.4));
    _wusch(p, z, 0.01, 0.8 * lang, 0.4 * a, Filter.band(1.35 * f, q: 0.8), ein: 0.6);
    _wusch(p, z, lang, lang, 0.6 * a, Filter.band(f, q: 0.7), ein: 0.25);
    b.mische(Probe.mono(p), _n(ab), lage: lage);
  }

  for (var k = 0; k < 9; k++) {
    final lage = -0.9 + 1.8 * ((k * 4) % 9) / 8, lang = 0.85 + 0.4 * z.naechste();
    atmet(0.1 + 0.29 * k, lang, 0.5 + 0.2 * z.naechste(), 700 + 620 * z.naechste(), lage);
  }
  final schwein = Float64List(_n(0.9));
  _grunzt(schwein, z, 0.01, 0.5, 70, 0.22);
  b.mische(Probe.mono(schwein), _n(3.3), g: 0.8, lage: 0.15);
  // Eisen, das wärmer wird, holt langsamer Luft als alle anderen.
  final p = Float64List(_n(3.8)), brust = Filter.band(150, q: 0.9), zug = Filter.band(430, q: 0.7), gross = Filter.tief(900);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, ein = weich(u / 0.3) * weich((0.46 - u) / 0.1), aus = weich((u - 0.5) / 0.12) * weich((1 - u) / 0.36), x = z.rauschen();
    p[i] = gross.schritt(1.5 * brust.schritt(x) * (0.6 * ein + aus) + zug.schritt(x) * (0.5 * ein + 0.35 * aus));
  }
  _moden(p, z, 2.1, 0.09, const [(147, 1, 0.3), (294, 0.5, 0.2)]);
  b.mische(Probe.mono(p), _n(4.3), g: 0.9, lage: 0);
  b.addiere(_rohrkeller(4420).hall(b), 0.26);
  return b..blende(ein: 0.004, aus: 0.7);
}
