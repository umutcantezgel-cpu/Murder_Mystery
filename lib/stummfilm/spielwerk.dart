import 'dart:math' as math;

import 'noten.dart';
import 'partie.dart';

/// Wie ein Anschlag saß.
enum Guete { glatt, gut, holprig, daneben }

/// Was beim Spielen geschieht; die Seite macht daraus Klang und Bild.
abstract interface class Kinoohr {
  void klinge(int midi, double laut);

  /// Ein Anschlag der Hand: [was] und die Kennung des Geräuschs, wenn im Film etwas geschah.
  void anschlag(Griff g, Guete was);
  void daneben(int bahn);

  /// Gespielt, wo Stille sein sollte.
  void inDieStille();
  void brennt();
  void weiter();

  /// Der Film hat sich verhakt, die Kurbel muss zurück.
  void klemmt();
}

/// Die Kurbel, wenn jemand sie wirklich dreht. Eine Umdrehung ist 1, im Uhrzeigersinn geht der Film voran.
///
/// Ein Finger zieht sie im Kreis ([drehe]). Mit Tasten oder Steuerkreuz geht es in Vierteln ([richtung]): oben,
/// rechts, unten, links, und wer nur zwischen zwei Tasten wechselt, kommt auch voran.
class Kurbel {
  /// Umdrehungen je Sekunde, bei denen der Film so schnell läuft, wie das Blatt es will.
  static const soll = 0.9;

  /// Wo der Griff steht, in Umdrehungen.
  double winkel = 0;

  /// Umdrehungen je Sekunde, ohne das Zittern der Hand.
  double fahrt = 0;

  /// Der Lichtpunkt, der im richtigen Tempo herumläuft: Wer zu langsam dreht, sieht ihn davonziehen.
  double vorbild = 0;

  void _zeige(double wunsch, double dt) {
    final vor = (vorbild - winkel + 0.5) % 1.0 - 0.5;
    vorbild = winkel + vor + (soll * wunsch - vor * 0.9) * dt;
  }

  /// Rückwärts gedreht, seit etwas klemmt.
  double zurueck = 0;

  /// Die Zähne haben sich verhakt: Vorwärts geht nichts mehr.
  bool klemmt = false;

  double _gezogen = 0, _seitSchritt = 9, _ziel = 0;
  int? _letzte;
  bool _haelt = false, _tasten = false;

  void drehe(double um) {
    _tasten = false;
    _haelt = true;
    if (klemmt) {
      if (um < 0) zurueck -= um;
      // Vorwärts federt es nur.
      winkel += um < 0 ? um : um * 0.06;
      return;
    }
    winkel += um;
    _gezogen += um;
  }

  void lassLos() => _haelt = false;

  /// 0 oben, 1 rechts, 2 unten, 3 links.
  void richtung(int wohin) {
    final weg = _letzte == null ? 1 : (wohin - _letzte!) % 4;
    _letzte = wohin;
    if (weg == 0) return;
    _tasten = true;
    if (klemmt) {
      if (weg != 1) {
        zurueck += 0.25;
        winkel -= 0.25;
      }
      return;
    }
    if (weg == 3) {
      _ziel = 0;
      return;
    }
    // Tasten sind mühsamer als ein Finger, darum zählt ein Druck etwas mehr als ein Viertel.
    final jetzt = _seitSchritt > 0.9 ? 0.5 : (0.31 / math.max(0.06, _seitSchritt)).clamp(0.0, 2.6);
    _ziel = _ziel <= 0 ? jetzt : _ziel * 0.45 + jetzt * 0.55;
    _seitSchritt = 0;
  }

  void klemme() {
    klemmt = true;
    zurueck = 0;
    fahrt = _ziel = _gezogen = 0;
  }

  void loese() {
    klemmt = false;
    _seitSchritt = 9;
    _letzte = null;
  }

  void ruhe() {
    fahrt = _ziel = _gezogen = 0;
    _seitSchritt = 9;
    _haelt = false;
  }

  void ticke(double dt) {
    if (dt <= 0) return;
    if (klemmt) {
      fahrt = 0;
      return;
    }
    if (_tasten) {
      _seitSchritt += dt;
      // Kommt der nächste Druck nicht, läuft das Schwungrad aus.
      if (_ziel > 0 && _seitSchritt > 0.4 / _ziel + 0.1) _ziel = math.max(0, _ziel - dt * 3.2);
      fahrt += (_ziel - fahrt) * (1 - math.exp(-dt / 0.12));
      winkel += fahrt * dt;
    } else {
      final roh = _gezogen / dt;
      _gezogen = 0;
      fahrt += (roh - fahrt) * (1 - math.exp(-dt / (_haelt ? 0.2 : 0.35)));
      if (!_haelt) winkel += fahrt * dt;
    }
    if (fahrt.abs() < 0.02) fahrt = 0;
  }
}

/// Die Kurbel: Der Film läuft so schnell, wie gespielt wird, und steht, wenn niemand
/// spielt. Kennt nur Schläge und Sekunden, kein Bild und keinen Ton.
///
/// Mit einer [kurbel] ist es umgekehrt: Den Film dreht jemand anderes, und wer spielt, muss mit.
class Spielwerk {
  Spielwerk(this.partie, this.ohr, {this.geduldig = false, this.selbst = false, this.kurbel, bool hakt = false, double publikum = 0.55}) {
    _publikum = publikum;
    tempo = kurbel == null ? partie.wunsch(0) : 0;
    if (kurbel != null && hakt) _haken = _verhaken();
  }

  final Partie partie;
  final Kinoohr ohr;
  final Kurbel? kurbel;

  /// Wo der Film klemmt, in Schlägen.
  List<double> _haken = const [];

  /// Zum Lösen eine gute halbe Umdrehung zurück.
  static const _zumLoesen = 0.6;

  /// Etwa alle zwanzig Sekunden, aber nie dort, wo gerade etwas Besonderes geschieht.
  List<double> _verhaken() {
    final aus = <double>[], s = partie.szene, je = partie.blatt.tempo / 60;
    for (var m = 15 * je; m < partie.laenge - 6 * je; m += 21 * je) {
      for (var um = 0.0; um < 6 * je; um++) {
        final p = (m + um).floorToDouble() + 0.5;
        final frei = s.pausen.every((x) => p < partie.musik(x.$1) - 3 || p > partie.musik(x.$2) + 3) &&
            s.wirbel.every((x) => p < partie.musik(x.$1) - 3 || p > partie.musik(x.$2) + 3) &&
            s.akzente.every((x) => (p - partie.musik(x.$1)).abs() > 1.6);
        if (!frei) continue;
        if (p < partie.laenge - 6) aus.add(p);
        break;
      }
    }
    return aus;
  }

  /// Wie weit sich der Film schon gelöst hat, null, wenn nichts klemmt.
  double? get klemme => kurbel?.klemmt ?? false ? (kurbel!.zurueck / _zumLoesen).clamp(0.0, 1.0) : null;

  /// Nichts brennt, und niemand murrt, wenn es steht.
  final bool geduldig;

  /// Das Klavier spielt von selbst (Walzenklavier).
  final bool selbst;

  /// Wo die Musik ist, in Schlägen. Beginnt etwas davor, damit man die ersten Noten kommen sieht.
  double pos = -4;

  /// Schläge in der Sekunde.
  late double tempo;

  int _n = 0, _m = 0;
  double _wartet = 0, _seitTreffer = 0, _letzterSchlag = double.nan;

  /// Der Griff, dessen zweite Hälfte noch fehlt oder der gehalten wird.
  Griff? haelt;
  bool _gedrueckt = false;
  double _tremolo = 0, _verbrannt = 0;

  late double _publikum;

  /// Stimmung im Saal, 0 bis 1.
  double get publikum => _publikum;

  int treffer = 0, glatt = 0, patzer = 0, kette = 0, besteKette = 0;
  double _tempoGut = 0, _tempoZeit = 0;

  /// Film brennt gerade durch: 0 bis 1.
  double brand = 0;

  bool get fertig => pos >= partie.laenge;
  bool get steht => _wartet > 0.05;
  double get wartet => _wartet;
  Griff? get naechster => _n < partie.griffe.length ? partie.griffe[_n] : null;
  int get stelle => _n;

  /// 1 heißt genau richtig, darunter zu langsam.
  double get fahrt => tempo / partie.wunsch(pos);

  bool get inStille => partie.szene.pausen.any((p) => pos >= partie.musik(p.$1) - 0.1 && pos < partie.musik(p.$2) - 0.3);

  void _stimmung(double um) => _publikum = (_publikum + um).clamp(0.0, 1.0);

  /// [dt] Sekunden vergehen.
  void ticke(double dt) {
    if (fertig) return;
    if (_verbrannt > 0) {
      _verbrannt -= dt;
      brand = (1 - _verbrannt / 2.2).clamp(0.0, 1.0);
      if (_verbrannt <= 0) _klebe();
      return;
    }
    if (kurbel case final k?) return _tickeMit(k, dt);
    _seitTreffer += dt;
    final g = naechster, h = haelt;
    var neu = pos + tempo * dt;
    if (h != null) {
      // Ein Wirbel: solange die Taste unten ist, geht es weiter.
      if (_gedrueckt || selbst) {
        _tremolo += dt;
        while (_tremolo > 0.075) {
          _tremolo -= 0.075;
          _wirbelnd = !_wirbelnd;
          for (final t in h.toene) {
            ohr.klinge(_wirbelnd ? t.midi : t.midi - 12, 0.34 + 0.4 * ((pos - h.schlag) / h.halten).clamp(0.0, 1.0));
          }
        }
        if (neu >= h.schlag + h.halten) {
          haelt = null;
          _stimmung(0.03);
          _letzterSchlag = double.nan;
        }
        _wartet = 0;
      } else {
        neu = pos;
        _warte(dt);
      }
    } else if (g != null && neu >= g.schlag) {
      neu = math.max(pos, g.schlag);
      if (selbst) {
        _treffe(g, 0);
      } else {
        _warte(dt);
      }
    } else {
      _wartet = 0;
    }
    _begleite(neu);
    pos = neu;
    if (pos >= 0 && !steht) {
      final f = fahrt, gut = f > 0.86 && f < 1.17;
      _tempoZeit += dt;
      if (gut) _tempoGut += dt;
      if (!gut && !selbst) _stimmung(-0.014 * dt);
    }
    if (g == null && haelt == null && pos >= partie.laenge) pos = partie.laenge;
  }

  /// Der Film hängt an der Kurbel, die Noten laufen mit, ob jemand trifft oder nicht.
  void _tickeMit(Kurbel k, double dt) {
    k.ticke(dt);
    if (k.klemmt) {
      tempo = 0;
      _warte(dt);
      if (k.zurueck < _zumLoesen) return;
      k.loese();
      _wartet = 0;
      _stimmung(0.05);
      ohr.weiter();
      return;
    }
    // Eine ruhige Hand: Nah am Wunsch zieht es zum Wunsch hin, sonst wäre kein Takt zu halten.
    final grund = partie.blatt.tempo / 60, w = partie.wunsch(pos) / grund;
    k._zeige(w, dt);
    var r = math.max(0.0, k.fahrt) / Kurbel.soll / w;
    if (r > 0.82 && r < 1.2) {
      r = 1 + (r - 1) * 0.35;
    }
    tempo = grund * w * r.clamp(0.0, 2.2);
    if (r < 0.14) {
      tempo = 0;
      // Vor dem ersten Schlag darf man die Kurbel erst suchen.
      if (pos > 0.1) _warte(dt);
      return;
    }
    var neu = pos + tempo * dt;
    if (_haken.isNotEmpty && neu >= _haken.first) {
      pos = _haken.removeAt(0);
      k.klemme();
      _wartet = 0;
      ohr.klemmt();
      return;
    }
    if (haelt case final h?) {
      if (_gedrueckt || selbst) {
        _tremolo += dt;
        while (_tremolo > 0.075) {
          _tremolo -= 0.075;
          _wirbelnd = !_wirbelnd;
          for (final t in h.toene) {
            ohr.klinge(_wirbelnd ? t.midi : t.midi - 12, 0.34 + 0.4 * ((pos - h.schlag) / h.halten).clamp(0.0, 1.0));
          }
        }
      } else {
        _stimmung(-0.05 * dt);
      }
      if (neu >= h.schlag + h.halten) {
        if (_gedrueckt || selbst) _stimmung(0.03);
        haelt = null;
      }
    }
    while (naechster != null) {
      final g = naechster!;
      if (selbst) {
        if (neu < g.schlag) break;
        _treffe(g, 0);
      } else if (geduldig) {
        // Der Film nimmt Rücksicht und rückt nicht weiter, bis die Note da war.
        neu = math.min(neu, g.schlag);
        break;
      } else {
        if ((neu - g.schlag) / tempo < _spaet) break;
        _verpasse(g);
      }
    }
    _wartet = 0;
    _begleite(neu);
    pos = neu;
    if (pos >= 0) {
      final f = fahrt, gut = f > 0.86 && f < 1.17;
      _tempoZeit += dt;
      if (gut) _tempoGut += dt;
      if (!gut) _stimmung(-0.02 * dt);
    }
    if (naechster == null && haelt == null && pos >= partie.laenge) pos = partie.laenge;
  }

  /// So viele Sekunden nach dem Schlag gilt eine Note noch.
  static const _spaet = 0.34;

  void _verpasse(Griff g) {
    patzer++;
    kette = 0;
    _stimmung(-0.012);
    _n++;
    // Was im Film geschieht, geschieht auch ohne Klavier.
    if (g.akzent != null) ohr.anschlag(g, Guete.daneben);
  }

  /// Während vorn nichts geht, hält das Klavier den Saal bei Laune: abwechselnd zwei Tasten, ein Zittern aus
  /// lauter kleinen Terzen.
  void _ueberbruecke(int bahn) {
    if (bahn == _bruecke) return;
    _bruecke = bahn;
    final grund = 54 + (partie.blatt.links.isEmpty ? 0 : partie.blatt.links.first.midi % 3);
    ohr.klinge(grund + bahn * 3, 0.7);
    ohr.klinge(grund + 12 + bahn * 3, 0.5);
    _wartet = math.max(0, _wartet - 0.55);
    _stimmung(0.003);
  }

  int? _bruecke;

  bool _wirbelnd = false;

  void _begleite(double bis) {
    final mit = partie.mit;
    while (_m < mit.length && mit[_m].schlag < bis + 1e-6) {
      final t = mit[_m++];
      // Was übersprungen wurde, klingt nicht nach.
      if (bis - t.schlag < 0.6) ohr.klinge(t.midi, t.laut);
    }
  }

  void _warte(double dt) {
    _wartet += dt;
    if (geduldig) return;
    if (_wartet > 0.6 && pos > 0.1) _stimmung(-0.05 * dt);
    if (_wartet > 4.5 && pos > 0.1) {
      _verbrannt = 2.2;
      kette = 0;
      _stimmung(-0.08);
      ohr.brennt();
    }
  }

  /// Der Vorführer hat geklebt: Es geht ein paar Takte vorher weiter.
  void _klebe() {
    brand = 0;
    _wartet = 0;
    final takt = partie.blatt.takt, ab = math.max(0.0, ((pos - 2 * takt) / takt).floor() * takt);
    pos = ab - 2;
    haelt = null;
    _n = partie.griffe.indexWhere((g) => g.schlag >= ab - 0.01);
    if (_n < 0) _n = partie.griffe.length;
    _m = partie.mit.indexWhere((t) => t.schlag >= ab - 0.01);
    if (_m < 0) _m = partie.mit.length;
    tempo = kurbel == null ? partie.wunsch(ab) : 0;
    kurbel?.loese();
    kurbel?.ruhe();
    _letzterSchlag = double.nan;
    ohr.weiter();
  }

  /// Eine Taste geht hinunter.
  void druecke(int bahn) {
    if (fertig || _verbrannt > 0 || selbst) return;
    if (kurbel?.klemmt ?? false) return _ueberbruecke(bahn);
    if (haelt case final h?) {
      if (h.bahn == bahn) _gedrueckt = true;
      return;
    }
    final g = naechster;
    if (g == null || inStille && g.schlag - pos > 0.8) {
      if (inStille) {
        _stimmung(-0.05);
        ohr.inDieStille();
      } else {
        ohr.daneben(bahn);
      }
      return;
    }
    // Wie weit daneben, in Sekunden: vor dem Schlag negativ.
    final ab = kurbel != null ? (pos - g.schlag) / math.max(tempo, partie.wunsch(g.schlag) * 0.4) : _wartet > 0 ? _wartet : (pos - g.schlag) / tempo;
    if (ab < -0.42) {
      // Viel zu früh: Das war eine andere Note.
      _patze(bahn);
      return;
    }
    if (bahn != g.bahn) {
      _patze(bahn);
      return;
    }
    _gedrueckt = true;
    _treffe(g, ab);
  }

  void lasse(int bahn) {
    if (haelt?.bahn == bahn || haelt == null) _gedrueckt = false;
  }

  void _patze(int bahn) {
    patzer++;
    kette = 0;
    _stimmung(-0.022);
    ohr.daneben(bahn);
  }

  void _treffe(Griff g, double ab) {
    // Der Film folgt den Fingern: Aus dem Abstand der Anschläge wird das neue Tempo.
    final allein = kurbel == null;
    if (allein && !selbst && !_letzterSchlag.isNaN && _seitTreffer > 0.05) {
      final weite = g.schlag - _letzterSchlag, eben = weite / _seitTreffer;
      final zug = (0.34 * math.sqrt(weite.clamp(0.25, 2.0))).clamp(0.0, 0.5);
      tempo += (eben - tempo) * zug;
    }
    final w = partie.wunsch(g.schlag);
    if (allein && selbst) {
      tempo += (w - tempo) * 0.2;
    } else if (allein && _seitTreffer > 1.6 / w) {
      // Nach einer langen Note zieht es sacht zum Wunschtempo zurück.
      tempo += (w - tempo) * 0.12;
    }
    if (allein) tempo = tempo.clamp(w * 0.5, w * 1.75);
    _letzterSchlag = g.schlag;
    _seitTreffer = 0;
    _wartet = 0;
    // Wer einer fremden Kurbel folgt, bekommt etwas mehr Luft.
    final a = ab.abs() * (allein ? 1 : 0.75), was = selbst || a < 0.075 ? Guete.glatt : a < 0.16 ? Guete.gut : Guete.holprig;
    treffer++;
    if (was == Guete.glatt) glatt++;
    if (was == Guete.holprig) {
      kette = 0;
    } else {
      besteKette = math.max(besteKette, ++kette);
    }
    _stimmung(switch (was) { Guete.glatt => 0.011, Guete.gut => 0.006, _ => -0.006 } * (partie.passung >= 2 ? 1 : partie.passung == 1 ? 0.6 : 0.25) + (g.akzent == null ? 0 : 0.02));
    // Wer das falsche Blatt spielt, kann noch so gut spielen.
    final deckel = const [0.42, 0.68, 0.9, 1.0][partie.passung];
    if (_publikum > deckel) _publikum = math.max(deckel, _publikum - 0.02);
    if (allein) {
      _begleite(g.schlag);
      pos = g.schlag;
    }
    for (final t in g.toene) {
      ohr.klinge(t.midi, g.akzent == null ? 0.95 : 1.15);
    }
    if (g.akzent != null) {
      for (final t in g.toene) {
        ohr.klinge(t.midi - 12, 0.9);
        ohr.klinge(t.midi - 24, 0.8);
      }
    }
    ohr.anschlag(g, was);
    if (g.halten > 0) {
      haelt = g;
      _tremolo = 0;
    }
    _n++;
  }

  // --- Zeugnis ---------------------------------------------------------------------

  /// Wie sauber gespielt wurde, 0 bis 1.
  double get sauber {
    final n = treffer + patzer;
    return n == 0 ? 0 : ((glatt + (treffer - glatt) * 0.6) / n).clamp(0.0, 1.0);
  }

  /// Wie lange der Film im richtigen Tempo lief, 0 bis 1.
  double get imTempo => _tempoZeit <= 0 ? 0 : _tempoGut / _tempoZeit;

  /// Note der Szene, 0 bis 1. Zu zweit zählt die Kurbel so viel wie das Klavier.
  double get note {
    final passt = const [0.0, 0.45, 0.85, 1.0][partie.passung];
    if (kurbel != null) return (0.33 * (selbst ? imTempo : sauber) + 0.33 * imTempo + 0.34 * passt).clamp(0.0, 1.0);
    return (0.42 * sauber + 0.23 * imTempo + 0.35 * passt).clamp(0.0, 1.0);
  }
}
