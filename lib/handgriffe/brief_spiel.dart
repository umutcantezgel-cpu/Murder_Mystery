import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../ui/pfade.dart';
import 'bild/stift.dart' show MaterialZufall;
import 'handgriff.dart';
import 'schnitt.dart';

/// Ein Schnipsel. Seine Form liegt in Maßen des ganzen Blatts, dessen Mitte der Nullpunkt ist.
class Schnipsel {
  Schnipsel(this.nr, this.form, {this.fremd = false}) : kasten = form.getBounds();

  final int nr;
  final Path form;
  final Rect kasten;

  /// Gehört zu einem anderen Schriftstück.
  final bool fremd;

  /// Restweg nach dem Einrasten, klingt in der Anzeige aus.
  Offset rest = Offset.zero;
  double restWinkel = 0;

  Offset get mitte => kasten.center;
}

/// Ein oder mehrere zusammengefügte Schnipsel, die sich gemeinsam bewegen.
class Stueck {
  Stueck(this.teile, this.ort, this.viertel, this.schief) {
    _richte();
    zeigeOrt = ort;
    zeigeWinkel = winkel;
  }

  final List<Schnipsel> teile;

  /// Punkt auf dem Blatt, um den sich das Stück dreht, und sein Platz auf dem Tisch.
  Offset anker = Offset.zero;
  Offset ort;

  /// Vierteldrehungen im Uhrzeigersinn, zählt weiter.
  int viertel;
  double schief;

  /// Was gerade zu sehen ist; folgt [ort] und [winkel].
  late Offset zeigeOrt;
  late double zeigeWinkel;

  bool get fremd => teile.first.fremd;
  double get winkel => viertel * math.pi / 2 + schief;

  void _richte() {
    var r = teile.first.kasten;
    for (final t in teile) {
      r = r.expandToInclude(t.kasten);
    }
    anker = r.center;
  }
}

Offset _dreh(Offset o, double w) => Offset(o.dx * math.cos(w) - o.dy * math.sin(w), o.dx * math.sin(w) + o.dy * math.cos(w));

/// Eine Stelle im Text, die etwas verrät.
class Briefstelle {
  Briefstelle(this.id, this.worte, this.name, this.text, {this.noetig = true});

  final String id, worte, name, text;
  final bool noetig;
  bool gefunden = false;
}

/// Regeln für den zerrissenen Brief: ziehen, drehen, einrasten; danach lesen
/// und die verräterischen Stellen antippen.
class BriefSpiel extends ChangeNotifier {
  BriefSpiel(this.szene) {
    final v = switch (szene.text('format', 'hoch')) {
      'quer' => 1.5,
      'quadrat' => 1.0,
      'streifen' => 2.4,
      _ => 0.74,
    };
    blatt = Rect.fromCenter(center: Offset.zero, width: 40 * math.sqrt(v), height: 40 / math.sqrt(v));
    final samen = szene.ganz('samen', szene.text('text').length * 31 + szene.text('titel').length);
    gerissen = szene.text('rand', 'gerissen') != 'geschnitten';
    umriss = _umriss(samen);
    final n = szene.ganz('teile', 9).clamp(2, 24);
    zerlegung = Zerlegung(umriss, n, samen: samen, gerissen: gerissen);
    teile = [for (final (i, f) in zerlegung.formen.indexed) Schnipsel(i, f)];
    final fremde = szene.ganz('fremd').clamp(0, 6);
    if (fremde > 0) {
      fremdZerlegung = Zerlegung(Path()..addRect(blatt), n, samen: samen + 77, gerissen: gerissen);
      fremd = [for (var i = 0; i < math.min(fremde, n); i++) Schnipsel(i, fremdZerlegung!.formen[i], fremd: true)];
    }
    stellen = [
      for (final s in szene.liste('stellen'))
        Briefstelle(s.text('id'), s.text('worte'), s.text('name'), s.text('text'), noetig: s.ja('noetig', true)),
    ];
    _streue(MaterialZufall(samen + 3));
  }

  final Map<String, Object?> szene;

  /// Das ganze Blatt und der Teil davon, der noch da ist.
  late final Rect blatt;
  late final Path umriss;
  late final bool gerissen;
  late final Zerlegung zerlegung;
  Zerlegung? fremdZerlegung;
  late final List<Schnipsel> teile;
  List<Schnipsel> fremd = const [];
  late final List<Briefstelle> stellen;

  /// Von unten nach oben.
  final List<Stueck> stuecke = [];
  Rect frei = Rect.zero;
  Offset zeiger = Offset.zero;

  /// Maßstab Blatt zu Tisch beim Legen und beim Lesen.
  double mass = 1, leseMass = 1;
  int tipps = 0, fehler = 0;

  /// 0 beim Legen, wächst bis 1, wenn das ganze Blatt vor einem liegt.
  double ganz = 0;
  Stueck? inHand;
  Offset _griff = Offset.zero;

  /// Nachbar, an dem das gehaltene Stück gerade einrasten würde.
  Stueck? passt;
  Briefstelle? tippStelle;

  bool get drehen => szene.ja('drehen', true);
  bool get gelegt => stuecke.where((s) => !s.fremd).length == 1;
  int get groesstes => stuecke.fold(0, (a, s) => s.fremd ? a : math.max(a, s.teile.length));
  bool get fertig => gelegt && stellen.every((s) => s.gefunden || !s.noetig);
  double get zeigeMass => lerpDouble(mass, leseMass, ganz)!;

  /// So nah müssen zwei Stücke liegen, damit sie zusammenspringen.
  static const fangweite = 3.4;

  Path _umriss(int samen) {
    final ganzesBlatt = Path()..addRect(blatt), seite = szene.text('haelfte');
    if (seite.isEmpty) return ganzesBlatt;
    final hochkant = seite == 'links' || seite == 'rechts';
    final a = hochkant ? Offset(1.5, blatt.top - 4) : Offset(blatt.left - 4, 1), e = hochkant ? Offset(-1.5, blatt.bottom + 4) : Offset(blatt.right + 4, -1);
    final k = Zerlegung(Path()..addRect(blatt), 1, samen: samen + 9, gerissen: false).kante(a, e);
    final weg = (hochkant ? const Offset(-1, 0) : const Offset(0, -1)) * 200;
    final erste = Path()..addPolygon([...k, k.last + weg, k.first + weg], true);
    return verschneide(seite == 'links' || seite == 'oben' ? PathOperation.intersect : PathOperation.difference, ganzesBlatt, erste);
  }

  /// Plätze in Anteilen der freien Fläche, bis sie ausgemessen ist.
  void _streue(MaterialZufall z) {
    final alle = [...teile, ...fremd], reihe = [...alle];
    for (var i = reihe.length - 1; i > 0; i--) {
      final j = (z.naechste() * (i + 1)).floor(), t = reihe[i];
      reihe[i] = reihe[j];
      reihe[j] = t;
    }
    for (final t in reihe) {
      stuecke.add(Stueck([t], Offset.zero, drehen ? (z.naechste() * 4).floor() : 0, z.zwischen(-0.12, 0.12)));
    }
    // Nie liegt schon alles richtig herum.
    if (drehen && stuecke.length > 1 && stuecke.every((s) => s.viertel % 4 == 0)) stuecke.first.viertel = 1;
  }

  void vermesse(Rect neu) {
    if (neu == frei) return;
    final kasten = umriss.getBounds(), hoch = neu.height > neu.width;
    mass = math.min(neu.width * (hoch ? 0.8 : 0.6) / kasten.width, neu.height * (hoch ? 0.64 : 0.9) / kasten.height);
    leseMass = math.min(neu.width / kasten.width, neu.height * 0.98 / kasten.height);
    if (frei == Rect.zero) {
      final n = stuecke.length;
      var spalten = math.max(1, math.sqrt(n * neu.width / neu.height).round());
      while (spalten > 1 && neu.width / spalten < 9) {
        spalten--;
      }
      final zeilen = (n / spalten).ceil(), z = MaterialZufall(n * 7 + 1);
      for (final (i, s) in stuecke.indexed) {
        final inZeile = i ~/ spalten == zeilen - 1 ? n - spalten * (zeilen - 1) : spalten;
        s
          ..ort = Offset(
            neu.left + neu.width * ((i % spalten) + 0.5 + z.zwischen(-0.14, 0.14)) / inZeile,
            neu.top + neu.height * ((i ~/ spalten) + 0.5 + z.zwischen(-0.14, 0.14)) / zeilen,
          )
          ..zeigeOrt = s.ort;
      }
      zeiger = neu.center;
    } else {
      for (final s in stuecke) {
        s
          ..ort = neu.topLeft + Offset((s.ort.dx - frei.left) / frei.width * neu.width, (s.ort.dy - frei.top) / frei.height * neu.height)
          ..zeigeOrt = s.ort;
      }
    }
    frei = neu;
    if (gelegt) _lege();
  }

  // Umrechnen zwischen Blatt und Tisch.

  Offset nachWelt(Stueck s, Offset q) => s.ort + _dreh(q - s.anker, s.winkel) * mass;
  /// Von den Maßen des Blatts auf den Tisch und zurück.
  Offset vonBlatt(Stueck s, Offset q) => s.zeigeOrt + _dreh(q - s.anker, s.zeigeWinkel) * zeigeMass;
  Offset nachBlatt(Stueck s, Offset p) => _dreh(p - s.zeigeOrt, -s.zeigeWinkel) / zeigeMass + s.anker;

  /// Wo das ganze Blatt läge, gäbe es nur dieses Stück (ohne die Schieflage).
  Offset _ursprung(Stueck s) => s.ort - _dreh(s.anker, s.viertel * math.pi / 2) * mass;

  Stueck? bei(Offset p, {double rand = 0}) {
    for (final s in stuecke.reversed) {
      final q = nachBlatt(s, p);
      if (s.teile.any((t) => t.kasten.contains(q) && t.form.contains(q))) return s;
    }
    if (rand <= 0) return null;
    Stueck? naechstes;
    var weite = rand;
    for (final s in stuecke) {
      for (final t in s.teile) {
        final d = (vonBlatt(s, t.mitte) - p).distance - t.kasten.shortestSide / 2 * zeigeMass;
        if (d < weite) {
          weite = d;
          naechstes = s;
        }
      }
    }
    return naechstes;
  }

  bool druecke(Offset p, {double rand = 0}) {
    zeiger = p;
    if (gelegt) return false;
    final s = bei(p, rand: rand);
    if (s == null) return false;
    inHand = s;
    _griff = s.ort - p;
    stuecke
      ..remove(s)
      ..add(s);
    notifyListeners();
    return true;
  }

  void bewege(Offset p) {
    zeiger = p;
    final s = inHand;
    if (s != null) {
      s.ort = Offset((p + _griff).dx.clamp(frei.left, frei.right), (p + _griff).dy.clamp(frei.top, frei.bottom));
      s.zeigeOrt = s.ort;
      passt = _partner(s);
    }
    notifyListeners();
  }

  /// Loslassen. Wahr, wenn etwas zusammengesprungen ist.
  bool lasse() {
    final s = inHand;
    inHand = null;
    passt = null;
    final gefangen = s != null && _fange(s);
    _ordne();
    notifyListeners();
    return gefangen;
  }

  /// Eine Vierteldrehung für das Stück unter [p]. Null, wenn dort keins liegt.
  ({bool gefangen})? drehe(Offset p, {double rand = 0, int um = 1}) {
    if (gelegt || !drehen) return null;
    final s = bei(p, rand: rand);
    if (s == null) return null;
    s.viertel += um;
    final gefangen = _fange(s);
    _ordne();
    notifyListeners();
    return (gefangen: gefangen);
  }

  /// Große Stücke nach unten, damit nichts darunter verschwindet.
  void _ordne() {
    final mit = stuecke.indexed.toList()
      ..sort((a, b) {
        final n = b.$2.teile.length.compareTo(a.$2.teile.length);
        return n != 0 ? n : a.$1.compareTo(b.$1);
      });
    stuecke
      ..clear()
      ..addAll(mit.map((e) => e.$2));
  }

  bool _benachbart(Stueck a, Stueck b) {
    if (a.fremd || b.fremd) return false;
    final x = {for (final t in a.teile) t.nr}, y = {for (final t in b.teile) t.nr};
    return zerlegung.naehte.any((n) => x.contains(n.a) && y.contains(n.b) || x.contains(n.b) && y.contains(n.a));
  }

  Stueck? _partner(Stueck s) {
    if (s.fremd) return null;
    Stueck? bestes;
    var weite = fangweite;
    for (final a in stuecke) {
      if (a == s || (a.viertel - s.viertel) % 4 != 0) continue;
      final d = (_ursprung(a) - _ursprung(s)).distance;
      if (d < weite && _benachbart(a, s)) {
        weite = d;
        bestes = a;
      }
    }
    return bestes;
  }

  bool _fange(Stueck s) {
    var gefangen = false;
    var jetzt = s;
    for (var a = _partner(jetzt); a != null; a = _partner(jetzt)) {
      jetzt = jetzt.teile.length > a.teile.length ? _fuege(jetzt, a) : _fuege(a, jetzt);
      gefangen = true;
    }
    if (gefangen && gelegt) _lege();
    return gefangen;
  }

  /// Fügt [b] an [a] an. Was man sieht, gleitet in seine Lage.
  Stueck _fuege(Stueck a, Stueck b) {
    for (final t in b.teile) {
      t
        ..rest = nachBlatt(a, vonBlatt(b, t.mitte + t.rest)) - t.mitte
        ..restWinkel = _kurz(b.zeigeWinkel + t.restWinkel - a.zeigeWinkel);
      a.teile.add(t);
    }
    final alt = a.anker;
    a._richte();
    a
      ..ort = a.ort + _dreh(a.anker - alt, a.winkel) * mass
      ..zeigeOrt = a.zeigeOrt + _dreh(a.anker - alt, a.zeigeWinkel) * zeigeMass
      ..schief = 0;
    stuecke.remove(b);
    _haltImBild(a);
    return a;
  }

  /// Rückt ein gewachsenes Stück so weit herein, dass es ganz zu sehen ist.
  void _haltImBild(Stueck s) {
    Rect? r;
    for (final t in s.teile) {
      for (final e in [t.kasten.topLeft, t.kasten.topRight, t.kasten.bottomLeft, t.kasten.bottomRight]) {
        final p = nachWelt(s, e), k = Rect.fromPoints(p, p);
        r = r?.expandToInclude(k) ?? k;
      }
    }
    double schub(double von, double bis, double a, double e) => bis - von > e - a ? (a + e - von - bis) / 2 : (von < a ? a - von : (bis > e ? e - bis : 0));
    s.ort += Offset(schub(r!.left, r.right, frei.left, frei.right), schub(r.top, r.bottom, frei.top, frei.bottom));
  }

  static double _kurz(double w) {
    final r = w % (math.pi * 2);
    return r > math.pi ? r - math.pi * 2 : r;
  }

  /// Das fertige Blatt gerade und groß in die Mitte.
  void _lege() {
    final s = stuecke.firstWhere((s) => !s.fremd);
    s
      ..viertel = (s.viertel / 4).round() * 4
      ..schief = 0
      ..ort = frei.center;
  }

  /// Führt die Anzeige nach. Wahr, solange sich etwas bewegt.
  bool schritt(double dt) {
    final k = 1 - math.exp(-dt * 13);
    var lebt = false;
    for (final s in stuecke) {
      final weg = s.ort - s.zeigeOrt, dreh = s.winkel - s.zeigeWinkel;
      if (weg.distanceSquared > 1e-4 || dreh.abs() > 1e-3) {
        s
          ..zeigeOrt += weg * k
          ..zeigeWinkel += dreh * k;
        lebt = true;
      } else {
        s
          ..zeigeOrt = s.ort
          ..zeigeWinkel = s.winkel;
      }
      for (final t in s.teile) {
        if (t.rest == Offset.zero && t.restWinkel == 0) continue;
        if (t.rest.distanceSquared < 1e-4 && t.restWinkel.abs() < 1e-3) {
          t
            ..rest = Offset.zero
            ..restWinkel = 0;
        } else {
          t
            ..rest *= 1 - k
            ..restWinkel *= 1 - k;
          lebt = true;
        }
      }
    }
    if (gelegt && ganz < 1) {
      ganz = math.min(1, ganz + dt * 1.6);
      lebt = true;
    }
    if (lebt) notifyListeners();
    return lebt || tippStelle != null;
  }

  /// Hilft weiter: Beim Legen kommt ein Stück an seinen Platz, beim Lesen
  /// leuchtet eine Stelle auf. Gibt den Ort auf dem Tisch zurück.
  Offset? tipp() {
    if (gelegt) {
      final s = stellen.where((s) => !s.gefunden && s.noetig).firstOrNull;
      if (s == null) return null;
      if (tippStelle != s) tipps++;
      tippStelle = s;
      notifyListeners();
      return Offset.zero;
    }
    final eigene = [for (final s in stuecke) if (!s.fremd) s]..sort((a, b) => b.teile.length.compareTo(a.teile.length));
    final haupt = eigene.first;
    final s = eigene.skip(1).toList().reversed.firstWhere((s) => _benachbart(haupt, s), orElse: () => eigene.last);
    final ziel = _benachbart(haupt, s) ? haupt : eigene.firstWhere((a) => a != s && _benachbart(a, s));
    tipps++;
    while ((s.viertel - ziel.viertel) % 4 != 0) {
      s.viertel++;
    }
    s.ort = _ursprung(ziel) + _dreh(s.anker, s.viertel * math.pi / 2) * mass;
    final neu = _fuege(ziel, s);
    if (gelegt) _lege();
    _ordne();
    notifyListeners();
    return nachWelt(neu, s.teile.first.mitte);
  }

  void finde(Briefstelle s) {
    s.gefunden = true;
    if (tippStelle == s) tippStelle = null;
    notifyListeners();
  }

  void irre() => fehler++;

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: fertig,
    guete: !fertig
        ? 0
        : tipps == 0 && fehler < 2
        ? 3
        : tipps < 2 && fehler < 4
        ? 2
        : 1,
    gefunden: {
      if (gelegt && szene.text('id').isNotEmpty) szene.text('id'),
      for (final s in stellen)
        if (s.gefunden) s.id,
    },
  );
}
