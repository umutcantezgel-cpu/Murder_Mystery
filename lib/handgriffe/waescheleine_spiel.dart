import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Scherenschnitt. Er hängt an der Leine, liegt im Sand oder ist gerade in der Hand.
class Leinenbild {
  Leinenbild(Map<String, Object?> j, this.nr) : wer = '${j['wer'] ?? ''}', text = '${j['text'] ?? ''}';

  final int nr;

  /// Wen er zeigt.
  final String wer;

  /// Was darauf zu sehen ist, oder was hinten draufsteht.
  final String text;

  /// Schon einmal angefasst: Der Sand ist herunter.
  bool frei = false;

  /// Das Gesicht liegt oben. Sonst sieht man die Rückseite.
  bool vorn = true;

  /// Hängt richtig.
  bool haengt = false;

  /// Wie weit es umgedreht ist: null zeigt das Gesicht, eins die Rückseite. Dazu, wie lange es schon hängt oder frei ist.
  double dreht = 0, seit = 99;

  /// Wem man es schon hingehalten hat.
  final probiert = <int>{};
}

enum Leinenlaune { wartet, froh, nein, redet }

/// Jemand vor seinem Zelt.
class Leinengast {
  Leinengast(Map<String, Object?> j, this.nr) : id = '${j['wer'] ?? j['name']}', name = '${j['name'] ?? ''}', vor = '${j['vor'] ?? ''}', nein = '${j['nein'] ?? ''}', dank = '${j['dank'] ?? ''}';

  final int nr;
  final String id, name;

  /// Was jemand von sich aus erzählt, was er zu einem fremden Bild sagt und was zu seinem eigenen.
  final String vor, nein, dank;

  Leinenlaune laune = Leinenlaune.wartet;
  double seit = 9;

  void werde(Leinenlaune l) {
    laune = l;
    seit = 0;
  }
}

/// `wenden`: Alle hängen, man dreht eins nach dem anderen um. `boe`: Der Wind reißt sie herunter. `haengen`: Jedes kommt wieder an die Leine.
enum Leinenphase { wenden, boe, haengen, geschafft }

enum Leinensagt { gewendet, boe, landet, nimmt, legt, herum, passt, nein, redet, tipp, geschafft }

/// Bilder an einer Wäscheleine: jedes vor das Zelt hängen, vor das es gehört.
/// Mit `umdrehen` hängen sie zuerst mit dem Gesicht nach vorn, und man liest erst gegen den Wind, was hinten steht.
class LeinenSpiel extends ChangeNotifier {
  LeinenSpiel(this.szene) {
    leute = [for (final (i, p) in szene.liste('leute').indexed) Leinengast(p, i)];
    bilder = [for (final (i, b) in szene.liste('bilder').indexed) Leinenbild(b, i)];
    phase = umdrehen ? Leinenphase.wenden : Leinenphase.haengen;
  }

  final Map<String, Object?> szene;
  late final bool umdrehen = szene['umdrehen'] == true;

  /// Was hinten steht, tut denen weh, die es lesen.
  late final bool ernst = szene['ernst'] == true;
  late final List<Leinengast> leute;
  late final List<Leinenbild> bilder;
  late Leinenphase phase;

  /// Was man in der Hand hat.
  Leinenbild? hand;

  /// Das Bild, um das es zuletzt ging, und bei wem.
  Leinenbild? zuletzt;
  Leinengast? wer;
  int fehler = 0, tipps = 0, geschaut = 0;

  /// Sekunden in dieser [phase].
  double seit = 0;

  Leinenbild? glimmt;
  Leinengast? glimmtBei;

  /// So lange fliegen sie, und so lange bleibt nach dem letzten Umdrehen Zeit zum Lesen.
  static const flug = 2.4, lesezeit = 4.2;

  bool get geschafft => phase == Leinenphase.geschafft;
  int get erledigt => phase == Leinenphase.wenden ? gelesen : bilder.where((b) => b.haengt).length;
  int get gelesen => bilder.where((b) => !b.vorn).length;
  bool get fliegt => phase == Leinenphase.boe;
  Leinengast gast(Leinenbild b) => leute.firstWhere((p) => p.id == b.wer, orElse: () => leute.first);
  Leinenbild? bild(Leinengast p) => bilder.where((b) => b.wer == p.id).firstOrNull;
  Iterable<Leinenbild> get liegen => bilder.where((b) => !b.haengt);

  /// Ein Bild an der Leine umdrehen und lesen. Wer es noch einmal antippt, liest es noch einmal.
  void wende(Leinenbild b, void Function(Leinensagt) sag) {
    if (phase != Leinenphase.wenden) return;
    zuletzt = b;
    glimmt = null;
    final letztes = b.vorn && gelesen == bilder.length - 1;
    if (b.vorn) {
      b
        ..vorn = false
        ..seit = 0;
      gast(b).werde(Leinenlaune.redet);
      if (letztes) seit = 0;
    }
    sag(Leinensagt.gewendet);
    notifyListeners();
  }

  void nimm(Leinenbild b, void Function(Leinensagt) sag) {
    if (phase != Leinenphase.haengen || b.haengt) return;
    if (hand != b) hand?.vorn = !umdrehen;
    zuletzt = hand = b;
    if (!b.frei) {
      b
        ..frei = true
        ..seit = 0;
    }
    if (glimmt != b) glimmt = glimmtBei = null;
    sag(Leinensagt.nimmt);
    notifyListeners();
  }

  void lege(void Function(Leinensagt) sag) {
    if (hand == null) return;
    hand!.vorn = !umdrehen;
    hand = null;
    sag(Leinensagt.legt);
    notifyListeners();
  }

  /// In der Hand umdrehen: Wer nicht raten mag, sieht nach, wer darauf ist.
  void herum(void Function(Leinensagt) sag) {
    if (hand == null || !umdrehen) return;
    hand!.vorn = !hand!.vorn;
    if (hand!.vorn) geschaut++;
    zuletzt = hand;
    sag(Leinensagt.herum);
    notifyListeners();
  }

  void haenge(Leinenbild b, Leinengast p, void Function(Leinensagt) sag) {
    if (phase != Leinenphase.haengen || b.haengt) return;
    zuletzt = b;
    wer = p;
    if (b.wer != p.id) {
      if (bild(p)?.haengt != true) fehler++;
      b.probiert.add(p.nr);
      p.werde(Leinenlaune.nein);
      sag(Leinensagt.nein);
      notifyListeners();
      return;
    }
    hand = glimmt = glimmtBei = null;
    b
      ..haengt = true
      ..vorn = !umdrehen
      ..seit = 0;
    p.werde(Leinenlaune.froh);
    sag(Leinensagt.passt);
    if (liegen.isEmpty) {
      phase = Leinenphase.geschafft;
      seit = 0;
      sag(Leinensagt.geschafft);
    }
    notifyListeners();
  }

  void rede(Leinengast p, void Function(Leinensagt) sag) {
    wer = p;
    p.werde(Leinenlaune.redet);
    sag(Leinensagt.redet);
    notifyListeners();
  }

  /// Erst leuchtet das nächste Bild und wo es hingehört, dann hängt es von selbst.
  void tipp(void Function(Leinensagt) sag) {
    switch (phase) {
      case Leinenphase.wenden:
        final b = bilder.where((b) => b.vorn).firstOrNull;
        if (b == null) return _wehe(sag);
        tipps++;
        if (glimmt == b) return wende(b, sag);
        glimmt = b;
        sag(Leinensagt.tipp);
      case Leinenphase.haengen:
        final b = hand ?? liegen.first, p = gast(b);
        tipps++;
        if (glimmt == b && glimmtBei == p) {
          if (hand != b) nimm(b, (_) {});
          return haenge(b, p, sag);
        }
        glimmt = b;
        glimmtBei = p;
        sag(Leinensagt.tipp);
      case Leinenphase.boe || Leinenphase.geschafft:
        return;
    }
    notifyListeners();
  }

  void _wehe(void Function(Leinensagt) sag) {
    phase = Leinenphase.boe;
    seit = 0;
    for (final b in bilder) {
      b
        ..frei = false
        ..seit = 0;
    }
    sag(Leinensagt.boe);
    notifyListeners();
  }

  void schritt(double dt, void Function(Leinensagt) sag) {
    seit += dt;
    for (final b in bilder) {
      final ziel = b.vorn ? 0.0 : 1.0;
      b
        ..dreht = ziel > b.dreht ? math.min(ziel, b.dreht + dt * 2.6) : math.max(ziel, b.dreht - dt * 2.6)
        ..seit += dt;
    }
    for (final p in leute) {
      p.seit += dt;
      if (p.laune != Leinenlaune.wartet && p.seit > 2.6) p.werde(Leinenlaune.wartet);
    }
    if (phase == Leinenphase.wenden && gelesen == bilder.length && seit > lesezeit) _wehe(sag);
    if (phase == Leinenphase.boe && seit > flug) {
      phase = Leinenphase.haengen;
      seit = 0;
      sag(Leinensagt.landet);
      notifyListeners();
    }
  }

  HandgriffErgebnis get ergebnis {
    final n = fehler + tipps + geschaut;
    return HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (n > 2 ? 1 : 0) - (n > 6 ? 1 : 0)), gefunden: const {});
  }
}
