import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was man mit einer Kastanienfigur auf der Bank anstellen kann.
enum Kastanienprobe {
  /// Auf den Kopf drücken.
  kopf,

  /// Hochheben und fallen lassen.
  kippen,

  /// Mit der Laterne ins Gesicht leuchten.
  licht,

  /// An der Haustür läuten, zwölf Meter weit weg.
  rufen,

  /// Einen Zaun streichen lassen.
  streichen,

  /// In die Straßenbahn setzen.
  bahn,

  /// Den Hut wegnehmen.
  hut,
}

/// Wer auf der Bank stehen kann, und was dann passiert.
enum Kastanienart {
  mann(kopf: 'bleibt', kippen: 'selbst', licht: 'oben', rufen: 'flink', hatHut: true),
  dackel(kopf: 'bleibt', kippen: 'selbst', licht: 'oben', rufen: 'blitz'),
  schildkroete(kopf: 'ein', kippen: 'hilfe', licht: 'unten', rufen: 'halbe'),
  zwerg(kopf: 'bleibt', kippen: 'liegt', licht: 'nie', rufen: 'nie', hatHut: true),
  kuerbis(kopf: 'bleibt', kippen: 'liegt', licht: 'nie', rufen: 'nie'),
  igel(kopf: 'ein', kippen: 'selbst', licht: 'oben', rufen: 'flink'),
  ente(kopf: 'bleibt', kippen: 'selbst', licht: 'unten', rufen: 'flink'),
  schnecke(kopf: 'ein', kippen: 'hilfe', licht: 'nie', rufen: 'nacht');

  const Kastanienart({required this.kopf, required this.kippen, required this.licht, required this.rufen, this.hatHut = false});

  /// `ein` oder `bleibt`; `selbst`, `hilfe` oder `liegt`; von `oben`, von `unten` oder `nie`; `blitz`, `flink`, `halbe`, `nacht` oder `nie`.
  final String kopf, kippen, licht, rufen;
  final bool hatHut;

  String tut(Kastanienprobe p) => switch (p) {
    Kastanienprobe.kopf => kopf,
    Kastanienprobe.kippen => kippen,
    Kastanienprobe.licht => licht,
    Kastanienprobe.rufen => rufen,
    Kastanienprobe.streichen || Kastanienprobe.bahn => this == mann ? 'ja' : 'nein',
    Kastanienprobe.hut => hatHut ? 'ja' : 'nein',
  };

  /// So viele Sekunden für zwölf Meter. Null heißt: kommt nie an.
  int get zeit => const {'blitz': 2, 'flink': 11, 'halbe': 1800, 'nacht': 25200}[rufen] ?? 0;
}

/// Ein Satz über jemanden. Er stimmt, wenn bei [probe] genau [soll] herauskommt.
class Kastaniensatz {
  Kastaniensatz(this.nr, Map<String, Object?> j) : probe = Kastanienprobe.values.byName('${j['probe']}'), soll = '${j['soll']}', text = '${j['text']}', danach = '${j['danach'] ?? ''}';

  final int nr;
  final Kastanienprobe probe;
  final String soll, text;

  /// Was man liest, wenn man es ausprobiert hat.
  final String danach;

  /// Auf dem richtigen Haufen.
  bool sortiert = false;
}

class Kastanienfigur {
  Kastanienfigur(this.nr, Map<String, Object?> j) : art = Kastanienart.values.byName('${j['art']}'), name = '${j['name'] ?? ''}', sagt = {for (final p in Kastanienprobe.values) if (j[p.name] case final String t) p: t};

  final int nr;
  final Kastanienart art;
  final String name;
  final Map<Kastanienprobe, String> sagt;

  /// Was man schon mit ihr versucht hat.
  final versucht = <Kastanienprobe>{};
  bool passt(Kastaniensatz s) => art.tut(s.probe) == s.soll;
}

enum Kastaniending { stellt, los, landet, liegt, gesehen, ruecken, sortiert, falsch, alle, gefunden, fertig }

/// Figuren aus Kastanien auf eine Bank stellen und mit den Händen nachprüfen, zu wem die Sätze passen.
///
/// Mit einer einzigen Figur legt man jeden Satz auf einen von zwei Haufen: passt zu ihr oder nicht. Mit mehreren sucht man die, zu der alle Sätze passen.
class KastanienSpiel extends ChangeNotifier {
  KastanienSpiel(this.szene) {
    figuren = [for (final (i, f) in szene.liste('figuren').indexed) Kastanienfigur(i, f)];
    saetze = [for (final (i, s) in szene.liste('saetze').indexed) Kastaniensatz(i, s)];
    if (sortiert) da = figuren.first;
  }

  final Map<String, Object?> szene;
  late final List<Kastanienfigur> figuren;
  late final List<Kastaniensatz> saetze;

  Kastanienfigur? da;
  Kastanienprobe? probe;

  /// Sekunden seit dem Anfang der Probe, seit jemand auf die Bank gestellt wurde, seit der letzten richtigen Antwort.
  double seit = 9, seitDa = 9, seitSatz = 9, seitGanz = 0;
  bool _gemeldet = false;

  /// Liegt auf dem Rücken und wartet darauf, dass man hilft.
  bool rueckenlage = false;
  double seitHilfe = 9;
  int tipps = 0, hilfe = 0, fehler = 0;

  /// Der Satz, der zuletzt auf einen Haufen kam, und auf welchen.
  Kastaniensatz? abgelegt;
  bool abgelegtLinks = false;
  bool _gefunden = false;

  bool get sortiert => figuren.length == 1;
  Kastaniensatz? get jetzt => sortiert ? saetze.where((s) => !s.sortiert).firstOrNull : null;
  int get erledigt => saetze.where((s) => s.sortiert).length;
  bool get laeuft => probe != null;
  bool get geschafft => sortiert ? saetze.every((s) => s.sortiert) : _gefunden;
  bool get fertig => geschafft && seitGanz > 1.8;
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));

  /// Diese Proben kommen in den Sätzen vor.
  late final proben = {for (final s in saetze) s.probe};

  /// Zu dieser Figur passt jeder Satz.
  Kastanienfigur? get gesuchte => sortiert ? null : figuren.where((f) => saetze.every(f.passt)).firstOrNull;

  /// Was man von [s] schon weiß: passt, passt nicht oder noch nicht versucht.
  bool? stand(Kastanienfigur f, Kastaniensatz s) => f.versucht.contains(s.probe) ? f.passt(s) : null;

  /// Bei [jetzt] ist zu sehen gewesen, was passiert. Jetzt kommt er auf einen Haufen.
  bool get darfSortieren => jetzt != null && !laeuft && da!.versucht.contains(jetzt!.probe);

  Kastaniending? stelle(int i) {
    if (geschafft || laeuft || i < 0 || i >= figuren.length || figuren[i] == da) return null;
    da = figuren[i];
    seitDa = 0;
    hilfe = 0;
    notifyListeners();
    return Kastaniending.stellt;
  }

  Kastaniending? versuche(Kastanienprobe p) {
    if (geschafft || laeuft || da == null || seitDa < 0.35 || !proben.contains(p)) return null;
    probe = p;
    seit = 0;
    _gemeldet = false;
    hilfe = 0;
    notifyListeners();
    return Kastaniending.los;
  }

  /// Wer auf dem Rücken liegt, bekommt Hilfe.
  Kastaniending? dreheUm() {
    if (!rueckenlage || seitHilfe < 9) return null;
    seitHilfe = 0;
    hilfe = 0;
    notifyListeners();
    return Kastaniending.ruecken;
  }

  /// [links] ist der Haufen „passt zu ihm“.
  Kastaniending? sortiere(bool links) {
    final s = jetzt;
    if (s == null || !darfSortieren) return null;
    if (da!.passt(s) != links) {
      fehler++;
      notifyListeners();
      return Kastaniending.falsch;
    }
    s.sortiert = true;
    abgelegt = s;
    abgelegtLinks = links;
    seitSatz = 0;
    hilfe = 0;
    notifyListeners();
    return geschafft ? Kastaniending.alle : Kastaniending.sortiert;
  }

  /// So lange dauert es, bis man gesehen hat, was passiert, und bis alles wieder steht.
  static (double, double) dauer(Kastanienart a, Kastanienprobe p) => switch (p) {
    Kastanienprobe.kopf => (1, 2.8),
    Kastanienprobe.kippen => switch (a.kippen) {
      'selbst' => (1.7, 2.1),
      'hilfe' => (double.infinity, double.infinity),
      _ => (1.8, 3),
    },
    Kastanienprobe.licht => (2.4, 3.3),
    Kastanienprobe.rufen => switch (a.rufen) {
      'blitz' => (1.3, 2.6),
      'flink' => (3, 4.3),
      'nie' => (3.4, 4),
      _ => (5.6, 6.9),
    },
    Kastanienprobe.streichen => (2.6, 3.4),
    Kastanienprobe.bahn => (2.4, 4.4),
    Kastanienprobe.hut => (1.2, 2.2),
  };

  /// Nach dem Umdrehen geht es noch ein Stück weiter.
  static const hilfeSieht = 1.3, hilfeEnde = 2.4;

  Kastaniending? tipp() {
    if (geschafft || laeuft && !rueckenlage) return null;
    if (hilfe == 0) {
      tipps++;
      hilfe = 1;
      notifyListeners();
      return null;
    }
    if (rueckenlage) return dreheUm();
    if (sortiert) return darfSortieren ? sortiere(da!.passt(jetzt!)) : versuche(jetzt!.probe);
    if (da != gesuchte) return stelle(gesuchte!.nr);
    seitDa = 9;
    return versuche(saetze.firstWhere((s) => stand(da!, s) == null).probe);
  }

  bool schritt(double dt, void Function(Kastaniending was) melde) {
    seitDa += dt;
    seitSatz += dt;
    final f = da, p = probe;
    if (f != null && p != null) {
      final vorher = seit;
      seit += dt;
      if (p == Kastanienprobe.kippen && vorher < 0.45 && seit >= 0.45) {
        melde(Kastaniending.landet);
        if (f.art.kippen == 'hilfe') {
          rueckenlage = true;
          seitHilfe = 9;
          melde(Kastaniending.liegt);
        }
      }
      if (rueckenlage && seitHilfe < 9) seitHilfe += dt;
      final (sieht, ende) = dauer(f.art, p);
      final t = rueckenlage && seitHilfe < 9 ? seitHilfe : (rueckenlage ? 0.0 : seit), hier = rueckenlage ? (hilfeSieht, hilfeEnde) : (sieht, ende);
      if (!_gemeldet && t >= hier.$1) {
        _gemeldet = true;
        f.versucht.add(p);
        melde(Kastaniending.gesehen);
      }
      if (t >= hier.$2) {
        probe = null;
        seit = 9;
        rueckenlage = false;
        seitHilfe = 9;
        if (!sortiert && f == gesuchte && saetze.every((s) => stand(f, s) ?? false)) {
          _gefunden = true;
          melde(Kastaniending.gefunden);
        }
      }
    }
    if (geschafft && seitGanz < 5) {
      final zu = fertig;
      seitGanz += dt;
      if (fertig && !zu) melde(Kastaniending.fertig);
    }
    notifyListeners();
    return true;
  }
}
