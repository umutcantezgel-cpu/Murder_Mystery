import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'handgriff.dart';

enum Regler { tempo, rauschen, brummen }

/// Jemand, dessen Stimme zum Vergleich auf Band ist.
class Vergleichsstimme {
  const Vergleichsstimme(this.id, this.name, this.text);
  final String id, name, text;
}

/// Regeln an der Stimmprobe. Ein Anruf wurde mitgeschnitten, aber die Stimme
/// ist verstellt: Das Band lief zu schnell oder zu langsam, dazu Rauschen und
/// Brummen. Drei Regler holen sie zurück, dann vergleicht man sie mit denen,
/// die in Frage kommen.
class StimmprobeSpiel extends ChangeNotifier {
  StimmprobeSpiel(this.szene) {
    final z = MaterialZufall(samenAus(szene.text('id', 'stimmprobe')));
    anruf = (szene['anruf'] is Map ? szene['anruf']! as Map : const <String, Object?>{}).cast<String, Object?>();
    verstellt = szene.zahl('tempo', 0.72).clamp(0.6, 1.6);
    final wunsch = {for (final w in szene.worte('stoerung')) w};
    regler = [Regler.tempo, for (final r in const [Regler.rauschen, Regler.brummen]) if (szene['stoerung'] == null || wunsch.contains(r.name)) r];
    personen = [for (final p in szene.liste('personen')) Vergleichsstimme(p.text('id'), p.text('name'), p.text('text'))];
    for (final r in regler) {
      ziel[r] = r == Regler.tempo ? _knopfZu(1 / verstellt) : z.zwischen(0.18, 0.82);
      // Jeder Regler beginnt weit weg von seinem Ziel, der Tempoknopf in der Mitte.
      stellung[r] = r == Regler.tempo ? _knopfZu(1) : (ziel[r]! > 0.5 ? ziel[r]! - z.zwischen(0.4, 0.5) : ziel[r]! + z.zwischen(0.4, 0.5)).clamp(0.0, 1.0);
    }
    loesung = szene.text('loesung', anruf.text('wer'));
  }

  final Map<String, Object?> szene;
  late final Map<String, Object?> anruf;

  /// So schnell lief das Band bei der Aufnahme: unter 1 klingt die Stimme zu tief.
  late final double verstellt;
  late final List<Regler> regler;
  late final List<Vergleichsstimme> personen;

  /// Kennung der gesuchten Stimme. Steht sie nicht in der Reihe, ist „Keine davon“ richtig.
  late final String loesung;

  final Map<Regler, double> ziel = {}, stellung = {};
  bool vergleich = false, geschafft = false;

  /// Gewählte Person; `''` heißt „Keine davon“.
  String? wahl;
  final Set<String> ausgeschieden = {};
  int fehler = 0, tipps = 0;
  Regler? tippRegler;

  static const _von = 0.5, _bis = 1.9;
  static double _knopfZu(double k) => math.log(k / _von) / math.log(_bis / _von);
  static double _tempoZu(double u) => _von * math.pow(_bis / _von, u);

  /// Wie schnell die Stimme jetzt läuft; 1 ist richtig.
  double get tempo => verstellt * _tempoZu(stellung[Regler.tempo]!);

  /// Abstand eines Reglers von seinem Ziel, 0 (genau) bis 1 (weit weg).
  double daneben(Regler r) {
    if (!regler.contains(r)) return 0;
    if (r == Regler.tempo) return ((tempo - 1).abs() / 0.3).clamp(0.0, 1.0);
    return ((stellung[r]! - ziel[r]!).abs() / 0.34).clamp(0.0, 1.0);
  }

  bool sitzt(Regler r) => daneben(r) < (r == Regler.tempo ? 0.13 : 0.16);
  bool get klar => regler.every(sitzt);

  /// Wie gut man etwas versteht, 0 bis 1.
  double get deutlich => regler.fold(1.0, (k, r) => k * (1 - (sitzt(r) ? 0 : 0.85) * daneben(r)));

  void stelle(Regler r, double u) {
    if (vergleich || !regler.contains(r)) return;
    final vorher = sitzt(r);
    stellung[r] = u.clamp(0.0, 1.0);
    if (!vorher && sitzt(r) && tippRegler == r) tippRegler = null;
    notifyListeners();
  }

  void beginneVergleich() {
    for (final r in regler) {
      stellung[r] = ziel[r]!;
    }
    vergleich = true;
    tippRegler = null;
    notifyListeners();
  }

  void waehle(String id) {
    if (ausgeschieden.contains(id)) return;
    wahl = id;
    notifyListeners();
  }

  bool get _keine => personen.every((p) => p.id != loesung);

  /// Legt sich fest. Wahr, wenn die Stimme gefunden ist.
  bool lege() {
    final w = wahl;
    if (w == null) return false;
    if (w == loesung || w.isEmpty && _keine) {
      geschafft = true;
    } else {
      fehler++;
      ausgeschieden.add(w);
      wahl = null;
    }
    notifyListeners();
    return geschafft;
  }

  /// Warum [id] es nicht war, in Worten der Beschreibung.
  String warum(String id) => szene.liste('personen').where((p) => p.text('id') == id).map((p) => p.text('warum')).firstOrNull ?? '';

  void tipp() {
    tipps++;
    if (vergleich) {
      final weg = personen.where((p) => p.id != loesung && !ausgeschieden.contains(p.id)).firstOrNull;
      if (weg != null) ausgeschieden.add(weg.id);
      if (wahl == weg?.id) wahl = null;
    } else {
      tippRegler = regler.where((r) => !sitzt(r)).firstOrNull;
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
        geschafft: geschafft,
        guete: !geschafft ? 0 : (tipps == 0 && fehler == 0 ? 3 : (tipps + fehler < 3 ? 2 : 1)),
        gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id'), if (geschafft && !_keine) loesung},
      );
}

/// Was man an einer Stimme sehen kann. Dieselbe Person sieht immer gleich aus,
/// egal was sie sagt: Abstand der Linien (Tonhöhe), helle Bänder (Klang des
/// Mundraums), Zittern.
class Stimmbild {
  Stimmbild(String wer, {int? lage}) {
    final z = MaterialZufall(samenAus('stimme $wer'));
    hoehe = (lage ?? z.zwischen(85, 230)).toDouble();
    final weit = 0.86 + 0.28 * ((hoehe - 75) / 165) + z.zwischen(-0.05, 0.05);
    baender = [z.zwischen(340, 860) * weit, z.zwischen(1080, 2050) * weit, z.zwischen(2300, 2950) * weit, z.zwischen(3250, 3800) * weit];
    breite = z.zwischen(90, 220);
    zittern = z.zwischen(0.2, 1);
    singt = z.zwischen(0.05, 0.2);
    phase = z.zwischen(0, 6);
  }

  late final double hoehe, breite, zittern, singt, phase;
  late final List<double> baender;

  /// Tonhöhe an der Stelle [t] (Sekunden) in Hertz.
  double ton(double t) => hoehe * (1 + singt * math.sin(t * 2.1 + phase) + 0.05 * math.sin(t * 5.3 + phase * 2) + 0.008 * zittern * math.sin(t * 34));

  /// Helligkeit bei [f] Hertz, wenn die Silbe die Stärke [laut] hat.
  double hell(double f, double t, double laut) {
    var h = 0.0;
    for (final (i, b) in baender.indexed) {
      final m = b * (1 + (i < 2 ? 0.16 : 0.05) * math.sin(t * (3.1 + i) + phase + i)), d = (f - m) / (breite * (1 + i * 0.4));
      h += math.exp(-d * d) * const [1.0, 0.8, 0.55, 0.4][i];
    }
    return (0.1 * math.exp(-f / 900) + h) * laut;
  }
}
