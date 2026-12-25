import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Jemand, der in der Kette steht: wer es ist, wo er stehen will und was er sagt, wenn er falsch steht.
class Kettenglied {
  Kettenglied(Map<String, Object?> d)
    : id = d.text('id'),
      name = d.text('name'),
      wunsch = d.text('wunsch'),
      text = d.text('text'),
      falsch = d.text('falsch'),
      figur = d.text('figur'),
      gruppe = d.ja('gruppe');

  final String id, name, wunsch, text, falsch;

  /// Nur im Schacht: welche Schachfigur es ist.
  final String figur;

  /// Nicht einer, sondern ein paar Stuhlreihen voll.
  final bool gruppe;
}

/// Leute stehen durcheinander an einem Kabel. Jeder sagt, neben wem er stehen will, dann stellt man sie um, und beim Anpacken
/// greift einer nach dem anderen zu, bis zum ersten, der falsch steht. In der Szene stehen sie schon richtig, gemischt wird hier.
class KettenSpiel extends ChangeNotifier {
  KettenSpiel(this.szene) {
    glieder = [for (final d in szene.liste('leute')) Kettenglied(d)];
    folge = mischeFest(glieder.length, '${szene.text('id')} kette');
    // Am Anfang steht niemand richtig.
    final n = glieder.length;
    for (var i = 0; i < n && n > 1; i++) {
      if (folge[i] != i) continue;
      final k = (i + 1) % n;
      folge[i] = folge[k];
      folge[k] = i;
    }
  }

  final Map<String, Object?> szene;
  late final List<Kettenglied> glieder;

  /// Wer an welchem Platz steht.
  late final List<int> folge;

  /// Wen man schon gefragt hat.
  final gefragt = <int>{};

  /// So viele haben fest zugepackt. Sie stehen richtig und lassen nicht mehr los.
  int fest = 0;

  /// Sekunden, seit das Kabel angehoben wird, sonst nichts.
  double? _hebt;
  bool get hebt => _hebt != null;

  /// Der Platz, an dem es zuletzt gerissen ist, und wie lange das her ist.
  int? stolper;
  double seitStolper = 9;

  int? gezeigt;
  int fehler = 0, tipps = 0;
  bool geschafft = false, bewegt = false;
  double vorbei = 0;

  /// So lange braucht jeder, bis er zupackt, und so lange dauert der Schluss.
  static const takt = 0.42, schluss = 2.6;
  bool get fertig => geschafft && vorbei >= schluss;

  int? _hand, _platz;

  /// Die Ordnung, wie man sie gerade sieht: Für den in der Hand machen die anderen schon Platz.
  List<int> get sicht => switch ((_hand, _platz)) {
    (final h?, final p?) => [...folge]
      ..remove(h)
      ..insert(p, h),
    _ => folge,
  };

  /// Wie fest der an [platz] zupackt, von null bis eins.
  double griff(int platz) {
    if (platz < fest || geschafft) return 1;
    final t = _hebt;
    if (t == null) return platz == stolper && seitStolper < 0.5 ? 1 - seitStolper * 2 : 0;
    return ((t - (platz - fest) * takt) / (takt * 0.7)).clamp(0.0, 1.0);
  }

  bool beweglich(int glied) => !geschafft && !hebt && folge.indexOf(glied) >= fest;

  void frage(int glied) {
    gefragt.add(glied);
    notifyListeners();
  }

  /// [glied] schwebt über [platz]. Wahr, wenn die anderen dafür rücken. Wer schon zugepackt hat, bleibt stehen.
  bool halte(int glied, int platz) {
    final p = platz.clamp(fest, folge.length - 1);
    if (!beweglich(glied) || _hand == glied && _platz == p) return false;
    _hand = glied;
    _platz = p;
    notifyListeners();
    return true;
  }

  /// Losgelassen. Wahr, wenn sich die Ordnung geändert hat.
  bool stelle() {
    final h = _hand, p = _platz;
    _hand = _platz = null;
    if (h == null || p == null || folge[p] == h) return false;
    folge
      ..remove(h)
      ..insert(p, h);
    bewegt = true;
    stolper = null;
    if (gezeigt == h && folge[h] == h) gezeigt = null;
    notifyListeners();
    return true;
  }

  void lasse() {
    _hand = _platz = null;
    notifyListeners();
  }

  void packtAn() {
    if (geschafft || hebt) return;
    _hebt = 0;
    stolper = null;
    notifyListeners();
  }

  /// Zeigt, wer als Nächstes an seinen Platz muss, und liefert ihn. Stehen alle richtig, kommt nichts.
  int? tipp() {
    tipps++;
    gezeigt = [for (var i = 0; i < folge.length; i++) if (folge[i] != i) i].firstOrNull;
    notifyListeners();
    return gezeigt;
  }

  void schritt(double dt) {
    if (seitStolper < 9) seitStolper += dt;
    if (geschafft) {
      if (!fertig) {
        vorbei += dt;
        notifyListeners();
      }
      return;
    }
    if (_hebt case final t?) {
      final neu = t + dt, platz = fest + neu ~/ takt;
      _hebt = neu;
      // Der Erste, der falsch steht, bekommt es nicht zu fassen.
      for (var i = fest; i < math.min(platz + 1, folge.length); i++) {
        if (folge[i] == i || neu < (i - fest) * takt + takt * 0.7) continue;
        fest = i;
        stolper = i;
        seitStolper = 0;
        fehler++;
        _hebt = null;
        break;
      }
      if (_hebt != null && platz >= folge.length) {
        fest = folge.length;
        _hebt = null;
        geschafft = true;
        gezeigt = null;
      }
      notifyListeners();
    }
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps * 2 + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 4 ? 2 : 1));
  }
}
