import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Minuten seit Mitternacht aus `22:30`.
int minuten(String t) {
  final p = t.split(':');
  return p.length == 2 ? (int.tryParse(p[0]) ?? 0) * 60 + (int.tryParse(p[1]) ?? 0) : 0;
}

/// Eine Kerze und der Augenblick, in dem sie jemand angezündet hat.
class Nachtkerze {
  Nachtkerze(this.nr, Map<String, Object?> j, int jetzt)
    : name = j.text('name'),
      zeit = j.text('zeit'),
      danach = j.text('danach'),
      halter = j.text('halter', 'leuchter'),
      brennt = (jetzt - minuten(j.text('um')) + 1440) % 1440;

  final int nr;
  final String name, zeit, danach, halter;

  /// Wie viele Minuten sie schon brennt.
  final int brennt;
  bool da = false;
}

/// Man dreht die Zeit zurück und löscht, danach läuft der Abend noch einmal vorwärts.
enum Kerzenlage { dreht, vorwaerts, fertig }

enum Kerzensagt { tick, ganz, frueh, spaet, licht, dunkel, brennt, vorwaerts, geschafft }

typedef Kerzenmelder = void Function(Kerzensagt was, Nachtkerze? kerze);

/// Kerzen mit Kerben: Dreht man die Zeit zurück, wachsen sie wieder. Ist eine so lang wie eine neue, wurde sie da angezündet.
class KerzenSpiel extends ChangeNotifier {
  KerzenSpiel(this.szene) : jetzt = minuten(szene.text('jetzt', '1:30')), kerbe = szene.ganz('kerbe', 60), kerben = szene.ganz('kerben', 6) {
    kerzen = [for (final (i, j) in szene.liste('kerzen').indexed) Nachtkerze(i, j, jetzt)];
    if (szene['strom'] case final String s when s.isNotEmpty) strom = (jetzt - minuten(s) + 1440) % 1440;
  }

  final Map<String, Object?> szene;

  /// Wie spät es ist, und wie lange eine Kerbe brennt, beides in Minuten.
  final int jetzt, kerbe, kerben;
  late final List<Nachtkerze> kerzen;

  /// So viele Minuten ist der Strom schon weg.
  int? strom;

  /// Wie weit die Zeit zurückgedreht ist.
  double zurueck = 0, seit = 0, seitEnde = 0;
  Kerzenlage lage = Kerzenlage.dreht;
  int irrtum = 0, tipps = 0;

  /// Die Hilfe zeigt auf die nächste Kerze, dann dreht sie selbst.
  int? glimmt;
  bool vonSelbst = false;

  int get laengste => kerzen.fold(0, (a, k) => math.max(a, k.brennt));
  double get grenze => laengste + kerbe * 0.6;
  double get spielraum => kerbe / 11;
  int get ganze => kerzen.where((k) => k.da).length;
  bool get geschafft => ganze == kerzen.length;
  bool get fertig => lage == Kerzenlage.fertig;
  bool get hell => strom != null && zurueck > strom!;

  /// Wie viele Kerben gerade fehlen. Unter null ist die Kerze länger, als sie je war.
  double fehlt(Nachtkerze k) {
    if (lage == Kerzenlage.dreht && k.da) return 0;
    final f = (k.brennt - zurueck) / kerbe;
    return lage == Kerzenlage.dreht ? f : math.max(0, f);
  }

  bool brenntGerade(Nachtkerze k) => lage == Kerzenlage.dreht ? !k.da : zurueck <= k.brennt;

  /// Die Uhrzeit auf der Taschenuhr, in Minuten seit Mitternacht.
  double get uhr => (jetzt - zurueck + 2880) % 1440;

  /// Die nächste, die wieder ganz wird.
  Nachtkerze? get naechste {
    final offen = [for (final k in kerzen) if (!k.da) k]..sort((a, b) => a.brennt.compareTo(b.brennt));
    return offen.firstOrNull;
  }

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= 1 ? 3 : (f <= 4 ? 2 : (f <= 9 ? 1 : 0)));
  }

  void drehe(double minuten, Kerzenmelder melde) {
    if (lage != Kerzenlage.dreht || geschafft || minuten == 0) return;
    final vorher = zurueck, warHell = hell;
    zurueck = (zurueck + minuten).clamp(0.0, grenze);
    if (vorher ~/ 5 != zurueck ~/ 5) melde(Kerzensagt.tick, null);
    if (warHell != hell) melde(hell ? Kerzensagt.licht : Kerzensagt.dunkel, null);
    notifyListeners();
  }

  /// Rastet auf ganze fünf Minuten.
  void schritt5(int richtung, Kerzenmelder melde) {
    final z = (zurueck / 5).round() * 5.0;
    drehe((richtung > 0 ? (z > zurueck + 0.5 ? z : z + 5) : (z < zurueck - 0.5 ? z : z - 5)) - zurueck, melde);
  }

  /// Eine Flamme ausdrücken.
  bool loesche(int nr, Kerzenmelder melde) {
    final k = kerzen[nr];
    if (lage != Kerzenlage.dreht || k.da) return false;
    final d = zurueck - k.brennt;
    if (d.abs() <= spielraum) {
      k.da = true;
      zurueck = k.brennt.toDouble();
      glimmt = null;
      seit = 0;
      melde(Kerzensagt.ganz, k);
    } else {
      irrtum++;
      melde(d < 0 ? Kerzensagt.frueh : Kerzensagt.spaet, k);
    }
    notifyListeners();
    return k.da;
  }

  void tipp(Kerzenmelder melde) {
    final n = naechste;
    if (lage != Kerzenlage.dreht || n == null || vonSelbst) return;
    tipps++;
    if (glimmt != n.nr) {
      glimmt = n.nr;
    } else {
      vonSelbst = true;
    }
    notifyListeners();
  }

  void schritt(double dt, Kerzenmelder melde) {
    seit += dt;
    switch (lage) {
      case Kerzenlage.dreht:
        if (vonSelbst) {
          final n = naechste!, d = n.brennt - zurueck, s = dt * math.max(90.0, d.abs() * 2.6);
          drehe(d.abs() <= s ? d : s * d.sign, melde);
          if ((n.brennt - zurueck).abs() < 0.5) {
            vonSelbst = false;
            loesche(n.nr, melde);
          }
        }
        // Alle wieder ganz: Nach einer Pause läuft der Abend noch einmal ab, diesmal richtig herum.
        if (geschafft && seit > 2.6) {
          lage = Kerzenlage.vorwaerts;
          zurueck = grenze;
          seit = 0;
          melde(Kerzensagt.vorwaerts, null);
          if (hell) melde(Kerzensagt.licht, null);
        }
      case Kerzenlage.vorwaerts:
        final vorher = zurueck, warHell = hell;
        zurueck = math.max(0, zurueck - dt * (grenze / 5.5));
        for (final k in kerzen) {
          if (vorher > k.brennt && zurueck <= k.brennt) melde(Kerzensagt.brennt, k);
        }
        if (warHell && !hell) melde(Kerzensagt.dunkel, null);
        if (zurueck == 0) {
          lage = Kerzenlage.fertig;
          seit = 0;
          melde(Kerzensagt.geschafft, null);
        }
      case Kerzenlage.fertig:
        seitEnde += dt;
    }
    notifyListeners();
  }
}
