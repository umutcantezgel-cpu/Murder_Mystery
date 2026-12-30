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
      k = math.min(k, math.min((r.height - Verteilplan.brett - (p.bretter.length > 1 ? 2.8 : 0.5)) / (d.schulterY + _rand - d.oben), r.width * 1.06 / (d.schulter * 2 + 6)));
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
    if (s.rest case final d?) {
      final g = dinge[d.nr].aussen;
      rueck = rastere(g * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(g.width / 2, g.height / 2);
        final st = Stift(c, 90);
        st.papier(st.blatt(g.width - 3, g.height - 3), parseHex('#${d.farbe}') ?? const Color(0xFFEDE3CC));
      });
    }
    if (s.szene['preis'] == true) {
      // Ein Kind hat die Preise gemalt. Alles kostet einen Knopf.
      preis = rastere(const Size(5.6, 4.4) * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(2.8, 2.2);
        final st = Stift(c, 31);
        st.papier(gedreht(vieleck(const [Offset(-2.2, 0), Offset(-1.3, -1.3), Offset(2.2, -1.3), Offset(2.2, 1.3), Offset(-1.3, 1.3)]), -0.12), const Color(0xFFFBF3DA), h: 0.25, fasern: 8);
        st.kreis(const Offset(-1.4, 0.16), 0.24, const Color(0xFF8A7A5A));
        c.drawCircle(const Offset(0.5, -0.05), 0.86, _z(const Color(0xFFD0483A), 0.26));
        st
          ..kreis(const Offset(0.22, -0.02), 0.17, const Color(0xFFD0483A))
          ..kreis(const Offset(0.8, -0.1), 0.17, const Color(0xFFD0483A));
      });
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
  ui.Image? stuhl, preis, rueck;
  final bretter = <ui.Image>[];
  final mimen = <Mime?>[];

  /// Wo das Bild jeder Person beginnt und wie breit es ist.
  final sitz = <(Offset, double)>[];
  late final double mass;
  final dinge = <({ui.Image zu, List<ui.Image> drin, List<Size> gross, ui.Image? haube, Size aussen})>[];

  void dispose() {
    grund.dispose();
    stuhl?.dispose();
    preis?.dispose();
    rueck?.dispose();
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
    final f = _farbe('wand', switch (ort) { 'tapete' => '5A4664', 'holz' => '5B3D29', 'nacht' => '23304F', 'zelt' => '8A7048', 'halle' => '6F7C78', 'garten' => 'BFD3DD', 'schiff' => 'D8D5C6', _ => '4B4038' });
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
      case 'garten':
        _garten(c, r, st, f);
      case 'schiff':
        _schiff(c, r, st, f);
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
    // Von oben Licht, an den Rändern dunkel. Draußen am Morgen nur ein wenig.
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.center.dx, r.height * 0.45), math.max(r.width, r.height) * 0.62, [const Color(0x33FFD9A0), const Color(0x00000000), Color(ort == 'garten' ? 0x33060308 : 0x88060308)], const [0, 0.5, 1]))
      ..drawRect(Rect.fromLTWH(0, 0, r.width, 22), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 22), const [Color(0xCC060308), Color(0x00060308)]));
  }

  /// Ein Morgen im Schrebergarten: Raureif, eine Hecke, zwei Lauben und Bohnenstangen.
  void _garten(Canvas c, Rect r, Stift st, Color f) {
    final b = r.width, h = r.bottom, boden = h * (p.hoch ? 0.5 : 0.62);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [ton(f, -0.28), f, const Color(0xFFF6DDBA)], const [0, 0.35, 0.66]));
    st.hauch(Offset(b * 0.78, h * 0.4), 12, const Color(0xAAFFE7B8));
    for (var i = 0; i < 9; i++) {
      final x = b * (i / 8) + st.z.zwischen(-2, 2), k = st.z.zwischen(4, 7.5);
      st.hauch(Offset(x, boden - k * 0.6), k * 1.3, const Color(0x997C8F94));
    }
    void laube(double x, double w, Color g, Color dach) {
      final o = boden - w * 0.62;
      st.koerper(Path()..addRect(Rect.fromLTRB(x, o, x + w, boden + 3)), g, h: 0.4, glanz: 0.05);
      for (var y = o + 1.4; y < boden + 3; y += 1.5) {
        st.strich(Offset(x, y), Offset(x + w, y), ton(g, -0.28).withValues(alpha: 0.6), 0.16);
      }
      st.koerper(Path()..moveTo(x - 1.4, o + 0.6)..lineTo(x + w / 2, o - w * 0.34)..lineTo(x + w + 1.4, o + 0.6)..close(), dach, h: 0.5, glanz: 0.05);
      st.linie(Path()..moveTo(x - 1, o - 0.1)..lineTo(x + w / 2, o - w * 0.34 - 0.2)..lineTo(x + w + 1, o - 0.1), const Color(0xCCF7FAFA), 0.7);
      final e = Rect.fromCenter(center: Offset(x + w * 0.32, o + w * 0.26), width: w * 0.26, height: w * 0.24);
      c.drawRect(e, Paint()..color = const Color(0xFFFFD98A));
      st.linie(Path()..addRect(e)..moveTo(e.center.dx, e.top)..lineTo(e.center.dx, e.bottom)..moveTo(e.left, e.center.dy)..lineTo(e.right, e.center.dy), const Color(0xFFF7F3E8), 0.4);
    }

    // Zwischen den Köpfen, sonst sieht man sie nicht.
    laube(b / 3 - 5.5, 11, const Color(0xFF6F8F86), const Color(0xFF8A4A3A));
    laube(b * 2 / 3 - 5, 10, const Color(0xFFB99A5E), const Color(0xFF4F5B66));
    // Bohnenstangen, noch vom Sommer.
    for (final x in [b * 0.04, b * 0.5, b * 0.96]) {
      for (final d in const [-1.6, 0.0, 1.6]) {
        st.strich(Offset(x + d, boden + 3), Offset(x - d * 0.12, boden - 10), const Color(0xFF7A5A3C), 0.4);
      }
    }
    c.drawRect(Rect.fromLTRB(0, boden + 2, b, h + 1), Paint()..color = const Color(0xFF8FA08A));
    for (var x = -1.0; x < b + 3; x += 2.2) {
      st.koerper(st.klecks(Offset(x, boden + 1.6 + math.sin(x) * 0.4), 2, 2.4), ton(const Color(0xFF4F6B4C), st.z.zwischen(-0.12, 0.1)), h: 0.3, glanz: 0.04);
      c.drawCircle(Offset(x + st.z.zwischen(-1, 1), boden - 0.4), 0.5, Paint()..color = const Color(0x99F2F8F8));
    }
    for (var i = 0; i < 240; i++) {
      final o = Offset(st.z.naechste() * b, boden + 3 + st.z.naechste() * (h - boden - 3));
      st.strich(o, o + Offset(st.z.zwischen(-0.4, 0.4), -st.z.zwischen(0.5, 1.4)), i.isEven ? const Color(0xAAE9F3F1) : const Color(0xAA5E7A5A), 0.14);
    }
  }

  /// Unter Deck: weiße Wand mit Nieten, eine Holzleiste und Bullaugen, dahinter der Fluss bei Nacht.
  void _schiff(Canvas c, Rect r, Stift st, Color f) {
    final b = r.width, h = r.bottom, auge = p.hoch ? h * 0.36 : h * 0.44, radius = p.hoch ? 6.2 : 5.6;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [ton(f, -0.2), f, ton(f, -0.12)], const [0, 0.5, 1]));
    for (var y = h * 0.14; y < h; y += h * 0.25) {
      st.strich(Offset(0, y), Offset(b, y), ton(f, -0.3).withValues(alpha: 0.6), 0.2);
      for (var x = 1.0; x < b; x += 2.6) {
        st.kreis(Offset(x, y + 0.8), 0.24, ton(f, -0.32));
        st.kreis(Offset(x - 0.07, y + 0.73), 0.13, const Color(0xCCFFFFFF));
      }
    }
    final n = math.max(3, (b / 19).round());
    for (var i = 0; i < n; i++) {
      final m = Offset(b * (i + 0.5) / n, auge);
      st.metall(kreisPfad(m, radius), _gold2, h: 0.5);
      for (var k = 0; k < 8; k++) {
        st.kreis(m + Offset.fromDirection(k * math.pi / 4 + 0.2, radius * 0.88), 0.32, ton(_gold2, -0.4));
      }
      final innen = Path()..addOval(Rect.fromCircle(center: m, radius: radius * 0.76));
      c
        ..save()
        ..clipPath(innen)
        ..drawRect(Rect.fromCircle(center: m, radius: radius), Paint()..shader = ui.Gradient.linear(m - Offset(0, radius), m + Offset(0, radius), const [Color(0xFF16223F), Color(0xFF2E4468), Color(0xFF14202F), Color(0xFF1E3148)], const [0, 0.55, 0.58, 1]));
      for (var k = 0; k < 7; k++) {
        c.drawCircle(m + Offset(st.z.zwischen(-4, 4), st.z.zwischen(-4.4, -0.4)), 0.14, Paint()..color = const Color(0xCCFFF6DC));
      }
      if (i == n - 1) {
        c.drawCircle(m + const Offset(0.8, -2), 1.1, Paint()..color = const Color(0xFFFFF0C8));
      }
      for (var k = 0; k < 6; k++) {
        final o = m + Offset(st.z.zwischen(-3, 3), 1.2 + k * 0.6);
        st.strich(o, o + Offset(st.z.zwischen(0.8, 2.2), 0), const Color(0x88FFD98A), 0.2);
      }
      c.restore();
      st.linie(Path()..addArc(Rect.fromCircle(center: m, radius: radius * 0.62), -2.6, 0.9), const Color(0x66FFFFFF), 0.5);
    }
    st.koerper(Path()..addRect(Rect.fromLTRB(-1, h * 0.72, b + 1, h * 0.72 + 1.8)), const Color(0xFF7A4A28), h: 0.4, glanz: 0.35);
    c.drawRect(Rect.fromLTRB(0, h * 0.72 + 1.8, b, h + 1), Paint()..color = const Color(0xFF34505E));
    for (var x = 2.0; x < b; x += 7) {
      st.linie(eckPfad(Offset(x + 2.4, h * 0.72 + 1.8 + (h * 0.28 - 1.8) / 2), 5.6, h * 0.28 - 3.6, 0.3), const Color(0xFF26404C), 0.3);
    }
  }

  static const _gold2 = Color(0xFFC79A48);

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
      final eng = q.name.length * 1.02 + 1.6, w = math.min(z.width - 1, eng), m = Offset(z.center.dx, r.bottom - 1.05);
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
    ui.Image mal(String w, double k, {String farbe = '', bool steil = false}) {
      final f = fundstuecke[w] ?? fundstuecke['zettel']!, l = Size(f.breite * k + 3, f.hoehe * k + 3), g = steil ? l.flipped : l;
      return rastere(g * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(g.width / 2, g.height / 2)
          ..rotate(steil ? -math.pi / 2 : 0)
          ..scale(k);
        f.male(Stift(c, 3 + d.nr, farbe: farbe.isEmpty ? null : parseHex('#$farbe')));
      });
    }

    final drin = <ui.Image>[], gross = <Size>[];
    for (final w in d.drin.take(3)) {
      final f = fundstuecke[w] ?? fundstuecke['zettel']!;
      // Was lang und flach daliegt, schaut hochkant heraus, sonst sieht man es kaum.
      final steil = !d.haube && !d.duftet && f.breite > f.hoehe * 1.7, l = steil ? Size(f.hoehe, f.breite) : Size(f.breite, f.hoehe);
      final q = d.haube ? math.min(a.width * 0.72 / d.drin.length / l.width, a.height * 0.5 / l.height) : math.min(a.width * 0.62 / l.width, a.height * 0.72 / l.height);
      drin.add(mal(w, q, steil: steil));
      gross.add(Size(l.width * q + 3, l.height * q + 3));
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
    if (d.duftet && d.auf > 0.03) {
      // Der Duft steigt auf wie ein Wölkchen und verfliegt, sobald es jemand in der Hand hält.
      final da = (d.bei == null ? 1.0 : (1 - d.seit * 1.4).clamp(0.0, 1.0)) * d.auf, o = Offset(0, -a.height * (0.2 + 0.42 * d.auf));
      if (da > 0.01) {
        for (final (x, y, w) in const [(-0.34, 0.12, 0.3), (0.3, 0.06, 0.34), (0.0, -0.2, 0.42), (-0.06, 0.24, 0.28)]) {
          c.drawCircle(o + Offset(x * a.width, y * a.height), w * a.height, Paint()..shader = ui.Gradient.radial(o + Offset(x * a.width, y * a.height), w * a.height, [Color.fromRGBO(255, 250, 235, 0.62 * da), const Color(0x00FFFAEB)]));
        }
        for (final (i, q) in b.drin.indexed) {
          final g = b.gross[i];
          bild(c, q, Rect.fromCenter(center: o, width: g.width, height: g.height), da);
        }
      }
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

    if (!d.haube && !d.duftet && d.auf > 0.03) drin();
    if (d.dreht > 0) {
      // Umgedreht: Hinten ist nur Papier.
      final hin = d.dreht < 0.5;
      c
        ..save()
        ..scale(math.max(0.02, math.cos(math.pi * d.dreht).abs()), 1);
      if (hin) bild(c, b.zu, Rect.fromCenter(center: Offset.zero, width: a.width, height: a.height));
      if (!hin) bild(c, rueck!, Rect.fromCenter(center: Offset.zero, width: a.width, height: a.height));
      c
        ..restore()
        ..restore();
      return;
    }
    bild(c, b.zu, Rect.fromCenter(center: Offset.zero, width: a.width, height: a.height));
    if (d.haube) {
      if (d.auf > 0.03) drin();
      if (d.auf < 0.97) bild(c, b.haube!, Rect.fromCenter(center: Offset(0, -a.height * 0.9 * d.auf), width: a.width - 3, height: a.height - 3), 1 - d.auf);
    }
    if (preis != null && d.bei == null) bild(c, preis!, Rect.fromCenter(center: Offset(a.width * 0.5 - 2.4, a.height * 0.5 - 1.6), width: 5.6, height: 4.4));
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
