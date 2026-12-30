import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/schriften.dart';
import '../doppelsinn_spiel.dart';
import '../handgriff.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Zwei Fenster mit zwei Zuhörern, dazwischen das Mikrofon, darunter (quer daneben) die Zettel.
class Funkplan {
  Funkplan(Rect frei, this.g, this.n) : hoch = g.height > g.width * 0.9 {
    final Rect buehne;
    if (hoch) {
      final oben = frei.top + 0.3, unten = g.height * 0.797, h = unten - oben;
      buehne = Rect.fromLTRB(1, oben, g.width - 1, oben + h * 0.46);
      liste = Rect.fromLTRB(1, buehne.bottom + 0.8, g.width - 1, unten);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, rechts = g.width - (g.width > 118 ? 11 : 6);
      buehne = Rect.fromLTRB(2, oben, 2 + (rechts - 2) * 0.55, unten);
      liste = Rect.fromLTRB(buehne.right + 1, oben, rechts, unten);
    }
    final s = hoch ? 6.4 : 5.4;
    merk = Rect.fromLTRB(buehne.left, buehne.bottom - s, buehne.right, buehne.bottom);
    final w = (buehne.width - 1) / 2;
    freund = Rect.fromLTWH(buehne.left, buehne.top, w, buehne.height - s - 0.8);
    fremd = Rect.fromLTWH(buehne.right - w, buehne.top, w, buehne.height - s - 0.8);
    alles = buehne;
    breite = math.min(w * 0.96, freund.height / 1.02);
    mikro = Offset(buehne.center.dx, freund.bottom - 1.2);
  }

  static const teil = 0.58;

  final Size g;
  final int n;
  final bool hoch;
  late final Rect freund, fremd, merk, liste, alles;
  late final double breite;
  late final Offset mikro;

  /// Wie viel Platz jeder Zettel braucht: Ein langer Satz bekommt zwei Zeilen.
  late List<double> hoehen = List.filled(n, liste.height / n);

  /// Wo Zettel [i] liegt, wenn die in [stapel] untereinanderliegen.
  Rect zettel(int i, Iterable<int> stapel) {
    var y = liste.top;
    for (final k in stapel) {
      if (k == i) break;
      y += hoehen[k];
    }
    return Rect.fromLTWH(liste.left, y + 0.2, liste.width, hoehen[i] - 0.5);
  }

  /// Mitte oben an der Büste.
  Offset figur(bool links) {
    final f = links ? freund : fremd;
    return Offset(f.center.dx + (links ? -1 : 1) * f.width * 0.1, f.bottom - breite * 0.93);
  }

  /// Hier hängt der Gedanke.
  Rect gedanke(bool links) {
    final f = links ? freund : fremd, r = math.min(f.width * 0.42, f.height * 0.42);
    return Rect.fromCenter(center: Offset(links ? f.right - r * 0.62 : f.left + r * 0.62, f.top + r * 0.56), width: r, height: r * 0.9);
  }
}

class Funkmaler {
  Funkmaler(this.p, this.s, LookDef freund, LookDef fremd, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    leute = [for (final l in [freund, fremd]) Mime(l, p.breite, dichte * 1.3, haut: parseHex(l.skin) ?? const Color(0xFFE0B89A))];
    // Alle Sätze in derselben Größe: so groß, dass jeder in eine oder zwei Zeilen passt und alle Platz haben.
    List<int> zeilenBei(double f) => [
      for (final z in s.saetze)
        () {
          final tp = _text(z.text, f, p.liste.width - 2.9), n = tp.computeLineMetrics().length;
          tp.dispose();
          return n;
        }(),
    ];
    final platz = p.liste.height - s.saetze.length * 1.1;
    var zeilen = zeilenBei(_schrift);
    double braucht() => 1.14 * _schrift * zeilen.fold(0, (a, b) => a + b);
    while (_schrift > 1 && braucht() > platz) {
      _schrift -= 0.05;
      zeilen = zeilenBei(_schrift);
    }
    final luft = math.min(1.0, (platz - braucht()) / s.saetze.length);
    p.hoehen = [for (final z in zeilen) 1.1 + luft + z * 1.14 * _schrift];
    for (final z in s.saetze) {
      _zettel.add(rastere(Size(p.liste.width, p.hoehen[z.nr] - 0.5) * dichte, (c) {
        c.scale(dichte);
        _einZettel(c, z);
      }));
    }
  }

  final Funkplan p;
  final DoppelsinnSpiel s;
  final double dichte;
  late final ui.Image grund;
  late final List<Mime> leute;
  final _zettel = <ui.Image>[];
  late double _schrift = p.hoch ? 2.35 : 2.2;
  final _gedanken = <String, ui.Image>{}, _notizen = <String, ui.Image>{};

  void dispose() {
    for (final b in [grund, ..._zettel, ..._gedanken.values, ..._notizen.values]) {
      b.dispose();
    }
    for (final m in leute) {
      m.dispose();
    }
  }

  /// Was es nur in Gedanken gibt. Alles andere sind Fundstücke.
  static const imKopf = {'flut', 'boot', 'rueckwaerts', 'herz', 'sechs', 'wolke'};

  static const _messing = Color(0xFFCFA452), _tinte = Color(0xFF2B2622);

  void _raum(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 2141);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.mikro, alles.longestSide * 0.7, const [Color(0xFF332C2A), Color(0xFF1A1615), Color(0xFF0B0A09)], const [0, 0.5, 1]));
    for (final links in const [true, false]) {
      final f = links ? p.freund : p.fremd, rr = RRect.fromRectAndRadius(f, const Radius.circular(1.2));
      c
        ..save()
        ..clipRRect(rr);
      _hinten(c, f, s.szene['${links ? 'freund' : 'fremd'}_ort'] as String? ?? (links ? 'kammer' : 'stube'), Stift(c, links ? 2150 : 2160));
      c
        ..drawRect(f, Paint()..shader = ui.Gradient.radial(f.center, f.longestSide * 0.72, const [Color(0x00000000), Color(0x00000000), Color(0x66080406)], const [0, 0.6, 1]))
        ..restore();
      c.drawRRect(rr, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = links ? _messing : const Color(0xFF8E939C));
      _schild(c, f, s.szene.text(links ? 'freund_name' : 'fremd_name'), links);
    }
    // Der Block, auf dem der gelbe Zettel klebt.
    st.papier(Path()..addRRect(RRect.fromRectAndRadius(p.merk, const Radius.circular(0.4))), const Color(0xFFD9B94A), h: 0.5, fasern: 0);
  }

  /// Wer hier zuhört, steht auf einem kleinen Schild am Fensterrahmen.
  void _schild(Canvas c, Rect f, String name, bool links) {
    if (name.isEmpty) return;
    final tp = _text(name, p.hoch ? 1.9 : 1.7, f.width, zeilen: 1), w = tp.width / 10 + 1.6, h = tp.height / 10 + 0.5;
    final r = Rect.fromLTWH(links ? f.left + 0.8 : f.right - 0.8 - w, f.top + 0.8, w, h);
    Stift(c, 9).papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.4))), const Color(0xFFF6EFDE), h: 0.3, fasern: 0);
    c
      ..save()
      ..translate(r.left + 0.8, r.top + 0.25)
      ..scale(0.1);
    tp.paint(c, Offset.zero);
    c.restore();
    tp.dispose();
  }

  void _hinten(Canvas c, Rect f, String ort, Stift st) {
    void wand(Color a, Color b) => c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, [a, b]));
    final k = f.width / 27, o = f.topLeft;
    Offset q(double x, double y) => o + Offset(x * k, y * f.height / 27);
    switch (ort) {
      case 'boot':
        // Abends zwischen zwei Speichern, ganz still.
        wand(const Color(0xFF394A74), const Color(0xFFD98A5E));
        for (final (x, w, h, farbe) in const <(double, double, double, Color)>[(-1, 9, 21, Color(0xFF4E2F2E)), (20, 9, 23, Color(0xFF43292C))]) {
          final r = Rect.fromLTRB(q(x, 0).dx, q(0, 21 - h).dy, q(x + w, 0).dx, q(0, 21).dy);
          st.koerper(Path()..addRect(r), farbe, h: 0.2);
          for (var i = 0; i < 4; i++) {
            for (var j = 0; j < 2; j++) {
              c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(r.left + r.width * (0.3 + j * 0.4), r.top + r.height * (0.18 + i * 0.2)), width: 1.5 * k, height: 2 * k), Radius.circular(0.7 * k)), Paint()..color = i == 1 && j == 0 ? const Color(0xFFF2C76A) : const Color(0xFF241A22));
            }
          }
        }
        c.drawRect(Rect.fromLTRB(f.left, q(0, 20.6).dy, f.right, f.bottom), Paint()..color = const Color(0xFF2E3D56));
        for (var i = 0; i < 12; i++) {
          final a = q(st.z.zwischen(1, 24), st.z.zwischen(21.4, 26.4));
          c.drawLine(a, a + Offset(st.z.zwischen(1, 3) * k, 0), Paint()
            ..strokeWidth = 0.22
            ..color = const Color(0x8CE8B080));
        }
      case 'amt':
        // Ein Büro am Hafen: Rollschrank, Kalender, oben der Lautsprecher.
        wand(const Color(0xFFB9C4BA), const Color(0xFF8A9A92));
        final fenster = Rect.fromPoints(q(15.5, 3), q(25, 14));
        st.koerper(Path()..addRect(fenster.inflate(0.6)), const Color(0xFFE8E2D2), h: 0.3);
        c.drawRect(fenster, Paint()..shader = ui.Gradient.linear(fenster.topCenter, fenster.bottomCenter, const [Color(0xFF6C7FA6), Color(0xFFE6A878)]));
        st.linie(Path()..moveTo(fenster.center.dx, fenster.top)..lineTo(fenster.center.dx, fenster.bottom)..moveTo(fenster.left, fenster.center.dy)..lineTo(fenster.right, fenster.center.dy), const Color(0xFFE8E2D2), 0.5);
        for (var i = 0; i < 4; i++) {
          final r = Rect.fromPoints(q(1, 13 + i * 3.6), q(9, 16.2 + i * 3.6));
          st
            ..koerper(Path()..addRect(r), const Color(0xFF6E7F78), h: 0.3)
            ..metall(eckPfad(r.center, 2.4 * k, 0.5 * k, 0.2), const Color(0xFFC9CED2), h: 0.1);
        }
      case 'kammer':
        // Wer hier horcht, hat das Licht nicht angemacht.
        wand(const Color(0xFF4A4668), const Color(0xFF2C2A44));
        for (var i = 0; i < 3; i++) {
          st.koerper(Path()..addRect(Rect.fromPoints(q(0, 5.0 + i * 7), q(11, 6.0 + i * 7))), const Color(0xFF6B4A34), h: 0.3);
          for (var j = 0; j < 3; j++) {
            st.koerper(eckPfad(q(2 + j * 3.4, 3.6 + i * 7), 2.4 * k, 2.6 * k, 0.4), [const Color(0xFF8A5A6A), const Color(0xFF5A7A80), const Color(0xFFB08A4A)][(i + j) % 3], h: 0.2);
          }
        }
        final spalt = Path()
          ..addPolygon([q(21, 0), q(22.6, 0), q(26, 27), q(17, 27)], true);
        c.drawPath(spalt, Paint()..color = const Color(0x40FFD98A));
      default:
        wand(const Color(0xFFD9B8A0), const Color(0xFFB08A78));
        for (var i = 0; i < 12; i++) {
          final x = f.left + f.width * (i + 0.5) / 12;
          c.drawLine(Offset(x, f.top), Offset(x, f.bottom), Paint()
            ..strokeWidth = f.width / 26
            ..color = const Color(0x24FFFFFF));
        }
        final r = Rect.fromPoints(q(17, 3), q(24, 11));
        st.koerper(Path()..addRect(r.inflate(0.7)), const Color(0xFF7A4E2C), h: 0.3);
        c.drawRect(r, Paint()..color = const Color(0xFF9FC0B4));
        c.drawPath(Path()..addPolygon([r.bottomLeft, Offset(r.left + r.width * 0.4, r.top + r.height * 0.4), Offset(r.left + r.width * 0.6, r.top + r.height * 0.66), Offset(r.left + r.width * 0.75, r.top + r.height * 0.5), r.bottomRight], true), Paint()..color = const Color(0xFF6A8A78));
    }
  }

  // ------------------------------------------------------------ Die Zettel

  TextPainter _text(String t, double gross, double breit, {int zeilen = 2, String? schrift, Color farbe = _tinte}) => TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: schrift ?? MSchriftFamilie.papierLesen, fontSize: gross * 10, height: 1.12, color: farbe, fontWeight: FontWeight.w600)),
    textDirection: TextDirection.ltr,
    maxLines: zeilen,
  )..layout(maxWidth: breit * 10);

  /// Schreibt [t] so groß wie möglich in [r].
  void schreibe(Canvas c, String t, Rect r, double gross, {bool mittig = false, String? schrift}) {
    var x = gross;
    var tp = _text(t, x, r.width, schrift: schrift);
    while (x > 1 && (tp.didExceedMaxLines || tp.height / 10 > r.height)) {
      tp.dispose();
      x *= 0.94;
      tp = _text(t, x, r.width, schrift: schrift);
    }
    c
      ..save()
      ..translate(mittig ? r.center.dx - tp.width / 20 : r.left, r.center.dy - tp.height / 20)
      ..scale(0.1);
    tp.paint(c, Offset.zero);
    c.restore();
    tp.dispose();
  }

  void _einZettel(Canvas c, Doppelsatz z) {
    final h = p.hoehen[z.nr] - 0.5, r = Rect.fromLTRB(0.3, 0.1, p.liste.width - 0.4, h - 0.3), st = Stift(c, 60 + z.nr);
    st.papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.35))), const [Color(0xFFF6EFDE), Color(0xFFF1E8D3), Color(0xFFF7F1E4)][z.nr % 3], h: 0.35, fasern: 0);
    c.drawRect(Rect.fromLTRB(r.left, r.top + 0.3, r.left + 0.7, r.bottom - 0.3), Paint()..color = const Color(0xFFB9543A));
    schreibe(c, z.text, Rect.fromLTRB(r.left + 1.6, r.top, r.right - 0.9, r.bottom), _schrift);
  }

  /// [m]: die Mitte des Zettels.
  void zettel(Canvas c, int i, Offset m, {double gross = 1, double w = 0, double schatten = 0, bool leuchtet = false, double t = 0}) {
    final b = _zettel[i], g = Size(p.liste.width, p.hoehen[i] - 0.5);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w)
      ..scale(gross);
    if (schatten > 0) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(schatten, schatten * 1.4), width: g.width, height: g.height), const Radius.circular(0.4)), Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, schatten * 0.7));
    }
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), Paint()..filterQuality = FilterQuality.medium);
    if (leuchtet) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: g.width - 0.8, height: g.height - 0.4), const Radius.circular(0.4)), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = Color.fromRGBO(255, 190, 70, 0.6 + 0.4 * math.sin(t * 5)));
    }
    c.restore();
  }

  /// Der gelbe Zettel. Ein neuer klappt von oben herunter ([da] von null bis eins).
  void merke(Canvas c, String was, double da) {
    c
      ..save()
      ..translate(0, p.merk.top)
      ..scale(1, Curves.easeOutBack.transform(da).clamp(0.02, 1.2))
      ..translate(0, -p.merk.top);
    final r = Offset.zero & (p.merk.size + const Offset(1, 1));
    final b = _notizen[was] ??= rastere(r.size * dichte, (c) {
      final k = Offset.zero & p.merk.size;
      c.scale(dichte);
      Stift(c, 77).papier(Path()..addRRect(RRect.fromRectAndRadius(k, const Radius.circular(0.4))), const Color(0xFFF3D668), h: 0.5, fasern: 0);
      c.drawRect(Rect.fromLTRB(0, 0, k.right, 0.9), Paint()..color = const Color(0x24704A00));
      schreibe(c, was, Rect.fromLTRB(1.4, 0.8, k.right - 1.4, k.bottom - 0.5), p.hoch ? 3.1 : 2.6, mittig: true, schrift: MSchriftFamilie.papierHand);
    });
    c
      ..drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r.shift(p.merk.topLeft), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  // ------------------------------------------------- Mikrofon und Gedanken

  void mikrofon(Canvas c, {required bool an, required double t, required double ruft}) {
    final o = p.mikro, st = Stift(c, 11), k = p.breite / 22;
    if (an) {
      for (var i = 0; i < 3; i++) {
        final x = (t * 1.3 + i / 3) % 1;
        for (final v in const [-1.0, 1.0]) {
          c.drawArc(Rect.fromCircle(center: o - Offset(0, 5 * k), radius: (3 + 12 * x) * k), v > 0 ? -0.7 : math.pi - 0.7, 1.4, false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 0.55
            ..color = Color.fromRGBO(255, 214, 120, 0.9 * (1 - x)));
        }
      }
    }
    if (ruft > 0) c.drawCircle(o - Offset(0, 5 * k), (5.4 + 0.5 * math.sin(t * 6)) * k, Paint()..color = Color.fromRGBO(255, 210, 120, 0.28 * ruft));
    st
      ..koerper(ovalPfad(o + Offset(0, 1.2 * k), 7 * k, 1.8 * k), const Color(0xFF2B2A2E), h: 0.5)
      ..strang(Path()..moveTo(o.dx, o.dy + k)..lineTo(o.dx, o.dy - 3 * k), const Color(0xFFA8ADB4), 0.8 * k)
      ..metall(eckPfad(o - Offset(0, 5.4 * k), 4 * k, 5.4 * k, 1.8 * k), const Color(0xFFC9CED6), h: 0.5);
    for (var i = -2; i < 3; i++) {
      st.linie(Path()..moveTo(o.dx - 1.5 * k, o.dy + (-5.4 + i * 0.8) * k)..lineTo(o.dx + 1.5 * k, o.dy + (-5.4 + i * 0.8) * k), const Color(0xB33A3E48), 0.24 * k);
    }
    c.drawCircle(o - Offset(0, 1.9 * k), 0.55 * k, Paint()..color = an ? const Color(0xFFFFC04A) : const Color(0xFF5A4322));
    if (an) c.drawCircle(o - Offset(0, 1.9 * k), 1.6 * k, Paint()..color = const Color(0x66FFC04A));
  }

  void figur(Canvas c, bool links, Haltung h) => leute[links ? 0 : 1].male(c, p.figur(links) - Offset(p.breite / 2, 0), p.breite, h);

  void rahme(Canvas c, bool links, VoidCallback malt) {
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius((links ? p.freund : p.fremd).deflate(0.25), const Radius.circular(1)));
    malt();
    c.restore();
  }

  /// Das Steuerrad vor dem, der auf dem Boot sitzt, oder das Buch vor dem, der alles aufschreibt.
  void davor(Canvas c, bool links, double t) {
    final f = links ? p.freund : p.fremd, ort = s.szene.text(links ? 'freund_ort' : 'fremd_ort'), st = Stift(c, 21), k = f.width / 27;
    if (ort == 'boot') {
      final m = Offset(f.center.dx - f.width * 0.1, f.bottom + 3.4 * k), w = 0.05 * math.sin(t);
      for (var i = 0; i < 8; i++) {
        final a = Offset.fromDirection(w + i * math.pi / 4, 1);
        st.strang(Path()..moveTo(m.dx, m.dy)..lineTo(m.dx + a.dx * 8.4 * k, m.dy + a.dy * 8.4 * k), const Color(0xFF8A5A34), 0.8 * k);
      }
      st.linie(kreisPfad(m, 6 * k), const Color(0xFF9A683C), 1.3 * k);
    } else if (!links) {
      final m = Offset(f.center.dx + f.width * 0.1, f.bottom + 0.4 * k);
      st
        ..koerper(vieleck([m + Offset(-8 * k, 0), m + Offset(-7 * k, -2.6 * k), m + Offset(0, -2 * k), m + Offset(7 * k, -2.6 * k), m + Offset(8 * k, 0), m + Offset(8 * k, 3 * k), m + Offset(-8 * k, 3 * k)]), const Color(0xFFF3ECD8), h: 0.4)
        ..linie(Path()..moveTo(m.dx, m.dy - 2 * k)..lineTo(m.dx, m.dy + 3 * k), const Color(0x66503A20), 0.3);
    }
  }

  /// Die Blase mit dem, woran jemand denkt.
  void gedanke(Canvas c, bool links, String was, double da, double t, {String zeichen = ''}) {
    if (da <= 0) return;
    final r = p.gedanke(links), m = r.center, kopf = p.figur(links) + Offset((links ? 1 : -1) * p.breite * 0.2, p.breite * 0.16), st = Stift(c, 31);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(da)
      ..translate(-m.dx, -m.dy);
    final wolke = Path()..addOval(r.deflate(r.width * 0.08));
    for (var i = 0; i < 9; i++) {
      final a = i * 2 * math.pi / 9 + 0.05 * math.sin(t);
      wolke.addOval(Rect.fromCenter(center: m + Offset(math.cos(a) * r.width * 0.36, math.sin(a) * r.height * 0.34), width: r.width * 0.36, height: r.height * 0.36));
    }
    st.schatten(wolke, h: 0.4);
    c.drawPath(wolke, Paint()..color = const Color(0xFFFFFBF0));
    for (final (x, g) in const [(0.32, 0.07), (0.62, 0.045)]) {
      final o = Offset.lerp(Offset(m.dx, r.bottom), kopf, x)!;
      c.drawCircle(o, r.width * g, Paint()..color = const Color(0xFFFFFBF0));
    }
    final b = _gedanken[was] ??= rastere(Size.square(r.width * 0.66) * dichte, (c) {
      c
        ..scale(dichte * r.width * 0.66 / 12)
        ..translate(6, 6);
      _denkbild(c, was);
    });
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: m, width: r.width * 0.66, height: r.width * 0.66), Paint()..filterQuality = FilterQuality.medium);
    c.restore();
    if (zeichen.isEmpty || da < 1) return;
    // Ein Knopf am Rand der Wolke sagt, was der Gedanke wert ist.
    final o = Offset(links ? r.right - r.width * 0.1 : r.left + r.width * 0.1, r.bottom - r.height * 0.06), g = r.width * 0.2 * (1 + 0.05 * math.sin(t * 6));
    Stift(c, 32).koerper(kreisPfad(o, g), zeichen == '!' ? const Color(0xFFD9603A) : (zeichen == '?' ? const Color(0xFF7A7F92) : const Color(0xFF4E9A6A)), h: 0.4, glanz: 0.3);
    if (zeichen == 'ja') {
      Stift(c, 33).linie(Path()..moveTo(o.dx - g * 0.45, o.dy)..lineTo(o.dx - g * 0.1, o.dy + g * 0.38)..lineTo(o.dx + g * 0.5, o.dy - g * 0.4), const Color(0xFFFFFBF0), g * 0.26);
    } else {
      maleText(c, zeichen, o, g * 1.5, const Color(0xFFFFFBF0), dick: FontWeight.w800);
    }
  }

  /// Zwölf groß, die Mitte ist null. Ein paar Dinge gibt es nur im Kopf, alles andere sind Fundstücke.
  void _denkbild(Canvas c, String was) {
    final st = Stift(c, 41);
    void welle(double y, Color f) {
      final w = Path()..moveTo(-5.4, y);
      for (var i = 0; i < 4; i++) {
        w.quadraticBezierTo(-4.05 + i * 2.7, y - 1.5, -2.7 + i * 2.7, y);
      }
      st.linie(w, f, 0.9);
    }

    void boot(double x, double y, double g) => st
      ..koerper(Path()..moveTo(x - 4 * g, y)..lineTo(x + 4.4 * g, y)..lineTo(x + 3 * g, y + 2.4 * g)..lineTo(x - 3.2 * g, y + 2.4 * g)..close(), const Color(0xFF3E6F8A), h: 0.3)
      ..koerper(eckPfad(Offset(x - 0.8 * g, y - 1.4 * g), 3 * g, 2.8 * g, 0.3), const Color(0xFFF1E6CE), h: 0.2)
      ..koerper(eckPfad(Offset(x - 0.8 * g, y - 1.6 * g), 1.4 * g, 1.1 * g, 0.2), const Color(0xFF6C8FB0), h: 0);
    void pfeil(Offset a, Offset b) {
      final q = (b - a) / (b - a).distance, n = Offset(-q.dy, q.dx);
      st.linie(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..moveTo((b - q * 1.7 + n * 1.5).dx, (b - q * 1.7 + n * 1.5).dy)..lineTo(b.dx, b.dy)..lineTo((b - q * 1.7 - n * 1.5).dx, (b - q * 1.7 - n * 1.5).dy), const Color(0xFFC8583A), 0.8);
    }

    switch (was) {
      case 'flut':
        boot(-0.6, -1.4, 0.8);
        welle(2.4, const Color(0xFF4F8FB4));
        welle(4.2, const Color(0xFF3A749A));
        pfeil(const Offset(4.4, 1.4), const Offset(4.4, -5));
      case 'boot':
        boot(0, -1, 1.2);
        welle(3.4, const Color(0xFF4F8FB4));
      case 'rueckwaerts':
        boot(0.8, 0.4, 0.86);
        welle(4.2, const Color(0xFF4F8FB4));
        pfeil(const Offset(4.4, -4.4), const Offset(-4.4, -4.4));
      case 'herz':
        st.koerper(Path()..moveTo(0, 4.6)..cubicTo(-8.6, -1, -4.6, -6.6, 0, -2.6)..cubicTo(4.6, -6.6, 8.6, -1, 0, 4.6)..close(), const Color(0xFFD9707A), h: 0.4, glanz: 0.4);
      case 'sechs':
        st
          ..koerper(kreisPfad(Offset.zero, 5), const Color(0xFFF6F0E0), h: 0.4)
          ..linie(kreisPfad(Offset.zero, 5), const Color(0xFF6B4428), 0.8)
          ..linie(Path()..moveTo(0, 0)..lineTo(0, 2.9), const Color(0xFF2A2320), 0.8)
          ..linie(Path()..moveTo(0, 0)..lineTo(0, -4), const Color(0xFF2A2320), 0.5);
      case 'wolke':
        for (final (x, y, r) in const <(double, double, double)>[(-2.6, 0.6, 2.4), (0, -0.8, 3), (2.8, 0.6, 2.3)]) {
          st.koerper(kreisPfad(Offset(x, y), r), const Color(0xFFC9CEDA), h: 0);
        }
      default:
        final f = fundstuecke[was];
        if (f == null) return;
        final x = 10.6 / math.max(f.breite, f.hoehe);
        c.scale(x);
        maleFundstueck(c, was, 7);
    }
  }
}
