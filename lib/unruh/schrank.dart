import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'handbuch.dart';
import 'haus.dart';
import 'werk.dart';

/// Was unterwegs dazwischenkommt, sobald man sich auskennt.
enum Laune {
  /// Am Schrank geht für ein paar Sekunden das Licht aus.
  licht,

  /// Ein Windstoß blättert im Handbuch.
  wind,

  /// Der Kuckuck schreit genau dann, wenn jemand etwas sagen will.
  kuckuck,
}

/// Einer von Anselms Schränken. Dieselbe [saat] und derselbe [plan] ergeben auf jedem Gerät denselben.
class Schrank {
  Schrank(this.plan, this.saat, {this.verbunden = true, double mehrZeit = 1}) : buch = Handbuch(plan.auflage ?? 1000 + Rng(saat).nextInt(8999)) {
    final r = Rng(Rng.hashString('schrank-$saat-${plan.kennung}'));
    aussen = Aussen.zufall(r);
    final werke = plan.werke.isNotEmpty ? [...plan.werke] : _ziehe(r);
    if (!verbunden) {
      // Was Hilfe von drüben braucht, wird durch etwas ersetzt, das noch nicht da ist.
      final ersatz = [Werk.schnuere, Werk.glocke, Werk.zeichen, Werk.maus, Werk.wetterhaus].where((w) => plan.seiten.contains(w) && !werke.contains(w)).toList();
      for (var i = werke.length - 1; i >= 0; i--) {
        if (!werke[i].zuZweit) continue;
        ersatz.isEmpty && werke.length > 1 ? werke.removeAt(i) : werke[i] = ersatz.isEmpty ? Werk.schnuere : ersatz.removeAt(0);
      }
    }
    faecher = [for (final w in werke) buch.fach(w, aussen, r, plan.stufe)];
    sekunden = (faecher.fold(0, (n, f) => n + f.werk.sekunden) * plan.mal * mehrZeit / 5).round() * 5;
    if (plan.stufe > 2) {
      final arten = [Laune.licht, if (verbunden) Laune.wind, Laune.kuckuck];
      for (var n = plan.stufe - 1, bei = sekunden - 35 - r.nextInt(30); n > 0 && bei > 25; n--, bei -= 40 + r.nextInt(45)) {
        launen[bei] = r.pick(arten);
      }
    }
  }

  static List<Werk> _bekannt(Bauplan p) => p.stufe == 1 ? const [Werk.schnuere, Werk.zeichen, Werk.rohrpost, Werk.glocke, Werk.maus, Werk.spieluhr] : Werk.values;
  List<Werk> _ziehe(Rng r) {
    final alle = [..._bekannt(plan)];
    r.shuffle(alle);
    return alle.take(plan.faecher).toList();
  }

  final Bauplan plan;
  final int saat;

  /// Sitzt jemand mit dem Handbuch an einem verbundenen Gerät?
  final bool verbunden;
  final Handbuch buch;
  late final Aussen aussen;
  late final List<Fach> faecher;
  late final int sekunden;

  /// Zu welcher Restzeit etwas dazwischenkommt.
  final Map<int, Laune> launen = {};
  int fehler = 0;

  bool get offen => faecher.every((f) => f.fertig);

  /// Nach so vielen Fehlern klemmt alles, und man fängt von vorn an.
  bool get zu => fehler >= plan.fehler;

  /// Mit jedem Fehler geht die Uhr schneller.
  double get tempo => 1 + 0.25 * fehler;

  Antwort tu(int fach, Seite seite, List<int> was, int rest) {
    final a = faecher[fach].tu(seite, was, rest);
    if (a == Antwort.falsch) fehler++;
    return a;
  }

  /// Drei Sterne ohne Fehler und mit einem Drittel der Zeit übrig.
  int sterne(int rest) => fehler == 0 && rest * 3 >= sekunden ? 3 : (fehler <= 1 ? 2 : 1);

  /// Der nächste Handgriff, der stimmt, in irgendeinem Fach. Für Tests.
  (int, Seite, List<int>)? naechster(int rest) {
    final i = faecher.indexWhere((f) => !f.fertig);
    if (i < 0) return null;
    final (seite, was) = faecher[i].loesung(rest);
    return (i, seite, was);
  }

  /// Welche Seiten des Handbuchs die [leser] in der Hand haben: Es ist auseinandergefallen, jeder hat ein paar davon.
  static List<List<Werk>> verteile(List<Werk> seiten, int leser, int saat) {
    final gemischt = [...seiten];
    Rng(saat ^ 0x5eed).shuffle(gemischt);
    final n = math.max(1, leser);
    return [
      for (var i = 0; i < n; i++)
        [for (final w in seiten) if (gemischt.length < n || gemischt.indexOf(w) % n == i) w],
    ];
  }
}
