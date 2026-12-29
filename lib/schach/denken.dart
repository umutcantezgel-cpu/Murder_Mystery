import 'dart:math' as math;

import 'regeln.dart';

/// Wie jemand spielt.
class Spielweise {
  const Spielweise({required this.tiefe, this.streuung = 0, this.uebersieht = 0, this.ruhe = true, this.punkte = 40000});

  /// So viele halbe Züge rechnet er voraus.
  final int tiefe;

  /// So viel schlechter (in hundertstel Bauern) darf ein Zug sein, den er trotzdem für gut hält.
  final int streuung;

  /// Wie oft er einen Zug gar nicht sieht (0 bis 1).
  final double uebersieht;

  /// Rechnet er einen Schlagabtausch zu Ende? Sonst lässt er sich leicht etwas wegnehmen.
  final bool ruhe;

  /// Nach so vielen betrachteten Stellungen entscheidet er sich.
  final int punkte;
}

/// Sucht einen Zug. Reines Rechnen, ohne Bibliothek: Alpha-Beta mit Ruhesuche.
class Denker {
  Denker(this.brett, this.weise, [math.Random? zufall]) : zufall = zufall ?? math.Random();

  final Brett brett;
  final Spielweise weise;
  final math.Random zufall;

  /// So viele Stellungen hat er bisher angesehen.
  int gesehen = 0;
  bool _genug = false;

  /// Der Zug, für den er sich entscheidet. [pause] kommt zwischendurch dran, damit das Bild nicht stehen bleibt.
  Future<Zug?> denke({Future<void> Function()? pause}) async {
    var zuege = brett.zuege();
    if (zuege.isEmpty) return null;
    if (zuege.length == 1) return zuege.first;
    if (weise.uebersieht > 0) {
      final da = [for (final z in zuege) if (zufall.nextDouble() >= weise.uebersieht) z];
      if (da.isNotEmpty) zuege = da;
    }
    zuege.shuffle(zufall);
    var werte = {for (final z in zuege) z: 0};
    final uhr = Stopwatch()..start();
    for (var t = 1; t <= weise.tiefe; t++) {
      final neu = <Zug, int>{};
      var beste = -_unendlich;
      for (final z in zuege) {
        // Wer streut, muss auch die etwas schlechteren Züge genau kennen.
        final grenze = beste - weise.streuung - 1;
        final w = brett.probiere(z, () => -_suche(t - 1, -_unendlich, -grenze, 1));
        if (_genug) break;
        neu[z] = w!;
        beste = math.max(beste, w);
        if (pause != null && uhr.elapsedMilliseconds > 12) {
          await pause();
          uhr.reset();
        }
      }
      if (_genug) break;
      werte = neu;
      // Der beste zuerst: So schneidet die nächste Runde früh ab.
      zuege.sort((a, b) => neu[b]!.compareTo(neu[a]!));
      if (beste > _matt - 100) break;
    }
    final beste = werte.values.reduce(math.max);
    final gut = [for (final z in zuege) if ((werte[z] ?? -_unendlich) >= beste - weise.streuung) z];
    return gut[weise.streuung == 0 ? 0 : zufall.nextInt(gut.length)];
  }

  static const _unendlich = 1 << 24, _matt = 1 << 20;

  /// Wie gut die Stellung für den ist, der am Zug ist.
  int _suche(int tiefe, int alpha, int beta, int weit) {
    if (_genug) return 0;
    if (++gesehen > weise.punkte) _genug = true;
    final schach = brett.schach;
    if (tiefe <= 0 && !(schach && weise.ruhe)) return weise.ruhe ? _beruhige(alpha, beta, 0) : bewerte(brett);
    var a = alpha, beste = -_unendlich;
    for (final z in brett.rohzuege()) {
      final w = brett.probiere(z, () => -_suche(tiefe - 1, -beta, -a, weit + 1));
      if (w == null) continue;
      if (w > beste) beste = w;
      if (w > a) a = w;
      if (a >= beta) break;
    }
    if (beste == -_unendlich) return schach ? -_matt + weit : 0;
    return beste;
  }

  /// Rechnet nur noch zu Ende, wer wen schlägt.
  int _beruhige(int alpha, int beta, int weit) {
    if (++gesehen > weise.punkte) _genug = true;
    final jetzt = bewerte(brett);
    if (_genug || jetzt >= beta || weit > 8) return jetzt;
    var a = math.max(alpha, jetzt), beste = jetzt;
    for (final z in brett.rohzuege(nurSchlag: true)) {
      final w = brett.probiere(z, () => -_beruhige(-beta, -a, weit + 1));
      if (w == null) continue;
      if (w > beste) beste = w;
      if (w > a) a = w;
      if (a >= beta) break;
    }
    return beste;
  }
}

/// Was die Figuren wert sind, in hundertstel Bauern.
const figurenwert = [100, 320, 330, 500, 900, 0];

/// Wo sie gern stehen, von Weiß aus gesehen, die achte Reihe zuerst.
const _plaetze = [
  [0, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 50, 10, 10, 20, 30, 30, 20, 10, 10, 5, 5, 10, 25, 25, 10, 5, 5, 0, 0, 0, 20, 20, 0, 0, 0, 5, -5, -10, 0, 0, -10, -5, 5, 5, 10, 10, -20, -20, 10, 10, 5, 0, 0, 0, 0, 0, 0, 0, 0],
  [-50, -40, -30, -30, -30, -30, -40, -50, -40, -20, 0, 0, 0, 0, -20, -40, -30, 0, 10, 15, 15, 10, 0, -30, -30, 5, 15, 20, 20, 15, 5, -30, -30, 0, 15, 20, 20, 15, 0, -30, -30, 5, 10, 15, 15, 10, 5, -30, -40, -20, 0, 5, 5, 0, -20, -40, -50, -40, -30, -30, -30, -30, -40, -50],
  [-20, -10, -10, -10, -10, -10, -10, -20, -10, 0, 0, 0, 0, 0, 0, -10, -10, 0, 5, 10, 10, 5, 0, -10, -10, 5, 5, 10, 10, 5, 5, -10, -10, 0, 10, 10, 10, 10, 0, -10, -10, 10, 10, 10, 10, 10, 10, -10, -10, 5, 0, 0, 0, 0, 5, -10, -20, -10, -10, -10, -10, -10, -10, -20],
  [0, 0, 0, 0, 0, 0, 0, 0, 5, 10, 10, 10, 10, 10, 10, 5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, -5, 0, 0, 0, 0, 0, 0, -5, 0, 0, 0, 5, 5, 0, 0, 0],
  [-20, -10, -10, -5, -5, -10, -10, -20, -10, 0, 0, 0, 0, 0, 0, -10, -10, 0, 5, 5, 5, 5, 0, -10, -5, 0, 5, 5, 5, 5, 0, -5, 0, 0, 5, 5, 5, 5, 0, -5, -10, 5, 5, 5, 5, 5, 0, -10, -10, 0, 5, 0, 0, 0, 0, -10, -20, -10, -10, -5, -5, -10, -10, -20],
  [-30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -30, -40, -40, -50, -50, -40, -40, -30, -20, -30, -30, -40, -40, -30, -30, -20, -10, -20, -20, -20, -20, -20, -20, -10, 20, 20, 0, 0, 0, 0, 20, 20, 20, 30, 10, 0, 0, 10, 30, 20],
  // Der König, wenn das Brett leer wird: Dann muss er in die Mitte.
  [-50, -40, -30, -20, -20, -30, -40, -50, -30, -20, -10, 0, 0, -10, -20, -30, -30, -10, 20, 30, 30, 20, -10, -30, -30, -10, 30, 40, 40, 30, -10, -30, -30, -10, 30, 40, 40, 30, -10, -30, -30, -10, 20, 30, 30, 20, -10, -30, -30, -30, 0, 0, 0, 0, -30, -30, -50, -30, -30, -30, -30, -30, -30, -50],
];

/// Wie gut die Stellung für den ist, der am Zug ist, ohne vorauszurechnen.
int bewerte(Brett b) {
  var summe = 0, holz = 0, wk = 0, sk = 0;
  for (var i = 0; i < 64; i++) {
    final f = b.roh(i);
    if (f == 0) continue;
    final art = f.abs() - 1;
    if (art == 5) {
      f > 0 ? wk = i : sk = i;
      continue;
    }
    if (art > 0) holz += figurenwert[art];
    summe += f > 0 ? figurenwert[art] + _plaetze[art][i ^ 56] : -figurenwert[art] - _plaetze[art][i];
  }
  final k = _plaetze[holz < 2600 ? 6 : 5];
  summe += k[wk ^ 56] - k[sk];
  if (holz < 2600 && summe.abs() > 300) {
    // Zum Mattsetzen den fremden König an den Rand drängen und den eigenen heranführen.
    final arm = summe > 0 ? sk : wk;
    final int rand = math.max((arm & 7) - 3, 4 - (arm & 7)) + math.max((arm >> 3) - 3, 4 - (arm >> 3));
    final int weg = math.max(((wk & 7) - (sk & 7)).abs(), ((wk >> 3) - (sk >> 3)).abs());
    summe += (rand * 10 - weg * 6) * (summe > 0 ? 1 : -1);
  }
  return b.weiss ? summe : -summe;
}
