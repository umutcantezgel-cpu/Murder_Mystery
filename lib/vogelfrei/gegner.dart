import 'dart:math' as math;

import 'ahnung.dart';
import 'flucht.dart';

/// Spielt eine Seite, wenn nicht genug Leute da sind. Schummelt nicht: Die Polizei weiß nur, was in der [Ahnung] steht.
class Gegner {
  Gegner(this.t, {this.schlau = 2}) : ahnung = Ahnung(t);
  final Flucht t;
  final Ahnung ahnung;

  /// Von 0 (sieht zu) bis 3 (denkt an alles).
  final int schlau;

  double get _rauschen => const [1.6, 0.7, 0.25, 0.05][schlau];
  math.Random get _w => math.Random(t.saat * 17 + t.schritt * 7001 + t.gefahren.length * 131 + t.gekonnt.length);

  // --- Die Bahnpolizei ------------------------------------------------------------

  static double _nah(int d) => d >= 6 ? 0.02 : const [0.85, 1.0, 0.5, 0.26, 0.13, 0.06][d];

  /// Der nächste Zug der Polizei: erst fragen, dann fahren, dann fertig.
  List<Object?> polizeizug() {
    ahnung.lies();
    final w = _w, hier = ahnung.jetzt;
    if (_frage(hier) case final f?) return ['kann', t.schritt, ...f];
    final offen = [for (var f = 0; f < t.steht.length; f++) if (!t.gefahren.contains(f)) f];
    if (offen.isEmpty) {
      if (_schranke(hier) case final f?) return ['kann', t.schritt, ...f];
      return ['fertig', t.schritt];
    }
    final dann = ahnung.morgen;
    (double, int, String, String)? best;
    for (final f in offen) {
      double andere(String s) {
        var m = 0.0;
        for (var g = 0; g < t.steht.length; g++) {
          if (g != f) m = math.max(m, _nah(t.abstand(t.steht[g], s)) * (t.gefahren.contains(g) ? 1 : 0.7));
        }
        return m;
      }

      double wert(String z) {
        var n = 4.5 * (hier[z] ?? 0);
        for (final MapEntry(key: s, value: p) in dann.entries) {
          n += p * math.max(0, _nah(t.abstand(z, s)) - andere(s));
        }
        // Wo noch etwas liegt, lohnt es sich zu warten.
        for (final s in t.offeneZiele) {
          if (t.abstand(z, s) <= 1 && andere(s) < 0.9) n += 0.08;
        }
        if (schlau == 0) n = hier.length < 4 ? n * 0.6 : n * 0.2;
        return n + w.nextDouble() * _rauschen * 0.5;
      }

      void nimm(double n, String z, String ueber) {
        if (best == null || n > best!.$1) best = (n, f, z, ueber);
      }

      nimm(wert(t.steht[f]) - 0.05, t.steht[f], '');
      for (final z in t.dienstwege(f)) {
        nimm(wert(z), z, '');
        if (schlau < 1 || t.figur(f) != Figur.lok) continue;
        for (final y in t.netz.nachbarn(z)) {
          if (t.darfFahren(f, y, z)) nimm(wert(y) + 4.5 * (hier[z] ?? 0) - 0.45, y, z);
        }
      }
    }
    final (_, f, z, ueber) = best!;
    return ['fahr', t.schritt, f, z, ueber];
  }

  List<Object?>? _frage(Map<String, double> hier) {
    if (schlau == 0 || t.springt || Ahnung.ungewiss(hier.values) < 0.9) return null;
    final knapp = schlau == 1 ? 0.62 : 0.5;
    for (var f = 0; f < t.steht.length; f++) {
      if (t.vorrat[f] == 0 || t.gekonnt.contains(f)) continue;
      final von = t.steht[f];
      double zwei(bool Function(String s) ja) {
        final p = hier.entries.fold(0.0, (n, e) => ja(e.key) ? n + e.value : n);
        return Ahnung.ungewiss([p, 1 - p]);
      }

      switch (t.figur(f)) {
        case Figur.fernrohr when zwei((s) => t.abstand(von, s) <= 2) > knapp:
          return [f, ''];
        case Figur.blatt when zwei((s) => t.netz.lage[s]!.y < t.netz.lage[von]!.y) > knapp + 0.08:
          return [f, ''];
        case Figur.telegraf:
          final orte = [for (final s in t.netz.lage.keys) if (!t.steht.contains(s)) (ahnung.wertTelegramm(s), s)]..sort((a, b) => b.$1.compareTo(a.$1));
          if (orte.first.$1 > knapp + 0.1) return [f, orte.first.$2];
        case Figur.dackel when t.darfKoennen(f, '') && t.tage.last.auskuenfte.any((a) => a.stadt == von && (a.vor ?? 9) <= 3 && (a.vor ?? 9) > 0):
          return [f, ''];
        default:
      }
    }
    return null;
  }

  /// Wenn man fast sicher ist, wo sie sitzt: den besten Weg zumachen.
  List<Object?>? _schranke(Map<String, double> hier) {
    if (schlau < 1 || t.springt) return null;
    for (var f = 0; f < t.steht.length; f++) {
      if (t.figur(f) != Figur.schranke || t.vorrat[f] == 0 || t.gekonnt.contains(f) || hier.isEmpty) continue;
      final e = hier.entries.reduce((a, b) => b.value > a.value ? b : a);
      if (e.value < 0.4) return null;
      final wege = [for (final z in t.netz.nachbarn(e.key)) if (!t.steht.contains(z) && t.darfKoennen(f, [e.key, z])) z];
      if (wege.isEmpty) return null;
      double frei(String z) => t.steht.map((s) => t.abstand(s, z)).reduce(math.min) - (t.offeneZiele.isEmpty ? 0 : 0.7 * t.offeneZiele.map((s) => t.abstand(s, z)).reduce(math.min));
      return [f, [e.key, wege.reduce((a, b) => frei(b) > frei(a) ? b : a)]];
    }
    return null;
  }

  // --- Die Elster -----------------------------------------------------------------

  List<Object?> elsterzug() {
    ahnung.lies();
    final w = _w;
    if (t.nacht == 1) {
      final a = [...t.anfaenge]..shuffle(w);
      double wert(String s) => t.steht.map((x) => t.abstand(x, s)).reduce(math.min) + t.netz.nachbarn(s).length * 0.2;
      final ziel = schlau < 2 ? a.first : a.reduce((x, y) => wert(y) > wert(x) ? y : x);
      return ['flieg', t.schritt, ziel, '', 1, '', ''];
    }
    if (t.springt) {
      // So weit weg wie möglich, aber dorthin, wo etwas liegt.
      double wert(String s) => 0.8 * math.min(4, t.steht.map((x) => t.abstand(x, s)).reduce(math.min)) - 0.7 * t.ziele.map((x) => t.abstand(x, s)).reduce(math.min) + w.nextDouble() * (1 + _rauschen);
      return ['flieg', t.schritt, ([for (final s in t.spruenge) (wert(s), s)]..sort((a, b) => b.$1.compareTo(a.$1))).first.$2, '', 0, '', ''];
    }
    // Je weniger Nächte bleiben, desto frecher wird sie.
    final hier = t.ort, uebrig = t.plan.naechte - t.nacht + 1, fehlt = t.plan.beute - t.beute;
    final eile = (fehlt * 4 / uebrig).clamp(0.4, 2.2);
    (double, List<Object?>)? best;
    final gedacht = <String, Map<String, double>>{};

    Map<String, double> oeffentlich(String ziel, String ueber, Kniff? k, String? zeitung) {
      final m = Morgen(t.nacht, wetter: t.wetter, gesperrt: {...t.schranken, ...t.schneeIn(t.nacht)}, besetzt: t.steht.toSet());
      var art = k == Kniff.untertauchen ? Fahrart.nirgends : ueber.isNotEmpty ? Fahrart.nachtzug : t.netz.uebersWasser(hier, ziel) ? Fahrart.schiff : Fahrart.bahn;
      if (k == Kniff.fahrkarte) art = art == Fahrart.schiff ? Fahrart.bahn : Fahrart.schiff;
      m.gesehen = t.wetter == Wetter.nebel ? null : art;
      if (t.wetter == Wetter.vollmond && ziel != hier) m.richtung = t.netz.richtung(hier, ziel);
      return gedacht.putIfAbsent('${m.gesehen} ${m.richtung} $zeitung', () => ahnung.nachDemMorgen(m, zeitung));
    }

    double gefahr(String ziel, Map<String, double> p) {
      var sicher = 1.0;
      for (var f = 0; f < t.steht.length; f++) {
        final d = t.abstand(t.steht[f], ziel), lok = t.figur(f) == Figur.lok && t.vorrat[f] > 0;
        if (d > (lok ? 2 : 1)) continue;
        // Wie verlockend ist diese Stadt neben allen anderen, die die Figur erreicht?
        var meist = 0.02;
        for (final z in [t.steht[f], ...t.netz.nachbarn(t.steht[f])]) {
          meist = math.max(meist, p[z] ?? 0);
        }
        final reiz = ((p[ziel] ?? 0) / meist).clamp(0.0, 1.0);
        sicher *= 1 - (0.08 + 0.8 * reiz * math.min(1, 0.25 + 2 * (p[ziel] ?? 0))) * (d == 2 ? 0.5 : 1);
      }
      return 1 - sicher;
    }

    void pruefe(String ziel, String ueber, bool stiehlt, Kniff? k, String extra) {
      if (!t.darfFliegen(ziel, ueber: ueber, stiehlt: stiehlt, kniff: k?.name ?? '', extra: extra)) return;
      final nimmt = stiehlt || k == Kniff.taube;
      if (nimmt && fehlt == 1) {
        best = (1e9, ['flieg', t.schritt, ziel, ueber, stiehlt ? 1 : 0, k?.name ?? '', extra]);
        return;
      }
      final zeitung = k == Kniff.zeitung ? null : k == Kniff.taube ? extra : stiehlt ? ziel : null;
      final p = oeffentlich(ziel, ueber, k, zeitung);
      // Mit der Taube sucht man sie am falschen Ort.
      var risiko = k == Kniff.taube ? gefahr(ziel, {extra: 0.8, ziel: 0.1}) : gefahr(ziel, p);
      if (k == Kniff.maske) risiko *= 0.1;
      if (k == Kniff.feder && t.abstand(extra, ziel) >= 3) risiko *= 0.8;
      final auswege = [for (final z in t.netz.nachbarn(ziel)) if (!t.steht.contains(z) && t.steht.every((s) => t.abstand(s, z) >= 2)) z].length;
      final rest = [for (final z in t.ziele) if (!(nimmt && (z == ziel || z == extra))) z];
      var nah = 6.0;
      for (final z in rest) {
        final wache = t.steht.map((s) => t.abstand(s, z)).reduce(math.min);
        nah = math.min(nah, t.abstand(ziel, z) + (wache <= 1 ? 1.6 : wache == 2 ? 0.5 : 0));
      }
      final sparen = (k == null ? 0.0 : 0.9 * (uebrig / t.plan.naechte) + 0.15) + (ueber.isEmpty ? 0.0 : 0.7 * (uebrig / t.plan.naechte) / math.max(1, t.karten));
      final punkte = -4 * risiko + (nimmt ? 4 * eile : 0) - eile * nah + 0.16 * math.min(4, auswege) - (auswege == 0 ? 1.2 : 0) - sparen - 0.35 * math.log(1 + 12 * (p[ziel] ?? 0)) + w.nextDouble() * _rauschen * 1.6;
      if (best == null || punkte > best!.$1) best = (punkte, ['flieg', t.schritt, ziel, ueber, stiehlt ? 1 : 0, k?.name ?? '', extra]);
    }

    final alle = schlau >= 1 ? t.kniffe : const <Kniff>[];
    void ueberall(String z, String ueber) {
      for (final stiehlt in const [false, true]) {
        for (final k in [null, if (alle.contains(Kniff.maske)) Kniff.maske, if (alle.contains(Kniff.fahrkarte)) Kniff.fahrkarte, if (alle.contains(Kniff.zeitung)) Kniff.zeitung]) {
          pruefe(z, ueber, stiehlt, k, '');
        }
      }
      if (alle.contains(Kniff.taube)) {
        for (final o in t.ziele) {
          pruefe(z, ueber, false, Kniff.taube, o);
        }
      }
      if (alle.contains(Kniff.feder)) {
        for (final o in t.netz.nachbarn(hier)) {
          pruefe(z, ueber, false, Kniff.feder, o);
        }
      }
    }

    for (final z in t.fluchtwege(hier)) {
      ueberall(z, '');
      if (t.karten == 0) continue;
      for (final y in t.fluchtwege(z)) {
        ueberall(y, z);
      }
    }
    if (t.kniffe.contains(Kniff.untertauchen)) pruefe(hier, '', false, Kniff.untertauchen, '');
    return best!.$2;
  }

  /// Der nächste Zug der Seite, die gerade dran ist.
  List<Object?> zug() => t.phase == Fluchtphase.elster ? elsterzug() : polizeizug();
}
