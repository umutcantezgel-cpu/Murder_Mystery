import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Offset, Rect;

import 'handgriff.dart';

/// Eine Tapete an der Wand. Die erste sieht man, darunter kleben die älteren.
class Tapetenschicht {
  Tapetenschicht(Map<String, Object?> d) : id = d.text('id'), muster = d.text('muster', 'streifen'), farbe = d.text('farbe'), jahr = d.text('jahr'), zettel = d.text('zettel'), gut = d.text('gut');

  final String id, muster, farbe;

  /// Steht auf dem Fähnchen am Rand.
  final String jahr;

  /// Woran sich jemand erinnert. Nur die unterste hat keinen.
  final String zettel;

  /// Was gesagt wird, wenn der Zettel hängt.
  final String gut;
}

/// Ein Zettel mit einer Erinnerung, im Vorrat neben dem Loch.
class Tapetenzettel {
  Tapetenzettel(this.text, this.schicht, this.falsch);

  final String text;

  /// Zu dieser Tapete gehört er, `-1`: zu keiner.
  final int schicht;

  /// Was gesagt wird, wenn er zu keiner gehört.
  final String falsch;
  bool haengt = false;
}

/// Das Stück einer Geraden, an der sich Papier umlegt: [n] zeigt zur Ecke, an der man zieht, dort ist `p·n >= d`.
typedef Falz = ({Offset n, double d});

/// Ein Bogen Papier, den man an einer Ecke von der Wand zieht. Er legt sich immer auf halbem Weg zwischen Ecke und Finger um.
class Bogen {
  Bogen(this.feld, int ecke) : rest = [feld.topLeft, feld.topRight, feld.bottomRight, feld.bottomLeft] {
    ecken = rest[ecke % 4];
    finger = ecken;
  }

  final Rect feld;

  /// Was noch ein Stück ist, als Vieleck ohne Einbuchtung.
  List<Offset> rest;

  /// Wo die Ecke an der Wand klebte, und wohin sie gezogen ist.
  late Offset ecken, finger;

  static double _in(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;

  Falz? get falz {
    final v = ecken - finger, l = v.distance;
    if (l < 0.4) return null;
    final n = v / l;
    return (n: n, d: _in((ecken + finger) / 2, n));
  }

  /// Der Teil von [p] jenseits der Geraden ([drueben]: auf der Seite, zu der [Falz.n] zeigt).
  static List<Offset> teile(List<Offset> p, Falz f, {required bool drueben}) {
    final aus = <Offset>[];
    for (var i = 0; i < p.length; i++) {
      final a = p[i], b = p[(i + 1) % p.length], x = (_in(a, f.n) - f.d) * (drueben ? 1 : -1), y = (_in(b, f.n) - f.d) * (drueben ? 1 : -1);
      if (x >= 0) aus.add(a);
      if ((x > 0 && y < 0) || (x < 0 && y > 0)) aus.add(Offset.lerp(a, b, x / (x - y))!);
    }
    return aus;
  }

  static double flaeche(List<Offset> p) {
    var s = 0.0;
    for (var i = 0; i < p.length; i++) {
      final a = p[i], b = p[(i + 1) % p.length];
      s += a.dx * b.dy - b.dx * a.dy;
    }
    return s.abs() / 2;
  }

  List<Offset> get ab => falz == null ? const [] : teile(rest, falz!, drueben: true);
  List<Offset> get fest => falz == null ? rest : teile(rest, falz!, drueben: false);

  /// Wie viel von der Wand schon frei ist, 0 bis 1.
  double get frei => 1 - flaeche(fest) / (feld.width * feld.height);

  /// Das Umgelegte reißt ab. Weiter geht es an der Mitte der neuen Kante.
  bool reisse() {
    final f = falz;
    if (f == null) return false;
    final neu = fest, kante = [for (final p in neu) if ((_in(p, f.n) - f.d).abs() < 0.01) p];
    if (neu.length < 3 || kante.length < 2) return false;
    rest = neu;
    ecken = (kante.first + kante.last) / 2;
    finger = ecken;
    return true;
  }
}

enum Tapetending { haengt, falsch, ritsch, ab, blau, marke, geschafft }

/// Eine Wand mit dreißig Jahren Tapete: Zu jeder gehört eine Erinnerung. Hängt der richtige Zettel daran, löst sich eine Ecke,
/// und man zieht sie ab, langsam, sonst reißt sie. Unter der letzten steht etwas an der Wand.
class TapetenSpiel extends ChangeNotifier {
  TapetenSpiel(this.szene, {int samen = 7}) {
    schichten = [for (final d in szene.liste('schichten')) Tapetenschicht(d)];
    zettel = [
      for (final (i, s) in schichten.indexed)
        if (s.zettel.isNotEmpty) Tapetenzettel(s.zettel, i, ''),
      for (final u in szene.liste('uebrig')) Tapetenzettel(u.text('text'), -1, u.text('falsch')),
    ];
    // Der Zettel zur ersten Tapete soll nicht zufällig oben liegen.
    final r = math.Random(samen + schichten.length * 31 + szene.text('id').length);
    do {
      zettel.shuffle(r);
    } while (zettel.length > 2 && zettel.first.schicht == 0);
    marken = [for (final m in szene.liste('marken')) (hoch: (m['hoch'] as num? ?? 0.5).toDouble(), text: m.text('text'))];
  }

  final Map<String, Object?> szene;
  late final List<Tapetenschicht> schichten;
  late final List<Tapetenzettel> zettel;
  late final List<({double hoch, String text})> marken;

  /// Diese Tapete ist gerade die oberste.
  int oben = 0;

  /// Ihr Zettel hängt, jetzt darf man ziehen.
  bool lose = false;
  Bogen? bogen;

  int fehler = 0, risse = 0, tipps = 0, gezeigt = 0;

  /// Dieser Zettel leuchtet als Tipp.
  int? glimmt;
  bool _zieht = false, _vonSelbst = false, fertig = false;
  double _tempo = 0, _zuSchnell = 0, _seitBlau = 0;
  Offset? _letzter;
  final _neu = <Tapetending>[];

  /// Schneller als so viele Einheiten in der Sekunde hält altes Papier nicht aus.
  static const reisstBei = 150.0;

  /// Hängt so viel herunter, zieht das Gewicht den Rest mit: beim Loslassen etwas früher als beim Ziehen.
  static const faelltLos = 0.36, faelltImZug = 0.47;

  Tapetenschicht get jetzt => schichten[oben];
  bool get ganzUnten => oben == schichten.length - 1;
  Tapetenzettel? get dran => zettel.where((z) => z.schicht == oben).firstOrNull;

  /// Hängt den Zettel an die oberste Tapete. Falsch: Er fällt wieder herunter.
  bool haenge(int i) {
    if (lose || ganzUnten) return false;
    glimmt = null;
    if (zettel[i].schicht != oben) {
      fehler++;
      _neu.add(Tapetending.falsch);
      notifyListeners();
      return false;
    }
    zettel[i].haengt = true;
    lose = true;
    _neu.add(Tapetending.haengt);
    notifyListeners();
    return true;
  }

  /// Die Fläche legt fest, wo der Bogen klebt. Er fängt jedes Mal an einer anderen Ecke an.
  void lege(Rect feld) => bogen = Bogen(feld, const [0, 1, 3, 2][oben % 4]);

  void fass(Offset p) {
    _zieht = lose && bogen != null && !_vonSelbst;
    _letzter = null;
    _tempo = _zuSchnell = 0;
  }

  void zieh(Offset p) {
    if (!_zieht) return;
    bogen!.finger = p;
    notifyListeners();
  }

  void lass() {
    if (!_zieht) return;
    _zieht = false;
    if (bogen!.frei > faelltLos) _loese();
    notifyListeners();
  }

  /// Der Rest kommt von allein.
  void _loese() {
    _zieht = false;
    _vonSelbst = false;
    lose = false;
    bogen = null;
    oben++;
    glimmt = null;
    _neu.add(ganzUnten ? Tapetending.blau : Tapetending.ab);
  }

  List<Tapetending> schritt(double dt) {
    final b = bogen;
    if (_vonSelbst && b != null) {
      // Als Tipp zieht jemand mit: quer über den Bogen.
      final ziel = b.feld.center * 2 - b.ecken, v = ziel - b.ecken;
      b.finger += v / v.distance * dt * 60;
      if (b.frei > faelltImZug) _loese();
      notifyListeners();
    } else if (_zieht && b != null) {
      final l = _letzter ?? b.finger;
      _tempo += ((b.finger - l).distance / math.max(dt, 0.004) - _tempo) * math.min(1, dt * 14);
      _letzter = b.finger;
      _zuSchnell = _tempo > reisstBei ? _zuSchnell + dt : 0;
      if (b.frei > faelltImZug) {
        _loese();
        notifyListeners();
      } else if (_zuSchnell > 0.05 && b.frei > 0.04 && b.reisse()) {
        risse++;
        _zieht = false;
        _neu.add(Tapetending.ritsch);
        notifyListeners();
      }
    }
    if (ganzUnten && !fertig) {
      _seitBlau += dt;
      final soll = ((_seitBlau - 1.4) / 0.75).floor().clamp(0, marken.length);
      if (soll > gezeigt) {
        gezeigt = soll;
        _neu.add(Tapetending.marke);
        notifyListeners();
      }
      if (_seitBlau > 2.6 + marken.length * 0.75) {
        fertig = true;
        _neu.add(Tapetending.geschafft);
        notifyListeners();
      }
    }
    final aus = [..._neu];
    _neu.clear();
    return aus;
  }

  /// Erst leuchtet der richtige Zettel, dann hängt er von selbst. Klemmt das Papier, zieht jemand mit.
  void tipp() {
    if (fertig || ganzUnten) return;
    tipps++;
    if (lose) {
      _vonSelbst = true;
    } else {
      final i = zettel.indexWhere((z) => z.schicht == oben);
      if (glimmt == i) {
        haenge(i);
      } else {
        glimmt = i;
      }
    }
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: tipps == 0 && fehler + risse < 4 ? 3 : (tipps < 3 ? 2 : 1), gefunden: {for (final s in schichten) s.id});
}
