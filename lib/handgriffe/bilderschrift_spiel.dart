import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

enum Bilderereignis { frei, gefunden, geschafft }

/// Ein Zeichen in der Wand. [staub] eins heißt: nichts zu sehen.
class Wandzeichen {
  Wandzeichen(this.art, {required this.staub, required this.gesucht});

  final String art;
  final bool gesucht;
  double staub, seit = 0;
  bool gefunden = false;
  Rect ort = Rect.zero;
}

/// Eine Wand voller Bilderschrift, eine Lampe und ein Zeichen, das mehrmals vorkommt.
/// Man streicht mit der Lampe darüber, wischt Staub weg und tippt an, was man sucht.
class BilderschriftSpiel extends ChangeNotifier {
  BilderschriftSpiel(this.szene) {
    final wer = szene.text('gesucht');
    for (final w in szene.text('wand').split(' ').where((w) => w.isNotEmpty)) {
      final staubig = w.endsWith('*'), art = staubig ? w.substring(0, w.length - 1) : w;
      zeichen.add(Wandzeichen(art, staub: staubig ? 1 : 0, gesucht: art == wer));
    }
  }

  final Map<String, Object?> szene;
  final zeichen = <Wandzeichen>[];

  /// So weit reicht das Licht, in Zellen.
  static const reichweite = 1.75;

  double zelle = 8;
  Offset lampe = Offset.zero, ziel = Offset.zero;
  double vorbei = 0, zeigt = 0;
  int tipps = 0, daneben = 0;
  int? hilft;

  int get gesamt => zeichen.where((z) => z.gesucht).length;
  int get gefunden => zeichen.where((z) => z.gefunden).length;
  bool get geschafft => gefunden == gesamt;
  /// Am Schluss wird es an der ganzen Wand hell.
  double get hell => Curves.easeInOut.transform((vorbei / 1.6).clamp(0, 1));
  bool get fertig => geschafft && vorbei > 1.2;

  /// Verteilt die Zeichen in Reihen, so groß es eben geht.
  void stelleAuf(Rect frei) {
    var spalten = 1;
    zelle = 0;
    for (var n = 3; n <= zeichen.length; n++) {
      final z = math.min(frei.width / n, frei.height / (zeichen.length / n).ceil());
      if (z <= zelle) continue;
      zelle = z;
      spalten = n;
    }
    final reihen = (zeichen.length / spalten).ceil(), links = frei.center.dx - spalten * zelle / 2, oben = frei.center.dy - reihen * zelle / 2;
    for (final (i, z) in zeichen.indexed) {
      z.ort = Rect.fromLTWH(links + i % spalten * zelle, oben + i ~/ spalten * zelle, zelle, zelle);
    }
    if (lampe == Offset.zero) {
      lampe = ziel = Offset(links + zelle * 1.3, oben + zelle * 0.9);
    } else {
      lampe = ziel = Offset(lampe.dx.clamp(frei.left, frei.right), lampe.dy.clamp(frei.top, frei.bottom));
    }
  }

  void leuchte(Offset p) {
    ziel = p;
    hilft = null;
    notifyListeners();
  }

  /// Wie hell es bei [z] ist, null bis eins.
  double licht(Wandzeichen z) => geschafft ? 1 : (1.25 - (z.ort.center - lampe).distance / (zelle * reichweite)).clamp(0, 1);

  /// Mit dem Finger über die Wand wischen: [weg] weit bei [p].
  bool wische(Offset p, double weg) {
    var was = false;
    for (final z in zeichen) {
      if (z.staub > 0 && z.ort.inflate(zelle * 0.2).contains(p)) {
        z.staub = math.max(0, z.staub - weg / zelle * 0.3);
        was = true;
      }
    }
    if (was) notifyListeners();
    return was;
  }

  int? bei(Offset p) {
    final i = zeichen.indexWhere((z) => z.ort.contains(p));
    return i < 0 ? null : i;
  }

  /// Ein Zeichen antippen. Wahr, wenn es das gesuchte ist.
  bool tippeAn(int i) {
    final z = zeichen[i];
    if (z.staub > 0.35 || z.gefunden) return false;
    if (!z.gesucht) {
      daneben++;
      return false;
    }
    z
      ..gefunden = true
      ..seit = 0;
    hilft = null;
    notifyListeners();
    return true;
  }

  void tipp() {
    final i = zeichen.indexWhere((z) => z.gesucht && !z.gefunden);
    if (i < 0) return;
    tipps++;
    hilft = i;
    zeigt = 0;
    ziel = zeichen[i].ort.center + Offset(-zelle * 0.5, -zelle * 0.4);
    notifyListeners();
  }

  void schritt(double dt) {
    lampe += (ziel - lampe) * math.min(1, dt * (hilft == null ? 14 : 4));
    zeigt += dt;
    for (final z in zeichen) {
      z.seit += dt;
    }
    if (geschafft) vorbei += dt;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && daneben < 4
        ? 3
        : tipps < 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
