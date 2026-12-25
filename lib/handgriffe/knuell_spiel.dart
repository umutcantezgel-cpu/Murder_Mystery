import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier, Offset;

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Anlauf für einen Satz, wie er auf dem Blatt steht.
class Knuellsatz {
  const Knuellsatz(this.text, this.sagt, {required this.stimmt});

  final String text;

  /// Was geschieht, wenn man ihn antippt.
  final String sagt;
  final bool stimmt;
}

/// Ein zerknülltes Blatt. Auf einem fremden steht kein Satz für den Brief, sondern etwas, das niemand sehen sollte.
class Knuellblatt {
  Knuellblatt(Map<String, Object?> d, {required this.fremd})
    : id = d.text('id'),
      papier = d.text('papier', 'karo'),
      frueh = d.text('frueh'),
      gut = d.text(fremd ? 'text' : 'gut'),
      saetze = fremd ? const [] : _gemischt(d);

  static List<Knuellsatz> _gemischt(Map<String, Object?> d) {
    final a = [Knuellsatz(d.text('text'), d.text('gut'), stimmt: true), for (final f in d.liste('falsch')) Knuellsatz(f.text('text'), f.text('sagt'), stimmt: false)];
    return [for (final i in mischeFest(a.length, '${d.text('id')} knuell')) a[i]];
  }

  final String id, papier;

  /// Was jemand sagt, wenn der Satz im Brief zu früh kommt.
  final String frueh;
  final String gut;
  final List<Knuellsatz> saetze;
  final bool fremd;

  String get satz => saetze.firstWhere((s) => s.stimmt).text;

  /// Null: ein Knäuel. Eins: Das Blatt ist offen, aber voller Falten.
  double auf = 0;

  /// Wie tief die Falten an jedem Knoten noch sind, Reihe für Reihe.
  final falten = List<double>.filled((spalten + 1) * (reihen + 1), 1);
  final gestrichen = <int>{};

  /// So oft ist es beim Aufziehen gerissen.
  int risse = 0;
  bool erledigt = false;

  static const spalten = 7, reihen = 8;

  double get falte => falten.fold(0.0, (a, x) => a + x) / falten.length;
}

enum Knuellphase { tisch, ziehen, glaetten, lesen, ordnen, vorlesen, fertig }

/// Zerknüllte Anläufe zu einem Brief: ein Knäuel langsam auseinanderziehen, die Falten von der Mitte nach außen glatt streichen, aus
/// jedem Blatt den Satz nehmen, der stimmt, und die Sätze zum Schluss in die Reihenfolge bringen, in der man sie sagen kann.
class KnuellSpiel extends ChangeNotifier {
  KnuellSpiel(this.szene) {
    blaetter = [for (final d in szene.liste('blaetter')) Knuellblatt(d, fremd: false), for (final d in szene.liste('fremde')) Knuellblatt(d, fremd: true)];
    plaetze = mischeFest(blaetter.length, '${szene.text('id')} knuell');
  }

  final Map<String, Object?> szene;

  /// Erst die Blätter mit den Sätzen in der Reihenfolge des Briefs, dann die fremden.
  late final List<Knuellblatt> blaetter;

  /// Welches Knäuel an welchem Platz auf dem Tisch liegt.
  late final List<int> plaetze;

  /// Die Sätze, die schon im Brief liegen, von oben nach unten.
  final folge = <int>[];

  int? offen;
  Knuellphase phase = Knuellphase.tisch;

  /// So viele Zeilen sind beim Vorlesen schon richtig gewesen. Sie bleiben, wo sie sind.
  int fest = 0;
  double _liest = 0;
  int? stockt;
  int fehler = 0, tipps = 0;
  double vorbei = 0;

  /// Höhe durch Breite des Blatts, wie es gerade gezeichnet wird.
  double hoch = 1.1;

  static const zuSchnell = 5.5, glattAb = 0.22, schluss = 1.8;

  int get saetze => blaetter.where((b) => !b.fremd).length;
  int get erledigt => blaetter.where((b) => b.erledigt).length;
  Knuellblatt? get blatt => offen == null ? null : blaetter[offen!];
  bool get geschafft => phase == Knuellphase.fertig;
  bool get fertig => geschafft && vorbei >= schluss;

  void nimm(int i) {
    if (phase != Knuellphase.tisch || blaetter[i].erledigt) return;
    offen = i;
    phase = Knuellphase.ziehen;
    _tempo = _weg = 0;
    notifyListeners();
  }

  // ---------------------------------------------------------------- Aufziehen

  double _weg = 0, _tempo = 0;

  /// Am Papier gezogen, von [a] nach [b], gemessen in Blattbreiten von der Mitte aus.
  void ziehe(Offset a, Offset b) {
    if (phase != Knuellphase.ziehen) return;
    final d = b.distance - a.distance;
    if (d <= 0) return;
    _weg += d;
    blatt!.auf = math.min(1, blatt!.auf + d * 0.95);
    if (blatt!.auf >= 1) phase = Knuellphase.glaetten;
    notifyListeners();
  }

  // ------------------------------------------------------------------ Glätten

  /// So viel hat man zuletzt gegen den Strich geschoben.
  double gegen = 0;

  /// Mit der Hand über das Blatt, von [a] nach [b]. Zum Rand hin werden die Falten flacher, zur Mitte hin schiebt man sie zusammen.
  void streiche(Offset a, Offset b) {
    if (phase != Knuellphase.glaetten) return;
    final d = b - a, weit = d.distance, k = blatt!;
    if (weit < 1e-4) return;
    var zurueck = 0.0;
    for (var j = 0; j <= Knuellblatt.reihen; j++) {
      for (var i = 0; i <= Knuellblatt.spalten; i++) {
        final o = Offset(i / Knuellblatt.spalten - 0.5, (j / Knuellblatt.reihen - 0.5) * hoch), n = j * (Knuellblatt.spalten + 1) + i;
        final t = (((o - a).dx * d.dx + (o - a).dy * d.dy) / (weit * weit)).clamp(0.0, 1.0), nah = 1 - (o - (a + d * t)).distance / _hand;
        if (nah <= 0) continue;
        final r = o.distance, raus = r < 0.16 ? 1.0 : (d.dx * o.dx + d.dy * o.dy) / (weit * r), w = math.min(1.0, nah * 1.7) * weit;
        if (raus > -0.3) {
          k.falten[n] = math.max(0, k.falten[n] - w * 5);
        } else {
          k.falten[n] = math.min(1, k.falten[n] + w * 1.3);
          zurueck += w;
        }
      }
    }
    gegen = zurueck > 0 ? gegen + weit : math.max(0, gegen - weit);
    if (k.falte < glattAb) phase = Knuellphase.lesen;
    notifyListeners();
  }

  static const _hand = 0.29;

  // -------------------------------------------------------------------- Lesen

  /// Den Satz [i] angetippt. Wahr, wenn er in den Brief kommt.
  bool waehle(int i) {
    final k = blatt!;
    if (phase != Knuellphase.lesen || k.fremd || k.gestrichen.contains(i)) return false;
    if (!k.saetze[i].stimmt) {
      k.gestrichen.add(i);
      fehler++;
      notifyListeners();
      return false;
    }
    folge.add(offen!);
    _legWeg();
    return true;
  }

  /// Das fremde Blatt verschwindet wieder.
  void beiseite() {
    if (phase == Knuellphase.lesen && blatt!.fremd) _legWeg();
  }

  void _legWeg() {
    blatt!.erledigt = true;
    offen = null;
    phase = erledigt == blaetter.length ? (saetze > 1 ? Knuellphase.ordnen : Knuellphase.fertig) : Knuellphase.tisch;
    notifyListeners();
  }

  // ------------------------------------------------------------------- Ordnen

  int? _hebt, _platz;

  /// Die Reihenfolge, wie man sie gerade sieht: Für den Satz in der Hand rücken die anderen.
  List<int> get sicht => switch ((_hebt, _platz)) {
    (final h?, final p?) => [...folge]
      ..remove(h)
      ..insert(p, h),
    _ => folge,
  };
  int? get gehoben => _hebt;

  bool beweglich(int satz) => phase == Knuellphase.ordnen && folge.indexOf(satz) >= fest;

  bool halte(int satz, int platz) {
    final p = platz.clamp(fest, folge.length - 1);
    if (!beweglich(satz) || _hebt == satz && _platz == p) return false;
    _hebt = satz;
    _platz = p;
    stockt = null;
    notifyListeners();
    return true;
  }

  bool stelle() {
    final h = _hebt, p = _platz;
    _hebt = _platz = null;
    if (h == null || p == null) return false;
    final neu = folge[p] != h;
    folge
      ..remove(h)
      ..insert(p, h);
    notifyListeners();
    return neu;
  }

  void lies() {
    if (phase != Knuellphase.ordnen) return;
    stelle();
    phase = Knuellphase.vorlesen;
    stockt = null;
    _liest = 0;
    notifyListeners();
  }

  /// Welche Zeile gerade gelesen wird und wie weit.
  (int, double)? get zeile => phase == Knuellphase.vorlesen ? (fest, (_liest / _dauer(folge[fest])).clamp(0.0, 1.0)) : null;

  double _dauer(int satz) => 0.7 + blaetter[satz].satz.length * 0.035;

  // ---------------------------------------------------------------------- Uhr

  /// Reißt es gerade, ist das wahr.
  bool schritt(double dt) {
    switch (phase) {
      case Knuellphase.ziehen:
        _tempo += (_weg / dt - _tempo) * math.min(1, dt * 12);
        _weg = 0;
        if (_tempo > zuSchnell && blatt!.auf > 0.05) {
          _tempo = 0;
          blatt!.risse++;
          notifyListeners();
          return true;
        }
      case Knuellphase.lesen:
        // Das Letzte legt sich von selbst.
        final f = blatt!.falten, k = math.exp(-dt * 7);
        if (blatt!.falte > 0.002) {
          for (var i = 0; i < f.length; i++) {
            f[i] *= k;
          }
          notifyListeners();
        }
      case Knuellphase.vorlesen:
        _liest += dt;
        final jetzt = folge[fest];
        if (jetzt != fest) {
          if (_liest > 0.8) {
            stockt = jetzt;
            fehler++;
            phase = Knuellphase.ordnen;
          }
        } else if (_liest >= _dauer(jetzt)) {
          _liest = 0;
          fest++;
          if (fest == folge.length) phase = Knuellphase.fertig;
        }
        notifyListeners();
      case Knuellphase.fertig:
        if (!fertig) {
          vorbei += dt;
          notifyListeners();
        }
      default:
    }
    return false;
  }

  /// Ein Tipp tut den nächsten Schritt gleich mit und sagt, worauf es ankam.
  Knuellphase tipp() {
    tipps++;
    final war = phase;
    switch (phase) {
      case Knuellphase.tisch:
        nimm(plaetze.firstWhere((i) => !blaetter[i].erledigt));
      case Knuellphase.ziehen:
        blatt!.auf = 1;
        phase = Knuellphase.glaetten;
      case Knuellphase.glaetten:
        phase = Knuellphase.lesen;
      case Knuellphase.lesen:
        final k = blatt!;
        if (k.fremd) {
          beiseite();
        } else {
          final weg = [for (var i = 0; i < k.saetze.length; i++) if (!k.saetze[i].stimmt && !k.gestrichen.contains(i)) i];
          weg.isEmpty ? waehle(k.saetze.indexWhere((s) => s.stimmt)) : k.gestrichen.add(weg.first);
        }
      case Knuellphase.ordnen:
        stelle();
        stockt = null;
        final i = [for (var i = 0; i < folge.length; i++) if (folge[i] != i) i].firstOrNull;
        if (i == null) {
          lies();
        } else {
          folge
            ..remove(i)
            ..insert(i, i);
        }
      case Knuellphase.vorlesen || Knuellphase.fertig:
    }
    notifyListeners();
    return war;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + fehler + blaetter.fold(0, (a, b) => a + b.risse) ~/ 3;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 5 ? 2 : 1));
  }
}
