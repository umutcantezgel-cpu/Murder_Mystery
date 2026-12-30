import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../maschine_spiel.dart';
import 'abfahrt.dart';
import 'aufzug.dart';
import 'bandgeraet.dart';
import 'bechertablett.dart';
import 'bogentuer.dart';
import 'eisrohr.dart';
import 'erstehilfe.dart';
import 'feuerklappe.dart';
import 'grosserhahn.dart';
import 'handtuchschwan.dart';
import 'kaminfeuer.dart';
import 'kerzenprobe.dart';
import 'kistenstapel.dart';
import 'knopfnaht.dart';
import 'marmortisch.dart';
import 'neonschild.dart';
import 'nikolausmuetze.dart';
import 'rasierspiegel.dart';
import 'notstrom.dart';
import 'ritterhelm.dart';
import 'rohrkiste.dart';
import 'schokoboden.dart';
import 'schuhreihe.dart';
import 'seilbahn.dart';
import 'stift.dart';
import 'sturmlaken.dart';
import 'uhrwerk.dart';
import 'waechteruhr.dart';
import 'zettelriss.dart';
import 'maskentisch.dart';
import 'zuckerrose.dart';
import 'zweiplaene.dart';

/// Ein Teil, das man anfassen kann: wo der Griff sitzt, wohin er sich schieben lässt und wie nah man heranmuss.
class Maschinenteil {
  const Maschinenteil(this.ort, {this.weg = Offset.zero, this.griff = 5.5, this.naehe = 7, this.flecken = const []});

  final Offset ort, weg;

  /// Wie nah man zum Anfassen heranmuss, und wie genau man beim Ablegen treffen muss.
  final double griff, naehe;

  /// Was beim Wischen wegmuss, in Einheiten der Maschine.
  final List<Offset> flecken;
}

/// Was sich an der Maschine gerade bewegt, unabhängig von den Regeln.
class Maschinenlage {
  double t = 0;
  bool ruhig = false;

  /// Winkel von Hahn und Kurbel, wie die Hand sie gedreht hat.
  final winkel = <String, double>{}, wackelt = <String, double>{};

  /// Wie weit das Glockenseil gerade unten ist, und wie lange der letzte Schlag her ist.
  double seil = 0, schlag = 99, antwort = 99, runde = 99, stoss = 99;

  /// Wo die Taschenlampe hinleuchtet, in Einheiten der Szene.
  Offset lampe = Offset.zero;

  /// Wie weit ein getragenes Stück von seinem Ausgangsplatz weg ist, und welches gerade in der Hand liegt.
  final frei = <String, Offset>{};
  String? hand;
  LookDef? wer;

  /// Wer sonst noch zu sehen ist, der Reihe nach.
  List<LookDef> gaeste = const [];
}

/// Eine Maschine, von vorn gesehen. Die Teile sitzen hochkant woanders als quer.
abstract class Maschinenbild {
  Maschinenbild(Rect frei, this.g, Size hochkant, Size quer) : hoch = frei.height > frei.width {
    final s = hoch ? hochkant : quer, unten = hoch ? frei.bottom : g.height - 3;
    m = math.min(frei.width / s.width, (unten - frei.top) / s.height);
    ecke = Offset(frei.center.dx - s.width * m / 2, frei.top + math.max(0, (unten - frei.top - s.height * m) * (hoch ? 0.35 : 0)));
  }

  static Maschinenbild von(String was, Rect frei, Size g) => switch (was) {
    'seilbahn' => Seilbahn(frei, g),
    'aufzug' => Aufzug(frei, g),
    'uhrwerk' => Uhrwerk(frei, g),
    'kaminfeuer' => Kaminfeuer(frei, g),
    'abfahrt' => Abfahrt(frei, g),
    'bandgeraet' => Bandgeraet(frei, g),
    'bogentuer' => Bogentuer(frei, g),
    'ritterhelm' => Ritterhelm(frei, g),
    'handtuchschwan' => Handtuchschwan(frei, g),
    'bechertablett' => Bechertablett(frei, g),
    'kistenstapel' => Kistenstapel(frei, g),
    'sturmlaken' => Sturmlaken(frei, g),
    'erstehilfe' => ErsteHilfe(frei, g),
    'neonschild' => Neonschild(frei, g),
    'maskentisch' => Maskentisch(frei, g),
    'kerzenprobe' => Kerzenprobe(frei, g),
    'zuckerrose' => Zuckerrose(frei, g),
    'marmortisch' => Marmortisch(frei, g),
    'nikolausmuetze' => Nikolausmuetze(frei, g),
    'rasierspiegel' => Rasierspiegel(frei, g),
    'waechteruhr' => Waechteruhr(frei, g),
    'schokoboden' => Schokoboden(frei, g),
    'grosserhahn' => GrosserHahn(frei, g),
    'feuerklappe' => Feuerklappe(frei, g),
    'kesselbauch' => Kesselbauch(frei, g),
    'eisrohr' => Eisrohr(frei, g),
    'schuhreihe' => Schuhreihe(frei, g),
    'rohrkiste' => Rohrkiste(frei, g),
    'zweiplaene' => Zweiplaene(frei, g),
    'zettelriss' => Zettelriss(frei, g),
    'knopfnaht' => Knopfnaht(frei, g),
    _ => Notstrom(frei, g),
  };

  final Size g;
  final bool hoch;
  late final double m;
  late final Offset ecke;

  Map<String, Maschinenteil> get teile;

  /// Ein Lied für die Hände: Bei jedem Handgriff klingt der nächste Takt (Tonhöhen, je Schlag eine).
  List<List<int>> get lied => const [];

  /// Klänge: eine Umdrehung, und was die ganze Zeit zu hören ist.
  String get rundenklang => 'rasten';
  Map<String, ({double laut, double tonhoehe})> dauer(MaschinenSpiel s) => const {};

  /// Wo der Griff von [teil] gerade ist.
  Offset ort(String teil, double wert) => ecke + (teile[teil]!.ort + teile[teil]!.weg * wert) * m;

  /// Wo [teil] gerade liegt, in Einheiten der Maschine: an seinem Platz, unterwegs oder am Ziel.
  Offset wo(String teil, MaschinenSpiel s, Maschinenlage l) => teile[teil]!.ort + (l.frei[teil] ?? teile[teil]!.weg * s.wert(teil));

  /// Ein Werkzeug, das für ein anderes Teil steht: Wer den Pinsel nimmt, meint die Platte.
  Map<String, String> get statt => const {};

  /// Gibt es [teil] schon oder noch?
  bool da(String teil, MaschinenSpiel s) => true;

  /// Ist mit [teil] schon alles getan? Beim Warten und Drücken bleibt der Wert kurz vor eins stehen, darum zählt auch der Stand.
  static bool getan(String teil, MaschinenSpiel s) => s.wert(teil) >= 1 || s.schritte.take(s.stand).any((x) => x.teile.contains(teil));

  /// Wie es klingt, wenn [teil] sitzt oder darauf geklopft wird, und wie weit der Lappen reicht.
  String klang(String teil) => 'stufe';
  double get lappen => 5;

  /// Wie es klingt, wenn man über [teil] fährt.
  String wischklang(String teil) => 'hand_pinsel';

  /// Wie es klingt, wenn [teil] noch nicht dran ist.
  String antwort(String teil) => 'ruettel';

  /// Der Ton von [teil], wenn es zu keinem Schritt gehört und man trotzdem daran klopft.
  int? rohrton(String teil) => null;

  /// Alles, was sich nicht bewegt. Gezeichnet in m, der Nullpunkt ist die Ecke; die Fläche reicht darüber hinaus.
  void hinten(Canvas c, Rect alles);

  /// Alles, was sich bewegt.
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l);

  /// Licht und Dunkel über allem, in Einheiten der Szene.
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {}

  /// Gibt Bilder frei, die das Bild sich gemerkt hat.
  void dispose() {}

  Rect get alles => Rect.fromLTWH(-ecke.dx / m, -ecke.dy / m, g.width / m, g.height / m);
}

/// Ein Hebel in einem Schlitz, der Griff ist bei [griff].
void maleHebel(Canvas c, Offset von, Offset bis, Offset griff, Color knauf) {
  final s = Stift(c, 5), d = (bis - von).distance, w = (bis - von).direction;
  s
    ..koerper(gedreht(eckPfad(Offset(d / 2, 0), d + 5, 3.4, 1.7), w, von), const Color(0xFF4A4C50), h: 0.2)
    ..koerper(gedreht(eckPfad(Offset(d / 2, 0), d + 2.6, 1.5, 0.7), w, von), const Color(0xFF0E0E10), h: 0);
  final n = Offset(-math.sin(w), math.cos(w));
  for (var i = 0; i <= 6; i++) {
    final o = Offset.lerp(von, bis, i / 6)!;
    s.strich(o + n * 2.3, o + n * (i % 3 == 0 ? 3.6 : 3), const Color(0xAAE8E2D0), 0.22);
  }
  s
    ..metall(gedreht(eckPfad(Offset.zero, 2.2, 5.4, 0.6), w, griff), const Color(0xFF9EA3A6), h: 0.6)
    ..koerper(kreisPfad(griff - const Offset(0.2, 0.6), 3), knauf, h: 1.2, glanz: 0.5, tief: 0.45)
    ..kreis(griff - const Offset(1.2, 1.7), 0.75, const Color(0x88FFFFFF));
}

/// Eine Handkurbel auf ihrer Welle.
void maleKurbel(Canvas c, Offset achse, double winkel, double arm, {Color griff = const Color(0xFF7A4A24)}) {
  final s = Stift(c, 6), o = achse + Offset(math.cos(winkel), math.sin(winkel)) * arm;
  s
    ..metall(gedreht(eckPfad(Offset(arm / 2, 0), arm + 3, 2.4, 1.2), winkel, achse), const Color(0xFF8F9497), h: 1.1)
    ..metall(kreisPfad(achse, 2.5), const Color(0xFFA9AEB0), h: 0.4)
    ..kreis(achse, 0.9, const Color(0xFF3A3C3E))
    ..koerper(kreisPfad(o, 2.7), griff, h: 1.5, glanz: 0.45, tief: 0.4)
    ..kreis(o - const Offset(0.8, 0.9), 0.7, const Color(0x77FFFFFF));
}

/// Ziegel oder Putz im Keller.
void maleKellerwand(Canvas c, Rect r, int samen, {Color farbe = const Color(0xFF6B655C)}) {
  final s = Stift(c, samen), z = s.z;
  c.drawRect(r, Paint()..color = ton(farbe, -0.35));
  for (var y = r.top - 2, i = 0; y < r.bottom + 4; y += 4.6, i++) {
    for (var x = r.left - (i.isEven ? 0 : 4.6); x < r.right + 9; x += 9.2) {
      s.koerper(eckPfad(Offset(x + 4.6, y + 2.3), 8.8, 4.2, 0.5), misch(farbe, ton(farbe, -0.18), z.naechste()), h: 0, glanz: 0.1, tief: 0.16, kante: 0.12);
    }
  }
}

/// Ein Wölkchen aus dem Auspuff, [u] ist null bis eins.
void maleWoelkchen(Canvas c, Offset o, double u, {Color farbe = const Color(0xFFD8D4CC)}) {
  if (u <= 0 || u >= 1) return;
  for (var i = 0; i < 4; i++) {
    final q = o + Offset(3 * u * math.sin(i * 2.1) + 2 * u, -12 * u - i * 1.1), r = 1.2 + 4.2 * u;
    c.drawCircle(q, r, Paint()..shader = ui.Gradient.radial(q, r, [farbe.withValues(alpha: 0.5 * (1 - u)), farbe.withValues(alpha: 0)]));
  }
}
