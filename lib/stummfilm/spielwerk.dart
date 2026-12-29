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
}

/// Die Kurbel: Der Film läuft so schnell, wie gespielt wird, und steht, wenn niemand
/// spielt. Kennt nur Schläge und Sekunden, kein Bild und keinen Ton.
class Spielwerk {
  Spielwerk(this.partie, this.ohr, {this.geduldig = false, this.selbst = false, double publikum = 0.55}) {
    _publikum = publikum;
    tempo = partie.wunsch(0);
  }

  final Partie partie;
  final Kinoohr ohr;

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
    tempo = partie.wunsch(ab);
    _letzterSchlag = double.nan;
    ohr.weiter();
  }

  /// Eine Taste geht hinunter.
  void druecke(int bahn) {
    if (fertig || _verbrannt > 0 || selbst) return;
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
    final ab = _wartet > 0 ? _wartet : (pos - g.schlag) / tempo;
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
    if (!selbst && !_letzterSchlag.isNaN && _seitTreffer > 0.05) {
      final weite = g.schlag - _letzterSchlag, eben = weite / _seitTreffer;
      final zug = (0.34 * math.sqrt(weite.clamp(0.25, 2.0))).clamp(0.0, 0.5);
      tempo += (eben - tempo) * zug;
    }
    final w = partie.wunsch(g.schlag);
    if (selbst) {
      tempo += (w - tempo) * 0.2;
    } else if (_seitTreffer > 1.6 / w) {
      // Nach einer langen Note zieht es sacht zum Wunschtempo zurück.
      tempo += (w - tempo) * 0.12;
    }
    tempo = tempo.clamp(w * 0.5, w * 1.75);
    _letzterSchlag = g.schlag;
    _seitTreffer = 0;
    _wartet = 0;
    final a = ab.abs(), was = selbst || a < 0.075 ? Guete.glatt : a < 0.16 ? Guete.gut : Guete.holprig;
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
    _begleite(g.schlag);
    pos = g.schlag;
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

  /// Note der Szene, 0 bis 1.
  double get note => (0.42 * sauber + 0.23 * imTempo + 0.35 * const [0.0, 0.45, 0.85, 1.0][partie.passung]).clamp(0.0, 1.0);
}
