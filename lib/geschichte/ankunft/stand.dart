import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../l10n/lookup.dart';
import 'pinsel.dart' show merkeSchirm;

/// Was die Hand in einem Augenblick zu tun hat.
enum Griff {
  /// Ein paarmal tippen oder die Taste drücken: bitten, niesen, klopfen.
  tippen,

  /// Gedrückt halten: gehen, fahren, warten. Ein Druck auf den Knopf läuft von selbst durch.
  halten,

  /// Über das Bild wischen: Scheiben, Hüte, Sand.
  wischen,

  /// In eine Richtung ziehen: Türen, Kannen, Decken. Es folgt Finger oder Maus, auch wieder zurück.
  ziehen,

  /// Im richtigen Moment drücken: rudern, zuhören, einen Hut gerade rücken.
  treffen,
}

class Tat {
  /// [mal] Drücke, dazwischen mindestens [pause] Sekunden, damit jeder zu sehen ist.
  const Tat.tippen(this.text, this.icon, {this.mal = 3, this.pause = 0.55, this.ab = 0, this.klang}) : griff = Griff.tippen, dauer = 0, hin = null, richtung = AxisDirection.right, weg = 0, takt = 0;

  /// Braucht gehalten [dauer] Sekunden.
  const Tat.halten(this.text, this.icon, {required this.dauer, this.ab = 0, this.klang}) : griff = Griff.halten, mal = 1, pause = 0, hin = null, richtung = AxisDirection.right, weg = 0, takt = 0;

  /// Vom Knopf aus wischt die Hand in [mal] Zügen, sonst folgt sie Maus oder Finger. [hin] ist die Fläche dafür (Anteile
  /// des Bilds).
  const Tat.wischen(this.text, this.icon, {this.mal = 3, this.hin = const Rect.fromLTRB(0.2, 0.15, 0.8, 0.6), this.ab = 0, this.klang}) : griff = Griff.wischen, dauer = 0, pause = 0, richtung = AxisDirection.right, weg = 0, takt = 0;

  /// Zieht nach [richtung] (rechts, links, hoch oder runter), und zwar [weg] mal die kürzere Seite des Bilds weit. Vom Knopf
  /// aus läuft es in [dauer] Sekunden von selbst.
  const Tat.ziehen(this.text, this.icon, {this.richtung = AxisDirection.right, this.weg = 0.55, this.dauer = 1.6, this.ab = 0, this.klang}) : griff = Griff.ziehen, mal = 1, pause = 0, hin = null, takt = 0;

  /// Braucht [mal] Treffer. Alle [takt] Sekunden kommt ein guter Moment, siehe [Ankunftsstand.pendel]. Wer dreimal daneben
  /// liegt, trifft beim nächsten Mal sicher.
  const Tat.treffen(this.text, this.icon, {this.mal = 3, this.takt = 1.5, this.pause = 0.5, this.ab = 0, this.klang}) : griff = Griff.treffen, dauer = 0, hin = null, richtung = AxisDirection.right, weg = 0;

  final Griff griff;
  final String Function(L l) text;
  final IconData icon;
  final int mal;
  final double pause, dauer, weg, takt;
  final Rect? hin;
  final AxisDirection richtung;

  /// So nah an der Mitte zählt es noch.
  static const nah = 0.42;

  /// Erst nach so vielen Sekunden im Augenblick gibt es etwas zu tun, etwa wenn der Zug eingefahren ist.
  final double ab;

  /// Beim wievielten Druck oder Treffer (ab 1), beim Halten, Wischen und Ziehen bei jedem Zwanzigstel.
  final void Function(int wievielter)? klang;
}

/// Ein Stück der Ankunft: höchstens ein Satz und höchstens etwas zu tun.
class Augenblick {
  const Augenblick({this.zeile, this.tat, this.nach = 1.1, this.schnitt = false, this.klang});

  /// Zeile im Vorspann. Ohne bleibt der vorige Satz stehen.
  final int? zeile;
  final Tat? tat;

  /// So lange steht das Bild noch, wenn Satz und Tat fertig sind.
  final double nach;

  /// Danach schließt sich das Bild und öffnet sich zum nächsten.
  final bool schnitt;

  /// Klingt, wenn der Augenblick beginnt.
  final VoidCallback? klang;
}

/// Wo die Ankunft gerade steht. Der Maler hört darauf, neu gebaut wird dafür nichts.
class Ankunftsstand extends ChangeNotifier {
  int i = 0;
  double zeit = 0;

  /// Wie weit die Tat ist, und dasselbe weich nachgezogen.
  double getan = 0, weit = 0;
  int mal = 0;

  /// Sekunden seit dem letzten Druck.
  double seit = 99;

  /// Beim Treffen: schwingt zwischen -1 und 1, bei 0 ist der gute Moment. Dazu, wie oft man daneben lag und seit wann.
  double pendel = -1, danebenSeit = 99;
  int daneben = 0;

  /// Wie sehr man gerade geht oder fährt, 0 bis 1.
  double tempo = 0;

  /// Beim Wischen: wo die Hand ist und was schon frei ist (Anteile des Bilds).
  Offset? hand;
  final spuren = <Offset>[];

  /// Wann jeder Augenblick anfing und wann seine Tat fertig war.
  final _ab = <double>[0], _fertig = <double?>[null];

  /// Sekunden seit dem Anfang von Augenblick [j], 0 davor.
  double her(int j) => j < _ab.length ? zeit - _ab[j] : 0;

  /// Sekunden, seit die Tat von Augenblick [j] fertig ist; negativ, solange sie es nicht ist.
  double fertigHer(int j) => j < _fertig.length && _fertig[j] != null ? zeit - _fertig[j]! : -1;

  /// Wie weit die Tat von Augenblick [j] ist: davor 0, danach 1.
  double anteil(int j) => i > j ? 1 : i == j ? weit : 0;

  void beginne(int neu) {
    i = neu;
    _ab.add(zeit);
    _fertig.add(null);
    getan = weit = 0;
    mal = 0;
    seit = danebenSeit = 99;
    daneben = 0;
    pendel = -1;
    hand = null;
    spuren.clear();
  }

  void istFertig() => _fertig[i] ??= zeit;

  void vor(double s, {required bool laeuft}) {
    zeit += s;
    seit += s;
    danebenSeit += s;
    weit += (getan - weit) * (1 - math.exp(-s * 7));
    if ((getan - weit).abs() < 0.001) weit = getan;
    final soll = laeuft ? 1.0 : 0.0;
    tempo += (soll - tempo) * (1 - math.exp(-s * (soll > tempo ? 5 : 8)));
    if (tempo < 0.01) tempo = 0;
    notifyListeners();
  }
}

/// Weiche Übergänge für die Maler: 0 vor [von], 1 nach [bis].
double sanft(double t, double von, double bis) => Curves.easeInOut.transform(((t - von) / (bis - von)).clamp(0.0, 1.0));

/// Ein Zug hin und her, 0 bis 1 bis 0, in [dauer] Sekunden nach einem Druck.
double stoss(double seit, double dauer) => seit < 0 || seit > dauer ? 0 : math.sin(seit / dauer * math.pi);

/// Die Ankunft in einem Fall: ihre Augenblicke und ihr Bild.
abstract class Ankunftsbild {
  Ankunftsbild(this.look);

  /// So siehst du aus.
  final LookDef look;

  /// Die Sätze des Vorspanns und die Sprache; gesetzt, bevor zum ersten Mal gemalt wird.
  late List<String> saetze;
  late L l;

  /// Was in einem Satz in Anführungszeichen steht, etwa der Text einer Karte. Auf Englisch steht das Komma mit darin
  /// (“It was me,” says Rüdiger.), im Bild fällt es weg.
  String zitat(int zeile) => RegExp('[„“](.+?),?[“”]').firstMatch(saetze[zeile])?.group(1) ?? '';

  List<Augenblick> get ablauf;

  /// Was man vom Ort hört, je Augenblick. Der letzte Eintrag gilt für alle, die danach kommen.
  List<String> get atmo;

  /// Zeichnet das ganze Bild. [s] ist die ganze Seite; unten liegt der Text darüber.
  void male(Canvas c, Size s, Ankunftsstand a);

  /// So viele Zeilen muss der Vorspann haben, sonst liest man ihn wie sonst.
  int get zeilen => ablauf.map((a) => a.zeile ?? 0).reduce(math.max) + 1;
}

class Ankunftsmaler extends CustomPainter {
  Ankunftsmaler(this.bild, this.stand) : super(repaint: stand);
  final Ankunftsbild bild;
  final Ankunftsstand stand;

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..clipRect(Offset.zero & s);
    merkeSchirm(c, s);
    bild.male(c, s, stand);
    c.restore();
  }

  @override
  bool shouldRepaint(Ankunftsmaler alt) => alt.bild != bild || alt.stand != stand;
}
