import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Etwas auf dem Bild, das man einkreisen kann.
class Handyding {
  Handyding(Map<String, Object?> j)
    : art = '${j['art']}',
      text = '${j['text'] ?? ''}',
      seltsam = j['seltsam'] == true,
      von = ((j['von'] as num?) ?? 0) / 100,
      bis = ((j['bis'] as num?) ?? 100) / 100;

  final String art, text;

  /// Das soll man finden, zu sehen ist es nur zwischen [von] und [bis].
  final bool seltsam;
  final double von, bis;

  /// Der Kreis darum, in Punkten des Bildes, und wann er gemalt wurde.
  List<Offset>? kreis;
  double um = 0, seit = 0;

  bool zeigt(double t) => t >= von - 0.004 && t <= bis + 0.004;

  /// Wie deutlich es gerade zu sehen ist, null bis eins, an den Rändern weich.
  double stark(double t) {
    if (!seltsam || t < von || t > bis) return 0;
    final rand = math.min(0.05, (bis - von) / 3);
    return math.min((t - von) / rand, bis >= 0.995 ? 1.0 : (bis - t) / rand).clamp(0.0, 1.0);
  }
}

enum Handyklang { regt, richtig, falsch, nichts, leer, gross, offen, schon, gefunden, fertig }

/// Ein bewegtes Foto auf einem Handy: zwei Sekunden vor und zurück, näher heran, und einkreisen, was seltsam ist.
///
/// Der Ausschnitt, auf den es ankommt, ist 100 mal 100 Punkte groß. Je nach Handy ist ringsum noch etwas mehr zu sehen.
class HandyfotoSpiel extends ChangeNotifier {
  HandyfotoSpiel(this.szene) {
    dinge = [for (final d in szene.liste('dinge')) Handyding(d)];
  }

  final Map<String, Object?> szene;
  late final List<Handyding> dinge;

  static const naehen = [1.0, 2.1, 4.0];

  /// So lange dauert das Bild, wenn es von selbst läuft.
  static const dauer = 2.6;

  /// Welcher Augenblick zu sehen ist, null bis eins.
  double zeit = 0;
  bool spielt = false;

  /// Vergrößerung und die Mitte des Ausschnitts, dazu, wohin beide wollen.
  double nah = 1, nahZiel = 1;
  Offset mitte = const Offset(50, 50), mitteZiel = const Offset(50, 50);

  /// So weit reicht das ganze Bild nach links, oben, rechts und unten.
  double links = 0, oben = 0, rechts = 100, unten = 100;

  int fehler = 0, tipps = 0, hilfe = 0;
  double seitGanz = 0, seitFalsch = 9;
  bool fertig = false;

  late final List<Handyding> gesucht = [for (final d in dinge) if (d.seltsam) d];
  int get gefunden => gesucht.where((d) => d.kreis != null).length;
  bool get geschafft => gefunden == gesucht.length;
  Handyding? get naechstes => gesucht.where((d) => d.kreis == null).firstOrNull;

  /// Wer hinten aus dem Durchgang kommt: wo die Füße sind und wie groß.
  static (Offset, double) gang(double t) {
    final a = (t / 0.5).clamp(0.0, 1.0), e = a * a * (3 - 2 * a);
    return (Offset(49.4 + 1.6 * e + 1.4 * t, 64 + 8.5 * e + 3 * t), 0.5 + 0.13 * e + 0.05 * t);
  }

  /// Wo etwas auf dem Bild ist und wie groß, von der Mitte bis zum Rand.
  static (Offset, double) ort(String art, double t) {
    final (f, m) = gang(t);
    return switch (art) {
      'tasche' => (f + Offset(13 + 1.6 * math.sin(t * 15), -16) * m, 9 * m),
      'glitzer' => (f + const Offset(-3.4, -31) * m, 8 * m),
      'gesicht' => (f + const Offset(0, -57) * m, 6.6 * m),
      'uhr' => (const Offset(15, 15), 7),
      'gemaelde' => (const Offset(85, 17), 9),
      'fenster' => (const Offset(31.5, 17.5), 6),
      'vorhang' => (const Offset(67.8, 60.4), 6.4),
      'teller' => (const Offset(50, 84.5), 7),
      'finger' => (Offset(35, 58 + 2.4 * math.sin(t * 19)), 6),
      'umschlag' => (const Offset(78, 73), 8.5),
      'daumen' => (Offset(102 - 5 * math.min(1, t * 2), 96), 13),
      _ => (const Offset(50, 50), 5),
    };
  }

  double get breit => rechts - links;
  double get hoch => unten - oben;

  Offset _halte(Offset o, double n) {
    final w = breit / n / 2, h = hoch / n / 2;
    return Offset(o.dx.clamp(links + w, math.max(links + w, rechts - w)), o.dy.clamp(oben + h, math.max(oben + h, unten - h)));
  }

  /// Näher heran oder weiter weg, und zwar so, dass [an] bleibt, wo es ist.
  void zoome(double faktor, Offset an, {bool sofort = false}) {
    final n = (nahZiel * faktor).clamp(1.0, naehen.last), k = nahZiel / n;
    nahZiel = n;
    mitteZiel = _halte(an + (mitteZiel - an) * k, n);
    if (sofort) {
      nah = nahZiel;
      mitte = mitteZiel;
    }
    notifyListeners();
  }

  /// Eine Stufe näher heran oder weiter weg, für die Knöpfe mit den Lupen.
  void stufe({required bool naeher}) {
    final n = naeher ? naehen.where((n) => n > nahZiel + 0.05).firstOrNull ?? naehen.last : naehen.lastWhere((n) => n < nahZiel - 0.05, orElse: () => 1);
    zoome(n / nahZiel, mitteZiel);
  }

  void schiebe(Offset um, {bool sofort = true}) {
    mitteZiel = _halte(mitteZiel + um, nahZiel);
    if (sofort) mitte = mitteZiel;
    notifyListeners();
  }

  /// Angetippt: eine Stufe näher an diese Stelle, von ganz nah wieder ganz weg.
  void tippe(Offset p) {
    final n = naehen.where((n) => n > nahZiel + 0.05).firstOrNull;
    // Ganz nah dran und am Rand getippt: Dorthin rutscht der Ausschnitt.
    if (n == null && ((p.dx - mitteZiel.dx).abs() > breit / nahZiel * 0.24 || (p.dy - mitteZiel.dy).abs() > hoch / nahZiel * 0.24)) {
      mitteZiel = _halte(p, nahZiel);
    } else {
      nahZiel = n ?? 1;
      mitteZiel = _halte(p, nahZiel);
    }
    notifyListeners();
  }

  void spule(double t, void Function(Handyklang, Handyding?)? hoere) {
    final n = t.clamp(0.0, 1.0);
    for (final d in gesucht) {
      if (d.von > 0.01 && ((zeit < d.von) != (n < d.von)) && d.kreis == null) hoere?.call(Handyklang.regt, d);
    }
    zeit = n;
    notifyListeners();
  }

  void spiele() {
    if (zeit > 0.97) zeit = 0;
    spielt = true;
    notifyListeners();
  }

  /// Ein Kreis um [p], für alle, die keinen Finger haben.
  static List<Offset> ring(Offset p, double r) => [for (var i = 0; i <= 26; i++) p + Offset.fromDirection(-1.2 + i / 26 * 6.6, r * (1 + 0.03 * math.sin(i * 1.7)))];

  /// Was in dem Kreis liegt, den jemand gemalt hat.
  (Handyklang, Handyding?) kreise(List<Offset> pfad) {
    if (geschafft || pfad.length < 5) return (Handyklang.offen, null);
    var c = Offset.zero;
    for (final p in pfad) {
      c += p / pfad.length.toDouble();
    }
    var r = 0.0, um = 0.0;
    for (final (i, p) in pfad.indexed) {
      r += (p - c).distance / pfad.length;
      if (i == 0) continue;
      final w = (p - c).direction - (pfad[i - 1] - c).direction;
      um += w > math.pi ? w - 2 * math.pi : (w < -math.pi ? w + 2 * math.pi : w);
    }
    if (um.abs() < 4.3) return (Handyklang.offen, null);
    Handyding? nah;
    var d = double.infinity, drin = 0;
    for (final x in dinge) {
      final (o, g) = ort(x.art, zeit);
      final q = (o - c).distance;
      if (q < r) drin++;
      // Der Kreis darf größer sein als das Ding, aber nicht so groß, dass alles Mögliche hineinpasst.
      if (q > math.max(r * 0.95, g * 0.8) || r > g * 2.1 + 1.5 || r < g * 0.2) continue;
      final wert = q / g + (x.kreis != null ? 0.6 : 0);
      if (wert < d) {
        d = wert;
        nah = x;
      }
    }
    final x = nah;
    if (x == null) {
      seitFalsch = 0;
      notifyListeners();
      return (drin > 0 ? Handyklang.gross : Handyklang.leer, null);
    }
    if (x.kreis != null) return (Handyklang.schon, x);
    if (!x.seltsam || !x.zeigt(zeit)) {
      fehler++;
      seitFalsch = 0;
      notifyListeners();
      return (x.seltsam ? Handyklang.nichts : Handyklang.falsch, x);
    }
    return (_finde(x, pfad), x);
  }

  Handyklang _finde(Handyding x, List<Offset> pfad) {
    final (o, _) = ort(x.art, zeit);
    // Der Kreis wandert mit, wenn sich das Ding bewegt.
    x
      ..kreis = [for (final p in pfad) p - o]
      ..um = zeit
      ..seit = 0;
    hilfe = 0;
    if (geschafft) {
      spielt = false;
      seitGanz = 0;
    }
    notifyListeners();
    return geschafft ? Handyklang.gefunden : Handyklang.richtig;
  }

  /// Erst der Augenblick, dann die Stelle, zuletzt der Kreis selbst.
  (Handyklang?, Handyding?) tipp() {
    final x = naechstes;
    if (x == null) return (null, null);
    tipps++;
    hilfe++;
    spielt = false;
    if (hilfe == 2) {
      zeit = x.bis >= 0.995 ? math.max(x.von + 0.2, 0.6) : (x.von + x.bis) / 2;
      final (o, _) = ort(x.art, zeit);
      nahZiel = 1;
      mitteZiel = _halte(o, 1);
    }
    if (hilfe >= 3) {
      zeit = x.bis >= 0.995 ? math.max(x.von + 0.2, 0.6) : (x.von + x.bis) / 2;
      final (o, g) = ort(x.art, zeit);
      return (_finde(x, ring(o, g * 1.25)), x);
    }
    notifyListeners();
    return (null, x);
  }

  /// Wahr, solange sich etwas bewegt.
  bool schritt(double dt, void Function(Handyklang, Handyding?) hoere) {
    var lebt = false;
    if (spielt) {
      spule(zeit + dt / dauer, hoere);
      if (zeit >= 1) spielt = false;
      lebt = true;
    }
    if ((nah - nahZiel).abs() > 0.002 || (mitte - mitteZiel).distance > 0.02) {
      final k = 1 - math.exp(-dt * 11);
      nah += (nahZiel - nah) * k;
      mitte += (mitteZiel - mitte) * k;
      lebt = true;
    } else {
      nah = nahZiel;
      mitte = mitteZiel;
    }
    for (final d in dinge) {
      if (d.kreis != null && d.seit < 2) {
        d.seit += dt;
        lebt = true;
      }
    }
    if (seitFalsch < 1) {
      seitFalsch += dt;
      lebt = true;
    }
    if (hilfe > 0) lebt = true;
    if (geschafft && !fertig) {
      seitGanz += dt;
      lebt = true;
      if (seitGanz > 1.7) {
        fertig = true;
        hoere(Handyklang.fertig, null);
      }
    }
    if (lebt) notifyListeners();
    return lebt;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));
}
