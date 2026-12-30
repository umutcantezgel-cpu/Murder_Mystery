import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../klang/klang.dart';
import 'film.dart';
import 'noten.dart';
import 'partie.dart';
import 'spielwerk.dart';

final Stopwatch _uhr = Stopwatch()..start();
double _spieltAnBis = 0;

/// Die ersten Takte eines Blatts, leise. Was schon klingt, darf ausklingen.
void spieleBlattAn(Blatt b) {
  final jetzt = _uhr.elapsedMilliseconds / 1000;
  if (jetzt < _spieltAnBis) return;
  final je = 60 / b.tempo, bis = math.max(b.takt * 2, 4 / je).clamp(0, b.laenge);
  _spieltAnBis = jetzt + bis * je;
  for (final (t, laut) in [for (final t in b.rechts) (t, 0.42), for (final t in b.links) (t, 0.24)]) {
    if (t.schlag < bis) Klang.instanz.taste(t.midi, art: 'kino', laut: laut * t.laut, nach: Duration(milliseconds: (t.schlag * je * 1000).round()));
  }
}

/// Wo die Vorstellung gerade ist.
enum Akt {
  /// Der Zwischentitel steht auf der Leinwand, drei Blätter liegen auf dem Pult.
  blaettern,
  spielt,

  /// Der letzte Akkord klingt aus.
  klingtAus,

  /// Beim Dreh: Die Klappe ist im Kasten, oder man spielt sie noch einmal.
  klappe,
  vorbei,
}

/// Was der Saal gerade zeigt.
enum Regung { still, lacht, staunt, unruhig, klatscht }

/// Ein Film von der ersten bis zur letzten Szene, mit dir am Klavier.
class Vorstellung extends ChangeNotifier implements Kinoohr {
  Vorstellung({required this.szenen, required this.blaetter, required this.stufe, this.geduldig = false, this.selbst = false, this.stumm = false, this.erstes = false, bool zuZweit = false}) : kurbel = zuZweit ? Kurbel() : null;

  final List<Szene> szenen;
  final Map<String, Blatt> blaetter;
  final Stufe stufe;
  final bool geduldig, selbst;

  /// Zu zweit: Jemand dreht, jemand spielt.
  final Kurbel? kurbel;

  /// Zum ersten Mal am Kinoklavier: Bei den ersten Noten steht dabei, was zu tun ist.
  final bool erstes;

  /// Für Proben: kein Klang.
  final bool stumm;

  int nr = 0;
  Akt akt = Akt.blaettern;
  Spielwerk? werk;

  /// Blatt und Note je Szene.
  final List<(String, double)> zeugnis = [];

  /// Welche Taste zuletzt wie getroffen wurde und wann ([zeit]).
  final Map<int, (double, Guete)> letzte = {};
  final Set<int> gedrueckt = {};

  /// Sekunden seit dem Anfang; steht, solange [pause] gilt.
  double zeit = 0;
  bool pause = false;

  Regung regung = Regung.still;
  double regungSeit = -9;

  /// Wann im Film zuletzt etwas geschah.
  double akzentSeit = -9;
  double _publikum = 0.55, _seitKarte = 0, _aus = 0;
  bool _gemurrt = false, _urteil = false;

  /// Beim Dreh steht erst mit dem Blatt fest, was geschieht.
  Szene? _gedreht;
  Szene get szene => _gedreht ?? szenen[nr];
  bool get dreht => szenen[nr].drehbuch;

  /// Die Klappe, die eben gespielt wurde.
  Klappe get klappe => szenen[nr].klappe(zeugnis.last.$1);

  /// Welche Klappen gerade eben gespielt wurden, auch die verworfenen.
  final List<(int, String)> gespielt = [];
  double get publikum => werk?.publikum ?? _publikum;

  /// Der Schlag, den der Film gerade zeigt.
  double get filmschlag => werk == null ? 0 : werk!.partie.film(werk!.pos);

  List<Blatt> get pult => [for (final b in szenen[nr].pult) blaetter[b] ?? (throw FormatException('Blatt: $b'))];

  void _ton(String name, {double laut = 1, double lage = 0}) {
    if (!stumm) Klang.instanz.spiele(name, laut: laut, lage: lage);
  }


  /// Die ersten Takte leise anspielen, um zu hören, was das für ein Blatt ist.
  void spieleAn(int i) {
    if (akt == Akt.blaettern && !stumm) spieleBlattAn(pult[i]);
  }

  /// Ein Blatt kommt aufs Pult, und es geht los.
  void waehle(int i) {
    if (akt != Akt.blaettern || i < 0 || i >= szenen[nr].pult.length) return;
    final b = pult[i];
    _gedreht = dreht ? szenen[nr].gedreht(b.id) : null;
    _ton('blatt');
    _publikum = publikum;
    werk = Spielwerk(Partie(szene, b, stufe), this, geduldig: geduldig, selbst: selbst, kurbel: kurbel?..ruhe(), hakt: nr > 0, publikum: math.max(0.35, _publikum * 0.7 + 0.18));
    _urteil = false;
    akt = Akt.spielt;
    notifyListeners();
  }

  void ticke(double dt) {
    if (pause) return;
    zeit += dt;
    final w = werk;
    switch (akt) {
      case Akt.blaettern:
        _seitKarte += dt;
        if (_seitKarte > 14 && !geduldig && !_gemurrt) {
          _gemurrt = true;
          _rege(Regung.unruhig, 'kino_raunt');
        }
      case Akt.spielt when w != null:
        w.ticke(dt);
        // Nach zwei Takten weiß der Saal, ob die Musik zum Bild passt.
        if (!_urteil && w.pos > w.partie.blatt.takt * 2.5) {
          _urteil = true;
          switch (w.partie.passung) {
            case 0:
              _rege(Regung.lacht, 'kino_lacht');
            case 3:
              _rege(Regung.staunt, 'kino_staunt', laut: 0.6);
          }
          notifyListeners();
        }
        if (w.fertig) {
          akt = Akt.klingtAus;
          _aus = 0;
          final p = w.partie, grund = p.griffe.isEmpty ? 48 : p.blatt.links.last.midi;
          for (final (i, d) in const [0, 12, 19, 24].indexed) {
            if (!stumm) Klang.instanz.taste(grund + d, art: 'kino', laut: 0.6 - i * 0.08);
          }
          zeugnis.add((p.blatt.id, w.note));
          _publikum = w.publikum;
          if (w.note > 0.8 && w.partie.passung > 1) _rege(Regung.klatscht, 'kino_klatscht');
          notifyListeners();
        }
      case Akt.klingtAus:
        _aus += dt;
        if (_aus > (regung == Regung.klatscht ? 2.4 : 1.5)) {
          if (dreht) {
            akt = Akt.klappe;
            gespielt.add((nr, zeugnis.last.$1));
            _ton('kino_klebt', laut: 0.7);
            letzte.clear();
            notifyListeners();
          } else {
            _weiter();
          }
        }
      default:
        break;
    }
  }

  void _weiter() {
    if (nr + 1 < szenen.length) {
      nr++;
      _blaettere();
    } else {
      akt = Akt.vorbei;
      _ton(note > 0.55 ? 'bunt_applaus' : 'kino_klatscht');
    }
    letzte.clear();
    notifyListeners();
  }

  void _blaettere() {
    akt = Akt.blaettern;
    _seitKarte = 0;
    _gemurrt = false;
    _gedreht = null;
    werk = null;
  }

  /// Die Klappe gilt.
  void nimm() {
    if (akt == Akt.klappe) _weiter();
  }

  /// Dieselbe Szene noch einmal, mit einem anderen Blatt.
  void nochEinmal() {
    if (akt != Akt.klappe) return;
    zeugnis.removeLast();
    _blaettere();
    notifyListeners();
  }

  void _rege(Regung r, String ton, {double laut = 0.9}) {
    regung = r;
    regungSeit = zeit;
    _ton(ton, laut: laut);
  }

  /// Um so viele Umdrehungen gedreht.
  void drehe(double um) {
    if (!pause && akt == Akt.spielt) kurbel?.drehe(um);
  }

  /// Die Kurbel mit Tasten: 0 oben, 1 rechts, 2 unten, 3 links.
  void richtung(int wohin) {
    if (!pause && akt == Akt.spielt) kurbel?.richtung(wohin);
  }

  void druecke(int bahn) {
    if (pause) return;
    gedrueckt.add(bahn);
    if (akt == Akt.spielt) werk?.druecke(bahn);
  }

  void lasse(int bahn) {
    gedrueckt.remove(bahn);
    werk?.lasse(bahn);
  }

  /// Mittel aller Szenen, 0 bis 1.
  double get note => zeugnis.isEmpty ? 0 : zeugnis.map((z) => z.$2).reduce((a, b) => a + b) / zeugnis.length;

  /// Drei Sterne für einen Abend, an dem fast alles stimmt.
  int get sterne => note >= 0.86 ? 3 : note >= 0.7 ? 2 : note >= 0.45 ? 1 : 0;

  // --- Kinoohr ---------------------------------------------------------------------

  @override
  void klinge(int midi, double laut) {
    if (!stumm) Klang.instanz.taste(midi, art: 'kino', laut: laut * 0.58, lage: ((midi - 62) / 60).clamp(-0.4, 0.4));
  }

  @override
  void anschlag(Griff g, Guete was) {
    letzte[g.bahn] = (zeit, was);
    if (g.akzent case final a?) {
      akzentSeit = zeit;
      // Hinter der Leinwand steht Poldi mit seinen Dingen.
      if (a != 'still') _ton(a, laut: 0.9);
    }
  }

  @override
  void daneben(int bahn) {
    letzte[bahn] = (zeit, Guete.daneben);
    if (!stumm) {
      Klang.instanz.taste(54 + bahn * 5, art: 'kino', laut: 0.4);
      Klang.instanz.taste(55 + bahn * 5, art: 'kino', laut: 0.34);
    }
  }

  @override
  void inDieStille() {
    if (zeit - regungSeit > 2) _rege(Regung.lacht, 'kino_lacht');
  }

  @override
  void brennt() {
    regung = Regung.unruhig;
    regungSeit = zeit;
    _ton('kino_brennt');
    notifyListeners();
  }

  @override
  void weiter() {
    kurbel?.lassLos();
    _ton('kino_an');
    notifyListeners();
  }

  @override
  void klemmt() {
    regung = Regung.unruhig;
    regungSeit = zeit;
    _ton('kino_klebt', laut: 0.9);
    notifyListeners();
  }
}
