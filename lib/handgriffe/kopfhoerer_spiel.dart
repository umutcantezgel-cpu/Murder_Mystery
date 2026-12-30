import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Etwas, das an einem Ort immer wieder zu hören ist. [dauer] sagt, wie lange man es sieht. Ohne [klang] steckt es schon in der Schleife.
typedef Hoerschlag = ({double ab, double dauer, String klang, double laut, double hoehe});

/// Wo ein Mikrofon stehen kann. Zu jedem gibt es ein Bild in `bild/kopfhoerer_orte.dart`, das sich im selben Takt rührt, in dem es klingt.
enum Hoerort {
  foyer('quelle_foyer', 0.55, 1, 6.4, 0.42, [(ab: 1.2, dauer: 0.7, klang: 'eigen_raeusper', laut: 0.5, hoehe: 0.92), (ab: 3.8, dauer: 1.2, klang: 'eigen_bonbon', laut: 0.6, hoehe: 1)]),
  studio('', 0, 1, 4.4, 0.08, [(ab: 0.6, dauer: 0.45, klang: 'regung_stuhl', laut: 0.6, hoehe: 1), (ab: 1.1, dauer: 0.45, klang: 'regung_stuhl', laut: 0.45, hoehe: 1.12), (ab: 2.9, dauer: 0.5, klang: 'regung_stuhl', laut: 0.6, hoehe: 0.94)]),
  bergstation('quelle_seilrad', 0.7, 1, 6, 0.4, [(ab: 1.4, dauer: 1.8, klang: 'eigen_summt', laut: 0.55, hoehe: 0.9)]),
  telefon('quelle_pfeifton', 0.3, 1, 6.6, 0.04, [
    (ab: 0.4, dauer: 0.6, klang: '', laut: 1, hoehe: 0.42),
    (ab: 1.4, dauer: 0.6, klang: '', laut: 1, hoehe: 0.46),
    (ab: 2.4, dauer: 0.6, klang: '', laut: 1, hoehe: 0.39),
    (ab: 3.4, dauer: 0.6, klang: '', laut: 1, hoehe: 0.5),
    (ab: 4.4, dauer: 0.6, klang: '', laut: 1, hoehe: 0.44),
  ], nurSchlag: true),
  kabine('quelle_schlafatem', 1, 1.12, 3.7 / 1.12, 0.05, [(ab: 0.05, dauer: 1.15, klang: '', laut: 0.55, hoehe: 1), (ab: 1.45, dauer: 0.85, klang: '', laut: 0.4, hoehe: 1)]),
  kueche('quelle_gulasch', 0.75, 1, 2.8, 0.3, [(ab: 0.5, dauer: 0.3, klang: 'hand_topfdeckel', laut: 0.3, hoehe: 1.1), (ab: 0.9, dauer: 0.3, klang: 'hand_topfdeckel', laut: 0.22, hoehe: 1.2), (ab: 2, dauer: 0.35, klang: 'hand_topfdeckel', laut: 0.34, hoehe: 1)]),
  uhren('quelle_uhren', 0.8, 1, 6, 0.3, [(ab: 1, dauer: 1.3, klang: 'unruh_kuckuck', laut: 0.5, hoehe: 1)]),
  gans('', 0, 1, 3.7, 0.05, [(ab: 0.4, dauer: 0.4, klang: 'regung_gans', laut: 0.55, hoehe: 1), (ab: 0.85, dauer: 0.4, klang: 'regung_gans', laut: 0.5, hoehe: 1.08), (ab: 1.4, dauer: 0.6, klang: 'regung_gans', laut: 0.6, hoehe: 0.92)]),
  regen('quelle_dachrinne', 0.95, 1, 2.4, 0.14, [(ab: 0, dauer: 0.4, klang: '', laut: 0.6, hoehe: 1), (ab: 0.8, dauer: 0.4, klang: '', laut: 0.6, hoehe: 1), (ab: 1.6, dauer: 0.24, klang: '', laut: 0.6, hoehe: 1), (ab: 1.87, dauer: 0.4, klang: '', laut: 0.5, hoehe: 1)]),
  schmiede('', 0, 1, 3.4, 0.12, [(ab: 0.6, dauer: 0.5, klang: 'hand_amboss', laut: 0.45, hoehe: 1), (ab: 1.4, dauer: 0.5, klang: 'hand_amboss', laut: 0.4, hoehe: 1.04), (ab: 2.2, dauer: 0.5, klang: 'hand_amboss', laut: 0.5, hoehe: 0.98)]),
  naehstube('quelle_naehmaschine', 0.95, 1, 34, 0.06, [
    (ab: 0.8, dauer: 4.6, klang: '', laut: 0.6, hoehe: 1),
    (ab: 6.7, dauer: 2, klang: '', laut: 0.5, hoehe: 1),
    (ab: 12.2, dauer: 6.2, klang: '', laut: 0.6, hoehe: 1),
    (ab: 21, dauer: 1.6, klang: '', laut: 0.5, hoehe: 1),
    (ab: 24.4, dauer: 5.4, klang: '', laut: 0.6, hoehe: 1),
  ]),
  schlafzimmer('quelle_schnarchen', 0.8, 1, 3.7, 0.04, [(ab: 0.06, dauer: 1.3, klang: '', laut: 0.75, hoehe: 1), (ab: 1.6, dauer: 0.95, klang: '', laut: 0.35, hoehe: 1)]);

  const Hoerort(this.schleife, this.laut, this.hoehe, this.takt, this.grund, this.schlaege, {this.nurSchlag = false});

  /// Was die ganze Zeit läuft, wie laut und wie hoch.
  final String schleife;
  final double laut, hoehe;

  /// Nach so vielen Sekunden geht es von vorn los.
  final double takt;

  /// So weit steht die Nadel, wenn gerade nichts Besonderes ist.
  final double grund;
  final List<Hoerschlag> schlaege;

  /// Die Schleife hört man nur, solange ein Schlag dauert, und in dessen Tonhöhe.
  final bool nurSchlag;

  /// Wie weit der Schlag [i] bei [t] ist, null bis eins, oder kleiner als null, wenn er gerade nicht dran ist.
  double stand(int i, double t) {
    final s = schlaege[i], x = (t - s.ab) % takt;
    return x < s.dauer ? x / s.dauer : -1;
  }

  /// Wie weit die Nadel bei [t] ausschlägt.
  double pegel(double t) {
    var p = grund * (1 + 0.16 * math.sin(t * 9.1) * math.sin(t * 5.3));
    for (var i = 0; i < schlaege.length; i++) {
      final x = stand(i, t);
      if (x < 0) continue;
      final s = schlaege[i], kurz = s.klang.isNotEmpty;
      p += s.laut * (kurz ? math.pow(1 - x, 1.4) : (nurSchlag ? 0.7 : math.pow(math.sin(math.pi * x), 0.7) * (0.9 + 0.1 * math.sin(t * 40)))) * 0.9;
    }
    return p;
  }
}

/// Ein Regler ohne Schild und die Buchse darunter.
class Kanal {
  Kanal(this.nr, Map<String, Object?> j)
    : zahl = j.text('nr', '${nr + 1}'),
      name = j.text('name'),
      text = j.text('text'),
      dazu = j.text('dazu'),
      wer = j.text('wer'),
      wackelt = j.ja('wackelt'),
      leise = j.ja('leise');

  final int nr;

  /// Was auf dem Blech steht, wo das Mikrofon hängt, was man hört, und was jemand ([wer]) dazu sagt, wenn das Schild klebt.
  final String zahl, name, text, dazu, wer;

  /// Die Buchse hat einen Wackelkontakt, oder am anderen Ende ist es sehr still.
  final bool wackelt, leise;

  /// Wie lange man schon deutlich hineingehört hat.
  double gehoert = 0;
  bool gesagt = false, fest = false;
  double seitFest = 99;

  /// Bei diesem Winkel sitzt der Stecker richtig.
  double get recht => 1.5 + 0.35 * (nr % 3);
}

/// Ein Bild mit einem Schild darunter. [kanal] fehlt, wenn dort gar kein Mikrofon hängt.
class Hoerbildplatz {
  Hoerbildplatz(this.nr, this.ort, this.name, this.kanal) : uhr = 1.3 * nr;
  final int nr;
  final Hoerort ort;
  final String name;
  final Kanal? kanal;
  double seitNein = 99;

  /// Die Uhr dieses Ortes. Sie beginnt von vorn, wenn man den Kopfhörer einsteckt, damit Bild und Ton zusammenpassen.
  double uhr;
}

enum Hoerding { steckt, zieht, klar, gehoert, zuerst, passt, nein, geschafft }

/// Man steckt den Kopfhörer in eine Buchse, hört hinein und klebt das richtige Schild an den Regler.
class KopfhoererSpiel extends ChangeNotifier {
  KopfhoererSpiel(this.szene) {
    final l = szene.liste('regler'), leer = szene.liste('leer');
    kanaele = [for (final (i, j) in l.indexed) Kanal(i, j)];
    Hoerort ort(Map<String, Object?> j) => Hoerort.values.asNameMap()[j.text('ort')] ?? Hoerort.foyer;
    final alle = [for (final (i, j) in l.indexed) (ort(j), j.text('name'), kanaele[i] as Kanal?), for (final j in leer) (ort(j), j.text('name'), null)];
    final namen = [for (final n in szene.text('bilder').split(',')) n.trim()], orte = [for (final a in alle) a.$1.name];
    final folge = namen.length == orte.length && namen.toSet().containsAll(orte) ? [for (final n in namen) orte.indexOf(n)] : _gemischt(alle.length);
    bilder = [for (final (i, k) in folge.indexed) Hoerbildplatz(i, alle[k].$1, alle[k].$2, alle[k].$3)];
  }

  static List<int> _gemischt(int n) => switch (n) {
    2 => const [1, 0],
    3 => const [2, 0, 1],
    4 => const [2, 0, 3, 1],
    5 => const [3, 0, 4, 2, 1],
    6 => const [2, 4, 0, 5, 1, 3],
    _ => [for (var i = 0; i < n; i++) (i + 3) % n],
  };

  final Map<String, Object?> szene;
  late final List<Kanal> kanaele;
  late final List<Hoerbildplatz> bilder;

  Kanal? steckt;

  /// Wie weit der Stecker in der Buchse gedreht ist, und wie weit der Kopfhörer aufgedreht ist, null bis eins.
  double winkel = 0, laut = 0.4;

  int irrtum = 0, tipps = 0;
  bool geschafft = false;
  double vorbei = 0;
  bool _warKlar = true, _dreht = false;

  /// So lange muss man hinhören, bevor man etwas behaupten darf.
  static const hoerzeit = 0.9, sagzeit = 2.8;

  bool get fertig => geschafft && vorbei > 1.4;
  int get gefunden => kanaele.where((k) => k.fest).length;

  Hoerbildplatz bild(Kanal k) => bilder.firstWhere((b) => b.kanal == k);
  Hoerort ortVon(Kanal k) => bild(k).ort;
  double get uhr => steckt == null ? 0 : bild(steckt!).uhr;

  /// Wie gut der Kontakt ist.
  double klar(Kanal k) => k.wackelt ? (1.35 - (winkel - k.recht).abs() / 0.55).clamp(0.0, 1.0) : 1;

  /// Wie laut es im Kopfhörer ankommt: Wo jemand sehr leise ist, muss man aufdrehen.
  double staerke(Kanal k) => k.leise ? ((laut - 0.45) / 0.3).clamp(0.04, 1.0) : 0.5 + 0.75 * laut;

  bool verstaendlich(Kanal k) => klar(k) > 0.7 && staerke(k) > 0.7;

  /// Der Ausschlag der Nadel. Über eins ist rot.
  double get pegel {
    final k = steckt;
    if (k == null) return 0;
    final x = klar(k);
    return ortVon(k).pegel(uhr) * staerke(k) * 1.25 * (x > 0.9 ? 1 : (math.sin(uhr * 33) * math.sin(uhr * 21) > 0.4 - x ? 0.7 * x : 0));
  }

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  Hoerding? stecke(Kanal? k) {
    if (geschafft || k == steckt) return null;
    steckt = k;
    if (k != null) bild(k).uhr = 0;
    winkel = 0;
    _warKlar = k == null || klar(k) > 0.7;
    notifyListeners();
    return k == null ? Hoerding.zieht : Hoerding.steckt;
  }

  void drehe(double w) {
    winkel = (winkel + w).clamp(-math.pi, math.pi);
    notifyListeners();
  }

  void stelle(double l) {
    laut = l.clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Klebt das Schild unter dem Bild [b] an den Regler [k].
  Hoerding? klebe(Hoerbildplatz b, Kanal k) {
    if (geschafft || k.fest || (b.kanal?.fest ?? false)) return null;
    if (k.gehoert < hoerzeit) return Hoerding.zuerst;
    notifyListeners();
    if (b.kanal != k) {
      irrtum++;
      b.seitNein = 0;
      return Hoerding.nein;
    }
    k
      ..fest = true
      ..gesagt = true
      ..seitFest = 0;
    if (kanaele.every((k) => k.fest)) geschafft = true;
    return geschafft ? Hoerding.geschafft : Hoerding.passt;
  }

  /// Macht den nächsten Schritt vor: einstecken, drehen, aufdrehen, hinhören, kleben.
  Hoerding? tipp() {
    if (geschafft) return null;
    tipps++;
    final offen = steckt != null && !steckt!.fest ? steckt! : kanaele.firstWhere((k) => !k.fest);
    if (steckt != offen) return stecke(offen);
    if (klar(offen) < 0.9) {
      _dreht = true;
    } else if (staerke(offen) <= 0.75) {
      stelle(0.85);
    } else {
      offen.gehoert = math.max(offen.gehoert, hoerzeit);
      return klebe(bild(offen), offen);
    }
    return null;
  }

  void schritt(double dt, void Function(Hoerding was, Kanal k) melde) {
    if (geschafft) vorbei += dt;
    for (final k in kanaele) {
      k.seitFest += dt;
    }
    for (final b in bilder) {
      b
        ..seitNein += dt
        ..uhr += dt;
    }
    final k = steckt;
    if (k == null) return;
    if (_dreht) {
      final d = k.recht - winkel;
      winkel += d.sign * math.min(d.abs(), dt * 3);
      if (d.abs() < 0.02) _dreht = false;
    }
    final gut = klar(k) > 0.7;
    if (gut && !_warKlar) melde(Hoerding.klar, k);
    _warKlar = gut;
    if (!verstaendlich(k)) return;
    k.gehoert += dt;
    if (k.gehoert > sagzeit && !k.gesagt) {
      k.gesagt = true;
      melde(Hoerding.gehoert, k);
    }
  }
}
