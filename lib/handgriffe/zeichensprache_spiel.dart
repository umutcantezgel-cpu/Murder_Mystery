import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wie die Finger stehen.
enum Handform { schnabel, zwei, finger, flach, offen, faust, daumen, hoerer }

/// Wohin die Hand gehört. `hand` ist die Fläche der anderen, `oben` neben dem Kopf.
enum Handort { mund, kinn, stirn, ohr, brust, hand, oben }

/// Was sie dort tut. `tippen`: zweimal zumachen oder antippen. `weg`: vom Körper fort, `hoch`: nach oben.
enum Handzug { tippen, huepfen, still, wackeln, weg, hoch, kreis }

/// Ein Wort ohne Ton. Bei [beide] tun beide Hände dasselbe, [unter] ist die Form der anderen, wenn die nur hinhält.
typedef Zeichen = ({Handform form, Handort ort, Handzug zug, bool beide, Handform? unter});

/// Alles, was jemand zeigen kann. Keine zwei haben Form, Stelle und Bewegung gemeinsam.
const zeichenschatz = <String, Zeichen>{
  'vogel': (form: Handform.schnabel, ort: Handort.mund, zug: Handzug.tippen, beide: false, unter: null),
  'springt': (form: Handform.zwei, ort: Handort.hand, zug: Handzug.huepfen, beide: false, unter: Handform.flach),
  'still': (form: Handform.finger, ort: Handort.mund, zug: Handzug.still, beide: false, unter: null),
  'beifall': (form: Handform.offen, ort: Handort.oben, zug: Handzug.wackeln, beide: true, unter: null),
  'danke': (form: Handform.flach, ort: Handort.kinn, zug: Handzug.weg, beide: false, unter: null),
  'telefon': (form: Handform.hoerer, ort: Handort.ohr, zug: Handzug.still, beide: false, unter: null),
  'idee': (form: Handform.finger, ort: Handort.stirn, zug: Handzug.tippen, beide: false, unter: null),
  'gut': (form: Handform.daumen, ort: Handort.brust, zug: Handzug.hoch, beide: false, unter: null),
  'weiter': (form: Handform.finger, ort: Handort.oben, zug: Handzug.kreis, beide: false, unter: null),
  'lauter': (form: Handform.flach, ort: Handort.brust, zug: Handzug.hoch, beide: false, unter: null),
  'warte': (form: Handform.flach, ort: Handort.oben, zug: Handzug.still, beide: false, unter: null),
  'ich': (form: Handform.finger, ort: Handort.brust, zug: Handzug.tippen, beide: false, unter: null),
  'spaet': (form: Handform.finger, ort: Handort.hand, zug: Handzug.tippen, beide: false, unter: Handform.faust),
  'schlafen': (form: Handform.flach, ort: Handort.ohr, zug: Handzug.still, beide: false, unter: null),
  'schnitt': (form: Handform.zwei, ort: Handort.oben, zug: Handzug.tippen, beide: false, unter: null),
  'klopfen': (form: Handform.faust, ort: Handort.oben, zug: Handzug.tippen, beide: false, unter: null),
  'kalt': (form: Handform.faust, ort: Handort.brust, zug: Handzug.wackeln, beide: true, unter: null),
};

/// Wo an einem Körper was ist, in Hundertsteln der Büste. Jeder ist ein bisschen anders gebaut.
class Koerper {
  const Koerper({this.auge = 41.6, this.mund = 55, this.kinn = 62, this.kopf = 14.4, this.schulter = 78});

  final double auge, mund, kinn, kopf, schulter;

  /// Wo jede Hand liegt, wenn sie nichts zu tun hat.
  Offset ruhe(bool rechts) => Offset(rechts ? 71 : 29, schulter + 28);

  Offset ort(Handort o, bool rechts, Offset andere) {
    final x = rechts ? 1.0 : -1.0;
    return switch (o) {
      Handort.mund => Offset(50, mund),
      Handort.kinn => Offset(50, kinn),
      Handort.stirn => Offset(50 + 5 * x, auge - 9),
      Handort.ohr => Offset(50 + kopf * x, auge + 5),
      Handort.brust => Offset(50 + 2 * x, schulter + 9),
      Handort.oben => Offset(50 + 27 * x, auge + 4),
      Handort.hand => andere,
    };
  }

  /// Wo die Handwurzel mit [f] ist, wenn die Finger an [o] sind, und wie die Hand dabei gedreht ist (null: Finger nach oben).
  (Offset, double) griff(Handform f, Handort o, bool rechts, Offset andere) {
    final (dx, dy, w) = switch ((o, f)) {
      (Handort.mund, Handform.schnabel) => (12.0, 4.0, -1.15),
      (Handort.mund, _) => (4.0, 14.0, -0.05),
      (Handort.kinn, _) => (4.0, 15.0, -0.1),
      (Handort.stirn, Handform.flach || Handform.offen) => (13.0, 7.0, -0.8),
      (Handort.stirn, _) => (13.0, 3.0, -1.2),
      (Handort.ohr, Handform.finger || Handform.zwei || Handform.schnabel) => (15.0, 3.0, -1.4),
      (Handort.ohr, Handform.hoerer) => (12.0, 9.0, -1.95),
      (Handort.ohr, _) => (6.0, 4.0, -0.2),
      (Handort.brust, Handform.daumen) => (10.0, 6.0, -1.45),
      (Handort.brust, Handform.finger || Handform.zwei || Handform.schnabel) => (15.0, 3.0, -1.35),
      (Handort.brust, _) => (10.0, 5.0, -1.2),
      (Handort.hand, _) => (3.0, -16.0, -math.pi + 0.15),
      (Handort.oben, _) => (0.0, 0.0, 0.08),
    };
    final x = rechts ? 1.0 : -1.0;
    return (ort(o, rechts, andere) + Offset(dx * x, dy), w * x);
  }

  /// An welcher Stelle eine Hand in [form] gerade ist, wenn überhaupt an einer.
  Handort? stelle(Handform? form, Offset p, bool rechts, Offset andere, {double r = 13}) {
    if (form == null) return null;
    Handort? beste;
    var nah = r;
    for (final o in Handort.values) {
      final d = (griff(form, o, rechts, andere).$1 - p).distance;
      if (d < nah) (beste, nah) = (o, d);
    }
    return beste;
  }
}

/// Eine der beiden eigenen Hände.
class Eigenhand {
  Eigenhand(this.rechts, this.ort);

  final bool rechts;
  Offset ort;
  Handform? form;

  /// Sie liegt unten und ruht aus.
  bool ruht = true;

  /// Wie oft sie gerade zugegangen ist, und wie lange das noch zählt.
  int tipps = 0;
  double tippzeit = 0;

  /// Wo sie war, seit sie zuletzt still lag oder gefasst wurde.
  final spur = <Offset>[];
  double steht = 0;

  /// An dieser Stelle hat sie angefangen: So bleibt sie gedreht, auch wenn sie sich von dort fortbewegt.
  Handort? haelt;

  void vonVorn() {
    spur.clear();
    steht = 0;
  }
}

/// Wie die Hand von ihrer Stelle aus zieht, wenn jemand [z] richtig macht. Zum Tippen und Stillhalten bleibt sie, wo sie ist.
List<Offset> handspur(Handzug z, {bool rechts = true}) => [
  for (final o in switch (z) {
    Handzug.tippen || Handzug.still => const <Offset>[],
    Handzug.weg => [for (var i = 1; i <= 8; i++) const Offset(1.9, 2.8) * i.toDouble()],
    Handzug.hoch => [for (var i = 1; i <= 8; i++) const Offset(0.3, -2.7) * i.toDouble()],
    Handzug.wackeln => [for (var i = 1; i <= 24; i++) Offset(5 * math.sin(i * math.pi / 4), 0)],
    Handzug.huepfen => [for (var i = 1; i <= 24; i++) Offset(i * 0.9, -8 * math.sin(i * math.pi / 8).abs())],
    Handzug.kreis => [for (var i = 1; i <= 22; i++) Offset(7 * math.cos(i * 0.33) - 7, 7 * math.sin(i * 0.33))],
  })
    Offset(rechts ? o.dx : -o.dx, o.dy),
];

enum Zeichending { klapp, form, stelle, zug, beide, unsinn, anderes, gut, alle, geschafft }

/// Jemand spricht mit den Händen. Erst macht man jedes Wort einmal nach, dann sagt man etwas, ohne dass es jemand vormacht.
class ZeichenspracheSpiel extends ChangeNotifier {
  ZeichenspracheSpiel(Map<String, Object?> szene)
    : worte = [for (final z in szene.liste('zeichen')) (id: '${z['id']}', name: '${z['name'] ?? ''}', text: '${z['text'] ?? ''}', da: '${z['da'] ?? ''}')],
      formen = [for (final f in szene.text('formen').split(',')) ?Handform.values.asNameMap()[f.trim()]] {
    final s = szene.text('satz').split(',').map((w) => w.trim()).where((w) => worte.any((x) => x.id == w)).toList();
    satz = [for (final id in s.isEmpty ? worte.map((w) => w.id) : s) worte.indexWhere((w) => w.id == id)];
    for (final w in worte) {
      final z = zeichenschatz[w.id]!;
      for (final f in [z.form, ?z.unter]) {
        if (!formen.contains(f)) formen.add(f);
      }
    }
    // Ein paar mehr, als man braucht, sonst verrät schon die Auswahl alles.
    for (final f in Handform.values) {
      if (formen.length < 6 && !formen.contains(f)) formen.add(f);
    }
    formen.sort((a, b) => a.index.compareTo(b.index));
  }

  final List<({String id, String name, String text, String da})> worte;
  final List<Handform> formen;
  late final List<int> satz;

  Koerper koerper = const Koerper();
  late final haende = [Eigenhand(false, koerper.ruhe(false)), Eigenhand(true, koerper.ruhe(true))];

  /// Erst lernen, dann selber sprechen.
  bool spricht = false;
  int stelle = 0, fehler = 0, hilfen = 0;

  /// So weit ist der Tipp zu diesem Wort.
  int stufe = 0;

  /// Nach einem gelungenen Wort ist kurz Pause.
  double pause = 0;
  bool geschafft = false, fertig = false;

  int get wort => spricht ? satz[math.min(stelle, satz.length - 1)] : stelle;
  Zeichen get jetzt => zeichenschatz[worte[wort].id]!;
  bool get frei => !geschafft && pause <= 0;

  /// So nah muss eine Hand an ihre Stelle, und so weit muss sie wieder fort.
  static const nah = 14.0, weit = 19.0;

  Eigenhand andere(Eigenhand h) => haende[h.rechts ? 0 : 1];

  bool _da(Eigenhand h, Handort o, [Offset? p]) => h.form != null && (koerper.griff(h.form!, o, h.rechts, andere(h).ort).$1 - (p ?? h.ort)).distance <= nah;

  bool formPasst(Eigenhand h) => h.form == jetzt.form;
  bool ortPasst(Eigenhand h) => _da(h, jetzt.ort);

  /// Die andere Hand macht mit oder hält hin.
  bool nebenPasst(Eigenhand h) {
    final z = jetzt, n = andere(h);
    if (z.beide) return n.form == z.form && _da(n, z.ort);
    return z.unter == null || n.form == z.unter;
  }

  void waehle(Eigenhand h, Handform f) {
    if (h.form == f) return;
    h
      ..form = f
      ..tipps = 0
      ..haelt = null
      ..vonVorn();
    notifyListeners();
  }

  /// Hand anfassen. An ihrer Stelle macht sie dabei einmal zu.
  Zeichending? fasse(Eigenhand h) {
    h
      ..haelt = null
      ..vonVorn();
    h.spur.add(h.ort);
    if (h.form == null || h.ruht) return null;
    h
      ..tipps += 1
      ..tippzeit = 2.4;
    if (!frei) return Zeichending.klapp;
    if (h.tipps >= 2) return _getan(h, Handzug.tippen) ?? Zeichending.klapp;
    return Zeichending.klapp;
  }

  Zeichending? ziehe(Eigenhand h, Offset p) {
    if (h.spur.isEmpty || (p - h.spur.last).distance > 0.8) {
      h.spur.add(p);
      if (h.spur.length > 400) h.spur.removeRange(0, 200);
    }
    if ((p - h.ort).distance > 0.4) h.steht = 0;
    h
      ..ort = p
      ..ruht = false;
    if (frei && formPasst(h) && ortPasst(h)) h.haelt = jetzt.ort;
    notifyListeners();
    if (!frei || h.form == null) return null;
    final z = jetzt.zug;
    if (z != Handzug.tippen && z != Handzug.still && _tut(h, z)) return _getan(h, z);
    return null;
  }

  /// Loslassen. Nah genug an einer Stelle rückt sie sich von selbst zurecht.
  Zeichending? lasse(Eigenhand h) {
    Zeichending? was;
    if (h.spur.length > 3 && frei && h.form != null) {
      for (final z in const [Handzug.wackeln, Handzug.huepfen, Handzug.kreis]) {
        if (z != jetzt.zug && _tut(h, z)) {
          was = _getan(h, z);
          break;
        }
      }
      // Ein anderes Wort aus demselben Satz, das im Wegziehen besteht.
      if (was == null && spricht && satz.any((i) => i != wort && _istWort(h, i))) {
        fehler++;
        was = Zeichending.anderes;
      }
    }
    h.vonVorn();
    if (!frei) return was;
    h.haelt = null;
    if (h.ort.dy > koerper.ruhe(h.rechts).dy - 6) {
      h
        ..ruht = true
        ..ort = koerper.ruhe(h.rechts);
      notifyListeners();
      return was;
    }
    if (koerper.stelle(h.form, h.ort, h.rechts, andere(h).ort) case final o? when o != Handort.hand) h.ort = koerper.griff(h.form!, o, h.rechts, andere(h).ort).$1;
    notifyListeners();
    return was;
  }

  /// Beim Antippen eines Orts geht die Hand dorthin.
  void schicke(Eigenhand h, Offset p) {
    h
      ..ruht = false
      ..tipps = 0
      ..ort = p;
    lasse(h);
  }

  bool _istWort(Eigenhand h, int i) {
    final z = zeichenschatz[worte[i].id]!;
    return z.form == h.form && (z.zug == Handzug.weg || z.zug == Handzug.hoch) && _tut(h, z.zug, z.ort);
  }

  /// Ob die Hand in dieser Bewegung [z] getan hat. Bei allem, was von einer Stelle ausgeht, zählt nur, was nach ihr kam.
  bool _tut(Eigenhand h, Handzug z, [Handort? ort]) {
    final o = ort ?? jetzt.ort;
    var ab = h.spur.lastIndexWhere((p) => _da(h, o, p));
    if (z == Handzug.weg || z == Handzug.hoch) {
      if (ab < 0) return false;
      final d = h.ort - koerper.griff(h.form!, o, h.rechts, andere(h).ort).$1;
      return z == Handzug.weg ? d.distance > weit && d.dy > -8 : d.dy < -weit * 0.8 && d.dx.abs() < 18;
    }
    if (h.spur.length < 4) return false;
    if (z == jetzt.zug) {
      ab = h.spur.indexWhere((p) => _da(h, o, p));
      if (ab < 0) return false;
    } else {
      ab = 0;
    }
    final s = h.spur.sublist(ab);
    switch (z) {
      case Handzug.wackeln:
        return _wenden(s, (p) => p.dx, 2.4) >= 4;
      case Handzug.huepfen:
        return _wenden(s, (p) => p.dy, 2.4) >= 3 && ((z == jetzt.zug ? koerper.griff(h.form!, o, h.rechts, andere(h).ort).$1.dx : s.first.dx) - s.last.dx).abs() > 11;
      case Handzug.kreis:
        return _drehung(s).abs() > math.pi * 1.7;
      case Handzug.weg || Handzug.hoch || Handzug.tippen || Handzug.still:
        return false;
    }
  }

  /// Wie oft es hin und her ging, kleine Zitterer zählen nicht.
  static int _wenden(List<Offset> s, double Function(Offset) wert, double ab) {
    var n = 0, richtung = 0, ende = wert(s.first);
    for (final p in s) {
      final d = wert(p) - ende;
      if (richtung == 0 ? d.abs() > ab : d * richtung < -ab) {
        if (richtung != 0) n++;
        richtung = d > 0 ? 1 : -1;
        ende = wert(p);
      } else if (d * richtung > 0) {
        ende = wert(p);
      }
    }
    return n;
  }

  /// Um wie viel sich die Richtung im Ganzen gedreht hat.
  static double _drehung(List<Offset> s) {
    var summe = 0.0, von = s.first;
    double? alt;
    for (final p in s) {
      final d = p - von;
      if (d.distance < 2) continue;
      final w = d.direction;
      if (alt != null) {
        var x = w - alt;
        if (x > math.pi) x -= 2 * math.pi;
        if (x < -math.pi) x += 2 * math.pi;
        // Umkehren ist kein Kreis.
        if (x.abs() < 2.2) summe += x;
      }
      alt = w;
      von = p;
    }
    return summe;
  }

  /// Etwas war deutlich zu sehen. Hat es gestimmt?
  Zeichending? _getan(Eigenhand h, Handzug zug) {
    final z = jetzt, da = zug == Handzug.weg || zug == Handzug.hoch || zug == Handzug.huepfen || zug == Handzug.kreis || zug == Handzug.wackeln || ortPasst(h);
    h
      ..tipps = 0
      ..vonVorn();
    if (formPasst(h) && da && zug == z.zug) {
      if (!nebenPasst(h)) return Zeichending.beide;
      return _gut();
    }
    if (spricht) {
      final o = koerper.stelle(h.form, h.ort, h.rechts, andere(h).ort);
      fehler++;
      return satz.any((i) {
            final x = zeichenschatz[worte[i].id]!;
            return x.form == h.form && x.zug == zug && (x.ort == o || zug == Handzug.huepfen);
          })
          ? Zeichending.anderes
          : Zeichending.unsinn;
    }
    if (!formPasst(h)) return Zeichending.form;
    return da && ortPasst(h) || zug != z.zug ? Zeichending.zug : Zeichending.stelle;
  }

  Zeichending _gut() {
    pause = spricht ? 1.5 : 2.2;
    stufe = 0;
    if (spricht && stelle >= satz.length - 1) geschafft = true;
    notifyListeners();
    return Zeichending.gut;
  }

  /// Was gelernt ist, steht auf dem Block. Beim Sprechen ist es durchgestrichen.
  bool erledigt(int i) => spricht ? i < stelle || geschafft : i < stelle || i == stelle && pause > 0;

  void schritt(double dt, void Function(Zeichending) sag, {Eigenhand? gefasst}) {
    for (final h in haende) {
      if (h.tippzeit > 0 && (h.tippzeit -= dt) <= 0) h.tipps = 0;
      if (h == gefasst && h.form != null && !h.ruht && frei) {
        h.steht += dt;
        if (h.steht > 0.9 && koerper.stelle(h.form, h.ort, h.rechts, andere(h).ort) != null) {
          h.steht = -60;
          if (!spricht || satz.any((i) => zeichenschatz[worte[i].id]!.zug == Handzug.still && zeichenschatz[worte[i].id]!.form == h.form)) {
            // Beim Lernen heißt stillhalten auch: Ich weiß nicht weiter.
            if (_getan(h, Handzug.still) case final w?) sag(w);
          }
        }
      }
    }
    if (pause <= 0) return;
    pause -= dt;
    if (pause > 0) return;
    if (geschafft) {
      fertig = true;
      sag(Zeichending.geschafft);
      notifyListeners();
      return;
    }
    stelle++;
    if (!spricht && stelle >= worte.length) {
      spricht = true;
      stelle = 0;
      sag(Zeichending.alle);
    }
    for (final h in haende) {
      h
        ..ruht = true
        ..form = null
        ..ort = koerper.ruhe(h.rechts)
        ..haelt = null
        ..tippzeit = 0
        ..tipps = 0
        ..vonVorn();
    }
    notifyListeners();
  }

  /// Der Reihe nach: noch einmal vormachen, die Hand formen, sie hinlegen, es für einen tun.
  int tipp() {
    if (!frei) return 0;
    hilfen++;
    final z = jetzt, h = haende[1], n = haende[0];
    switch (stufe++) {
      case 0:
        break;
      case 1:
        h.form = z.form;
        if (z.beide || z.unter != null) n.form = z.beide ? z.form : z.unter;
      case 2:
        n.form = z.beide ? z.form : z.unter ?? n.form;
        h.form = z.form;
        if (z.beide) {
          n
            ..ruht = false
            ..ort = koerper.griff(z.form, z.ort, false, h.ort).$1;
        } else if (z.unter != null) {
          n
            ..ruht = false
            ..ort = Offset(42, koerper.schulter + 18);
        }
        h
          ..ruht = false
          ..ort = koerper.griff(z.form, z.ort, true, n.ort).$1;
      default:
        _gut();
        return 4;
    }
    notifyListeners();
    return stufe;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(0, 3 - math.max(0, fehler - 1) ~/ 2 - hilfen ~/ 3));
}
