import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wohin man bei jemandem horcht (mit dem Hörrohr) oder schaut (mit der Lupe).
enum Sprechort {
  herz,
  lunge,
  bauch,
  stirn,
  augen,
  ohr,
  hand;

  bool get horcht => index <= bauch.index;
}

/// Ein Herz schlägt zu diesen Zeiten (Sekunden, Stärke), nach der letzten Zahl fängt es von vorn an.
const herztakte = <String, (List<(double, double)>, double)>{
  'ok': ([(0, 1), (0.26, 0.7)], 1.1),
  'leise': ([(0, 0.55), (0.3, 0.35)], 1.5),
  'stolpert': ([(0, 1), (0.26, 0.7), (1.0, 0.9), (1.26, 0.6), (2.6, 1), (2.8, 0.8), (3.0, 0.6)], 4.0),
  'galoppiert': ([(0, 1), (0.13, 0.6), (0.27, 0.75)], 0.55),
  'walzer': ([(0, 1), (0.42, 0.5), (0.84, 0.5)], 1.26),
  'huepft': ([(0, 0.8), (0.2, 1), (0.9, 0.8), (1.04, 0.6), (1.18, 1)], 1.8),
};

/// Was man an einer Stelle findet: ein Bild, ein Geräusch, ein Satz.
class Sprechbefund {
  Sprechbefund(Map<String, Object?> j) : ort = Sprechort.values.asNameMap()[j.text('wo')] ?? Sprechort.herz, art = j.text('ist', 'ok'), text = j.text('text');

  final Sprechort ort;
  final String art, text;
}

/// Jemand auf dem Stuhl. [tut] verrät ihn schon ohne Hörrohr.
class Sprechgast {
  Sprechgast(Map<String, Object?> j)
    : wer = j.text('wer'),
      name = j.text('name'),
      tut = j.text('tut'),
      sagt = j.text('sagt'),
      aussehen = j['aussehen'],
      befunde = [for (final b in j.liste('befunde')) Sprechbefund(b)];

  final String wer, name, tut, sagt;
  final Object? aussehen;
  final List<Sprechbefund> befunde;
  final gesehen = <Sprechort>{};

  /// Welche Karteikarte an ihm hängt.
  int? karte;
  bool gegruesst = false;

  Sprechbefund? an(Sprechort? o) => befunde.where((b) => b.ort == o).firstOrNull;
}

/// Eine Karteikarte ohne Namen.
class Sprechkarte {
  Sprechkarte(Map<String, Object?> j) : text = j.text('text'), wem = j.text('wem');

  final String text, wem;
  final versucht = <int>{};
  bool fertig = false;
}

enum Sprechsagt { setzt, horcht, befund, blaettert, passt, nein, geschafft }

/// Karteikarten ohne Namen und lauter Leute, denen angeblich nichts fehlt: abhorchen, hinsehen, jedem die richtige Karte geben. Siehe docs/HANDGRIFFE.md, `sprechstunde`.
class SprechSpiel extends ChangeNotifier {
  SprechSpiel(Map<String, Object?> szene) : gaeste = [for (final j in szene.liste('patienten')) Sprechgast(j)], karten = [for (final j in szene.liste('kartei')) Sprechkarte(j)];

  final List<Sprechgast> gaeste;
  final List<Sprechkarte> karten;

  /// Wer auf dem Stuhl sitzt, wer davor dort saß, und welche Karte oben liegt.
  int sitzt = 0, davor = -1, karte = 0, fehler = 0, tipps = 0;

  /// Wo Hörrohr oder Lupe gerade sind.
  Sprechort? ort;
  double seitSitzt = 0, seitOrt = 0, seitEnde = 0, seitPasst = 9, stille = 0;
  bool _anfang = true;

  /// Bei wem und welcher Karte ein Tipp leuchtet.
  int? glimmt;

  static const horchzeit = 1.5, wechsel = 0.55;

  Sprechgast get gast => gaeste[sitzt];
  Sprechbefund? get befund => gast.an(ort);
  int get erledigt => gaeste.where((g) => g.karte != null).length;
  bool get fertig => gaeste.isNotEmpty && erledigt == gaeste.length;
  bool get sitztFest => seitSitzt > wechsel;

  void _neu() => notifyListeners();

  void beginne(void Function(Sprechsagt) sag) {
    if (!_anfang || gaeste.isEmpty) return;
    _anfang = false;
    sag(Sprechsagt.setzt);
  }

  void laut() => stille = 0;

  /// Bittet jemanden auf den Stuhl.
  void setze(int i, void Function(Sprechsagt) sag) {
    if (i < 0 || i >= gaeste.length || fertig) return;
    laut();
    if (i != sitzt) {
      davor = sitzt;
      sitzt = i;
      seitSitzt = 0;
    }
    ort = null;
    seitOrt = 0;
    if (glimmt != null && gaeste[i].wer != karten[glimmt!].wem) glimmt = null;
    sag(Sprechsagt.setzt);
    _neu();
  }

  /// Setzt das Hörrohr oder die Lupe an.
  void untersuche(Sprechort? o, void Function(Sprechsagt) sag) {
    if (fertig || o == ort) return;
    laut();
    if (o != null && gast.an(o) == null) return;
    ort = o;
    seitOrt = 0;
    if (o != null) sag(Sprechsagt.horcht);
    _neu();
  }

  void blaettere(int um, void Function(Sprechsagt) sag) {
    if (fertig) return;
    laut();
    final offen = [for (var i = 0; i < karten.length; i++) if (!karten[i].fertig) i];
    if (offen.length < 2) return;
    karte = offen[(offen.indexOf(karte) + um) % offen.length];
    glimmt = null;
    sag(Sprechsagt.blaettert);
    _neu();
  }

  /// Hängt die oberste Karte an den, der gerade sitzt.
  void hefte(void Function(Sprechsagt) sag) {
    if (fertig || gast.karte != null || karten[karte].fertig) return;
    laut();
    final k = karten[karte], g = gast;
    if (k.wem != g.wer) {
      if (k.versucht.add(sitzt)) fehler++;
      sag(Sprechsagt.nein);
      return _neu();
    }
    k.fertig = true;
    g.karte = karte;
    glimmt = null;
    ort = null;
    seitPasst = 0;
    sag(Sprechsagt.passt);
    if (fertig) {
      seitEnde = 0;
    } else {
      karte = _naechste(karte);
    }
    _neu();
  }

  int _naechste(int von) {
    for (var d = 1; d <= karten.length; d++) {
      final i = (von + d) % karten.length;
      if (!karten[i].fertig) return i;
    }
    return von;
  }

  /// Nach einer falschen Karte liegt gleich die nächste oben, die hier noch niemand probiert hat.
  void weiterNachFehler() {
    for (var d = 1; d <= karten.length; d++) {
      final i = (karte + d) % karten.length;
      if (!karten[i].fertig && !karten[i].versucht.contains(sitzt)) {
        karte = i;
        return _neu();
      }
    }
  }

  /// Der erste Tipp zeigt, zu wem die oberste Karte gehört, der nächste bittet ihn auf den Stuhl, der übernächste hängt sie an.
  void tipp(void Function(Sprechsagt) sag) {
    if (fertig) return;
    laut();
    tipps++;
    if (glimmt == null) {
      glimmt = karte;
    } else if (gemeint != sitzt) {
      setze(gemeint, sag);
    } else {
      hefte(sag);
    }
    _neu();
  }

  int get gemeint => glimmt == null ? -1 : gaeste.indexWhere((g) => g.wer == karten[glimmt!].wem);

  void schritt(double dt, void Function(Sprechsagt) sag) {
    seitSitzt += dt;
    seitPasst += dt;
    stille += dt;
    if (fertig) {
      final vorher = seitEnde;
      seitEnde += dt;
      if (vorher < 0.9 && seitEnde >= 0.9) sag(Sprechsagt.geschafft);
      return;
    }
    // Wer seine Karte hat, macht den Stuhl von selbst frei.
    if (gast.karte != null && seitPasst > 1.3 && seitPasst - dt <= 1.3) {
      for (var d = 1; d < gaeste.length; d++) {
        final i = (sitzt + d) % gaeste.length;
        if (gaeste[i].karte == null) {
          setze(i, sag);
          break;
        }
      }
    }
    if (ort != null) {
      final vorher = seitOrt;
      seitOrt += dt;
      if (vorher < horchzeit && seitOrt >= horchzeit) {
        gast.gesehen.add(ort!);
        sag(Sprechsagt.befund);
        _neu();
      }
    }
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: fertig, guete: (3 - (fehler + 1) ~/ 3 - tipps ~/ 4).clamp(1, 3));
}
