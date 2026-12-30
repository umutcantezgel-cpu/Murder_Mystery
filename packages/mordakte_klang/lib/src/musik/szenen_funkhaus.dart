part of 'szenen.dart';

// Die gespielten Anfänge von Sendeschluss ab Kapitel 2 (`lib/geschichte/ankunft/sendeschluss_*.dart`). Wer dort eine Zeit ändert,
// zieht hier mit.

/// So klingt es aus dem Kasten im Wohnzimmer: in der Mitte alles, unten und oben nichts.
void _kasten50(Float64List p, {double von = 260, double bis = 3000}) {
  final eng = [Filter.hoch(von), Filter.hoch(von), Filter.tief(bis), Filter.band(900, q: 0.9)];
  for (var i = 0; i < p.length; i++) {
    final x = eng[2].schritt(eng[1].schritt(eng[0].schritt(p[i])));
    p[i] = x + 0.6 * eng[3].schritt(x);
  }
}

/// Zwei, drei Spatzen, die sich in der Sonne über irgendetwas aufregen.
void _tschilpt(Bus b, KlangZufall z, double ab, double dauer, double g, double lage) {
  for (var t = ab; t < ab + dauer; t += 0.16 + 0.5 * math.pow(z.naechste(), 2)) {
    final q = Float64List(_n(0.09)), f = 3500 + 900 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < q.length; i++) {
      final u = i / q.length;
      ph += f * (1 + 0.35 * math.sin(math.pi * u) - 0.25 * u) / musikRate;
      q[i] = math.pow(math.sin(math.pi * u), 1.4) * (math.sin(zweiPi * ph) + 0.2 * math.sin(2 * zweiPi * ph));
    }
    b.mische(Probe.mono(q), _n(t), g: 0.14 * g * (0.4 + 0.6 * z.naechste()), lage: (lage + 0.3 * z.rauschen()).clamp(-1, 1).toDouble());
  }
}

/// Lord Ashcombe sagt lauter Dinge, die ein Mann sagt, der gleich ermordet wird. Der Kamin knistert dazu, er ist aus Zellophan.
Bus _ashcombe(KlangZufall z) {
  final p = Float64List(_n(7.4));
  void sagt(double ab, double lang, double f, double a) {
    final m = murmeln(z, lang, f).l;
    for (var i = 0; i < m.length && _n(ab) + i < p.length; i++) {
      p[_n(ab) + i] += a * m[i];
    }
  }

  sagt(0.1, 1.5, 92, 1.0);
  sagt(2.0, 0.6, 104, 1.1);
  sagt(3.0, 2.3, 86, 1.2);
  _knistert(p, z, 0, 7.0, 26, 0.16, hoch: 3200);
  // Nach dem letzten Satz sagt die Orgel, was sie davon hält.
  final orgel = Schwinger(), orgel2 = Schwinger(0.3), dunkel = Filter.tief(1500);
  for (final (ab, lang, toene) in const [(5.45, 1.7, [50, 56, 59, 65])]) {
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, h = weich(s / 0.02) * weich((lang - s) / 0.9);
      var x = 0.0;
      for (final m in toene) {
        x += math.sin(zweiPi * frequenz(m) * s * (1 + 0.0008 * math.sin(zweiPi * 6.2 * s))) + 0.5 * math.sin(2 * zweiPi * frequenz(m) * s) + 0.25 * math.sin(4 * zweiPi * frequenz(m) * s);
      }
      p[_n(ab) + i] += 0.06 * h * dunkel.schritt(x + 0.2 * orgel.saege(frequenz(38)) + 0.2 * orgel2.saege(frequenz(38) * 1.004));
    }
  }
  _kasten50(p);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4940), hall: 0.18, nach: 0.4);
}

/// Der zweite Kaffee schiebt sich ein Stück über den Studioboden. Die Tasse klappert, der Löffel dreht sich, sonst rührt sich keiner.
Bus _tasseschiebt(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _rutscht(p, z, 0.02, 0.9, 0.3, f: 1100);
  for (var t = 0.04; t < 0.95; t += 0.045 + 0.05 * z.naechste()) {
    _porzellan(p, z, t, 0.16 * (0.4 + 0.6 * z.naechste()), hoch: 0.95);
  }
  _porzellan(p, z, 0.99, 0.5, hoch: 0.9);
  _moden(p, z, 1.18, 0.12, const [(2520, 1, 0.16), (4210, 0.5, 0.09)]);
  _moden(p, z, 1.42, 0.06, const [(2490, 1, 0.14), (4170, 0.5, 0.08)]);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.7, samen: 4941), hall: 0.2, nach: 0.5);
}

/// Du winkst zurück, so leise du kannst. Der Klappstuhl kann es nicht so leise.
Bus _stuhlpetzt(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _wusch(p, z, 0.02, 0.22, 0.1, Filter.band(1300, q: 0.7), ein: 0.4);
  _quietscht(p, z, 0.2, 0.42, 0.3, 720, 1180);
  _quietscht(p, z, 0.72, 0.2, 0.2, 1100, 780);
  _moden(p, z, 0.95, 0.3, const [(410, 1, 0.04), (870, 0.6, 0.03), (1930, 0.4, 0.02)]);
  // Irgendwer zischt.
  _wusch(p, z, 1.3, 0.36, 0.2, Filter.band(5200, q: 1.0), ein: 0.12);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.7, samen: 4942), hall: 0.22, nach: 0.5);
}

/// Herrn Knopps Loge: Der Heizlüfter gibt, was er hat, die Uhr über dem Schlüsselbrett auch.
Bus _heizluefter(KlangZufall z) {
  final p = Float64List(_n(5.4)), luft = Filter.band(520, q: 0.6), blech = Filter.band(1650, q: 2.6), wand = Wanderer(z, 3);
  for (var i = 0; i < _n(5.2); i++) {
    final s = i / musikRate, h = weich(s / 0.3) * weich((5.2 - s) / 1.4), x = z.rauschen(), w = wand.schritt();
    p[i] += h * (0.26 * luft.schritt(x) + 0.07 * blech.schritt(x) + 0.012 * (1 + 0.3 * w) * math.sin(zweiPi * 48.6 * s) + 0.02 * math.sin(zweiPi * 145.8 * s) * (0.6 + 0.4 * math.sin(zweiPi * 11.3 * s)));
  }
  for (var k = 0; k < 5; k++) {
    _moden(p, z, 0.5 + k * 1.0, 0.1, [(k.isEven ? 2100 : 1850, 1, 0.012), (3400, 0.5, 0.008), (690, 0.5, 0.014)]);
  }
  return _raum(p, raum: Raum.neu(0.35, vor: 0.004, dumpf: 0.7, samen: 4943), hall: 0.16, nach: 0.3);
}

/// Sechs Schritte auf blankem Holz, zwölf Meter entfernt. Die ersten beiden sind schon vorbei, bevor man hinhört.
Bus _sechsschritte(KlangZufall z) {
  final b = Bus(_n(6.2), ring: false);
  for (var k = 0; k < 6; k++) {
    final q = Float64List(_n(0.6)), a = 0.34 + 0.13 * k;
    _stoss(q, z, 0.01, 0.8 * a, 0.004, Filter.band(1050, q: 0.8));
    _stoss(q, z, 0.012, 0.9 * a, 0.014, Filter.tief(330));
    _moden(q, z, 0.01, 0.4 * a, const [(172, 1, 0.07), (388, 0.6, 0.05), (905, 0.3, 0.03)]);
    _stoss(q, z, 0.11, 0.26 * a, 0.006, Filter.band(700, q: 0.8));
    // Am Ende bleibt jemand stehen, und die Diele merkt es sich.
    if (k == 5) _knarzt(q, z, 0.2, 0.3, 32, 0.16, f: 480);
    b.mische(Probe.mono(q), _n(0.2 + 0.72 * k), lage: -0.8 + 0.24 * k);
  }
  b.addiere(Raum.neu(1.5, vor: 0.02, dumpf: 0.6, samen: 4944).hall(b), 0.34);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Der Geschirrschrank der Kantine. Die unteren Reihen klirren, die oberen beiden haben nichts, womit sie klirren könnten.
Bus _tellerlos(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _quietscht(p, z, 0.02, 0.4, 0.14, 480, 640);
  for (var k = 0; k < 9; k++) {
    _porzellan(p, z, 0.42 + 0.05 * k + 0.03 * z.naechste(), 0.4 * math.exp(-k / 4), hoch: 0.7 + 0.2 * z.naechste());
  }
  // Oben: leere Haken aus Holz.
  for (final (t, a) in const [(1.15, 0.5), (1.38, 0.34), (1.56, 0.2)]) {
    _moden(p, z, t, a, const [(233, 1, 0.09), (512, 0.5, 0.05), (1190, 0.2, 0.03)]);
    _stoss(p, z, t, 0.3 * a, 0.004, Filter.band(900, q: 1.0));
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.012, dumpf: 0.45, samen: 4945), hall: 0.34, nach: 0.7);
}

/// Die Regie: neun Bildschirme summen, ein Lüfter dreht sich, und aus dem kleinen Lautsprecher kommt das Schloss, ganz weit weg.
Bus _bildwand(KlangZufall z) {
  final p = Float64List(_n(6.0)), fern = Float64List(_n(6.0)), luft = Filter.band(340, q: 0.6);
  for (var i = 0; i < _n(5.8); i++) {
    final s = i / musikRate, h = weich(s / 0.4) * weich((5.8 - s) / 1.5);
    p[i] += h * (0.24 * luft.schritt(z.rauschen()) + 0.012 * math.sin(zweiPi * 50 * s) + 0.014 * math.sin(zweiPi * 100 * s) + 0.012 * math.sin(zweiPi * 150.4 * s) + 0.004 * math.sin(zweiPi * 7812 * s));
  }
  // Umschalten: ein Relais, dann noch eins.
  for (final t in const [1.1, 1.24, 3.9]) {
    _moden(p, z, t, 0.24, const [(1720, 1, 0.012), (2960, 0.6, 0.009), (640, 0.6, 0.016)]);
  }
  for (final (ab, lang, f) in const [(0.4, 1.3, 96.0), (2.1, 1.0, 182.0), (3.5, 1.7, 92.0)]) {
    final m = murmeln(z, lang, f).l;
    for (var i = 0; i < m.length && _n(ab) + i < fern.length; i++) {
      fern[_n(ab) + i] += 0.7 * m[i];
    }
  }
  _kasten50(fern, von: 500, bis: 2400);
  for (var i = 0; i < p.length; i++) {
    p[i] += fern[i] * weich((p.length - i) / _n(1.2));
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.004, dumpf: 0.7, samen: 4946), hall: 0.16, nach: 0.4);
}

/// Der letzte Schein liegt. Am anderen Ende der Leitung legt jemand auf, der sehr gut bezahlt.
Bus _legtauf(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _klackt(p, z, 0.04, 0.7);
  _moden(p, z, 0.06, 0.16, const [(1240, 1, 0.12), (1580, 0.8, 0.1)]);
  // Besetzt.
  for (final ab in const [0.62, 1.22, 1.82]) {
    for (var i = 0; i < _n(0.3); i++) {
      final s = i / musikRate;
      p[_n(ab) + i] += 0.16 * weich(s / 0.006) * weich((0.3 - s) / 0.006) * math.sin(zweiPi * 425 * s);
    }
  }
  _kasten50(p, von: 340, bis: 3100);
  return _raum(p, raum: Raum.neu(0.35, vor: 0.004, dumpf: 0.7, samen: 4947), hall: 0.12, nach: 0.3);
}

/// Es passt fast. Du drückst, das Holz ächzt, es rastet ein, und dann springt es wieder heraus und rollt vom Tisch.
Bus _passtnicht(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _knarzt(p, z, 0.02, 0.44, 48, 0.4, f: 760);
  _stoss(p, z, 0.5, 0.9, 0.003, Filter.band(1500, q: 0.8));
  _moden(p, z, 0.5, 0.5, const [(420, 1, 0.03), (980, 0.6, 0.02), (2100, 0.3, 0.012)]);
  // Zu früh gefreut.
  _moden(p, z, 1.06, 0.6, const [(610, 1, 0.05), (1320, 0.7, 0.03), (2700, 0.3, 0.02)]);
  _wusch(p, z, 1.06, 0.16, 0.2, Filter.band(1700, q: 0.9), ein: 0.1);
  var t = 1.34, takt = 0.17;
  for (var k = 0; k < 9; k++) {
    _moden(p, z, t, 0.36 * math.exp(-k / 3.5), [(880 + 60 * z.rauschen(), 1, 0.02), (1900, 0.5, 0.014)]);
    t += takt;
    takt *= 0.78;
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.6, samen: 4948), hall: 0.18, nach: 0.5);
}

/// Acht Bügel an der Stange. Einmal blinzeln: Einer schabt, sieben pendeln.
Bus _buegelweg(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _wusch(p, z, 0.04, 0.2, 0.34, Filter.band(3300, q: 2.4), ein: 0.5);
  _moden(p, z, 0.22, 0.5, const [(1510, 1, 0.12), (2870, 0.7, 0.09), (4630, 0.4, 0.05)]);
  for (var k = 0; k < 7; k++) {
    final f = 0.94 + 0.12 * z.naechste();
    for (var n = 0; n < 3; n++) {
      final t = 0.36 + 0.05 * k + 0.5 * n + 0.05 * z.naechste();
      _moden(p, z, t, 0.2 * math.exp(-n / 0.9) * (1 - 0.08 * k), [(690 * f, 1, 0.05), (1480 * f, 0.6, 0.04), (3100 * f, 0.3, 0.03)]);
    }
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.012, dumpf: 0.55, samen: 4949), hall: 0.3, nach: 0.7);
}

/// Irgendwo in diesem Haus geht ein Briefträger um, der keiner ist: Schnallen, Leder, eine Klappe, und immer schon um die Ecke.
Bus _falscherbote(KlangZufall z) {
  final b = Bus(_n(5.8), ring: false);
  void hin(double t, double lage, double g, void Function(Float64List q) was) {
    final q = Float64List(_n(0.9));
    was(q);
    b.mische(Probe.mono(q), _n(t), g: g, lage: lage);
  }

  for (var k = 0; k < 8; k++) {
    final lage = -0.7 + 0.2 * k, g = 0.9 - 0.075 * k;
    hin(0.05 + 0.44 * k, lage, g, (q) {
      _stoss(q, z, 0.01, 0.34, 0.008, Filter.tief(620));
      _knarzt(q, z, 0.06, 0.16, 44, 0.13, f: 900);
      // Die Schnalle schlägt bei jedem zweiten Schritt an.
      if (k.isOdd) _moden(q, z, 0.1, 0.16, const [(2650, 1, 0.05), (4380, 0.6, 0.03)]);
    });
  }
  hin(3.75, 0.75, 0.6, (q) {
    _quietscht(q, z, 0.01, 0.16, 0.2, 900, 1350);
    _moden(q, z, 0.42, 0.6, const [(520, 1, 0.09), (1230, 0.8, 0.07), (2410, 0.5, 0.05)]);
    _moden(q, z, 0.55, 0.24, const [(530, 1, 0.07), (1250, 0.8, 0.05)]);
  });
  b.addiere(Raum.neu(1.9, vor: 0.02, dumpf: 0.5, samen: 4950).hall(b), 0.5);
  return b..blende(ein: 0.001, aus: 1.0);
}

/// Bruno ruft leise in die Kälte, zweimal zwei Silben. Von draußen antwortet nur der Wind.
Bus _rufleise(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _bruell(p, z, 0, 4.5, (s) => 0.035 * weich(s / 0.5) * weich((4.5 - s) / 1.4), regen: 0.3);
  for (final (ab, f) in const [(0.5, 150.0), (1.75, 162.0)]) {
    final form = [Filter.band(430, q: 3.2), Filter.band(950, q: 3.4), Filter.band(2350, q: 3)], s1 = Schwinger(z.naechste());
    for (var i = 0; i < _n(0.78); i++) {
      final s = i / musikRate, zweite = s > 0.3, u = zweite ? (s - 0.3) / 0.48 : s / 0.26;
      if (u > 1) continue;
      final h = math.pow(math.sin(math.pi * math.min(1, u)), 0.6), x = 0.5 * s1.saege(f * (zweite ? 0.8 : 1)) + 0.7 * z.rauschen();
      p[_n(ab) + i] += 0.5 * h * (form[0].schritt(x) + 0.8 * form[1].schritt(x) + 0.4 * form[2].schritt(x));
    }
  }
  return _raum(p, raum: Raum.neu(2.0, vor: 0.05, dumpf: 0.6, samen: 4951), hall: 0.4, nach: 1.0);
}

/// Er macht den Mund zu. Er macht ihn sehr gründlich zu.
Bus _mundzu(KlangZufall z) {
  final p = Float64List(_n(1.3));
  _atmet(p, z, 0.01, 0.16, 0.5, 900, 1700, ein: 0.7);
  _blubb(p, z, 0.2, 0.5, 340, 0.02);
  _stoss(p, z, 0.21, 0.6, 0.003, Filter.band(1900, q: 0.8));
  _stoss(p, z, 0.32, 0.6, 0.014, Filter.tief(700));
  // Und dann noch ein kleines „Mh“ hinter der Hand.
  final s1 = Schwinger(), nase = Filter.band(300, q: 2.4);
  for (var i = 0; i < _n(0.22); i++) {
    final u = i / _n(0.22);
    p[_n(0.62) + i] += 0.5 * math.sin(math.pi * u) * nase.schritt(s1.saege(142 * (1 - 0.12 * u)));
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.6, samen: 4952), hall: 0.2, nach: 0.4);
}

/// Marlies in vollem Lauf: an dir vorbei, einmal um die Ecke, und die Pinsel in ihrem Gürtel laufen mit.
Bus _marliesrennt(KlangZufall z) {
  final b = Bus(_n(4.4), ring: false);
  for (var k = 0; k < 15; k++) {
    final t = 0.04 + 0.205 * k, u = (t - 1.1) / 1.0, nah = 1 / (1 + 1.6 * u * u), q = Float64List(_n(0.5));
    _absaetze(q, z, 0.01, 1, 0.2, 1.0, f: 1500);
    _wusch(q, z, 0.05, 0.13, 0.26, Filter.band(1100, q: 0.6), ein: 0.4);
    for (var n = 0; n < 3; n++) {
      _moden(q, z, 0.03 + 0.12 * z.naechste(), 0.1, [(1500 + 900 * z.naechste(), 1, 0.02), (3300, 0.4, 0.012)]);
    }
    b.mische(Probe.mono(q), _n(t), g: nah, lage: (0.85 * u).clamp(-0.95, 0.95));
  }
  // An der Ecke rutscht sie ein Stück.
  final e = Float64List(_n(0.6));
  _quietscht(e, z, 0.02, 0.24, 0.3, 1300, 1750);
  b
    ..mische(Probe.mono(e), _n(3.16), g: 0.3, lage: 0.9)
    ..addiere(Raum.neu(1.5, vor: 0.014, dumpf: 0.5, samen: 4953).hall(b), 0.32);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Das Band auf dem Boden löst sich an einer Ecke. Du streichst es wieder fest, und es klebt an dir.
Bus _bandecke(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _reisstab(p, z, 0.02, 0.7, 0.4);
  for (final (t, a) in const [(0.9, 0.3), (1.26, 0.24), (1.6, 0.18)]) {
    _wusch(p, z, t, 0.24, a, Filter.band(1700, q: 0.8), ein: 0.3);
  }
  _reisstab(p, z, 1.98, 0.13, 0.34);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.7, samen: 4954), hall: 0.18, nach: 0.4);
}

/// Zwölf Meter Maßband laufen von allein zurück, werden immer schneller und kommen mit einem Knall an.
Bus _massbandheim(KlangZufall z) {
  final p = Float64List(_n(2.0));
  var t = 0.04, takt = 0.05;
  while (t < 1.02) {
    _moden(p, z, t, 0.14 + 0.2 * t, [(2300 + 700 * z.naechste(), 1, 0.012), (3900, 0.6, 0.008), (900, 0.4, 0.02)]);
    t += takt;
    takt = math.max(0.011, takt * 0.945);
  }
  _wusch(p, z, 0.05, 1.0, 0.24, Filter.band(2600, q: 1.1), ein: 0.9);
  _stoss(p, z, 1.05, 1.0, 0.004, Filter.band(1300, q: 0.6));
  _moden(p, z, 1.05, 0.6, const [(740, 1, 0.06), (1910, 0.7, 0.04), (3320, 0.4, 0.03)]);
  return _raum(p, raum: Raum.neu(1.0, vor: 0.012, dumpf: 0.65, samen: 4955), hall: 0.26, nach: 0.6);
}

/// Drei Noten machen sich auf den Weg zum anderen Mikrofon. Auf halber Strecke wissen sie nicht weiter.
Bus _dreinoten(KlangZufall z) {
  final b = Bus(_n(3.8), ring: false);
  for (final (ab, m, lang, lage, g) in const [(0.02, 69, 0.4, -0.7, 1.0), (0.44, 72, 0.4, -0.3, 0.9), (0.86, 76, 0.72, 0.05, 0.8)]) {
    final q = _stimme(z, [(m, 1.0, 'u')], lang);
    b.mische(Probe.mono(q), _n(ab), g: 0.8 * g, lage: lage);
  }
  // Ein fragendes Rutschen nach oben und wieder zurück.
  final p = Float64List(_n(1.0)), mund = Filter.band(760, q: 3), s1 = Schwinger();
  for (var i = 0; i < _n(0.62); i++) {
    final u = i / _n(0.62), f = frequenz(76) * math.pow(2, (u < 0.5 ? -1.4 * u : -0.7 + 2.6 * (u - 0.5)) / 12);
    p[i] += 0.4 * math.pow(math.sin(math.pi * u), 0.7) * mund.schritt(s1.saege(f.toDouble()));
  }
  b
    ..mische(Probe.mono(p), _n(1.95), g: 0.7, lage: 0.1)
    ..addiere(Raum.neu(1.6, vor: 0.018, dumpf: 0.6, samen: 4956).hall(b), 0.36);
  return b..blende(ein: 0.002, aus: 0.9);
}

/// Vierundzwanzig Birnen gehen rund um den Spiegel an, eine nach der anderen, und dann summen sie alle.
Bus _vierundzwanzig(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false), p = Float64List(_n(5.4));
  for (var k = 0; k < 24; k++) {
    final q = Float64List(_n(0.24)), f = 2350 + 26.0 * k;
    _moden(q, z, 0.004, 0.24, [(f, 1, 0.03), (1.62 * f, 0.6, 0.02), (0.38 * f, 0.4, 0.012)]);
    b.mische(Probe.mono(q), _n(0.04 + 0.052 * k), lage: 0.9 * math.sin(zweiPi * k / 24));
  }
  _neon(p, z, 0.05, 5.2, 0.12, (s) => weich(s / 1.3) * weich((5.2 - s) / 1.8));
  b
    ..mische(Probe.mono(p), 0)
    ..addiere(Raum.neu(0.7, vor: 0.008, dumpf: 0.55, samen: 4957).hall(b), 0.2);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Thea legt die Bürste hin und geht. Sie fragt nicht, warum es zwei Tassen sind.
Bus _buerstehin(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false), p = Float64List(_n(2.2));
  for (final t in const [0.04, 0.66, 1.28]) {
    _wusch(p, z, t, 0.44, 0.2, Filter.band(3600, q: 0.7), ein: 0.3);
    _knistert(p, z, t + 0.06, 0.3, 60, 0.1, hoch: 4200);
  }
  _moden(p, z, 1.9, 0.3, const [(520, 1, 0.03), (1180, 0.6, 0.02), (2600, 0.3, 0.012)]);
  b.mische(Probe.mono(p), 0, lage: 0.2);
  for (var k = 0; k < 5; k++) {
    final q = Float64List(_n(0.4));
    _absaetze(q, z, 0.01, 1, 0.3, 0.42, f: 980);
    b.mische(Probe.mono(q), _n(2.4 + 0.42 * k), g: 0.8 - 0.1 * k, lage: -0.1 - 0.16 * k);
  }
  final tuer = Float64List(_n(0.8));
  _moden(tuer, z, 0.02, 0.22, const [(1420, 1, 0.02), (640, 0.7, 0.03)]);
  _stoss(tuer, z, 0.14, 0.34, 0.02, Filter.tief(260));
  b
    ..mische(Probe.mono(tuer), _n(4.6), g: 0.8, lage: -0.8)
    ..addiere(Raum.neu(0.7, vor: 0.008, dumpf: 0.6, samen: 4958).hall(b), 0.2);
  return b..blende(ein: 0.001, aus: 0.6);
}

/// Die Leute haben den Kaffee getrunken und sind gegangen: ein Schluck, eine Tasse, ein Stuhl, eine Tür. Zwanzig Jahre lang.
Bus _kaffeegegangen(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _wusch(p, z, 0.02, 0.4, 0.22, Filter.band(2300, q: 1.6), ein: 0.7);
  _blubb(p, z, 0.52, 0.4, 230, 0.03);
  _porzellan(p, z, 0.95, 0.5, hoch: 0.95);
  _stuhlknarrt(p, z, 1.3, 0.36, 250, 0.34);
  _absaetze(p, z, 1.85, 4, 0.36, 0.42, f: 820);
  _knarzt(p, z, 3.3, 0.34, 30, 0.14, f: 560);
  _stoss(p, z, 3.74, 0.7, 0.02, Filter.tief(300));
  _moden(p, z, 3.76, 0.2, const [(1380, 1, 0.02), (720, 0.8, 0.03)]);
  return _raum(p, raum: Raum.neu(1.0, vor: 0.01, dumpf: 0.6, samen: 4959), hall: 0.26, nach: 0.6);
}

/// Die Seilbahn steht. Die Gondel hängt am Seil und schläft, und im Schlaf quietscht sie.
Bus _gondelschlaeft(KlangZufall z) {
  final p = Float64List(_n(7.0));
  _bruell(p, z, 0, 6.9, (s) => 0.16 * weich(s / 0.7) * weich((6.9 - s) / 1.8), regen: 0.15);
  for (final (t, von, bis, a) in const [(0.6, 410.0, 520.0, 0.2), (2.15, 500.0, 390.0, 0.16), (3.75, 420.0, 540.0, 0.18), (5.3, 505.0, 400.0, 0.1)]) {
    _quietscht(p, z, t, 0.7, a, von, bis);
  }
  // Das Tragseil singt, sehr tief, bis hinunter ins Tal.
  for (var i = 0; i < _n(6.4); i++) {
    final s = i / musikRate;
    p[_n(0.3) + i] += 0.05 * weich(s / 1.2) * weich((6.4 - s) / 2.0) * (math.sin(zweiPi * 73.4 * s) + 0.6 * math.sin(zweiPi * 110.3 * s) + 0.3 * math.sin(zweiPi * 146.5 * s));
  }
  return _raum(p, raum: Raum.neu(2.4, vor: 0.04, dumpf: 0.55, samen: 4960), hall: 0.36, nach: 1.2);
}

/// Alle schlafen, verteilt wie Gäste nach einem zu langen Fest: links zwei Brüder im Wechsel, in der Mitte Enzo mit Pfiff, rechts
/// jemand, die sogar im Schlaf leise ist.
Bus _hausschlaeft(KlangZufall z) {
  final b = Bus(_n(8.6), ring: false);
  void schlaeft(double ab, double takt, List<int> pfiff, double g, double lage) {
    final q = Float64List(_n(takt + 0.4));
    _schnarcht(q, z, 0.01, takt, pfiff);
    b.mische(Probe.mono(q), _n(ab), g: g, lage: lage);
  }

  for (final (t, k) in const [(0.1, 0), (2.9, 0), (5.7, 0)]) {
    schlaeft(t, 2.5, const [], 0.7, -0.75 + k);
  }
  for (final t in const [1.45, 4.25]) {
    schlaeft(t, 2.4, const [], 0.42, -0.55);
  }
  schlaeft(0.9, 3.0, const [74, 71], 0.34, 0.1);
  schlaeft(4.6, 3.0, const [74, 69], 0.3, 0.1);
  for (final t in const [2.0, 5.2]) {
    final q = Float64List(_n(3.0));
    _atmet(q, z, 0.01, 1.2, 0.1, 700, 1000, ein: 0.5);
    _atmet(q, z, 1.4, 1.4, 0.1, 900, 500, ein: 0.3);
    b.mische(Probe.mono(q), _n(t), lage: 0.75);
  }
  b.addiere(Raum.neu(1.3, vor: 0.016, dumpf: 0.65, samen: 4961).hall(b), 0.3);
  return b..blende(ein: 0.05, aus: 1.2);
}

/// Im Fernseher kommt nichts mehr, aber das kommt sehr zuverlässig.
Bus _nichtsmehr(KlangZufall z) {
  final p = Float64List(_n(5.6)), roehre = Filter.band(3100, q: 0.4), bild = Wanderer(z, 14);
  for (var i = 0; i < _n(5.4); i++) {
    final s = i / musikRate, h = weich(s / 0.2) * weich((5.4 - s) / 1.6);
    p[i] += h * (0.2 * (0.9 + 0.15 * bild.schritt()) * roehre.schritt(z.rauschen()) + 0.012 * math.sin(zweiPi * 100 * s) + 0.006 * math.sin(zweiPi * 7812 * s));
  }
  _kasten50(p, von: 90, bis: 5200);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.75, samen: 4962), hall: 0.16, nach: 0.4);
}

/// Seit heute Morgen tropft es: Zapfen, Rinne, Fensterblech, und jeder Tropfen hat einen anderen Ton. Die Spatzen reden darüber.
Bus _tautropft(KlangZufall z) {
  final b = Bus(_n(7.2), ring: false);
  for (final (takt, f, lage, blech) in const [(0.74, 640.0, -0.6, true), (1.13, 820.0, 0.0, false), (0.91, 540.0, 0.55, true), (1.57, 950.0, 0.85, false)]) {
    final q = Float64List(_n(7.0));
    for (var t = 0.1 + 0.6 * z.naechste(); t < 6.4; t += takt * (0.94 + 0.12 * z.naechste())) {
      final a = 0.34 * weich((6.9 - t) / 1.6);
      if (blech) {
        _moden(q, z, t, 0.5 * a, [(1.4 * f, 1, 0.05), (3.1 * f, 0.6, 0.03), (5.2 * f, 0.3, 0.02)]);
      } else {
        _plitscht(q, z, t, f, a);
      }
    }
    b.mische(Probe.mono(q), 0, lage: lage);
  }
  _tschilpt(b, z, 1.2, 4.6, 0.3, 0.3);
  b.addiere(Raum.neu(1.0, vor: 0.02, dumpf: 0.6, samen: 4963).hall(b), 0.16);
  return b..blende(ein: 0.02, aus: 1.2);
}

/// „In die Brückenstraße“, hast du gesagt. Er lacht mit dem ganzen Bauch, haut auf den Tisch, und dann kommt der Stempel.
Bus _urlaubsstempel(KlangZufall z) {
  final b = Bus(_n(3.8), ring: false), p = Float64List(_n(3.4));
  var t = 0.05;
  for (var k = 0; k < 7; k++) {
    _ho(p, z, t, 0.2, 128 - 5.0 * k, 0.6 - 0.05 * k);
    t += 0.21 + 0.012 * k;
  }
  for (final s in const [0.62, 1.08]) {
    _stoss(p, z, s, 0.8, 0.018, Filter.tief(420));
    _porzellan(p, z, s + 0.02, 0.14, hoch: 1.1);
  }
  _stoss(p, z, 2.5, 1.2, 0.008, Filter.tief(900));
  _moden(p, z, 2.5, 0.5, const [(150, 1, 0.06), (380, 0.5, 0.04)]);
  _wusch(p, z, 2.62, 0.2, 0.12, Filter.band(2400, q: 0.8), ein: 0.4);
  b
    ..mische(Probe.mono(p), 0)
    ..addiere(Raum.neu(0.7, vor: 0.008, dumpf: 0.65, samen: 4964).hall(b), 0.2);
  return b..blende(ein: 0.001, aus: 0.5);
}

/// Das Ausschnittbüro: eine kleine alte Dame schneidet, legt weg und hängt an die Klammer. Durch das offene Fenster hört man die Straße.
Bus _ausschnittbuero(KlangZufall z) {
  final b = Bus(_n(6.0), ring: false), p = Float64List(_n(5.8)), gasse = Filter.tief(380);
  for (var i = 0; i < _n(5.6); i++) {
    final s = i / musikRate;
    p[i] += 0.04 * weich(s / 0.6) * weich((5.6 - s) / 1.6) * gasse.schritt(z.rauschen());
  }
  b.mische(Probe.mono(p), 0);
  for (final (k, t) in const [0.4, 0.74, 1.08, 1.42, 2.9, 3.24, 3.58].indexed) {
    b.mische(schere(2400, 0.3, 0.6, z), _n(t), g: 0.7 + 0.05 * (k % 3), lage: 0.2);
  }
  for (final t in const [2.1, 4.3]) {
    final q = Float64List(_n(0.8));
    _wusch(q, z, 0.01, 0.24, 0.24, Filter.band(2600, q: 0.7), ein: 0.3);
    _moden(q, z, 0.4, 0.34, const [(980, 1, 0.02), (2300, 0.6, 0.014)]);
    b.mische(Probe.mono(q), _n(t), lage: 0.35);
  }
  _tschilpt(b, z, 1.6, 3.0, 0.16, -0.6);
  b.addiere(Raum.neu(0.8, vor: 0.012, dumpf: 0.6, samen: 4965).hall(b), 0.18);
  return b..blende(ein: 0.02, aus: 1.0);
}

/// Die Glocke am Tor des Untersuchungsgefängnisses. Man zieht, irgendwo weit drinnen läutet es, und das Fensterchen geht auf.
Bus _gefaengnisglocke(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false), p = Float64List(_n(5.2)), fern = Float64List(_n(3.0));
  _quietscht(p, z, 0.02, 0.36, 0.2, 380, 560);
  _moden(p, z, 0.4, 0.4, const [(310, 1, 0.04), (760, 0.6, 0.03)]);
  for (var k = 0; k < 4; k++) {
    _moden(fern, z, 0.02 + 0.36 * k, 0.5 * math.exp(-k / 2.4), [(k.isEven ? 1046 : 1040, 1, 0.5), (2510, 0.5, 0.24), (4180, 0.25, 0.12)]);
  }
  final wand = Filter.tief(2300);
  for (var i = 0; i < fern.length; i++) {
    fern[i] = wand.schritt(fern[i]);
  }
  // Riegel, Fensterchen, zwei Augen.
  _wusch(p, z, 2.9, 0.22, 0.3, Filter.band(1500, q: 2.2), ein: 0.6);
  _stoss(p, z, 3.13, 0.9, 0.006, Filter.tief(1200));
  _moden(p, z, 3.13, 0.5, const [(270, 1, 0.08), (640, 0.7, 0.06), (1480, 0.4, 0.04)]);
  b
    ..mische(Probe.mono(p), 0)
    ..mische(Probe.mono(fern), _n(0.62), g: 0.5, lage: 0.2)
    ..addiere(Raum.neu(2.2, vor: 0.03, dumpf: 0.5, samen: 4966).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 1.2);
}
