import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../knuell_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Worauf jemand seine Anläufe geschrieben hat.
enum Knuellpapier {
  karo(Color(0xFFFBFAF4)),
  linie(Color(0xFFF7F2DF)),
  serviette(Color(0xFFFDF6F2)),
  skizze(Color(0xFFF1E6CC)),
  tuete(Color(0xFFD9B788)),
  quittung(Color(0xFFF6F3EE));

  const Knuellpapier(this.farbe);
  final Color farbe;

  static Knuellpapier aus(String t) => values.firstWhere((a) => a.name == t, orElse: () => karo);
}

/// Wo auf dem Tisch was liegt.
class Knuellplan {
  Knuellplan(this.frei, this.g, this.spiel, double schriftgrad) {
    hoch = g.height > g.width;
    eng = frei.height < 32;
    // Quer gehalten rückt alles bis dicht unter den Auftrag, damit unten Platz für die Meldung bleibt.
    final n = spiel.blaetter.length, oben = eng ? frei.top - 3.4 : frei.top + 0.5, unten = g.height * (eng ? 0.77 : 0.8);
    final gross = 4.3 * math.min(schriftgrad, 1.35);
    if (hoch) {
      ball = math.min(4.4, frei.width / n / 2.15);
      final b = math.min(48.0, frei.width), h = math.min(b * 1.12, unten - oben - ball * 2 - 21);
      blatt = Size(math.min(b, h * 0.95), h);
      mitte = Offset(g.width / 2, oben + ball * 2 + 2.6 + h / 2);
      _brief = Offset(g.width / 2, unten - 7.4);
      klein = 0.36;
    } else {
      ball = math.min(5, (unten - oben) / 7.2);
      final h = math.min(56.0, unten - oben);
      blatt = Size(math.min(h * 1.34, g.width * 0.44), h);
      mitte = Offset(g.width * 0.47, (oben + unten) / 2);
      _brief = Offset((mitte.dx + blatt.width / 2 + frei.right) / 2 + 1, (oben + unten) / 2);
      klein = math.min(0.42, (frei.right - mitte.dx - blatt.width / 2 - 3) / breite);
    }
    schritte = [for (var i = 0; i < n; i++) if (!spiel.blaetter[i].fremd) i];
    zeilen = [for (var i = 0; i < n; i++) _setze(spiel.blaetter[i], gross)];
    // Der Brief wird größer, wenn alle Sätze da sind.
    raum = Rect.fromCenter(center: Offset(g.width / 2, (oben + unten) / 2), width: breite + 5, height: unten - oben);
    for (grad = gross; grad > 2; grad -= 0.1) {
      hoehen = [for (final i in schritte) _hoehe(spiel.blaetter[i].satz) + (eng ? 1.1 : 2.2)];
      if (hoehen.fold(0.0, (a, b) => a + b) + luecke * (hoehen.length - 1) + unterschrift + (eng ? 1.4 : 3) <= raum.height) break;
    }
  }

  final Rect frei;
  final Size g;
  final KnuellSpiel spiel;
  late final bool hoch;

  /// Ein quer gehaltenes Handy: wenig Höhe.
  late final bool eng;

  /// Halbmesser eines Knäuels, Größe und Mitte des offenen Blatts.
  late final double ball;
  late final Size blatt;
  late final Offset mitte;

  /// Alle Blätter, die einen Satz für den Brief haben.
  late final List<int> schritte;

  /// Der große Brief, und wie klein und wo er liegt, solange noch Knäuel da sind.
  late final Rect raum;
  late final Offset _brief;
  late final double klein;
  late double grad;
  late List<double> hoehen;
  double get luecke => eng ? 0.4 : 0.9;
  double get unterschrift => eng ? 3.4 : 5;

  double get breite => math.min(hoch ? 49 : 66, frei.width - 5);

  /// Je Blatt die Sätze, je Satz seine Zeilen, von der Mitte des Blatts aus. Dazu die Schriftgröße.
  late final List<({double grad, List<List<Rect>> saetze})> zeilen;

  Offset platz(int k) {
    final n = spiel.blaetter.length;
    if (hoch) return Offset(frei.left + frei.width * (k + 0.5) / n, frei.top + 0.8 + ball + (k.isEven ? 0 : 1.1));
    final jeSpalte = (n / 2).ceil(), spalte = k ~/ jeSpalte, links = math.max(frei.left, mitte.dx - blatt.width / 2 - ball * 5.6);
    return Offset(links + ball * (1.1 + spalte * 2.35), frei.top + 1 + ball + (g.height * (eng ? 0.77 : 0.8) - frei.top - ball * 2 - 2) * (k % jeSpalte + (spalte == 1 ? 0.25 : 0)) / math.max(1, jeSpalte - 0.75));
  }

  static TextStyle stil(double grad, Color f) => TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1.02, fontWeight: FontWeight.w600, color: f);

  TextPainter satz(String t, double grad, double breit, Color f) => TextPainter(
    text: TextSpan(text: t, style: stil(grad, f)),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: breit);

  double _hoehe(String t) {
    final p = satz(t, grad, breite - 5, const Color(0xFF000000)), h = p.height;
    p.dispose();
    return h;
  }

  ({double grad, List<List<Rect>> saetze}) _setze(Knuellblatt b, double gross) {
    if (b.fremd) return (grad: gross, saetze: const []);
    final breit = blatt.width - 7;
    for (var grad = gross; ; grad -= 0.12) {
      final bloecke = [for (final s in b.saetze) satz(s.text, grad, breit, const Color(0xFF000000))], summe = bloecke.fold(0.0, (a, p) => a + p.height);
      final rest = blatt.height - 6 - summe;
      if (rest < 2.4 * (bloecke.length - 1) && grad > 2.2) {
        for (final p in bloecke) {
          p.dispose();
        }
        continue;
      }
      final luft = math.min(rest / math.max(1, bloecke.length), blatt.height * 0.13);
      var y = -(summe + luft * (bloecke.length - 1)) / 2;
      final o = <List<Rect>>[];
      for (final p in bloecke) {
        o.add([for (final m in p.computeLineMetrics()) Rect.fromLTWH(-breit / 2 + m.left, y + m.baseline - m.ascent, m.width, m.height)]);
        y += p.height + luft;
        p.dispose();
      }
      return (grad: grad, saetze: o);
    }
  }

  /// Wo die Sätze im Brief liegen, je Platz die Mitte im großen Brief.
  Map<int, Offset> imBrief(List<int> folge) {
    final ganz = hoehen.fold(0.0, (a, b) => a + b) + luecke * (hoehen.length - 1) + unterschrift;
    var y = raum.center.dy - ganz / 2;
    final o = <int, Offset>{};
    for (final i in folge) {
      final h = hoehen[schritte.indexOf(i)];
      o[i] = Offset(raum.center.dx, y + h / 2);
      y += h + luecke;
    }
    return o;
  }

  /// Vom großen Brief zu dem, der am Rand liegt. [t]: null am Rand, eins groß.
  (Offset, double) brief(double t) => (Offset.lerp(_brief, raum.center, t)!, klein + (1 - klein) * t);

  Offset zu(Offset imGrossen, double t) {
    final (m, k) = brief(t);
    return m + (imGrossen - raum.center) * k;
  }

  /// Von der Szene in Blattbreiten von der Mitte.
  Offset imBlatt(Offset p) => (p - mitte) / blatt.width;
}

/// Das Netz, aus dem ein Blatt besteht: zerknüllt ein Haufen Dreiecke, glatt ein Rechteck.
class Knuellnetz {
  Knuellnetz(int samen) {
    final z = MaterialZufall(samen);
    const s = Knuellblatt.spalten, r = Knuellblatt.reihen;
    for (var j = 0; j <= r; j++) {
      for (var i = 0; i <= s; i++) {
        final innenX = i > 0 && i < s, innenY = j > 0 && j < r;
        uv.add(Offset((i + (innenX ? z.zwischen(-0.34, 0.34) : 0)) / s, (j + (innenY ? z.zwischen(-0.34, 0.34) : 0)) / r));
        weg.add(Offset(z.zwischen(-1, 1), z.zwischen(-1, 1)));
        hoehe.add(z.zwischen(-1, 1));
        final w = z.zwischen(0, math.pi * 2), h = z.zwischen(-1, 1), k = z.zwischen(0.72, 1.05), q = math.sqrt(1 - h * h) * k;
        kugel.add((math.cos(w) * q, math.sin(w) * q, h * k));
        spaeter.add(z.zwischen(0, 0.34));
      }
    }
    for (var k = 0; k < s * r; k++) {
      quer.add(z.naechste() < 0.5);
    }
  }

  final uv = <Offset>[], weg = <Offset>[], hoehe = <double>[], kugel = <(double, double, double)>[], spaeter = <double>[], quer = <bool>[];

  static const _n = Knuellblatt.spalten * Knuellblatt.reihen * 6;
  final _orte = Float32List(_n * 2), _bild = Float32List(_n * 2), _farben = Int32List(_n);
  static const _lx = -0.46, _ly = -0.6, _lz = 0.655;

  /// Alle Dreiecke um den Nullpunkt. [px]: Bildpunkte des Blattbilds.
  ui.Vertices baue(Knuellblatt b, {required Size blatt, required double ball, required Size px, double? auf}) {
    const s = Knuellblatt.spalten, r = Knuellblatt.reihen;
    final offen = auf ?? b.auf, x = List<double>.filled((s + 1) * (r + 1), 0), y = List<double>.of(x), z = List<double>.of(x), schrumpft = 1 - 0.13 * b.falte;
    for (var k = 0; k < x.length; k++) {
      final f = math.max(b.falten[k], 0.03), t = Curves.easeInOut.transform((offen * 1.34 - spaeter[k]).clamp(0.0, 1.0));
      final (kx, ky, kz) = kugel[k];
      final fx = (uv[k].dx - 0.5) * blatt.width * schrumpft + weg[k].dx * f * 2.1, fy = (uv[k].dy - 0.5) * blatt.height * schrumpft + weg[k].dy * f * 2.1;
      final dick = ball * (1 + offen * 0.9);
      x[k] = kx * dick + (fx - kx * dick) * t;
      y[k] = ky * dick + (fy - ky * dick) * t;
      z[k] = kz * ball + (hoehe[k] * f * 3.1 - kz * ball) * t;
    }
    var v = 0;
    void ecke(int k, int farbe) {
      _orte[v * 2] = x[k];
      _orte[v * 2 + 1] = y[k];
      _bild[v * 2] = uv[k].dx * px.width;
      _bild[v * 2 + 1] = uv[k].dy * px.height;
      _farben[v++] = farbe;
    }

    void dreieck(int a, int e, int d) {
      final ux = x[e] - x[a], uy = y[e] - y[a], uz = z[e] - z[a], wx = x[d] - x[a], wy = y[d] - y[a], wz = z[d] - z[a];
      var nx = uy * wz - uz * wy, ny = uz * wx - ux * wz, nz = ux * wy - uy * wx;
      final l = math.sqrt(nx * nx + ny * ny + nz * nz) + 1e-6;
      // Die Rückseite ist aus demselben Papier.
      if (nz < 0) {
        nx = -nx;
        ny = -ny;
        nz = -nz;
      }
      final hell = (0.955 + ((nx * _lx + ny * _ly + nz * _lz) / l - _lz) * 0.95).clamp(0.4, 1.0);
      final farbe = 0xFF000000 | (hell * 255).round() << 16 | ((hell * 0.985 + 0.01) * 255).round().clamp(0, 255) << 8 | ((hell * 0.95 + 0.045) * 255).round().clamp(0, 255);
      ecke(a, farbe);
      ecke(e, farbe);
      ecke(d, farbe);
    }

    for (var j = 0; j < r; j++) {
      for (var i = 0; i < s; i++) {
        final a = j * (s + 1) + i, e = a + 1, d = a + s + 1, f = d + 1;
        if (quer[j * s + i]) {
          dreieck(a, e, f);
          dreieck(a, f, d);
        } else {
          dreieck(a, e, d);
          dreieck(e, f, d);
        }
      }
    }
    return ui.Vertices.raw(ui.VertexMode.triangles, _orte, textureCoordinates: _bild, colors: _farben);
  }
}

abstract final class Knuellmaler {
  static const blei = Color(0xFF3B3D46), rot = Color(0xFFB5443A);

  // ------------------------------------------------------------------- Tisch

  static void tisch(Canvas c, Knuellplan p) {
    final g = p.g, s = Stift(c, 77);
    maleHolz(s, Path()..addRect((Offset.zero & g).inflate(1)), const Color(0xFF9A6B45), h: 0);
    // Morgensonne durch ein Fenster mit Kreuz.
    for (final (x, b) in [(0.02, 0.3), (0.4, 0.3)]) {
      for (final (y, h) in [(-0.1, 0.42), (0.38, 0.5)]) {
        Offset o(double u, double v) => Offset((u + v * 0.34) * g.width, v * g.height);
        c.drawPath(
          vieleck([o(x, y), o(x + b, y), o(x + b, y + h), o(x, y + h)]),
          Paint()
            ..color = const Color(0x2EFFC9A8)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9),
        );
      }
    }
    final alt = p.spiel.szene['stil'] == 'palazzo';
    _glas(c, p.hoch ? Offset(g.width * 0.9, g.height * 0.725) : Offset(g.width * 0.955, g.height * 0.24), 5.2);
    // Ein Radiergummi und was davon übrig ist. In alten Fällen eine Streubüchse mit Löschsand.
    final o = p.hoch ? Offset(g.width * 0.115, g.height * 0.735) : Offset(g.width * 0.93, g.height * 0.72);
    if (alt) {
      for (var i = 0; i < 150; i++) {
        s.kreis(o + Offset(s.z.zwischen(-8, 7), s.z.zwischen(-2, 8)), s.z.zwischen(0.1, 0.22), const Color(0xCCE8CF98));
      }
      final m = o + const Offset(0, 1);
      s.metall(kreisPfad(m, 3.3), const Color(0xFFC79A4B), h: 1.1);
      s.linie(kreisPfad(m, 2.75), const Color(0x88704A1A), 0.18);
      s.koerper(kreisPfad(m, 2.4), const Color(0xFFD9B266), h: 0.3);
      for (final (n, r) in [(1, 0.0), (6, 0.85), (11, 1.65)]) {
        for (var i = 0; i < n; i++) {
          s.kreis(m + Offset.fromDirection(i * math.pi * 2 / n, r), 0.17, const Color(0xFF5A3A16));
        }
      }
      return;
    }
    for (var i = 0; i < 26; i++) {
      final q = o + Offset(s.z.zwischen(-6, 6), s.z.zwischen(-4, 7));
      s.strich(q, q + Offset(s.z.zwischen(-0.6, 0.6), s.z.zwischen(-0.3, 0.3)), const Color(0xAA8D8A93), 0.28);
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.5);
    s.koerper(eckPfad(const Offset(0, 3), 5.4, 3, 0.7), const Color(0xFFE8E2DA));
    s.koerper(eckPfad(const Offset(-1.6, 3), 2.2, 3.05, 0.5), const Color(0xFF5D7FA3));
    c.restore();
  }

  /// Ein Teeglas von oben, auf seiner Untertasse.
  static void _glas(Canvas c, Offset o, double r) {
    final s = Stift(c, 5);
    s.koerper(kreisPfad(o, r), const Color(0xFFF3EEE6), h: 0.8);
    s.linie(kreisPfad(o, r * 0.84), const Color(0xFFB5443A), 0.3);
    s.linie(kreisPfad(o, r * 0.78), const Color(0x88C9973F), 0.16);
    s.koerper(kreisPfad(o, r * 0.52), const Color(0xFF9A3A17), h: 0.5);
    s.hauch(o + Offset(-r * 0.14, -r * 0.16), r * 0.32, const Color(0x88FFB066));
    s.linie(kreisPfad(o, r * 0.53), const Color(0xE6FFFFFF), 0.24);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.7);
    s.metall(eckPfad(Offset(r * 0.86, 0), r * 0.72, 0.5, 0.2), const Color(0xFFC9CCD2), h: 0.3);
    s.metall(ovalPfad(Offset(r * 0.42, 0), r * 0.3, r * 0.2), const Color(0xFFC9CCD2), h: 0.2);
    c.restore();
  }

  /// Der rote Stift. [hebt] zwischen null und eins: Er zuckt, legt sich aber wieder hin.
  static void rotstift(Canvas c, Knuellplan p, double hebt) {
    final o = p.hoch ? Offset(p.g.width * 0.86, p.g.height * 0.655) : Offset(p.mitte.dx + p.blatt.width / 2 + 5, p.g.height * 0.72), s = Stift(c, 9);
    c
      ..save()
      ..translate(o.dx, o.dy - hebt * 1.6)
      ..rotate((p.hoch ? 1.15 : 1.35) - hebt * 0.55);
    if (p.spiel.szene['stil'] == 'palazzo') {
      _gaensekiel(s, hebt);
      c.restore();
      return;
    }
    s.koerper(eckPfad(Offset.zero, 13, 1.25, 0.2), rot, h: 0.5 + hebt * 1.6, glanz: 0.3);
    c.drawPath(vieleck(const [Offset(6.5, -0.62), Offset(8.7, 0), Offset(6.5, 0.62)]), Paint()..color = const Color(0xFFE2C196));
    c.drawPath(vieleck(const [Offset(7.9, -0.24), Offset(8.8, 0), Offset(7.9, 0.24)]), Paint()..color = const Color(0xFF8E2A22));
    s.strich(const Offset(-6.3, -0.25), const Offset(6.3, -0.25), const Color(0x66FFFFFF), 0.18);
    c.restore();
  }

  /// Ein Gänsekiel mit violetter Spitze, statt des roten Stifts.
  static void _gaensekiel(Stift s, double hebt) {
    final fahne = Path()
      ..moveTo(-8.6, -0.5)
      ..quadraticBezierTo(-6, -2.5, -1, -1.6)
      ..quadraticBezierTo(1.6, -1.1, 2.6, -0.2)
      ..quadraticBezierTo(0.6, 1.2, -2.4, 1.5)
      ..quadraticBezierTo(-6.6, 1.9, -8.6, -0.5)
      ..close();
    s.koerper(fahne, const Color(0xFFF2EDE2), h: 0.4 + hebt * 1.6);
    for (var i = 0; i < 13; i++) {
      final x = -7.4 + i * 0.72;
      s.strich(Offset(x, -0.12), Offset(x - 0.9, -1.15), const Color(0x44857A66), 0.12);
      s.strich(Offset(x, -0.12), Offset(x - 0.9, 0.95), const Color(0x44857A66), 0.12);
    }
    s.strich(const Offset(-8.4, -0.45), const Offset(7.4, 0.1), const Color(0xFFD9C79C), 0.42);
    s.strich(const Offset(-8.2, -0.5), const Offset(7.2, 0), const Color(0x99FFFFFF), 0.12);
    s.c.drawPath(vieleck(const [Offset(6.8, -0.24), Offset(8.7, 0.16), Offset(6.8, 0.36)]), Paint()..color = const Color(0xFF4A2A6E));
  }

  // ------------------------------------------------------------------ Papier

  static void _grund(Canvas c, Rect r, Knuellpapier art, int samen) {
    final s = Stift(c, samen);
    c
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..color = art.farbe);
    switch (art) {
      case Knuellpapier.karo:
        for (var x = r.left; x < r.right; x += 2) {
          s.strich(Offset(x, r.top), Offset(x, r.bottom), const Color(0x4A7FA0C6), 0.09);
        }
        for (var y = r.top; y < r.bottom; y += 2) {
          s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x4A7FA0C6), 0.09);
        }
      case Knuellpapier.linie:
        for (var y = r.top + 4; y < r.bottom; y += 3.4) {
          s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x556C86B4), 0.11);
        }
        s.strich(Offset(r.left + 2.6, r.top), Offset(r.left + 2.6, r.bottom), const Color(0x77C25C54), 0.13);
      case Knuellpapier.serviette:
        for (final (k, w) in [(1.0, 0.5), (1.9, 0.14)]) {
          s.linie(Path()..addRect(r.deflate(k)), const Color(0x99B5443A), w);
        }
        for (var i = 0; i < 260; i++) {
          s.kreis(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom)), 0.09, const Color(0x33A89A92));
        }
        for (final e in [r.topRight + const Offset(-4.2, 4.2), r.bottomLeft + const Offset(4.2, -4.2)]) {
          for (var i = 0; i < 5; i++) {
            s.kreis(e + Offset.fromDirection(i * math.pi * 0.4, 0.8), 0.62, const Color(0x77C97064));
          }
          s.kreis(e, 0.42, const Color(0xAAE0B050));
        }
      case Knuellpapier.skizze:
        s.koernung(Path()..addRect(r), 500, const Color(0x40FFFFFF), const Color(0x2A6A5030));
        // Eine Ecke hat jemand schon einmal gebraucht.
        for (var i = 0; i < 16; i++) {
          final a = Offset(r.right - 9 + i * 0.55, r.top + 1.2);
          s.strich(a, a + Offset(-3.4 + i * 0.05, 4.4 - i * 0.16), const Color(0x445A5A62), 0.16);
        }
      case Knuellpapier.tuete:
        for (var x = r.left; x < r.right; x += 0.8) {
          s.strich(Offset(x, r.top), Offset(x, r.bottom), const Color(0x147A4F20), 0.2);
        }
        for (final (o, k) in [(Offset(r.right - 7, r.bottom - 6), 5.2), (Offset(r.left + 6, r.top + 5), 2.6)]) {
          c.drawPath(s.klecks(o, k, k * 0.8), Paint()..color = const Color(0x40704A1A));
        }
      case Knuellpapier.quittung:
        s.schrift(Rect.fromLTWH(r.left + 3, r.top + 1.2, r.width - 6, 2.4), 2, const Color(0x558A8AA0), gedruckt: true);
        s.strich(Offset(r.left, r.top + 4.3), Offset(r.right, r.top + 4.3), const Color(0x558A8AA0), 0.12);
    }
    c.restore();
  }

  /// Das Blatt [i], glatt, um den Nullpunkt: daraus wird das Bild für [Knuellnetz].
  static void seite(Canvas c, Knuellplan p, int i) {
    final b = p.spiel.blaetter[i], r = Rect.fromCenter(center: Offset.zero, width: p.blatt.width, height: p.blatt.height), art = Knuellpapier.aus(b.papier);
    _grund(c, r, art, 200 + i);
    if (b.fremd) return _drache(c, r);
    final z = p.zeilen[i];
    for (final (k, s) in b.saetze.indexed) {
      final t = p.satz(s.text, z.grad, p.blatt.width - 7, blei);
      t.paint(c, Offset(-(p.blatt.width - 7) / 2, z.saetze[k].first.top));
      t.dispose();
    }
  }

  /// Ein Drache mit Brille und Block, der auf einer Schatulle sitzt. Mit Bleistift, sehr ähnlich.
  static void _drache(Canvas c, Rect r) {
    final s = Stift(c, 31), k = math.min(r.width / 44, r.height / 42);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy + 1.5 * k)
      ..scale(k);
    void l(Path p, [double b = 0.42]) => s.linie(p, blei, b);
    // Die Schatulle.
    l(Path()..addRRect(RRect.fromLTRBR(-11, 9, 11, 17.5, const Radius.circular(0.8))));
    l(Path()
      ..moveTo(-11, 12)
      ..lineTo(11, 12));
    l(eckPfad(const Offset(0, 12.6), 2.2, 2.6, 0.5));
    for (var x = -9.5; x < 10; x += 2.4) {
      if (x.abs() > 1.6) l(kreisPfad(Offset(x, 14.8), 0.7), 0.24);
    }
    // Der Bauch, breit und beleidigt.
    l(Path()
      ..moveTo(-9, 9)
      ..cubicTo(-12.5, 1, -8, -6, -4, -7.4)
      ..moveTo(9, 9)
      ..cubicTo(12.5, 1, 8, -6, 4, -7.4));
    for (var y = -3.0; y < 8; y += 2.7) {
      l(Path()
        ..moveTo(-3.6, y)
        ..quadraticBezierTo(0, y + 1.3, 3.6, y), 0.26);
    }
    // Kopf mit langer Schnauze, Hörnern und Brille.
    l(Path()
      ..moveTo(-4, -7.4)
      ..cubicTo(-7.6, -10, -6.6, -17, 0, -17.2)
      ..cubicTo(6.6, -17, 7.6, -10, 4, -7.4)
      ..quadraticBezierTo(0, -5.6, -4, -7.4));
    for (final x in [-1.0, 1.0]) {
      l(Path()
        ..moveTo(x * 3.6, -16.4)
        ..quadraticBezierTo(x * 4.4, -20, x * 7, -20.6)
        ..quadraticBezierTo(x * 6.6, -17.4, x * 5.4, -14.8));
      l(kreisPfad(Offset(x * 2.5, -12.6), 1.9), 0.46);
      s.kreis(Offset(x * 2.3, -12.2), 0.5, blei);
      // Die Augenbrauen sind sehr gut getroffen.
      s.strich(Offset(x * 4.8, -15.6), Offset(x * 1, -14.7), blei, 0.8);
      s.kreis(Offset(x * 1.1, -9.1), 0.3, blei);
      // Flügel.
      l(Path()
        ..moveTo(x * 9.4, 0)
        ..cubicTo(x * 14, -9, x * 18, -9, x * 19.6, -11)
        ..quadraticBezierTo(x * 20, -5, x * 17.4, -3.2)
        ..quadraticBezierTo(x * 17.8, 0, x * 14.4, 0.8)
        ..quadraticBezierTo(x * 14, 3.4, x * 10.6, 4));
    }
    l(Path()
      ..moveTo(-0.7, -12.6)
      ..quadraticBezierTo(0, -13.3, 0.7, -12.6));
    l(Path()
      ..moveTo(-2.4, -7.6)
      ..quadraticBezierTo(0, -8.8, 2.4, -7.6), 0.34);
    // Der Schwanz hält einen Kerzenständer.
    l(Path()
      ..moveTo(10, 8)
      ..cubicTo(15, 9, 19, 6, 17.4, 11)
      ..cubicTo(16.6, 13.4, 14.4, 13, 14.6, 15));
    l(Path()
      ..moveTo(12.6, 17.4)
      ..lineTo(17.4, 17.4)
      ..moveTo(15, 17.4)
      ..lineTo(15, 9.6)
      ..moveTo(13.4, 9.6)
      ..lineTo(16.6, 9.6)
      ..moveTo(15, 9.6)
      ..lineTo(15, 6.8));
    // Brummen.
    for (final (x, y) in [(-10.5, -14.0), (-12.4, -16.4)]) {
      l(Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x - 1.2, y - 1, x - 2.2, y)
        ..quadraticBezierTo(x - 3.2, y + 1, x - 4.4, y), 0.3);
    }
    c.restore();
  }

  /// Der Schatten eines Blatts, so weit es offen ist.
  static void schatten(Canvas c, Knuellplan p, Knuellblatt b, double auf, {double hebt = 0}) {
    final t = Curves.easeInOut.transform(auf.clamp(0.0, 1.0)), k = 1 - 0.13 * b.falte, w = p.ball * 1.9 + (p.blatt.width * k - p.ball * 1.9) * t, h = p.ball * 1.8 + (p.blatt.height * k - p.ball * 1.8) * t;
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0.7 + hebt, 1 + hebt * 1.4 + 0.5 * b.falte), width: w, height: h), Radius.circular(p.ball * (1 - t) + 0.6)),
      Paint()
        ..color = const Color(0x6A1A0E08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.7 + 0.9 * b.falte + hebt),
    );
  }

  /// Klebeband, wo es gerissen ist.
  static void band(Canvas c, Knuellplan p, int blatt, int k) {
    final z = MaterialZufall(blatt * 17 + k * 5 + 3), links = k.isEven, w = p.blatt.width, h = p.blatt.height;
    c
      ..save()
      ..translate((links ? -1 : 1) * (w / 2 - 2.2), z.zwischen(-h * 0.38, h * 0.38))
      ..rotate(z.zwischen(-0.5, 0.5));
    final f = Path()..addPolygon([for (var i = 0; i <= 6; i++) Offset(-4.2, -1.1 + i * 2.2 / 6) + Offset(i.isEven ? 0.25 : -0.1, 0), for (var i = 6; i >= 0; i--) Offset(4.2, -1.1 + i * 2.2 / 6) + Offset(i.isEven ? -0.25 : 0.1, 0)], true);
    c
      ..drawPath(f, Paint()..color = const Color(0x8CE9DDA0))
      ..drawPath(
        f,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.1
          ..color = const Color(0x66907A30),
      );
    c.restore();
  }

  /// Ein durchgestrichener Satz. [t]: wie weit der Bleistift schon ist.
  static void strich(Canvas c, List<Rect> zeilen, double t) {
    for (final (i, r) in zeilen.indexed) {
      final e = (t * zeilen.length - i).clamp(0.0, 1.0);
      if (e <= 0) return;
      final w = Path()..moveTo(r.left - 0.8, r.center.dy + 0.5);
      for (var x = 1; x <= 12; x++) {
        final u = x / 12;
        if (u > e) break;
        w.lineTo(r.left - 0.8 + (r.width + 1.6) * u, r.center.dy + 0.5 + math.sin(u * 9 + i * 2) * 0.34);
      }
      Stift(c, 1).linie(w, const Color(0xE63B3D46), 0.5);
    }
  }

  // ------------------------------------------------------------------- Brief

  /// Ein ausgerissener Satz, um den Nullpunkt.
  static void streifen(Canvas c, Knuellplan p, int blatt) {
    final k = p.schritte.indexOf(blatt), b = p.breite, h = p.hoehen[k], s = Stift(c, 60 + blatt), art = Knuellpapier.aus(p.spiel.blaetter[blatt].papier);
    final o = <Offset>[
      for (var i = 0; i <= 40; i++) Offset(-b / 2 + b * i / 40, -h / 2 + s.z.zwischen(-0.28, 0.28)),
      for (var i = 40; i >= 0; i--) Offset(-b / 2 + b * i / 40, h / 2 + s.z.zwischen(-0.28, 0.28)),
    ];
    final f = vieleck(o);
    s.schatten(f, h: 0.45, staerke: 0.4);
    c
      ..save()
      ..clipPath(f);
    _grund(c, Rect.fromCenter(center: Offset.zero, width: b + 1, height: h + 1), art, 90 + blatt);
    // Ein paar Knicke bleiben.
    for (var i = 0; i < 7; i++) {
      final x = s.z.zwischen(-b / 2, b / 2), q = Offset(x, -h / 2 - 1), e = Offset(x + s.z.zwischen(-9, 9), h / 2 + 1);
      s
        ..strich(q, e, const Color(0x24503A2A), 0.2)
        ..strich(q + const Offset(0.22, 0), e + const Offset(0.22, 0), const Color(0x66FFFFFF), 0.16);
    }
    c.restore();
    s.linie(f, const Color(0x99FFFFFF), 0.22);
    final t = p.satz(p.spiel.blaetter[blatt].satz, p.grad, b - 5, blei);
    t.paint(c, Offset(-(b - 5) / 2, -t.height / 2));
    t.dispose();
  }

  /// Der Bogen, auf den die Sätze geklebt werden, um den Nullpunkt.
  static void bogen(Canvas c, Knuellplan p) => Stift(c, 12).papier(eckPfad(Offset.zero, p.raum.width, p.raum.height, 0.4), const Color(0xFFFFFDF6), h: 0.8, fasern: 90);

  /// Die Unterschrift mit einem Schnörkel darunter. [t]: wie weit sie ist.
  static void unterschrift(Canvas c, Knuellplan p, String name, double t) {
    if (name.isEmpty || t <= 0) return;
    final w = p.satz(name, p.eng ? 4.2 : 5.4, 40, const Color(0xFF2B4A7C)), o = Offset(p.breite / 2 - w.width - 6, p.raum.height / 2 - w.height - 0.6);
    c
      ..save()
      ..clipRect(Rect.fromLTWH(o.dx - 1, o.dy - 1, (w.width + 6) * t, w.height + 3));
    w.paint(c, o);
    Stift(c, 1).linie(
      Path()
        ..moveTo(o.dx + w.width + 0.3, o.dy + w.height * 0.74)
        ..cubicTo(o.dx + w.width + 4.6, o.dy + w.height * 0.6, o.dx + w.width + 2, o.dy + w.height * 1.02, o.dx + w.width * 0.2, o.dy + w.height * 0.95),
      const Color(0xFF2B4A7C),
      0.3,
    );
    c.restore();
    w.dispose();
  }

  /// Pfeile von der Mitte zum Rand, einmal gezogen, einmal gestrichen.
  static void pfeile(Canvas c, double r, double t, double a) {
    if (a <= 0) return;
    final u = t % 1.6 / 1.6, s = Stift(c, 1);
    for (var i = 0; i < 4; i++) {
      final w = math.pi / 4 + i * math.pi / 2, d = r * (0.45 + 0.55 * Curves.easeOut.transform(u)), o = Offset.fromDirection(w, d), f = Color.fromRGBO(196, 92, 60, a * math.sin(u * math.pi));
      s
        ..strich(Offset.fromDirection(w, d - r * 0.3), o, f, 0.55)
        ..strich(o, o + Offset.fromDirection(w + 2.5, 1.7), f, 0.55)
        ..strich(o, o + Offset.fromDirection(w - 2.5, 1.7), f, 0.55);
    }
  }
}
