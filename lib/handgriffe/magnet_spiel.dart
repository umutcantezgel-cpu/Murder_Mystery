import 'dart:math' as math;
import 'dart:ui';

import 'handgriff.dart';

/// Etwas, das im Wasser liegt oder hängt. [schwer] von 1 (Löffel) bis 3 (Glocke).
class MagnetFund {
  MagnetFund(Map<String, Object?> d)
    : id = d.text('id'),
      was = d.text('was'),
      text = d.text('text'),
      farbe = d.text('farbe'),
      ort = Offset(d.zahl('x', 50).clamp(4, 96).toDouble(), d.zahl('tief', 92).clamp(20, 96).toDouble()),
      gross = d.zahl('gross', 1).toDouble(),
      schwer = d.zahl('schwer', 1).clamp(1, 3).toDouble(),
      muss = d.ja('muss');

  final String id, was, text, farbe;
  final Offset ort;
  final double gross, schwer;

  /// Erst wenn alles oben ist, was sein muss, ist die Aufgabe gelöst.
  final bool muss;
}

enum MagnetEreignis { haftet, faellt, oben }

/// Ein Magnet an der Leine: Er folgt dem Finger, pendelt nach und hält, was er
/// fasst, solange man langsam zieht. Alle Orte in Hundertsteln der Breite und
/// der Wassertiefe; null ist die Oberfläche.
class MagnetSpiel {
  MagnetSpiel(Map<String, Object?> szene) : funde = [for (final f in szene.liste('funde')) MagnetFund(f)] {
    orte = [for (final f in funde) f.ort];
  }

  final List<MagnetFund> funde;

  /// Wo jeder Fund gerade liegt; was fällt, bleibt liegen, wo es landet.
  late final List<Offset> orte;
  final List<int> geangelt = [];

  Offset magnet = const Offset(50, 8), ziel = const Offset(50, 8);
  Offset tempo = Offset.zero;

  /// Auslenkung der Leine (Bogenmaß) und ihre Geschwindigkeit.
  double winkel = 0, _schwung = 0;
  int? haengt;

  /// Wie straff die Leine ist, 0 bis 1. Über 1 fällt der Fund ab.
  double zug = 0;
  double _zuviel = 0, _pause = 0;

  static const reichweite = 5.2, oben = 5.0, boden = 97.0;

  int get noetig => funde.where((f) => f.muss).length;
  int get davonOben => geangelt.where((i) => funde[i].muss).length;
  bool get fertig => davonOben == noetig;

  /// So schnell (Hundertstel Tiefe je Sekunde) darf es mit dem Fund nach oben gehen.
  static double hoechstens(double schwer) => 78 / (0.45 + 0.75 * schwer);

  /// Wo der Magnet wirklich hängt, samt Pendel. [form] ist Breite durch Tiefe.
  Offset spitze(double form) => magnet + Offset(math.sin(winkel) * magnet.dy / form, 0);

  /// Ein Schritt. [form] ist das Verhältnis von Breite zu Tiefe des Wassers.
  MagnetEreignis? schritt(double dt, {double form = 1, bool pendeln = true}) {
    if (dt <= 0) return null;
    if (_pause > 0) _pause -= dt;
    final weg = ziel - magnet, k = 1 - math.exp(-dt * 9);
    // Hinunter sinkt er von selbst nur so schnell, wie Eisen sinkt.
    final v = Offset((weg.dx * k / dt).clamp(-150, 150), (weg.dy * k / dt).clamp(-190, 120));
    final vorher = tempo;
    magnet = Offset((magnet.dx + v.dx * dt).clamp(2, 98), (magnet.dy + v.dy * dt).clamp(1, boden));
    tempo = Offset.lerp(tempo, v, 1 - math.exp(-dt * 14))!;
    if (pendeln) {
      final a = (tempo.dx - vorher.dx) / dt, lang = 18 + magnet.dy;
      _schwung += (-winkel * 620 / lang - a * 0.012 / math.sqrt(lang) * 2 - _schwung * 2.6) * dt;
      winkel = (winkel + _schwung * dt).clamp(-0.42, 0.42);
    } else {
      winkel = _schwung = 0;
    }
    final hier = spitze(form), h = haengt;
    if (h != null) {
      orte[h] = hier.translate(0, 3);
      final hoch = math.max(0.0, -tempo.dy), quer = tempo.dx.abs() * 0.25;
      final soll = (hoch + quer) / hoechstens(funde[h].schwer);
      zug += (soll - zug) * (1 - math.exp(-dt * 10));
      _zuviel = zug > 1 ? _zuviel + dt : 0;
      if (_zuviel > 0.12) {
        _loesen();
        return MagnetEreignis.faellt;
      }
      if (magnet.dy <= oben) {
        geangelt.add(h);
        haengt = null;
        zug = 0;
        return MagnetEreignis.oben;
      }
      return null;
    }
    zug = math.max(0, zug - dt * 3);
    // Was abgefallen ist, sinkt wieder auf den Grund.
    for (var i = 0; i < orte.length; i++) {
      final o = orte[i], tief = funde[i].ort.dy;
      if (!geangelt.contains(i) && o.dy < tief) orte[i] = Offset(o.dx, math.min(tief, o.dy + 46 * dt));
    }
    if (_pause > 0) return null;
    for (var i = 0; i < orte.length; i++) {
      if (geangelt.contains(i)) continue;
      final d = orte[i] - hier;
      if (Offset(d.dx * form, d.dy).distance > reichweite) continue;
      haengt = i;
      _zuviel = 0;
      return MagnetEreignis.haftet;
    }
    return null;
  }

  void _loesen() {
    haengt = null;
    _zuviel = zug = 0;
    _pause = 0.7;
  }

  /// Sinkt gerade noch etwas zurück auf den Grund?
  bool get orteBewegt => haengt != null || [for (var i = 0; i < orte.length; i++) !geangelt.contains(i) && orte[i].dy < funde[i].ort.dy].contains(true);

  /// Was als Nächstes geangelt werden sollte (für den Tipp).
  int? get naechster {
    for (final muss in const [true, false]) {
      for (var i = 0; i < funde.length; i++) {
        if (funde[i].muss == muss && !geangelt.contains(i)) return i;
      }
    }
    return null;
  }

  /// Hebt einen Fund ohne Umweg heraus (der letzte Tipp, Bedienung ohne Zeigen).
  void hebe(int i) {
    if (geangelt.contains(i)) return;
    if (haengt == i) haengt = null;
    geangelt.add(i);
  }

  List<int> get stand => [...geangelt];
  void uebernimm(Object? v) {
    if (v is! List || v.any((x) => x is! num)) return;
    final neu = {for (final x in v) (x as num).toInt()}.where((i) => i >= 0 && i < funde.length).toList();
    if (haengt != null && neu.contains(haengt)) haengt = null;
    geangelt
      ..clear()
      ..addAll(neu);
  }
}
