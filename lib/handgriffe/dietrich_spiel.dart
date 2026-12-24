import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'handgriff.dart';

/// Ein Stift im Schloss. Er sitzt, wenn er bis [soll] gehoben war.
class Schlossstift {
  Schlossstift(this.soll);

  final double soll;
  double hub = 0;
  bool gesetzt = false;

  /// Gerade auf der richtigen Höhe, aber noch gehalten.
  bool gerastet = false;
}

enum Stiftereignis { nichts, locker, klemmt, klick, zuWeit }

/// Regeln beim Schlossknacken. Unter Spannung klemmt immer nur ein Stift; nur
/// der rastet ein. Die anderen federn zurück. Zu weit gedrückt, fällt der
/// zuletzt gesetzte wieder herunter. Es gibt keine Zeit und kein Abbrechen.
class DietrichSpiel extends ChangeNotifier {
  DietrichSpiel(this.szene) {
    final z = MaterialZufall(samenAus(szene.text('id', szene.text('titel', 'schloss'))));
    final n = szene.ganz('stifte', 4).clamp(3, 7);
    stifte = [for (var i = 0; i < n; i++) Schlossstift(z.zwischen(2.4, 6.6))];
    folge = [for (var i = 0; i < n; i++) i];
    for (var i = n - 1; i > 0; i--) {
      final j = (z.naechste() * (i + 1)).floor().clamp(0, i), t = folge[i];
      folge[i] = folge[j];
      folge[j] = t;
    }
    spiel = switch (szene.text('schwer')) { 'leicht' => 1.7, 'schwer' => 0.65, _ => 1.1 };
  }

  final Map<String, Object?> szene;
  late final List<Schlossstift> stifte;

  /// In dieser Reihenfolge klemmen die Stifte.
  late final List<int> folge;

  /// So viel höher als nötig darf man drücken.
  late final double spiel;

  static const hoechst = 9.0;

  /// Der Stift, unter dem der Haken liegt.
  int aktiv = 0;
  int fehler = 0, tipps = 0;
  int? tippStift;
  bool _gesperrt = false;

  int? get klemmt => folge.where((i) => !stifte[i].gesetzt).firstOrNull;
  int get gesetzt => stifte.where((s) => s.gesetzt).length;
  bool get offen => gesetzt == stifte.length;

  void unter(int i) {
    if (i == aktiv) return;
    lasse();
    aktiv = i;
    notifyListeners();
  }

  /// Drückt den aktiven Stift; [weg] ist der Weg des Fingers nach oben.
  Stiftereignis hebe(double weg) {
    final s = stifte[aktiv];
    if (s.gesetzt || _gesperrt) return Stiftereignis.nichts;
    final vorher = s.hub;
    if (aktiv != klemmt) {
      s.hub = weg.clamp(0, hoechst - 1.4);
      notifyListeners();
      return vorher < 2 && s.hub >= 2 ? Stiftereignis.locker : Stiftereignis.nichts;
    }
    // Der klemmende Stift geht schwer.
    s.hub = (weg * 0.55).clamp(0, hoechst);
    notifyListeners();
    if (s.hub > s.soll + spiel) {
      s.gerastet = false;
      _gesperrt = true;
      fehler++;
      // Der zuletzt gesetzte rutscht mit herunter.
      final letzter = folge.lastWhere((i) => stifte[i].gesetzt, orElse: () => -1);
      if (letzter >= 0) stifte[letzter].gesetzt = false;
      return Stiftereignis.zuWeit;
    }
    final war = s.gerastet;
    s.gerastet = s.hub >= s.soll;
    if (s.gerastet && !war) return Stiftereignis.klick;
    return !s.gerastet && vorher < 2 && s.hub >= 2 ? Stiftereignis.klemmt : Stiftereignis.nichts;
  }

  /// Lässt los. Wahr, wenn der Stift sitzen bleibt.
  bool lasse() {
    _gesperrt = false;
    final s = stifte[aktiv];
    if (!s.gerastet) return false;
    s
      ..gerastet = false
      ..gesetzt = true;
    if (tippStift == aktiv) tippStift = null;
    notifyListeners();
    return true;
  }

  /// Federn drücken losgelassene Stifte zurück. Wahr, solange sich etwas bewegt.
  bool feder(double dt, {required bool haelt}) {
    var lebt = false;
    for (final (i, s) in stifte.indexed) {
      if ((haelt && i == aktiv && !_gesperrt && !s.gesetzt) || s.hub == 0) continue;
      s.hub = math.max(0, s.hub - dt * (aktiv == i && _gesperrt ? 60 : 38));
      lebt = true;
    }
    if (lebt) notifyListeners();
    return lebt;
  }

  void tipp() {
    tippStift = klemmt;
    if (tippStift != null) tipps++;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: offen,
    guete: !offen ? 0 : (tipps == 0 && fehler < 2 ? 3 : (tipps + fehler < 5 ? 2 : 1)),
    gefunden: {if (offen && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
