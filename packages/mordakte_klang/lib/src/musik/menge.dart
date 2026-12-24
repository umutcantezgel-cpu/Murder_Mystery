import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';
import 'atmosphaeren.dart' show murmeln;
import 'grund.dart';
import 'pult.dart';

// Hundertelf Leute. Jeder einzelne ist nur ein Sägezahn mit zwei Formanten, aber
// zusammen lachen, raunen und atmen sie wie ein Saal.

int _n(double s) => (s * musikRate).round();

/// Einer lacht: erst Luft, dann „ha“, und mit jedem Mal weniger davon.
Probe gelaechter(KlangZufall z, double f, int zahl) {
  final takt = 0.155 + 0.06 * z.naechste(), p = Float64List(_n(takt * zahl + 0.3));
  final s = Schwinger(z.naechste()), offen = 620 + 330 * z.naechste();
  final a = Filter.band(offen, q: 4.5), b = Filter.band(1150 + 700 * z.naechste(), q: 5.5), luft = Filter.band(1500, q: 0.7);
  for (var k = 0; k < zahl; k++) {
    final ab = _n(takt * k * (1 + 0.02 * k)), laut = math.exp(-0.22 * k) * (0.75 + 0.35 * z.naechste()), hoehe = f * (1.16 - 0.05 * k + 0.05 * z.rauschen());
    for (var i = 0; i < _n(takt) && ab + i < p.length; i++) {
      final u = i / musikRate, x = z.rauschen(), stimme = weich((u - 0.03) / 0.02) * weich((takt * 0.82 - u) / 0.05);
      final ton = s.saege(hoehe * (1 - 0.5 * u)) * stimme;
      p[ab + i] += laut * (a.schritt(ton) + 0.55 * b.schritt(ton) + 0.16 * luft.schritt(x) * weich(u / 0.012) * weich((0.07 - u) / 0.05));
    }
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.002, aus: 0.05);
  return q;
}

double _stimmlage(KlangZufall z) => z.naechste() < 0.5 ? 105 + 55 * z.naechste() : 185 + 120 * z.naechste();

/// Der Saal lacht ab [ab]: Erst einer, dann fast alle, und ein paar brauchen länger.
void saalLacht(Bus b, KlangZufall z, double ab, double dauer, {int leute = 56, double g = 1}) {
  for (var k = 0; k < leute; k++) {
    final wann = k == 0 ? 0.0 : dauer * 0.62 * math.pow(z.naechste(), 1.9), zahl = 3 + (6 * z.naechste()).floor(), nah = math.pow(0.35 + 0.65 * z.naechste(), 2);
    b.mische(gelaechter(z, _stimmlage(z), zahl), _n(ab + wann), g: 0.16 * g * nah * (1 - 0.5 * wann / dauer), lage: 0.95 * z.rauschen());
  }
}

/// Alle reden auf einmal. Mit [an] kommen sie nacheinander dazu.
void saalRedet(Bus b, KlangZufall z, double ab, double dauer, {int leute = 44, double g = 1, double an = 0}) {
  for (var k = 0; k < leute; k++) {
    final wann = an * math.pow(z.naechste(), 0.8), lang = math.max(0.7, math.min(dauer - wann, 1.6 + 3.4 * z.naechste())), frei = math.max(0.0, dauer - wann - lang);
    b.mische(murmeln(z, lang, _stimmlage(z)), _n(ab + wann + (an > 0 ? 0.35 * frei : frei) * z.naechste()), g: g * (0.05 + 0.07 * math.pow(z.naechste(), 2)), lage: 0.95 * z.rauschen());
  }
}

/// Alle klatschen, [an] Sekunden lang werden es mehr, dann hört es langsam auf.
void saalKlatscht(Bus b, KlangZufall z, double ab, double dauer, {int leute = 48, double g = 1, double an = 0.6, double aus = 1.6}) {
  for (var k = 0; k < leute; k++) {
    final p = Float64List(_n(dauer + 0.1)), takt = 0.17 + 0.10 * z.naechste(), hoehe = 780 + 1500 * z.naechste(), nah = 0.3 + 0.7 * z.naechste(), ende = dauer - aus * z.naechste();
    for (var t = k == 0 ? 0.01 : an * math.pow(z.naechste(), 0.7).toDouble(); t < ende; t += takt * (0.9 + 0.2 * z.naechste())) {
      final hand = Filter.band(hoehe * (0.92 + 0.16 * z.naechste()), q: 1.2), i0 = _n(t), a = nah * (0.7 + 0.3 * z.naechste()) * weich((ende - t) / 0.8);
      for (var i = 0; i < 1100 && i0 + i < p.length; i++) {
        p[i0 + i] += a * hand.schritt(z.rauschen()) * math.min(1, i / 14) * math.exp(-i / 190);
      }
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.5 * g, lage: 0.95 * z.rauschen());
  }
}

/// Hundertelf Leute atmen. Man hört keinen davon, aber man würde merken, wenn einer fehlt.
void saalAtmet(Bus b, KlangZufall z, double ab, double dauer, {int leute = 26, double g = 1}) {
  for (var k = 0; k < leute; k++) {
    final zug = 3.1 + 1.7 * z.naechste(), hell = 520 + 900 * z.naechste(), lage = 0.95 * z.rauschen(), nah = 0.3 + 0.7 * math.pow(z.naechste(), 2);
    for (var t = -zug * z.naechste(); t < dauer - 1.2; t += zug * (0.94 + 0.12 * z.naechste())) {
      for (final (dt, lang, um, a) in [(0.0, 1.1, 1.25, 0.7), (1.35, 1.5, 0.8, 1.0)]) {
        if (t + dt < 0 || t + dt + lang > dauer) continue;
        final p = Float64List(_n(lang)), f = Filter.band(hell * um, q: 0.9);
        for (var i = 0; i < p.length; i++) {
          p[i] = f.schritt(z.rauschen()) * math.pow(math.sin(math.pi * i / p.length), 1.6);
        }
        b.mische(Probe.mono(p), _n(ab + t + dt), g: 0.03 * g * nah * a, lage: lage);
      }
    }
  }
}
