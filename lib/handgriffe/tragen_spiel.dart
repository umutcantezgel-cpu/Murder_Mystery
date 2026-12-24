import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

enum Trageereignis { nichts, neu, rutscht, geschafft }

/// Was auf dem Weg kommt: ein gerades Stück, eine Kurve, eine Stufe, eine enge Tür oder Beine, die im Weg liegen.
enum Wegstueck { gerade, links, rechts, stufe, tuer, beine }

/// Ein Stück Weg und was der andere dabei sagt.
class Etappe {
  Etappe(Map<String, Object?> j)
    : art = Wegstueck.values.firstWhere((w) => w.name == j.text('art'), orElse: () => Wegstueck.gerade),
      sek = ((j['sek'] as num?) ?? 4).toDouble(),
      text = j.text('text');

  final Wegstueck art;
  final double sek;
  final String text;
}

/// Zu zweit eine Torte tragen. Sie steht auf einem Brett und rutscht, sobald etwas schief ist: in
/// Kurven nach außen, auf Stufen nach irgendwo. Man hält mit dem Brett dagegen.
class TragenSpiel extends ChangeNotifier {
  TragenSpiel(this.szene) {
    etappen = [for (final e in szene.liste('weg')) Etappe(e)];
  }

  final Map<String, Object?> szene;
  late final List<Etappe> etappen;

  /// Wie weit die Torte vom Fleck gerutscht ist, eins ist der Rand des Bretts.
  double x = 0, tempo = 0;

  /// Wie schief das Brett ist und wohin die Hände wollen, von minus eins bis eins.
  double schief = 0, ziel = 0;

  /// Wie sehr die Stockwerke nachschwingen.
  double lehnt = 0, _lehntTempo = 0;

  /// Sekunden in dieser Etappe, der ganze Weg in Sekunden, wie lange alle stehen bleiben.
  double seit = 0, weg = 0, halt = 0, vorbei = 0, unruhig = 0;
  int nummer = 0, gerutscht = 0, tipps = 0;
  double _hilft = 0;
  bool _angefangen = false;

  bool get geschafft => nummer >= etappen.length;
  bool get fertig => geschafft && vorbei > 1.4;
  Etappe? get jetzt => geschafft ? null : etappen[nummer];
  double get gesamt => etappen.fold(0, (a, e) => a + e.sek);
  double get anteil => geschafft ? 1 : (etappen.take(nummer).fold(0.0, (a, e) => a + e.sek) + seit) / gesamt;

  /// Wie weit man in dieser Etappe ist, null bis eins, und wie stark sie gerade wirkt.
  double get lauf => geschafft ? 0 : (seit / etappen[nummer].sek).clamp(0, 1);
  double get druck => math.sin(math.pi * lauf);

  /// Wer an einer Stelle schon gerutscht ist, geht sie langsamer an.
  double _milde = 1;

  /// Wohin es die Torte zieht, ohne dass jemand etwas tut.
  double get zug => _roh * _milde;
  double get _roh {
    final gehen = 0.1 * math.sin(weg * 3.7) + 0.05 * math.sin(weg * 6.1 + 1);
    return switch (jetzt?.art) {
      null => 0,
      Wegstueck.gerade => gehen,
      Wegstueck.links => gehen + 0.8 * druck,
      Wegstueck.rechts => gehen - 0.8 * druck,
      Wegstueck.stufe => gehen + 0.95 * math.sin(lauf * math.pi * 4) * druck,
      Wegstueck.tuer => gehen * 2.4,
      Wegstueck.beine => gehen + 0.8 * (lauf < 0.5 ? 1 : -1) * math.sin(lauf * math.pi * 2).abs(),
    };
  }

  /// In der Tür ist weniger Platz.
  double get rand => jetzt?.art == Wegstueck.tuer ? 1 - 0.45 * math.min(1, druck * 1.6) : 1;

  /// Die Hände kippen das Brett, [d] von minus eins (links tiefer) bis eins.
  void kippe(double d) {
    ziel = d.clamp(-1, 1);
    notifyListeners();
  }

  /// Der andere hält kurz mit.
  void tipp() {
    if (geschafft) return;
    tipps++;
    _hilft = 3.5;
    notifyListeners();
  }

  bool get hilft => _hilft > 0;

  Trageereignis schritt(double dt) {
    if (geschafft) {
      vorbei += dt;
      ziel = 0;
      schief += (0 - schief) * math.min(1, dt * 6);
      x += (0 - x) * math.min(1, dt * 2);
      _schwinge(dt, 0);
      notifyListeners();
      return Trageereignis.nichts;
    }
    if (!_angefangen) {
      _angefangen = true;
      return Trageereignis.neu;
    }
    if (halt > 0) {
      // Alle stehen, jemand schiebt sie zurück in die Mitte.
      halt = math.max(0, halt - dt);
      x += (0 - x) * math.min(1, dt * 3);
      tempo = 0;
      schief += (0 - schief) * math.min(1, dt * 6);
      _schwinge(dt, 0);
      notifyListeners();
      return Trageereignis.nichts;
    }
    seit += dt;
    weg += dt;
    _hilft = math.max(0, _hilft - dt);
    final soll = _hilft > 0 ? (-zug / 1.25 - x * 0.7 - tempo * 0.5).clamp(-1.0, 1.0) : ziel;
    schief += (soll - schief) * math.min(1, dt * 9);
    final a = 1.25 * schief + zug;
    tempo = (tempo + a * dt * 1.5) * math.exp(-dt * 1.1);
    x += tempo * dt;
    unruhig += dt * x.abs();
    _schwinge(dt, a);
    if (x.abs() > rand) {
      gerutscht++;
      _milde *= 0.8;
      halt = 1.3;
      seit = 0;
      tempo = 0;
      x = x.sign * rand;
      notifyListeners();
      return Trageereignis.rutscht;
    }
    if (seit >= etappen[nummer].sek) {
      nummer++;
      seit = 0;
      _milde = 1;
      notifyListeners();
      return geschafft ? Trageereignis.geschafft : Trageereignis.neu;
    }
    notifyListeners();
    return Trageereignis.nichts;
  }

  void _schwinge(double dt, double a) {
    _lehntTempo += (-60 * lehnt - 3.4 * _lehntTempo - a * 9) * dt;
    lehnt += _lehntTempo * dt;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : gerutscht == 0 && tipps == 0
        ? 3
        : gerutscht < 3
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
