import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show LookDef, Rng, RngRandom;

import '../butler/aufgabe.dart' show Hand, Seite;
import '../butler/pinsel.dart' show Gast;

export '../butler/aufgabe.dart' show Hand, Seite;

/// Was zu zweit zu tun ist. Die Reihenfolge steht in Zügen und Auftragscodes: nur hinten anfügen.
enum Art {
  lampe,
  klopfen,
  schmiere,
  tragen,
  schluessel,
  plan,
  foto,
  telefon,
  safe,
  seil;

  /// Welchen Platz man einnimmt, wenn Oma Dietrich den anderen hat; `null`: abwechselnd.
  int? get allein => switch (this) { plan => 0, foto => 1, _ => null };
}

/// Der Stand einer Aufgabe, auf beiden Geräten derselbe: Er ändert sich nur durch Züge, und die kommen überall in
/// derselben Reihenfolge an. Alles, was fließt (eine Lampe, ein Rad), gehört in den [Posten].
abstract class Aufgabe {
  Aufgabe(this.saat, this.stufe);

  /// [stufe] geht von null bis drei.
  final int saat, stufe;

  /// Ein eigener Zufall je Zweck, damit beide Geräte dasselbe würfeln, egal in welcher Reihenfolge sie fragen.
  math.Random wuerfel([int wofuer = 0]) => RngRandom(Rng(saat + 7919 * wofuer));

  bool get fertig;

  /// Null bis eins, für die Reihe der Lämpchen über der Bühne.
  double get anteil;

  bool darf(int rolle, List<Object?> was);

  /// Führt aus, was [darf] erlaubt hat, und sagt, wie laut das war.
  int tu(int rolle, List<Object?> was);
}

/// Die Leitung zur anderen Person.
class Funk {
  const Funk({required this.tu, required this.winke, required this.rufe, required this.klang, required this.sag, required this.look, required this.wirt, this.akte = false});

  /// Es ist kein Einbruch mit Oma Dietrich, sondern ein Augenblick in einem langen Kapitel, vielleicht in einem anderen Jahrhundert.
  final bool akte;

  /// Kommt sicher an und ändert die [Aufgabe] auf beiden Geräten.
  final void Function(List<Object?> was) tu;

  /// Gilt nur jetzt und darf verloren gehen. Höchstens fünfmal je Sekunde.
  final void Function(List<Object?> was) winke;

  /// Ein Zuruf aus [Posten.rufe].
  final void Function(String ruf) rufe;
  final void Function(String name, double laut) klang;

  /// Nur Oma Dietrich: ein Satz aus ihrem Vorrat, Lücken in geschweiften Klammern.
  final void Function(String satz, Map<String, String> mit) sag;

  /// Wie die beiden aussehen, nach Rolle.
  final List<LookDef> look;

  /// Wer in diesem Haus schläft, oder jedenfalls schlafen sollte.
  final Gast wirt;
}

/// Was eine der beiden Personen bei einer Aufgabe sieht und tut, auf einer Bühne von 400 mal 400.
abstract class Posten {
  Posten(this.rolle, this.funk);
  final int rolle;
  final Funk funk;
  final Hand h = Hand();

  Aufgabe get aufgabe;

  /// Sekunden, seit die Aufgabe begann. Beide Uhren laufen für sich, höchstens einen Augenblick auseinander.
  double t = 0;
  void vergeht(double dt) {
    t += dt;
    for (final e in _spaeter.entries.toList()) {
      if (t >= e.key) {
        _spaeter.remove(e.key);
        e.value();
      }
    }
    _seitWink += dt;
    if (_wink != null && _seitWink >= 0.2) {
      funk.winke(_wink!);
      _wink = null;
      _seitWink = 0;
    }
    tick(dt);
  }

  final _spaeter = <double, void Function()>{};

  /// In Bühnenzeit statt mit einem Timer: Steht die Bühne still, wartet auch das.
  void nach(double sekunden, void Function() was) {
    var wann = t + sekunden;
    while (_spaeter.containsKey(wann)) {
      wann += 0.0001;
    }
    _spaeter[wann] = was;
  }

  List<Object?>? _wink;
  double _seitWink = 9;

  /// Winkt herüber, wo etwas gerade ist. Kommt noch etwas nach, zählt nur das Neueste.
  void zeig(List<Object?> was) => _wink = was;

  void tick(double dt) {}
  void druck(Offset? wo) {}
  void zug(Offset wo, Offset weg) {}
  void los() {}
  void wisch(Seite s) {}

  /// Was die andere Person herüberwinkt oder ruft.
  void wink(List<Object?> was) {}
  void gerufen(String ruf) {}

  /// Kennungen der Zurufe, die hier helfen. Ihre Worte stehen im Vorrat.
  List<String> get rufe => const [];

  /// Was ein Zuruf heißt, dessen Worte nur diese Aufgabe kennt. Beide Seiten müssen ihn verstehen.
  String? rufworte(String ruf) => null;

  /// Was statt langer Worte auf dem Knopf steht, wieder als Kennung aus dem Vorrat.
  String rufknopf(String ruf) => ruf;

  /// Antworten zum Antippen unter der Bühne, etwa am Telefon.
  List<String> get wahl => const [];
  void waehle(int i) {}

  /// Etwas zum Lesen über der Bühne.
  String? get schild => null;

  /// Steht still und wird einmal gemalt, solange [hintenVon] gleich bleibt.
  void maleHinten(Canvas c, Rect ganz) {}
  Object get hintenVon => this;
  void male(Canvas c, Rect ganz);

  /// Was ein Bildschirmleser von diesem Bild wissen muss.
  String? get ansage => null;
}

/// Oma Dietrich am anderen Ende der Leitung: Sie bedient einen [Posten] mit denselben Griffen wie ein Mensch und weiß
/// nur, was dort zu sehen ist.
abstract class Kopf {
  Kopf(this.saat) : z = RngRandom(Rng(saat + 4711));
  final int saat;
  final math.Random z;
  double t = 0;

  Posten get p;

  void vergeht(double dt) {
    t += dt;
    denke(dt);
  }

  void denke(double dt);

  /// Was der Mensch ihr zuruft, kommt zugleich bei ihrem Posten an.
  void gerufen(String ruf) {}

  void sag(String satz, [Map<String, String> mit = const {}]) => p.funk.sag(satz, mit);

  double _naechstes = 0;

  /// Damit sie nicht ununterbrochen redet.
  void sagBald(String satz, double pause, [Map<String, String> mit = const {}]) {
    if (t < _naechstes) return;
    _naechstes = t + pause;
    sag(satz, mit);
  }

  double _naechsterRuf = 0;
  void rufBald(String ruf, double pause) {
    if (t < _naechsterRuf) return;
    _naechsterRuf = t + pause;
    p.funk.rufe(ruf);
  }
}

double weich(double a) => a <= 0 ? 0 : (a >= 1 ? 1 : a * a * (3 - 2 * a));
double klemm(double a, [double von = 0, double bis = 1]) => a < von ? von : (a > bis ? bis : a);
