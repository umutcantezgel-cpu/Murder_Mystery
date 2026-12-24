import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was der Daumen gerade gemerkt hat.
enum Tastereignis { oben, punkt, kurz, lang, hastig, tick, neu, geschafft }

/// Ein Stück Uhr, das man fühlen kann: ein Punkt oder ein Stück Zeiger. [ort] zählt vom Mittelpunkt aus, der Rand liegt bei
/// eins, und die Uhr steht gerade.
class Taststueck {
  Taststueck(this.was, this.ort, this.weit);

  /// `oben` (die zwei Punkte), `punkt`, `kurz`, `lang` oder `rand`.
  final String was;
  final ({double x, double y}) ort;

  /// So nah muss der Daumen kommen.
  final double weit;

  /// Wie frisch die Erinnerung daran ist, eins ist gerade eben.
  double spur = 0;
  bool dran = false;
}

/// Eine Uhr aus der Aufgabe.
class Tastuhr {
  Tastuhr(Map<String, Object?> d)
    : minuten = _lies(d.text('um', '9.30')),
      dreh = d.zahl('dreh', 0) * math.pi / 180,
      vor = d.text('vor'),
      gut = d.text('text');

  /// Minuten seit zwölf und wie schief sie in der Hand liegt.
  final int minuten;
  final double dreh;
  final String vor, gut;

  static int _lies(String s) {
    final t = s.split(RegExp('[.:]'));
    return (int.parse(t[0]) % 12) * 60 + int.parse(t[1]);
  }

  static double kurz(int minuten) => minuten / 720 * 2 * math.pi;
  static double lang(int minuten) => (minuten % 60) / 60 * 2 * math.pi;
}

/// Im Dunkeln eine Uhr ohne Glas ablesen, mit dem Daumen. Was man berührt, sieht man eine Weile vor sich. Dann stellt man die
/// Uhr im Kopf danach. Wer über die offenen Zeiger wischt, statt zu tasten, bringt alles durcheinander.
class TastenSpiel extends ChangeNotifier {
  TastenSpiel(this.szene) {
    uhren = [for (final u in szene['uhren'] as List? ?? const []) Tastuhr((u as Map).cast<String, Object?>())];
    raster = szene.zahl('raster', 15).round();
    merken = szene.zahl('merken', 9);
    _lege();
  }

  final Map<String, Object?> szene;
  late final List<Tastuhr> uhren;

  /// In welchen Schritten man die Uhr im Kopf stellt, und wie viele Sekunden man sich merkt, was man gefühlt hat.
  late final int raster;
  late final double merken;

  /// So breit ist ein Daumen, und so schnell darf er über die Zeiger, in Halbmessern der Uhr je Sekunde.
  static const daumen = 0.17, eilig = 4.2;

  /// So lange ist nach der richtigen Antwort Licht.
  static const lichtzeit = 2.6;

  int nr = 0, fehler = 0, tipps = 0, gehetzt = 0;

  /// Was die Uhr im Kopf zeigt, in Minuten seit zwölf.
  int gestellt = 0;
  bool beruehrt = false, geschafft = false;
  late List<Taststueck> stuecke;

  /// Wie weit das Licht an ist, und wie sehr die Zeiger gerade zittern.
  double hell = 0, zittern = 0, vorbei = 0;
  double _licht = 0, _tick = 0;
  bool _hell = false;
  final _tippStand = <String>{};

  /// Was ein Tipp gezeigt hat, bleibt.
  Set<String> get gezeigt => _tippStand;
  Tastuhr get uhr => uhren[math.min(nr, uhren.length - 1)];
  bool get fertig => geschafft && vorbei >= 1.2;
  bool get imLicht => _hell || geschafft;

  HandgriffErgebnis get ergebnis {
    final last = tipps + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: last == 0 ? 3 : last <= uhren.length ? 2 : 1);
  }

  void _lege() {
    final m = uhr.minuten;
    ({double x, double y}) bei(double w, double r) => (x: math.sin(w) * r, y: -math.cos(w) * r);
    stuecke = [
      for (final d in const [-0.09, 0.09]) Taststueck('oben', bei(d, 0.83), 0.05),
      for (var i = 1; i < 4; i++) Taststueck('punkt', bei(i * math.pi / 2, 0.83), 0.05),
      for (var i = 1; i <= 5; i++) Taststueck('kurz', bei(Tastuhr.kurz(m), 0.1 * i + 0.02), 0.06),
      for (var i = 1; i <= 7; i++) Taststueck('lang', bei(Tastuhr.lang(m), 0.1 * i + 0.03), 0.04),
      for (var i = 0; i < 40; i++) Taststueck('rand', bei(i * math.pi / 20, 1), 0.04),
    ];
    _tippStand.clear();
    gestellt = 0;
    beruehrt = false;
  }

  /// Der Daumen liegt bei ([x], [y]), gemessen in Halbmessern vom Mittelpunkt, und bewegt sich mit [tempo] Halbmessern je
  /// Sekunde. Zurück kommt, was neu unter ihm ist.
  List<Tastereignis> fuehle(double x, double y, double tempo) {
    if (imLicht) return const [];
    // Die Uhr liegt schief in der Hand, der Daumen nicht.
    final w = -uhr.dreh, px = x * math.cos(w) - y * math.sin(w), py = x * math.sin(w) + y * math.cos(w), neu = <Tastereignis>{};
    var zeiger = false;
    for (final s in stuecke) {
      final d = math.sqrt(math.pow(s.ort.x - px, 2) + math.pow(s.ort.y - py, 2)), dran = d < daumen + s.weit;
      if (dran) {
        s.spur = 1;
        if (s.was == 'kurz' || s.was == 'lang') zeiger = true;
        if (!s.dran && s.was != 'rand' && !stuecke.any((o) => o.dran && o.was == s.was && s.was != 'punkt')) {
          neu.add(switch (s.was) { 'oben' => Tastereignis.oben, 'punkt' => Tastereignis.punkt, 'kurz' => Tastereignis.kurz, _ => Tastereignis.lang });
        }
      }
      s.dran = dran;
    }
    if (zeiger && tempo > eilig && zittern <= 0) {
      gehetzt++;
      zittern = 1;
      for (final s in stuecke) {
        s.spur = 0;
      }
      notifyListeners();
      return const [Tastereignis.hastig];
    }
    if (neu.isNotEmpty) notifyListeners();
    return neu.toList();
  }

  /// Der Daumen ist weg.
  void hebe() {
    for (final s in stuecke) {
      s.dran = false;
    }
  }

  /// Dreht den langen Zeiger der Uhr im Kopf auf den Winkel [w] (null ist oben, im Uhrzeigersinn). Der kurze geht mit.
  bool stelleLang(double w) {
    final m = ((w / (2 * math.pi) * 60 / raster).round() * raster) % 60;
    var um = m - gestellt % 60;
    if (um > 30) um -= 60;
    if (um < -30) um += 60;
    return stelle(um);
  }

  /// Dreht den kurzen Zeiger, die Minuten bleiben.
  bool stelleKurz(double w) {
    final m = gestellt % 60, std = (w / (2 * math.pi) * 12 - m / 60).round() % 12;
    return stelle(std * 60 + m - gestellt);
  }

  bool stelle(int um) {
    if (imLicht || um == 0) return false;
    gestellt = (gestellt + um) % 720;
    beruehrt = true;
    notifyListeners();
    return true;
  }

  /// Stimmt die Uhr im Kopf? Sonst kommt, welcher Zeiger nicht passt: `kurz`, `lang` oder `beide`.
  String? pruefe() {
    if (imLicht) return null;
    final a = gestellt, b = uhr.minuten;
    if (a == b) {
      _hell = true;
      _licht = 0;
      notifyListeners();
      return null;
    }
    fehler++;
    zittern = 0.6;
    notifyListeners();
    return a % 60 == b % 60 ? 'kurz' : a ~/ 60 == b ~/ 60 ? 'lang' : 'beide';
  }

  /// Erst, wo oben ist, dann der lange Zeiger, dann der kurze. Zurück kommt, was jetzt zu sehen bleibt.
  String? tipp() {
    if (imLicht) return null;
    final was = const ['oben', 'lang', 'kurz'].where((w) => !_tippStand.contains(w)).firstOrNull;
    if (was != null) {
      tipps++;
      _tippStand.add(was);
    }
    notifyListeners();
    return was ?? 'kurz';
  }

  List<Tastereignis> schritt(double dt) {
    final aus = <Tastereignis>[];
    for (final s in stuecke) {
      if (!s.dran) s.spur = math.max(0, s.spur - dt / merken);
    }
    zittern = math.max(0, zittern - dt * 1.6);
    if ((_tick += dt) >= 1) {
      _tick -= 1;
      aus.add(Tastereignis.tick);
    }
    hell = (hell + (imLicht ? dt * 1.8 : -dt * 2.4)).clamp(0, 1);
    if (geschafft) {
      vorbei += dt;
    } else if (_hell) {
      if ((_licht += dt) >= lichtzeit || nr + 1 >= uhren.length && _licht >= 1) {
        if (nr + 1 >= uhren.length) {
          geschafft = true;
          aus.add(Tastereignis.geschafft);
        } else {
          _hell = false;
          nr++;
          _lege();
          aus.add(Tastereignis.neu);
        }
      }
    }
    notifyListeners();
    return aus;
  }

  /// Wie weit der Sekundenschlag her ist, null bis eins.
  double get tick => _tick;
}
