import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'bild/fundstuecke.dart';
import 'bild/stift.dart' show MaterialZufall;
import 'bild/umriss.dart';
import 'bild/untergrund.dart' show Untergrund;
import 'handgriff.dart';

/// Womit man eine Stelle absucht.
enum Suchwerkzeug { hand, lupe, lampe, uv, pinsel }

/// Wodurch eine Spur sichtbar wird (Feld `sicht`).
enum Sicht {
  /// Liegt offen da oder unter etwas, das man wegschieben kann.
  offen,

  /// Winzig: nur unter der Lupe zu erkennen.
  lupe,

  /// Vertiefung: nur im schrägen Licht der Lampe zu sehen.
  lampe,

  /// Weggewischt: leuchtet nur unter UV-Licht.
  uv,

  /// Unter Staub, Sand, Asche oder Schnee.
  pinsel;

  Suchwerkzeug get werkzeug => switch (this) {
    offen => Suchwerkzeug.hand,
    lupe => Suchwerkzeug.lupe,
    lampe => Suchwerkzeug.lampe,
    uv => Suchwerkzeug.uv,
    pinsel => Suchwerkzeug.pinsel,
  };
}

/// Ein Ding in der Szene: Spur, Beiwerk oder Decke. Ort und Größe in Einheiten.
class SuchDing {
  SuchDing({
    required this.was,
    required this.x,
    required this.y,
    required this.dreh,
    required this.gross,
    required this.samen,
    this.farbe,
    this.id,
    this.name = '',
    this.text = '',
    this.sicht = Sicht.offen,
    this.noetig = true,
    this.lose = false,
    this.unter = false,
    this.haengt = false,
    this.ueber,
    this.auf,
    this.kennung,
  });

  final String was;

  /// Ort in Hundertsteln der freien Fläche.
  final double x, y;
  final double gross;
  final int samen;
  final Color? farbe;

  /// Kennung eines Fundes, sonst null.
  final String? id;
  final String name, text;
  final Sicht sicht;
  final bool noetig;

  /// Lässt sich mit der Hand wegschieben.
  final bool lose;

  /// Liegt unter Staub oder Sand und ist erst zu sehen, wenn darüber gepinselt ist. Alles andere
  /// liegt oben darauf: Der Belag ist alt, die Spur ist von heute Nacht.
  final bool unter;

  /// Im Schrank: hängt an der Stange, statt auf dem Boden zu liegen.
  final bool haengt;

  /// Kennung des Fundes, auf dem dieses Ding liegt.
  final String? ueber;

  /// Kennung des Dings, an dem dieser Fund sitzt. [x] und [y] zählen dann in dessen
  /// Einheiten von seiner Mitte aus: So bleibt ein Tropfen auf jedem Schirm auf dem Deckel.
  final String? auf;

  /// Kennung, unter der `auf` ein Ding findet, das selbst kein Fund ist.
  final String? kennung;

  double dreh;

  /// Ort auf der Fläche in Einheiten, sobald sie vermessen ist.
  Offset ort = Offset.zero;
  bool gefunden = false;

  /// Der wievielte Fund es war; steht auf seinem Spurenschild.
  int nummer = 0;

  /// War die Vertiefung schon einmal im Streiflicht zu erkennen?
  bool gesehen = false;

  /// So viel vom Staub darüber ist weg (0 bis 1).
  double frei = 0;

  bool get istFund => id != null;
  Fundstueck get bild => fundstuecke[was] ?? fundstuecke['knopf']!;
  double get halbeBreite => bild.breite * gross / 2;
  double get halbeHoehe => bild.hoehe * gross / 2;

  /// Liegt [p] (Einheiten) auf dem Ding? Es zählt die wirkliche Form, nicht das Rechteck darum
  /// ([Umriss]). [rand] macht kleine und dünne Dinge greifbar.
  bool trifft(Offset p, {double rand = 0}) {
    final d = p - ort, c = math.cos(-dreh), s = math.sin(-dreh);
    final u = d.dx * c - d.dy * s, v = d.dx * s + d.dy * c;
    if (u.abs() > math.max(halbeBreite, rand) || v.abs() > math.max(halbeHoehe, rand)) return false;
    final form = Umriss.von(was);
    if (form == null) return true;
    bool an(double x, double y) => form.an(x / halbeBreite, y / halbeHoehe);
    if (an(u, v)) return true;
    if (rand <= 0) return false;
    for (final r in [rand / 2, rand]) {
      for (var i = 0; i < 8; i++) {
        if (an(u + math.cos(i * math.pi / 4) * r, v + math.sin(i * math.pi / 4) * r)) return true;
      }
    }
    return false;
  }

  /// Punkte auf dem Ding, dort wo es gerade liegt.
  Iterable<Offset> get punkte {
    final c = math.cos(dreh), s = math.sin(dreh);
    return Umriss.proben(was).map((p) {
      final x = p.dx * halbeBreite, y = p.dy * halbeHoehe;
      return ort + Offset(x * c - y * s, x * s + y * c);
    });
  }
}

/// Was ein Antippen ergeben hat.
enum Tippfolge { nichts, ding, bemerkung, fund }

/// Regeln und Zustand der Nahaufnahme, ohne Bild. Alle Orte in Einheiten.
class NahaufnahmeSpiel extends ChangeNotifier {
  NahaufnahmeSpiel(this.szene) {
    final samen = szene.ganz('samen', _saat(szene.text('titel') + szene.text('grund')));
    final z = MaterialZufall(samen);
    Color? farbe(Map<String, Object?> j) {
      final t = j.text('farbe');
      return t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;
    }

    SuchDing ding(Map<String, Object?> j, int i, {required bool fund}) => SuchDing(
      was: j.text('was', 'knopf'),
      x: j.zahl('x', 50),
      y: j.zahl('y', 50),
      dreh: (j.containsKey('dreh') ? j.zahl('dreh') : z.zwischen(-24, 24)) * math.pi / 180,
      gross: j.zahl('gross', 1),
      samen: samen + i * 17,
      farbe: farbe(j),
      id: fund ? j.text('id') : null,
      name: j.text('name'),
      text: j.text('text'),
      sicht: Sicht.values.asNameMap()[j.text('sicht')] ?? Sicht.offen,
      unter: fund && (j.text('sicht') == 'pinsel' || j.ja('unter')),
      noetig: j.ja('noetig', true),
      lose: !fund && j.ja('lose'),
      haengt: j.ja('haengt'),
      ueber: j['ueber'] as String?,
      auf: j['auf'] as String?,
      kennung: j['id'] as String?,
    );

    for (final (i, j) in szene.liste('funde').indexed) {
      funde.add(ding(j, i + 1, fund: true));
    }
    for (final (i, j) in szene.liste('dinge').indexed) {
      final d = ding(j, i + 101, fund: false);
      (d.lose ? decken : beiwerk).add(d);
    }
    // Streugut: Kleinkram, der die Fläche belebt und nie auf einer Spur liegt.
    final arten = szene.worte('streu');
    if (arten.isNotEmpty) {
      for (var i = 0; i < szene.ganz('menge', 8); i++) {
        for (var versuch = 0; versuch < 12; versuch++) {
          final x = z.zwischen(3, 97), y = z.zwischen(3, 97);
          if ([...funde, ...beiwerk].any((f) => (f.x - x).abs() < 11 && (f.y - y).abs() < 9)) continue;
          beiwerk.add(SuchDing(was: arten[(z.naechste() * arten.length).floor()], x: x, y: y, dreh: z.zwischen(0, math.pi * 2), gross: z.zwischen(0.7, 1.05), samen: samen + 301 + i));
          break;
        }
      }
    }
    werkzeuge = [
      for (final w in Suchwerkzeug.values)
        if (w == Suchwerkzeug.hand ||
            szene.worte('werkzeuge').contains(w.name) ||
            (w == Suchwerkzeug.lampe && dunkel) ||
            (w == Suchwerkzeug.pinsel && belag != null) ||
            funde.any((f) => f.sicht.werkzeug == w))
          w,
    ];
    if (dunkel) werkzeug = Suchwerkzeug.lampe;
  }

  static int _saat(String t) {
    var h = 17;
    for (final c in t.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    return h;
  }

  final Map<String, Object?> szene;
  final List<SuchDing> funde = [], beiwerk = [], decken = [];
  late final List<Suchwerkzeug> werkzeuge;

  /// `licht`: `hell` oder `dunkel`. Im Dunkeln sieht man nur, was die Lampe trifft.
  bool get dunkel => szene.text('licht') == 'dunkel';

  /// Was über den Pinselspuren liegt: `staub`, `sand`, `asche`, `schnee`, `erde`.
  String? get belag => szene['belag'] as String? ?? (funde.any((f) => f.unter) ? 'staub' : null);

  Suchwerkzeug werkzeug = Suchwerkzeug.hand;

  /// Fläche in Einheiten und der Teil, in dem Dinge liegen.
  Size flaeche = const Size(60, 100);
  Rect frei = const Rect.fromLTWH(3, 12, 54, 74);
  bool _vermessen = false;

  /// Zeiger (Finger, Maus, Tasten) und wo die Lampe liegt.
  Offset zeiger = const Offset(30, 50), lampe = const Offset(30, 50);

  SuchDing? gegriffen;
  Offset _griff = Offset.zero;

  /// Striche des Pinsels.
  final List<List<Offset>> striche = [];
  static const pinselRadius = 4.6, lupenRadius = 12.0, lichtRadius = 21.0;

  int tipps = 0, fehlgriffe = 0;
  SuchDing? tippZiel;

  /// Legt alle Dinge auf die Fläche. Bei neuer Größe ziehen sie mit.
  void vermesse(Size f, Rect r) {
    if (_vermessen && f == flaeche && r == frei) return;
    final alt = frei;
    final erst = !_vermessen;
    flaeche = f;
    frei = r;
    _vermessen = true;
    Offset neu(double x, double y) => Offset(r.left + r.width * x / 100, r.top + r.height * y / 100);
    Offset zieh(Offset o) => Offset(r.left + (o.dx - alt.left) / alt.width * r.width, r.top + (o.dy - alt.top) / alt.height * r.height);
    for (final d in [...funde, ...beiwerk]) {
      d.ort = _stelle(_innen(neu(d.x, d.y), d, r), d);
    }
    for (final d in [...funde, ...beiwerk]) {
      final traeger = d.auf == null ? null : [...beiwerk, ...funde].where((t) => t.kennung == d.auf).firstOrNull;
      if (traeger == null) continue;
      final o = Offset(d.x, d.y) * traeger.gross, c = math.cos(traeger.dreh), s = math.sin(traeger.dreh);
      d.ort = traeger.ort + Offset(o.dx * c - o.dy * s, o.dx * s + o.dy * c);
    }
    for (final d in decken) {
      if (!erst) {
        d.ort = _stelle(zieh(d.ort), d);
        continue;
      }
      final ziel = d.ueber == null ? null : _fund(d.ueber!);
      d.ort = _stelle(ziel == null ? neu(d.x, d.y) : ziel.ort + Offset((d.samen % 5 - 2) * 0.3, (d.samen % 7 - 3) * 0.3), d);
    }
    if (erst) {
      zeiger = r.center;
      lampe = Offset(r.left + r.width * 0.32, r.top + r.height * 0.3);
    } else {
      zeiger = zieh(zeiger);
      lampe = zieh(lampe);
      for (final s in striche) {
        for (var i = 0; i < s.length; i++) {
          s[i] = zieh(s[i]);
        }
      }
    }
  }

  static Offset _innen(Offset o, SuchDing d, Rect r) {
    // Ein Hauch weniger als die Hälfte: Gerundet könnte sonst links größer sein als rechts.
    final b = math.min(d.halbeBreite * 0.6, r.width * 0.499), h = math.min(d.halbeHoehe * 0.6, r.height * 0.499);
    return Offset(o.dx.clamp(r.left + b, r.right - b), o.dy.clamp(r.top + h, r.bottom - h));
  }

  late final List<double> _standflaechen = Untergrund.standflaechen(szene.text('grund'));

  /// Im Regal, im Schrank und auf der Fensterbank stehen Dinge auf dem nächsten Brett unter
  /// ihnen, Schilder hängen an dessen Kante. Was höher hängt oder klebt, bleibt, wo es ist.
  Offset _stelle(Offset o, SuchDing d) {
    // Rührlöffel hängen an ihrem Haken, der goldene auch, und mit ihm der Faden an seinem Stiel.
    if (szene.text('grund') == 'loeffelschrank') {
      final haken = Untergrund.loeffelhaken(flaeche.height);
      if (d.was == 'ruehrloeffel') d.dreh = d.dreh.clamp(-0.03, 0.03);
      if (d.was == 'ruehrloeffel' || d.was == 'goldloeffel') return Offset(o.dx, haken + (d.was == 'goldloeffel' ? d.halbeBreite : d.halbeHoehe) * 0.94);
      if (d.was == 'faden') return Offset(o.dx, haken + 17);
    }
    // Auf dem Zettel, ganz nah: Was die Schere hinterlassen hat, sitzt genau am Schnitt.
    if (szene.text('grund') == 'zettelkante') {
      final hoch = switch (d.was) { 'buchstabenspitzen' => 2.3, 'scharte' => 0.75, 'glatter_rand' => 0.35, _ => null };
      if (hoch == null) return o;
      d.dreh = 0;
      return Offset(o.dx, flaeche.height * Untergrund.schnittkante - hoch * d.gross);
    }
    if (_standflaechen.isEmpty) return o;
    final unten = _standflaechen.last * flaeche.height, schrank = szene.text('grund') == 'schrank';
    if (schrank && const {'mantel', 'pelzmantel'}.contains(d.was)) {
      d.dreh = d.dreh.clamp(-0.04, 0.04);
      return Offset(o.dx, Untergrund.stange(flaeche.height) + d.halbeHoehe * 0.95);
    }
    // Hängt an der Stange oder steckt in einem Mantel: [y] zählt von der Stange abwärts.
    if (schrank && d.haengt) return Offset(o.dx, Untergrund.stange(flaeche.height) + d.y * 0.4);
    // Vor dem Fenster liegt der Teppich: Was darauf liegt, bleibt dort.
    if (szene.text('grund') == 'fensterplatz' && o.dy > (1 - Untergrund.fensterteppich) * flaeche.height) return o;
    if (szene.text('grund') == 'wand') {
      // Was lose ist, fällt zu Boden; was fest an der Wand sitzt oder auf den Kacheln liegt, bleibt.
      if (o.dy > unten || (!d.lose && d.was != 'jukebox')) return o;
    } else if (_standflaechen.length == 1 && o.dy < unten - flaeche.height * (schrank ? 0.45 : 0.13)) {
      return o;
    }
    final flach = d.bild.spur || const {'pulver', 'fleck'}.contains(d.was);
    final brett = _standflaechen.map((a) => a * flaeche.height).firstWhere((y) => o.dy <= y + 0.5, orElse: () => unten);
    if (const {'anhaenger', 'preisschild', 'pflanzschild'}.contains(d.was)) return Offset(o.dx, brett + 1.2);
    if (flach) return Offset(o.dx, brett - 0.8);
    d.dreh = d.dreh.clamp(-0.05, 0.05);
    return Offset(o.dx, brett + 0.3 - d.halbeHoehe);
  }

  SuchDing? _fund(String id) {
    for (final f in funde) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Liegt etwas Loses auf dem Fund? Er gilt als verdeckt, solange nicht mehr als die Hälfte von
  /// ihm deutlich zu sehen ist. Ein Stiel, der quer darüber liegt, versteckt ihn nicht.
  bool verdeckt(SuchDing f) {
    if (decken.isEmpty) return false;
    var frei = 0, alle = 0;
    for (final p in f.punkte) {
      alle++;
      if (!decken.any((d) => d.trifft(p))) frei++;
    }
    return frei < alle * 0.6;
  }

  /// Kann man [f] gerade erkennen, mit dem Werkzeug an [zeiger]?
  bool sichtbar(SuchDing f) {
    if (verdeckt(f) || begraben(f)) return false;
    final z = (zeiger - f.ort).distance;
    return switch (f.sicht) {
      Sicht.offen => !dunkel || (lampe - f.ort).distance < lichtRadius * 0.85 || (werkzeug == Suchwerkzeug.uv && z < lichtRadius * 0.7),
      Sicht.lupe => werkzeug == Suchwerkzeug.lupe && z < lupenRadius * 0.62,
      Sicht.lampe => (dunkel || werkzeug == Suchwerkzeug.lampe) && f.gesehen && streiflicht(f) > 0.1,
      Sicht.uv => werkzeug == Suchwerkzeug.uv && z < lichtRadius * 0.8,
      Sicht.pinsel => true,
    };
  }

  /// Liegt [f] noch unter dem Belag?
  bool begraben(SuchDing f) => f.unter && f.frei <= 0.55;

  /// Wie deutlich eine Vertiefung hervortritt: am besten schräg von der Seite.
  double streiflicht(SuchDing f) {
    final d = (lampe - f.ort).distance;
    if (d > lichtRadius * 1.25) return 0;
    return ((d - 2.5) / 6).clamp(0.2, 1.0) * ((lichtRadius * 1.25 - d) / 7).clamp(0.0, 1.0);
  }

  /// Ist [f] eine Vertiefung, die im Licht der Lampe gerade hervortritt?
  bool _imStreiflicht(SuchDing f) => f.sicht == Sicht.lampe && (dunkel || werkzeug == Suchwerkzeug.lampe) && !verdeckt(f) && streiflicht(f) > 0.15;

  void waehle(Suchwerkzeug w) {
    gegriffen = null;
    werkzeug = w;
    notifyListeners();
  }

  /// So weit bleibt die Lampe hinter der Hand, der Lupe oder dem Pinsel zurück.
  static const _nachhang = lichtRadius * 0.45;

  /// Eben ins Dunkle gegriffen, wohin noch kein Licht fiel.
  bool _blind = false;

  void bewege(Offset p) {
    zeiger = p;
    final leuchtet = werkzeug == Suchwerkzeug.lampe, nachgezogen = dunkel && werkzeug != Suchwerkzeug.uv && !leuchtet;
    if (leuchtet) lampe = p;
    // Im Dunkeln hält die andere Hand die Lampe: Sie kommt ein Stück dahinter mit.
    if (nachgezogen) {
      final weg = p - lampe;
      if (weg.distance > _nachhang) lampe = p - weg / weg.distance * _nachhang;
    }
    if (leuchtet || nachgezogen) {
      for (final f in funde) {
        if (f.sicht == Sicht.lampe && streiflicht(f) > 0.6 && !verdeckt(f)) f.gesehen = true;
      }
    }
    final g = gegriffen;
    if (g != null) {
      final neu = p + _griff;
      g.dreh += ((neu.dx - g.ort.dx) * 0.004).clamp(-0.03, 0.03);
      g.ort = Offset(neu.dx.clamp(0.0, flaeche.width), neu.dy.clamp(0.0, flaeche.height));
    }
    notifyListeners();
  }

  /// Finger oder Maustaste unten. Wahr, wenn etwas gegriffen wurde.
  bool druecke(Offset p, {double rand = 2.4}) {
    _blind = dunkel && werkzeug == Suchwerkzeug.hand && (lampe - p).distance > lichtRadius;
    bewege(p);
    if (werkzeug == Suchwerkzeug.hand) {
      for (final d in decken.reversed) {
        if (!d.trifft(p, rand: rand)) continue;
        gegriffen = d;
        _griff = d.ort - p;
        decken
          ..remove(d)
          ..add(d);
        notifyListeners();
        return true;
      }
    }
    if (werkzeug == Suchwerkzeug.pinsel) {
      striche.add([p]);
      _wische(p);
    }
    return false;
  }

  /// Mit dem Pinsel über [p].
  void wische(Offset p) {
    bewege(p);
    if (striche.isEmpty) return;
    final s = striche.last;
    final schritte = math.max(1, ((s.last - p).distance / (pinselRadius * 0.5)).ceil());
    final von = s.last;
    for (var i = 1; i <= schritte; i++) {
      _wische(Offset.lerp(von, p, i / schritte)!);
    }
    s.add(p);
    notifyListeners();
  }

  final Map<SuchDing, Set<int>> _zellen = {};

  void _wische(Offset p) {
    const n = 5;
    for (final f in funde) {
      if (!f.unter || f.frei >= 1) continue;
      final b = math.max(f.halbeBreite, 1.6), h = math.max(f.halbeHoehe, 1.6);
      if ((p - f.ort).distance > pinselRadius + b + h) continue;
      final zellen = _zellen.putIfAbsent(f, () => {});
      for (var i = 0; i < n * n; i++) {
        final o = f.ort + Offset(((i % n) / (n - 1) * 2 - 1) * b * 0.8, ((i ~/ n) / (n - 1) * 2 - 1) * h * 0.8);
        if ((o - p).distance < pinselRadius * 0.92) zellen.add(i);
      }
      f.frei = zellen.length / (n * n);
    }
  }

  void lasse() {
    final g = gegriffen;
    if (g != null) g.ort = _stelle(g.ort, g);
    gegriffen = null;
    notifyListeners();
  }

  /// Antippen an [p]: hebt einen sichtbaren Fund auf oder gibt eine Bemerkung.
  ({Tippfolge folge, SuchDing? ding}) tippe(Offset p, {double rand = 2.6}) {
    // Was im Licht der Lampe schon zu sehen war, darf man sofort antippen. Das Antippen selbst
    // rückt die Lampe genau darüber, dort ist eine Vertiefung kaum noch zu erkennen.
    for (final f in funde) {
      if (_imStreiflicht(f)) f.gesehen = true;
    }
    bewege(p);
    // Ein Tipp ins Finstere holt nur das Licht dorthin.
    if (_blind) {
      _blind = false;
      return (folge: Tippfolge.nichts, ding: null);
    }
    SuchDing? best;
    var nah = double.infinity;
    for (final f in funde) {
      if (f.gefunden || !sichtbar(f)) continue;
      final d = (f.ort - p).distance;
      final reicht = werkzeug == Suchwerkzeug.lupe ? d < lupenRadius * 0.62 : f.trifft(p, rand: rand);
      if (reicht && d < nah) {
        best = f;
        nah = d;
      }
    }
    if (best != null) return (folge: Tippfolge.fund, ding: best);
    for (final d in [...decken.reversed, ...beiwerk.reversed]) {
      if (!d.trifft(p, rand: 1.2)) continue;
      if (d.text.isNotEmpty) return (folge: Tippfolge.bemerkung, ding: d);
      fehlgriffe++;
      return (folge: Tippfolge.ding, ding: d);
    }
    fehlgriffe++;
    return (folge: Tippfolge.nichts, ding: null);
  }

  /// Was gerade offen vor Augen liegt: Funde und Krimskrams gleich, damit nichts verrät, was zählt.
  Iterable<SuchDing> get _vorAugen sync* {
    yield* funde.where((f) => !f.gefunden && (sichtbar(f) || _imStreiflicht(f)));
    if (werkzeug == Suchwerkzeug.lupe) return;
    yield* decken;
    yield* beiwerk.where((d) => !verdeckt(d) && (!dunkel || (lampe - d.ort).distance < lichtRadius * 0.85));
  }

  /// Liegt bei [p] etwas, das man anfassen kann?
  bool greifbar(Offset p, {double rand = 2.6}) => _vorAugen.any((d) => d.trifft(p, rand: d.istFund ? rand : 1.2));

  /// Das nächste kleine Ding neben [p], auf das ein Fadenkreuz von selbst rücken darf.
  Offset? raste(Offset p) {
    Offset? best;
    var nah = 6.0;
    for (final d in _vorAugen) {
      if (math.max(d.halbeBreite, d.halbeHoehe) > 4) continue;
      final weit = (d.ort - p).distance;
      if (weit < nah) {
        best = d.ort;
        nah = weit;
      }
    }
    return best;
  }

  void sichere(SuchDing f) {
    if (!f.gefunden) f.nummer = funde.where((g) => g.gefunden).length + 1;
    f.gefunden = true;
    if (tippZiel == f) tippZiel = null;
    notifyListeners();
  }

  /// Zeigt auf eine noch nicht gefundene Spur, zuerst auf eine nötige.
  SuchDing? tipp() {
    final offen = [...funde.where((f) => !f.gefunden && f.noetig), ...funde.where((f) => !f.gefunden && !f.noetig)];
    if (offen.isEmpty) return null;
    if (tippZiel != offen.first) tipps++;
    tippZiel = offen.first;
    notifyListeners();
    return tippZiel;
  }

  int get anzahl => funde.length;
  int get geschafft => funde.where((f) => f.gefunden).length;

  /// Alles Nötige ist gefunden (oder so viel, wie `genug` verlangt).
  bool get genug {
    final g = szene['genug'];
    return g is num ? geschafft >= g : funde.every((f) => f.gefunden || !f.noetig);
  }

  bool get alles => funde.every((f) => f.gefunden);

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: genug,
    guete: !genug ? 0 : (3 - tipps).clamp(1, 3),
    gefunden: {for (final f in funde) if (f.gefunden) f.id!},
  );
}
