import 'dart:math' as math;

import 'package:flutter/widgets.dart' show ChangeNotifier, Offset, Rect;

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Was die Hände in einem Zimmer tun. Gemessen wird in Zimmereinheiten, ein Zimmer ist [breit] mal [hoch].
sealed class Dienstgriff {
  const Dienstgriff();

  static const breit = 60.0, hoch = 46.0;
}

/// Etwas von hier nach da tragen. [leise]: Wer eilt, den hört man. [rasten]: So oft klackt es unterwegs.
class Traegt extends Dienstgriff {
  const Traegt(this.von, this.nach, {this.leise = false, this.rasten = 0});
  final Offset von, nach;
  final bool leise;
  final int rasten;
}

/// Hin und her über [wo], so viele Einheiten [weit].
class Reibt extends Dienstgriff {
  const Reibt(this.wo, this.weit);
  final Rect wo;
  final double weit;
}

/// So oft auf [wo] tippen, mit höchstens so viel Eile, wie [luft] Sekunden dazwischen erlauben.
class Klopft extends Dienstgriff {
  const Klopft(this.wo, this.mal, {this.luft = 0});
  final Rect wo;
  final int mal;
  final double luft;
}

/// Stillhalten, so viele [sekunden]. Es geht nicht zurück, wenn man loslässt, es bleibt nur stehen.
class Wartet extends Dienstgriff {
  const Wartet(this.sekunden);
  final double sekunden;
}

/// Eine Flamme zu jedem der [ziele] führen, in beliebiger Folge.
class Weckt extends Dienstgriff {
  const Weckt(this.von, this.ziele);
  final Offset von;
  final List<Offset> ziele;
}

/// Alle Zimmer, die es gibt, was man darin nacheinander tut und was man darin besser liegen lässt.
enum Dienstmotiv {
  tee([Traegt(Offset(14, 28), Offset(28, 17)), Wartet(1.5), Traegt(Offset(49, 33), Offset(35, 25))], nie: Rect.fromLTRB(17, 31.5, 29, 45)),
  loeffel([Traegt(Offset(8, 27), Offset(52, 27), rasten: 12)], nie: Rect.fromLTRB(40, 35, 55, 45)),
  schluessel([Traegt(Offset(10, 34), Offset(49, 28), leise: true, rasten: 7)]),
  donner([Wartet(3.4)]),
  lampen([Weckt(Offset(30, 38), [Offset(9.5, 18), Offset(20, 18), Offset(41, 18), Offset(51.5, 18)])], nie: Rect.fromLTRB(26.5, 13, 34.5, 23)),
  silber([Reibt(Rect.fromLTRB(12, 28, 48, 45), 130), Traegt(Offset(30, 36.5), Offset(30, 17.2))]),
  kissen([Klopft(Rect.fromLTRB(12, 22, 48, 45), 6), Traegt(Offset(30, 36), Offset(30, 25)), Wartet(2.2)]),
  klopfen([Klopft(Rect.fromLTRB(12, 6, 48, 45), 2, luft: 0.35)]);

  const Dienstmotiv(this.griffe, {this.nie});
  final List<Dienstgriff> griffe;
  final Rect? nie;

  static Dienstmotiv aus(String t) => values.firstWhere((m) => m.name == t);
}

/// Eine Zeile des Dienstplans. In der Szene stehen sie richtig, gemischt wird erst hier.
class Dienstzeile {
  Dienstzeile(Map<String, Object?> d)
    : id = d.text('id'),
      motiv = Dienstmotiv.aus(d.text('was')),
      um = d.text('um'),
      text = d.text('text'),
      gut = d.text('gut'),
      frueh = d.text('frueh'),
      nie = d.text('nie');

  final String id;
  final Dienstmotiv motiv;

  /// Die Uhrzeit, wie sie auf dem Plan steht: `11.05`.
  final String um;

  /// Was in der Zeile steht, was dasteht, wenn es getan ist, wenn es noch nicht dran war, und wenn man nach dem Falschen greift.
  final String text, gut, frueh, nie;

  /// Dieselbe Zeit in Stunden, für die Zeiger.
  double get stunde {
    final t = um.split('.');
    return (double.tryParse(t.first) ?? 0) + (t.length > 1 ? (double.tryParse(t[1]) ?? 0) / 60 : 0);
  }
}

enum Dienstphase { waehlen, tun, schauen, fertig }

/// Was gerade geschehen ist, damit man es hört.
enum Dienstding { frueh, los, rastet, schlag, ziel, nie, klirrt, weiter, getan }

/// Den Abend von jemandem noch einmal gehen, mit seinen Händen: Eine Uhr sagt, wie spät es ist. Man sucht die Zeile dazu und tut, was
/// darin steht. Dann rückt die Uhr weiter.
class DienstSpiel extends ChangeNotifier {
  DienstSpiel(this.szene) {
    zeilen = [for (final d in szene.liste('zeilen')) Dienstzeile(d)];
    stapel = mischeFest(zeilen.length, '${szene.text('id')} dienst');
  }

  final Map<String, Object?> szene;
  late final List<Dienstzeile> zeilen;

  /// Wie die Zeilen auf dem Blatt durcheinanderstehen.
  late final List<int> stapel;

  static const nah = 7.5, zuSchnell = 24.0, schauzeit = 1.7, schluss = 1.6;

  /// So viele Zeilen sind getan, und die wievielte Bewegung in dieser Zeile dran ist.
  int nummer = 0, griffnummer = 0;
  Dienstphase phase = Dienstphase.waehlen;

  /// Wie weit die Bewegung ist, von null bis eins.
  double t = 0;
  Offset hand = Offset.zero;
  bool greift = false, selbst = false;

  /// Welche Ziele einer Flamme schon brennen.
  final brennt = <int>{};
  int schlaege = 0;
  int fehler = 0, tipps = 0, klirrte = 0, danebengegriffen = 0;
  int _hilfe = 0;
  bool _unten = false, _nieGesagt = false;
  double _tempo = 0, _weg = 0, seit = 0, _letzter = 9;

  Dienstzeile get zeile => zeilen[math.min(nummer, zeilen.length - 1)];
  Dienstmotiv get motiv => zeile.motiv;
  Dienstgriff get griff => motiv.griffe[math.min(griffnummer, motiv.griffe.length - 1)];
  bool get geschafft => phase == Dienstphase.fertig;
  bool get fertig => geschafft && seit > schluss;

  /// Nach dem ersten Tipp leuchtet die richtige Zeile.
  int? get glimmt => _hilfe > 0 && phase == Dienstphase.waehlen ? nummer : null;

  /// Reihenfolge auf dem Blatt: oben, was getan ist, darunter der Rest, wie er lag.
  List<int> get blatt => [for (var i = 0; i < nummer; i++) i, ...stapel.where((i) => i >= nummer)];

  /// Wo das ist, was man gerade trägt.
  Offset? get ort => switch (griff) {
    Traegt(:final von, :final nach) => Offset.lerp(von, nach, t),
    Weckt(:final von) => greift || selbst ? hand : von,
    _ => null,
  };

  void _gehe(Dienstphase p) {
    phase = p;
    seit = 0;
  }

  /// Eine Zeile wählen.
  Dienstding? nimm(int i) {
    // Wer es eilig hat, muss das Fertige nicht zu Ende ansehen.
    if (phase == Dienstphase.schauen && i > nummer) {
      nummer++;
      _gehe(Dienstphase.waehlen);
    }
    if (phase != Dienstphase.waehlen || i < nummer) return null;
    if (i != nummer) {
      fehler++;
      notifyListeners();
      return Dienstding.frueh;
    }
    _gehe(Dienstphase.tun);
    griffnummer = 0;
    _hilfe = 0;
    _nieGesagt = false;
    _frisch();
    notifyListeners();
    return Dienstding.los;
  }

  void _frisch() {
    t = 0;
    greift = selbst = false;
    brennt.clear();
    schlaege = 0;
    _tempo = _weg = 0;
    _letzter = 9;
    if (griff case Weckt(:final von)) hand = von;
  }

  Dienstding? druecke(Offset p) {
    if (phase != Dienstphase.tun || selbst) return null;
    _unten = true;
    final g = griff, o = ort;
    if (motiv.nie case final n? when n.contains(p) && (o == null || (p - o).distance > nah * 0.7)) return _nie();
    hand = p;
    switch (g) {
      case Klopft(:final wo, :final mal, :final luft):
        if (!wo.inflate(3).contains(p) || _letzter < luft) return null;
        _letzter = 0;
        schlaege++;
        return _voran(1 / mal) ?? Dienstding.schlag;
      case Traegt() || Weckt():
        greift = (p - o!).distance < nah;
      case Reibt():
        greift = true;
      case Wartet():
        greift = true;
    }
    notifyListeners();
    return null;
  }

  Dienstding? _nie() {
    greift = false;
    notifyListeners();
    if (_nieGesagt) return null;
    _nieGesagt = true;
    danebengegriffen++;
    return Dienstding.nie;
  }

  Dienstding? bewege(Offset p) {
    if (phase != Dienstphase.tun || selbst) return null;
    final a = hand, g = griff;
    if (_unten && !greift && (g is Traegt || g is Weckt) && (p - ort!).distance < nah * 0.8) greift = true;
    if (!greift) {
      hand = g is Weckt ? hand : p;
      return null;
    }
    hand = p;
    switch (g) {
      case Reibt(:final wo, :final weit):
        return wo.inflate(2).contains(p) ? _voran(math.min((p - a).distance, 5) / weit) : null;
      case Traegt(:final von, :final nach, :final rasten):
        final d = nach - von, f = (((p - von).dx * d.dx + (p - von).dy * d.dy) / d.distanceSquared).clamp(0.0, 1.0);
        // Weit daneben zählt nicht, und zurück geht es nicht.
        if ((p - Offset.lerp(von, nach, f)!).distance > nah * 1.5 || f <= t) return null;
        final war = (t * rasten).floor();
        _weg += (f - t) * d.distance;
        final ganz = _voran((f > 0.97 ? 1 : f) - t);
        return ganz ?? ((t * rasten).floor() > war ? Dienstding.rastet : null);
      case Weckt(:final ziele):
        if (motiv.nie case final n? when n.contains(p)) return _nie();
        _nieGesagt = false;
        notifyListeners();
        for (final (i, z) in ziele.indexed) {
          if (!brennt.contains(i) && (p - z).distance < nah * 0.62) {
            brennt.add(i);
            return _voran(1 / ziele.length) ?? Dienstding.ziel;
          }
        }
        return null;
      case Klopft() || Wartet():
        return null;
    }
  }

  void lasse() {
    if (greift && griff is Weckt) hand = (griff as Weckt).von;
    greift = _unten = false;
    notifyListeners();
  }

  Dienstding? _voran(double d) {
    t = math.min(1, t + d);
    if (t < 0.9995) {
      notifyListeners();
      return null;
    }
    t = 1;
    if (griffnummer < motiv.griffe.length - 1) {
      griffnummer++;
      final s = selbst;
      _frisch();
      // Wer noch drückt, hält gleich weiter fest. Beim Tragen fasst man neu an.
      greift = _unten && griff is Wartet;
      selbst = s;
      notifyListeners();
      return Dienstding.weiter;
    }
    greift = selbst = false;
    _gehe(Dienstphase.schauen);
    notifyListeners();
    return Dienstding.getan;
  }

  Dienstding? schritt(double dt) {
    seit += dt;
    _letzter += dt;
    switch (phase) {
      case Dienstphase.tun:
        final g = griff;
        if (selbst) {
          final war = t, mal = switch (g) { Klopft(:final mal) => mal, Traegt(:final rasten) => rasten, Weckt(:final ziele) => ziele.length, _ => 0 };
          final r = _voran(dt / (g is Wartet ? g.sekunden : 1.5));
          if (r != null) return r;
          if (g case Weckt(:final von, :final ziele)) {
            final n = (t * mal).floor();
            hand = Offset.lerp(n == 0 ? von : ziele[n - 1], ziele[n], t * mal - n)!;
            for (var i = 0; i < n; i++) {
              brennt.add(i);
            }
          }
          if ((t * mal).floor() == (war * mal).floor()) return null;
          schlaege = (t * mal).floor();
          return switch (g) { Klopft() => Dienstding.schlag, Weckt() => Dienstding.ziel, _ => Dienstding.rastet };
        }
        if (g case Wartet(:final sekunden) when greift) return _voran(dt / sekunden);
        if (g case Traegt(leise: true)) {
          _tempo += (_weg / dt - _tempo) * math.min(1, dt * 12);
          _weg = 0;
          if (_tempo > zuSchnell) {
            _tempo = 0;
            klirrte++;
            greift = _unten = false;
            t = math.max(0, t - 0.3);
            notifyListeners();
            return Dienstding.klirrt;
          }
        }
      case Dienstphase.schauen:
        if (seit >= schauzeit) {
          nummer++;
          _gehe(nummer == zeilen.length ? Dienstphase.fertig : Dienstphase.waehlen);
        }
        notifyListeners();
      case Dienstphase.fertig:
        if (seit < schluss + 0.5) notifyListeners();
      case Dienstphase.waehlen:
    }
    return null;
  }

  /// Beim Wählen leuchtet erst die richtige Zeile, dann wird sie genommen. Danach tun es die Hände von allein.
  Dienstding? tipp() {
    if (phase == Dienstphase.schauen || geschafft || selbst) return null;
    tipps++;
    if (phase == Dienstphase.tun) {
      selbst = true;
      greift = false;
      if (griff is Klopft || griff is Weckt) t = 0;
    } else if (++_hilfe > 1) {
      return nimm(nummer);
    }
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1) + klirrte ~/ 3;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 5 ? 2 : 1));
  }
}
