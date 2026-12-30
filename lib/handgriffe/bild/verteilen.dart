import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/stil.dart';
import '../verteilen_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'mime.dart';
import 'stift.dart';

/// Oben warten die Leute, unten liegt, was ihnen gehört.
class Verteilplan {
  Verteilplan(Rect frei, this.g, int leute, int dinge) : hoch = g.height > g.width * 0.9 {
    final Rect r;
    if (hoch) {
      r = Rect.fromLTRB(0.6, frei.top - 1.6, g.width - 0.6, leute > 3 ? math.max(58, g.height * 0.51) : frei.top + 26);
    } else {
      r = Rect.fromLTRB(1.6, math.max(10.6, frei.top - 1), g.width - 1.6, g.height * 0.6);
    }
    final reihen = hoch && leute > 3 ? 2 : 1, h = r.height / reihen, hinten = reihen == 1 ? 0 : leute ~/ 2;
    for (var k = 0; k < reihen; k++) {
      final n = reihen == 1 ? leute : (k == 0 ? hinten : leute - hinten), w = math.min(r.width / n, hoch ? 24.0 : 24.0);
      final oben = r.top + k * h, links = r.center.dx - w * n / 2;
      bretter.add(Rect.fromLTRB(0, oben + h - brett, g.width, oben + h));
      for (var i = 0; i < n; i++) {
        plaetze.add(Rect.fromLTWH(links + i * w, oben, w, h));
      }
    }
    tisch = Rect.fromLTRB(0, r.bottom, g.width, g.height);
    final t = hoch ? Rect.fromLTRB(1.4, r.bottom + 2.2, g.width - 1.4, g.height - 25.8) : Rect.fromLTRB(g.width * (teil + 0.02), r.bottom + 1.2, g.width - 10.6, g.height - 1.4);
    var best = 0.0, spalten = 1;
    for (var s = 1; s <= dinge; s++) {
      final z = (dinge / s).ceil(), wert = math.min(t.width / s / 1.16, t.height / z);
      if (wert > best) (best, spalten) = (wert, s);
    }
    final zeilen = (dinge / spalten).ceil(), w = math.min(t.width / spalten, best * 1.7), ho = math.min(t.height / zeilen, best * 1.3);
    for (var i = 0; i < dinge; i++) {
      final z = i ~/ spalten, n = z == zeilen - 1 ? dinge - z * spalten : spalten;
      dingplaetze.add(Rect.fromLTWH(t.center.dx + (i % spalten - n / 2) * w, t.center.dy + (z - zeilen / 2) * ho, w, ho));
    }
  }

  /// So viel der Breite darf eine Meldung unten links einnehmen, wenn das Handy quer liegt.
  static const teil = 0.36;

  /// So hoch ist das Brett, vor dem die Leute stehen. Daran kleben die Namen.
  static const brett = 3.5;

  final Size g;
  final bool hoch;
  late final Rect tisch;
  final plaetze = <Rect>[], dingplaetze = <Rect>[], bretter = <Rect>[];
}

/// Malt die Leute, das Brett mit den Namen, den Tisch und die Sachen darauf.
class Verteilmaler {
  Verteilmaler(this.p, this.s, LookDef? Function(int) look, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
      _tisch(c);
    });
    for (final r in p.bretter) {
      bretter.add(
        rastere(Size(r.width, r.height + 1.4) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(-r.left, -r.top + 0.2);
          _brett(c, r);
        }),
      );
    }
    for (final (i, q) in s.leute.indexed) {
      final l = q.stuhl ? null : look(i) ?? const LookDef();
      mimen.add(l == null ? null : Mime(l, p.plaetze[i].width * 1.5, math.min(dichte, 13), haut: parseHex(l.skin)));
    }
    // Alle im selben Maßstab, so groß, wie es der Engste erlaubt.
    var k = 9.0;
    for (final (i, m) in mimen.indexed) {
      if (m == null) continue;
      final r = p.plaetze[i], d = m.masse;
      k = math.min(k, math.min((r.height - Verteilplan.brett - 0.5) / (d.schulterY + _rand - d.oben), r.width * 1.06 / (d.schulter * 2 + 6)));
    }
    mass = k;
    for (final (i, m) in mimen.indexed) {
      if (m == null) {
        sitz.add((Offset.zero, 1));
        continue;
      }
      final r = p.plaetze[i], b = 100 * k / m.masse.mass, unten = r.bottom - Verteilplan.brett;
      sitz.add((Offset(r.center.dx - b / 2, unten - (m.imBild(Offset(50, m.masse.schulterY + _rand), Offset.zero, b)).dy), b));
    }
    for (final (i, d) in s.dinge.indexed) {
      dinge.add(_ding(d, p.dingplaetze[i]));
    }
    if (s.leute.any((q) => q.stuhl)) {
      final r = p.plaetze.first;
      stuhl = rastere(r.size * dichte, (c) {
        c.scale(dichte);
        _stuhl(c, r.size);
      });
    }
  }

  /// So weit unter den Schultern schneidet das Brett die Leute ab.
  static const _rand = 23.0;

  final Verteilplan p;
  final VerteilenSpiel s;
  final double dichte;
  late final ui.Image grund;
  ui.Image? stuhl;
  final bretter = <ui.Image>[];
  final mimen = <Mime?>[];

  /// Wo das Bild jeder Person beginnt und wie breit es ist.
  final sitz = <(Offset, double)>[];
  late final double mass;
  final dinge = <({ui.Image zu, List<ui.Image> drin, List<Size> gross, ui.Image? haube, Size aussen})>[];

  void dispose() {
    grund.dispose();
    stuhl?.dispose();
    for (final b in bretter) {
      b.dispose();
    }
    for (final m in mimen) {
      m?.dispose();
    }
    for (final d in dinge) {
      d.zu.dispose();
      d.haube?.dispose();
      for (final b in d.drin) {
        b.dispose();
      }
    }
  }

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) =>
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  // ------------------------------------------------------------- Was stehen bleibt

  Color _farbe(String feld, String sonst) => parseHex('#${s.szene[feld] ?? sonst}') ?? const Color(0xFF5A463A);

  void _raum(Canvas c) {
    final r = Rect.fromLTRB(0, 0, p.g.width, p.tisch.top + 1), st = Stift(c, 17), ort = '${s.szene['ort'] ?? 'gewoelbe'}';
    final f = _farbe('wand', switch (ort) { 'tapete' => '5A4664', 'holz' => '5B3D29', 'nacht' => '23304F', 'zelt' => '8A7048', 'halle' => '6F7C78', _ => '4B4038' });
    c.drawRect(r, Paint()..color = f);
    switch (ort) {
      case 'tapete':
        for (var x = -2.0; x < r.right + 4; x += 6) {
          c.drawRect(Rect.fromLTWH(x, 0, 3, r.bottom), Paint()..color = ton(f, 0.08));
          for (var y = 2.0; y < r.bottom; y += 6) {
            final o = Offset(x + 1.5, y + ((x / 6).round().isEven ? 0 : 3));
            st.linie(Path()..moveTo(o.dx - 0.9, o.dy)..quadraticBezierTo(o.dx, o.dy - 1.5, o.dx + 0.9, o.dy)..quadraticBezierTo(o.dx, o.dy + 1.5, o.dx - 0.9, o.dy), ton(f, 0.35).withValues(alpha: 0.5), 0.18);
            c.drawCircle(o, 0.26, Paint()..color = const Color(0x88D9A24A));
          }
        }
      case 'holz':
        for (var x = 0.0; x < r.right; x += 9.5) {
          st.koerper(eckPfad(Offset(x + 4.6, r.height / 2), 8.6, r.height + 4, 0.2), ton(f, 0.05 * math.sin(x)), h: 0.2, glanz: 0.12);
          st.linie(eckPfad(Offset(x + 4.6, r.height / 2), 6.4, r.height - 4, 0.3), ton(f, -0.3), 0.24);
          for (var i = 0; i < 9; i++) {
            final u = x + 1 + st.z.naechste() * 7, y = st.z.naechste() * r.height;
            st.linie(Path()..moveTo(u, y)..quadraticBezierTo(u + 0.4, y + 4, u, y + 8), ton(f, -0.25).withValues(alpha: 0.35), 0.12);
          }
        }
      case 'zelt':
        for (var x = 0.0; x < r.right + 12; x += 12) {
          c.drawPath(Path()..moveTo(x, 0)..quadraticBezierTo(x - 3, r.height / 2, x, r.bottom)..lineTo(x + 5.4, r.bottom)..quadraticBezierTo(x + 3, r.height / 2, x + 5.4, 0)..close(), Paint()..color = ton(f, 0.12).withValues(alpha: 0.6));
        }
      case 'nacht':
        // Fenster, dahinter Lichter am Wasser.
        for (var x = 1.0; x < r.right; x += 15) {
          final w = Rect.fromLTRB(x, 0, x + 13, r.bottom - 3);
          c.drawRect(w, Paint()..shader = ui.Gradient.linear(w.topCenter, w.bottomCenter, const [Color(0xFF16203E), Color(0xFF3B4A7A)]));
          for (var i = 0; i < 9; i++) {
            final o = Offset(w.left + st.z.naechste() * w.width, w.top + st.z.naechste() * w.height);
            c.drawCircle(o, 0.2 + 0.4 * st.z.naechste(), Paint()..color = [const Color(0x99FFD98A), const Color(0x88F08AA8), const Color(0x887FD0D8)][i % 3]);
          }
        }
      default:
        // Mauerwerk mit einem Bogen darüber.
        for (var y = 0.0, k = 0; y < r.bottom; y += 4.4, k++) {
          for (var x = k.isEven ? -3.0 : -7.0; x < r.right; x += 8.4) {
            final q = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.2, y + 0.2, 8, 4), const Radius.circular(0.7)));
            c.drawPath(q, Paint()..color = ton(f, st.z.zwischen(-0.1, 0.12)));
            c.drawPath(q, _z(ton(f, -0.35), 0.24));
          }
        }
    }
    // Von oben Licht, an den Rändern dunkel.
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.center.dx, r.height * 0.45), math.max(r.width, r.height) * 0.62, const [Color(0x33FFD9A0), Color(0x00000000), Color(0x88060308)], const [0, 0.5, 1]))
      ..drawRect(Rect.fromLTWH(0, 0, r.width, 22), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 22), const [Color(0xCC060308), Color(0x00060308)]));
  }

  void _tisch(Canvas c) {
    final r = p.tisch, st = Stift(c, 23), f = _farbe('tisch', '6A452B');
    c
      ..save()
      ..clipRect(r);
    if (s.szene['tuch'] == true) {
      c.drawRect(r, Paint()..color = f);
      for (var i = 0; i < 2; i++) {
        for (var x = -1.0; x < math.max(r.width, r.height) + 1; x += 0.55) {
          final q = Color.fromRGBO(i == 0 ? 255 : 60, i == 0 ? 250 : 40, i == 0 ? 235 : 30, 0.05);
          i == 0 ? c.drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(q, 0.2)) : c.drawLine(Offset(0, r.top + x), Offset(r.width, r.top + x), _z(q, 0.2));
        }
      }
      for (var i = 1; i < 4; i++) {
        st.linie(Path()..moveTo(r.width * i / 4, r.top)..quadraticBezierTo(r.width * i / 4 + 1, r.center.dy, r.width * i / 4 - 0.4, r.bottom), ton(f, -0.2).withValues(alpha: 0.4), 0.3);
      }
    } else {
      maleHolz(st, Path()..addRect(r.inflate(1)), f, h: 0);
    }
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.center.dx, r.top + r.height * 0.3), math.max(r.width, r.height) * 0.7, const [Color(0x22FFE2B0), Color(0x00000000), Color(0x99060308)], const [0, 0.45, 1]))
      ..drawRect(Rect.fromLTWH(0, r.top, r.width, 3), Paint()..shader = ui.Gradient.linear(Offset(0, r.top), Offset(0, r.top + 3), const [Color(0x88000000), Color(0x00000000)]))
      ..restore();
  }

  void _brett(Canvas c, Rect r) {
    final st = Stift(c, 5), f = ton(_farbe('tisch', '6A452B'), s.szene['tuch'] == true ? -0.55 : -0.25);
    c.drawRect(Rect.fromLTRB(r.left, r.bottom - 0.4, r.right, r.bottom + 1.2), Paint()..shader = ui.Gradient.linear(Offset(0, r.bottom - 0.4), Offset(0, r.bottom + 1.2), const [Color(0x88000000), Color(0x00000000)]));
    maleHolz(st, Path()..addRect(Rect.fromLTRB(r.left - 1, r.top, r.right + 1, r.bottom)), f, h: 0);
    c
      ..drawLine(Offset(r.left, r.top + 0.1), Offset(r.right, r.top + 0.1), _z(ton(f, 0.4), 0.3))
      ..drawLine(Offset(r.left, r.bottom - 0.1), Offset(r.right, r.bottom - 0.1), _z(ton(f, -0.5), 0.3));
    for (final (i, q) in s.leute.indexed) {
      final z = p.plaetze[i];
      if ((z.bottom - r.bottom).abs() > 0.1 || q.name.isEmpty) continue;
      final eng = q.name.length * 1.02 + 1.6, w = math.min(z.width - 1, eng), m = Offset(z.center.dx, r.center.dy + 0.1);
      st.papier(gedreht(eckPfad(Offset.zero, w, 2.7, 0.15), 0.012 * math.sin(i * 2.1), m), const Color(0xFFF1E7CC), h: 0.2, fasern: 12);
      maleText(c, q.name, m, math.min(1.9, 1.9 * (w - 0.8) / (eng - 0.8)), const Color(0xFF2C2118), schrift: MSchriftFamilie.ui, breite: w, zeilen: 1);
    }
  }

  void _stuhl(Canvas c, Size g) {
    final st = Stift(c, 9), m = g.width / 2, b = g.width * 0.32, u = g.height - Verteilplan.brett + 1, o = g.height * 0.26;
    const f = Color(0xFF7A4E2C);
    for (final x in [-b, b]) {
      st.koerper(eckPfad(Offset(m + x, (o + u) / 2), 1.7, u - o, 0.6), f, h: 0.5);
    }
    for (var i = 1; i < 4; i++) {
      st.koerper(eckPfad(Offset(m - b + b * i / 2, (o + u) / 2 + 1), 0.9, u - o - 2, 0.4), ton(f, -0.12), h: 0.3);
    }
    st.koerper(Path()..moveTo(m - b - 1.2, o + 2.4)..quadraticBezierTo(m, o - 1.6, m + b + 1.2, o + 2.4)..lineTo(m + b + 1, o + 5)..quadraticBezierTo(m, o + 1.6, m - b - 1, o + 5)..close(), ton(f, 0.08), h: 0.5, glanz: 0.3);
  }

  ({ui.Image zu, List<ui.Image> drin, List<Size> gross, ui.Image? haube, Size aussen}) _ding(Gabe d, Rect r) {
    final was = fundstuecke[d.bild] ?? fundstuecke['zettel']!, schaut = d.drin.isNotEmpty && !d.haube ? 0.8 : 0.9;
    final k = math.min(1.5, math.min(r.width * 0.86 / was.breite, r.height * schaut / was.hoehe)), a = Size(was.breite, was.hoehe) * k;
    ui.Image mal(String w, double k, {String farbe = ''}) {
      final f = fundstuecke[w] ?? fundstuecke['zettel']!, g = Size(f.breite * k + 3, f.hoehe * k + 3);
      return rastere(g * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(g.width / 2, g.height / 2)
          ..scale(k);
        f.male(Stift(c, 3 + d.nr, farbe: farbe.isEmpty ? null : parseHex('#$farbe')));
      });
    }

    final drin = <ui.Image>[], gross = <Size>[];
    for (final w in d.drin.take(3)) {
      final f = fundstuecke[w] ?? fundstuecke['zettel']!, q = d.haube ? math.min(a.width * 0.72 / d.drin.length / f.breite, a.height * 0.5 / f.hoehe) : math.min(a.width * 0.62 / f.breite, a.height * 0.72 / f.hoehe);
      drin.add(mal(w, q));
      gross.add(Size(f.breite * q + 3, f.hoehe * q + 3));
    }
    return (
      zu: mal(d.bild, k, farbe: d.farbe),
      drin: drin,
      gross: gross,
      haube: !d.haube
          ? null
          : rastere(Size(a.width, a.height) * dichte, (c) {
              c
                ..scale(dichte)
                ..translate(a.width / 2, a.height / 2);
              _haube(c, a);
            }),
      aussen: Size(a.width + 3, a.height + 3),
    );
  }

  /// Eine silberne Haube, wie sie auf Tabletts steht.
  void _haube(Canvas c, Size a) {
    final st = Stift(c, 6), b = a.width * 0.41, h = a.height * 0.74, u = a.height * 0.34;
    st
      ..metall(Path()..moveTo(-b, u)..cubicTo(-b, u - h * 1.08, b, u - h * 1.08, b, u)..quadraticBezierTo(0, u + a.height * 0.09, -b, u)..close(), const Color(0xFFC9CED3), h: 0.8)
      ..hauch(Offset(-b * 0.42, u - h * 0.5), b * 0.3, const Color(0xB3FFFFFF))
      ..metall(kreisPfad(Offset(0, u - h * 0.86), b * 0.13), const Color(0xFFD8DCE0), h: 0.4)
      ..linie(Path()..moveTo(-b * 0.96, u - 0.5)..quadraticBezierTo(0, u + a.height * 0.06, b * 0.96, u - 0.5), const Color(0xFF7E858C), 0.22);
  }

  // ------------------------------------------------------------- Was sich bewegt

  /// Malt [d] um [o], [k]-mal so groß wie auf dem Tisch. [heben] löst den Schatten ab.
  void ding(Canvas c, Gabe d, Offset o, double k, {double heben = 0, double glimmt = 0}) {
    final b = dinge[d.nr], a = b.aussen;
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (heben > 0.02) {
      c.drawOval(Rect.fromCenter(center: Offset(1.2 * heben, a.height * 0.5 * k + 1.6 * heben), width: a.width * 0.8 * k, height: 2.6), Paint()
        ..color = Color.fromRGBO(0, 0, 0, 0.34 * heben)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1));
    }
    c.scale(k);
    if (glimmt > 0) {
      c.drawCircle(Offset.zero, a.longestSide * 0.66, Paint()..shader = ui.Gradient.radial(Offset.zero, a.longestSide * 0.66, [Color.fromRGBO(255, 210, 120, 0.75 * glimmt), const Color(0x00FFD278)]));
    }
    void drin() {
      for (final (i, q) in b.drin.indexed) {
        final n = b.drin.length, x = n == 1 ? 0.0 : (i / (n - 1) - 0.5), g = b.gross[i];
        c.save();
        if (d.haube) {
          c.translate(x * a.width * 0.5, a.height * 0.02);
        } else {
          c
            ..translate(x * a.width * 0.42, -a.height * (0.5 * d.auf - 0.06) + (i.isOdd ? 0.6 : 0))
            ..rotate((x * 0.7 + (n == 1 ? 0.16 : 0)) * d.auf);
        }
        bild(c, q, Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height));
        c.restore();
      }
    }

    if (!d.haube && d.auf > 0.03) drin();
    bild(c, b.zu, Rect.fromCenter(center: Offset.zero, width: a.width, height: a.height));
    if (d.haube) {
      if (d.auf > 0.03) drin();
      if (d.auf < 0.97) bild(c, b.haube!, Rect.fromCenter(center: Offset(0, -a.height * 0.9 * d.auf), width: a.width - 3, height: a.height - 3), 1 - d.auf);
    }
    c.restore();
  }

  /// Wo jemand hält, was er bekommen hat, und wie klein es dabei wird.
  (Offset, double) inDerHand(Gabe d, Empfaenger q) {
    final r = p.plaetze[q.nr], a = dinge[d.nr].aussen, n = q.hat.length, i = math.max(0, q.hat.indexOf(d));
    final k = math.min(1.0, math.min(r.width * (n > 1 ? 0.44 : 0.6) / a.width, r.height * 0.46 / a.height)), y = r.bottom - Verteilplan.brett - a.height * k * 0.4;
    return (Offset(r.center.dx + (i - (n - 1) / 2) * r.width * 0.4, y), k);
  }

  /// Ein Punkt der Szene, von der Büste der Person [i] aus gesehen.
  Offset vonPerson(int i, Offset q) {
    final m = mimen[i]!;
    final (o, b) = sitz[i];
    return const Offset(50, 50) + ((q - o) * (100 / b) - Offset(50, m.masse.hoch)) / m.masse.mass;
  }

  /// Wie jemand gerade dastehen will.
  Haltung haltung(int i, double t, {Offset? ding, bool nah = false}) {
    final m = mimen[i]!, q = s.leute[i], y = m.masse.schulterY, h = ruhe(m, t + i * 1.37);
    h
      ..a = Offset(26, y + 22)
      ..b = Offset(74, y + 22)
      ..kopf = 0.025 * math.sin(t * 0.7 + i * 2.1)
      ..miene = 'ruhig';
    if (q.hat.isNotEmpty) {
      final (o, k) = inDerHand(q.hat.last, q);
      final v = vonPerson(i, o), gross = dinge[q.hat.last.nr].aussen, w = (gross.width * k * 0.5 / mass).clamp(14.0, 30.0), tief = gross.height * k * 0.2 / mass;
      // Von unten gehalten, damit man sieht, was es ist.
      h
        ..a = v + Offset(-w, tief)
        ..b = v + Offset(w, tief)
        ..ha = Hand.offen.mit(w: 0.95, spreiz: 0.15)
        ..hb = Hand.offen.mit(w: -0.95, spreiz: 0.15, d: -1);
    }
    final spricht = 0.5 + 0.5 * math.sin(q.seit * 17) * math.sin(q.seit * 5.3 + 1);
    switch (q.laune) {
      case Laune.froh:
        h
          ..miene = 'froh'
          ..weg = Offset(0, -2.2 * math.sin(math.min(1, q.seit * 3) * math.pi))
          ..mund = q.dank.isEmpty ? 0 : spricht;
      case Laune.nein:
        h
          ..miene = 'schief'
          ..kopf = 0.13 * math.sin(q.seit * 11) * math.exp(-q.seit * 1.2)
          ..mund = q.seit > 0.4 && q.nein.isNotEmpty ? spricht : 0;
        if (q.hat.isEmpty) {
          h
            ..a = Offset(20, y + 8)
            ..ha = Hand.offen.mit(w: -0.2 + 0.2 * math.sin(q.seit * 12));
        }
      case Laune.redet:
        h
          ..miene = q.vor.isEmpty ? 'schief' : 'froh'
          ..mund = q.vor.isEmpty ? 0 : spricht;
        if (q.hat.isEmpty) {
          h
            ..b = Offset(79, y + 7 + 1.5 * math.sin(q.seit * 6))
            ..hb = Hand.offen.mit(w: 0.35, d: -1);
        }
      case Laune.ertappt:
        h
          ..miene = 'staunt'
          ..kopfweg = Offset(0, -2.4 * math.sin(math.min(1, q.seit * 2.4) * math.pi));
      case Laune.wartet:
        if (ding != null) h.miene = 'runter';
        if (nah && ding != null && q.hat.isEmpty) {
          final v = vonPerson(i, ding), rechts = v.dx > 50, ziel = Offset(v.dx.clamp(-20, 120), v.dy.clamp(10, y + 60)), hand = Hand.offen.mit(spreiz: 0.8);
          h.miene = 'staunt';
          if (rechts) {
            h
              ..b = Offset.lerp(Offset(71, y + 20), ziel, 0.75)!
              ..hb = hand.mit(w: 0.5, d: -1);
          } else {
            h
              ..a = Offset.lerp(Offset(29, y + 20), ziel, 0.75)!
              ..ha = hand.mit(w: -0.5);
          }
        }
    }
    return h;
  }
}
