import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../schlupfloch_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Oben (quer links) der Wachdienst hinter seinem Pult mit dem offenen Koffer, in der Mitte das Buch mit den Vorschriften, unten (quer rechts) die Sachen.
class Schlupfplan {
  Schlupfplan(Rect frei, this.g, int n, int seiten) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.2, ende = g.height * 0.797, unten = n <= 4 ? 19.0 : 27.0, wh = math.min(23.0, (ende - oben) * 0.27);
      wache = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + wh);
      buch = Rect.fromLTRB(1.2, wache.bottom + 0.9 + rh, g.width - 1.2, ende - unten - 0.8);
      koffer = Rect.fromLTRB(wache.left + wache.width * 0.5, wache.bottom - wh * 0.46, wache.right - 1.6, wache.bottom - 1);
      breite = wh * 1.0;
      ecke = Offset(wache.left + wache.width * 0.25 - breite / 2, wache.top + 0.9);
      _zellen(Rect.fromLTRB(1.2, buch.bottom + 0.9, g.width - 1.2, ende), n, n <= 4 ? n : 3);
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), links = g.height * 0.8, ende = g.height * 0.94, zb = math.min(26.0, rechts * 0.235), wb = math.min(33.0, rechts * 0.29);
      wache = Rect.fromLTRB(2, oben, 2 + wb, links);
      buch = Rect.fromLTRB(wache.right + 1.4, oben + rh, rechts - zb - 1.4, links);
      koffer = Rect.fromLTRB(wache.left + wb * 0.38, wache.bottom - wache.height * 0.28, wache.right - 1.2, wache.bottom - 1);
      breite = math.min(wache.height * 0.78, wb * 0.84);
      ecke = Offset(wache.left + wb * 0.4 - breite / 2, wache.top + 0.8);
      _zellen(Rect.fromLTRB(rechts - zb, oben, rechts, ende), n, 2);
    }
    blatt = Rect.fromLTRB(buch.left + 1.1, buch.top + 0.7, buch.right - 1.7, buch.bottom - 1.2);
    final b = math.min((blatt.width - 0.6) / seiten, 13.0);
    for (var i = 0; i < seiten; i++) {
      reiter.add(Rect.fromLTWH(blatt.left + 0.3 + i * b, buch.top - rh, b - 0.4, rh + 0.7));
    }
  }

  void _zellen(Rect r, int n, int spalten) {
    final zeilen = (n / spalten).ceil(), b = r.width / spalten, h = math.min(r.height / zeilen, 20.0);
    for (var i = 0; i < n; i++) {
      final z = i ~/ spalten, da = math.min(spalten, n - z * spalten);
      zellen.add(Rect.fromLTWH(r.center.dx - da * b / 2 + (i % spalten) * b + 0.4, r.top + z * h + 0.3, b - 0.8, h - 0.6));
    }
  }

  static const teil = 0.6, rh = 4.4;

  final Size g;
  final bool hoch;
  late final Rect wache, koffer, buch, blatt;
  final reiter = <Rect>[], zellen = <Rect>[];

  /// Wo der Wachdienst steht und wie breit er ist.
  late final Offset ecke;
  late final double breite;

  /// Wo ein Stück auf seinem Platz liegt und wie groß es dort ist.
  Offset platz(int i) => zellen[i].topCenter + Offset(0, (zellen[i].height - 4.6) / 2 + 0.2);
  double get gross => math.min(zellen.first.width * 0.86, zellen.first.height - 5.4);
  Rect zettel(int i) => Rect.fromLTRB(zellen[i].left, zellen[i].bottom - 4.4, zellen[i].right, zellen[i].bottom);
}

/// Ein gesetztes Wort: wo es steht und zu welchem Satz es gehört.
class Schlupfwort {
  Schlupfwort(this.bild, this.r, this.satz, {required this.loch});
  final TextPainter bild;
  final Rect r;
  final int satz;
  final bool loch;
}

class Schlupfmaler {
  Schlupfmaler(this.p, this.s, {required this.dichte, required LookDef look, required this.band}) {
    _setze();
    final f = Offset.zero & p.g;
    grund = rastere(f.size * dichte, (c) {
      c.scale(dichte);
      _stube(c);
      _buch(c);
    });
    _pult = rastere(p.wache.size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.wache.left, -p.wache.top);
      _tischplatte(c);
      _koffergrund(c);
    });
    _front = rastere(p.koffer.inflate(1).size * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.koffer.left + 1, -p.koffer.top + 1);
      _kofferwand(c);
    });
    mime = Mime(look, p.breite, dichte, haut: parseHex(look.skin) ?? const Color(0xFFE0B89A));
    for (final (i, x) in s.sachen.indexed) {
      final fund = fundstuecke[x.bild] ?? fundstuecke['knopf']!, k = dichte * 1.15;
      sachen.add(
        rastere(Size.square(p.gross) * k, (c) {
          final m = p.gross * 0.94 / math.max(fund.breite, fund.hoehe);
          c
            ..scale(k)
            ..translate(p.gross / 2, p.gross / 2)
            ..scale(m);
          maleFundstueck(c, x.bild, 40 + i, farbe: x.farbe.isEmpty ? null : parseHex(x.farbe));
        }),
      );
    }
  }

  final Schlupfplan p;
  final SchlupfSpiel s;
  final double dichte;
  final String band;
  late final ui.Image grund, _pult, _front;
  late final Mime mime;
  final sachen = <ui.Image>[];

  /// Je Seite die gesetzten Wörter und die Flächen der Sätze.
  final worte = <List<Schlupfwort>>[];
  final saetze = <List<Rect>>[];
  late final double schrift;

  void dispose() {
    grund.dispose();
    _pult.dispose();
    _front.dispose();
    mime.dispose();
    for (final b in sachen) {
      b.dispose();
    }
    for (final w in worte) {
      for (final x in w) {
        x.bild.dispose();
      }
    }
  }

  static const _papier = Color(0xFFF6EBD3), _tinte = Color(0xFF332C3E), _messing = Color(0xFFCFA452), _gold = Color(0xFFFFC96B), _gruen = Color(0xFF3E8A5A), _blei = Color(0xFF4C6A94), _leder = Color(0xFF2F4A5C);
  static const _farben = [Color(0xFFE3B95B), Color(0xFF8FB08C), Color(0xFF9DB4CC), Color(0xFFD9A08A), Color(0xFFB9A3C4), Color(0xFFCFC08A), Color(0xFF8EB5B0)];

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void _bild(Canvas c, ui.Image b, Rect r, {double alpha = 1, Color? farbe}) => c.drawImageRect(
    b,
    Offset.zero & Size(b.width.toDouble(), b.height.toDouble()),
    r,
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(255, 255, 255, alpha)
      ..colorFilter = farbe == null ? null : ColorFilter.mode(farbe, BlendMode.srcIn),
  );

  // ------------------------------------------------------------------ Der Satz

  static const _rand = 3.2, _px = 30.0;

  TextStyle get _stil => TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: _px, height: 1.2, fontWeight: FontWeight.w600, color: _tinte);

  /// Setzt alle Seiten in derselben Größe, so groß, dass auch die vollste passt.
  void _setze() {
    final r = p.blatt, breit = r.width - _rand - 1.6, hoch = r.height - 5.6;
    final maler = [
      for (final seite in s.seiten)
        [
          for (final z in seite.saetze)
            [for (final w in z.worte) TextPainter(text: TextSpan(text: w, style: _stil), textDirection: TextDirection.ltr)..layout()],
        ],
    ];
    (double, List<List<Rect>>) setze(int i, double h) {
      final k = h / _px, zeile = h * 1.24, luft = h * 0.26;
      final alle = <List<Rect>>[];
      var y = 0.0;
      for (final z in maler[i]) {
        final da = <Rect>[];
        var x = 0.0;
        for (final w in z) {
          final b = w.width * k;
          if (x > 0 && x + b > breit) (x, y) = (0, y + zeile);
          da.add(Rect.fromLTWH(x, y, b, zeile));
          x += b + luft;
        }
        y += zeile + h * 0.95;
        alle.add(da);
      }
      return (y - h * 0.95, alle);
    }

    var h = 3.1;
    while (h > 1.6 && [for (var i = 0; i < maler.length; i++) setze(i, h).$1].any((y) => y > hoch)) {
      h -= 0.05;
    }
    schrift = h;
    for (final (i, seite) in s.seiten.indexed) {
      final (gesamt, alle) = setze(i, h);
      final oben = r.top + 4.6 + math.max(0, (hoch - gesamt) * 0.42);
      final w = <Schlupfwort>[], f = <Rect>[];
      for (final (n, da) in alle.indexed) {
        for (final (j, q) in da.indexed) {
          w.add(Schlupfwort(maler[i][n][j], q.shift(Offset(r.left + _rand, oben)), n, loch: seite.saetze[n].loch.contains(j)));
        }
        f.add(Rect.fromLTRB(r.left + 0.5, oben + da.first.top - h * 0.45, r.right - 0.5, oben + da.last.bottom + h * 0.45));
      }
      worte.add(w);
      saetze.add(f);
    }
  }

  /// Die Mitte der dünnen Stelle, oder die Mitte des Satzes, wenn er keine hat.
  Offset loch(int seite, int satz) {
    final da = worte[seite].where((w) => w.satz == satz && (w.loch || s.seiten[seite].saetze[satz].loch.isEmpty)).toList();
    // Läuft sie über zwei Zeilen, zählt die, auf der mehr davon steht.
    final zeilen = <double, List<Schlupfwort>>{};
    for (final w in da) {
      (zeilen[w.r.top] ??= []).add(w);
    }
    double breit(List<Schlupfwort> x) => x.fold(0, (a, w) => a + w.r.width);
    final z = zeilen.values.reduce((a, b) => breit(b) > breit(a) ? b : a);
    final m = Offset((z.first.r.left + z.last.r.right) / 2, z.first.r.center.dy), g = lochgross / 2;
    return Offset(m.dx.clamp(p.blatt.left + g, p.blatt.right - g), m.dy.clamp(p.blatt.top + g * 0.9, p.blatt.bottom - g * 0.9));
  }

  double get lochgross => math.min(p.gross * 0.92, 10.5);

  // ------------------------------------------------------------ Was still steht

  void _stube(Canvas c) {
    final b = p.wache, st = Stift(c, 6400);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(1)))
      ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF55685F), Color(0xFF6B7F73), Color(0xFF42524B)], const [0, 0.5, 1]));
    // Ölfarbe bis Schulterhöhe, darüber Kalk.
    final kante = b.top + b.height * 0.42;
    c
      ..drawRect(Rect.fromLTRB(b.left, b.top, b.right, kante), Paint()..shader = ui.Gradient.linear(b.topCenter, Offset(b.center.dx, kante), const [Color(0xFFA9A48F), Color(0xFFBDB79F)]))
      ..drawRect(Rect.fromLTRB(b.left, kante, b.right, kante + 0.35), Paint()..color = const Color(0xFF2D3A34));
    // Ein vergittertes Fenster und das Brett mit den Schlüsseln.
    final m = p.koffer.center.dx, f = Rect.fromCenter(center: Offset(m - (p.hoch ? 6.4 : -4), b.top + (p.hoch ? 4.6 : 6)), width: 8, height: 6.4);
    c
      ..drawRect(f.inflate(0.5), Paint()..color = const Color(0xFF6B6656))
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFFDCE7EA), Color(0xFFB4C4C8)]));
    for (var i = 1; i < 5; i++) {
      c.drawLine(Offset(f.left + f.width * i / 5, f.top), Offset(f.left + f.width * i / 5, f.bottom), _z(const Color(0xFF39403F), 0.45));
    }
    c.drawLine(f.centerLeft, f.centerRight, _z(const Color(0xFF39403F), 0.4));
    if (p.hoch) {
      final k = Rect.fromCenter(center: Offset(m + 6.4, b.top + 4.6), width: 10, height: 6);
      maleHolz(st, eckPfad(k.center, k.width, k.height, 0.4), const Color(0xFF6E4B30), h: 0.3);
      for (var i = 0; i < 8; i++) {
        final o = Offset(k.left + 1.6 + (i % 4) * 2.25, k.top + 1 + (i ~/ 4) * 2.7);
        if (i == 5) continue;
        c
          ..drawCircle(o + const Offset(0, 0.4), 0.42, _z(ton(_messing, i.isEven ? 0 : -0.2), 0.2))
          ..drawLine(o + const Offset(0, 0.8), o + const Offset(0, 1.9), _z(ton(_messing, i.isEven ? 0 : -0.2), 0.22))
          ..drawLine(o + const Offset(0, 1.8), o + const Offset(0.4, 1.8), _z(ton(_messing, i.isEven ? 0 : -0.2), 0.2));
      }
    }
    c
      ..drawRect(b, Paint()..shader = ui.Gradient.radial(b.center, b.longestSide * 0.7, const [Color(0x00000000), Color(0x00000000), Color(0x77060A08)], const [0, 0.5, 1]))
      ..restore();
  }

  void _tischplatte(Canvas c) {
    final q = Rect.fromLTRB(p.wache.left, p.wache.bottom - (p.hoch ? 4.2 : p.wache.height * 0.22), p.wache.right, p.wache.bottom);
    maleHolz(Stift(c, 6450), Path()..addRect(Rect.fromLTRB(q.left, q.top, q.right, q.bottom + 1)), const Color(0xFF7A5234), h: 0.3);
    c.drawRect(Rect.fromLTWH(q.left, q.top, q.width, 0.4), Paint()..color = const Color(0x55FFE2B0));
  }

  void _koffergrund(Canvas c) {
    final k = p.koffer, st = Stift(c, 6420), d = Rect.fromLTRB(k.left + 0.6, k.top - k.height * 0.62, k.right - 0.6, k.top + k.height * 0.5);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(d, const Radius.circular(1.4))), const Color(0xFF7A4F33), h: 0.5);
    final i = d.deflate(0.9);
    c.drawRRect(RRect.fromRectAndRadius(i, const Radius.circular(0.9)), Paint()..shader = ui.Gradient.linear(i.topCenter, i.bottomCenter, const [Color(0xFFB9A98A), Color(0xFF6E6250)]));
    for (var x = i.left + 1.5; x < i.right; x += 1.9) {
      c.drawLine(Offset(x, i.top), Offset(x, i.bottom), _z(const Color(0x33524A3A), 0.3));
    }
  }

  void _kofferwand(Canvas c) {
    final k = p.koffer, st = Stift(c, 6430), w = Rect.fromLTRB(k.left, k.top + k.height * 0.3, k.right, k.bottom);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(w, const Radius.circular(1.1))), const Color(0xFF8B5B3B), h: 0.4, glanz: 0.12);
    for (final x in [w.left + w.width * 0.2, w.right - w.width * 0.2]) {
      c.drawRect(Rect.fromCenter(center: Offset(x, w.center.dy), width: 1.5, height: w.height), Paint()..color = const Color(0xFF5E3A24));
      st.metall(eckPfad(Offset(x, w.top + w.height * 0.4), 1.9, 1.5, 0.3), _messing, h: 0.15);
    }
    c.drawArc(Rect.fromCenter(center: Offset(w.center.dx, w.top + w.height * 0.46), width: w.width * 0.22, height: w.height * 0.42), 0, math.pi, false, _z(const Color(0xFF4C2E1C), 0.7));
  }

  void _buch(Canvas c) {
    final b = p.buch, r = p.blatt, st = Stift(c, 6440);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(b, const Radius.circular(1.2))), _leder, h: 0.7, glanz: 0.14);
    // Der Schnitt: lauter Seiten darunter.
    for (var i = 5; i > 0; i--) {
      final q = Rect.fromLTRB(r.left, r.top + 0.12 * i, r.right + 0.17 * i, r.bottom + 0.14 * i);
      c
        ..drawRect(q, Paint()..color = ton(_papier, -0.06 - 0.03 * (i % 3)))
        ..drawRect(q, _z(const Color(0x44584C40), 0.08));
    }
    _leer(c, r, st);
  }

  void _leer(Canvas c, Rect r, Stift st) {
    st.papier(Path()..addRect(r), _papier, h: 0.1, fasern: 40);
    c
      ..drawRect(Rect.fromLTWH(r.left, r.top, 3.4, r.height), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + const Offset(3.4, 0), const [Color(0x55413326), Color(0x00413326)]))
      ..drawLine(Offset(r.left + _rand, r.top + 3.9), Offset(r.right - 1.4, r.top + 3.9), _z(const Color(0x88332C3E), 0.14));
  }

  // ------------------------------------------------------------- Der Wachdienst

  /// [nimmt], [nein], [ja]: Sekunden seit dem Einwand, dem Abprallen, dem Durchschlüpfen.
  void wache(Canvas c, double t, {required double nimmt, required double nein, required double ja}) {
    final b = p.wache, k = mime.masse, y = k.schulterY, h = ruhe(mime, t);
    h
      ..a = Offset(24, y + 34)
      ..b = Offset(74, y + 34);
    double huegel(double x, double lang) => x < 0 || x > lang ? 0.0 : math.min(x / 0.25, (lang - x) / 0.4).clamp(0.0, 1.0);
    final mahnt = huegel(nimmt, 2.6), schuettelt = huegel(nein, 1.3), staunt = s.fertig ? 0.0 : huegel(ja - 0.3, 2.4), liest = s.fertig ? (s.seitEnde / 0.6).clamp(0.0, 1.0) : 0.0;
    if (mahnt > 0) {
      h
        ..a = Offset.lerp(h.a, Offset(16, k.mund + 2 + math.sin(t * 9) * 1.2), mahnt)!
        ..ha = Hand.mische(h.ha, Hand.zeigt.mit(w: 0.06 * math.sin(t * 9), d: 1), mahnt)
        ..ea = Offset.lerp(h.ea, const Offset(0.9, 0.5), mahnt)!
        ..mund = nimmt < 1.8 ? 0.35 + 0.35 * math.sin(t * 13).abs() : h.mund
        ..miene = 'runter';
    }
    if (schuettelt > 0) {
      h
        ..kopfweg = Offset(math.sin(nein * 15) * 2.2 * schuettelt, 0)
        ..miene = 'boese';
    }
    if (staunt > 0) {
      h
        ..kopfweg = Offset(0, -1.4 * staunt)
        ..miene = ja < 1.7 ? 'staunt' : 'schief';
    }
    if (liest > 0) {
      h
        ..nick = 0.25 * liest + 0.1 * math.sin(t * 2)
        ..miene = 'froh';
    }
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(1)));
    mime.male(c, p.ecke, p.breite, h);
    _bild(c, _pult, b);
    c.restore();
  }

  Offset _imKoffer(int i) {
    final n = s.sachen.length, k = p.koffer;
    return Offset(k.left + k.width * (n == 1 ? 0.5 : 0.17 + 0.66 * i / (n - 1)), k.top + k.height * (i.isEven ? 0.16 : 0.02));
  }

  double get _klein => math.min(p.koffer.width / math.max(3, s.sachen.length) * 1.35, p.koffer.height * 0.95);

  /// Was schon durch ist, schaut aus dem Koffer.
  void koffer(Canvas c, double t) {
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.wache, const Radius.circular(1)));
    for (final (i, x) in s.sachen.indexed) {
      if (!x.durch) continue;
      var o = _imKoffer(i), w = 0.12 * math.sin(i * 2.4);
      if (i == s.flog && s.glueckte && s.seitWurf < SchlupfSpiel.fall) {
        final u = ((s.seitWurf - 0.95) / (SchlupfSpiel.fall - 0.95)).clamp(0.0, 1.0);
        if (u <= 0) continue;
        o = Offset(o.dx, ui.lerpDouble(p.wache.top - _klein, o.dy, Curves.bounceOut.transform(u))!);
        w += (1 - u) * 2.2;
      }
      _ding(c, i, o, _klein, w);
    }
    _bild(c, _front, p.koffer.inflate(1));
    c.restore();
  }

  void _ding(Canvas c, int i, Offset o, double g, [double w = 0, double alpha = 1]) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    _bild(c, sachen[i], Rect.fromCenter(center: Offset.zero, width: g, height: g), alpha: alpha);
    c.restore();
  }

  // ------------------------------------------------------------------- Das Buch

  void reiter(Canvas c, double t, {int ueber = -1}) {
    for (var i = 0; i < p.reiter.length; i++) {
      final offen = i == s.seite, r = p.reiter[i], q = Rect.fromLTRB(r.left, r.top + (offen ? 0 : 0.7), r.right, r.bottom), f = _farben[i % _farben.length];
      final glimmt = s.glimmt == 1 && offen ? 0.5 + 0.5 * math.sin(t * 5) : 0.0, rr = RRect.fromRectAndCorners(q, topLeft: const Radius.circular(0.9), topRight: const Radius.circular(0.9));
      c
        ..save()
        ..clipRect(Rect.fromLTRB(q.left - 1, q.top - 1, q.right + 1, p.blatt.top + 0.05))
        ..drawRRect(rr.shift(const Offset(0.2, 0.1)), Paint()..color = const Color(0x55000000))
        ..drawRRect(rr, Paint()..color = offen ? f : ton(f, i == ueber ? -0.1 : -0.34));
      if (glimmt > 0) c.drawRRect(rr, _z(_gold.withValues(alpha: glimmt), 0.6));
      c.restore();
      final tp = _titel[i] ??= TextPainter(text: TextSpan(text: s.seiten[i].titel, style: const TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 30, fontWeight: FontWeight.w800, color: _tinte)), textDirection: TextDirection.ltr, maxLines: 1)..layout();
      final k = math.min(2.3 / 30, (q.width - 0.9) / tp.width);
      c
        ..save()
        ..translate(q.center.dx, (q.top + p.blatt.top) / 2 + 0.05)
        ..scale(k);
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
      c.restore();
    }
  }

  final _titel = <int, TextPainter>{};

  /// [ueber]: Das Stück aus der Hand schwebt hier, die Wörter weichen ihm aus.
  void buch(Canvas c, double t, {Offset? ueber}) {
    final u = (s.seitSeite / SchlupfSpiel.wechsel).clamp(0.0, 1.0);
    if (u >= 1 || s.davor == s.seite) return _seite(c, s.seite, t, ueber: ueber);
    // Eine Seite klappt um den Falz: vorwärts die alte weg, rückwärts die neue her.
    final vor = s.seite > s.davor, unten = vor ? s.seite : s.davor, oben = vor ? s.davor : s.seite, x = math.max(0.001, math.cos((vor ? u : 1 - u) * math.pi / 2)), r = p.blatt;
    _seite(c, unten, t);
    c
      ..save()
      ..translate(r.left, 0)
      ..scale(x, 1)
      ..translate(-r.left, 0)
      ..drawRect(r.shift(const Offset(1.2, 0)), Paint()..color = const Color(0x44000000))
      ..drawRect(r, Paint()..color = ton(_papier, -0.22 * (1 - x)));
    _seite(c, oben, t);
    c
      ..drawRect(r, Paint()..color = Color.fromRGBO(30, 20, 10, 0.3 * (1 - x)))
      ..restore();
  }

  void _seite(Canvas c, int i, double t, {Offset? ueber}) {
    final seite = s.seiten[i], hier = i == s.seite, r = p.blatt;
    maleText(c, seite.titel, Offset(r.left + _rand, r.top + 0.9), 2.4, _tinte, schrift: MSchriftFamilie.titel, dick: FontWeight.w800, mittig: false, zeile: 1.1);
    maleText(c, band, Offset(r.right - 1.4 - band.length * 0.45, r.top + 2.3), 1.7, const Color(0xAA332C3E), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600);
    final wurf = i == s.trafSeite && s.traf >= 0 && s.seitWurf < 1.6 && s.flog >= 0, ziel = wurf ? loch(i, s.traf) : Offset.zero;
    for (final (n, f) in saetze[i].indexed) {
      final z = seite.saetze[n];
      final drauf = hier && ueber != null && f.contains(ueber), glimmt = hier && s.glimmt == 2 && s.wo(s.sache.id) == (i, n);
      if (drauf) c.drawRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)), Paint()..color = const Color(0x33E0A030));
      if (glimmt) c.drawRRect(RRect.fromRectAndRadius(f, const Radius.circular(0.8)), Paint()..color = _gold.withValues(alpha: 0.3 + 0.3 * math.sin(t * 5)));
      final erste = worte[i].firstWhere((w) => w.satz == n);
      maleText(c, '§', Offset(r.left + 1.7, erste.r.center.dy), schrift * 0.92, const Color(0x99332C3E), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w700);
      // Mit Bleistift unterstrichen: Hier steht, dass es verboten ist.
      if (!z.offen && z.gegen == s.sache.id && !s.sache.durch && s.sache.gesagt) {
        final zeilen = <double, (double, double)>{};
        for (final w in worte[i].where((w) => w.satz == n)) {
          final a = zeilen[w.r.bottom];
          zeilen[w.r.bottom] = (math.min(a?.$1 ?? 999, w.r.left), math.max(a?.$2 ?? 0, w.r.right));
        }
        for (final MapEntry(key: y, value: (von, bis)) in zeilen.entries) {
          final l = Path()..moveTo(von, y - 0.1);
          for (var x = von; x < bis; x += 1.2) {
            l.lineTo(math.min(bis, x + 1.2), y - 0.1 + 0.12 * math.sin(x * 1.7));
          }
          c.drawPath(l, _z(_blei.withValues(alpha: 0.75), 0.26));
        }
      }
    }
    final k = schrift / _px;
    for (final w in worte[i]) {
      var o = w.r.center;
      void weiche(Offset vor, double weit, double kraft) {
        final d = o - vor, l = d.distance;
        if (l < weit && l > 0.01) o += d / l * math.pow(1 - l / weit, 1.4).toDouble() * kraft;
      }

      if (hier && ueber != null) weiche(ueber, 10, 3.2);
      if (wurf && s.seitWurf > 0.2) {
        final v = s.seitWurf - 0.2;
        weiche(ziel, 15, s.glueckte ? 2.6 * math.exp(-3 * v) : 4.4 * math.exp(-5 * v) * math.cos(v * 24));
      }
      final alt = hier && !s.sache.durch && s.sache.versucht.contains((i, w.satz));
      c
        ..save()
        ..translate(o.dx - w.r.width / 2, w.r.top + (o.dy - w.r.center.dy))
        ..scale(k);
      if (alt) c.saveLayer(Rect.fromLTWH(-4, -4, w.bild.width + 8, w.bild.height + 8), Paint()..color = const Color(0x66FFFFFF));
      w.bild.paint(c, Offset(0, (w.r.height / k - w.bild.height) / 2));
      if (alt) c.restore();
      c.restore();
    }
    for (final (n, z) in seite.saetze.indexed) {
      if (!z.offen) continue;
      final j = s.sachen.indexWhere((x) => x.id == z.fuer), frisch = wurf && n == s.traf && s.glueckte;
      if (j < 0 || (frisch && s.seitWurf < 0.24)) continue;
      _loch(c, j, loch(i, n));
    }
  }

  /// Ein Loch in der genauen Form dessen, was hindurchgefallen ist.
  void _loch(Canvas c, int i, Offset o) {
    final g = lochgross, r = Rect.fromCenter(center: o, width: g, height: g);
    // Der Papierrand, dann das Dunkel, darin ein Schimmer am unteren Rand.
    for (final d in const [Offset(0.28, 0.28), Offset(-0.28, 0.1), Offset(0.1, -0.28), Offset(-0.1, 0.3)]) {
      _bild(c, sachen[i], r.shift(d), farbe: const Color(0xFFFFFBEF));
    }
    _bild(c, sachen[i], r.shift(const Offset(0.1, 0.12)), farbe: const Color(0xFF8E7C60));
    _bild(c, sachen[i], r.shift(const Offset(-0.06, -0.08)), farbe: const Color(0xFF17120F));
  }

  // ----------------------------------------------------------------- Die Sachen

  void zellen(Canvas c, double t, {required bool gezogen}) {
    for (final (i, x) in s.sachen.indexed) {
      final r = p.zellen[i], an = i == s.hand && !x.durch && !s.fertig, fliegt = i == s.flog && s.fliegt, rr = RRect.fromRectAndRadius(r, const Radius.circular(1.2));
      c
        ..drawRRect(rr, Paint()..color = an ? const Color(0xC83A2C1C) : const Color(0x991E1712))
        ..drawRRect(rr, _z(an ? _gold : const Color(0x66CFA452), an ? 0.34 : 0.18));
      final fertig = x.durch && !fliegt;
      if (!x.durch && !fliegt) {
        _ding(c, i, p.platz(i) + (an ? Offset(0, math.sin(t * 2.6) * 0.35) : Offset.zero), p.gross, an ? 0.04 * math.sin(t * 1.9) : 0, an && gezogen ? 0.25 : 1);
      }
      _anhaenger(c, i, fertig: fertig, seit: x.durch && i == s.flog ? s.seitWurf - SchlupfSpiel.fall : 9);
    }
  }

  void _anhaenger(Canvas c, int i, {required bool fertig, required double seit}) {
    final x = s.sachen[i], q = p.zettel(i);
    if (!fertig) {
      final r = q.deflate(0.5);
      c
        ..drawRect(r.shift(const Offset(0.12, 0.2)), Paint()..color = const Color(0x55000000))
        ..drawRect(r, Paint()..color = ton(_papier, -0.04));
      _text(c, x.vorher, r.deflate(0.4), 2.3, _tinte);
      return;
    }
    // Durch: ein größerer Anhänger mit dem neuen Namen, schräg über den Platz geklebt.
    final u = Curves.easeOutBack.transform((seit / 0.35).clamp(0.0, 1.0)), z = p.zellen[i], b = z.width - 1.2, h = math.min(z.height * 0.52, 8.6);
    c
      ..save()
      ..translate(z.center.dx, z.center.dy - 0.6)
      ..rotate(i.isEven ? -0.05 : 0.045)
      ..scale(0.4 + 0.6 * u);
    final r = Rect.fromCenter(center: Offset.zero, width: b, height: h);
    c
      ..drawRect(r.shift(const Offset(0.2, 0.35)), Paint()..color = const Color(0x66000000))
      ..drawRect(r, Paint()..color = _papier)
      ..drawRect(r.deflate(0.45), _z(_gruen, 0.18));
    _text(c, x.nachher, r.deflate(0.8), 3, _tinte);
    final o = r.topRight + const Offset(-0.6, 0.5);
    c
      ..drawCircle(o, 1.5, Paint()..color = _gruen)
      ..drawPath(Path()..moveTo(o.dx - 0.7, o.dy)..lineTo(o.dx - 0.15, o.dy + 0.55)..lineTo(o.dx + 0.75, o.dy - 0.6), _z(const Color(0xFFFFFFFF), 0.4))
      ..restore();
  }

  final _groessen = <(String, int), double>{};

  /// Handschrift, so groß sie in [r] passt, höchstens zwei Zeilen.
  void _text(Canvas c, String t, Rect r, double hoechstens, Color f) {
    final g = _groessen[(t, (r.width * 10).round())] ??= () {
      for (var h = hoechstens; h > 1.3; h -= 0.1) {
        final tp = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: h * 10, height: 0.95, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout(maxWidth: r.width * 10);
        final gut = tp.height <= r.height * 10 + 1 && t.split(' ').every((w) => w.length * h * 0.4 <= r.width);
        tp.dispose();
        if (gut) return h;
      }
      return 1.3;
    }();
    maleText(c, t, r.center, g, f, breite: r.width, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeilen: 2, zeile: 0.95);
  }

  /// Das Stück, das gerade gezogen wird oder fliegt. [von]: wo es losgelassen wurde.
  void unterwegs(Canvas c, double t, {required Offset von, Offset? zieht}) {
    if (s.fliegt && s.flog >= 0) {
      final u = s.seitWurf, z = loch(s.trafSeite, s.traf), g = p.gross;
      if (u < 0.24) {
        final v = Curves.easeIn.transform(u / 0.24);
        _ding(c, s.flog, Offset.lerp(von, z, v)! - Offset(0, math.sin(v * math.pi) * 4), ui.lerpDouble(g, lochgross, v)!, v * 0.2);
      } else if (s.glueckte) {
        final v = ((u - 0.24) / 0.5).clamp(0.0, 1.0);
        if (v < 1) _ding(c, s.flog, z + Offset(0, v * 0.8), lochgross * (1 - 0.75 * v), v * 1.4, 1 - v * v);
        // Papierschnipsel.
        final w = u - 0.24;
        for (var i = 0; i < 12; i++) {
          final a = i * 2.399, weit = (5 + i % 4 * 1.6) * (1 - math.exp(-4 * w));
          final o = z + Offset(math.cos(a) * weit, math.sin(a) * weit * 0.7 + 14 * w * w);
          c
            ..save()
            ..translate(o.dx, o.dy)
            ..rotate(a + w * 7)
            ..drawRect(const Rect.fromLTWH(-0.5, -0.35, 1, 0.7), Paint()..color = _papier.withValues(alpha: (1 - w / 1.1).clamp(0.0, 1.0)))
            ..restore();
        }
      } else {
        // Abgeprallt: im Bogen zurück auf seinen Platz.
        final v = Curves.easeOut.transform(((u - 0.24) / (SchlupfSpiel.prall - 0.24)).clamp(0.0, 1.0));
        _ding(c, s.flog, Offset.lerp(z, p.platz(s.flog), v)! - Offset(0, math.sin(v * math.pi) * 9), ui.lerpDouble(lochgross, g, v)!, v * math.pi * 2);
      }
    }
    if (zieht != null) _ding(c, s.hand, zieht, p.gross * 1.08, 0.08 * math.sin(t * 3));
  }

  /// Alles durch: Das Buch klappt zu.
  void zu(Canvas c, double t) {
    final u = ((s.seitEnde - SchlupfSpiel.fall - 0.2) / 0.6).clamp(0.0, 1.0);
    if (u <= 0) return;
    final b = p.buch, x = math.sin(u * math.pi / 2), r = Rect.fromLTRB(b.left, b.top - 0.4, b.right, b.bottom);
    c
      ..save()
      ..translate(r.left, 0)
      ..scale(x, 1)
      ..translate(-r.left, 0);
    final st = Stift(c, 6460);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.2))), _leder, h: 0.8, glanz: 0.2);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.deflate(1.6), const Radius.circular(0.8)), _z(_messing, 0.25))
      ..drawRRect(RRect.fromRectAndRadius(r.deflate(2.2), const Radius.circular(0.6)), _z(_messing.withValues(alpha: 0.6), 0.12));
    maleText(c, band, r.center - const Offset(0, 1), math.min(5.4, r.width / math.max(6, band.length) * 1.5), _messing, schrift: MSchriftFamilie.titel, dick: FontWeight.w800);
    c.restore();
  }
}
