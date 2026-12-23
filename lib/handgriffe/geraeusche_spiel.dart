import 'package:flutter/foundation.dart';

import 'frage_spiel.dart';
import 'handgriff.dart';

/// Etwas auf dem Tisch, das ein Geräusch macht.
class Klangding {
  Klangding(Map<String, Object?> d)
      : id = d.text('id'),
        name = d.text('name'),
        was = d.text('was', d.text('id')),
        klang = d.text('klang'),
        tonhoehe = d.zahl('tonhoehe', 1).clamp(0.4, 2.5),
        warum = d.text('warum');

  final String id, name, was, klang, warum;
  final double tonhoehe;
}

/// Eine Stelle auf dem Band.
class Bandstelle {
  Bandstelle(this.nr, Map<String, Object?> b)
      : klang = b.text('klang'),
        text = b.text('text'),
        tonhoehe = b.zahl('tonhoehe', 1).clamp(0.4, 2.5),
        echt = b.ja('echt'),
        _ding = b.text('ding');

  final int nr;

  /// Was man zu hören glaubt („Pferde kommen näher“).
  final String klang, text;
  final double tonhoehe;

  /// Dieses Geräusch ist nicht gemacht. Kein Ding gehört hierher.
  final bool echt;
  final String _ding;

  bool passt(Klangding d) => !echt && (_ding.isEmpty ? d.klang == klang && (d.tonhoehe - tonhoehe).abs() < 0.02 : d.id == _ding);
}

enum BandraetselPhase { zuordnen, frage, geschafft }

/// Regeln am Tisch des Geräuschemachers: Auf dem Band donnert es, Pferde
/// kommen, eine Tür fällt zu. Auf dem Tisch liegen ein Blech, zwei
/// Kokosnüsse und ein Schuh. Wer jedes Geräusch nachmachen kann, weiß, dass
/// niemand dort war.
class GeraeuscheSpiel extends ChangeNotifier {
  GeraeuscheSpiel(this.szene) {
    band = [for (final (i, b) in szene.liste('band').indexed) Bandstelle(i, b)];
    dinge = [for (final d in szene.liste('dinge')) Klangding(d)];
    frage = SchlussFrage(szene);
  }

  final Map<String, Object?> szene;
  late final List<Bandstelle> band;
  late final List<Klangding> dinge;
  late final SchlussFrage frage;

  /// Kennung für „Das ist echt“.
  static const echt = '*echt';

  BandraetselPhase phase = BandraetselPhase.zuordnen;

  /// Bandstelle → Ding oder [echt].
  final Map<int, String> gelegt = {};

  /// Stellen, die nach dem Vergleich feststehen.
  final Set<int> fest = {};
  int fehler = 0, tipps = 0;
  int stelle = 0;

  /// Manche Bänder enthalten auch Echtes; nur dann gibt es das Kärtchen dafür.
  bool get mitEcht => band.any((b) => b.echt) || szene.ja('echt');

  Klangding? ding(String id) => dinge.where((d) => d.id == id).firstOrNull;
  bool vergeben(String id) => id != echt && gelegt.containsValue(id);
  bool get voll => band.every((b) => gelegt.containsKey(b.nr));

  void gehe(int i) {
    stelle = i.clamp(0, band.length - 1);
    notifyListeners();
  }

  /// Legt [id] an die Stelle [i]. Lag es woanders, wandert es.
  void lege(int i, String id) {
    if (phase != BandraetselPhase.zuordnen || fest.contains(i)) return;
    if (id != echt) {
      final alt = gelegt.entries.where((e) => e.value == id).map((e) => e.key).firstOrNull;
      if (alt != null && fest.contains(alt)) return;
      gelegt.removeWhere((_, v) => v == id);
    }
    gelegt[i] = id;
    stelle = i;
    notifyListeners();
  }

  void nimm(int i) {
    if (fest.contains(i)) return;
    gelegt.remove(i);
    notifyListeners();
  }

  bool stimmt(int i) {
    final b = band[i], id = gelegt[i];
    if (id == null) return false;
    if (id == echt) return b.echt;
    final d = ding(id);
    return d != null && b.passt(d);
  }

  /// Vergleicht alles mit dem Band. Was passt, steht fest, der Rest kommt zurück auf den Tisch. Liefert die falschen Stellen.
  List<int> vergleiche() {
    final falsch = <int>[];
    for (final b in band) {
      if (!gelegt.containsKey(b.nr)) continue;
      stimmt(b.nr) ? fest.add(b.nr) : falsch.add(b.nr);
    }
    fehler += falsch.isEmpty ? 0 : 1;
    if (fest.length == band.length) phase = frage.gestellt ? BandraetselPhase.frage : BandraetselPhase.geschafft;
    notifyListeners();
    return falsch;
  }

  void raeume(List<int> stellen) {
    for (final i in stellen) {
      if (!fest.contains(i)) gelegt.remove(i);
    }
    if (stellen.isNotEmpty) stelle = stellen.first;
    notifyListeners();
  }

  bool schliesse() {
    final gut = frage.lege();
    if (gut) phase = BandraetselPhase.geschafft;
    notifyListeners();
    return gut;
  }

  void waehle(int i) {
    frage.waehle(i);
    notifyListeners();
  }

  void blaettere(int um) {
    frage.blaettere(um);
    notifyListeners();
  }

  /// Legt eine Stelle richtig hin.
  void tipp() {
    tipps++;
    if (phase == BandraetselPhase.frage) {
      frage.tipp();
    } else {
      final offen = band.where((b) => !fest.contains(b.nr) && !stimmt(b.nr)).firstOrNull;
      if (offen != null) {
        final d = offen.echt ? echt : dinge.where(offen.passt).map((d) => d.id).firstOrNull;
        if (d != null) {
          lege(offen.nr, d);
          fest.add(offen.nr);
          if (fest.length == band.length) phase = frage.gestellt ? BandraetselPhase.frage : BandraetselPhase.geschafft;
        }
      }
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final alle = tipps + frage.fehler + fehler;
    return HandgriffErgebnis(
      geschafft: phase == BandraetselPhase.geschafft,
      guete: phase != BandraetselPhase.geschafft ? 0 : (alle == 0 ? 3 : (alle < 3 ? 2 : 1)),
      gefunden: {if (phase == BandraetselPhase.geschafft && szene.text('id').isNotEmpty) szene.text('id')},
    );
  }
}
