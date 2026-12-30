import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Etwas, das jemandem gehört. Man sieht es von außen, und wer es antippt, sieht hinein.
class Gabe {
  Gabe(Map<String, Object?> j, this.nr)
    : bild = '${j['bild'] ?? 'zettel'}',
      farbe = '${j['farbe'] ?? ''}',
      name = '${j['name'] ?? ''}',
      text = '${j['text'] ?? ''}',
      drin = [for (final d in (j['drin'] as List?) ?? const []) '$d'],
      haube = j['haube'] == true,
      wem = '${j['wem'] ?? ''}';

  final int nr;
  final String bild, farbe, name;

  /// Was man sieht, wenn man hineinsieht.
  final String text;

  /// Was dabei herausschaut, höchstens drei Dinge.
  final List<String> drin;

  /// Riecht nur: Was [drin] steht, schwebt als Duft darüber und verfliegt, wenn es jemand in der Hand hält.
  bool get duftet => bild.startsWith('oel');

  /// Unter einer silbernen Haube. Erst wer sie hebt, sieht, was darunter ist.
  final bool haube;
  final String wem;

  /// Dazu fällt einem niemand ein. Es bleibt bis zuletzt liegen, dann dreht man es um.
  bool get herrenlos => wem.isEmpty;
  bool offen = false, umgedreht = false;
  Empfaenger? bei;

  /// Wie weit es offen ist, null bis eins, und wie lange es schon bei jemandem ist.
  double auf = 0, seit = 0, dreht = 0;
}

enum Laune { wartet, froh, nein, redet, ertappt }

/// Jemand, der wartet. Oder ein Platz, an dem niemand sitzt.
class Empfaenger {
  Empfaenger(Map<String, Object?> j, this.nr)
    : wer = '${j['wer'] ?? j['name']}',
      name = '${j['name'] ?? ''}',
      vor = '${j['vor'] ?? ''}',
      dank = '${j['dank'] ?? ''}',
      nein = '${j['nein'] ?? ''}',
      stuhl = j['stuhl'] == true;

  final int nr;
  final String wer, name;

  /// Was jemand von sich erzählt, was er sagt, wenn er sein Ding bekommt, und wenn man ihm ein falsches hinhält.
  final String vor, dank, nein;

  /// Hier sitzt niemand.
  final bool stuhl;
  final hat = <Gabe>[];
  Laune laune = Laune.wartet;
  double seit = 9;

  void werde(Laune l) {
    laune = l;
    seit = 0;
  }
}

/// `bleibt`: Alles ist verteilt, nur eins liegt noch da und muss umgedreht werden.
enum Verteilphase { gibt, fragt, bleibt, geschafft }

enum Verteilding { auf, passt, nein, redet, frage, hat, geschafft, umgedreht, fertig }

/// Die Sachen liegen da, die Leute stehen davor: hineinsehen, zuhören, jedem das Seine in die Hand geben.
/// Bekommt eine Person nichts, muss man am Ende auf sie zeigen.
class VerteilenSpiel extends ChangeNotifier {
  VerteilenSpiel(this.szene) {
    leute = [for (final (i, p) in szene.liste('leute').indexed) Empfaenger(p, i)];
    dinge = [for (final (i, d) in szene.liste('dinge').indexed) Gabe(d, i)];
  }

  final Map<String, Object?> szene;
  late final List<Empfaenger> leute;
  late final List<Gabe> dinge;

  Verteilphase phase = Verteilphase.gibt;
  int fehler = 0, tipps = 0;
  bool fertig = false;
  double seit = 0;

  /// Wohin ein Tipp zeigt.
  Gabe? glimmt;
  Empfaenger? glimmtBei;

  /// Wen es zuletzt betraf.
  Empfaenger? zuletzt;
  bool _gefragt = false;

  bool get geschafft => phase == Verteilphase.geschafft;
  Iterable<Gabe> get liegen => dinge.where((d) => d.bei == null);

  late final Gabe? rest = dinge.where((d) => d.herrenlos).firstOrNull;

  /// Für wen auf dem Tisch nichts liegt.
  late final Empfaenger? leer = leute.where((p) => dinge.every((d) => d.wem != p.wer)).firstOrNull;
  Empfaenger wem(Gabe d) => leute.firstWhere((p) => p.wer == d.wem);

  Verteilding oeffne(Gabe d) {
    if (phase == Verteilphase.bleibt && d == rest) {
      d.umgedreht = true;
      glimmt = null;
      phase = Verteilphase.geschafft;
      seit = 0;
      notifyListeners();
      return Verteilding.umgedreht;
    }
    // Wem es gehört, der sieht einen Augenblick lang nicht wie die anderen aus.
    if (!d.offen && d.bei == null && !d.herrenlos) wem(d).werde(Laune.ertappt);
    d.offen = true;
    glimmt = null;
    notifyListeners();
    return Verteilding.auf;
  }

  Verteilding? gib(Gabe d, Empfaenger p) {
    if (phase != Verteilphase.gibt || d.bei != null) return null;
    zuletzt = p;
    glimmt = null;
    glimmtBei = null;
    if (d.wem != p.wer) {
      fehler++;
      p.werde(Laune.nein);
      notifyListeners();
      return Verteilding.nein;
    }
    d
      ..bei = p
      ..seit = 0;
    // Wer sein Tablett bekommt, hebt die Haube selbst an.
    if (d.haube && !p.stuhl) d.offen = true;
    p
      ..hat.add(d)
      ..werde(Laune.froh);
    if (liegen.every((d) => d.herrenlos)) {
      phase = rest != null ? Verteilphase.bleibt : (leer == null ? Verteilphase.geschafft : Verteilphase.fragt);
      seit = 0;
    }
    notifyListeners();
    return Verteilding.passt;
  }

  /// Jemanden antippen: Vorher erzählt er etwas, am Ende zeigt er, was er hat.
  Verteilding? zeige(Empfaenger p) {
    zuletzt = p;
    if (phase == Verteilphase.gibt) {
      p.werde(Laune.redet);
      notifyListeners();
      return Verteilding.redet;
    }
    if (phase != Verteilphase.fragt) return null;
    glimmtBei = null;
    if (p == leer) {
      p.werde(Laune.ertappt);
      phase = Verteilphase.geschafft;
      seit = 0;
      notifyListeners();
      return Verteilding.geschafft;
    }
    fehler++;
    p.werde(Laune.nein);
    notifyListeners();
    return Verteilding.hat;
  }

  /// Erst öffnet ein Tipp etwas, dann zeigt er, wem es gehört, dann gibt er es hin.
  Verteilding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (phase == Verteilphase.fragt) {
      if (glimmtBei == leer) return zeige(leer!);
      glimmtBei = leer;
      notifyListeners();
      return null;
    }
    if (phase == Verteilphase.bleibt) {
      if (glimmt == rest) return oeffne(rest!);
      glimmt = rest;
      notifyListeners();
      return null;
    }
    final d = glimmt ?? liegen.where((d) => d.offen && !d.herrenlos).firstOrNull ?? liegen.firstWhere((d) => !d.herrenlos);
    if (!d.offen) return oeffne(d);
    if (glimmt == d) return gib(d, wem(d));
    glimmt = d;
    glimmtBei = wem(d);
    notifyListeners();
    return null;
  }

  void schritt(double dt, void Function(Verteilding) melde) {
    for (final d in dinge) {
      d.auf += (((d.offen ? 1 : 0) - d.auf) * (1 - math.exp(-dt * 7)));
      if (d.bei != null) d.seit += dt;
      if (d.umgedreht) d.dreht = math.min(1, d.dreht + dt * 1.8);
    }
    for (final p in leute) {
      p.seit += dt;
      if (p.laune != Laune.wartet && p.seit > (p.laune == Laune.ertappt ? 0.9 : 2.4)) p.werde(Laune.wartet);
    }
    seit += dt;
    if ((phase == Verteilphase.fragt || phase == Verteilphase.bleibt) && !_gefragt && seit > 2.6) {
      _gefragt = true;
      melde(Verteilding.frage);
    }
    if (geschafft && !fertig && seit > 1.6) {
      fertig = true;
      melde(Verteilding.fertig);
      notifyListeners();
    }
  }

  HandgriffErgebnis get ergebnis {
    final n = fehler + tipps;
    return HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (n > 2 ? 1 : 0) - (n > 6 ? 1 : 0)), gefunden: const {});
  }
}
