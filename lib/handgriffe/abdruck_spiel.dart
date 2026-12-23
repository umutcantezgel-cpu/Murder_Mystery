import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'bild/fingerbild.dart';
import 'bild/stift.dart' show MaterialZufall;
import 'handgriff.dart';

/// Fester Zufallswert aus einem Wort, auf jedem Gerät gleich.
int samenAus(String wort) {
  var h = 17;
  for (final c in wort.codeUnits) {
    h = (h * 131 + c) & 0x3fffffff;
  }
  return h;
}

/// Ein Abdruck auf dem Gegenstand, erst nach dem Stäuben zu sehen.
class Abdruck {
  Abdruck(Map<String, Object?> f, Size ding)
    : id = f.text('id'),
      person = f.text('person'),
      name = f.text('name'),
      text = f.text('text'),
      verwischt = f.ja('verwischt'),
      noetig = !f.ja('verwischt') && f.ja('noetig', true),
      dreh = f.zahl('dreh') * math.pi / 180,
      gross = f.zahl('gross', 1),
      anteil = f.zahl('anteil', 0.75).clamp(0.4, 1.0),
      ort = Offset((f.zahl('x', 50) / 100 - 0.5) * ding.width, (f.zahl('y', 50) / 100 - 0.5) * ding.height) {
    final z = MaterialZufall(samenAus('$id $person'));
    _w = z.zwischen(0, math.pi * 2);
    _a = z.zwischen(0, 9);
    for (var i = 0; i < 25; i++) {
      final p = Offset((i % 5 - 2) / 2 * 0.75, (i ~/ 5 - 2) / 2 * 1.05) * (breite / 2);
      proben.add(ort + Offset(p.dx * math.cos(dreh) - p.dy * math.sin(dreh), p.dx * math.sin(dreh) + p.dy * math.cos(dreh)));
    }
  }

  final String id, person, name, text;
  final bool verwischt, noetig;
  final double dreh, gross;

  /// Wie viel von der Fingerkuppe zu sehen ist (0,4 bis 1).
  final double anteil;

  /// Platz auf dem Gegenstand, dessen Mitte der Nullpunkt ist.
  final Offset ort;
  final List<Offset> proben = [];
  final Set<int> gestaeubt = {};
  late final double _w, _a;
  bool erledigt = false;

  double get breite => 6.4 * gross;
  double get frei => gestaeubt.length / proben.length;
  bool get klar => frei > 0.6;

  Fingerbild get finger => Fingerbild(samenAus(person));

  /// Wo der Druck schwächer war: eine Seite fehlt, dazu Flecken.
  double luecke(double x, double y) {
    final q = x * math.cos(_w) + y / 1.35 * math.sin(_w) - (anteil * 2 - 1) * 1.02;
    final f = math.sin(x * 4.3 + _a) * math.cos(y * 3.7 - _a) + 0.5 * math.sin(x * 9 - y * 7 + _a * 3);
    return math.max(0, q * 6) + math.max(0, f - 0.85) * 3;
  }
}

/// Eine Karte der Kartei.
class Karteikarte {
  Karteikarte(Map<String, Object?> f) : id = f.text('id'), name = f.text('name'), text = f.text('text');

  final String id, name, text;
  bool ausgeschlossen = false;

  Fingerbild get finger => Fingerbild(samenAus(id));
}

enum Abdruckphase { staeuben, abziehen, vergleichen, bewiesen }

/// Regeln für den Fingerabdruck: stäuben, einen klaren abziehen, mit der Kartei
/// vergleichen und sich festlegen.
class AbdruckSpiel extends ChangeNotifier {
  AbdruckSpiel(this.szene, this.ding) {
    abdruecke = [for (final a in szene.liste('abdruecke')) Abdruck(a, ding)];
    kartei = [for (final k in szene.liste('kartei')) Karteikarte(k)];
  }

  final Map<String, Object?> szene;

  /// Größe des Gegenstands in seinen eigenen Einheiten.
  final Size ding;
  late final List<Abdruck> abdruecke;
  late final List<Karteikarte> kartei;

  Abdruckphase phase = Abdruckphase.staeuben;

  /// 0 bis 1, solange die Folie sich löst oder der Beweis gezeigt wird.
  double lauf = 0;
  Abdruck? gewaehlt;
  int karte = 0;
  int tipps = 0, fehler = 0;
  Abdruck? tippZiel;

  /// Pinselstriche auf dem Gegenstand.
  final List<List<Offset>> striche = [];
  Rect frei = Rect.zero;
  Offset zeiger = Offset.zero;
  double mass = 1;

  static const pinsel = 4.2;

  void vermesse(Rect neu) {
    if (neu == frei) return;
    if (frei == Rect.zero) zeiger = neu.center;
    frei = neu;
    mass = math.min(neu.width * 0.96 / ding.width, neu.height * 0.94 / ding.height);
  }

  Offset nachDing(Offset p) => (p - frei.center) / mass;
  Offset nachWelt(Offset q) => frei.center + q * mass;

  bool get genug => abdruecke.every((a) => a.erledigt || !a.noetig);
  int get anzahl => abdruecke.where((a) => a.noetig).length;
  int get geschafft => abdruecke.where((a) => a.noetig && a.erledigt).length;
  Karteikarte get aktuell => kartei[karte];

  void beginneStrich(Offset p) {
    zeiger = p;
    if (phase != Abdruckphase.staeuben) return;
    striche.add([nachDing(p)]);
    _treffe(nachDing(p), nachDing(p));
    notifyListeners();
  }

  void bewege(Offset p, {bool streicht = false}) {
    zeiger = p;
    if (streicht && phase == Abdruckphase.staeuben && striche.isNotEmpty) {
      final q = nachDing(p), s = striche.last;
      if ((q - s.last).distance > 0.5) {
        _treffe(s.last, q);
        s.add(q);
      }
    }
    notifyListeners();
  }

  void _treffe(Offset a, Offset b) {
    final d = b - a;
    for (final x in abdruecke) {
      for (var i = 0; i < x.proben.length; i++) {
        final p = x.proben[i], t = d.distanceSquared == 0 ? 0.0 : (((p.dx - a.dx) * d.dx + (p.dy - a.dy) * d.dy) / d.distanceSquared).clamp(0.0, 1.0);
        if ((a + d * t - p).distance < pinsel) x.gestaeubt.add(i);
      }
      if (x == tippZiel && x.klar) tippZiel = null;
    }
  }

  /// Der gestäubte Abdruck unter [p].
  Abdruck? bei(Offset p, {double rand = 0}) {
    final q = nachDing(p);
    Abdruck? bester;
    var weite = double.infinity;
    for (final a in abdruecke) {
      final d = (a.ort - q).distance;
      if (a.klar && !a.erledigt && d < a.breite * 0.7 + rand / mass && d < weite) {
        weite = d;
        bester = a;
      }
    }
    return bester;
  }

  void ziehAb(Abdruck a) {
    gewaehlt = a;
    phase = Abdruckphase.abziehen;
    lauf = 0;
    tippZiel = null;
    for (final k in kartei) {
      k.ausgeschlossen = false;
    }
    karte = 0;
    notifyListeners();
  }

  void blaettere(int um) {
    if (phase != Abdruckphase.vergleichen || kartei.isEmpty) return;
    karte = (karte + um) % kartei.length;
    notifyListeners();
  }

  /// „Passt“. Wahr, wenn es stimmt; dann läuft der Beweis.
  bool passt() {
    if (phase != Abdruckphase.vergleichen) return false;
    if (aktuell.id != gewaehlt!.person) {
      fehler++;
      aktuell.ausgeschlossen = true;
      notifyListeners();
      return false;
    }
    _beweise();
    return true;
  }

  /// „Keine passt“. Wahr, wenn die Person wirklich nicht in der Kartei steht.
  bool keine() {
    if (phase != Abdruckphase.vergleichen) return false;
    if (kartei.any((k) => k.id == gewaehlt!.person)) {
      fehler++;
      notifyListeners();
      return false;
    }
    gewaehlt!.erledigt = true;
    notifyListeners();
    return true;
  }

  void _beweise() {
    phase = Abdruckphase.bewiesen;
    lauf = 0;
    gewaehlt!.erledigt = true;
    notifyListeners();
  }

  /// Zurück zum Gegenstand, nachdem das Ergebnis gelesen ist.
  void weiter() {
    phase = Abdruckphase.staeuben;
    gewaehlt = null;
    notifyListeners();
  }

  /// Merkpunkte, die auch auf dem gefundenen Teil zu sehen sind.
  List<Offset> get merkpunkte {
    final a = gewaehlt!;
    return a.finger.punkte.where((p) => p.dx * p.dx / 0.8 + p.dy * p.dy / 1.5 < 0.8 && a.luecke(p.dx, p.dy) < 0.3).take(7).toList();
  }

  bool schritt(double dt) {
    if (phase == Abdruckphase.abziehen || phase == Abdruckphase.bewiesen) {
      final fertig = phase == Abdruckphase.abziehen ? 1.1 : 1.7;
      if (lauf < 1) {
        lauf = math.min(1, lauf + dt / fertig);
        if (lauf == 1 && phase == Abdruckphase.abziehen) phase = Abdruckphase.vergleichen;
        notifyListeners();
        return true;
      }
    }
    return tippZiel != null;
  }

  /// Beim Stäuben zeigt ein Tipp eine Stelle, beim Vergleich fällt eine Karte weg.
  bool tipp() {
    if (phase == Abdruckphase.staeuben) {
      final a = abdruecke.where((a) => a.noetig && !a.erledigt).firstOrNull;
      if (a == null) return false;
      if (tippZiel != a) tipps++;
      tippZiel = a;
      notifyListeners();
      return true;
    }
    if (phase != Abdruckphase.vergleichen) return false;
    final falsch = [for (final (i, k) in kartei.indexed) if (!k.ausgeschlossen && k.id != gewaehlt!.person) i];
    if (falsch.isEmpty) return false;
    tipps++;
    karte = falsch.contains(karte) ? karte : falsch.first;
    aktuell.ausgeschlossen = true;
    notifyListeners();
    return true;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: genug,
    guete: !genug
        ? 0
        : tipps + fehler == 0
        ? 3
        : tipps + fehler < 3
        ? 2
        : 1,
    gefunden: {for (final a in abdruecke) if (a.erledigt) a.id},
  );
}
