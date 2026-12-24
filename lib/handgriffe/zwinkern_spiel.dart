import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Zwinkerereignis { geblinzelt, zaehlt, rot, schnitt, gut, geschafft }

/// Was gerade läuft: Pause, drei Lämpchen lang Anlauf, dann brennt das rote Licht.
enum Aufnahme { pause, anlauf, rot }

/// Eine Aufnahme: wie lange sie dauert, was dabei stört und was danach jemand sagt.
class Einstellung {
  Einstellung(Map<String, Object?> m) : sek = m.zahl('sek', 4), stoert = m.text('stoert'), text = m.text('text'), gut = m.text('gut');

  final double sek;
  final String stoert, text, gut;
}

/// Eine Leiche spielen, mit offenen Augen. Sie werden trocken, und geblinzelt wird nur, solange das rote Licht aus ist.
class ZwinkerSpiel extends ChangeNotifier {
  ZwinkerSpiel(this.szene) : einstellungen = [for (final e in szene.liste('einstellungen')) Einstellung(e)];

  final Map<String, Object?> szene;
  final List<Einstellung> einstellungen;

  /// So lange hält man die Augen offen, so lange dauert ein Blinzeln, eine Pause und ein Schlag des Anlaufs.
  static const offen = 7.6, lid = 0.32, ruhe = 2.2, schlag = 0.85;

  Aufnahme lage = Aufnahme.pause;

  /// Die wievielte Aufnahme, wie lange die Lage schon dauert, wie trocken die Augen sind (eins: Es geht nicht mehr).
  int nummer = 0, patzer = 0, tipps = 0;
  double seit = 0, trocken = 0, vorbei = 0;

  /// Sekunden seit dem letzten Blinzeln und seit dem letzten Patzer.
  double blinzelt = 9, gelacht = 9;

  /// Sobald man einmal geblinzelt hat, geht es los.
  bool begonnen = false, _hilft = false;

  Einstellung get einstellung => einstellungen[math.min(nummer, einstellungen.length - 1)];
  bool get rot => lage == Aufnahme.rot;
  bool get geschafft => nummer >= einstellungen.length;
  bool get fertig => geschafft && vorbei > 1;

  /// Wie viele der drei Lämpchen schon brennen, und wie weit die Aufnahme ist.
  int get lampen => lage == Aufnahme.anlauf ? math.min(3, 1 + seit ~/ schlag) : 0;
  double get anteil => rot ? (seit / einstellung.sek).clamp(0, 1) : 0;

  /// Wie weit die Augen offen sind, null bis eins. [zittern] macht die Lider unruhig, wenn sie schwer werden.
  double auge([double zittern = 0]) {
    final b = blinzelt / lid, zu = b >= 1 ? 0.0 : b < 0.35 ? b / 0.35 : b < 0.5 ? 1.0 : 1 - (b - 0.5) / 0.5;
    final schwer = ((trocken - 0.5) / 0.5).clamp(0.0, 1.0);
    return ((1 - schwer * schwer * 0.55 + zittern * 0.03 * schwer) * (1 - zu)).clamp(0, 1);
  }

  /// Einmal blinzeln. Brennt das rote Licht, ist die Aufnahme verdorben.
  List<Zwinkerereignis> blinzle() {
    if (blinzelt < lid || geschafft) return const [];
    blinzelt = trocken = 0;
    if (!begonnen) {
      begonnen = true;
      seit = 0;
    }
    final verdorben = rot;
    if (verdorben) {
      patzer++;
      gelacht = 0;
      _in(Aufnahme.pause);
      // Alle müssen sich erst wieder beruhigen.
      seit = -1.4;
    }
    notifyListeners();
    return [Zwinkerereignis.geblinzelt, if (verdorben) Zwinkerereignis.schnitt];
  }

  /// Jemand flüstert: Beim nächsten Mal wird im richtigen Augenblick geblinzelt.
  void tipp() {
    if (geschafft) return;
    tipps++;
    _hilft = true;
    notifyListeners();
  }

  void _in(Aufnahme a) {
    lage = a;
    seit = 0;
  }

  List<Zwinkerereignis> schritt(double dt) {
    final was = <Zwinkerereignis>[];
    blinzelt += dt;
    gelacht += dt;
    if (geschafft) {
      vorbei += dt;
      trocken = math.max(0, trocken - dt * 2.5);
    } else if (begonnen) {
      final vorher = lampen;
      seit += dt;
      trocken += dt / offen * (rot && einstellung.stoert.isNotEmpty ? 1.12 : 1);
      switch (lage) {
        case Aufnahme.pause when seit >= ruhe:
          _in(Aufnahme.anlauf);
          was.add(Zwinkerereignis.zaehlt);
        case Aufnahme.anlauf when seit >= 3 * schlag:
          _in(Aufnahme.rot);
          was.add(Zwinkerereignis.rot);
        case Aufnahme.anlauf when lampen > vorher:
          was.add(Zwinkerereignis.zaehlt);
        case Aufnahme.anlauf when _hilft && seit > 2.5 * schlag:
          _hilft = false;
          was.addAll(blinzle());
        case Aufnahme.rot when seit >= einstellung.sek:
          nummer++;
          _in(Aufnahme.pause);
          was.add(Zwinkerereignis.gut);
          if (geschafft) was.add(Zwinkerereignis.geschafft);
        case _:
      }
      if (trocken >= 1 && !geschafft) was.addAll(blinzle());
    }
    notifyListeners();
    return was;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : patzer == 0 && tipps == 0
        ? 3
        : patzer + tipps < 3
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
