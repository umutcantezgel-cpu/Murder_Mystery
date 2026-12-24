import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Wie ein Teil der Maschine bedient wird.
enum Bedienung { drehen, ziehen, kurbeln, laeuten, warten, halten }

enum Maschinenereignis {
  nichts,

  /// Das Teil ist noch nicht dran.
  zufrueh,

  /// Eine Raste, eine Umdrehung, ein Glockenschlag.
  raste,
  runde,
  schlag,

  /// Zu hastig, zu müde, zu ungeduldig, zu früh oder zu spät angehalten.
  hastig,
  lahm,
  ungeduld,
  zukurz,
  zuweit,

  /// Der Schritt ist getan.
  getan,
}

/// Ein Schritt der Anleitung.
class Maschinenschritt {
  Maschinenschritt(Map<String, Object?> d)
    : id = d.text('id'),
      teil = d.text('teil', d.text('id')),
      art = Bedienung.values.byName(d.text('art', 'ziehen')),
      text = d.text('text'),
      gut = d.text('gut'),
      frueh = d.text('frueh'),
      mal = d.zahl('mal', 3),
      nach = d.zahl('nach', 1),
      langsam = d['langsam'] == true,
      kraeftig = d['kraeftig'] == true,
      bei = d.zahl('bei', 0),
      sek = d.zahl('sek', 5);

  final String id, teil, text, gut, frueh;
  final Bedienung art;

  /// Umdrehungen oder Schläge, wohin ein Hebel soll, bei welcher Zahl man halten muss, und wie lange man wartet.
  final double mal, nach, bei, sek;

  /// Ein Hebel, den man nur sachte bewegen darf, und eine Kurbel, die Schwung braucht.
  final bool langsam, kraeftig;
}

/// Eine Maschine in Gang setzen, Teil für Teil. Auf dem Schild steht nur die halbe Wahrheit ([szene] `schritte`).
class MaschinenSpiel extends ChangeNotifier {
  MaschinenSpiel(this.szene) : schritte = [for (final d in szene.liste('schritte')) Maschinenschritt(d)];

  final Map<String, Object?> szene;
  final List<Maschinenschritt> schritte;

  /// So schnell darf sich ein empfindlicher Hebel bewegen (Wege je Sekunde), so schnell muss sich eine schwere Kurbel
  /// drehen (Umdrehungen je Sekunde), und so lange liegt zwischen zwei Glockenschlägen.
  static const sachte = 0.75, schwung = 0.8, pause = 0.4;

  /// Um so viel darf man sich beim Zählen vertun, und so schnell zählt es, wenn die Bremse ganz offen ist.
  static const spielraum = 7.0, zaehlt = 8.0;

  final werte = <String, double>{};
  int stand = 0, fehler = 0, tipps = 0;

  /// Umdrehungen und Schläge im laufenden Schritt, gewartete Sekunden, die Zahl auf dem Zählwerk.
  double runden = 0, wartet = 0, zahl = 0, vorbei = 0, _tempo = 0, _seitSchlag = 9;
  bool gezeigt = false;

  Maschinenschritt? get jetzt => stand < schritte.length ? schritte[stand] : null;
  bool get geschafft => stand >= schritte.length;
  bool get fertig => geschafft && vorbei > 1.6;
  double wert(String teil) => werte[teil] ?? 0;
  bool getan(String id) => schritte.indexWhere((s) => s.id == id) < stand && schritte.any((s) => s.id == id);

  /// Etwas läuft, solange die Bremse offen ist und noch gezählt wird.
  bool get faehrt => jetzt?.art == Bedienung.halten;

  Maschinenereignis _fertig() {
    stand++;
    runden = wartet = 0;
    _tempo = 0;
    gezeigt = false;
    notifyListeners();
    return Maschinenereignis.getan;
  }

  /// [teil] anfassen. Nur was dran ist, bewegt sich; sonst sagt jemand etwas.
  ({Maschinenereignis was, Maschinenschritt? schritt}) fasse(String teil) {
    final j = jetzt;
    if (j == null || j.teil == teil && j.art != Bedienung.warten) return (was: Maschinenereignis.nichts, schritt: j);
    if (j.art == Bedienung.warten) {
      fehler++;
      wartet = math.max(0, wartet - 1.5);
      notifyListeners();
      return (was: Maschinenereignis.ungeduld, schritt: j);
    }
    final spaeter = schritte.skip(stand).where((s) => s.teil == teil).firstOrNull;
    if (spaeter == null) return (was: Maschinenereignis.nichts, schritt: null);
    fehler++;
    notifyListeners();
    return (was: Maschinenereignis.zufrueh, schritt: spaeter);
  }

  /// Bewegt den Hebel um [d] Wege in [dt] Sekunden.
  Maschinenereignis ziehe(double d, double dt) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.ziehen && s.art != Bedienung.halten) return Maschinenereignis.nichts;
    if (s.langsam) {
      _tempo += (d.abs() / math.max(dt, 1 / 60) - _tempo) * 0.3;
      if (_tempo > sachte * 2) {
        _tempo = 0;
        fehler++;
        werte[s.teil] = (wert(s.teil) + (s.nach > 0.5 ? -0.4 : 0.4)).clamp(0.0, 1.0);
        notifyListeners();
        return Maschinenereignis.hastig;
      }
    }
    final w = werte[s.teil] = (wert(s.teil) + d).clamp(0.0, 1.0);
    notifyListeners();
    if ((w - s.nach).abs() > 0.03) return Maschinenereignis.nichts;
    if (s.art == Bedienung.halten && zahl < s.bei - spielraum) {
      // Zu früh: Er hängt noch in der Luft, und die Bremse muss wieder auf.
      fehler++;
      werte[s.teil] = s.nach > 0.5 ? 0.5 : 0.5;
      notifyListeners();
      return Maschinenereignis.zukurz;
    }
    werte[s.teil] = s.nach;
    return _fertig();
  }

  /// Dreht [w] Umdrehungen in [dt] Sekunden.
  Maschinenereignis drehe(double w, double dt) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.drehen && s.art != Bedienung.kurbeln) return Maschinenereignis.nichts;
    _tempo += (w.abs() / math.max(dt, 1 / 60) - _tempo) * 0.2;
    if (s.kraeftig && _tempo < schwung && w.abs() > 0) return Maschinenereignis.nichts;
    final vorher = runden;
    runden = math.min(s.mal, runden + w.abs());
    werte[s.teil] = runden / s.mal;
    notifyListeners();
    if (runden >= s.mal - 1e-6) return _fertig();
    if (runden.floor() > vorher.floor()) return Maschinenereignis.runde;
    return (runden * 8).floor() > (vorher * 8).floor() ? Maschinenereignis.raste : Maschinenereignis.nichts;
  }

  /// Losgelassen: Eine Kurbel ohne Schwung fällt zurück.
  Maschinenereignis lasse() {
    final s = jetzt;
    if (s == null || s.art != Bedienung.kurbeln || !s.kraeftig || runden == 0) return Maschinenereignis.nichts;
    runden = 0;
    werte[s.teil] = 0;
    fehler++;
    notifyListeners();
    return Maschinenereignis.lahm;
  }

  /// Einmal am Seil gezogen.
  Maschinenereignis laeute() {
    final s = jetzt;
    if (s == null || s.art != Bedienung.laeuten) return Maschinenereignis.nichts;
    if (_seitSchlag < pause) {
      fehler++;
      _seitSchlag = 0;
      return Maschinenereignis.hastig;
    }
    _seitSchlag = 0;
    runden++;
    notifyListeners();
    return runden >= s.mal ? _fertig() : Maschinenereignis.schlag;
  }

  void tipp() {
    tipps++;
    gezeigt = true;
    notifyListeners();
  }

  Maschinenereignis schritt(double dt) {
    _seitSchlag += dt;
    _tempo *= math.exp(-dt * 3);
    if (geschafft) vorbei += dt;
    final s = jetzt;
    var e = Maschinenereignis.nichts;
    if (s?.art == Bedienung.warten) {
      wartet += dt;
      if (wartet >= s!.sek) e = _fertig();
    } else if (s?.art == Bedienung.halten) {
      final offen = s!.nach > 0.5 ? 1 - wert(s.teil) : wert(s.teil), vorher = zahl;
      zahl += dt * zaehlt * offen;
      if (zahl > s.bei + spielraum) {
        // Angestoßen. Es federt ein Stück zurück und kommt noch einmal.
        fehler++;
        zahl = s.bei - 18;
        e = Maschinenereignis.zuweit;
      } else if (zahl.floor() ~/ 4 > vorher.floor() ~/ 4) {
        e = Maschinenereignis.raste;
      }
    }
    notifyListeners();
    return e;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : fehler <= 1 && tipps == 0
        ? 3
        : fehler <= 5 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
