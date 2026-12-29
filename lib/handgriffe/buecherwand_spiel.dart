import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Wandding { rollt, sprosse, raus, rein, klemmt, gefunden, alle, fertig }

/// Ein Buch an der Wand. Ohne [titel] ist es einer der vielen, die nur dabeistehen.
class Band {
  Band({required this.feld, required this.reihe, required this.links, required this.breite, required this.hoehe, required this.farbe, required this.art, this.titel = '', this.text = '', this.bild = '', this.gesucht = -1});

  final int feld, reihe, farbe, art;

  /// Linke Kante und Maße in Einheiten der Wand.
  final double links, breite, hoehe;
  final String titel, text;

  /// Was auf der Seite zu sehen ist, die sich am Schluss aufschlägt, ein Motiv aus `scherenmotive.dart`. Sonst ein Baum.
  final String bild;

  /// Als wievieltes gesucht wird es? -1: gar nicht.
  final int gesucht;

  double get mitte => links + breite / 2;
}

/// Was zwischen den Büchern steht.
class Regalding {
  const Regalding(this.was, this.feld, this.reihe, this.x, this.breite);

  final String was;
  final int feld, reihe;
  final double x, breite;
}

/// Eine Wand voller Bücher und eine Leiter auf Rollen. Licht gibt es nur dort, wo die Laterne an der Leiter hängt, und greifen kann man nur, was nah genug ist.
/// Vor dem gesuchten Buch fehlt der Staub.
class WandSpiel extends ChangeNotifier {
  WandSpiel(this.szene) {
    final faecher = szene.liste('faecher');
    felder = [for (final f in faecher) f.text('name')];
    reihen = szene.ganz('reihen', 5).clamp(3, 6);
    _fuelle(faecher, math.Random(szene.ganz('saat', 5)));
    gefunden = List.filled(ziele.length, false);
    x = zielX = breite * (szene.ganz('start', 50) / 100);
    y = zielY = brett(reihen - 1) - 7;
  }

  static const feldBreite = 27.0, reiheHoehe = 17.0, rand = 2.0, griffweite = Offset(15, 13);

  final Map<String, Object?> szene;
  late final List<String> felder;
  late final int reihen;
  final baende = <Band>[];
  final dinge = <Regalding>[];

  /// Die gesuchten, in der Reihenfolge, in der nach ihnen gefragt wird.
  late final List<Band> ziele;
  late final List<bool> gefunden;

  /// Die Leiter: wo sie steht, wie hoch man ist, und wohin beides gerade geht.
  late double x, y, zielX, zielY;
  double _weg = 0, _hoch = 0;

  /// Welches Buch man herausgezogen hat, und welches man gleich will, sobald man dort ist.
  Band? raus, dann;
  double seitRaus = 0;

  /// So oft hat man schon an dem gezogen, das klemmt.
  int zuege = 0;
  static const zuegeNoetig = 3;

  int tipps = 0;
  int hilfe = 0;
  double seit = 0;

  double get breite => felder.length * feldBreite;
  double get hoehe => reihen * reiheHoehe;
  bool get geschafft => !gefunden.contains(false);
  bool get fertig => geschafft && seit > 3.2;
  int get dran => gefunden.indexOf(false);
  Band? get ziel => dran < 0 ? null : ziele[dran];

  /// Die Oberkante des Bretts, auf dem eine Reihe steht. Reihe 0 ist ganz oben.
  static double brett(int reihe) => (reihe + 1) * reiheHoehe - 1.6;

  void _fuelle(List<Map<String, Object?>> faecher, math.Random r) {
    final gesucht = <Band>[];
    for (final (f, fach) in faecher.indexed) {
      final titel = [...fach.liste('baende')]..shuffle(r);
      // Die mit Titel verteilen sich über alle Reihen, der Rest ist Leder und Gold.
      final je = List.generate(reihen, (_) => <Map<String, Object?>>[]), start = r.nextInt(reihen);
      for (final (i, t) in titel.indexed) {
        je[(start + i) % reihen].add(t);
      }
      for (var reihe = 0; reihe < reihen; reihe++) {
        final platz = feldBreite - 2 * rand;
        // Zuerst alle Breiten, dann mischen, dann aufstellen.
        final stuecke = <(double, Map<String, Object?>?, String?)>[for (final t in je[reihe]) (4.3 + r.nextDouble() * 0.5, t, null)];
        var voll = stuecke.fold(0.0, (a, b) => a + b.$1);
        if (r.nextInt(5) == 0 && platz - voll > 12) {
          stuecke.add((6.4, null, const ['globus', 'sanduhr', 'uhr', 'vase'][r.nextInt(4)]));
          voll += 6.4;
        }
        while (platz - voll > 1.7) {
          // Mehrbändiges steht zusammen und sieht gleich aus.
          final b = math.min(platz - voll, 1.7 + r.nextDouble() * 1.8);
          stuecke.add((b, null, null));
          voll += b;
        }
        stuecke.shuffle(r);
        var x = f * feldBreite + rand, art = r.nextInt(5), farbe = r.nextInt(8), hoehe = 11.0 + r.nextDouble() * 2.6, rest = 0;
        for (final (b, t, ding) in stuecke) {
          if (ding != null) {
            dinge.add(Regalding(ding, f, reihe, x, b));
          } else {
            if (t != null || rest-- <= 0) {
              art = r.nextInt(5);
              farbe = r.nextInt(8);
              hoehe = t == null ? 9.4 + r.nextDouble() * 4 : 12.2 + r.nextDouble() * 1.6;
              rest = t == null ? r.nextInt(4) : 0;
            }
            final band = Band(feld: f, reihe: reihe, links: x, breite: b, hoehe: hoehe, farbe: farbe, art: art, titel: t?.text('titel') ?? '', text: t?.text('text') ?? '', bild: t?.text('bild') ?? '', gesucht: t?.ganz('gesucht', -1) ?? -1);
            baende.add(band);
            if (band.gesucht >= 0) gesucht.add(band);
          }
          x += b;
        }
      }
    }
    ziele = gesucht..sort((a, b) => a.gesucht.compareTo(b.gesucht));
  }

  /// Das Buch an dieser Stelle der Wand.
  Band? bei(Offset p) {
    for (final b in baende) {
      final unten = brett(b.reihe);
      if (p.dx >= b.links && p.dx < b.links + b.breite && p.dy > unten - reiheHoehe + 2.4 && p.dy < unten + 1.4) return b;
    }
    return null;
  }

  bool nah(Offset p) => (p.dx - x).abs() < griffweite.dx && (p.dy - y).abs() < griffweite.dy;
  Offset ort(Band b) => Offset(b.mitte, brett(b.reihe) - b.hoehe / 2);

  double get _minX => 5;
  double get _maxX => breite - 5;
  double get _minY => 6;
  double get _maxY => hoehe - 5;

  /// Man schiebt die Leiter, oder man steigt. Ein Buch in der Hand stellt man dafür zurück.
  void gehe(Offset wohin, {Band? will}) {
    if (geschafft) return;
    zielX = wohin.dx.clamp(_minX, _maxX);
    zielY = wohin.dy.clamp(_minY, _maxY);
    dann = will;
    notifyListeners();
  }

  /// Wo die Leiter stehen muss, damit sie dem Buch nicht im Weg ist: Rechts an ihr hängt die Laterne.
  Offset neben(Band b) {
    final rechts = b.mitte + 7.4, y = ort(b).dy;
    return Offset(rechts <= _maxX ? rechts : b.mitte - 10.5, y);
  }

  /// Zieht an einem Buch.
  Wandding? zieh(Band b) {
    if (geschafft) return null;
    if (!nah(ort(b))) {
      gehe(neben(b), will: b);
      return null;
    }
    notifyListeners();
    if (raus == b) {
      raus = null;
      return Wandding.rein;
    }
    raus = null;
    if (b == ziel) {
      // Das richtige klemmt.
      zuege++;
      seitRaus = 0;
      if (zuege < zuegeNoetig) return Wandding.klemmt;
      zuege = 0;
      gefunden[dran] = true;
      hilfe = 0;
      raus = b;
      if (geschafft) {
        seit = 0;
        return Wandding.alle;
      }
      return Wandding.gefunden;
    }
    raus = b;
    seitRaus = 0;
    return Wandding.raus;
  }

  void schritt(double dt, void Function(Wandding) hoere) {
    seitRaus += dt;
    final vorX = x, vorY = y;
    double naeher(double von, double bis, double tempo) {
      final d = bis - von, je = math.min(d.abs() * 5, tempo) * dt;
      return d.abs() <= math.max(je, 0.02) ? bis : von + d.sign * je;
    }

    x = naeher(x, zielX, 46);
    y = naeher(y, zielY, 26);
    _weg += (x - vorX).abs();
    _hoch += (y - vorY).abs();
    if (_weg > 7) {
      _weg = 0;
      hoere(Wandding.rollt);
    }
    if (_hoch > 4) {
      _hoch = 0;
      hoere(Wandding.sprosse);
    }
    if (raus case final b? when !geschafft && !nah(ort(b))) {
      raus = null;
      hoere(Wandding.rein);
    }
    if (dann case final b? when nah(ort(b)) && (x - zielX).abs() < 1.5 && (y - zielY).abs() < 1.5) {
      dann = null;
      if (zieh(b) case final was?) hoere(was);
    }
    if (geschafft) {
      final war = fertig;
      seit += dt;
      if (fertig && !war) hoere(Wandding.fertig);
    }
    notifyListeners();
  }

  bool get steht => x == zielX && y == zielY;

  /// Zuerst fährt die Leiter vor das richtige Regal, dann auf die richtige Höhe, dann leuchtet das Buch, und zuletzt zieht man daran.
  Wandding? tipp() {
    final b = ziel;
    if (b == null) return null;
    tipps++;
    hilfe = math.min(hilfe + 1, 3);
    notifyListeners();
    if (hilfe == 1) {
      gehe(Offset((b.feld + 0.5) * feldBreite, zielY));
      return null;
    }
    if (hilfe == 2) {
      gehe(neben(b));
      return null;
    }
    return zieh(b);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (tipps > ziele.length ? 1 : 0) - (tipps > 3 * ziele.length ? 1 : 0)));
}
