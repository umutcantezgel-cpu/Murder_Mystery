import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../pantomime_spiel.dart' show Geste;
import 'fundstuecke.dart';
import 'stift.dart';

typedef Raummalerei = void Function(Stift s, Rect r);

/// Ein Zimmer im aufgeschnittenen Haus. Nullpunkt ist die Tischkante genau vor der Figur, eine Einheit ist ein Zehntel ihrer Breite.
/// Ihr Kopf endet bei rund minus acht, der vordere Rand des Bodens liegt bei gut zwei. Wie breit und hoch das Zimmer ist, sagt `r`.
class Raumbild {
  const Raumbild(this.hinten, this.vorn, this.geste, {this.licht = const Offset(0, -7), this.draussen = false});

  /// Was hinter der Figur zu sehen ist, und was vor ihr steht und sie unten verdeckt.
  final Raummalerei hinten, vorn;

  /// Was jemand dort tut, solange das Kapitel nichts anderes sagt.
  final Geste geste;
  final Offset licht;

  /// Kein Zimmer, sondern unter freiem Himmel.
  final bool draussen;
}

const _holz = Color(0xFF7A4E2C), _dunkel = Color(0xFF4A2D1B), _hell = Color(0xFFB98A55), _messing = Color(0xFFC79A3F), _stein = Color(0xFF8A857C), _leinen = Color(0xFFD8C39A);

Path _eck(double l, double o, double r, double u, [double rund = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, r, u), Radius.circular(rund)));

/// Stellt ein Fundstück so hin, dass es bei [ort] unten steht und [hoehe] hoch ist.
void _ding(Stift s, String was, Offset ort, double hoehe, {Color? farbe, double dreh = 0}) {
  final f = fundstuecke[was]!, k = hoehe / f.hoehe;
  s.c
    ..save()
    ..translate(ort.dx, ort.dy - hoehe / 2)
    ..rotate(dreh)
    ..scale(k);
  f.male(Stift(s.c, 5, farbe: farbe));
  s.c.restore();
}

// ------------------------------------------------------------------ Wand und Boden

enum _Muster { glatt, streifen, bretter, kachel, stein, stoff, karo }

/// Wand bis kurz unter die Tischkante, dann der Boden.
void _raum(Stift s, Rect r, Color wand, Color boden, [_Muster m = _Muster.glatt]) {
  const fuss = 0.9;
  final c = s.c, w = Rect.fromLTRB(r.left, r.top, r.right, fuss), dunkel = ton(wand, -0.3).withValues(alpha: 0.45), licht = ton(wand, 0.25).withValues(alpha: 0.4);
  c.drawRect(w, Paint()..shader = ui.Gradient.linear(w.topLeft, w.bottomRight, [ton(wand, 0.1), wand, ton(wand, -0.25)], const [0, 0.5, 1]));
  switch (m) {
    case _Muster.glatt:
      break;
    case _Muster.streifen:
      for (var x = (r.left / 1.4).floor() * 1.4; x < r.right; x += 1.4) {
        c.drawRect(Rect.fromLTWH(x, r.top, 0.6, w.height), Paint()..color = licht);
        s.strich(Offset(x + 1, r.top), Offset(x + 1, fuss), dunkel, 0.07);
      }
    case _Muster.bretter:
      for (var x = (r.left / 1.9).floor() * 1.9; x < r.right; x += 1.9) {
        s.strich(Offset(x, r.top), Offset(x, fuss), dunkel, 0.14);
        s.strich(Offset(x + 0.12, r.top), Offset(x + 0.12, fuss), licht, 0.06);
      }
    case _Muster.kachel:
      for (var y = fuss - 1.3; y > r.top; y -= 1.3) {
        s.strich(Offset(r.left, y), Offset(r.right, y), dunkel, 0.08);
      }
      for (var x = (r.left / 1.3).floor() * 1.3; x < r.right; x += 1.3) {
        s.strich(Offset(x, r.top), Offset(x, fuss), dunkel, 0.08);
      }
    case _Muster.stein:
      var k = 0;
      for (var y = fuss; y > r.top - 1.5; y -= 1.5) {
        for (var x = r.left - (k.isEven ? 0 : 1.5); x < r.right; x += 3) {
          final f = ton(wand, s.z.zwischen(-0.14, 0.12));
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.07, y - 1.43, 2.86, 1.36), const Radius.circular(0.3)), Paint()..color = f);
        }
        k++;
      }
    case _Muster.stoff:
      for (var x = r.left; x < r.right; x += 2.6) {
        c.drawRect(Rect.fromLTWH(x, r.top, 2.6, w.height), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + 2.6, 0), [const Color(0x00000000), dunkel.withValues(alpha: 0.3), const Color(0x00000000)], const [0, 0.5, 1]));
      }
    case _Muster.karo:
      for (var i = -20; i < 20; i++) {
        s
          ..strich(Offset(i * 1.8 - 12, r.top), Offset(i * 1.8 + 12, r.top + 24), licht, 0.07)
          ..strich(Offset(i * 1.8 + 12, r.top), Offset(i * 1.8 - 12, r.top + 24), licht, 0.07);
      }
  }
  final b = Rect.fromLTRB(r.left, fuss, r.right, r.bottom);
  c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomLeft, [ton(boden, -0.3), ton(boden, 0.1)]));
  c.drawRect(Rect.fromLTRB(r.left, fuss - 0.35, r.right, fuss + 0.05), Paint()..color = ton(wand, -0.42));
}

/// Schatten in den Ecken, damit es wie ein Kasten aussieht.
void _ecken(Stift s, Rect r) {
  s.c
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, const [Color(0x66000000), Color(0x00000000), Color(0x00000000), Color(0x66000000)], const [0, 0.16, 0.84, 1]))
    ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0x73000000), Color(0x00000000)], const [0, 0.22]));
}

void _zelt(Stift s, Rect r, Color f) {
  _raum(s, r, f, const Color(0xFFB08A54), _Muster.stoff);
  // Die Naht am First und die Mittelstange.
  s
    ..strich(Offset(-3.4, r.top), const Offset(-3.4, 0.9), ton(_hell, -0.2), 0.42)
    ..strich(Offset(-3.5, r.top), const Offset(-3.5, 0.9), ton(_hell, 0.3), 0.12);
  _haengelampe(s, Offset(-3.4, r.top + 1.6), const Color(0xFF8A7340));
}

/// Freier Himmel mit Sternen und ein Streifen Gras.
void _nacht(Stift s, Rect r, {Color gras = const Color(0xFF3F5A3A)}) {
  s.c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF26365C), Color(0xFF5A6E94)]));
  for (var i = 0; i < 26; i++) {
    s.kreis(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, -2)), s.z.zwischen(0.04, 0.11), const Color(0xCCFFF6DC));
  }
  s.c.drawPath(Stift.weich([Offset(r.left - 3, 0), Offset(r.left + r.width * 0.3, -1.3), Offset(r.left + r.width * 0.7, -0.4), Offset(r.right + 3, -1.4), Offset(r.right + 3, r.bottom + 3), Offset(r.left - 3, r.bottom + 3)]), Paint()..color = gras);
}

// ------------------------------------------------------------------------- Möbel

void _haengelampe(Stift s, Offset o, Color f) {
  s
    ..strich(o - const Offset(0, 6), o, const Color(0xFF1C1712), 0.1)
    ..koerper(vieleck([o + const Offset(-0.5, 0), o + const Offset(0.5, 0), o + const Offset(1.5, 1.1), o + const Offset(-1.5, 1.1)]), f, h: 0.2)
    ..kreis(o + const Offset(0, 1.15), 0.42, const Color(0xFFFFF0B8));
}

/// Ein Fenster: [draussen] ist Nacht, mit [mond] und auf Wunsch Schnee.
void _fenster(Stift s, Rect f, {bool mond = false, bool schnee = false, int kreuz = 2, Color rahmen = const Color(0xFFE5DAC2)}) {
  final c = s.c;
  s.koerper(_eck(f.left - 0.35, f.top - 0.35, f.right + 0.35, f.bottom + 0.35, 0.2), rahmen, h: 0.15);
  c
    ..save()
    ..clipRect(f)
    ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF1C2A4C), Color(0xFF56688C)]));
  if (mond) {
    final m = Offset(f.left + f.width * 0.7, f.top + f.height * 0.3);
    s
      ..hauch(m, 3, const Color(0x80FFF3C8))
      ..kreis(m, 0.85, const Color(0xFFFFF3CF));
  }
  if (schnee) {
    c.drawPath(Stift.weich([Offset(f.left - 2, f.bottom - 1.2), Offset(f.left + f.width * 0.35, f.bottom - 3), Offset(f.left + f.width * 0.6, f.bottom - 1.4), Offset(f.right + 1, f.bottom - 2.6), Offset(f.right + 2, f.bottom + 2), Offset(f.left - 2, f.bottom + 2)]), Paint()..color = const Color(0xFFB9C8DE));
    for (var i = 0; i < 22; i++) {
      s.kreis(Offset(s.z.zwischen(f.left, f.right), s.z.zwischen(f.top, f.bottom)), s.z.zwischen(0.05, 0.13), const Color(0xE6FFFFFF));
    }
  } else {
    for (var i = 0; i < 3; i++) {
      s.hauch(Offset(s.z.zwischen(f.left, f.right), f.bottom - 0.6), 2.4, const Color(0x40C8D4E8));
    }
  }
  c.restore();
  for (var i = 1; i < kreuz; i++) {
    final x = f.left + f.width * i / kreuz;
    s.strich(Offset(x, f.top), Offset(x, f.bottom), rahmen, 0.26);
  }
  s.strich(Offset(f.left, f.top + f.height * 0.42), Offset(f.right, f.top + f.height * 0.42), rahmen, 0.22);
}

void _vorhang(Stift s, double l, double r, double o, double u, Color f, {bool links = true}) {
  final p = Path()..moveTo(l, o);
  p.lineTo(r, o);
  links ? p.quadraticBezierTo(r - 0.2, (o + u) / 2, l + (r - l) * 0.45, u) : p.lineTo(r, u);
  if (links) {
    p.lineTo(l, u);
  } else {
    p
      ..lineTo(l + (r - l) * 0.55, u)
      ..quadraticBezierTo(l + 0.2, (o + u) / 2, l, o);
  }
  s.koerper(p..close(), f, h: 0.3, kante: 0.08);
  for (final t in const [0.25, 0.5, 0.75]) {
    final x = l + (r - l) * t, zu = links ? l + (r - l) * 0.45 * t : r - (r - l) * 0.45 * (1 - t);
    s.linie(
      Path()
        ..moveTo(x, o)
        ..quadraticBezierTo(x, (o + u) / 2, zu, u),
      ton(f, -0.35).withValues(alpha: 0.6),
      0.14,
    );
  }
}

/// Bretter an der Wand, vollgestellt mit [was].
void _regal(Stift s, Rect r, int bretter, void Function(Stift s, Rect fach, int i) was, {Color f = _holz}) {
  s.koerper(_eck(r.left, r.top, r.right, r.bottom, 0.1), ton(f, -0.45), h: 0.25);
  final h = r.height / bretter;
  for (var i = 0; i < bretter; i++) {
    was(s, Rect.fromLTRB(r.left + 0.25, r.top + i * h + 0.25, r.right - 0.25, r.top + (i + 1) * h - 0.2), i);
    s.koerper(_eck(r.left, r.top + (i + 1) * h - 0.22, r.right, r.top + (i + 1) * h, 0.04), f, h: 0.12, kante: 0.05);
  }
  s
    ..koerper(_eck(r.left - 0.1, r.top, r.left + 0.2, r.bottom), f, h: 0, kante: 0.05)
    ..koerper(_eck(r.right - 0.2, r.top, r.right + 0.1, r.bottom), f, h: 0, kante: 0.05);
}

void _buecher(Stift s, Rect f, int i) {
  const farben = [Color(0xFF7A3B2E), Color(0xFF2F4F4A), Color(0xFF8A6B3A), Color(0xFF3A3F63), Color(0xFF5A2F48), Color(0xFF9A8B6A)];
  var x = f.left;
  while (x < f.right - 0.3) {
    final b = s.z.zwischen(0.3, 0.62), h = f.height * s.z.zwischen(0.66, 0.96), farbe = farben[(s.z.naechste() * farben.length).floor() % farben.length];
    if (s.z.naechste() < 0.1) {
      x += b;
      continue;
    }
    s.c.drawRect(Rect.fromLTRB(x, f.bottom - h, math.min(x + b, f.right), f.bottom), Paint()..color = farbe);
    s
      ..strich(Offset(x + 0.06, f.bottom - h), Offset(x + 0.06, f.bottom), ton(farbe, 0.3), 0.06)
      ..strich(Offset(x + 0.08, f.bottom - h * 0.76), Offset(math.min(x + b, f.right) - 0.05, f.bottom - h * 0.76), const Color(0xB3D9B45A), 0.08);
    x += b + 0.03;
  }
}

void _glaeser(Stift s, Rect f, int i) {
  const farben = [Color(0xFFC46A3A), Color(0xFF7D8F3F), Color(0xFFD9A93C), Color(0xFF6E3A5C), Color(0xFFB9493E)];
  for (var x = f.left + 0.7, k = i; x < f.right - 0.4; x += 1.35, k++) {
    final h = math.min(1.5, f.height * 0.86), farbe = farben[k % farben.length];
    s
      ..koerper(_eck(x - 0.5, f.bottom - h * 0.8, x + 0.5, f.bottom, 0.2), farbe, h: 0.1, kante: 0.05, glanz: 0.35)
      ..koerper(_eck(x - 0.42, f.bottom - h, x + 0.42, f.bottom - h * 0.8, 0.08), const Color(0xFFD8CBB0), h: 0, kante: 0.05);
  }
}

/// Tisch oder Truhe vor der Figur, von [l] bis [r].
void _tisch(Stift s, double l, double r, Color f, Rect g, {Color? tuch}) {
  final u = g.bottom - 0.25;
  if (tuch == null) {
    for (final x in [l + 0.6, r - 0.6]) {
      s.koerper(_eck(x - 0.25, 0.3, x + 0.25, u), ton(f, -0.25), h: 0.1, kante: 0.06);
    }
    s.koerper(_eck(l + 0.4, 0.4, r - 0.4, 1.15), ton(f, -0.14), h: 0.1, kante: 0.06);
  } else {
    final p = Path()..moveTo(l, 0.1);
    p.lineTo(r, 0.1);
    p.lineTo(r + 0.15, u - 0.2);
    for (var i = 8; i > 0; i--) {
      final a = l - 0.15 + (r - l + 0.3) * (i - 0.5) / 8, b = l - 0.15 + (r - l + 0.3) * (i - 1) / 8;
      p.quadraticBezierTo(a, u + (i.isEven ? 0.22 : -0.25), b, u - 0.2);
    }
    s.koerper(p..close(), tuch, h: 0.3, kante: 0.06);
    for (var i = 1; i < 8; i++) {
      final x = l + (r - l) * i / 8;
      s.strich(Offset(x, 0.4), Offset(x, u - 0.3), ton(tuch, -0.25).withValues(alpha: 0.5), 0.12);
    }
  }
  s.koerper(_eck(l - 0.3, -0.12, r + 0.3, 0.42, 0.12), tuch ?? f, h: 0.25, kante: 0.07);
}

void _decke(Stift s, Color f, Rect g, {double b = 5.2}) {
  final p = Path()
    ..moveTo(-b, -0.2)
    ..cubicTo(-b * 0.6, -1.3, -b * 0.3, -1.1, 0, -0.9)
    ..cubicTo(b * 0.3, -1.1, b * 0.6, -1.3, b, -0.2)
    ..quadraticBezierTo(b + 0.5, 1, b + 0.2, g.bottom)
    ..lineTo(-b - 0.2, g.bottom)
    ..quadraticBezierTo(-b - 0.5, 1, -b, -0.2)
    ..close();
  s.koerper(p, f, h: 0.3, kante: 0.1);
  s.c
    ..save()
    ..clipPath(p);
  for (var i = -4; i <= 4; i++) {
    s
      ..strich(Offset(i * 1.6 - 2, -2), Offset(i * 1.6 + 2.4, g.bottom), ton(f, 0.3).withValues(alpha: 0.4), 0.12)
      ..strich(Offset(i * 1.6 + 2.4, -2), Offset(i * 1.6 - 2, g.bottom), ton(f, 0.3).withValues(alpha: 0.4), 0.12);
  }
  s.c.restore();
  // Der umgeschlagene Rand.
  s.linie(
    Path()
      ..moveTo(-b, -0.1)
      ..cubicTo(-b * 0.6, -1.2, -b * 0.3, -1.0, 0, -0.8)
      ..cubicTo(b * 0.3, -1.0, b * 0.6, -1.2, b, -0.1),
    const Color(0xFFF3EBDA),
    0.62,
  );
}

void _kissen(Stift s, double y) {
  for (final x in const [-1.9, 1.9]) {
    s.koerper(Stift.weich([Offset(x - 2.1, y - 1.3), Offset(x, y - 1.7), Offset(x + 2.1, y - 1.3), Offset(x + 1.9, y + 1.4), Offset(x, y + 1.6), Offset(x - 1.9, y + 1.4)]), const Color(0xFFF1E9DA), h: 0.25, kante: 0.08);
  }
}

void _kiste(Stift s, Rect b, Color f, {bool kreuz = true}) {
  s.koerper(_eck(b.left, b.top, b.right, b.bottom, 0.08), f, h: 0.3, kante: 0.1);
  final n = math.max(2, (b.height / 0.9).round());
  for (var i = 1; i < n; i++) {
    final y = b.top + b.height * i / n;
    s.strich(Offset(b.left + 0.1, y), Offset(b.right - 0.1, y), ton(f, -0.4).withValues(alpha: 0.7), 0.08);
  }
  if (kreuz) s.strich(b.bottomLeft + const Offset(0.3, -0.3), b.topRight + const Offset(-0.3, 0.3), ton(f, 0.12), 0.5);
  s.linie(_eck(b.left + 0.2, b.top + 0.2, b.right - 0.2, b.bottom - 0.2), ton(f, -0.18), 0.36);
}

void _seil(Stift s, Offset a, Offset b, [double haengt = 0.3]) {
  final m = Offset.lerp(a, b, 0.5)! + Offset(0, haengt);
  final p = Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
  s.strang(p, const Color(0xFFD2B070), 0.36, h: 0.2);
}

void _tuer(Stift s, Rect t, Color f, {bool offen = false}) {
  s.koerper(_eck(t.left - 0.35, t.top - 0.4, t.right + 0.35, t.bottom), ton(f, 0.15), h: 0.2, kante: 0.08);
  s.koerper(_eck(t.left, t.top, t.right, t.bottom), offen ? const Color(0xFF17110C) : f, h: 0, kante: 0.06);
  if (offen) return;
  for (final (a, b) in const [(0.08, 0.44), (0.52, 0.94)]) {
    s.linie(_eck(t.left + t.width * 0.18, t.top + t.height * a, t.right - t.width * 0.18, t.top + t.height * b, 0.08), ton(f, -0.4), 0.13);
  }
  s.kreis(Offset(t.left + t.width * 0.12, t.top + t.height * 0.52), 0.2, _messing);
  // Unter der Tür scheint Licht durch.
  s.strich(Offset(t.left + 0.1, t.bottom - 0.08), Offset(t.right - 0.1, t.bottom - 0.08), const Color(0xFFFFE09A), 0.16);
}

void _bild(Stift s, Offset o, double b, double h, Color f) {
  s.koerper(_eck(o.dx - b / 2, o.dy - h / 2, o.dx + b / 2, o.dy + h / 2, 0.06), _messing, h: 0.2, kante: 0.08);
  final i = Rect.fromCenter(center: o, width: b - 0.5, height: h - 0.5);
  s.c.drawRect(i, Paint()..shader = ui.Gradient.linear(i.topCenter, i.bottomCenter, [ton(f, 0.3), ton(f, -0.4)]));
  s.c
    ..save()
    ..clipRect(i)
    ..drawPath(Stift.weich([i.bottomLeft - const Offset(1, 0), i.bottomLeft + Offset(i.width * 0.3, -i.height * 0.5), i.bottomLeft + Offset(i.width * 0.65, -i.height * 0.25), i.bottomRight + Offset(1, -i.height * 0.5), i.bottomRight + const Offset(1, 1), i.bottomLeft + const Offset(-1, 1)]), Paint()..color = ton(f, -0.55))
    ..restore();
}

// ------------------------------------------------------------------------ Zimmer

/// Alle Zimmer nach ihrem Wort im Feld `raum`.
final Map<String, Raumbild> raumbilder = {
  // Ein Landhaus.
  'bett': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF6A5674), const Color(0xFF6B4A38), _Muster.streifen);
      _bild(s, Offset(r.left + 2, -6.2), 2.4, 2.8, const Color(0xFF6C8A8A));
      s.koerper(Stift.weich(const [Offset(-5.4, 1), Offset(-5.4, -4.6), Offset(-2.6, -5.9), Offset(0, -6.9), Offset(2.6, -5.9), Offset(5.4, -4.6), Offset(5.4, 1)]), _dunkel, h: 0.4, kante: 0.14);
      _kissen(s, -2.6);
      final x = r.right - 1.9;
      s.koerper(_eck(x - 1.2, -0.6, x + 1.2, 1.1, 0.1), _holz, h: 0.2);
      s
        ..koerper(vieleck([Offset(x - 0.6, -3.3), Offset(x + 0.6, -3.3), Offset(x + 1.1, -1.9), Offset(x - 1.1, -1.9)]), const Color(0xFFF0D9A0), h: 0.1)
        ..strich(Offset(x, -1.9), Offset(x, -0.6), _messing, 0.24);
      _ecken(s, r);
    },
    (s, r) => _decke(s, const Color(0xFF8E6A9A), r),
    Geste.schlafen,
    licht: const Offset(4, -3),
  ),
  'tuer': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF6E7F62), const Color(0xFF7A5438), _Muster.streifen);
      _tuer(s, Rect.fromLTRB(math.min(3.2, r.right - 4.2), -7.4, math.min(7.2, r.right - 0.5), 0.9), const Color(0xFF8A5A36));
      _bild(s, Offset(r.left + 2.2, -5.6), 2.6, 2, const Color(0xFF7A6A4A));
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -3.4, 3, _holz, r);
      _ding(s, 'teetasse', const Offset(-2, 0), 1.3);
      _ding(s, 'kerze', const Offset(2.4, 0), 1.9);
    },
    Geste.ohr,
    licht: const Offset(2.4, -2.4),
  ),
  'pult': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF4F5B52), const Color(0xFF6B4530));
      _regal(s, Rect.fromLTRB(r.left + 0.3, r.top + 0.5, r.right - 0.3, 0.8), math.max(3, (r.height / 3.2).round()), _buecher);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.6, 4.6, _dunkel, r);
      s
        ..koerper(vieleck(const [Offset(-1.7, -0.1), Offset(-1.5, -0.7), Offset(0, -0.45), Offset(1.5, -0.7), Offset(1.7, -0.1)]), const Color(0xFFF1E6CC), h: 0.1, kante: 0.06)
        ..strich(const Offset(0, -0.45), const Offset(0, -0.1), const Color(0xFF9A8A66), 0.08)
        ..strich(const Offset(3.6, -0.1), const Offset(3.6, -2.2), _messing, 0.24)
        ..koerper(_eck(2.5, -2.9, 4.7, -2.1, 0.4), const Color(0xFF2F7A5C), h: 0.1, kante: 0.08);
      _ding(s, 'tintenfass', const Offset(-3.6, 0), 1.2);
    },
    Geste.lesen,
    licht: const Offset(3.6, -2),
  ),
  'fenster': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF4F5B52), const Color(0xFF6B4530), _Muster.karo);
      final b = math.min(4.6, r.width / 2 - 1.4);
      _fenster(s, Rect.fromLTRB(-b, math.max(r.top + 0.9, -9.6), b, -0.6), mond: true, kreuz: 3);
      _vorhang(s, -b - 1, -b + 1.6, r.top + 0.3, 0.8, const Color(0xFF8A3F35));
      _vorhang(s, b - 1.6, b + 1, r.top + 0.3, 0.8, const Color(0xFF8A3F35), links: false);
      s.strich(Offset(-b - 1.2, r.top + 0.45), Offset(b + 1.2, r.top + 0.45), _messing, 0.3);
      _ecken(s, r);
    },
    (s, r) {
      // Eine gepolsterte Fensterbank, darauf ein liegen gelassenes Buch.
      s.koerper(_eck(-4.6, -0.1, 4.6, r.bottom - 0.2, 0.5), const Color(0xFF7A4A3A), h: 0.3);
      s.koerper(_eck(-4.9, -0.35, 4.9, 0.7, 0.5), const Color(0xFFA8604A), h: 0.2);
      for (final x in const [-3.2, -1.1, 1.1, 3.2]) {
        s.kreis(Offset(x, 0.18), 0.14, ton(const Color(0xFFA8604A), -0.4));
      }
      _ding(s, 'buch', const Offset(3.3, 0.6), 2, dreh: 1.4);
    },
    Geste.uhr,
    licht: const Offset(0, -7),
  ),
  'kueche': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFC9BC9C), const Color(0xFF8A6A4C), _Muster.kachel);
      s.strich(Offset(r.left + 0.6, -7.2), Offset(r.right - 0.6, -7.2), const Color(0xFF3A332B), 0.26);
      var i = 0;
      for (var x = r.left + 1.6; x < r.right - 1.2; x += 2.3, i++) {
        if (x.abs() < 2.2) continue;
        final g = 0.74 + 0.16 * (i % 3);
        s
          ..strich(Offset(x, -7.2), Offset(x, -5.5), const Color(0xFF6E4426), 0.2)
          ..metall(kreisPfad(Offset(x, -5.5 + g), g), const Color(0xFFB4693A), h: 0.2)
          ..linie(kreisPfad(Offset(x, -5.5 + g), g * 0.7), const Color(0xFF6E3A1C), 0.07);
      }
      final h = r.left + 0.4;
      s.koerper(_eck(h, -2.6, h + 3.4, 1.1, 0.15), const Color(0xFF3B3A3C), h: 0.2);
      s.koerper(_eck(h + 0.6, -1.5, h + 2.8, 0.2, 0.15), const Color(0xFF241F1E), h: 0);
      s.hauch(Offset(h + 1.7, -0.4), 1.2, const Color(0xCCFF9A3C));
      _ding(s, 'tonkrug', Offset(h + 1.6, -2.5), 1.8);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.8, 4.8, _hell, r);
      _ding(s, 'silberkasten', const Offset(-3, 0.05), 1.7);
      for (final x in const [1.6, 2.5, 3.4]) {
        _ding(s, 'loeffel', Offset(x, 0.1), 0.5);
      }
      _ding(s, 'leuchter', const Offset(4, -0.05), 1.9);
    },
    Geste.zaehlen,
    licht: const Offset(3.6, -2),
  ),
  'speisekammer': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFB4A685), const Color(0xFF7A624A), _Muster.bretter);
      _regal(s, Rect.fromLTRB(r.left + 0.4, -7.6, r.right - 0.4, -1), 3, _glaeser, f: const Color(0xFF8C6A44));
      for (final x in [r.left + 1.4, r.right - 1.6]) {
        s.strich(Offset(x, r.top), Offset(x, r.top + 1.2), const Color(0xFFB79A60), 0.12);
        _ding(s, 'zwiebel', Offset(x, r.top + 2.8), 1.7);
      }
      _ecken(s, r);
    },
    (s, r) {
      _ding(s, 'sack', Offset(-3.5, r.bottom - 0.1), 3.4);
      _kiste(s, Rect.fromLTRB(-1.8, 0, 4.4, r.bottom - 0.2), const Color(0xFF9A7446), kreuz: false);
      for (final x in const [-0.7, 0.8, 2.2, 3.5]) {
        _ding(s, 'apfel', Offset(x, 0.35), 1.3);
      }
    },
    Geste.essen,
    licht: const Offset(0, -8),
  ),
  'karten': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF6B3A34), const Color(0xFF5A3A28), _Muster.streifen);
      _bild(s, Offset(r.left + 2.6, -5.4), 3.4, 2.6, const Color(0xFF56708A));
      _bild(s, Offset(r.right - 2.4, -5.8), 2.4, 3.2, const Color(0xFF8A7A52));
      _haengelampe(s, Offset(0, math.min(-9.4, r.top + 0.6)), const Color(0xFF2F6A4E));
      _ecken(s, r);
    },
    (s, r) {
      s
        ..koerper(_eck(-0.7, 0.5, 0.7, r.bottom - 0.2), _dunkel, h: 0.2)
        ..koerper(ovalPfad(const Offset(0, 0.35), 10, 1.9), _holz, h: 0.4)
        ..koerper(ovalPfad(const Offset(0, 0.25), 9.2, 1.5), const Color(0xFF2F6E4C), h: 0);
      for (final (x, w) in const [(-3.0, -0.2), (-2.2, 0.1), (2.3, -0.1), (3.1, 0.25)]) {
        s.koerper(gedreht(_eck(-0.42, -0.3, 0.42, 0.3, 0.06), w, Offset(x, 0.25)), const Color(0xFFF6EFDF), h: 0.06, kante: 0.04);
      }
    },
    Geste.wickeln,
    licht: const Offset(0, -8),
  ),
  'haeuschen': Raumbild(
    (s, r) {
      _nacht(s, r);
      for (final (x, h) in [(r.left + 1, 6.0), (r.right - 0.6, 7.4)]) {
        s.strich(Offset(x, 0.8), Offset(x, -h * 0.5), const Color(0xFF2E241C), 0.5);
        s.koerper(Stift.weich([Offset(x - 1.9, -h * 0.45), Offset(x - 1.2, -h * 0.95), Offset(x + 0.4, -h * 1.05), Offset(x + 1.7, -h * 0.8), Offset(x + 1.6, -h * 0.4), Offset(x, -h * 0.3)]), const Color(0xFF35523C), h: 0.2, kante: 0);
      }
      s
        ..koerper(_eck(-4.8, -6.2, 4.8, 1.4), const Color(0xFF9A7B52), h: 0.4)
        ..koerper(_eck(-3.6, -7.2, 3.6, 0.9, 0.2), const Color(0xFF3A2C20), h: 0);
      for (var y = -5.4; y < 1; y += 1.1) {
        for (final x in const [-4.2, 4.2]) {
          s.strich(Offset(x - 0.6, y), Offset(x + 0.6, y), const Color(0x66402A18), 0.1);
        }
      }
      s.koerper(vieleck([const Offset(-5.8, -6), Offset(0, math.max(r.top + 0.4, -9.8)), const Offset(5.8, -6), const Offset(5.2, -5.5), Offset(0, math.max(r.top + 1.3, -8.9)), const Offset(-5.2, -5.5)]), const Color(0xFF6A4A3A), h: 0.3);
      _ding(s, 'lampe', const Offset(-3.1, -4.6), 0.8);
    },
    (s, r) {
      s.koerper(_eck(-4.3, -0.15, 4.3, 1.3, 0.15), const Color(0xFF7A5A3A), h: 0.3);
      for (final (x, f) in const [(-3.3, Color(0xFFE08A5A)), (-2.1, Color(0xFFF1D06A)), (-0.8, Color(0xFFE08A5A)), (0.6, Color(0xFFF4EBD8)), (1.9, Color(0xFFF1D06A)), (3.2, Color(0xFFE08A5A))]) {
        s
          ..kreis(Offset(x - 0.4, -0.15), 0.5, const Color(0xFF4C6E3C))
          ..kreis(Offset(x + 0.4, -0.1), 0.45, const Color(0xFF3E5E34))
          ..kreis(Offset(x, -0.45), 0.36, f)
          ..kreis(Offset(x, -0.45), 0.12, const Color(0xFF6A4A20));
      }
    },
    Geste.frieren,
    licht: const Offset(0, -6),
    draussen: true,
  ),
  // Ein Nachtzug.
  'gepaeck': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF6E5A42), const Color(0xFF4F4032), _Muster.bretter);
      s.strich(Offset(r.left, -6.9), Offset(r.right, -6.9), const Color(0xFF3A3A3E), 0.3);
      for (var x = r.left + 1.6; x < r.right - 1; x += 3.1) {
        if (x.abs() > 2) _ding(s, 'koffer', Offset(x, -7), 2, farbe: x < 0 ? const Color(0xFF5A6B4A) : const Color(0xFF8A5A3A));
      }
      _ecken(s, r);
    },
    (s, r) {
      _kiste(s, Rect.fromLTRB(-5.4, -0.2, -1.9, r.bottom - 0.1), const Color(0xFFA57A48));
      _kiste(s, Rect.fromLTRB(-1.7, 0.1, 1.7, r.bottom - 0.1), const Color(0xFF8E6A40));
      _kiste(s, Rect.fromLTRB(1.9, -0.3, 5.4, r.bottom - 0.1), const Color(0xFFB08650));
      _kiste(s, const Rect.fromLTRB(-5.9, -2.5, -3.4, -0.2), const Color(0xFF8E6A40));
      _kiste(s, const Rect.fromLTRB(3.3, -2.8, 6, -0.3), const Color(0xFF9A7446));
      _kiste(s, const Rect.fromLTRB(3.7, -4.7, 5.6, -2.8), const Color(0xFFB08650));
    },
    Geste.schwitzen,
  ),
  'uebergang': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF3A3F46), const Color(0xFF55585C));
      _fenster(s, Rect.fromLTRB(-3, math.max(-9, r.top + 0.8), 3, 0.9), schnee: true, mond: true, kreuz: 1, rahmen: const Color(0xFF5A6068));
      // Der Faltenbalg zwischen zwei Wagen.
      for (final seite in const [-1.0, 1.0]) {
        for (var i = 0; i < 9; i++) {
          final x = seite * (3.6 + i * 0.95);
          if (x < r.left - 0.5 || x > r.right + 0.5) break;
          s.koerper(_eck(x - 0.5, r.top, x + 0.5, r.bottom), i.isEven ? const Color(0xFF4A3F38) : const Color(0xFF2C2622), h: 0, kante: 0.05);
        }
      }
      _ecken(s, r);
    },
    (s, r) {
      for (final x in const [-3.4, 3.4]) {
        s.metall(_eck(x - 0.2, -1.4, x + 0.2, r.bottom - 0.2, 0.1), const Color(0xFFB08A3C));
      }
      s.strang(
        Path()
          ..moveTo(-3.4, -1)
          ..quadraticBezierTo(0, 1.3, 3.4, -1),
        const Color(0xFFC9A85A),
        0.34,
      );
      s.koerper(_eck(-3.6, 1.2, 3.6, r.bottom - 0.1, 0.1), const Color(0xFF6A6E72), h: 0.2);
      for (var x = -3.2; x < 3.4; x += 0.7) {
        s.strich(Offset(x, 1.35), Offset(x + 0.4, r.bottom - 0.25), const Color(0xFF44484C), 0.12);
      }
    },
    Geste.schnuppern,
    licht: const Offset(0, -7),
  ),
  'schreibabteil': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF7A4A2E), const Color(0xFF4A3A3A), _Muster.bretter);
      _fenster(s, Rect.fromLTRB(math.min(2.6, r.right - 4.8), -7.4, math.min(6.8, r.right - 0.8), -2.4), schnee: true, kreuz: 1, rahmen: _messing);
      _ding(s, 'koffer', Offset(r.left + 2.2, -6.4), 2);
      s.strich(Offset(r.left + 0.5, -6.35), Offset(r.left + 4, -6.35), _messing, 0.22);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.6, 4.6, const Color(0xFF8A5430), r);
      _ding(s, 'schreibmaschine', const Offset(0, 0.15), 2.7);
      for (final (y, w) in const [(0.0, -0.06), (-0.25, 0.05), (-0.5, -0.02)]) {
        s.koerper(gedreht(_eck(-1, -0.12, 1, 0.12), w, Offset(-3.4, y)), const Color(0xFFF3ECDA), h: 0.05, kante: 0.04);
      }
      _ding(s, 'farbband', const Offset(3.5, 0.1), 1.2);
    },
    Geste.tippen,
    licht: const Offset(-3, -6),
  ),
  'etagenbett': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF7A4A2E), const Color(0xFF4A3A3A), _Muster.bretter);
      _kissen(s, -2.5);
      s
        ..koerper(_eck(r.left, -8.6, r.right, -7.7, 0.2), const Color(0xFFE6DAC0), h: 0.5)
        ..koerper(_eck(r.left, -7.9, r.right, -7.3, 0.1), const Color(0xFF6A3E24), h: 0.6);
      final x = r.right - 2.2;
      for (final a in [x - 0.8, x + 0.8]) {
        s.metall(_eck(a - 0.14, r.top, a + 0.14, r.bottom), _messing, h: 0.2);
      }
      for (var y = -6.4; y < 1.5; y += 1.5) {
        s.metall(_eck(x - 0.8, y - 0.13, x + 0.8, y + 0.13), _messing, h: 0.15);
      }
      _ecken(s, r);
    },
    (s, r) => _decke(s, const Color(0xFF7A3F3A), r, b: 5),
    Geste.schlafen,
    licht: const Offset(-4, -5),
  ),
  'abteil': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF8A6A3A), const Color(0xFF5A3A44), _Muster.bretter);
      final b = math.min(5.6, r.width / 2 - 1);
      _fenster(s, Rect.fromLTRB(-b, -7.6, b, -1.2), schnee: true, kreuz: 2, rahmen: _messing);
      _vorhang(s, -b - 0.6, -b + 1.5, -8, -0.6, const Color(0xFF3F5E6E));
      _vorhang(s, b - 1.5, b + 0.6, -8, -0.6, const Color(0xFF3F5E6E), links: false);
      _ecken(s, r);
    },
    (s, r) {
      s
        ..koerper(_eck(-5, 0.2, 5, r.bottom - 0.2, 0.3), const Color(0xFF5E3520), h: 0.3)
        ..koerper(_eck(-5.2, -0.3, 5.2, 1.2, 0.5), const Color(0xFFE9DEC8), h: 0.25)
        ..koerper(_eck(-1.4, -0.35, 5.25, 1.4, 0.5), const Color(0xFF4F7284), h: 0.1);
      s.koerper(Stift.weich(const [Offset(-5, -0.6), Offset(-3.6, -1.2), Offset(-2.2, -0.7), Offset(-2.3, 0.3), Offset(-4.8, 0.4)]), const Color(0xFFF6F0E2), h: 0.15);
    },
    Geste.ohr,
    licht: const Offset(0, -8),
  ),
  'sofa': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF3F5A58), const Color(0xFF6A3F34), _Muster.karo);
      _fenster(s, Rect.fromLTRB(r.left + 0.9, -7.6, r.left + 4.6, -3.2), schnee: true, kreuz: 1, rahmen: _messing);
      final x = r.right - 1.7;
      s
        ..strich(Offset(x, 1), Offset(x, -5), _messing, 0.26)
        ..koerper(vieleck([Offset(x - 0.7, -7), Offset(x + 0.7, -7), Offset(x + 1.5, -4.9), Offset(x - 1.5, -4.9)]), const Color(0xFFF0C98A), h: 0.15);
      const f = Color(0xFF8A3A44);
      s.koerper(Stift.weich(const [Offset(-5.6, 1.4), Offset(-5.4, -3), Offset(-3, -4.2), Offset(0, -4.6), Offset(3, -4.2), Offset(5.4, -3), Offset(5.6, 1.4)]), f, h: 0.4);
      for (var x = -4.0; x <= 4; x += 1.6) {
        for (final y in const [-3.0, -1.6]) {
          s.kreis(Offset(x + (y < -2 ? 0 : 0.8), y), 0.14, ton(f, -0.5));
        }
      }
      _ecken(s, r);
    },
    (s, r) {
      const f = Color(0xFF8A3A44);
      s
        ..koerper(_eck(-5.4, 0.1, 5.4, r.bottom - 0.2, 0.5), f, h: 0.3)
        ..koerper(_eck(-6.4, -1.5, -4.4, r.bottom - 0.2, 0.9), ton(f, 0.08), h: 0.3)
        ..koerper(_eck(4.4, -1.5, 6.4, r.bottom - 0.2, 0.9), ton(f, 0.08), h: 0.3);
      _ding(s, 'teetasse', const Offset(3.4, 0.2), 1.3);
      s.koerper(vieleck(const [Offset(-1.8, -0.1), Offset(-1.6, -0.9), Offset(0, -0.6), Offset(1.6, -0.9), Offset(1.8, -0.1)]), const Color(0xFFF1E6CC), h: 0.1, kante: 0.06);
    },
    Geste.lesen,
    licht: const Offset(4.5, -5),
  ),
  // Ein Zeltlager.
  'zeichenzelt': Raumbild(
    (s, r) {
      _zelt(s, r, const Color(0xFFD9C08A));
      // Das Grammophon: Kasten, Arm und der große Trichter.
      final x = math.min(4.4, r.right - 2.2);
      s
        ..koerper(_eck(x - 1.3, -1.2, x + 1.3, 1, 0.1), _holz, h: 0.3)
        ..linie(
          Path()
            ..moveTo(x + 0.6, -1.3)
            ..quadraticBezierTo(x + 1.4, -3, x + 0.2, -3.6),
          _messing,
          0.36,
        )
        ..koerper(Stift.weich([Offset(x + 0.5, -3.4), Offset(x - 2.6, -5.9), Offset(x - 2.2, -6.9), Offset(x - 0.6, -7.2), Offset(x + 1.2, -6.4), Offset(x + 0.8, -3.6)]), const Color(0xFFD8A84A), h: 0.3)
        ..koerper(gedreht(ovalPfad(Offset.zero, 3.8, 1.9), -0.12, Offset(x - 0.9, -6.2)), const Color(0xFF7A4A20), h: 0);
      for (final (i, y) in const [-6.6, -4.4].indexed) {
        s
          ..papier(gedreht(_eck(-1, -0.8, 1, 0.8), 0.05 - 0.1 * i, Offset(r.left + 1.9, y)), const Color(0xFFF1E6CC), fasern: 6)
          ..linie(ovalPfad(Offset(r.left + 1.9, y), 0.8, 1), const Color(0xFF2B2622), 0.1);
      }
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4, 3.6, _hell, r);
      s.papier(gedreht(_eck(-1.7, -0.3, 1.7, 0.25), -0.03, const Offset(0, -0.1)), const Color(0xFFF7F0DE), fasern: 6);
      _ding(s, 'bleistift', const Offset(-2.7, 0), 0.34);
      _ding(s, 'tintenfass', const Offset(2.8, 0), 1.2);
    },
    Geste.malen,
    licht: const Offset(-3.4, -8),
  ),
  'teezelt': Raumbild(
    (s, r) {
      _zelt(s, r, const Color(0xFFC98A5A));
      final t = _eck(math.max(r.left + 0.6, -7), -6.8, math.max(r.left + 0.6, -7) + 3, -0.4);
      s.koerper(t, const Color(0xFF7A2F3A), h: 0.2);
      final b = t.getBounds();
      for (var i = 0; i < 4; i++) {
        s.linie(vieleck([b.center + Offset(0, -2.6 + i * 0.6), b.center + Offset(1.2 - i * 0.28, 0), b.center + Offset(0, 2.6 - i * 0.6), b.center + Offset(-1.2 + i * 0.28, 0)]), i.isEven ? const Color(0xFFE2B45A) : const Color(0xFF3F6A6A), 0.18);
      }
      final x = math.min(4.6, r.right - 1.8);
      s
        ..metall(Stift.weich([Offset(x - 1.2, -0.6), Offset(x - 1.4, -2.4), Offset(x - 0.6, -3.6), Offset(x + 0.6, -3.6), Offset(x + 1.4, -2.4), Offset(x + 1.2, -0.6)]), _messing)
        ..metall(_eck(x - 0.3, -4.4, x + 0.3, -3.4, 0.1), _messing)
        ..koerper(_eck(x - 1.6, -0.6, x + 1.6, 1, 0.1), _holz, h: 0.2);
      _ecken(s, r);
    },
    (s, r) {
      for (final (x, f) in const [(-4.0, Color(0xFF3F6A6A)), (4.0, Color(0xFFD9A93C))]) {
        s.koerper(Stift.weich([Offset(x - 1.9, 0.6), Offset(x, 0.1), Offset(x + 1.9, 0.6), Offset(x + 1.8, 2), Offset(x, 2.3), Offset(x - 1.8, 2)]), f, h: 0.3);
      }
      s.metall(ovalPfad(const Offset(0, 0.4), 5.8, 1.3), const Color(0xFFC08A3C));
      _ding(s, 'teetasse', const Offset(-1.4, 0.3), 1.2);
      _ding(s, 'teetasse', const Offset(1.4, 0.3), 1.2);
    },
    Geste.trinken,
    licht: const Offset(-3.4, -8),
  ),
  'generatorzelt': Raumbild(
    (s, r) {
      _zelt(s, r, const Color(0xFF9AA07A));
      final x = math.min(4.6, r.right - 2.6);
      s
        ..koerper(_eck(x - 2.4, -3, x + 2.4, 0.9, 0.3), const Color(0xFF4F6B5A), h: 0.3)
        ..metall(kreisPfad(Offset(x - 0.6, -2.9), 1.9), const Color(0xFF7A7E84))
        ..linie(kreisPfad(Offset(x - 0.6, -2.9), 1.2), const Color(0xFF3A3E44), 0.2)
        ..kreis(Offset(x - 0.6, -2.9), 0.4, const Color(0xFFB9493E))
        ..metall(_eck(x + 1.3, -5.6, x + 1.9, -2.8, 0.1), const Color(0xFF6A6E74));
      for (var i = 0; i < 6; i++) {
        final w = i * math.pi / 3;
        s.strich(Offset(x - 0.6, -2.9) + Offset(math.cos(w), math.sin(w)) * 0.4, Offset(x - 0.6, -2.9) + Offset(math.cos(w), math.sin(w)) * 1.6, const Color(0xFF3A3E44), 0.2);
      }
      s.linie(
        Path()
          ..moveTo(x - 2.4, -1)
          ..cubicTo(x - 5, 1.4, r.left + 3, -1, r.left, 0.2),
        const Color(0xFF231C18),
        0.24,
      );
      _ecken(s, r);
    },
    (s, r) {
      _kiste(s, Rect.fromLTRB(-3.4, 0, 2.6, r.bottom - 0.2), const Color(0xFF7A6A4A), kreuz: false);
      _ding(s, 'schraubenschluessel', const Offset(-1.9, 0.1), 0.7);
      _ding(s, 'schraube', const Offset(1.4, 0.1), 0.6);
    },
    Geste.kurbeln,
    licht: const Offset(-3.4, -8),
  ),
  'funkzelt': Raumbild(
    (s, r) {
      _zelt(s, r, const Color(0xFFB4A06A));
      s.linie(
        Path()
          ..moveTo(r.right, r.top + 0.4)
          ..lineTo(r.right - 2.4, -4.4),
        const Color(0xFF1F1A16),
        0.12,
      );
      final x = math.min(4, r.right - 2.6);
      s.koerper(_eck(x - 2.3, -4.8, x + 2.3, 0.6, 0.25), const Color(0xFF4A4E44), h: 0.3);
      for (final (dx, dy, g) in const [(-1.2, -3.6, 0.8), (1.1, -3.6, 0.8), (0.0, -1.7, 0.55)]) {
        s
          ..kreis(Offset(x + dx, dy), g, const Color(0xFFF0E2B4))
          ..linie(kreisPfad(Offset(x + dx, dy), g), const Color(0xFF1F1A16), 0.14)
          ..strich(Offset(x + dx, dy + g * 0.3), Offset(x + dx + g * 0.5, dy - g * 0.5), const Color(0xFFB03A2E), 0.12);
      }
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.2, 4.2, _hell, r);
      _ding(s, 'notizbuch', const Offset(-2.6, 0.1), 1.1, dreh: 1.4);
      s
        ..koerper(_eck(1.6, -0.35, 3.6, 0.05, 0.1), _holz, h: 0.1)
        ..strich(const Offset(1.9, -0.7), const Offset(3.2, -0.55), _messing, 0.24)
        ..kreis(const Offset(1.9, -0.8), 0.28, const Color(0xFF1F1A16));
    },
    Geste.ohr,
    licht: const Offset(-3.4, -8),
  ),
  'salonzelt': Raumbild(
    (s, r) {
      _zelt(s, r, const Color(0xFFD8B4A0));
      final x = r.left + 2;
      s
        ..koerper(ovalPfad(Offset(x, -4.6), 2.6, 3.8), _messing, h: 0.3)
        ..koerper(ovalPfad(Offset(x, -4.6), 2, 3.2), const Color(0xFF9FB6BE), h: 0, glanz: 0.5)
        ..koerper(_eck(x - 1.5, -1.6, x + 1.5, 1, 0.1), _holz, h: 0.2);
      _ding(s, 'flaeschchen', Offset(x - 0.7, -1.5), 1.1);
      _ding(s, 'puderdose', Offset(x + 0.6, -1.5), 0.8);
      _ecken(s, r);
    },
    (s, r) {
      _seil(s, const Offset(1.2, -1.2), Offset(r.right + 0.2, -1.4));
      for (final x in const [-3.0, 3.0]) {
        s.strich(Offset(-x * 0.9, 0.3), Offset(x, r.bottom - 0.2), _hell, 0.36);
      }
      s.koerper(_eck(-3.6, -0.1, 3.6, 0.7, 0.3), const Color(0xFFA85A5A), h: 0.3);
    },
    Geste.ziehen,
    licht: const Offset(-3.4, -8),
  ),
  'amtszelt': Raumbild(
    (s, r) {
      _zelt(s, r, const Color(0xFFC8C49A));
      final x = math.min(4.6, r.right - 2);
      s
        ..papier(_eck(x - 1.7, -7, x + 1.7, -3.4), const Color(0xFFEADDB8), fasern: 10)
        ..linie(
          Path()
            ..moveTo(x - 1.2, -4)
            ..cubicTo(x - 0.4, -6.4, x + 0.4, -3.8, x + 1.2, -6.2),
          const Color(0xFF4F7A8A),
          0.24,
        );
      _ding(s, 'koffer', Offset(x, 1), 2.4, farbe: const Color(0xFF5A5040));
      _ecken(s, r);
    },
    (s, r) {
      _seil(s, Offset(r.left - 0.2, -1.4), const Offset(-1.2, -1.2));
      _tisch(s, -2.8, 4.2, _holz, r);
      _ding(s, 'stempel', const Offset(3.2, 0), 1.6);
      s.papier(gedreht(_eck(-1.2, -0.2, 1.2, 0.2), 0.04, const Offset(0.9, 0)), const Color(0xFFF3EAD2), fasern: 4);
    },
    Geste.zaehlen,
    licht: const Offset(-3.4, -8),
  ),
  'vorratszelt': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFB9A070), const Color(0xFFB08A54), _Muster.stoff);
      _ding(s, 'sack', Offset(r.left + 2, 1), 3.4);
      _kiste(s, Rect.fromLTRB(r.right - 3.2, -2.4, r.right - 0.3, 1), const Color(0xFF9A7446));
      _ecken(s, r);
    },
    (s, r) {
      // Der Tisch steht über ihm.
      for (final x in const [-4.6, 4.6]) {
        s.koerper(_eck(x - 0.35, -8.6, x + 0.35, r.bottom - 0.2), _holz, h: 0.3);
      }
      s.koerper(_eck(-5.6, -9.2, 5.6, -8.3, 0.1), _hell, h: 0.6);
      _ding(s, 'tonkrug', Offset(-2.6, r.bottom - 0.2), 2.8);
      s.koerper(Stift.weich([const Offset(-1.8, 0.7), const Offset(1, 0.1), const Offset(3.9, 0.6), Offset(4, r.bottom - 0.1), Offset(-1.8, r.bottom - 0.1)]), const Color(0xFF6A7A5A), h: 0.3);
    },
    Geste.frieren,
    licht: const Offset(0, -9),
  ),
  'pressezelt': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFCBB88C), const Color(0xFFB08A54), _Muster.stoff);
      _ding(s, 'zeitung', Offset(r.left + 2.2, -3.4), 2.6);
      _ding(s, 'schreibmaschine', Offset(r.right - 2.2, 0.8), 2.6);
      _ecken(s, r);
    },
    (s, r) {
      // Darüber das Feldbett: Stoff, der durchhängt, und gekreuzte Beine.
      s.koerper(Stift.weich(const [Offset(-6, -9.4), Offset(6, -9.4), Offset(5.4, -8.6), Offset(0, -7.9), Offset(-5.4, -8.6)]), const Color(0xFF7A8460), h: 0.5);
      for (final x in const [-5.0, 5.0]) {
        s
          ..strich(Offset(x - 0.9, -8.6), Offset(x + 0.9, r.bottom - 0.2), _hell, 0.4)
          ..strich(Offset(x + 0.9, -8.6), Offset(x - 0.9, r.bottom - 0.2), ton(_hell, -0.15), 0.4);
      }
      s.koerper(_eck(-3.6, 0.1, 3.6, r.bottom - 0.3, 0.2), const Color(0xFF8A6A48), h: 0.3);
      s.papier(gedreht(_eck(-1.7, -0.35, 1.7, 0.35), -0.03, const Offset(0.2, 0.1)), const Color(0xFFF7F0DE), fasern: 6);
      s.schrift(const Rect.fromLTRB(-1.2, -0.2, 1.4, 0.4), 2, const Color(0xFF2A3350), breite: 0.07);
    },
    Geste.schreiben,
    licht: const Offset(0, -9),
  ),
  // Ein Schlosskeller.
  'bogentuer': Raumbild(
    (s, r) {
      _raum(s, r, _stein, const Color(0xFF6A625A), _Muster.stein);
      final b = math.min(3.6, r.width / 2 - 1.4);
      Path bogen(double g) => Path()
        ..moveTo(-b - g, 0.9)
        ..lineTo(-b - g, -4.6)
        ..arcToPoint(Offset(b + g, -4.6), radius: Radius.circular(b + g))
        ..lineTo(b + g, 0.9)
        ..close();
      s
        ..koerper(bogen(0.8), const Color(0xFF9A948A), h: 0.3)
        ..koerper(bogen(0), const Color(0xFF5E3C24), h: 0);
      for (var x = -b + 1; x < b; x += 1) {
        s.strich(Offset(x, -4.6 - math.sqrt(math.max(0, b * b - x * x)) + 0.2), Offset(x, 0.8), const Color(0x66201208), 0.12);
      }
      for (final y in const [-4.2, -0.8]) {
        s.strich(Offset(-b, y), Offset(b, y), const Color(0xFF2C2C30), 0.36);
      }
      _ecken(s, r);
    },
    (s, r) {
      s.koerper(_eck(-4.4, 0, 4.4, r.bottom - 0.2, 0.2), const Color(0xFF7A746A), h: 0.3);
      s.koerper(_eck(-4.7, -0.3, 4.7, 0.4, 0.15), const Color(0xFF9A948A), h: 0.2);
      _ding(s, 'kerze', const Offset(-3.4, -0.1), 2.2);
      _ding(s, 'schluesselbund', const Offset(3, 0.2), 1.3);
    },
    Geste.klopfen,
    licht: const Offset(-3.4, -2.6),
  ),
  'eiskuebel': Raumbild(
    (s, r) {
      _raum(s, r, _stein, const Color(0xFF6A625A), _Muster.stein);
      _regal(s, Rect.fromLTRB(r.left + 0.6, -6.4, r.left + 4, -1.4), 2, _glaeser);
      _haengelampe(s, Offset(math.min(3.6, r.right - 2), r.top + 1.4), const Color(0xFF3A3A3E));
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.4, 4.4, _dunkel, r);
      s
        ..metall(vieleck(const [Offset(1, -2.2), Offset(4, -2.2), Offset(3.5, 0), Offset(1.5, 0)]), const Color(0xFFC4C8CC))
        ..metall(ovalPfad(const Offset(2.5, -2.2), 3, 0.7), const Color(0xFF9AA0A8), h: 0);
      for (final (x, y, w) in const [(1.7, -2.5, 0.2), (2.5, -2.8, -0.3), (3.3, -2.5, 0.5)]) {
        s.glas(gedreht(_eck(-0.45, -0.45, 0.45, 0.45, 0.12), w, Offset(x, y)), const Color(0xFFBFE0EE), h: 0.05, dichte: 0.6);
      }
    },
    Geste.graben,
    licht: const Offset(3.6, -7),
  ),
  'buffet': Raumbild(
    (s, r) {
      _raum(s, r, _stein, const Color(0xFF6A625A), _Muster.stein);
      _vorhang(s, r.left + 0.2, r.left + 3, r.top, 0.8, const Color(0xFF5E3A5C));
      _vorhang(s, r.right - 3, r.right - 0.2, r.top, 0.8, const Color(0xFF5E3A5C), links: false);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -5, 5, _holz, r, tuch: const Color(0xFFF1EBDD));
      _ding(s, 'torte', const Offset(-3.3, 0.1), 2);
      _ding(s, 'leuchter', const Offset(3.4, 0), 2.2);
    },
    Geste.blick,
    licht: const Offset(3.4, -2.4),
  ),
  'kaminbank': Raumbild(
    (s, r) {
      _raum(s, r, _stein, const Color(0xFF6A625A), _Muster.stein);
      final x = math.min(3.6, r.right - 3.2);
      s
        ..koerper(_eck(x - 2.8, -5.4, x + 2.8, 1, 0.1), const Color(0xFFA39C90), h: 0.3)
        ..koerper(_eck(x - 3.2, -6, x + 3.2, -5.2, 0.1), const Color(0xFFB8B1A4), h: 0.3)
        ..koerper(_eck(x - 1.9, -4, x + 1.9, 1, 0.6), const Color(0xFF1C1512), h: 0)
        ..hauch(Offset(x, -0.4), 2.8, const Color(0xE6FF9A3C));
      for (final (dx, h) in const [(-0.9, 2.2), (0.0, 3.0), (0.9, 2.0)]) {
        s.c.drawPath(
          Path()
            ..moveTo(x + dx - 0.6, 0.6)
            ..quadraticBezierTo(x + dx - 0.7, -h * 0.4, x + dx + 0.1, 0.5 - h)
            ..quadraticBezierTo(x + dx + 0.8, -h * 0.3, x + dx + 0.6, 0.6)
            ..close(),
          Paint()..color = dx == 0 ? const Color(0xFFFFE08A) : const Color(0xFFFFB04A),
        );
      }
      _ding(s, 'scheit', Offset(x, 1), 0.9);
      _ecken(s, r);
    },
    (s, r) {
      for (final x in const [-3.4, 3.4]) {
        s.koerper(_eck(x - 0.4, 0.4, x + 0.4, r.bottom - 0.2), _dunkel, h: 0.2);
      }
      s.koerper(_eck(-4.6, -0.1, 4.6, 0.7, 0.15), _holz, h: 0.35);
    },
    Geste.heiss,
    licht: const Offset(3.6, -1.4),
  ),
  // Ein Fernsehstudio.
  'regie': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF3F4A56), const Color(0xFF3A3A40));
      final n = math.max(3, (r.width / 4.4).floor()), w = (r.width - 1) / n;
      for (var i = 0; i < n; i++) {
        final m = Offset(r.left + 0.5 + w * (i + 0.5), -6);
        s
          ..koerper(_eck(m.dx - w * 0.44, m.dy - 1.7, m.dx + w * 0.44, m.dy + 1.7, 0.4), const Color(0xFF5E5248), h: 0.25)
          ..koerper(_eck(m.dx - w * 0.36, m.dy - 1.35, m.dx + w * 0.36, m.dy + 1.25, 0.6), const Color(0xFF9FC4C8), h: 0, glanz: 0.5);
        for (var y = -1.1; y < 1.1; y += 0.4) {
          s.strich(m + Offset(-w * 0.3, y), m + Offset(w * 0.3, y), const Color(0x4D1F3A40), 0.1);
        }
      }
      _ecken(s, r);
    },
    (s, r) {
      s.koerper(vieleck([const Offset(-5.2, -0.4), const Offset(5.2, -0.4), Offset(5.8, r.bottom - 0.2), Offset(-5.8, r.bottom - 0.2)]), const Color(0xFF6A6E74), h: 0.3);
      for (var i = 0; i < 9; i++) {
        final x = -4.4 + i * 1.1, y = 0.4 + (i * 7 % 5) * 0.2;
        s
          ..strich(Offset(x, 0.2), Offset(x, 1.7), const Color(0xFF26282C), 0.14)
          ..koerper(_eck(x - 0.28, y, x + 0.28, y + 0.4, 0.08), i % 3 == 0 ? const Color(0xFFD9A93C) : const Color(0xFFEDE6D6), h: 0.1, kante: 0.04);
      }
      _ding(s, 'mikrofon', const Offset(3.6, 0.2), 2.4);
    },
    Geste.zaehlen,
    licht: const Offset(0, -6),
  ),
  'kamera': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF33363E), const Color(0xFF45454A));
      for (final x in [r.left + 2, r.right - 2]) {
        s
          ..strich(Offset(x, r.top), Offset(x, r.top + 1.4), const Color(0xFF17171A), 0.24)
          ..koerper(vieleck([Offset(x - 0.7, r.top + 1.2), Offset(x + 0.7, r.top + 1.2), Offset(x + 1.1, r.top + 2.6), Offset(x - 1.1, r.top + 2.6)]), const Color(0xFF55565C), h: 0.2)
          ..hauch(Offset(x, r.top + 2.8), 2.2, const Color(0x99FFF0B8));
      }
      s.linie(
        Path()
          ..moveTo(r.left, 0.4)
          ..cubicTo(-4, 1.4, 2, -0.4, r.right, 0.7),
        const Color(0xFF15120F),
        0.3,
      );
      _ecken(s, r);
    },
    (s, r) {
      // Die große Kamera steht zwischen dir und ihm.
      s
        ..koerper(_eck(1.3, -2.6, 5.6, 0.4, 0.3), const Color(0xFF7A8088), h: 0.4)
        ..koerper(_eck(1.9, -3.7, 4.4, -2.5, 0.2), const Color(0xFF5E636A), h: 0.2)
        ..koerper(_eck(-0.6, -2, 1.4, -0.3, 0.2), const Color(0xFF2C2E33), h: 0.3)
        ..koerper(ovalPfad(const Offset(-0.6, -1.15), 0.8, 1.9), const Color(0xFF8FB0C0), h: 0, glanz: 0.6)
        ..kreis(const Offset(5, -2.1), 0.24, const Color(0xFFE0483A))
        ..strich(const Offset(3.4, 0.3), Offset(1.4, r.bottom - 0.2), const Color(0xFF3A3C42), 0.5)
        ..strich(const Offset(3.4, 0.3), Offset(5.4, r.bottom - 0.2), const Color(0xFF3A3C42), 0.5);
      s.koerper(_eck(-4.8, 0.2, -0.4, r.bottom - 0.2, 0.2), const Color(0xFF4A4C52), h: 0.3);
    },
    Geste.kurbeln,
    licht: const Offset(-4, -7),
  ),
  'maske': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFB98A86), const Color(0xFF7A5A52), _Muster.streifen);
      final b = math.min(4.6, r.width / 2 - 1.2);
      s
        ..koerper(_eck(-b, -8.2, b, -0.6, 0.3), const Color(0xFFE9DEC8), h: 0.3)
        ..koerper(_eck(-b + 0.9, -7.4, b - 0.9, -0.6, 0.1), const Color(0xFFA9C0C6), h: 0, glanz: 0.5);
      for (var i = 0; i < 9; i++) {
        final o = i < 3 ? Offset(-b + 0.45, -1.8 - i * 2.4) : (i < 6 ? Offset(b - 0.45, -1.8 - (i - 3) * 2.4) : Offset(-b * 0.5 + (i - 6) * b * 0.5, -7.8));
        s
          ..hauch(o, 1.1, const Color(0x99FFF0B8))
          ..kreis(o, 0.34, const Color(0xFFFFF6D8));
      }
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.8, 4.8, const Color(0xFFE2D3BC), r);
      _ding(s, 'puderdose', const Offset(-3.6, 0.1), 1.1);
      _ding(s, 'lippenstift', const Offset(-2.1, 0.1), 1.3);
      _ding(s, 'peruecke', const Offset(3.4, 0.1), 2.6);
    },
    Geste.schminken,
    licht: const Offset(0, -7.4),
  ),
  'kieskiste': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF5A5048), const Color(0xFF45403A), _Muster.bretter);
      _ding(s, 'donnerblech', Offset(r.left + 2.2, -1.6), 5);
      _ding(s, 'glocke', Offset(r.right - 1.8, -4.6), 1.9);
      s.strich(Offset(r.right - 3, -4.5), Offset(r.right - 0.6, -4.5), _holz, 0.3);
      _ecken(s, r);
    },
    (s, r) {
      final kies = Stift.weich([const Offset(-5, 0.4), const Offset(-2.4, -0.5), const Offset(0, -0.1), const Offset(2.4, -0.6), const Offset(5, 0.4), const Offset(5, 1.4), const Offset(-5, 1.4)]);
      s
        ..koerper(kies, const Color(0xFFA8A092), h: 0.2)
        ..koernung(kies, 260, const Color(0xFFD6CFC0), const Color(0xFF6A6358), r: 0.13);
      s.koerper(_eck(-5.4, 0.7, 5.4, r.bottom - 0.2, 0.1), const Color(0xFF8A6238), h: 0.3);
      for (final x in const [-4.8, 4.8]) {
        s.kreis(Offset(x, 1.4), 0.16, const Color(0xFF3A3A3E));
      }
      _ding(s, 'mikrofon', const Offset(4.3, 0.4), 3);
    },
    Geste.reiten,
    licht: const Offset(0, -8),
  ),
  'punkt': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF6A2F34), const Color(0xFF6A5038), _Muster.stoff);
      s.c.drawPath(
        vieleck([Offset(-0.8, r.top - 1), Offset(0.8, r.top - 1), Offset(5.4, r.bottom), Offset(-5.4, r.bottom)]),
        Paint()..shader = ui.Gradient.linear(Offset(0, r.top), Offset(0, r.bottom), const [Color(0xB3FFF3C8), Color(0x33FFF3C8)]),
      );
      _ecken(s, r);
    },
    (s, r) {
      s
        ..koerper(_eck(r.left, 0.3, r.right, r.bottom), const Color(0xFF7A5C40), h: 0.2)
        ..c.drawOval(Rect.fromCenter(center: const Offset(0, 1.2), width: 9, height: 1.4), Paint()..color = const Color(0x66FFF3C8))
        ..strich(const Offset(-0.9, 0.8), const Offset(0.9, 1.6), const Color(0xFFF6F2E6), 0.34)
        ..strich(const Offset(0.9, 0.8), const Offset(-0.9, 1.6), const Color(0xFFF6F2E6), 0.34);
      for (var x = r.left + 1; x < r.right; x += 2) {
        if (x.abs() > 3) s.kreis(Offset(x, r.bottom - 0.4), 0.3, const Color(0xFFFFE9A8));
      }
    },
    Geste.laut,
    licht: const Offset(0, -8),
  ),
  // Ein Mietshaus, in dem man alles hört.
  'keksdose': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFC9B27E), const Color(0xFF7A5A40), _Muster.streifen);
      _fenster(s, Rect.fromLTRB(math.min(2.8, r.right - 4.6), -7.2, math.min(6.4, r.right - 0.9), -2.6), schnee: true, kreuz: 2);
      _regal(s, Rect.fromLTRB(r.left + 0.5, -6.6, r.left + 3.8, -3.2), 1, _glaeser);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.4, 4.4, _holz, r, tuch: const Color(0xFF8FA6B8));
      _ding(s, 'blechdose', const Offset(-1, 0.1), 1.9);
      _ding(s, 'kuchenstueck', const Offset(2.7, 0.2), 1.3);
    },
    Geste.essen,
    licht: const Offset(0, -8),
  ),
  'klavier': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF7E6A86), const Color(0xFF6A4632), _Muster.karo);
      _bild(s, Offset(r.right - 2.2, -6.2), 2.4, 3, const Color(0xFF8A9A7A));
      _ding(s, 'bueste', Offset(r.left + 1.8, -2.2), 3);
      s.koerper(_eck(r.left + 0.6, -2.3, r.left + 3, 1, 0.1), _holz, h: 0.2);
      _ecken(s, r);
    },
    (s, r) {
      s
        ..koerper(_eck(-5.4, -0.9, 5.4, r.bottom - 0.2, 0.15), const Color(0xFF2C1C16), h: 0.4)
        ..koerper(_eck(-5, -0.7, 5, 0.6, 0.05), const Color(0xFFF6F1E2), h: 0);
      for (var i = 1; i < 14; i++) {
        final x = -5 + i * 10 / 14;
        s.strich(Offset(x, -0.7), Offset(x, 0.6), const Color(0xFF8A8272), 0.06);
        if (i % 7 != 3 && i % 7 != 0) s.koerper(_eck(x - 0.2, -0.7, x + 0.2, 0.1), const Color(0xFF17120F), h: 0.05, kante: 0);
      }
    },
    Geste.tippen,
    licht: const Offset(0, -8),
  ),
  'praxis': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFA9C0B8), const Color(0xFF8A8A84), _Muster.kachel);
      // Der Mitbewohner, der nie widerspricht, mit rotem Schal.
      final x = math.min(4.4, r.right - 1.8);
      const b = Color(0xFFF3ECDA);
      s
        ..strich(Offset(x + 1, r.top + 0.4), Offset(x + 1, 1), const Color(0xFF6A6E74), 0.2)
        ..koerper(ovalPfad(Offset(x, -6.6), 1.7, 1.9), b, h: 0.2)
        ..koerper(_eck(x - 0.5, -6, x + 0.5, -5.3, 0.2), b, h: 0)
        ..kreis(Offset(x - 0.36, -6.6), 0.28, const Color(0xFF2A2622))
        ..kreis(Offset(x + 0.36, -6.6), 0.28, const Color(0xFF2A2622))
        ..strich(Offset(x, -5), Offset(x, -1), b, 0.34);
      for (var i = 0; i < 4; i++) {
        final y = -4.1 + i * 0.62, w = 1.3 - i * 0.12;
        s.linie(
          Path()
            ..moveTo(x - w, y + 0.3)
            ..quadraticBezierTo(x, y - 0.4, x + w, y + 0.3),
          b,
          0.26,
        );
      }
      s
        ..linie(ovalPfad(Offset(x, -1), 1.5, 0.8), b, 0.34)
        ..koerper(_eck(x - 1.1, -5.2, x + 1.1, -4.5, 0.3), const Color(0xFFC0583C), h: 0.1)
        ..koerper(gedreht(_eck(-0.3, 0, 0.3, 1.8, 0.1), 0.12, Offset(x - 0.6, -4.7)), const Color(0xFFC0583C), h: 0.1);
      _ding(s, 'aushang', Offset(r.left + 2, -4), 3);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.4, 4.2, const Color(0xFFE4E0D4), r);
      _ding(s, 'flaeschchen', const Offset(-3.4, 0.1), 1.5);
      _ding(s, 'notizbuch', const Offset(2.4, 0.1), 1.1, dreh: 1.4);
    },
    Geste.gross,
    licht: const Offset(-3, -8),
  ),
  'radiozimmer': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF4F6E7A), const Color(0xFF6A5040), _Muster.karo);
      for (final (i, x) in [r.left + 1.6, r.left + 3.6, r.right - 2].indexed) {
        s.papier(gedreht(_eck(-0.8, -1.1, 0.8, 1.1), const [0.06, -0.08, 0.05][i], Offset(x, -5.8 + i * 0.4)), const [Color(0xFFE8C46A), Color(0xFFD98A6A), Color(0xFFA9C6A0)][i], fasern: 4);
      }
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.6, 4.6, _hell, r);
      s
        ..koerper(_eck(1, -2.3, 4.5, 0, 0.7), const Color(0xFF8A4A2C), h: 0.3)
        ..koerper(_eck(1.4, -1.9, 2.9, -0.4, 0.3), const Color(0xFFD9B878), h: 0)
        ..kreis(const Offset(3.7, -1.5), 0.44, const Color(0xFFF6EBC8))
        ..kreis(const Offset(3.7, -0.6), 0.24, _messing);
      for (var y = -1.7; y < -0.5; y += 0.3) {
        s.strich(Offset(1.6, y), Offset(2.7, y), const Color(0xFF7A5A2C), 0.09);
      }
      _ding(s, 'zeitung', const Offset(-2.8, 0.1), 0.9);
    },
    Geste.telefon,
    licht: const Offset(0, -8),
  ),
  'heizkeller': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF7A6A60), const Color(0xFF55504A), _Muster.stein);
      for (final y in const [-8.0, -7.0]) {
        s.metall(_eck(r.left, y - 0.3, r.right, y + 0.3), const Color(0xFFA06A42), h: 0.25);
      }
      final x = math.min(4.6, r.right - 2.2);
      s
        ..metall(_eck(x - 0.35, -7, x + 0.35, -4.4), const Color(0xFFA06A42))
        ..koerper(_eck(x - 1.9, -4.6, x + 1.9, 1, 0.9), const Color(0xFF3E444A), h: 0.3)
        ..koerper(kreisPfad(Offset(x, -1.6), 0.95), const Color(0xFF241C18), h: 0)
        ..hauch(Offset(x, -1.6), 1.3, const Color(0xE6FF9A3C))
        ..kreis(Offset(x, -3.4), 0.5, const Color(0xFFF0E6CC));
      for (final (dx, was, h) in const [(1.2, 'saege', 1.0), (2.9, 'schraubenzieher', 0.7)]) {
        _ding(s, was, Offset(r.left + dx, -3.6), h);
      }
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.4, 3.8, _holz, r);
      _ding(s, 'schraubenschluessel', const Offset(-2.7, 0.1), 0.8);
      _ding(s, 'schraube', const Offset(-0.6, 0.1), 0.6);
      _ding(s, 'zollstock', const Offset(2, 0.1), 0.8);
    },
    Geste.denken,
    licht: const Offset(4.6, -2),
  ),
  // Ein Verein am See, nachts.
  'strickstuhl': Raumbild(
    (s, r) {
      _nacht(s, r);
      _lichterkette(s, r);
      s
        ..koerper(_eck(-3.4, -5.4, 3.4, 1.2, 0.8), const Color(0xFFB9A070), h: 0.3)
        ..koerper(_eck(-2.9, -4.9, 2.9, 1.2, 0.6), const Color(0xFF6A8A6A), h: 0);
      for (final x in const [-1.7, 0.0, 1.7]) {
        s.strich(Offset(x, -4.8), Offset(x, 1), const Color(0xFFEDE6D2), 0.6);
      }
    },
    (s, r) {
      s
        ..koerper(_eck(-4.3, -0.4, -3, r.bottom - 0.2, 0.3), const Color(0xFFB9A070), h: 0.3)
        ..koerper(_eck(3, -0.4, 4.3, r.bottom - 0.2, 0.3), const Color(0xFFB9A070), h: 0.3);
      final t = Path()
        ..moveTo(-2.4, -0.5)
        ..lineTo(2.2, -0.4)
        ..lineTo(2.8, r.bottom - 0.3)
        ..lineTo(-2.9, r.bottom - 0.2)
        ..close();
      s.koerper(t, const Color(0xFFD98AA0), h: 0.3);
      for (var y = 0.0; y < r.bottom - 0.4; y += 0.42) {
        for (var x = -2.3; x < 2.3; x += 0.5) {
          s.linie(
            Path()
              ..moveTo(x, y)
              ..lineTo(x + 0.18, y + 0.2)
              ..lineTo(x + 0.36, y),
            const Color(0xFFB0627A),
            0.09,
          );
        }
      }
      s
        ..kreis(Offset(4.9, r.bottom - 0.9), 0.8, const Color(0xFFF1EBDD))
        ..linie(Path()..addArc(Rect.fromCircle(center: Offset(4.9, r.bottom - 0.9), radius: 0.5), 0.4, 2.6), const Color(0xFFBDB3A0), 0.1);
    },
    Geste.wickeln,
    licht: const Offset(0, -7),
    draussen: true,
  ),
  'suppentopf': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFC9BC9C), const Color(0xFF8A6A4C), _Muster.kachel);
      _regal(s, Rect.fromLTRB(r.left + 0.5, -7, r.left + 4, -2.6), 2, _glaeser);
      for (final (i, x) in [r.right - 3.6, r.right - 2.2, r.right - 0.9].indexed) {
        s.strich(Offset(x, -7.4), Offset(x, -6), const Color(0xFF4A4038), 0.12);
        _ding(s, const ['kochloeffel', 'bratgabel', 'kochloeffel'][i], Offset(x, -4.8), 0.9, dreh: 1.5);
      }
      _ecken(s, r);
    },
    (s, r) {
      s.koerper(_eck(-4.8, 0.5, 4.8, r.bottom - 0.2, 0.15), const Color(0xFF45464A), h: 0.3);
      s
        ..metall(_eck(-2.6, -1.6, 2.6, 0.6, 0.35), const Color(0xFF9AA0A8))
        ..metall(ovalPfad(const Offset(0, -1.6), 5.2, 0.9), const Color(0xFFC4C8CC), h: 0)
        ..koerper(ovalPfad(const Offset(0, -1.55), 4.5, 0.6), const Color(0xFFD98A3C), h: 0);
      for (final x in const [-3.0, 3.0]) {
        s.linie(Path()..addArc(Rect.fromCircle(center: Offset(x, -0.8), radius: 0.5), x < 0 ? 1.6 : -1.5, 3.1), const Color(0xFF5E636A), 0.26);
      }
    },
    Geste.ruehren,
    licht: const Offset(0, -8),
  ),
  'haengematte': Raumbild(
    (s, r) {
      _nacht(s, r);
      for (final x in [r.left + 0.9, r.right - 0.9]) {
        s.koerper(_eck(x - 0.6, r.top, x + 0.6, 1.4, 0.2), const Color(0xFF5A4230), h: 0.3);
        s.koerper(Stift.weich([Offset(x - 2.2, r.top + 0.4), Offset(x, r.top - 1), Offset(x + 2.2, r.top + 0.4), Offset(x + 1, r.top + 2), Offset(x - 1, r.top + 2)]), const Color(0xFF35523C), h: 0.1, kante: 0);
      }
      _kiste(s, Rect.fromLTRB(r.left + 1.8, -1.6, r.left + 3.8, 0.6), const Color(0xFFE2C274), kreuz: false);
    },
    (s, r) {
      final l = r.left + 1.2, re = r.right - 1.2;
      final m = Path()
        ..moveTo(l, -3.6)
        ..cubicTo(l + r.width * 0.2, 0.2, re - r.width * 0.2, 0.2, re, -3.6)
        ..cubicTo(re - r.width * 0.16, r.bottom + 0.6, l + r.width * 0.16, r.bottom + 0.6, l, -3.6)
        ..close();
      s.koerper(m, const Color(0xFF5A8A9A), h: 0.5);
      s.c
        ..save()
        ..clipPath(m);
      for (var x = l; x < re; x += 1.5) {
        s.strich(Offset(x, -4), Offset(x, 3), const Color(0xFFEDE0B8), 0.4);
      }
      s.c.restore();
      s.linie(m, const Color(0xFF2F4F5A), 0.12);
    },
    Geste.schlafen,
    licht: const Offset(0, -6),
    draussen: true,
  ),
  'kasse': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFB08A58), const Color(0xFF7A5A40), _Muster.bretter);
      _fenster(s, Rect.fromLTRB(-3.4, -8, 3.4, -1.4), mond: true, kreuz: 1);
      _ding(s, 'aushang', Offset(r.right - 1.6, -3.4), 2.6);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.4, 4.4, _holz, r);
      for (final (x, n) in const [(-3.0, 5), (-2.0, 3), (-1.0, 6), (2.4, 4), (3.4, 2)]) {
        for (var i = 0; i < n; i++) {
          s.metall(ovalPfad(Offset(x, -0.05 - i * 0.26), 0.86, 0.32), i.isEven ? _messing : const Color(0xFFB8BCC0), h: 0.05, kante: 0.05);
        }
      }
    },
    Geste.zaehlen,
    licht: const Offset(0, -8),
  ),
  'schreibtisch': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFB08A58), const Color(0xFF7A5A40), _Muster.bretter);
      _regal(s, Rect.fromLTRB(r.left + 0.5, -7, r.left + 4.2, -1.6), 2, _buecher);
      _ding(s, 'pokal', Offset(r.right - 2, -3.6), 2.6);
      s.koerper(_eck(r.right - 3.6, -3.6, r.right - 0.4, -3.2), _holz, h: 0.2);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -4.4, 4.4, _dunkel, r);
      s
        ..papier(gedreht(_eck(-1.7, -0.3, 1.7, 0.3), -0.03, const Offset(0.2, -0.05)), const Color(0xFFF7F0DE), fasern: 6)
        ..schrift(const Rect.fromLTRB(-1.2, -0.25, 1.4, 0.3), 2, const Color(0xFF2A3350), breite: 0.07);
      _ding(s, 'tintenfass', const Offset(-3.2, 0.05), 1.3);
      _ding(s, 'lampe', const Offset(3.2, 0.05), 0.8);
    },
    Geste.schreiben,
    licht: const Offset(0, -8),
  ),
  // Ein Palazzo bei Hochwasser.
  'schreibzimmer': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFFB98676), const Color(0xFF7A4E38), _Muster.streifen);
      _regal(s, Rect.fromLTRB(r.right - 3.4, -7.4, r.right - 0.4, 0.8), 3, _buecher);
      // Das Puppentheater, der Vorhang ist zu.
      final x = r.left + 2.5;
      s
        ..koerper(_eck(x - 2, -0.9, x + 2, 1, 0.1), _dunkel, h: 0.2)
        ..koerper(_eck(x - 2, -5.8, x + 2, -0.9, 0.1), const Color(0xFF8A6A30), h: 0.25)
        ..koerper(vieleck([Offset(x - 2.3, -5.7), Offset(x, -7.6), Offset(x + 2.3, -5.7)]), _messing, h: 0.25)
        ..koerper(_eck(x - 1.5, -5.2, x + 1.5, -1.4), const Color(0xFF8E2F38), h: 0.1);
      for (var i = -2; i <= 2; i++) {
        s.strich(Offset(x + i * 0.6, -5.2), Offset(x + i * 0.6, -1.4), const Color(0x88501420), 0.14);
      }
      _ecken(s, r);
    },
    (s, r) => _ding(s, 'schreibschubladen', Offset(0, r.bottom - 0.1), r.bottom + 2.4),
    Geste.schreiben,
    licht: const Offset(2.4, -4),
  ),
  'musikzimmer': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF7A5C86), const Color(0xFF6A4632), _Muster.streifen);
      final x = r.right - 2.2;
      // Eine Harfe.
      s
        ..strang(Path()..moveTo(x + 1.3, 0.8)..lineTo(x + 1.3, -6.6), _messing, 0.5, h: 0.2)
        ..strang(Path()..moveTo(x + 1.3, -6.6)..cubicTo(x + 0.2, -8.2, x - 0.6, -5.4, x - 1.6, -5.6), _messing, 0.5, h: 0.2)
        ..strang(Path()..moveTo(x - 1.6, -5.6)..quadraticBezierTo(x - 0.6, -1.6, x + 1.2, 0.8), const Color(0xFF9A7034), 0.6, h: 0.2);
      for (var i = 1; i < 7; i++) {
        final t = i / 7;
        s.strich(Offset(x + 1.2 - 2.6 * t, -6.4 + 0.8 * t), Offset(x + 1.2 - 2.2 * t * 0.9, 0.7 - 4.6 * t), const Color(0xCCF6EBCB), 0.06);
      }
      _ding(s, 'besenfigur', Offset(r.left + 2, 1.1), 8.2);
      _ecken(s, r);
    },
    (s, r) {
      // Die Notentruhe, der Deckel steht offen.
      s
        ..koerper(vieleck([Offset(-4.4, 0), Offset(4.4, 0), Offset(4, -1.9), Offset(-4, -1.9)]), ton(_dunkel, 0.12), h: 0.2)
        ..koerper(_eck(-4.5, 0, 4.5, r.bottom - 0.2, 0.1), _dunkel, h: 0.3);
      for (final (x, w) in const [(-2.6, -0.2), (-0.6, 0.12), (1.5, -0.08), (3.0, 0.24)]) {
        final o = Offset(x, -0.2);
        s
          ..papier(gedreht(_eck(-0.8, -0.8, 0.8, 0.7), w, o), const Color(0xFFF1E6CC), fasern: 2)
          ..strich(o + const Offset(-0.5, -0.4), o + const Offset(0.5, -0.4), const Color(0xFF5A4A6A), 0.07)
          ..strich(o + const Offset(-0.5, -0.1), o + const Offset(0.5, -0.1), const Color(0xFF5A4A6A), 0.07);
      }
      s
        ..koerper(_eck(-4.5, 0.1, 4.5, 0.6), ton(_dunkel, 0.1), h: 0.15)
        ..metall(_eck(-0.4, 0.3, 0.4, 1.1, 0.1), _messing, h: 0.1);
    },
    Geste.singen,
    licht: const Offset(-3, -6.4),
  ),
  'speisesaal': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF5E7A62), const Color(0xFF7A4E38), _Muster.karo);
      _ding(s, 'speiseschrank', Offset(r.left + 2.6, 1), 7.4);
      _ding(s, 'holznachbar', Offset(r.right - 2, 1.1), 8);
      _ecken(s, r);
    },
    (s, r) {
      _tisch(s, -5, 5, _holz, r, tuch: const Color(0xFFF1EBDD));
      _ding(s, 'leuchter', const Offset(-3.6, 0), 2.2);
      for (final (x, y) in const [(1.8, 0.05), (2.9, 0.05), (2.35, -0.7)]) {
        _ding(s, 'krapfen', Offset(x, y), 0.9);
      }
    },
    Geste.dunkel,
    licht: const Offset(-3.6, -2.4),
  ),
  'innenhof': Raumbild(
    (s, r) {
      _nacht(s, r, gras: const Color(0xFF6A6660));
      // Bögen rundum, dahinter ist es warm.
      for (var x = r.left - 0.4; x < r.right; x += 3.7) {
        s
          ..koerper(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x + 0.5, -5.8, x + 3.2, 0.4), topLeft: const Radius.circular(1.35), topRight: const Radius.circular(1.35))), const Color(0xFFB98676), h: 0.2)
          ..koerper(Path()..addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x + 0.9, -5.4, x + 2.8, 0.4), topLeft: const Radius.circular(0.95), topRight: const Radius.circular(0.95))), const Color(0xFF3A2A2C), h: 0);
        s.hauch(Offset(x + 1.85, -2.4), 1.3, const Color(0x66FFB860));
      }
      _ding(s, 'pfauenrad', Offset(r.right - 2.6, 1), 5);
      s.koerper(_eck(r.left + 1, -0.6, r.left + 3, 1.1, 0.2), const Color(0xFFA6623E), h: 0.2);
      s.strich(Offset(r.left + 2, -0.6), Offset(r.left + 2, -3.2), _dunkel, 0.3);
      s.koerper(kreisPfad(Offset(r.left + 2, -4.4), 1.9), const Color(0xFF3F6A3A), h: 0.3);
      for (final (x, y) in const [(-0.8, -4.0), (0.6, -5.2), (0.9, -3.7), (-0.4, -5.4)]) {
        s.kreis(Offset(r.left + 2 + x, y), 0.36, const Color(0xFFF0902E));
      }
      _ecken(s, r);
    },
    (s, r) {
      // Der Rand vom Brunnen.
      s
        ..koerper(Path()..moveTo(-4, 0.5)..lineTo(4, 0.5)..lineTo(3.4, r.bottom - 0.2)..lineTo(-3.4, r.bottom - 0.2)..close(), const Color(0xFFA8A297), h: 0.3)
        ..koerper(_eck(-4.5, -0.3, 4.5, 0.7, 0.3), const Color(0xFFC4BEB2), h: 0.3);
      for (final x in const [-2.4, 0.0, 2.4]) {
        s.linie(_eck(x - 1, 1, x + 1, 1.8, 0.2), const Color(0xFF7E786E), 0.1);
      }
    },
    Geste.schwitzen,
    licht: const Offset(-3, -5),
  ),
  'maskenwerkstatt': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF8A7A62), const Color(0xFF6A5038), _Muster.bretter);
      for (final (x, w) in [(-3.2, 'weissmaske'), (0.0, 'sonnenmaske'), (3.2, 'weissmaske')]) {
        s.strich(Offset(x, r.top), Offset(x, r.top + 0.9), const Color(0xFF2A1E14), 0.08);
        _ding(s, w, Offset(x, r.top + 3), 2.2);
      }
      _ding(s, 'gipsnachbar', Offset(r.left + 2.1, 1.1), 6.6);
      _ecken(s, r);
    },
    (s, r) {
      _ding(s, 'samttruhe', Offset(1.8, r.bottom - 0.1), r.bottom + 2.8);
      s.koerper(Stift.weich([Offset(-5, r.bottom - 0.2), const Offset(-4.8, -0.2), const Offset(-3.6, -0.9), const Offset(-2.6, -0.1), Offset(-2.4, r.bottom - 0.2)]), const Color(0xFFD9D2C2), h: 0.3);
    },
    Geste.klopfen,
    licht: const Offset(-2.4, -5.4),
  ),
  'wasserhalle': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF7C7A74), const Color(0xFF4E6A74), _Muster.stein);
      // Das Wassertor, dahinter steht die Lagune.
      final t = Rect.fromLTRB(-3.2, -7, 3.2, 1);
      s.koerper(Path()..addRRect(RRect.fromRectAndCorners(t.inflate(0.5), topLeft: const Radius.circular(3.7), topRight: const Radius.circular(3.7))), const Color(0xFFB8B2A6), h: 0.3);
      final p = Path()..addRRect(RRect.fromRectAndCorners(t, topLeft: const Radius.circular(3.2), topRight: const Radius.circular(3.2)));
      s.c.drawPath(p, Paint()..shader = ui.Gradient.linear(t.topCenter, t.bottomCenter, const [Color(0xFF1C2A4C), Color(0xFF3E6E80)]));
      for (var x = -2.6; x < 3; x += 1.04) {
        s.strich(Offset(x, -6.8 + (x * x) * 0.2), Offset(x, 1), const Color(0xFF241F1E), 0.2);
      }
      for (final y in const [-3.6, -0.6]) {
        s.strich(Offset(-3.1, y), Offset(3.1, y), const Color(0xFF241F1E), 0.24);
      }
      _ding(s, 'ruderfigur', Offset(r.right - 1.8, 1.1), 8.2);
      _ecken(s, r);
    },
    (s, r) {
      // Zwei Stufen, dann Wasser.
      s
        ..koerper(_eck(-5.4, 0, 5.4, 0.9, 0.1), const Color(0xFFA8A297), h: 0.25)
        ..koerper(_eck(r.left + 0.1, 0.9, r.right - 0.1, r.bottom), const Color(0xFF3E7E8C), h: 0);
      for (var i = 0; i < 5; i++) {
        final x = r.left + 1.4 + i * 2.5;
        s.linie(Path()..moveTo(x - 0.9, 1.4)..quadraticBezierTo(x - 0.4, 1.1, x, 1.4)..quadraticBezierTo(x + 0.4, 1.7, x + 0.9, 1.4), const Color(0xAACFF2EE), 0.12);
      }
    },
    Geste.ohr,
    licht: const Offset(-3.8, -5.6),
  ),
  'bootshaus': Raumbild(
    (s, r) {
      _raum(s, r, const Color(0xFF5E4A3A), const Color(0xFF3E6470), _Muster.bretter);
      // Der Bug einer Gondel, mit ihrem Kamm aus Eisen.
      s
        ..koerper(Path()..moveTo(r.left, 0.9)..lineTo(r.left, -2.4)..quadraticBezierTo(r.left + 3, -2.2, r.left + 4.2, -6)..lineTo(r.left + 5, -5.8)..quadraticBezierTo(r.left + 4.8, -0.6, r.left + 2.6, 0.9)..close(), const Color(0xFF1C1A22), h: 0.4, glanz: 0.4)
        ..metall(Path()..moveTo(r.left + 4.1, -5.8)..quadraticBezierTo(r.left + 4, -7.8, r.left + 5.6, -7.6)..lineTo(r.left + 5.2, -5.6)..close(), const Color(0xFFB9BDC4), h: 0.2);
      for (var i = 0; i < 4; i++) {
        s.metall(_eck(r.left + 4.9, -5.6 + i * 0.8, r.left + 5.9, -5.2 + i * 0.8), const Color(0xFFB9BDC4), h: 0.05);
      }
      _seil(s, Offset(1.4, -7), Offset(r.right - 0.6, -7), 1.4);
      _ding(s, 'korkweste', Offset(r.right - 2, -2.6), 3);
      _ecken(s, r);
    },
    (s, r) {
      _kiste(s, Rect.fromLTRB(-3.2, -0.2, 2, r.bottom - 0.2), const Color(0xFF7A5634));
      s
        ..koerper(vieleck([const Offset(2.6, 0.2), Offset(r.right - 0.4, 0.2), Offset(r.right - 0.8, -1.4), const Offset(2.9, -1.4)]), const Color(0xFF6A4A2C), h: 0.2)
        ..koerper(_eck(2.5, 0.2, r.right - 0.3, r.bottom - 0.2, 0.1), const Color(0xFF8A643C), h: 0.3);
      _ding(s, 'riesenschuh', const Offset(4.1, 0.5), 1.4);
    },
    Geste.frieren,
    licht: const Offset(-0.4, -6.8),
  ),
  'steg': Raumbild(
    (s, r) {
      _nacht(s, r, gras: const Color(0xFF2C5A6A));
      // Drüben liegt die Stadt, und davor steht ein bunter Pfahl.
      for (final (x, h) in const [(-5.6, 1.4), (-4.4, 2.0), (-3.4, 1.2), (1.4, 1.6), (2.6, 2.6), (3.6, 1.4), (4.6, 1.9)]) {
        s
          ..koerper(_eck(x, -1 - h, x + 1, -0.8), const Color(0xFF1E2A44), h: 0)
          ..kreis(Offset(x + 0.5, -1.4), 0.1, const Color(0xFFFFD88A));
      }
      for (var i = 0; i < 9; i++) {
        final o = Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(-0.4, 1.6));
        s.strich(o, o + const Offset(1.4, 0), const Color(0x559FD6DA), 0.1);
      }
      final x = r.left + 1.4;
      s.koerper(_eck(x - 0.45, -7, x + 0.45, 1.4, 0.2), const Color(0xFFF1EBDE), h: 0.3);
      for (var y = -6.4; y < 1; y += 1.6) {
        s.koerper(vieleck([Offset(x - 0.45, y + 0.5), Offset(x + 0.45, y), Offset(x + 0.45, y + 0.8), Offset(x - 0.45, y + 1.3)]), const Color(0xFFB2403A), h: 0, kante: 0);
      }
      s.kreis(Offset(x, -7.2), 0.6, _messing);
      _ding(s, 'austernboot', Offset(r.right - 2.7, 0.9), 2.8);
      _ecken(s, r);
    },
    (s, r) {
      for (var y = 0.0, i = 0; y < r.bottom; y += 0.75, i++) {
        s.koerper(_eck(r.left + 0.1, y, r.right - 0.1, y + 0.7), ton(const Color(0xFF7E5E42), i.isEven ? 0 : -0.12), h: 0.12, kante: 0.05);
      }
    },
    Geste.heben,
    licht: const Offset(-1, -8),
    draussen: true,
  ),
};

/// Bunte Lämpchen über der Wiese.
void _lichterkette(Stift s, Rect r) {
  final p = Path()
    ..moveTo(r.left, -8.4)
    ..quadraticBezierTo(0, -6.8, r.right, -8.4);
  s.linie(p, const Color(0xFF17130F), 0.1);
  const farben = [Color(0xFFFFD27A), Color(0xFFF08A6A), Color(0xFF9AD0B0), Color(0xFF8AB6E8)];
  for (var i = 0; i < 8; i++) {
    final t = (i + 0.5) / 8, o = Offset(r.left + r.width * t, -8.4 + 1.6 * 2 * t * (1 - t) + 0.4);
    s
      ..hauch(o, 0.9, farben[i % 4].withValues(alpha: 0.6))
      ..kreis(o, 0.26, farben[i % 4]);
  }
}

/// Für Zeltbahnen: So sieht ein Zelt von außen aus.
const zeltfarbe = _leinen;
