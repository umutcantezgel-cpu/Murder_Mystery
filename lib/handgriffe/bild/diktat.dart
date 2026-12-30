import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../diktat_spiel.dart';
import 'geraet.dart' show maleHolz, messing;
import 'mime.dart';
import 'souffleur.dart' show lauscht;
import 'stift.dart';

/// Wo was ist: oben, wer schreibt, darunter oder daneben das große Blatt, und unten, was man sagen kann.
class Diktatplan {
  Diktatplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6;
      buehne = Rect.fromLTRB(0, 0, g.width, frei.top + frei.height * (schmal ? 0.3 : 0.32));
      blatt = Rect.fromLTRB(1.6, buehne.bottom + 1.2, g.width - 1.6, frei.top + frei.height * (schmal ? 0.755 : 0.76));
      unten = Rect.fromLTRB(1.6, blatt.bottom + 1.4, g.width - 1.6, math.min(frei.top + frei.height * 0.95, g.height - (schmal ? 22.5 : 15)));
    } else {
      final w = g.width * teil(g);
      buehne = Rect.fromLTRB(0, 0, w, g.height * 0.54);
      unten = Rect.fromLTRB(2, buehne.bottom + 1.6, w - 2, g.height * 0.86);
      blatt = Rect.fromLTRB(w + 2, math.max(frei.top - 3.4, 7.2), g.width - 2.5, g.height - (g.width > g.height * 1.9 ? 11.5 : 8.5));
    }
    spalten = zahl > 6 ? 4 : 3;
    zeilen = (zahl / spalten).ceil();
    feld = Size(unten.width / spalten, math.min(unten.height / zeilen, g.width > g.height * 1.9 ? 7 : 9));
    final oben = math.min(frei.top - (hoch ? 2 : 3), buehne.bottom * 0.4);
    breite = math.min((buehne.bottom - oben) / 1.02, buehne.width / 1.5);
    ecke = Offset(buehne.center.dx - breite / 2, buehne.bottom - breite * 0.99);
    kopf = math.min(5.4, blatt.height * 0.13);
  }

  /// Liegt das Blatt daneben, bekommt die linke Seite diesen Teil der Breite.
  static double teil(Size g) => 0.44;

  final Size g;
  final int zahl;
  late final bool hoch;
  late final Rect buehne, blatt, unten;
  late final int spalten, zeilen;
  late final Size feld;

  /// Die Figur: so breit ist ihr Bild, und da liegt seine Ecke.
  late final double breite, kopf;
  late final Offset ecke;

  Size get karte => Size(feld.width - 1.2, feld.height - 1.1);
  Offset platz(int i) => Offset(unten.left + (i % spalten + 0.5) * feld.width, unten.top + (i ~/ spalten + 0.5) * feld.height);
  double get tisch => buehne.bottom - breite * 0.17;
}

/// Alles, was auf dem Blatt steht: jeder Satz auf seinen Zeilen, und wo darin welches Wort steht.
class Diktatschrift {
  Diktatschrift(this.saetze, Diktatplan p) : _rand = p.blatt.right - 1 {
    final w = p.blatt.width - 4.4, h = p.blatt.height - p.kopf - 1.6;
    for (grad = 3.5; ; grad -= 0.08) {
      zeilen = [for (final s in saetze) _maler(s.gehoert, grad, _blei)..layout(maxWidth: w)];
      if (grad < 1.5 || zeilen.fold(0.0, (a, t) => a + t.height) + grad * 0.24 * saetze.length <= h) break;
      weg();
    }
    var y = p.blatt.top + p.kopf + 1;
    orte = [
      for (final t in zeilen)
        () {
          final o = Offset(p.blatt.left + 2.2, y);
          y += t.height + grad * 0.24;
          return o;
        }(),
    ];
    worte = [
      for (final (i, s) in saetze.indexed)
        () {
          var n = 0;
          return [
            for (final x in s.worte)
              () {
                final b = zeilen[i].getBoxesForSelection(TextSelection(baseOffset: n, extentOffset: n + x.length));
                n += x.length + 1;
                return b.isEmpty ? orte[i] & Size.zero : b.first.toRect().shift(orte[i]);
              }(),
          ];
        }(),
    ];
  }

  static const _blei = Color(0xFF3D4150);

  final List<Diktatsatz> saetze;
  final double _rand;
  late double grad;
  late List<TextPainter> zeilen;
  late final List<Offset> orte;
  late final List<List<Rect>> worte;

  static TextPainter _maler(String t, double grad, Color f) => TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1.2, fontWeight: FontWeight.w600, color: f)), textDirection: TextDirection.ltr);

  void weg() {
    for (final t in zeilen) {
      t.dispose();
    }
  }

  /// Welches Wort bei [p] steht: Satz und Wort.
  (int, int)? bei(Offset p, int bis) {
    (int, int)? da;
    var nah = 1.6;
    for (var i = 0; i < math.min(bis, worte.length); i++) {
      for (final (k, r) in worte[i].indexed) {
        final d = math.max(math.max(r.left - p.dx, p.dx - r.right), math.max(r.top - p.dy, p.dy - r.bottom));
        if (d < nah) {
          nah = d;
          da = (i, k);
        }
      }
    }
    return da;
  }

  /// Wo der Stift steht, wenn von Satz [i] so viele Zeichen geschrieben sind.
  Offset spitze(int i, double zeichen) {
    final n = zeichen.floor().clamp(0, saetze[i].zeichen), b = n == 0 ? const <TextBox>[] : zeilen[i].getBoxesForSelection(TextSelection(baseOffset: n - 1, extentOffset: n));
    if (b.isEmpty) return orte[i] + Offset(0, grad * 0.92);
    final r = b.first.toRect();
    return orte[i] + Offset(r.right, r.top + grad * 0.92);
  }

  /// Satz [i], so weit er geschrieben ist. [verbessert]: Das falsche Wort ist durchgestrichen, und das richtige steht daneben, wenn der Satz
  /// damit zu Ende ist, sonst darüber oder darunter, je nachdem, wo zwischen den Sätzen Luft ist.
  void male(Canvas c, int i, double zeichen, {bool verbessert = false, double glimmt = 0}) {
    final s = saetze[i], t = zeilen[i], o = orte[i], n = zeichen.floor().clamp(0, s.zeichen);
    if (n == 0) return;
    if (glimmt > 0 && s.falsch != null) {
      c.drawRRect(RRect.fromRectAndRadius(worte[i][s.falsch!].inflate(0.4), const Radius.circular(0.8)), Paint()..color = Color.fromRGBO(110, 200, 130, 0.5 * glimmt));
    }
    if (n >= s.zeichen) {
      t.paint(c, o);
    } else {
      final p = Path();
      for (final b in t.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: n))) {
        p.addRect(b.toRect().inflate(0.12));
      }
      c
        ..save()
        ..clipPath(p.shift(o));
      t.paint(c, o);
      c.restore();
    }
    if (verbessert) {
      final r = worte[i][s.falsch!], m = r.center + Offset(0, grad * 0.06), f = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.32
        ..color = _blei;
      c.drawPath(
        Path()
          ..moveTo(r.left - 0.3, m.dy + 0.3)
          ..quadraticBezierTo(m.dx - r.width * 0.2, m.dy - 0.7, m.dx, m.dy + 0.1)
          ..quadraticBezierTo(m.dx + r.width * 0.25, m.dy + 0.7, r.right + 0.4, m.dy - 0.4),
        f,
      );
      final amEnde = s.falsch == s.worte.length - 1, w = _maler(amEnde ? s.richtig : s.richtig.replaceAll(RegExp(r'[.,]$'), ''), grad * 0.9, const Color(0xFF24408E))..layout();
      final unter = r.top - o.dy > grad * 0.6 && t.height - (r.bottom - o.dy) < grad * 0.6;
      c
        ..save()
        ..translate(math.max(r.center.dx, o.dx + w.width / 2), unter ? r.bottom + grad * 0.12 : r.top - grad * 0.06);
      if (amEnde && r.right + w.width + grad * 0.5 < _rand) {
        c
          ..restore()
          ..save()
          ..translate(r.right + grad * 0.5 + w.width / 2, r.center.dy);
      }
      c
        ..rotate(-0.04)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w.width + 0.6, height: grad * 0.76), const Radius.circular(0.5)), Paint()..color = const Color(0xE6F6F0DF));
      w
        ..paint(c, Offset(-w.width / 2, -w.height / 2))
        ..dispose();
      c.restore();
    }
  }
}

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Er sieht auf sein Blatt und spricht jedes Wort lautlos mit.
Haltung schreibt(Mime m, double t) => ruhe(m, t)
  ..lid = 0
  ..kopfweg = Offset(0.6 * _s(t, 0.7), 2.6)
  ..nick = 0.8
  ..mund = 0.16 + 0.16 * _s(t, 2.6)
  ..b = Offset(63 + 1.6 * _s(t, 0.5), m.masse.schulterY + 27 + 0.5 * _s(t, 3.1))
  ..hb = Hand.spitz.mit(w: -0.5, d: -1)
  ..miene = 'runter';

/// Eine Handfläche: langsam.
Haltung winktAb(Mime m, double t) => ruhe(m, t)
  ..lid = 0
  ..kopf = 0.05 * _s(t, 1.6)
  ..b = Offset(83, m.masse.schulterY + 3 + 1.8 * _s(t, 2.2).abs())
  ..hb = Hand.offen.mit(w: 0.12, d: -1, spreiz: 0.7)
  ..eb = const Offset(0.9, 0.6)
  ..miene = 'schief';

/// Er liest vor, was er geschrieben hat, mit dem Finger auf der Zeile.
Haltung liest(Mime m, double t) => ruhe(m, t)
  ..lid = 0
  ..kopfweg = Offset(2.2 * _s(t, 0.22), 2.2)
  ..nick = 0.6
  ..mund = (0.45 + 0.45 * _s(t, 3.1)) * (0.6 + 0.4 * _s(t, 0.8))
  ..b = Offset(60 + 7 * _s(t, 0.22), m.masse.schulterY + 27)
  ..hb = Hand.zeigt.mit(w: -0.5, d: -1)
  ..miene = 'runter';

/// Der Stift schwebt, der Blick auch: Kommt da noch etwas?
Haltung fragtSich(Mime m, double t) => ruhe(m, t)
  ..lid = t % 1.7 > 1.55 ? 1 : 0
  ..kopf = -0.06
  ..b = Offset(70, m.masse.schulterY + 20)
  ..hb = Hand.spitz.mit(w: -0.2, d: -1)
  ..miene = 'hoch';

Haltung zufrieden(Mime m, double t) => ruhe(m, t)
  ..a = Offset(41, m.masse.schulterY + 25)
  ..ha = Hand.flach.mit(w: 1.3)
  ..b = Offset(59, m.masse.schulterY + 25)
  ..nick = 0.5 * _s(t, 0.4).abs()
  ..miene = 'froh';

Haltung diktatHoert(Mime m, double t) => lauscht(m, t);

abstract final class Diktatmaler {
  static const _stein = Color(0xFF6B645C);

  /// Das Gewölbe am Morgen danach, der Tisch, und darunter das Blatt.
  static void raum(Canvas c, Diktatplan p, String kopf, {String ort = ''}) {
    final s = Stift(c, 511), b = p.buehne;
    maleHolz(s, Path()..addRect(Offset.zero & p.g), const Color(0xFF3B2A20), h: 0);
    c
      ..save()
      ..clipRect(b);
    ort == 'pforte' ? _pforte(c, s, p) : _gewoelbe(c, s, p);
    c.restore();

    // Das Blatt, so groß wie ein Fensterflügel.
    final r = p.blatt;
    s.papier(eckPfad(r.center, r.width, r.height, 0.4), const Color(0xFFF6F0DF), h: 1);
    final t = TextPainter(text: TextSpan(text: kopf, style: TextStyle(fontFamily: MSchriftFamilie.papierMaschine, fontSize: math.min(2.7, p.kopf * 0.56), color: const Color(0xFF4A453E))), textDirection: TextDirection.ltr)..layout();
    t
      ..paint(c, Offset(r.left + 2.2, r.top + p.kopf * 0.56 - t.height / 2))
      ..dispose();
    s.strich(Offset(r.left + 2, r.top + p.kopf), Offset(r.right - 2, r.top + p.kopf), const Color(0x774A453E), 0.18);
  }

  /// Ein Pförtnerhaus im Winter: grüne Täfelung, Schlüsselbrett, ein Fenster mit Schnee, ein Kurbeltelefon an der Wand.
  static void _pforte(Canvas c, Stift s, Diktatplan p) {
    final b = p.buehne, k = p.breite / 30, sockel = b.bottom - p.breite * 0.5;
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, const [Color(0xFF7D7A66), Color(0xFF9A9479)]));
    for (var x = b.left - 1; x < b.right; x += 5.4 * k) {
      s.koerper(Path()..addRect(Rect.fromLTRB(x + 0.1, sockel, x + 5.4 * k - 0.1, b.bottom)), const Color(0xFF4C5F53), h: 0.2, tief: 0.3);
    }
    s.koerper(Path()..addRect(Rect.fromLTRB(b.left - 1, sockel - 1.1 * k, b.right + 1, sockel + 0.3 * k)), const Color(0xFF3D4E45), h: 0.5);
    // Rechts das Fenster. Draußen ist es Winter, und auf dem Sims liegt Schnee.
    final f = Offset(b.right - b.width * 0.15, b.top + b.height * 0.47), fb = p.breite * 0.34, fh = p.breite * 0.5;
    final scheibe = Rect.fromCenter(center: f, width: fb, height: fh);
    s.koerper(Path()..addRect(scheibe.inflate(1.3 * k)), const Color(0xFFD8D0BC), h: 0.6);
    c
      ..drawRect(scheibe, Paint()..shader = ui.Gradient.linear(scheibe.topCenter, scheibe.bottomCenter, const [Color(0xFF8FA6BC), Color(0xFFE6EBEE)]))
      ..save()
      ..clipRect(scheibe);
    final z = MaterialZufall(513), flocke = Paint()..color = const Color(0xCCFFFFFF);
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(z.zwischen(scheibe.left, scheibe.right), z.zwischen(scheibe.top, scheibe.bottom)), z.zwischen(0.12, 0.34) * k, flocke);
    }
    c
      ..drawPath(ovalPfad(Offset(f.dx - 2 * k, scheibe.bottom + 0.4 * k), fb * 1.1, 4.4 * k), Paint()..color = const Color(0xFFF4F7F8))
      ..drawPath(ovalPfad(Offset(f.dx + 4 * k, scheibe.bottom + 0.6 * k), fb * 0.8, 3.2 * k), Paint()..color = const Color(0xFFFFFFFF))
      ..restore();
    s
      ..strich(scheibe.topCenter, scheibe.bottomCenter, const Color(0xFFD8D0BC), 0.8 * k)
      ..strich(scheibe.centerLeft, scheibe.centerRight, const Color(0xFFD8D0BC), 0.8 * k)
      ..koerper(Path()..addRect(Rect.fromCenter(center: scheibe.bottomCenter + Offset(0, 1.7 * k), width: fb + 5 * k, height: 1.3 * k)), const Color(0xFFD8D0BC), h: 0.6)
      ..hauch(f, fh * 1.4, const Color(0x44DCE8F2));
    // Links das Telefon mit der Kurbel und darüber das Schlüsselbrett. Ein Haken ist leer.
    final t = Offset(b.left + b.width * 0.14, sockel - 5.4 * k);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: t, width: 6 * k, height: 9 * k), Radius.circular(0.6 * k))), const Color(0xFF6E4426), h: 0.6)
      ..koerper(kreisPfad(t + Offset(-1.3 * k, -3 * k), 1.1 * k), messing, h: 0.2)
      ..koerper(kreisPfad(t + Offset(1.3 * k, -3 * k), 1.1 * k), messing, h: 0.2)
      ..koerper(vieleck([t + Offset(-0.7 * k, -0.4 * k), t + Offset(0.7 * k, -0.4 * k), t + Offset(1.3 * k, 1.6 * k), t + Offset(-1.3 * k, 1.6 * k)]), const Color(0xFF23201E), h: 0.5)
      ..koerper(ovalPfad(t + Offset(0, 1.6 * k), 2.8 * k, 1.2 * k), const Color(0xFF34302D), h: 0.3)
      ..strich(t + Offset(3 * k, 0), t + Offset(4.4 * k, 0), const Color(0xFF9A8A5C), 0.5 * k)
      ..strich(t + Offset(4.4 * k, 0), t + Offset(4.4 * k, 2 * k), const Color(0xFF9A8A5C), 0.5 * k)
      ..koerper(kreisPfad(t + Offset(4.4 * k, 2.2 * k), 0.6 * k), const Color(0xFF23201E), h: 0.2)
      ..strich(t + Offset(-3 * k, -1.4 * k), t + Offset(-4 * k, -1.4 * k), const Color(0xFF9A8A5C), 0.4 * k)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: t + Offset(-4.2 * k, 0.8 * k), width: 1.2 * k, height: 4.6 * k), Radius.circular(0.6 * k))), const Color(0xFF23201E), h: 0.4);
    final brett = t + Offset(1 * k, -8.6 * k);
    s.koerper(Path()..addRect(Rect.fromCenter(center: brett, width: 11 * k, height: 1.6 * k)), const Color(0xFF7A5637), h: 0.4);
    for (var i = 0; i < 5; i++) {
      final o = brett + Offset((i - 2) * 2 * k, 0.2 * k);
      s.koerper(kreisPfad(o, 0.25 * k), messing, h: 0.1);
      if (i == 3) continue;
      s
        ..linie(kreisPfad(o + Offset(0, 0.9 * k), 0.6 * k), const Color(0xFFB9B2A2), 0.25 * k)
        ..strich(o + Offset(0, 1.5 * k), o + Offset(0, 3.2 * k), const Color(0xFFB9B2A2), 0.3 * k)
        ..strich(o + Offset(0, 3 * k), o + Offset(0.7 * k, 3 * k), const Color(0xFFB9B2A2), 0.35 * k);
    }
    c.drawRect(b, Paint()..shader = ui.Gradient.radial(f, b.width, const [Color(0x00000000), Color(0x66101410)]));
  }

  static void _gewoelbe(Canvas c, Stift s, Diktatplan p) {
    final z = MaterialZufall(512), b = p.buehne;
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, const [Color(0xFF3A3531), Color(0xFF57504A)]));
    // Quader, keiner wie der andere.
    final h = p.breite * 0.13;
    for (var y = b.top - 1, r = 0; y < b.bottom; y += h, r++) {
      for (var x = b.left - z.zwischen(0, h * 2); x < b.right;) {
        final w = h * z.zwischen(1.4, 2.6);
        s.koerper(Path()..addRRect(RRect.fromLTRBR(x + 0.2, y + 0.2, x + w - 0.2, y + h - 0.2, const Radius.circular(0.7))), ton(_stein, z.zwischen(-0.24, 0.02)), h: 0.2, tief: 0.4);
        x += w;
      }
    }
    // Rechts fällt der Morgen durch ein Bogenfenster.
    final f = Offset(b.right - b.width * 0.15, b.top + (b.bottom - b.top) * 0.5), fb = p.breite * 0.3, fh = p.breite * 0.52;
    Path bogen(double g) => Path()..addRRect(RRect.fromLTRBAndCorners(f.dx - fb / 2 - g, f.dy - fh / 2 - g, f.dx + fb / 2 + g, f.dy + fh / 2 + g, topLeft: Radius.circular(fb / 2 + g), topRight: Radius.circular(fb / 2 + g)));
    s.koerper(bogen(1.3), const Color(0xFF7E766C), h: 0.6);
    c.drawPath(bogen(0), Paint()..shader = ui.Gradient.linear(Offset(f.dx, f.dy - fh / 2), Offset(f.dx, f.dy + fh / 2), const [Color(0xFFBFD9E8), Color(0xFFFFE9BE)]));
    s
      ..strich(Offset(f.dx, f.dy - fh / 2), Offset(f.dx, f.dy + fh / 2), const Color(0xFF5B5148), 0.6)
      ..strich(Offset(f.dx - fb / 2, f.dy), Offset(f.dx + fb / 2, f.dy), const Color(0xFF5B5148), 0.6)
      ..hauch(f, fh * 1.4, const Color(0x55FFE9BE));
    // Links hängt noch die Girlande vom Fest.
    final von = Offset(b.left - 1, b.bottom - p.breite * 0.92), bis = Offset(b.center.dx - p.breite * 0.34, b.bottom - p.breite * 0.98);
    Offset da(double t) => Offset.lerp(von, bis, t)! + Offset(0, p.breite * 0.13 * math.sin(t * math.pi));
    s.linie(Path()
      ..moveTo(von.dx, von.dy)
      ..quadraticBezierTo((von.dx + bis.dx) / 2, (von.dy + bis.dy) / 2 + p.breite * 0.26, bis.dx, bis.dy), const Color(0xFFD9CDB4), 0.25);
    for (var i = 0; i < 6; i++) {
      final o = da((i + 0.5) / 6), g = p.breite * 0.036;
      s.koerper(vieleck([o + Offset(-g, 0), o + Offset(g, 0.1), o + Offset(0, g * 2.3)]), const [Color(0xFFC9973A), Color(0xFF5C7F8C), Color(0xFF7D8F55), Color(0xFFB5653F)][i % 4], h: 0.2);
    }
    c.drawRect(b, Paint()..shader = ui.Gradient.radial(f, b.width, const [Color(0x00000000), Color(0x77140E0A)]));
  }

  /// Was vor ihm auf dem Tisch steht. Seine Mütze liegt daneben.
  static void tisch(Canvas c, Diktatplan p) {
    final s = Stift(c, 520), b = p.buehne, y = p.tisch, k = p.breite / 30;
    maleHolz(s, Path()..addRect(Rect.fromLTRB(b.left - 2, y, b.right + 2, b.bottom + 2)), const Color(0xFF7A5637), h: 0.6);
    s.papier(gedreht(eckPfad(Offset.zero, 13 * k, 4.2 * k, 0.2), 0, Offset(b.center.dx, y + 2.5 * k)), const Color(0xFFF6F0DF), h: 0.3);
    // Die Mütze.
    final m = Offset(b.center.dx - p.breite * 0.66, y + 0.6 * k);
    s
      ..koerper(ovalPfad(m + Offset(0, 0.4 * k), 10 * k, 3 * k), const Color(0xFF1E2220), h: 0.4)
      ..koerper(Path()
        ..moveTo(m.dx - 4.4 * k, m.dy)
        ..cubicTo(m.dx - 6.4 * k, m.dy - 5.4 * k, m.dx + 6.4 * k, m.dy - 5.4 * k, m.dx + 4.4 * k, m.dy)
        ..close(), const Color(0xFF4A6353), h: 0.5)
      ..strich(m + Offset(-4.2 * k, -0.4 * k), m + Offset(4.2 * k, -0.4 * k), const Color(0xFF26312B), 0.9 * k)
      ..koerper(kreisPfad(m + Offset(0, -1.5 * k), 0.8 * k), messing, h: 0.1);
    // Ein Becher und ein Korb mit Brötchen.
    final t = Offset(b.center.dx + p.breite * 0.56, y + 0.4 * k), kb = Offset(b.right - 5 * k, y + 1.2 * k);
    s
      ..linie(Path()..addArc(Rect.fromCenter(center: t + Offset(1.8 * k, -1.5 * k), width: 2.2 * k, height: 2.6 * k), -1.4, 2.8), const Color(0xFFD6DEE2), 0.5 * k)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(t.dx - 1.8 * k, t.dy - 3.4 * k, t.dx + 1.8 * k, t.dy + 1 * k, Radius.circular(0.7 * k))), const Color(0xFFE4EAEC), h: 0.3)
      ..linie(Path()
        ..moveTo(t.dx - 1.8 * k, t.dy - 1.8 * k)
        ..lineTo(t.dx + 1.8 * k, t.dy - 1.8 * k), const Color(0xFF5C7F8C), 0.4 * k);
    for (final (dx, dy) in const [(-2.2, -1.4), (1.8, -1.6), (-0.2, -2.6)]) {
      s.koerper(ovalPfad(kb + Offset(dx * k, dy * k), 3.9 * k, 2.6 * k), const Color(0xFFC98B45), h: 0.3);
    }
    s.koerper(Path()
      ..moveTo(kb.dx - 5 * k, kb.dy - 1.2 * k)
      ..lineTo(kb.dx + 5 * k, kb.dy - 1.2 * k)
      ..lineTo(kb.dx + 4 * k, kb.dy + 2.4 * k)
      ..lineTo(kb.dx - 4 * k, kb.dy + 2.4 * k)
      ..close(), const Color(0xFF8F6A3E), h: 0.4);
    for (var i = -4; i < 5; i++) {
      s.strich(kb + Offset(i * k, -1.1 * k), kb + Offset(i * 0.8 * k, 2.3 * k), const Color(0x66452F18), 0.2 * k);
    }
  }

  /// Der dunkle Streifen, auf dem die Zettel liegen. Er deckt zu, was vom Arm übersteht.
  static void unten(Canvas c, Diktatplan p) {
    final r = p.hoch ? Rect.fromLTRB(-1, p.blatt.bottom + 0.7, p.g.width + 1, p.g.height + 1) : Rect.fromLTRB(-1, p.buehne.bottom, p.buehne.right, p.g.height + 1);
    final s = Stift(c, 530);
    maleHolz(s, Path()..addRect(r), const Color(0xFF2A1E18), h: 0);
    if (!p.hoch) s.strich(Offset(p.buehne.right, 0), Offset(p.buehne.right, p.g.height), const Color(0xFF17100C), 0.8);
    s.strich(r.topLeft, r.topRight, const Color(0xFF17100C), 0.6);
  }

  static TextPainter _text(String t, double grad, Color f, {String? schrift, FontWeight dicke = FontWeight.w700, double breit = double.infinity, TextAlign lage = TextAlign.center}) =>
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: schrift ?? MSchriftFamilie.papierHand, fontSize: grad, height: 1.02, fontWeight: dicke, color: f)), textAlign: lage, textDirection: TextDirection.ltr)..layout(maxWidth: breit);

  /// Ein abgerissener Zettel mit einem Stichwort.
  static void zettel(Canvas c, Size g, String text, int nr) {
    final s = Stift(c, 540 + nr), z = s.z, l = -g.width / 2, r = g.width / 2, o = -g.height / 2, u = g.height / 2;
    final p = Path()..moveTo(l, o);
    for (var i = 1; i <= 8; i++) {
      p.lineTo(l + g.width * i / 8, o + z.zwischen(0, 0.5));
    }
    p
      ..lineTo(r, u)
      ..lineTo(l, u)
      ..close();
    s.papier(p, const [Color(0xFFF3E7C6), Color(0xFFE9EDDF), Color(0xFFF0E1D0)][nr % 3], h: 0.6);
    for (var grad = 2.9; ; grad -= 0.1) {
      final t = _text(text, grad, const Color(0xFF39322A), breit: g.width - 1.4);
      if (grad < 1.3 || t.height <= g.height - 0.8 && t.minIntrinsicWidth <= g.width - 1.4) {
        t
          ..paint(c, Offset(-t.width / 2, -t.height / 2 + 0.1))
          ..dispose();
        return;
      }
      t.dispose();
    }
  }

  /// Was man als Nächstes sagt. [bereit]: Der Stift ruht, jetzt wäre es gut.
  static void blase(Canvas c, Diktatplan p, String text, int von, int zahl, bool bereit, double t) {
    final h = math.min(p.unten.height - 1, 11.0), r = Rect.fromCenter(center: Offset(p.unten.center.dx, p.unten.top + h / 2 + 0.6), width: p.unten.width - 1, height: h), leer = text.isEmpty;
    final f = leer ? const Color(0xFFB9B2A4) : const Color(0xFFFFFCF2);
    final blase = Path()
      ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(h * 0.42)))
      ..moveTo(r.center.dx - 3, r.top + 0.4)
      ..lineTo(r.center.dx + 1.4, r.top - 2.2)
      ..lineTo(r.center.dx + 2.6, r.top + 0.4)
      ..close();
    c.drawPath(blase.shift(const Offset(0.5, 0.8)), Paint()..color = const Color(0x66000000));
    if (bereit && !leer) {
      c.drawPath(blase, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3 + 0.4 * math.sin(t * 6)
        ..color = const Color(0xCC8CF09B));
    }
    c.drawPath(blase, Paint()..color = f);
    if (!leer) {
      for (var grad = 4.0; ; grad -= 0.1) {
        final m = _text(text, grad, const Color(0xFF2B2722), schrift: MSchriftFamilie.erzaehlung, breit: 200);
        if (m.width <= r.width - 4 || grad < 1.6) {
          m
            ..paint(c, Offset(r.center.dx - m.width / 2, r.center.dy - m.height / 2 - 0.9))
            ..dispose();
          break;
        }
        m.dispose();
      }
    }
    for (var i = 0; i < zahl; i++) {
      c.drawCircle(Offset(r.center.dx + (i - (zahl - 1) / 2) * 2.2, r.bottom - 1.7), i == von ? 0.62 : 0.5, Paint()..color = i < von ? const Color(0xFF6E9C76) : (i == von ? const Color(0xFF2B2722) : const Color(0x552B2722)));
    }
  }

  /// Die Hand mit dem Bleistift. [o] ist die Spitze, [hoch] hebt sie vom Papier.
  static void hand(Canvas c, Diktatplan p, Offset o, Color haut, Color aermel, {double hoch = 0}) {
    const k = 0.92, w = -0.12;
    final spitze = o + Offset(1.6, -2.4) * hoch;
    // Da treffen sich Daumen und Zeigefinger, und da geht der Stift hindurch.
    const r = Offset(0.62, 0.78);
    final griff = spitze + r * 4.6;
    final b = Offset(-6.2 * 1.18 * k, -8.6 * 1.18 * k), m = griff - Offset(b.dx * math.cos(w) - b.dy * math.sin(w), b.dx * math.sin(w) + b.dy * math.cos(w));
    Paint strich(Color f, double d) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = d
      ..color = f;
    final gelenk = m + Offset(-math.sin(w), math.cos(w)) * 8 * k, schulter = Offset(math.max(gelenk.dx + 14, p.blatt.right + 4), gelenk.dy + 24);
    final arm = Path()
      ..moveTo(schulter.dx, schulter.dy)
      ..quadraticBezierTo(gelenk.dx + 4, gelenk.dy + 9, gelenk.dx, gelenk.dy);
    // Der Schatten wandert weg, wenn die Hand sich hebt.
    final s = Offset(1.2, 1.4) + Offset(1.4, 2) * hoch;
    c
      ..drawPath(arm.shift(s), strich(const Color(0x33000000), 8.4))
      ..drawCircle(m + s, 6, Paint()..color = const Color(0x33000000))
      ..drawPath(arm, strich(ton(aermel, -0.6), 8.6))
      ..drawPath(arm, strich(aermel, 7.6))
      ..drawPath(arm.shift(const Offset(-1.2, -0.8)), strich(ton(aermel, 0.12), 2));
    void stift() => c
      ..drawLine(spitze + r * 0.9, spitze + r * 15, strich(const Color(0xFF7A5A1E), 1.7))
      ..drawLine(spitze + r * 2.4, spitze + r * 14.6, strich(const Color(0xFFE0A93A), 1.3))
      ..drawLine(spitze + r * 2.4 + const Offset(-0.2, 0.2), spitze + r * 14.6 + const Offset(-0.2, 0.2), strich(const Color(0x66FFFFFF), 0.3))
      ..drawPath(vieleck([spitze, spitze + r * 2.6 + const Offset(0.62, -0.5), spitze + r * 2.6 + const Offset(-0.62, 0.5)]), Paint()..color = const Color(0xFFE9CDA0))
      ..drawPath(vieleck([spitze, spitze + r * 0.9 + const Offset(0.24, -0.2), spitze + r * 0.9 + const Offset(-0.24, 0.2)]), Paint()..color = const Color(0xFF2E3038))
      ..drawLine(spitze + r * 14.2, spitze + r * 15, strich(const Color(0xFFC98F86), 1.7));
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(k);
    Mime.hand(c, Offset.zero, const Hand(w: w, f: [1, 0.8, 0.5, 0.3, 0.2], spreiz: 0.1, kneif: 1, d: -1), haut: haut);
    c.restore();
    stift();
    // Der Daumen liegt über dem Stift.
    c.drawCircle(griff + const Offset(0.5, 1.2), 1.5, Paint()..color = haut);
  }

  /// Ein Punkt. Der letzte ist so fest gesetzt, dass man ihn sieht.
  static void punkt(Canvas c, Offset o, double r, {double ring = 0}) {
    c.drawCircle(o, r, Paint()..color = const Color(0xFF2E3140));
    if (ring > 0 && ring < 1) {
      for (var i = 0; i < 3; i++) {
        c.drawCircle(o, r + ring * (9 + i * 5), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(60, 64, 80, 0.6 * (1 - ring)));
      }
    }
  }
}
