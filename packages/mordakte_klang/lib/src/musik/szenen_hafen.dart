part of 'szenen.dart';

// Ein dritter April am Hafen: eine Barkasse, die rückwärts kommt, elfmal
// Pfeffer, eine Minute dunkel und ein Ei, genau in der Mitte geteilt.

/// Der Kai: viel Himmel, und drüben die Speicher geben erst spät etwas zurück.
Raum _amKai() => Raum.neu(1.5, vor: 0.07, dumpf: 0.62, samen: 3501);

/// Drinnen, wo es nach Tee und nach Papier riecht.
Raum _stube(int samen) => Raum.neu(0.5, vor: 0.007, dumpf: 0.7, samen: samen);

/// Ein Schiffshorn. Je größer das Schiff, desto tiefer [f], und desto länger überlegt es.
void _schiffstutet(Float64List p, KlangZufall z, double ab, double dauer, double f, double a, {double rau = 0.3}) {
  final s1 = Schwinger(z.naechste()), s2 = Schwinger(z.naechste()), s3 = Schwinger(z.naechste()), dumpf = Filter.tief(math.min(2400, 7 * f)), brust = Filter.band(2.6 * f, q: 1.2), luft = Filter.band(5 * f, q: 0.7);
  for (var i = 0; i < _n(dauer + 0.5) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, u = f * (0.94 + 0.06 * weich(s / 0.45)) * (1 - 0.05 * weich((s - dauer) / 0.4));
    final x = s1.saege(u) + 0.8 * s2.saege(u * 1.498) + rau * s3.saege(u * 0.5);
    p[_n(ab) + i] += a * weich(s / 0.18) * weich((dauer + 0.35 - s) / 0.35) * (dumpf.schritt(x) + 0.7 * brust.schritt(x) + 0.25 * luft.schritt(z.rauschen()));
  }
}

/// Wasser, das an Holz schlägt und sich hinterher hineinredet.
void _platscht(Float64List p, KlangZufall z, double ab, double a) {
  _wusch(p, z, ab, 0.55, 0.5 * a, Filter.band(560 + 240 * z.naechste(), q: 0.8), ein: 0.15);
  _moden(p, z, ab + 0.1, 0.25 * a, const [(76, 1, 0.22), (133, 0.5, 0.15)]);
  for (var k = 0; k < 5; k++) {
    final t = ab + 0.08 + 0.4 * z.naechste(), f = 600 + 800 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < _n(0.07) && _n(t) + i < p.length; i++) {
      final s = i / musikRate;
      ph += f * (1 + 11 * s) / musikRate;
      p[_n(t) + i] += 0.2 * a * math.sin(zweiPi * ph) * weich(s / 0.003) * math.exp(-s / 0.018);
    }
  }
}

/// Ein Tau, das sich strafft: Es knarrt erst tief, dann hält es.
void _tauStrafft(Float64List p, KlangZufall z, double ab, double lang, double a, double f) {
  _knarzt(p, z, ab, lang, 46, a, f: f);
  _wusch(p, z, ab, lang, 0.09 * a, Filter.band(900, q: 0.7), ein: 0.7);
}

/// Der Schaffner locht eine Fahrkarte von 1961. Er macht es sehr langsam.
Bus _lochzange(KlangZufall z) {
  final p = Float64List(_n(2.5));
  _moden(p, z, 0.05, 0.06, const [(1900, 1, 0.05), (3300, 0.6, 0.04)]);
  // Die Feder gibt nach, die Pappe noch nicht.
  _knarzt(p, z, 0.2, 0.75, 30, 0.35, f: 1350);
  _wusch(p, z, 0.3, 0.7, 0.05, Filter.band(2600, q: 0.8), ein: 0.8);
  _stoss(p, z, 1.02, 1.2, 0.0022, Filter.band(1900, q: 0.6));
  _moden(p, z, 1.02, 0.42, const [(320, 0.8, 0.06), (980, 0.7, 0.05), (2650, 1, 0.12), (4100, 0.5, 0.08)]);
  _moden(p, z, 1.3, 0.12, const [(2300, 1, 0.09), (3900, 0.5, 0.05)]);
  // Ein kleines rundes Stück Pappe fällt auf den Boden. So eins gab es lange nicht.
  for (final (t, a) in const [(1.62, 1.0), (1.74, 0.55), (1.81, 0.3), (1.85, 0.16)]) {
    _stoss(p, z, t, 0.13 * a, 0.0016, Filter.band(3100, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.6, samen: 3502), hall: 0.2, nach: 0.5);
}

/// Die Anzeigetafel überlegt es sich anders, und ein Junge duckt sich.
Bus _tafelblaettert(KlangZufall z) {
  final p = Float64List(_n(2.7));
  var t = 0.03;
  for (var k = 0; k < 74 && t < 2.5; k++) {
    final u = k / 74, a = (0.5 + 0.5 * z.naechste()) * (1 - 0.35 * u);
    _moden(p, z, t, 0.17 * a, [(1500 + 900 * z.naechste(), 0.8, 0.018), (3900, 0.4, 0.009), (540, 0.6, 0.024)]);
    _stoss(p, z, t, 0.12 * a, 0.002, Filter.hoch(2500));
    t += u < 0.8 ? 0.017 + 0.017 * z.naechste() : 0.05 + 0.1 * z.naechste();
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.5, samen: 3503), hall: 0.4, nach: 1.0);
}

/// Neun Fische auf einmal, mit einem einzigen Heber.
Bus _neunfische(KlangZufall z) {
  final p = Float64List(_n(3.4)), fett = Filter.hoch(2900), fett2 = Filter.tief(9000);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.05 * fett2.schritt(fett.schritt(z.rauschen())) * weich(s / 0.2) * weich((3.4 - s) / 1.0);
  }
  var t = 0.3;
  for (var k = 0; k < 9; k++) {
    _stoss(p, z, t, 0.5, 0.0025, Filter.band(2300, q: 0.8));
    _moden(p, z, t, 0.13, const [(880, 1, 0.12), (2240, 0.7, 0.08), (3900, 0.3, 0.05)]);
    _wusch(p, z, t + 0.07, 0.4, 0.3, Filter.hoch(3300), ein: 0.05);
    _stoss(p, z, t + 0.09, 0.35, 0.018, Filter.band(420, q: 0.8));
    t += 0.19 + 0.03 * z.naechste();
  }
  return _raum(p, raum: _stube(3504), hall: 0.14, nach: 0.4);
}

/// Elfmal. Das war der gute.
Bus _pfeffer(KlangZufall z) {
  final p = Float64List(_n(8.4)), o = Schwinger(z.naechste());
  void hatschi(double ab, double a, double hoch, {bool holtLuft = false}) {
    if (holtLuft) {
      _wusch(p, z, ab - 0.5, 0.48, 0.2 * a, Filter.band(1250 * hoch, q: 1.2), ein: 0.85);
    }
    final mund = Filter.band(700 * hoch, q: 2.4), zahn = Filter.band(3000 * hoch, q: 0.6), nase = Filter.band(1350 * hoch, q: 1.6);
    for (var i = 0; i < _n(0.34) && _n(ab) + i < p.length; i++) {
      final s = i / musikRate, w = z.rauschen(), stimme = o.saege(290 * hoch * (1.1 - 1.2 * s));
      p[_n(ab) + i] += a * (weich(s / 0.006) * math.exp(-s / 0.045) * (0.9 * zahn.schritt(w) + 0.6 * nase.schritt(w)) + 0.75 * weich((s - 0.03) / 0.02) * math.exp(-math.max(0, s - 0.05) / 0.06) * mund.schritt(stimme + 0.3 * w));
    }
  }

  // Erst höflich, dann schnell hintereinander, und einer kommt noch nach.
  hatschi(0.62, 1.0, 1.0, holtLuft: true);
  hatschi(1.42, 0.85, 1.04, holtLuft: true);
  for (var k = 0; k < 8; k++) {
    hatschi(2.2 + 0.36 * k - 0.007 * k * k, 0.62 + 0.05 * (k % 3), 1.05 + 0.035 * k);
  }
  hatschi(7.0, 1.1, 0.94, holtLuft: true);
  return _raum(p, raum: _stube(3505), hall: 0.2, nach: 0.6);
}

/// Der Ständer mit den dreißig Hafenkarten. Er quietscht beim Drehen.
Bus _kartenstaender(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _angel(p, z, 0.05, 0.7, 0.26, 980, 1330, ruck: 22);
  _angel(p, z, 0.95, 0.5, 0.2, 1300, 1050, ruck: 26);
  _angel(p, z, 1.75, 0.85, 0.24, 940, 1420, ruck: 19);
  for (var t = 0.1; t < 2.6; t += 0.07 + 0.1 * z.naechste()) {
    _stoss(p, z, t, 0.05 + 0.08 * z.naechste(), 0.002, Filter.band(2300 + 900 * z.naechste(), q: 0.7));
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Mitten im Satz: Es knackt im Lautsprecher, und der ganze Hafen horcht.
Bus _lautsprecherknackt(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _lampensummen(p, z, 0, 0.32, (s) => 0.05 * weich((0.3 - s) / 0.01));
  _stoss(p, z, 0.3, 1.1, 0.003, Filter.band(1500, q: 0.6));
  _moden(p, z, 0.3, 0.3, const [(240, 1, 0.05), (890, 0.7, 0.05), (1720, 0.6, 0.04)]);
  _stoss(p, z, 0.36, 0.4, 0.0015, Filter.band(2400, q: 0.8));
  return _raum(p, raum: _amKai(), hall: 0.7, nach: 1.6);
}

/// Oben am Fenster schaltet jemand ein: Knacken, Brummen, Luft.
Bus _lautsprecheran(KlangZufall z) {
  final p = Float64List(_n(2.0)), a = Filter.band(1700, q: 0.6);
  _stoss(p, z, 0.06, 0.9, 0.003, Filter.band(1400, q: 0.6));
  _moden(p, z, 0.06, 0.25, const [(260, 1, 0.06), (930, 0.7, 0.05)]);
  _lampensummen(p, z, 0.08, 1.8, (s) => 0.045 * weich(s / 0.1) * weich((1.8 - s) / 0.4));
  for (var i = _n(0.08); i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.05 * a.schritt(z.rauschen()) * weich((s - 0.08) / 0.1) * weich((1.9 - s) / 0.5);
  }
  return _raum(p, raum: _amKai(), hall: 0.55, nach: 1.2);
}

/// Der Riegel, dann die ganze Klappe im Giebel: Auf einmal ist da sehr viel Luft.
Bus _giebelklappe(KlangZufall z) {
  final p = Float64List(_n(4.0));
  _wusch(p, z, 0.05, 0.32, 0.22, Filter.band(1500, q: 1), ein: 0.6);
  _moden(p, z, 0.36, 0.5, const [(210, 1, 0.12), (640, 0.7, 0.1), (1480, 0.5, 0.12), (2700, 0.3, 0.07)]);
  _angel(p, z, 0.75, 1.3, 0.34, 170, 262, ruck: 17);
  _stoss(p, z, 2.1, 1.3, 0.06, Filter.tief(190));
  _moden(p, z, 2.1, 0.4, const [(88, 1, 0.3), (177, 0.6, 0.2), (420, 0.3, 0.1)]);
  _wusch(p, z, 1.2, 2.7, 0.12, Filter.band(720, q: 0.6), ein: 0.4);
  _wusch(p, z, 1.3, 2.6, 0.05, Filter.band(2300, q: 0.5), ein: 0.5);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.014, dumpf: 0.7, samen: 3506), hall: 0.25, nach: 0.8);
}

/// Ein Schrankkoffer, zugesperrt seit gestern. Er hat die ganze Nacht die Luft angehalten.
Bus _kofferspringt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, f) in const [(0.05, 1.0), (0.24, 1.07)]) {
    _moden(p, z, t, 0.42, [(1180 * f, 1, 0.08), (2560 * f, 0.7, 0.06), (420 * f, 0.6, 0.05)]);
    _stoss(p, z, t, 0.7, 0.002, Filter.band(2300, q: 0.7));
  }
  _stoss(p, z, 0.42, 0.8, 0.03, Filter.band(260, q: 0.7));
  _wusch(p, z, 0.42, 0.7, 0.3, Filter.band(620, q: 0.5), ein: 0.12);
  _angel(p, z, 0.5, 0.6, 0.12, 330, 420, ruck: 24);
  _wusch(p, z, 0.75, 1.2, 0.13, Filter.band(1100, q: 0.4), ein: 0.25);
  for (var k = 0; k < 5; k++) {
    _wusch(p, z, 0.95 + 0.2 * k, 0.22, 0.07, Filter.band(1700 + 300 * z.naechste(), q: 0.5), ein: 0.3);
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.018, dumpf: 0.55, samen: 3507), hall: 0.25, nach: 0.8);
}

/// Der Stecker sitzt, die Nummer vier brennt. Acht kleine Füße ziehen um.
Bus _spinnezieht(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _stoss(p, z, 0.05, 0.6, 0.004, Filter.band(1300, q: 0.7));
  _moden(p, z, 0.05, 0.2, const [(410, 1, 0.05), (1250, 0.6, 0.04)]);
  _lampensummen(p, z, 0.1, 4.1, (s) => 0.05 * weich(s / 0.5) * weich((4.0 - s) / 0.9));
  _moden(p, z, 0.32, 0.07, const [(2900, 1, 0.35), (4350, 0.5, 0.2)]);
  // Achtmal, eine kleine Pause (sie nimmt etwas mit), achtmal.
  for (final (ab, zahl) in const [(1.3, 8), (2.25, 8), (2.95, 5)]) {
    for (var k = 0; k < zahl; k++) {
      _stoss(p, z, ab + 0.066 * k + 0.012 * z.naechste(), 0.1, 0.0012, Filter.band(4300 + 900 * z.naechste(), q: 1.2));
    }
  }
  return _raum(p, raum: _stube(3508), hall: 0.16, nach: 0.4);
}

/// Das Licht aus und wieder an, zweimal. Es ist ein großer Schalter.
Bus _lichtzweimal(KlangZufall z) {
  final p = Float64List(_n(3.1));
  _lampensummen(p, z, 0, 0.3, (s) => 0.05 * weich(s / 0.05) * weich((0.27 - s) / 0.015));
  for (final (aus, an) in const [(0.27, 0.92), (1.55, 2.2)]) {
    _hebel(p, z, aus, 0.7);
    _hebel(p, z, an, 0.85);
    final lang = an < 1 ? 0.63 : 0.85;
    _lampensummen(p, z, an + 0.02, lang, (s) => 0.05 * weich(s / 0.08) * weich((lang - 0.02 - s) / (an < 1 ? 0.015 : 0.3)));
  }
  return _raum(p, raum: _stube(3509), hall: 0.2, nach: 0.5);
}

/// Neun Krähen fliegen auf, weit hinten zwischen den Speichern.
Bus _kraehenhoch(KlangZufall z) {
  final p = Float64List(_n(4.6)), fern = Filter.tief(2900);
  void kraeht(double ab, double f, double a) {
    final rachen = Filter.band(1250, q: 1.3), schnabel = Filter.band(2200, q: 1.8), rau = Wanderer(z, 60);
    var ph = 0.0;
    for (var i = 0; i < _n(0.34) && _n(ab) + i < p.length; i++) {
      final s = i / musikRate, u = s / 0.34;
      ph += f * (1.05 - 0.22 * u + 0.12 * rau.schritt()) / musikRate;
      final x = (2 * (ph % 1) - 1) * (0.55 + 0.45 * math.sin(zweiPi * 61 * s)) + 0.45 * z.rauschen();
      p[_n(ab) + i] += a * weich(u / 0.12) * weich((1 - u) / 0.3) * (rachen.schritt(x) + 0.6 * schnabel.schritt(x));
    }
  }

  for (var k = 0; k < 9; k++) {
    // Jede schlägt erst schnell und schwer, dann ruhiger.
    var t = 0.1 + 0.22 * z.naechste() * (k + 1) * 0.5;
    for (var schlag = 0; schlag < 13; schlag++) {
      _wusch(p, z, t, 0.09, 0.16 * math.pow(0.88, schlag), Filter.band(480 + 260 * z.naechste(), q: 0.8), ein: 0.35);
      t += 0.1 + 0.006 * schlag + 0.02 * z.naechste();
    }
  }
  for (final (t, f, a) in const [(0.25, 540.0, 0.7), (0.72, 610.0, 0.5), (1.1, 520.0, 0.8), (1.62, 585.0, 0.45), (1.98, 575.0, 0.4), (2.9, 530.0, 0.3)]) {
    kraeht(t, f, 0.6 * a);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: _amKai(), hall: 0.8, nach: 1.4);
}

/// Es ist sehr still in der Station. Man hört nur den Stuhl.
Bus _drehstuhl(KlangZufall z) {
  final p = Float64List(_n(1.9));
  _angel(p, z, 0.1, 0.55, 0.2, 720, 900, ruck: 15);
  _angel(p, z, 1.0, 0.34, 0.12, 880, 760, ruck: 18);
  _stoss(p, z, 1.4, 0.12, 0.02, Filter.tief(380));
  return _raum(p, raum: _stube(3510), hall: 0.22, nach: 0.5);
}

/// „Moin“, mit der Feder geschrieben. Dann pustet jemand, bis die Tinte trocken ist.
Bus _tintetrocken(KlangZufall z) {
  final p = Float64List(_n(4.6)), feder = Filter.band(3400, q: 0.9);
  // Vier Buchstaben, und der Punkt auf dem i zuletzt.
  for (final (ab, lang) in const [(0.05, 0.42), (0.55, 0.26), (0.88, 0.14), (1.08, 0.3)]) {
    _wusch(p, z, ab, lang, 0.15, feder, ein: 0.3);
    for (var t = ab; t < ab + lang; t += 0.013 + 0.012 * z.naechste()) {
      _stoss(p, z, t, 0.05 * z.naechste(), 0.001, Filter.hoch(3800));
    }
  }
  _stoss(p, z, 1.62, 0.22, 0.002, Filter.band(2600, q: 0.8));
  _wusch(p, z, 2.05, 1.15, 0.22, Filter.band(1050, q: 0.6), ein: 0.25);
  _wusch(p, z, 2.05, 1.1, 0.12, Filter.band(2900, q: 0.6), ein: 0.2);
  _wusch(p, z, 3.5, 0.75, 0.13, Filter.band(1150, q: 0.6), ein: 0.25);
  return _raum(p, raum: _stube(3511), hall: 0.14, nach: 0.4);
}

/// Der Ponton hebt sich, einen Finger breit. Dann noch einen.
Bus _pontonhebt(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (final (ab, f, a) in const [(0.4, 92.0, 0.8), (3.3, 101.0, 1.0)]) {
    _angel(p, z, ab, 1.5, 0.34 * a, f, 1.32 * f, ruck: 11);
    _knarzt(p, z, ab + 0.2, 1.5, 17, 0.5 * a, f: 340);
    _moden(p, z, ab + 1.6, 0.3 * a, const [(58, 1, 0.5), (117, 0.6, 0.35), (251, 0.2, 0.2)]);
  }
  for (final (t, a) in const [(0.05, 0.25), (1.5, 0.3), (2.6, 0.25), (4.5, 0.4), (5.4, 0.28)]) {
    _platscht(p, z, t, a);
  }
  return _raum(p, raum: _amKai(), hall: 0.22, nach: 0.8);
}

/// Um zehn vor sechs tutet es zwischen den Speichern. Dann kommt sie, mit dem
/// Heck zuerst: Der Motor klopft, das Wasser drängt sich vor ihr her.
Bus _friedakommt(KlangZufall z) {
  final p = Float64List(_n(10.4)), nah = Float64List(p.length);
  _schiffstutet(p, z, 0.05, 0.55, 233, 0.34, rau: 0.2);
  _schiffstutet(p, z, 0.82, 1.25, 233, 0.38, rau: 0.2);
  // Rückwärts dreht die Maschine schneller, als sie vorankommt.
  _diesel(nah, z, 1.6, 8.6, (s) => s < 6.2 ? -1.02 + 0.03 * s : -0.83 - 0.45 * weich((s - 6.2) / 1.2), (s) => 0.5 * weich(s / 4.5) * weich((8.6 - s) / 1.2));
  final schaum = Filter.band(850, q: 0.4), gischt = Filter.hoch(2400);
  for (var i = _n(2.2); i < nah.length; i++) {
    final s = i / musikRate - 2.2, h = weich(s / 4.2) * weich((7.9 - s) / 2.4);
    nah[i] += h * (0.16 * schaum.schritt(z.rauschen()) + 0.035 * gischt.schritt(z.rauschen())) * (0.75 + 0.25 * math.sin(zweiPi * 1.6 * s));
  }
  for (var i = 0; i < p.length; i++) {
    p[i] += nah[i];
  }
  _platscht(p, z, 7.7, 0.5);
  _platscht(p, z, 8.8, 0.4);
  return _raum(p, raum: _amKai(), hall: 0.4, nach: 1.4);
}

/// Tjark fängt die Leine, legt sie um den Poller und steckt den Knoten. Beim ersten Mal.
Bus _leinefest(KlangZufall z) {
  final p = Float64List(_n(3.9));
  _wusch(p, z, 0.02, 0.5, 0.2, Filter.band(700, q: 0.6), ein: 0.75);
  _stoss(p, z, 0.52, 0.8, 0.02, Filter.band(380, q: 0.7));
  _stoss(p, z, 0.54, 0.35, 0.006, Filter.band(1700, q: 0.7));
  for (final (ab, a) in const [(0.95, 1.0), (1.5, 0.85)]) {
    _wusch(p, z, ab, 0.4, 0.3 * a, Filter.band(1150, q: 0.7), ein: 0.4);
    _moden(p, z, ab + 0.3, 0.16 * a, const [(148, 1, 0.16), (391, 0.5, 0.12)]);
  }
  _tauStrafft(p, z, 2.05, 1.0, 1.0, 420);
  _stoss(p, z, 3.05, 0.6, 0.025, Filter.tief(300));
  _moden(p, z, 3.05, 0.22, const [(121, 1, 0.22), (262, 0.5, 0.15)]);
  return _raum(p, raum: _amKai(), hall: 0.18, nach: 0.7);
}

/// Ein Teller wird hochgehoben. Darunter liegt seit heute Morgen etwas.
Bus _tellerhoch(KlangZufall z) {
  final p = Float64List(_n(3.3));
  _moden(p, z, 0.05, 0.16, const [(1830, 1, 0.22), (3120, 0.7, 0.16), (4710, 0.4, 0.1)]);
  _wusch(p, z, 0.06, 0.25, 0.08, Filter.band(1900, q: 0.7), ein: 0.5);
  _moden(p, z, 0.72, 0.2, const [(1210, 1, 0.12), (2690, 0.6, 0.1)]);
  for (final (ab, lang) in const [(1.05, 0.34), (1.65, 0.4), (2.4, 0.5)]) {
    _wusch(p, z, ab, lang, 0.12, Filter.band(2700, q: 0.6), ein: 0.35);
    for (var k = 0; k < 9; k++) {
      _stoss(p, z, ab + lang * z.naechste(), 0.14 * z.naechste(), 0.0016, Filter.band(3300, q: 0.7));
    }
    _stoss(p, z, ab + lang, 0.12, 0.006, Filter.band(900, q: 0.8));
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Eine Minute dunkel: der Stecker, das Wasser, und jemand, der sich die Nase
/// putzt. Es könnten auch zwei sein.
Bus _minutedunkel(KlangZufall z) {
  final p = Float64List(_n(9.6)), o = Schwinger(z.naechste()), rau = Wanderer(z, 45);
  _lampensummen(p, z, 0, 0.5, (s) => 0.04 * weich(s / 0.1) * weich((0.45 - s) / 0.012));
  _stoss(p, z, 0.45, 0.7, 0.004, Filter.band(1200, q: 0.7));
  _moden(p, z, 0.45, 0.2, const [(380, 1, 0.05), (1130, 0.6, 0.04)]);
  for (final (t, a) in const [(1.0, 0.22), (2.5, 0.3), (3.9, 0.2), (5.3, 0.27), (6.9, 0.22), (8.2, 0.28)]) {
    _platscht(p, z, t, a);
  }
  _knarzt(p, z, 3.2, 1.1, 12, 0.3, f: 300);
  void putzt(double ab, double dauer, double f, double a, double hell) {
    final n1 = Filter.band(560 * hell, q: 2.2), n2 = Filter.band(1350 * hell, q: 2.6), luft = Filter.band(2100, q: 0.6);
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, u = s / dauer, q = o.saege(f * (1 + 0.22 * u + 0.06 * rau.schritt()));
      p[_n(ab) + i] += a * weich(u / 0.08) * weich((1 - u) / 0.35) * (0.5 * n1.schritt(q) + 0.35 * n2.schritt(q) + 0.3 * luft.schritt(z.rauschen()));
    }
  }

  putzt(4.5, 0.4, 235, 0.32, 1.15);
  putzt(6.0, 0.55, 158, 0.42, 0.9);
  putzt(6.75, 0.3, 172, 0.26, 0.9);
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.5);
}

/// Ein weiches Ei, genau in der Mitte durch, von oben bis unten. Damit kennt sie sich aus.
Bus _eihaelften(KlangZufall z) {
  final p = Float64List(_n(2.5));
  _moden(p, z, 0.05, 0.05, const [(2500, 1, 0.2), (4100, 0.5, 0.12)]);
  for (var k = 0; k < 12; k++) {
    _stoss(p, z, 0.3 + 0.03 * k + 0.012 * z.naechste(), 0.16 + 0.16 * z.naechste(), 0.0013, Filter.band(3000 + 1100 * z.naechste(), q: 0.8));
  }
  _wusch(p, z, 0.35, 0.55, 0.1, Filter.band(700, q: 0.9), ein: 0.6);
  _stoss(p, z, 0.93, 0.35, 0.005, Filter.band(1500, q: 0.8));
  _moden(p, z, 0.93, 0.2, const [(1650, 1, 0.24), (2980, 0.7, 0.17), (4600, 0.35, 0.1)]);
  // Die eine Hälfte geht hinüber auf den anderen Teller.
  _moden(p, z, 1.75, 0.13, const [(1530, 1, 0.22), (2790, 0.6, 0.15)]);
  _stoss(p, z, 1.76, 0.16, 0.014, Filter.band(500, q: 0.8));
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Die Schiffsglocke der „Frieda“: zwei Doppelschläge, wie es sich gehört.
Bus _schiffsglocke(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (final (t, a) in const [(0.05, 1.0), (0.38, 0.85), (1.35, 0.95), (1.68, 0.9)]) {
    _moden(p, z, t, 0.24 * a, const [(1046, 1, 1.9), (2093, 0.55, 1.2), (2510, 0.5, 1.3), (3180, 0.35, 0.8), (4420, 0.25, 0.5), (523, 0.35, 1.6)]);
    _stoss(p, z, t, 0.5 * a, 0.0015, Filter.band(3600, q: 0.7));
  }
  return _raum(p, raum: _amKai(), hall: 0.35, nach: 1.2);
}

/// Ein dickes Ende und ein dünnes. Milo zieht fest. Es hält.
Bus _knotenhaelt(KlangZufall z) {
  final p = Float64List(_n(2.1));
  _wusch(p, z, 0.05, 0.4, 0.16, Filter.band(1500, q: 0.7), ein: 0.4);
  _wusch(p, z, 0.5, 0.35, 0.13, Filter.band(2100, q: 0.7), ein: 0.4);
  _tauStrafft(p, z, 0.95, 0.65, 0.7, 560);
  _stoss(p, z, 1.6, 0.3, 0.012, Filter.band(420, q: 0.7));
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Der Frachter aus Valparaíso antwortet. Er überlegt kurz, dann meint er es
/// ernst, und der Strom trägt es dreimal weiter.
Bus _frachterantwortet(KlangZufall z) {
  final p = Float64List(_n(8.6));
  _schiffstutet(p, z, 0.1, 2.7, 87.3, 0.8);
  _schiffstutet(p, z, 3.5, 0.7, 87.3, 0.55);
  final echo = Filter.tief(420), zwei = Filter.tief(260), ur = Float64List.fromList(p);
  for (var i = 0; i < p.length; i++) {
    if (i >= _n(1.15)) p[i] += 0.32 * echo.schritt(ur[i - _n(1.15)]);
    if (i >= _n(2.4)) p[i] += 0.22 * zwei.schritt(ur[i - _n(2.4)]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.09, dumpf: 0.7, samen: 3512), hall: 0.5, nach: 2.2);
}

/// Arne Harms rollt eine Schnur auf, die schon aufgerollt ist. Und wieder ab.
Bus _schnurrollt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 6; k++) {
    _wusch(p, z, 0.05 + 0.38 * k, 0.3, 0.12 + 0.03 * (k % 2), Filter.band(1900 + 260 * (k % 3), q: 0.8), ein: 0.5);
    _stoss(p, z, 0.31 + 0.38 * k, 0.1, 0.004, Filter.band(1000, q: 0.8));
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

// --- Möbel, die etwas von sich geben -----------------------------------------------------------

/// Drei Fahrradklingeln aus einer Kiste. Die erste klingt nach Sommerferien,
/// die zweite nach Mathematik, die dritte ist alt und jemand hat sie vermisst.
Bus _dreiklingeln(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (var zug = 0; zug < 2; zug++) {
    for (var k = 0; k < 9; k++) {
      _moden(p, z, 0.05 + 0.42 * zug + 0.031 * k, 0.13 * (1 - 0.05 * k), const [(2350, 1, 0.5), (3900, 0.6, 0.3), (5480, 0.35, 0.18), (2368, 0.7, 0.5)]);
    }
  }
  _moden(p, z, 1.85, 0.34, const [(3136, 1, 0.32), (6480, 0.3, 0.1), (1568, 0.2, 0.2)]);
  _stoss(p, z, 1.85, 0.25, 0.001, Filter.hoch(4000));
  for (final (t, a) in const [(3.0, 0.8), (3.09, 0.6), (3.2, 1.0), (3.3, 0.7)]) {
    _moden(p, z, t, 0.26 * a, const [(1318, 1, 1.5), (1326, 0.8, 1.4), (2790, 0.5, 0.8), (4310, 0.25, 0.4), (659, 0.2, 1.1)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.008, dumpf: 0.6, samen: 1761), hall: 0.18, nach: 0.6);
}

/// Eine Standuhr im Dreivierteltakt: eins schwer, zwei und drei leicht.
Bus _dreivierteluhr(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (var k = 0; k < 12; k++) {
    final t = 0.05 + 0.42 * k, eins = k % 3 == 0, h = eins ? 0.8 : (k % 3 == 1 ? 1.06 : 1.0), a = eins ? 0.42 : 0.2;
    _moden(p, z, t, a, [(940 * h, 1, 0.045), (2300 * h, 0.4, 0.02), (410 * h, 0.7, 0.07), (150 * h, eins ? 0.6 : 0.1, 0.09)]);
    _stoss(p, z, t, a * 0.7, 0.0012, Filter.hoch(2200));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.6, samen: 1762), hall: 0.2, nach: 0.6);
}
