import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../sprechstunde_spiel.dart';
import 'befundbild.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Oben (quer links) sitzen alle in der Reihe, in der Mitte einer auf dem Stuhl, unten (quer rechts) liegt die Kartei.
class Sprechplan {
  Sprechplan(Rect frei, this.g, int n) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.2, ende = g.height * 0.797, b = math.min((g.width - 2.4) / n, 10.5), k = math.min(b - 0.7, 8.6);
      for (var i = 0; i < n; i++) {
        final x = g.width / 2 + (i - (n - 1) / 2) * b;
        leute.add(Rect.fromCenter(center: Offset(x, oben + k / 2), width: k, height: k));
        zettel.add(Rect.fromLTWH(x - k / 2, oben + k + 0.3, k, 4));
      }
      karte = Rect.fromLTRB(1.6, ende - 14.6, g.width - 1.6, ende - 0.4);
      bild = Rect.fromLTRB(1.2, oben + k + 4.9, g.width - 1.2, karte.top - 1);
      rohr = Rect.fromLTWH(bild.left + 0.4, bild.bottom - 10.8, 10.4, 10.4);
      lupe = Rect.fromLTWH(bild.right - 10.8, bild.bottom - 10.8, 10.4, 10.4);
      blase = Offset(bild.right - 9.8, bild.top + 9.8);
      linse = 8.6;
      final b0 = math.min(bild.width * 0.8, bild.height * 0.94);
      breite = b0;
      ecke = Offset(bild.left + bild.width * 0.44 - b0 / 2, bild.top + 1.2);
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), links = g.height * 0.8, ende = g.height * 0.94, reihen = (n / 2).ceil();
      final h = (links - oben) / reihen, k = math.min(h - 4.4, 9.6);
      for (var i = 0; i < n; i++) {
        final x = 2 + 5.4 + (i % 2) * 10.8, y = oben + (i ~/ 2) * h;
        leute.add(Rect.fromLTWH(x - k / 2, y, k, k));
        zettel.add(Rect.fromLTWH(x - 5, y + k + 0.2, 10, 3.6));
      }
      final kb = math.min(38.0, (rechts - 24) * 0.42);
      bild = Rect.fromLTRB(24.4, oben, rechts - kb - 1.2, links);
      karte = Rect.fromLTRB(rechts - kb, oben + 0.4, rechts - 0.4, oben + (ende - oben) * 0.56);
      final q = math.min(12.0, ende - karte.bottom - 2.4), my = (karte.bottom + ende) / 2 + 0.6;
      rohr = Rect.fromCenter(center: Offset(karte.left + kb * 0.27, my), width: q, height: q);
      lupe = Rect.fromCenter(center: Offset(karte.left + kb * 0.73, my), width: q, height: q);
      linse = math.min(8.4, bild.height * 0.24);
      blase = Offset(bild.right - linse - 1.2, bild.top + linse + 1.2);
      breite = bild.height * 0.9;
      ecke = Offset(bild.left + bild.width * 0.42 - breite / 2, bild.top + 0.8);
    }
    final y = karte.bottom - 3.1, w = karte.width;
    zurueck = Rect.fromCenter(center: Offset(karte.left + 4.4, y), width: 6, height: 4.4);
    vor = Rect.fromCenter(center: Offset(karte.right - 4.4, y), width: 6, height: 4.4);
    heften = Rect.fromCenter(center: Offset(karte.center.dx, y), width: math.min(24, w - 18), height: 4.6);
  }

  static const teil = 0.6;

  final Size g;
  final bool hoch;
  final leute = <Rect>[], zettel = <Rect>[];
  late final Rect bild, karte, rohr, lupe, zurueck, vor, heften;

  /// Wo man sieht, was das Hörrohr hört, und wie groß Blase und Linse sind.
  late final Offset blase, ecke;
  late final double linse, breite;
}

class Sprechmaler {
  Sprechmaler(this.p, this.s, {required this.dichte, required this.looks}) {
    zimmer = rastere(Size(p.bild.width, p.bild.height) * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.bild.left, -p.bild.top);
      _zimmer(c);
    });
    _mimen = List.filled(looks.length, null);
    // Kleine Köpfe für die Reihe, die großen entstehen erst, wenn jemand drankommt.
    final k = p.leute.isEmpty ? 1.0 : p.leute.first.width;
    for (final l in looks) {
      final m = Mime(l, k * 1.3, dichte * 1.2, haut: _haut(l));
      kleine.add(
        rastere(Size.square(k) * (dichte * 1.2), (c) {
          c.scale(dichte * 1.2);
          m.male(c, Offset(-k * 0.15, -k * 0.02), k * 1.3, ruhe(m, 1), arme: false);
        }),
      );
      m.dispose();
    }
  }

  final Sprechplan p;
  final SprechSpiel s;
  final double dichte;
  final List<LookDef> looks;
  late final ui.Image zimmer;
  late final List<Mime?> _mimen;
  final kleine = <ui.Image>[];

  void dispose() {
    zimmer.dispose();
    for (final b in kleine) {
      b.dispose();
    }
    for (final m in _mimen) {
      m?.dispose();
    }
  }

  static const _papier = Color(0xFFF6EBD3), _tinte = Color(0xFF332C3E), _messing = Color(0xFFCFA452), _gold = Color(0xFFFFC96B), _gruen = Color(0xFF3E8A5A);

  static Color _haut(LookDef l) => parseHex(l.skin) ?? const Color(0xFFE0B89A);
  Color haut(int i) => _haut(looks[i]);
  Color haar(int i) => parseHex(looks[i].hair) ?? const Color(0xFF6B5442);

  Mime mime(int i) => _mimen[i] ??= Mime(looks[i], p.breite, dichte, haut: haut(i));

  /// Bereitet eine große Figur vor, die bald drankommt. Wahr, wenn es noch etwas zu tun gab.
  bool vorbereiten() {
    for (var d = 0; d < looks.length; d++) {
      final i = (s.sitzt + d) % looks.length;
      if (_mimen[i] == null) {
        mime(i);
        return true;
      }
    }
    return false;
  }

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  // -------------------------------------------------------------- Das Zimmer

  void _zimmer(Canvas c) {
    final b = p.bild, st = Stift(c, 3100);
    c
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(1)))
      ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF20382F), Color(0xFF2C4A3E), Color(0xFF1B2B26)], const [0, 0.55, 1]));
    // Bücherregale, ein wenig unscharf, weil es darauf nicht ankommt.
    final weich = MaskFilter.blur(BlurStyle.normal, b.height * 0.006);
    const ruecken = [Color(0xFF7C5B3E), Color(0xFF4F6B66), Color(0xFF8A7440), Color(0xFF5A4B6A), Color(0xFF6E4A44), Color(0xFF3F5A72), Color(0xFF9A8A66)];
    final fach = b.height * 0.2;
    for (var z = 0; z < 5; z++) {
      final y = b.top + fach * (z + 0.94);
      for (final (von, bis) in [(b.left, b.left + b.width * 0.3), (b.right - b.width * 0.3, b.right)]) {
        var x = von + 0.3;
        while (x < bis - 0.6) {
          final w = st.z.zwischen(0.7, 1.7), h = fach * st.z.zwischen(0.56, 0.82), f = ruecken[st.z.zwischen(0, 6.99).floor()];
          c.drawRect(Rect.fromLTWH(x, y - h, w * 0.92, h), Paint()..color = ton(f, st.z.zwischen(-0.45, -0.22))..maskFilter = weich);
          x += w;
        }
        c.drawRect(Rect.fromLTRB(von, y, bis, y + 0.7), Paint()..color = const Color(0xFF3A271B)..maskFilter = weich);
      }
    }
    // Eine Lampe, die auf den Stuhl zeigt.
    final licht = p.ecke + Offset(p.breite * 0.5, p.breite * 0.36);
    c.drawCircle(licht, p.breite * 0.86, Paint()..shader = ui.Gradient.radial(licht, p.breite * 0.86, const [Color(0x88FFE0A0), Color(0x40FFD080), Color(0x00FFD080)], const [0, 0.5, 1]));
    // Der Ohrensessel.
    final m = p.ecke.dx + p.breite / 2, oben = p.ecke.dy + p.breite * 0.2, w = p.breite * 0.5;
    const leder = Color(0xFF8A5636);
    final lehne = Path()
      ..moveTo(m - w, b.bottom + 4)
      ..cubicTo(m - w * 1.04, oben + w * 0.9, m - w * 1.12, oben + w * 0.2, m - w * 0.78, oben + w * 0.1)
      ..cubicTo(m - w * 0.5, oben - w * 0.08, m + w * 0.5, oben - w * 0.08, m + w * 0.78, oben + w * 0.1)
      ..cubicTo(m + w * 1.12, oben + w * 0.2, m + w * 1.04, oben + w * 0.9, m + w, b.bottom + 4)
      ..close();
    st.koerper(lehne, leder, h: 1, glanz: 0.12, tief: 0.4);
    for (var y = 0; y < 4; y++) {
      for (var x = 0; x < 5; x++) {
        final o = Offset(m + (x - 2 + (y.isOdd ? 0.5 : 0)) * w * 0.36, oben + w * (0.26 + 0.34 * y));
        if ((o.dx - m).abs() > w * 0.76) continue;
        c
          ..drawCircle(o, w * 0.05, Paint()..color = const Color(0x66301808)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.02))
          ..drawCircle(o, w * 0.022, Paint()..color = ton(leder, 0.3));
      }
    }
    c.drawRect(b, Paint()..shader = ui.Gradient.radial(licht, b.longestSide * 0.75, const [Color(0x00000000), Color(0x00000000), Color(0x99040A08)], const [0, 0.5, 1]));
  }

  // ------------------------------------------------------------- Die Patienten

  /// Auf welcher Seite man das Ohr sieht.
  double _seite(int i) => mime(i).masse.dreh > 0 ? -1.0 : 1.0;

  /// Wo [o] bei [i] liegt, in Einheiten der Szene.
  Offset stelle(int i, Sprechort o) {
    final m = mime(i), k = m.masse, s = _seite(i);
    final q = switch (o) {
      Sprechort.herz => Offset(50 + s * 10, k.schulterY + 13),
      Sprechort.lunge => Offset(50 - s * 12, k.schulterY + 12),
      Sprechort.bauch => Offset(50, k.schulterY + 29),
      Sprechort.stirn => Offset(50 - s * 0.5, k.auge - 9.5),
      Sprechort.augen => Offset(50 - s * 7, k.auge + 0.8),
      Sprechort.ohr => Offset(50 + s * (k.kopf + 1), k.auge + 3.4),
      Sprechort.hand => Offset(50 - s * 30, k.schulterY + 3),
    };
    final r = m.imBild(q, p.ecke, p.breite);
    return Offset(r.dx, math.min(r.dy, p.bild.bottom - 4));
  }

  Haltung _haltung(int i, double t, double kopfschuetteln) {
    final g = s.gaeste[i], m = mime(i), k = m.masse, y = k.schulterY, h = ruhe(m, t);
    h
      ..a = Offset(31, y + 46)
      ..b = Offset(69, y + 46);
    // Gespielt wird mit dem Ohr rechts, sonst gespiegelt.
    if (g.an(Sprechort.hand) != null) {
      h
        ..a = Offset(20, y + 10 + math.sin(t * 1.6) * 0.4)
        ..ha = Hand.offen.mit(w: -0.12, d: 1)
        ..ea = const Offset(-0.9, 0.4);
    }
    final horcht = s.ort != null && i == s.sitzt;
    switch (g.tut) {
      case 'schlaefe':
        // Wird es still, greift sie sich an die Schläfe.
        final w = i == s.sitzt && !horcht ? ((s.stille - 1.8) / 0.5).clamp(0.0, 1.0) : 0.0;
        h
          ..b = Offset.lerp(h.b, Offset(50 + k.kopf + 3.4, k.auge - 1.6), w)!
          ..hb = Hand.mische(h.hb, Hand.spitz.mit(w: -0.7, d: -1), w)
          ..eb = w > 0 ? const Offset(1, 0.1) : h.eb
          ..kopf = 0.09 * w
          ..lid = w > 0.6 ? 1 : h.lid
          ..miene = w > 0.4 ? 'traurig' : 'ruhig';
      case 'husten':
        final u = t % 5.2, w = i == s.sitzt && u < 1.5 ? math.sin(u / 1.5 * math.pi) : 0.0, stoss = w > 0.4 ? math.sin(u * 22).abs() : 0.0;
        h
          ..b = Offset.lerp(h.b, Offset(54, k.mund + 6), math.min(1, w * 1.8))!
          ..hb = Hand.mische(h.hb, Hand.faust.mit(w: -0.5, d: -1), math.min(1, w * 1.8))
          ..eb = w > 0 ? const Offset(0.9, 0.4) : h.eb
          ..nick = 0.5 * w
          ..kopfweg = Offset(0, 1.4 * stoss)
          ..weg = Offset(0, 0.7 * stoss)
          ..lid = w > 0.4 ? 1 : h.lid;
      case 'bauch':
        h
          ..b = Offset(57, y + 25 + 0.6 * math.sin(t * 2.1))
          ..hb = Hand.flach.mit(w: -1.1, d: -1)
          ..eb = const Offset(0.9, 0.4)
          ..kopf = -0.04
          ..miene = t % 4 < 2.4 ? 'schief' : 'weg';
      case 'gaehnt':
        final u = t % 5.6, w = u < 1.8 ? math.sin(u / 1.8 * math.pi) : 0.0;
        h
          ..mund = 0.9 * w
          ..lid = w > 0.3 ? 1 : h.lid
          ..kopfweg = Offset(0, -1.2 * w);
      case 'zappelt':
        h
          ..weg = Offset(math.sin(t * 2.3) * 0.9, h.weg.dy)
          ..kopf = 0.05 * math.sin(t * 2.3)
          ..miene = t % 3.4 < 1.7 ? 'weg' : 'hin';
      case 'neigt':
        // Den Kopf schräg, als läutete gleich irgendwo eine Glocke.
        h.kopf = 0.1 + 0.012 * math.sin(t * 0.9);
      case 'lacht':
        h
          ..miene = 'froh'
          ..weg = Offset(0, h.weg.dy - 0.5 * math.max(0, math.sin(t * 5)) * (t % 4 < 1.4 ? 1 : 0));
    }
    if (horcht) {
      h.miene = switch (s.ort!) {
        Sprechort.stirn => 'hoch',
        Sprechort.ohr => 'hin',
        Sprechort.bauch => 'runter',
        Sprechort.augen => 'staunt',
        _ => g.tut == 'lacht' ? 'froh' : 'ruhig',
      };
      if (s.ort == Sprechort.lunge) {
        final a = 0.5 - 0.5 * math.cos(s.seitOrt * math.pi / 1.05);
        h
          ..weg = Offset(0, -1.6 * a)
          ..mund = 0.4 * a;
      }
      if (s.ort == Sprechort.augen) h.lid = 0;
    }
    if (kopfschuetteln > 0) {
      h
        ..kopfweg = Offset(math.sin(t * 13) * 2.4 * kopfschuetteln, 0)
        ..miene = 'schief';
    }
    if (g.karte != null && i == s.sitzt && s.seitPasst < 2) h.miene = 'froh';
    return _seite(i) < 0 ? h.gespiegelt : h;
  }

  void patient(Canvas c, double t, {required double nein}) {
    bild(c, zimmer, p.bild);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.bild, const Radius.circular(1)));
    final u = Curves.easeInOut.transform((s.seitSitzt / SprechSpiel.wechsel).clamp(0.0, 1.0)), weit = p.bild.width * 0.95;
    if (s.davor >= 0 && u < 1) mime(s.davor).male(c, p.ecke - Offset(weit * u, 0), p.breite, _haltung(s.davor, t, 0));
    final an = s.davor < 0 ? 1.0 : u;
    mime(s.sitzt).male(c, p.ecke + Offset(weit * (1 - an), 0), p.breite, _haltung(s.sitzt, t, nein));
    c.restore();
    // Wie er heißt, steht auf einem Messingschild.
    final name = s.gast.name;
    if (name.isNotEmpty) {
      final worte = name.split(' '), lang = worte.fold(1, (a, w) => math.max(a, w.length)), gross = math.min(2.3, p.bild.width * 0.26 / lang / 0.46), w = lang * gross * 0.46 + 2, r = Rect.fromLTWH(p.bild.left + 0.9, p.bild.top + 0.9, w, gross * (1.08 * worte.length + 0.7));
      Stift(c, 3140).metall(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.4))), _messing, h: 0.3);
      for (final (i, x) in worte.indexed) {
        maleText(c, x, r.center + Offset(0, (i - (worte.length - 1) / 2) * gross * 1.08), gross, _tinte, schrift: MSchriftFamilie.titel);
      }
    }
  }

  /// Ringe an allen Stellen, an denen es etwas zu hören oder zu sehen gibt.
  void ringe(Canvas c, double t) {
    if (!s.sitztFest || s.fertig || s.gast.karte != null) return;
    for (final b in s.gast.befunde) {
      if (b.ort == s.ort) continue;
      final o = stelle(s.sitzt, b.ort), da = s.gast.gesehen.contains(b.ort), puls = 0.5 + 0.5 * math.sin(t * 3 + b.ort.index), r = p.linse * (da ? 0.2 : 0.27 + 0.05 * puls);
      c.drawCircle(o, r + 0.25, _z(const Color(0x66100A08), 0.6));
      c.drawCircle(o, r, _z(da ? const Color(0xAAE9DFC8) : _gold.withValues(alpha: 0.65 + 0.35 * puls), da ? 0.28 : 0.42));
      if (!da) c.drawCircle(o, 0.42, Paint()..color = _gold);
      if (da) c.drawPath(Path()..moveTo(o.dx - r * 0.45, o.dy)..lineTo(o.dx - r * 0.1, o.dy + r * 0.4)..lineTo(o.dx + r * 0.5, o.dy - r * 0.42), _z(const Color(0xDDE9DFC8), 0.3));
    }
  }

  /// Die Reihe der Wartenden mit dem, was man bei jedem schon weiß.
  void reihe(Canvas c, double t) {
    for (var i = 0; i < s.gaeste.length; i++) {
      final g = s.gaeste[i], r = p.leute[i], an = i == s.sitzt && !s.fertig, glimmt = s.gemeint == i ? 0.5 + 0.5 * math.sin(t * 5) : 0.0;
      final rr = RRect.fromRectAndRadius(r, Radius.circular(r.width * 0.16));
      c.drawRRect(rr.inflate(0.42), Paint()..color = glimmt > 0 ? _gold.withValues(alpha: 0.4 + 0.6 * glimmt) : (an ? _gold : const Color(0xFF5B4A38)));
      c
        ..drawRRect(rr, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF4C6A5C), Color(0xFF263A33)]))
        ..save()
        ..clipRRect(rr);
      bild(c, kleine[i], r);
      if (g.karte != null) c.drawRect(r, Paint()..color = const Color(0x55182420));
      c.restore();
      if (g.karte != null) {
        // Die Karte hängt an ihm, mit einem Haken darauf.
        final u = Curves.easeOutBack.transform((an || s.seitPasst < 1 && i == s.sitzt ? s.seitPasst / 0.5 : 1.0).clamp(0.0, 1.0)), k = r.width * 0.46 * u, o = Offset(r.right - r.width * 0.26, r.bottom - r.width * 0.24);
        final q = Rect.fromCenter(center: o, width: k * 1.2, height: k * 0.86);
        c
          ..drawRect(q.shift(const Offset(0.2, 0.3)), Paint()..color = const Color(0x66000000))
          ..drawRect(q, Paint()..color = _papier)
          ..drawPath(Path()..moveTo(o.dx - k * 0.26, o.dy)..lineTo(o.dx - k * 0.06, o.dy + k * 0.2)..lineTo(o.dx + k * 0.32, o.dy - k * 0.22), _z(_gruen, k * 0.13));
      }
      final z = p.zettel[i], da = [for (final b in g.befunde) if (g.gesehen.contains(b.ort)) b], d = math.min(z.height, z.width / 3 + 0.2);
      for (var j = 0; j < g.befunde.length && j < 3; j++) {
        final o = Offset(z.center.dx + (j - (math.min(3, g.befunde.length) - 1) / 2) * (z.width / 3), z.center.dy);
        c.drawCircle(o, d * 0.36, Paint()..color = const Color(0x33FFFFFF));
        if (j < da.length) {
          maleBefund(c, o, d * 0.46, da[j].ort, da[j].art, 0.12, haut: haut(i), haar: haar(i));
          c.drawCircle(o, d * 0.46, _z(const Color(0xCCE9DFC8), 0.16));
        }
      }
    }
  }

  // ------------------------------------------------------- Hörrohr und Lupe

  /// Das Bruststück liegt bei [o], der Schlauch führt zu [nach].
  void hoerrohr(Canvas c, Offset o, double t, {required bool benutzt}) {
    final r = p.rohr, k = r.width / 10;
    const schlauch = Color(0xFF3B4A57);
    void linie(Path q, double b) {
      c
        ..drawPath(q.shift(const Offset(0.3, 0.45)), _z(const Color(0x66080504), b))
        ..drawPath(q, _z(ton(schlauch, -0.3), b))
        ..drawPath(q.shift(Offset(-b * 0.12, -b * 0.16)), _z(ton(schlauch, 0.2), b * 0.5));
    }

    if (benutzt) {
      final von = Offset(p.hoch ? r.center.dx : p.bild.right - 1, p.hoch ? p.bild.bottom + 1 : p.bild.bottom + 1);
      linie(
        Path()
          ..moveTo(von.dx, von.dy)
          ..cubicTo(von.dx, von.dy - 9 * k, o.dx + (von.dx - o.dx) * 0.4, o.dy + 9 * k, o.dx, o.dy),
        0.95,
      );
    } else {
      linie(
        Path()
          ..moveTo(o.dx - 3.4 * k, o.dy - 3.6 * k)
          ..cubicTo(o.dx - 4.4 * k, o.dy + 1 * k, o.dx - 2 * k, o.dy + 0.2 * k, o.dx - 0.6 * k, o.dy + 1.6 * k)
          ..cubicTo(o.dx + 1 * k, o.dy + 3.6 * k, o.dx + 3.4 * k, o.dy + 3.4 * k, o.dx + 2 * k, o.dy + 0.4 * k),
        0.95,
      );
      linie(Path()..moveTo(o.dx + 1.4 * k, o.dy - 3.8 * k)..cubicTo(o.dx + 2 * k, o.dy - 0.4 * k, o.dx - 1.4 * k, o.dy - 0.4 * k, o.dx - 1 * k, o.dy + 1.2 * k), 0.7);
      for (final e in [Offset(-3.4 * k, -3.8 * k), Offset(1.4 * k, -4 * k)]) {
        c.drawCircle(o + e, 0.75, Paint()..color = const Color(0xFFE9DFC8));
      }
      o = o + Offset(2 * k, 0.4 * k);
    }
    final druck = benutzt ? 1 + 0.05 * math.sin(t * 5) : 1.0, st = Stift(c, 3160);
    st.metall(kreisPfad(o, 2.3 * k * druck), const Color(0xFFC9CDD2), h: 0.4);
    c
      ..drawCircle(o, 1.55 * k * druck, Paint()..shader = ui.Gradient.radial(o - Offset(0.5 * k, 0.6 * k), 2.6 * k, const [Color(0xFFF7F4EC), Color(0xFFC6BFB0)]))
      ..drawCircle(o, 1.55 * k * druck, _z(const Color(0xFF6F6A66), 0.18));
  }

  /// Die Blase neben dem Kopf zeigt, was das Hörrohr hört.
  void hoerbild(Canvas c, Offset von, double t) {
    final b = s.befund;
    if (b == null || !b.ort.horcht) return;
    final u = Curves.easeOutBack.transform((s.seitOrt / 0.3).clamp(0.0, 1.0)), r = p.linse * u, o = p.blase, d = von - o, l = d.distance;
    for (final (x, k) in const [(0.3, 0.05), (0.6, 0.08), (0.86, 0.12)]) {
      c.drawCircle(o + d * ((1 - x) * (l - p.linse) / l + p.linse / l), p.linse * k * u * 1.2, Paint()..color = _papier);
    }
    c
      ..drawCircle(o + const Offset(0.4, 0.6), r, Paint()..color = const Color(0x66080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6))
      ..drawCircle(o, r + 0.35, Paint()..color = const Color(0xFFE9DFC8));
    maleBefund(c, o, r, b.ort, b.art, s.seitOrt);
    _fortschritt(c, o, r + 0.35);
  }

  void _fortschritt(Canvas c, Offset o, double r) {
    final u = (s.seitOrt / SprechSpiel.horchzeit).clamp(0.0, 1.0);
    c.drawArc(Rect.fromCircle(center: o, radius: r), -math.pi / 2, u * 2 * math.pi, false, _z(u >= 1 ? _gruen : _gold, 0.6));
  }

  void lupe(Canvas c, Offset o, double t, {required bool benutzt}) {
    final b = benutzt ? s.befund : null, sieht = b != null && !b.ort.horcht, r = sieht ? p.linse * (0.6 + 0.4 * Curves.easeOut.transform((s.seitOrt / 0.3).clamp(0.0, 1.0))) : p.lupe.width * 0.33;
    if (!benutzt) o = o - Offset(p.lupe.width * 0.09, p.lupe.width * 0.09);
    final w = p.hoch ? 0.86 : 0.8, st = Stift(c, 3170), ab = Offset(math.cos(w), math.sin(w)), griff = gedreht(eckPfad(Offset(r * 1.44, 0), r * 0.95, r * 0.26, r * 0.12), w, o);
    maleHolz(st, griff, const Color(0xFF6E4326), h: 0.5);
    st.metall(gedreht(eckPfad(Offset(r * 1.03, 0), r * 0.18, r * 0.2, 0.1), w, o), _messing, h: 0.2);
    c.drawCircle(o + ab * 0.5, r, Paint()..color = const Color(0x55080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6));
    if (sieht) {
      maleBefund(c, o, r, b.ort, b.art, s.seitOrt, haut: haut(s.sitzt), haar: haar(s.sitzt));
    } else {
      c.drawCircle(o, r, Paint()..color = const Color(0x33CFE4EA));
    }
    c
      ..drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o - Offset(r * 0.4, r * 0.5), r * 1.3, const [Color(0x44FFFFFF), Color(0x00FFFFFF), Color(0x22000000)], const [0, 0.5, 1]))
      ..drawCircle(o, r, _z(ton(_messing, -0.4), r * 0.13))
      ..drawCircle(o - const Offset(0.08, 0.1), r, _z(ton(_messing, 0.16), r * 0.07))
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.78), -2.6, 0.9, false, _z(const Color(0x99FFFFFF), r * 0.06));
    if (sieht) _fortschritt(c, o, r + 0.5);
  }

  /// Ein Tablett für jedes Werkzeug, damit man sieht, wo es hingehört.
  void ablagen(Canvas c) {
    for (final r in [p.rohr, p.lupe]) {
      final q = RRect.fromRectAndRadius(r, const Radius.circular(1.4));
      c
        ..drawRRect(q, Paint()..color = const Color(0xA6201812))
        ..drawRRect(q, _z(const Color(0x88CFA452), 0.2));
    }
  }

  // --------------------------------------------------------------- Die Kartei

  void karte(Canvas c, double t, Offset weg, {required String heften, required bool gezogen, required double nein}) {
    final offen = [for (var i = 0; i < s.karten.length; i++) if (!s.karten[i].fertig) i], r = p.karte;
    if (offen.isEmpty) return _kasten(c);
    // Darunter schauen die anderen Karten hervor.
    for (var i = math.min(3, offen.length - 1); i > 0; i--) {
      final q = r.shift(Offset(0.35 * i, 0.32 * i));
      c
        ..drawRect(q, Paint()..color = ton(_papier, -0.1 - 0.07 * i))
        ..drawRect(q, _z(const Color(0x66584C40), 0.12));
    }
    final o = weg + Offset(nein > 0 ? math.sin(t * 40) * 0.8 * nein : 0, 0), glimmt = s.glimmt == s.karte ? 0.5 + 0.5 * math.sin(t * 5) : 0.0;
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (gezogen) {
      c
        ..translate(r.center.dx, r.center.dy)
        ..rotate(-0.04)
        ..scale(0.72)
        ..translate(-r.center.dx, -r.center.dy);
    }
    if (glimmt > 0) c.drawRect(r.inflate(0.5), Paint()..color = _gold.withValues(alpha: glimmt));
    final st = Stift(c, 3180);
    st.papier(Path()..addRect(r), _papier, h: gezogen ? 1 : 0.35, fasern: 0);
    final unten = p.heften.top - 0.7;
    c.drawLine(Offset(r.left, r.top + 1.5), Offset(r.right, r.top + 1.5), _z(const Color(0x88C2675A), 0.16));
    final platz = Rect.fromLTRB(r.left + 1.4, r.top + 1.8, r.right - 1.4, unten);
    for (var y = platz.top + 2.6; y < platz.bottom; y += 2.6) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), _z(const Color(0x335A86A8), 0.12));
    }
    final text = s.karten[s.karte].text;
    final (gross, breit) = _satz(text, platz);
    maleText(c, text, platz.center, gross, _tinte, breite: breit, schrift: MSchriftFamilie.papierHand, zeilen: 6, zeile: 1.06, dick: FontWeight.w700);
    if (!gezogen) {
      final mehr = offen.length > 1, zu = s.gast.karte != null;
      for (final (q, z) in [(p.zurueck, -1.0), (p.vor, 1.0)]) {
        final a = mehr ? 1.0 : 0.3, m = q.center;
        c
          ..drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(1.2)), Paint()..color = const Color(0xFF5C4A3A).withValues(alpha: 0.9 * a))
          ..drawPath(Path()..moveTo(m.dx - 0.7 * z, m.dy - 1.1)..lineTo(m.dx + 0.7 * z, m.dy)..lineTo(m.dx - 0.7 * z, m.dy + 1.1), _z(_papier.withValues(alpha: a), 0.5));
      }
      final h = RRect.fromRectAndRadius(p.heften, const Radius.circular(1.2));
      c.drawRRect(h.shift(const Offset(0.15, 0.3)), Paint()..color = const Color(0x55000000));
      c.drawRRect(h, Paint()..shader = ui.Gradient.linear(p.heften.topCenter, p.heften.bottomCenter, zu ? const [Color(0xFF9A8F7C), Color(0xFF857A68)] : [ton(_messing, 0.2), ton(_messing, -0.12)]));
      maleText(c, heften, p.heften.center, math.min(2.3, p.heften.width / heften.length / 0.56), zu ? const Color(0xAA332C3E) : _tinte, schrift: MSchriftFamilie.ui, dick: FontWeight.w700);
    }
    c.restore();
  }

  /// Alle Karten verteilt: Der Kasten geht zu.
  void _kasten(Canvas c) {
    final r = Rect.fromCenter(center: p.karte.center, width: math.min(p.karte.width * 0.7, 34), height: p.karte.height * 0.8), st = Stift(c, 3190);
    maleHolz(st, eckPfad(r.center + Offset(0, r.height * 0.1), r.width, r.height * 0.8, 0.6), const Color(0xFF8A5C36), h: 0.8);
    maleHolz(st, eckPfad(Offset(r.center.dx, r.top + r.height * 0.13), r.width * 1.03, r.height * 0.26, 0.6), const Color(0xFF9C6B41), h: 0.4);
    final s = Rect.fromCenter(center: r.center + Offset(0, r.height * 0.16), width: r.width * 0.3, height: r.height * 0.3);
    st
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(s.inflate(0.5), const Radius.circular(0.5))), _messing, h: 0.25)
      ..papier(Path()..addRect(s), _papier, h: 0.05, fasern: 0);
    c.drawPath(Path()..moveTo(s.center.dx - 1.4, s.center.dy)..lineTo(s.center.dx - 0.4, s.center.dy + 1)..lineTo(s.center.dx + 1.7, s.center.dy - 1.2), _z(_gruen, 0.55));
  }

  final _saetze = <String, (double, double)>{};

  /// So groß, wie es auf die Karte passt, und so schmal, dass die letzte Zeile nicht allein bleibt.
  (double, double) _satz(String text, Rect platz) => _saetze[text] ??= () {
    for (var h = 3.2; h > 1.4; h -= 0.1) {
      final tp = TextPainter(text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: h * 10, height: 1.06, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout(maxWidth: platz.width * 10);
      final hoch = tp.height;
      if (hoch <= platz.height * 10) {
        var b = platz.width;
        while (b > platz.width * 0.5) {
          tp.layout(maxWidth: (b - 1) * 10);
          if (tp.height > hoch + 1) break;
          b -= 1;
        }
        tp.dispose();
        return (h, b);
      }
      tp.dispose();
    }
    return (1.4, platz.width);
  }();
}
