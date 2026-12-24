import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Wie ein Teil der Maschine bedient wird.
enum Bedienung {
  drehen,
  ziehen,
  kurbeln,
  laeuten,
  warten,
  halten,

  /// Ein Stück nehmen und dorthin bringen, wo es hingehört.
  tragen,

  /// So lange darüberfahren, bis nichts mehr da ist.
  wischen,

  /// Drücken und nicht loslassen.
  druecken,

  /// Antippen, einmal oder ein paarmal.
  klopfen,
}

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

  /// Eins von mehreren Stücken sitzt, ein Stück ist danebengelegt, und zu früh losgelassen.
  stueck,
  daneben,
  los,

  /// Der Schritt ist getan.
  getan,
}

/// Ein Schritt der Anleitung.
class Maschinenschritt {
  Maschinenschritt(Map<String, Object?> d)
    : id = d.text('id'),
      teile = d.text('teil', d.text('id')).split(','),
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

  final String id, text, gut, frueh;

  /// Womit man es tut. Bei mehreren ist egal, welches zuerst kommt.
  final List<String> teile;
  String get teil => teile.first;
  final Bedienung art;

  /// Umdrehungen oder Schläge, wohin ein Hebel soll, bei welcher Zahl man halten muss, und wie lange man wartet.
  final double mal, nach, bei, sek;

  /// Ein Hebel oder ein Stück, das man nur sachte bewegen darf, und eine Kurbel, die Schwung braucht.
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

  /// So schnell darf man etwas Empfindliches tragen (Einheiten der Maschine je Sekunde).
  static const leise = 34.0;

  /// Um so viel darf man sich beim Zählen vertun, und so schnell zählt es, wenn die Bremse ganz offen ist.
  static const spielraum = 7.0, zaehlt = 8.0;

  final werte = <String, double>{};
  int stand = 0, fehler = 0, tipps = 0;

  /// Umdrehungen und Schläge im laufenden Schritt, gewartete Sekunden, die Zahl auf dem Zählwerk.
  double runden = 0, wartet = 0, zahl = 0, vorbei = 0, _tempo = 0, _seitSchlag = 9;
  bool gezeigt = false;

  /// Welche Stücke in diesem Schritt schon sitzen, welche Stellen sauber sind und was die Hand gerade hält.
  final erledigt = <String>{};
  final sauber = <String, Set<int>>{};
  String? fasst;
  bool _drueckt = false;
  double _losgelassen = 0;

  Maschinenschritt? get jetzt => stand < schritte.length ? schritte[stand] : null;
  bool get geschafft => stand >= schritte.length;
  bool get fertig => geschafft && vorbei > 1.6;
  double wert(String teil) => werte[teil] ?? 0;
  bool getan(String id) => schritte.indexWhere((s) => s.id == id) < stand && schritte.any((s) => s.id == id);

  /// Etwas läuft, solange die Bremse offen ist und noch gezählt wird.
  bool get faehrt => jetzt?.art == Bedienung.halten;

  String _teil(Maschinenschritt s) => s.teile.contains(fasst) ? fasst! : s.teile.firstWhere((t) => !erledigt.contains(t), orElse: () => s.teil);

  /// Dieses Stück ist getan. Der Schritt ist es erst mit dem letzten.
  Maschinenereignis _getan(Maschinenschritt s, String teil) {
    erledigt.add(teil);
    if (s.teile.every(erledigt.contains)) return _fertig();
    runden = wartet = 0;
    _tempo = 0;
    fasst = null;
    _drueckt = false;
    notifyListeners();
    return Maschinenereignis.stueck;
  }

  Maschinenereignis _fertig() {
    stand++;
    erledigt.clear();
    fasst = null;
    _drueckt = false;
    runden = wartet = 0;
    _tempo = 0;
    gezeigt = false;
    notifyListeners();
    return Maschinenereignis.getan;
  }

  /// [teil] anfassen. Nur was dran ist, bewegt sich; sonst sagt jemand etwas.
  ({Maschinenereignis was, Maschinenschritt? schritt}) fasse(String teil) {
    final j = jetzt;
    if (j == null) return (was: Maschinenereignis.nichts, schritt: null);
    if (j.teile.contains(teil) && j.art != Bedienung.warten) {
      if (erledigt.contains(teil)) return (was: Maschinenereignis.nichts, schritt: null);
      if (fasst != teil) runden = j.teile.length > 1 && (j.art == Bedienung.drehen || j.art == Bedienung.klopfen) ? wert(teil) * j.mal : runden;
      fasst = teil;
      return (was: Maschinenereignis.nichts, schritt: j);
    }
    if (j.art == Bedienung.warten) {
      fehler++;
      wartet = math.max(0, wartet - 1.5);
      notifyListeners();
      return (was: Maschinenereignis.ungeduld, schritt: j);
    }
    final spaeter = schritte.skip(stand).where((s) => s.teile.contains(teil)).firstOrNull;
    if (spaeter == null) return (was: Maschinenereignis.nichts, schritt: null);
    fehler++;
    notifyListeners();
    return (was: Maschinenereignis.zufrueh, schritt: spaeter);
  }

  /// Bewegt den Hebel um [d] Wege in [dt] Sekunden.
  Maschinenereignis ziehe(double d, double dt) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.ziehen && s.art != Bedienung.halten) return Maschinenereignis.nichts;
    final teil = _teil(s);
    if (s.langsam) {
      _tempo += (d.abs() / math.max(dt, 1 / 60) - _tempo) * 0.3;
      if (_tempo > sachte * 2) {
        _tempo = 0;
        fehler++;
        werte[teil] = (wert(teil) + (s.nach > 0.5 ? -0.4 : 0.4)).clamp(0.0, 1.0);
        notifyListeners();
        return Maschinenereignis.hastig;
      }
    }
    final w = werte[teil] = (wert(teil) + d).clamp(0.0, 1.0);
    notifyListeners();
    if ((w - s.nach).abs() > 0.03) return Maschinenereignis.nichts;
    if (s.art == Bedienung.halten && zahl < s.bei - spielraum) {
      // Zu früh: Er hängt noch in der Luft, und die Bremse muss wieder auf.
      fehler++;
      werte[teil] = 0.5;
      notifyListeners();
      return Maschinenereignis.zukurz;
    }
    werte[teil] = s.nach;
    return _getan(s, teil);
  }

  /// Trägt das Stück um [weg] weiter. Zu hastig, und es liegt wieder da, wo es war.
  Maschinenereignis trage(double weg, double dt) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.tragen || !s.langsam) return Maschinenereignis.nichts;
    _tempo += (weg / math.max(dt, 1 / 60) - _tempo) * 0.25;
    if (_tempo < leise * 1.6) return Maschinenereignis.nichts;
    _tempo = 0;
    fehler++;
    fasst = null;
    notifyListeners();
    return Maschinenereignis.hastig;
  }

  /// Legt ab, was die Hand trägt, an seinen Platz oder daneben.
  Maschinenereignis lege({required bool trifft}) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.tragen) return Maschinenereignis.nichts;
    final teil = _teil(s);
    if (!trifft) {
      fasst = null;
      notifyListeners();
      return Maschinenereignis.daneben;
    }
    werte[teil] = 1;
    return _getan(s, teil);
  }

  /// Fährt über [stellen]. Insgesamt sind es [von].
  Maschinenereignis wische(Iterable<int> stellen, int von) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.wischen || von == 0) return Maschinenereignis.nichts;
    final teil = _teil(s), da = sauber.putIfAbsent(teil, () => {}), vorher = da.length;
    da.addAll(stellen);
    if (da.length == vorher) return Maschinenereignis.nichts;
    werte[teil] = da.length / von;
    notifyListeners();
    // Den letzten Krümel findet niemand. Er zählt nicht.
    if (da.length >= von * 0.95) {
      werte[teil] = 1;
      return _getan(s, teil);
    }
    return Maschinenereignis.raste;
  }

  /// Drückt und bleibt darauf, bis es reicht ([schritt] zählt).
  void druecke() {
    if (jetzt?.art == Bedienung.druecken) _drueckt = true;
  }

  bool get gedrueckt => _drueckt;

  /// Einmal darauf geklopft.
  Maschinenereignis klopfe() {
    final s = jetzt;
    if (s == null || s.art != Bedienung.klopfen) return Maschinenereignis.nichts;
    final teil = _teil(s);
    runden++;
    werte[teil] = math.min(1, runden / s.mal);
    notifyListeners();
    return runden >= s.mal ? _getan(s, teil) : Maschinenereignis.schlag;
  }

  /// Dreht [w] Umdrehungen in [dt] Sekunden.
  Maschinenereignis drehe(double w, double dt) {
    final s = jetzt;
    if (s == null || s.art != Bedienung.drehen && s.art != Bedienung.kurbeln) return Maschinenereignis.nichts;
    _tempo += (w.abs() / math.max(dt, 1 / 60) - _tempo) * 0.2;
    if (s.kraeftig && _tempo < schwung && w.abs() > 0) return Maschinenereignis.nichts;
    final vorher = runden, teil = _teil(s);
    runden = math.min(s.mal, runden + w.abs());
    werte[teil] = runden / s.mal;
    notifyListeners();
    if (runden >= s.mal - 1e-6) return _getan(s, teil);
    if (runden.floor() > vorher.floor()) return Maschinenereignis.runde;
    return (runden * 8).floor() > (vorher * 8).floor() ? Maschinenereignis.raste : Maschinenereignis.nichts;
  }

  /// Losgelassen: Eine Kurbel ohne Schwung fällt zurück, und was man halten sollte, fängt von vorn an. Wer nur antippt
  /// ([kurz]), kommt stückweise voran.
  Maschinenereignis lasse({bool kurz = false}) {
    final s = jetzt;
    if (s?.art == Bedienung.druecken && _drueckt) {
      _drueckt = false;
      _losgelassen = 0;
      if (kurz) {
        wartet += s!.sek / 3;
        return Maschinenereignis.nichts;
      }
      fehler++;
      wartet = 0;
      werte[_teil(s!)] = 0;
      notifyListeners();
      return Maschinenereignis.los;
    }
    if (kurz) return Maschinenereignis.nichts;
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
    if (s?.art == Bedienung.druecken) {
      if (_drueckt) {
        wartet += dt;
      } else if ((_losgelassen += dt) > 1.2) {
        wartet = math.max(0, wartet - dt * 2);
      }
      final teil = _teil(s!);
      werte[teil] = math.min(1, wartet / s.sek);
      if (wartet >= s.sek - 1e-6) e = _getan(s, teil);
    } else if (s?.art == Bedienung.warten) {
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
