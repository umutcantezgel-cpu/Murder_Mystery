import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wie ein Geräusch als Linie aussieht: die Hülle von 0 (Anfang) bis 1 (Ende).
final tonhuellen = <String, double Function(double t)>{
  // Immer da, mal mehr, mal weniger.
  'wind': (t) => 0.55 + 0.3 * math.sin(t * 19) * math.sin(t * 7.3 + 1),
  // Ein Schlag, der schnell vergeht.
  'knall': (t) => t < 0.06 ? t / 0.06 : math.exp(-(t - 0.06) * 5),
  // Lauter kleine Spitzen, jede etwas leiser.
  'klimpern': (t) => math.pow((math.sin(t * math.pi * 6)).abs(), 3).toDouble() * (1 - 0.65 * t),
  // Drei Silben.
  'ruf': (t) => math.pow(math.sin((t * 3 % 1) * math.pi).abs(), 0.7).toDouble() * const [0.75, 0.6, 1, 0][(t * 3).floor().clamp(0, 3)],
  // Zwei Silben, wie ein Hund.
  'bellen': (t) => math.pow(math.sin((t * 2 % 1) * math.pi).abs(), 0.6).toDouble() * (t < 0.5 ? 1 : 0.8),
  'dumpf': (t) => math.sin(math.pow(t, 0.45) * math.pi).abs(),
  // Unregelmäßig, wie etwas Schweres, das gezogen wird.
  'rasseln': (t) => (0.35 + 0.65 * (math.sin(t * 61) * math.sin(t * 23 + 0.7)).abs()) * math.min(1, math.min(t, 1 - t) * 9),
  // Fängt leise an und hört plötzlich auf.
  'quietschen': (t) => t > 0.94 ? (1 - t) / 0.06 : math.pow(t / 0.94, 1.4).toDouble(),
  'schrei': (t) => t < 0.12 ? t / 0.12 : (t < 0.6 ? 1 - 0.12 * math.sin(t * 40).abs() : math.max(0, (1 - t) / 0.4)),
  'glocke': (t) => (t < 0.03 ? t / 0.03 : math.exp(-(t - 0.03) * 2.6)) * (0.8 + 0.2 * math.cos(t * 50)),
  // Hände: dicht an dicht.
  'klatschen': (t) => (0.5 + 0.5 * math.sin(t * 120).abs()) * math.sin(t * math.pi),
};

/// Etwas, das zu hören war.
class Tonstueck {
  Tonstueck(this.nr, Map<String, Object?> j)
    : id = j.text('id', '$nr'),
      kurz = j.text('kurz'),
      text = j.text('text'),
      klang = j.text('klang'),
      ruf = j.text('ruf'),
      wer = j.text('wer'),
      form = j.text('form', 'knall'),
      um = j.zahl('um'),
      lang = j.zahl('lang', 8),
      stark = j.zahl('stark', 0.8),
      band = j.ja('band');

  final int nr;

  /// Ein Wort für das Schildchen, und was man dazu sagt.
  final String id, kurz, text, klang, form;

  /// Was jemand ([wer]) ruft, wenn es ein Ruf ist.
  final String ruf, wer;

  /// Anfang und Dauer in Hundertsteln des Streifens, und wie laut es war.
  final double um, lang, stark;

  /// Kam vom Band und nicht aus der Welt.
  final bool band;

  /// Angetippt und mit einem Schildchen versehen, seit wann.
  bool gefunden = false;
  double seit = 0;

  bool bei(double x, [double rand = 1.5]) => x > um - rand && x < um + lang + rand;
}

enum Gegending {
  /// Die Spur liegt richtig, aber die Lautstärke stimmt nicht. Beides stimmt: Was vom Band kam, ist weg.
  fast,
  sitzt,

  /// Etwas, das übrig bleibt, ist markiert, oder schon das letzte.
  echt,
  alle,

  /// Das kam vom Band. Es ist noch zu viel durcheinander.
  band,
  erst,
  geschafft,
}

typedef Gegenmelder = void Function(Gegending was, {Tonstueck? ton});

/// Zwei Aufnahmen desselben Abends übereinanderlegen, bis sich auslöscht, was in beiden steckt. Was übrig bleibt, ist wirklich passiert.
class GegentonSpiel extends ChangeNotifier {
  GegentonSpiel(this.szene) {
    for (final (i, j) in szene.liste('laute').indexed) {
      toene.add(Tonstueck(i, j));
    }
    lautZiel = szene.zahl('laut', 1);
    laut = szene.zahl('lautstart', lautZiel);
    versatz = szene.zahl('versatz', 30);
    magnet = szene.zahl('magnet', 1.4);
    for (final t in toene) {
      final w = math.Random(t.id.codeUnits.fold<int>(17 + t.nr, (a, b) => (a * 31 + b) & 0xFFFFFF)), h = tonhuellen[t.form] ?? tonhuellen['knall']!, von = (t.um * dicht).round(), n = math.max(2, (t.lang * dicht).round());
      // Weiches Rauschen: Benachbarte Werte ähneln sich, darum wird es stiller, je näher man kommt.
      final roh = [for (var i = 0; i < n + 4; i++) w.nextDouble() * 2 - 1];
      for (var i = 0; i < n; i++) {
        final j = von + i;
        if (j < 0 || j >= laenge) continue;
        final x = (roh[i] + 2 * roh[i + 1] + 3 * roh[i + 2] + 2 * roh[i + 3] + roh[i + 4]) / 4.4;
        // Jede Spitze soll sichtbar sein: Das Vorzeichen kommt vom Rauschen, die Höhe fast ganz von der Hülle.
        final y = h(i / (n - 1)) * t.stark * (x.sign * (0.45 + 0.55 * math.min(1, x.abs() * 1.3)));
        (t.band ? _band : _echt)[j] += y;
      }
    }
  }

  /// Werte je Hundertstel des Streifens.
  static const dicht = 3, laenge = 100 * dicht;

  final Map<String, Object?> szene;
  final toene = <Tonstueck>[];
  final _echt = Float64List(laenge), _band = Float64List(laenge);

  /// Um wie viel die Spur vom Band noch daneben liegt, in Hundertsteln.
  double versatz = 0;

  /// Wie laut sie ist, und wie laut sie sein müsste.
  double laut = 1;
  late final double lautZiel, magnet;
  static const leise = 0.3, voll = 1.8, lautMagnet = 0.1;

  bool sitzt = false;
  int irrtum = 0, tipps = 0, geschoben = 0;
  double seitSitz = 0, seitEnde = 0;

  /// Wo die Nadel beim Anhören gerade ist, sonst null.
  double? nadel;
  bool _amOrt = false, _hilft = false;

  Iterable<Tonstueck> get echte => toene.where((t) => !t.band);
  Iterable<Tonstueck> get vomBand => toene.where((t) => t.band);
  int get gefunden => echte.where((t) => t.gefunden).length;
  bool get geschafft => toene.isNotEmpty && echte.every((t) => t.gefunden);
  bool get fertig => geschafft && seitEnde > 1.6;
  bool get hilft => _hilft;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f == 0 ? 3 : (f <= 2 ? 2 : (f <= 5 ? 1 : 0)));
  }

  // ------------------------------------------------------------------- Linien

  double _bei(Float64List l, double i) {
    final a = i.floor(), t = i - a;
    double w(int k) => k < 0 || k >= laenge ? 0 : l[k];
    return t == 0 ? w(a) : w(a) * (1 - t) + w(a + 1) * t;
  }

  /// Was die Ohren gehört haben.
  double ohr(int i) => _echt[i] + _band[i];

  /// Was vom Band an dieser Stelle dagegenhält.
  double spur(int i) => _bei(_band, i - versatz * dicht) * laut / lautZiel;

  /// Was übrig bleibt.
  double rest(int i) => sitzt ? _echt[i] : ohr(i) - spur(i);

  /// Wie viel von einem Geräusch noch zu hören ist, von 0 bis gut 1.
  double hoerbar(Tonstueck t) {
    if (!t.band) return 1;
    var a = 0.0, b = 0.0;
    for (var i = math.max(0, (t.um * dicht).round()); i < math.min(laenge, ((t.um + t.lang) * dicht).round()); i++) {
      a += math.pow(rest(i) - _echt[i], 2);
      b += _band[i] * _band[i];
    }
    return b == 0 ? 0 : math.sqrt(a / b);
  }

  // ----------------------------------------------------------------- Schieben

  void schiebe(double d) {
    if (sitzt || geschafft) return;
    versatz = (versatz + d).clamp(-70.0, 70.0);
    _amOrt = false;
    notifyListeners();
  }

  void stelle(double wert) {
    if (sitzt || geschafft) return;
    laut = wert.clamp(leise, voll);
    notifyListeners();
  }

  /// Losgelassen: Liegt etwas fast richtig, rastet es ein.
  Gegending? raste() {
    if (sitzt || geschafft) return null;
    geschoben++;
    final vorher = _amOrt;
    if (versatz.abs() <= magnet) {
      versatz = 0;
      _amOrt = true;
    }
    if ((laut - lautZiel).abs() <= lautMagnet) laut = lautZiel;
    notifyListeners();
    if (!_amOrt) return null;
    if (laut != lautZiel) return vorher ? null : Gegending.fast;
    sitzt = true;
    nadel = 0;
    return Gegending.sitzt;
  }

  // --------------------------------------------------------------- Markieren

  /// Tippt auf das, was übrig bleibt, bei [x] Hundertsteln.
  (Gegending, Tonstueck?)? tippe(double x) {
    if (geschafft) return null;
    if (!sitzt) return (Gegending.erst, null);
    final hier = echte.where((t) => t.bei(x)).toList()..sort((a, b) => (a.um + a.lang / 2 - x).abs().compareTo((b.um + b.lang / 2 - x).abs()));
    final offen = hier.where((t) => !t.gefunden).firstOrNull;
    if (offen != null) return (_finde(offen), offen);
    if (hier.isNotEmpty) return null;
    // Kurze Geräusche vom Band gehen vor, sonst träfe man immer nur den Wind.
    final weg = vomBand.where((t) => t.bei(x)).toList()..sort((a, b) => a.lang.compareTo(b.lang));
    if (weg.isEmpty) return null;
    irrtum++;
    notifyListeners();
    return (Gegending.band, weg.first);
  }

  Gegending _finde(Tonstueck t) {
    t
      ..gefunden = true
      ..seit = 0;
    if (geschafft) nadel = null;
    notifyListeners();
    return geschafft ? Gegending.alle : Gegending.echt;
  }

  void spiele() {
    if (geschafft) return;
    nadel = nadel == null ? 0 : null;
    notifyListeners();
  }

  void tipp() {
    if (geschafft || _hilft) return;
    tipps++;
    _hilft = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------- Uhr

  /// [spielt] meldet, was die Nadel gerade erreicht.
  void schritt(double dt, Gegenmelder melde, [void Function(Tonstueck t, double laut)? spielt]) {
    if (sitzt) seitSitz += dt;
    for (final t in toene) {
      if (t.gefunden) t.seit += dt;
    }
    if (geschafft) {
      final vor = seitEnde;
      seitEnde += dt;
      if (vor <= 1.6 && seitEnde > 1.6) melde(Gegending.geschafft);
      notifyListeners();
      return;
    }
    if (nadel case final n?) {
      final neu = n + dt * 14;
      for (final t in toene) {
        if (t.um >= n && t.um < neu || n == 0 && t.um <= 0) spielt?.call(t, hoerbar(t) * t.stark);
      }
      nadel = neu >= 100 ? null : neu;
    }
    if (_hilft) {
      if (!sitzt) {
        // Erst die Spur, dann der Regler, so schnell, dass man zusehen kann.
        if (versatz != 0) {
          final d = dt * 45;
          versatz = versatz.abs() <= d ? 0 : versatz - versatz.sign * d;
        } else if (laut != lautZiel) {
          final d = dt * 1.4;
          laut = (laut - lautZiel).abs() <= d ? lautZiel : laut + (lautZiel - laut).sign * d;
        } else {
          _hilft = false;
          melde(raste() ?? Gegending.sitzt);
        }
      } else {
        _hilft = false;
        final t = echte.where((t) => !t.gefunden).first;
        melde(_finde(t), ton: t);
      }
    }
    notifyListeners();
  }
}
