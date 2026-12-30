import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Was ein Radio braucht, in der Reihenfolge, in der der Strom herumgeht: von der Batterie zur Antenne und zuletzt wieder zurück.
enum Radioplatz { antenne, detektor, lautsprecher, strom }

/// Etwas, das auf der Decke liegt. Ohne [platz] taugt es für gar nichts.
class Radioteil {
  Radioteil(this.nr, Map<String, Object?> j) : was = j.text('was'), name = j.text('name'), text = j.text('text'), falsch = j.text('falsch'), wer = j.text('wer'), platz = Radioplatz.values.asNameMap()[j.text('platz')];

  final int nr;

  /// Das Bild, der Name, was jemand ([wer]) sagt, wenn es sitzt, und was, wenn es woanders liegt.
  final String was, name, text, falsch, wer;
  final Radioplatz? platz;
  bool sitzt = false;
  double seitFest = 99, seitNein = 99;
}

/// Eine Schraube am Rand eines Platzes, links oder rechts davon.
class Klemme {
  const Klemme(this.platz, {required this.rechts});
  final Radioplatz platz;
  final bool rechts;
  int get nr => platz.index * 2 + (rechts ? 1 : 0);
}

final klemmen = [
  for (final p in Radioplatz.values) ...[Klemme(p, rechts: false), Klemme(p, rechts: true)],
];

/// Ein blanker Draht von einer Klemme zur anderen.
class Radiodraht {
  Radiodraht(this.a, this.b, this.weg);
  final Klemme a, b;
  List<Offset> weg;
  double seit = 0;
  bool an(Klemme k) => a == k || b == k;
  bool verbindet(Radioplatz x, Radioplatz y) => a.platz == x && b.platz == y || a.platz == y && b.platz == x;
}

/// Das Brett mit seinen vier Plätzen. Drähte müssen um die Teile herum.
class Radiobrett {
  Radiobrett(this.r, this.folge) {
    final b = r.width < 57 ? math.min(14.0, r.width * 0.26) : math.min(17.6, r.width * 0.28), h = math.min(12.4, r.height * 0.29);
    for (final (i, p) in folge.indexed) {
      kasten[p] = Rect.fromCenter(center: Offset(r.left + r.width * (i.isEven ? 0.268 : 0.732), r.top + r.height * (i < 2 ? 0.285 : 0.745)), width: b, height: h);
    }
    for (final k in klemmen) {
      final q = kasten[k.platz]!;
      orte.add(Offset(k.rechts ? q.right + 1.9 : q.left - 1.9, q.center.dy));
    }
  }

  final Rect r;

  /// Welcher Platz wo ist: oben links, oben rechts, unten links, unten rechts.
  final List<Radioplatz> folge;
  final kasten = <Radioplatz, Rect>{};
  final orte = <Offset>[];

  Offset ort(Klemme k) => orte[k.nr];

  Klemme? klemmeBei(Offset p, double weit) {
    Klemme? n;
    for (final k in klemmen) {
      final d = (p - ort(k)).distance;
      if (d < weit) {
        weit = d;
        n = k;
      }
    }
    return n;
  }

  Radioplatz? platzBei(Offset p, [double rand = 2.6]) {
    for (final e in kasten.entries) {
      if (e.value.inflate(rand).contains(p)) return e.key;
    }
    return null;
  }

  static const _wand = 0.6, _knauf = 1.5;

  /// Schiebt [p] aus den Teilen und den fremden Klemmen hinaus und hält es auf dem Brett.
  Offset hinaus(Offset p, Set<Klemme> ausser) {
    final i = r.deflate(1.1);
    var q = Offset(p.dx.clamp(i.left, i.right), p.dy.clamp(i.top, i.bottom));
    for (final k in kasten.values) {
      final w = k.inflate(_wand);
      if (!w.contains(q)) continue;
      final l = q.dx - w.left, re = w.right - q.dx, o = q.dy - w.top, u = w.bottom - q.dy, m = math.min(math.min(l, re), math.min(o, u));
      q = m == l ? Offset(w.left - 0.01, q.dy) : (m == re ? Offset(w.right + 0.01, q.dy) : (m == o ? Offset(q.dx, w.top - 0.01) : Offset(q.dx, w.bottom + 0.01)));
    }
    for (final k in klemmen) {
      if (ausser.contains(k)) continue;
      final d = q - ort(k);
      if (d.distance < _knauf) q = ort(k) + (d.distance < 0.01 ? const Offset(0, _knauf) : d / d.distance * _knauf);
    }
    return q;
  }

  /// Der kürzeste Weg von [a] nach [b], der nichts berührt, oder nichts, wenn keiner frei ist.
  List<Offset>? suche(Klemme a, Klemme b, Iterable<Radiodraht> draehte) {
    const n = 0.8;
    final i = r.deflate(1.1), w = (i.width / n).floor() + 1, h = (i.height / n).floor() + 1, zu = List.filled(w * h, false), von = ort(a), bis = ort(b);
    Offset punkt(int k) => Offset(i.left + (k % w) * n, i.top + (k ~/ w) * n);
    int feld(Offset p) => ((p.dy - i.top) / n).round().clamp(0, h - 1) * w + ((p.dx - i.left) / n).round().clamp(0, w - 1);
    void sperre(Offset m, double weit) {
      for (var y = ((m.dy - weit - i.top) / n).floor(); y <= (m.dy + weit - i.top) / n; y++) {
        for (var x = ((m.dx - weit - i.left) / n).floor(); x <= (m.dx + weit - i.left) / n; x++) {
          if (x < 0 || y < 0 || x >= w || y >= h) continue;
          if ((punkt(y * w + x) - m).distance < weit) zu[y * w + x] = true;
        }
      }
    }

    for (var k = 0; k < zu.length; k++) {
      final p = punkt(k);
      if (kasten.values.any((q) => q.inflate(_wand).contains(p))) zu[k] = true;
    }
    for (final k in klemmen) {
      if (k != a && k != b) sperre(ort(k), 1.9);
    }
    for (final d in draehte) {
      for (final p in d.weg) {
        sperre(p, 1.35);
      }
    }
    final start = feld(von), ziel = feld(bis), kosten = List.filled(w * h, double.infinity), woher = List.filled(w * h, -1), offen = <(double, int)>[(0, start)];
    if (zu[start] || zu[ziel]) return null;
    kosten[start] = 0;
    while (offen.isNotEmpty) {
      // Wenige Felder: Ein einfacher Haufen reicht.
      final (_, k) = _nimm(offen);
      if (k == ziel) break;
      final x = k % w, y = k ~/ w;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx, ny = y + dy;
          if ((dx == 0 && dy == 0) || nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
          final j = ny * w + nx;
          if (zu[j] || dx != 0 && dy != 0 && (zu[y * w + nx] || zu[ny * w + x])) continue;
          final c = kosten[k] + (dx != 0 && dy != 0 ? 1.4143 : 1);
          if (c >= kosten[j] - 1e-9) continue;
          kosten[j] = c;
          woher[j] = k;
          _lege(offen, (c + (punkt(j) - bis).distance / n, j));
        }
      }
    }
    if (kosten[ziel].isInfinite) return null;
    final weg = <Offset>[bis];
    for (var k = woher[ziel]; k > 0 && k != start; k = woher[k]) {
      weg.add(punkt(k));
    }
    weg.add(von);
    return _glatt(weg.reversed.toList());
  }

  static (double, int) _nimm(List<(double, int)> h) {
    final erstes = h.first, letztes = h.removeLast();
    if (h.isEmpty) return erstes;
    var i = 0;
    while (true) {
      var k = 2 * i + 1;
      if (k >= h.length) break;
      if (k + 1 < h.length && h[k + 1].$1 < h[k].$1) k++;
      if (h[k].$1 >= letztes.$1) break;
      h[i] = h[k];
      i = k;
    }
    h[i] = letztes;
    return erstes;
  }

  static void _lege(List<(double, int)> h, (double, int) e) {
    h.add(e);
    var i = h.length - 1;
    while (i > 0 && h[(i - 1) ~/ 2].$1 > e.$1) {
      h[i] = h[(i - 1) ~/ 2];
      i = (i - 1) ~/ 2;
    }
    h[i] = e;
  }

  /// Nimmt den Treppen die Ecken.
  static List<Offset> _glatt(List<Offset> w) {
    var a = w;
    for (var n = 0; n < 6; n++) {
      a = [a.first, for (var i = 1; i < a.length - 1; i++) (a[i - 1] + a[i] * 2 + a[i + 1]) / 4, a.last];
    }
    return a;
  }

  static double laenge(List<Offset> w) {
    var l = 0.0;
    for (var i = 1; i < w.length; i++) {
      l += (w[i] - w[i - 1]).distance;
    }
    return l;
  }
}

/// Eine Stelle auf dem Kristall, an der man etwas hört.
class Kristallfleck {
  Kristallfleck(this.nr, Map<String, Object?> j, this.ort) : richtig = j.ja('richtig'), text = j.text('text'), wer = j.text('wer'), klang = j.text('klang', 'quelle_funk'), hoehe = j.zahl('hoehe', 1);

  final int nr;
  final bool richtig;
  final String text, wer, klang;
  final double hoehe;

  /// In Einheiten des Kristalls, seine Mitte ist null.
  final Offset ort;
  bool gesagt = false;
  double gehoert = 0;
}

enum Radiophase { teile, draehte, kristall, fertig }

enum Radioding {
  /// Ein Teil sitzt, das letzte sitzt, es gehört woandershin, es taugt zu nichts.
  sitzt,
  alle,
  woanders,
  unnuetz,

  /// Ein Draht hält, der letzte hält, einer ist wieder ab, einer fiel zu Boden.
  draht,
  strom,
  ab,
  los,

  /// Berührt, zwei Falsche verbunden, an der Batterie vertauscht, die Klemme ist voll, die beiden sind schon verbunden, kein Weg frei.
  kurz,
  quer,
  verpolt,
  belegt,
  schon,
  zu,

  /// Auf dem Kristall: Hier ist etwas anderes, hier ist es, weggerutscht, und es hält.
  fleck,
  da,
  rutscht,
  geschafft,
}

typedef Radiomelder = void Function(Radioding was, {Radioteil? teil, Kristallfleck? fleck});

/// Ein Radio aus lauter Sachen, die keins sind: erst hinlegen, dann verdrahten, dann mit der Nadel die Stelle suchen, an der jemand redet.
class RadiobauSpiel extends ChangeNotifier {
  RadiobauSpiel(this.szene) {
    teile = [for (final (i, j) in szene.liste('teile').indexed) Radioteil(i, j)];
    final f = [for (final n in szene.text('plaetze').split(',')) ?Radioplatz.values.asNameMap()[n.trim()]];
    folge = f.toSet().length == 4 ? f : const [Radioplatz.antenne, Radioplatz.detektor, Radioplatz.strom, Radioplatz.lautsprecher];
    plusRechts = szene.text('plus', 'rechts') == 'rechts';
    zittern = szene.ganz('zittern', 2);
    final z = math.Random(szene.ganz('saat', 3)), l = szene.liste('flecken'), orte = <Offset>[];
    for (final _ in l) {
      var o = Offset.zero, weit = -1.0;
      // Der beste von vielen Würfen: möglichst weit weg von allen anderen.
      for (var i = 0; i < 40; i++) {
        final q = Offset(z.nextDouble() * 30 - 15, z.nextDouble() * 13 - 6.5);
        if (!imKristall(q, 3)) continue;
        final d = orte.isEmpty ? z.nextDouble() * 9 : orte.map((p) => (p - q).distance).reduce(math.min);
        if (math.min(d, 13) + z.nextDouble() > weit) {
          weit = math.min(d, 13);
          o = q;
        }
      }
      orte.add(o);
    }
    flecken = [for (final (i, j) in l.indexed) Kristallfleck(i, j, orte[i])];
    _wackel = [for (var i = 0; i < zittern; i++) Offset.fromDirection(z.nextDouble() * 2 * math.pi, 5.2)];
    // Die Nadel steht am Anfang da, wo am wenigsten zu hören ist.
    nadel = const [Offset(-15, -5), Offset(15, -5), Offset(-15, 5), Offset(15, 5), Offset.zero].reduce((a, b) => _fern(a) >= _fern(b) ? a : b);
  }

  double _fern(Offset p) => flecken.isEmpty ? 0 : flecken.map((f) => (f.ort - p).distance).reduce(math.min);

  final Map<String, Object?> szene;
  late final List<Radioteil> teile;
  late final List<Radioplatz> folge;
  late final List<Kristallfleck> flecken;
  late final List<Offset> _wackel;

  /// An welcher Seite der Batterie das Plus ist, und wie oft die Nadel wegrutscht, weil sich jemand zu sehr freut.
  late final bool plusRechts;
  late final int zittern;

  /// So groß ist der Kristall, von der Mitte aus.
  static const breit = 19.0, hoch = 9.6;

  /// So nah muss die Nadel sein, damit man etwas versteht, und so lange muss sie es bleiben.
  static const nah = 2.0, haltezeit = 1.3;

  static bool imKristall(Offset p, [double rand = 0]) => math.pow(p.dx.abs() / (breit - rand), 2.6) + math.pow(p.dy.abs() / (hoch - rand), 2.6) < 1;

  Radiobrett? _brett;
  Radiobrett get brett => _brett!;

  /// Ein neues Maß, wenn das Gerät gedreht wird. Die Drähte wandern mit.
  set brett(Radiobrett b) {
    final alt = _brett;
    _brett = b;
    zug = null;
    if (alt == null) return;
    Offset um(Offset p) => Offset(b.r.left + (p.dx - alt.r.left) / alt.r.width * b.r.width, b.r.top + (p.dy - alt.r.top) / alt.r.height * b.r.height);
    for (final d in draehte) {
      d.weg = [b.ort(d.a), for (final p in d.weg.skip(1).take(math.max(0, d.weg.length - 2))) um(p), b.ort(d.b)];
    }
  }

  Radiophase phase = Radiophase.teile;
  final draehte = <Radiodraht>[];

  /// Der Draht, den man gerade zieht.
  ({Klemme von, List<Offset> weg})? zug;

  /// Wo ein Funke sprang, und wie lange das her ist.
  Offset funke = Offset.zero;
  double seitFunke = 99;

  late Offset nadel;

  /// Wie lange die Nadel schon ruhig an der richtigen Stelle steht.
  double halt = 0, vorbei = 0, seitRutsch = 99;
  int gerutscht = 0, irrtum = 0, tipps = 0;
  bool _fuehrt = false, _warDa = false;

  bool get geschafft => phase == Radiophase.fertig;
  bool get fertig => geschafft && vorbei > 1.8;
  double get ganzeZeit => haltezeit * (zittern + 1);
  int get sitzen => teile.where((t) => t.sitzt).length;
  int get noetig => teile.where((t) => t.platz != null).length;
  Radioteil? auf(Radioplatz p) => teile.where((t) => t.sitzt && t.platz == p).firstOrNull;
  Radiodraht? drahtAn(Klemme k) => draehte.where((d) => d.an(k)).firstOrNull;
  bool plus(Klemme k) => k.platz == Radioplatz.strom && k.rechts == plusRechts;

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps;
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= 1 ? 3 : (f <= 4 ? 2 : (f <= 8 ? 1 : 0)));
  }

  // ------------------------------------------------------------------ Hinlegen

  Radioding? lege(Radioteil t, Radioplatz p) {
    if (phase != Radiophase.teile || t.sitzt || auf(p) != null) return null;
    notifyListeners();
    if (t.platz != p) {
      irrtum++;
      t.seitNein = 0;
      return t.platz == null ? Radioding.unnuetz : Radioding.woanders;
    }
    t
      ..sitzt = true
      ..seitFest = 0;
    if (sitzen < noetig) return Radioding.sitzt;
    phase = Radiophase.draehte;
    return Radioding.alle;
  }

  // ---------------------------------------------------------------- Verdrahten

  static const _schritt = 0.35, _beruehrt = 0.85;

  /// Fängt an der Klemme [k] einen Draht an.
  Radioding? fasse(Klemme k) {
    if (phase != Radiophase.draehte) return null;
    if (drahtAn(k) != null) return Radioding.belegt;
    zug = (von: k, weg: [brett.ort(k)]);
    notifyListeners();
    return null;
  }

  /// Führt den Draht auf [ziel] zu, um die Teile herum. Berührt er einen anderen, gibt es einen Funken.
  Radioding? ziehe(Offset ziel) {
    final z = zug;
    if (z == null) return null;
    final hin = brett.klemmeBei(ziel, 2.6), ausser = {z.von, if (hin != null && drahtAn(hin) == null) hin}, w = z.weg;
    for (var i = 0; i < 240; i++) {
      final hier = w.last, d = ziel - hier;
      if (d.distance < _schritt) break;
      final p = brett.hinaus(hier + d / d.distance * _schritt, ausser);
      if ((p - hier).distance < 0.06) break;
      for (final x in draehte) {
        if (x.weg.any((q) => (q - p).distance < _beruehrt)) {
          funke = p;
          seitFunke = 0;
          zug = null;
          irrtum++;
          notifyListeners();
          return Radioding.kurz;
        }
      }
      // Wer zurückfährt, wickelt den Draht wieder auf.
      final alt = w.indexWhere((q) => (q - p).distance < _schritt * 0.8);
      if (alt >= 0 && alt < w.length - 3) {
        w.removeRange(alt + 1, w.length);
      } else {
        w.add(p);
      }
    }
    notifyListeners();
    return null;
  }

  Radioding? lasse(Offset ziel) {
    final z = zug;
    if (z == null) return null;
    zug = null;
    notifyListeners();
    final k = brett.klemmeBei(ziel, 3.4);
    if (k == null || k == z.von || (z.weg.last - brett.ort(k)).distance > 4) return Radioding.los;
    return _verbinde(z.von, k, [...z.weg, brett.ort(k)]);
  }

  /// Von Klemme zu Klemme, ohne zu zeichnen: Der Draht sucht sich seinen Weg selbst.
  Radioding? spanne(Klemme a, Klemme b) {
    if (phase != Radiophase.draehte || a == b) return null;
    final nein = _pruefe(a, b);
    if (nein != null) return _nein(nein, b);
    final w = brett.suche(a, b, draehte);
    return w == null ? Radioding.zu : _verbinde(a, b, w);
  }

  Radioding? _pruefe(Klemme a, Klemme b) {
    if (drahtAn(a) != null || drahtAn(b) != null) return Radioding.belegt;
    final x = a.platz, y = b.platz;
    if (draehte.any((d) => d.verbindet(x, y))) return Radioding.schon;
    if ((x.index - y.index).abs() % 2 == 0) return Radioding.quer;
    final s = x == Radioplatz.strom ? a : (y == Radioplatz.strom ? b : null), anderer = s == a ? y : x;
    if (s != null && plus(s) != (anderer == Radioplatz.lautsprecher)) return Radioding.verpolt;
    return null;
  }

  Radioding _nein(Radioding was, Klemme b) {
    if (was != Radioding.belegt && was != Radioding.schon) irrtum++;
    funke = brett.ort(b);
    seitFunke = 0;
    notifyListeners();
    return was;
  }

  Radioding _verbinde(Klemme a, Klemme b, List<Offset> weg) {
    final nein = _pruefe(a, b);
    if (nein != null) return _nein(nein, b);
    draehte.add(Radiodraht(a, b, weg));
    notifyListeners();
    if (draehte.length < 4) return Radioding.draht;
    phase = Radiophase.kristall;
    return Radioding.strom;
  }

  /// Nimmt den Draht wieder ab, der [p] am nächsten ist.
  Radioding? trenne(Offset p, double weit) {
    if (phase != Radiophase.draehte) return null;
    Radiodraht? n;
    for (final d in draehte) {
      for (final q in d.weg) {
        if ((q - p).distance < weit) {
          weit = (q - p).distance;
          n = d;
        }
      }
    }
    if (n == null) return null;
    draehte.remove(n);
    notifyListeners();
    return Radioding.ab;
  }

  static const _ring = [(Radioplatz.antenne, Radioplatz.detektor), (Radioplatz.detektor, Radioplatz.lautsprecher), (Radioplatz.lautsprecher, Radioplatz.strom), (Radioplatz.strom, Radioplatz.antenne)];

  /// Vier Drähte, die sich nicht berühren. Es gibt immer welche.
  static List<Radiodraht>? loesung(Radiobrett b, {required bool plusRechts}) {
    const folgen = [
      [0, 1, 2, 3], [2, 3, 0, 1], [1, 2, 3, 0], [3, 0, 1, 2], [0, 2, 1, 3], [1, 3, 0, 2], [3, 2, 1, 0], [2, 1, 0, 3], //
    ];
    List<Radiodraht>? beste;
    var kurz = double.infinity;
    for (var m = 0; m < 8; m++) {
      // Jedes Teil, außer der Batterie, ist egal herum recht: [m] sagt, welche Klemme zum Vorgänger zeigt.
      Klemme klemme(Radioplatz p, bool zumNaechsten) {
        final rechts = p == Radioplatz.strom ? (zumNaechsten ? !plusRechts : plusRechts) : ((m >> p.index) & 1 == 1) == zumNaechsten;
        return klemmen[p.index * 2 + (rechts ? 1 : 0)];
      }

      for (final f in folgen) {
        final da = <Radiodraht>[];
        for (final i in f) {
          final (x, y) = _ring[i];
          final a = klemme(x, true), e = klemme(y, false), w = b.suche(a, e, da);
          if (w == null) break;
          da.add(Radiodraht(a, e, w));
        }
        if (da.length < 4) continue;
        final l = da.fold(0.0, (s, d) => s + Radiobrett.laenge(d.weg));
        if (l < kurz) {
          kurz = l;
          beste = da;
        }
        break;
      }
    }
    return beste;
  }

  // ------------------------------------------------------------------ Kristall

  double staerke(Kristallfleck f) {
    final d = (nadel - f.ort).distance / 3.7;
    return math.exp(-d * d / 2);
  }

  bool klar(Kristallfleck f) => (nadel - f.ort).distance < nah;
  Kristallfleck get gesucht => flecken.firstWhere((f) => f.richtig);

  void setze(Offset p) {
    if (phase != Radiophase.kristall) return;
    _fuehrt = false;
    nadel = halte(p);
    notifyListeners();
  }

  /// Hält [p] auf dem Kristall.
  static Offset halte(Offset p) {
    for (var i = 0; i < 40 && !imKristall(p, 0.8); i++) {
      p *= 0.96;
    }
    return p;
  }

  // ---------------------------------------------------------------------- Tipp

  Radioding? tipp(Radiomelder melde) {
    if (geschafft) return null;
    tipps++;
    switch (phase) {
      case Radiophase.teile:
        final t = teile.firstWhere((t) => t.platz != null && !t.sitzt), was = lege(t, t.platz!);
        if (was != null) melde(was, teil: t);
        return was;
      case Radiophase.draehte:
        zug = null;
        // Zuerst ein Draht zu denen, die schon liegen, und wenn da kein Weg mehr ist, alle neu.
        for (final (x, y) in _ring) {
          if (draehte.any((d) => d.verbindet(x, y))) continue;
          for (final a in klemmen.where((k) => k.platz == x)) {
            for (final b in klemmen.where((k) => k.platz == y)) {
              if (_pruefe(a, b) != null) continue;
              final w = brett.suche(a, b, draehte);
              if (w == null || !_gehtNoch([...draehte, Radiodraht(a, b, w)])) continue;
              final was = _verbinde(a, b, w);
              melde(was);
              return was;
            }
          }
        }
        final alle = loesung(brett, plusRechts: plusRechts)!, n = draehte.length;
        draehte
          ..clear()
          ..addAll(alle.take(math.min(n, 3)));
        final d = alle[draehte.length], was = _verbinde(d.a, d.b, d.weg);
        melde(was);
        return was;
      case Radiophase.kristall:
        _fuehrt = true;
        notifyListeners();
      case Radiophase.fertig:
    }
    return null;
  }

  /// Lässt sich der Ring mit diesen Drähten noch schließen?
  bool _gehtNoch(List<Radiodraht> da) {
    if (da.length == 4) return true;
    for (final (x, y) in _ring) {
      if (da.any((d) => d.verbindet(x, y))) continue;
      for (final a in klemmen.where((k) => k.platz == x && !da.any((d) => d.an(k)))) {
        for (final b in klemmen.where((k) => k.platz == y && !da.any((d) => d.an(k)))) {
          final s = x == Radioplatz.strom ? a : (y == Radioplatz.strom ? b : null), anderer = s == a ? y : x;
          if (s != null && plus(s) != (anderer == Radioplatz.lautsprecher)) continue;
          final w = brett.suche(a, b, da);
          if (w != null && _gehtNoch([...da, Radiodraht(a, b, w)])) return true;
        }
      }
      return false;
    }
    return false;
  }

  // ----------------------------------------------------------------------- Uhr

  void schritt(double dt, Radiomelder melde) {
    if (geschafft) vorbei += dt;
    seitFunke += dt;
    seitRutsch += dt;
    for (final t in teile) {
      t
        ..seitFest += dt
        ..seitNein += dt;
    }
    for (final d in draehte) {
      d.seit += dt;
    }
    if (phase != Radiophase.kristall) return;
    final g = gesucht;
    if (_fuehrt) {
      final d = g.ort - nadel;
      nadel += d.distance < dt * 9 ? d : d / d.distance * dt * 9;
    }
    for (final f in flecken) {
      if (f.richtig || f.gesagt || !klar(f)) continue;
      f.gehoert += dt;
      if (f.gehoert > 0.8) {
        f.gesagt = true;
        melde(Radioding.fleck, fleck: f);
      }
    }
    final da = klar(g);
    if (da && !_warDa) melde(Radioding.da, fleck: g);
    _warDa = da;
    if (!da) {
      halt = math.max(haltezeit * gerutscht, halt - dt * 0.7);
      return;
    }
    halt += dt;
    if (gerutscht < zittern && halt > haltezeit * (gerutscht + 1)) {
      // Jemand hat sich gefreut, und die Nadel ist wieder weg.
      final w = _wackel[gerutscht++];
      seitRutsch = 0;
      _fuehrt = false;
      nadel = halte(imKristall(g.ort + w, 1) ? g.ort + w : g.ort - w);
      _warDa = false;
      melde(Radioding.rutscht);
    } else if (halt >= ganzeZeit) {
      phase = Radiophase.fertig;
      melde(Radioding.geschafft, fleck: g);
    }
    notifyListeners();
  }
}
