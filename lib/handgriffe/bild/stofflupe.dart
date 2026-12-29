import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../stofflupe_spiel.dart';
import 'fotoleute.dart';
import 'geraet.dart';
import 'stift.dart';
import 'stoffe.dart';

/// Wo das Bild liegt, wer darauf wo steht, und wo die Stoffproben und die Gläser ihren Platz haben.
class Fotoplan {
  Fotoplan(Rect frei, this.g, StofflupeSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = math.max(1, s.leute.length), proben = s.proben.length;
    final Rect platz;
    if (hoch) {
      final unten = g.height * 0.8, h = proben == 0 ? 0.0 : 12.5;
      platz = Rect.fromLTRB(1.6, frei.top + 0.6, g.width - 1.6, unten - h - 1.6);
      karte = Rect.fromLTRB(1.6, unten - h, g.width - 1.6, unten - 0.6);
      spalten = proben;
    } else {
      final links = proben == 0 ? 22.0 : 28.0;
      // Der Titel nimmt nur oben links Platz weg.
      final oben = math.min(frei.top + 0.4, 11.4);
      platz = Rect.fromLTRB(links + 3, oben, g.width - 9.5, g.height - 1.2);
      final z = (proben / 2).ceil();
      karte = Rect.fromLTWH(1.6, oben, links, math.min(z * 9.6 + 1.4, g.height * 0.62 - oben));
      spalten = 2;
    }
    // So viele Reihen, dass alle möglichst groß werden.
    var anzahl = const <int>[], versatz = 0.0;
    for (var r = 1; r <= math.min(6, n); r++) {
      final (z, v) = _reihe(n, r);
      final k = math.min((platz.width - 3.4) / ((z.reduce(math.max) + 2 * v) * 74 + 26), (platz.height - 6.6) / ((r - 1) * 70 + 110));
      if (k > mass + 1e-6) {
        mass = k;
        anzahl = z;
        versatz = v;
      }
    }
    final voll = anzahl.reduce(math.max) + 2 * versatz, weit = ((platz.width - 3.4) / mass - 26).clamp(voll * 74.0, voll * 84.0) / voll, b = (voll * weit + 26) * mass + 3.4, h = ((anzahl.length - 1) * 70 + 110) * mass + 6.6;
    bild = Rect.fromCenter(center: platz.center, width: b, height: h);
    innen = Rect.fromLTRB(bild.left + 1.2, bild.top + 1.2, bild.right - 1.2, bild.bottom - 4.2);
    final wackel = math.Random(4);
    for (final (r, z) in anzahl.indexed) {
      final k = mass * (0.95 + 0.1 * r / math.max(1, anzahl.length - 1)), schub = z.isOdd == r.isEven ? versatz : -versatz;
      for (var j = 0; j < z; j++) {
        final x = innen.center.dx + (j - (z - 1) / 2 + schub) * weit * mass + (wackel.nextDouble() - 0.5) * 5 * mass, y = innen.top + (72 + r * 70 + (wackel.nextDouble() - 0.5) * 7) * mass;
        ort.add((Offset(x, y), k));
      }
    }
    r = hoch ? 10.4 : 10.8;
  }

  final Size g;
  final bool hoch;
  late final Rect bild, innen, karte;
  late final int spalten;

  /// [n] Leute in [r] Reihen, und wie weit die Reihen gegeneinander verschoben sind. Jeder soll zwischen zwei Köpfen hindurchsehen: Entweder steht
  /// abwechselnd eine gerade und eine ungerade Zahl nebeneinander, oder jede zweite Reihe rückt einen halben Platz weiter.
  static (List<int>, double) _reihe(int n, int r) {
    final gleich = [for (var i = 0; i < r; i++) (i + 1) * n ~/ r - i * n ~/ r];
    List<int>? wechselnd;
    void suche(List<int> z, int rest) {
      if (z.length == r) {
        if (rest == 0 && (wechselnd == null || z.reduce(math.max) < wechselnd!.reduce(math.max))) wechselnd = [...z];
        return;
      }
      for (var k = math.max(1, n ~/ r - 1); k <= n ~/ r + 2 && k <= rest; k++) {
        if (z.isEmpty || (z.last - k).isOdd) suche([...z, k], rest - k);
      }
    }

    suche(const [], n);
    if (r == 1) return (gleich, 0);
    return wechselnd != null && wechselnd!.reduce(math.max) <= gleich.reduce(math.max) ? (wechselnd!, 0) : (gleich, 0.25);
  }

  /// Einheiten je Hundertstel der Büste.
  double mass = 0;

  /// Schultermitte und Größe von jedem, hintere Reihe zuerst.
  final ort = <(Offset, double)>[];

  /// Halbmesser der Lupe, und wie viel sie vergrößert.
  late final double r;
  static const zoom = 2.7;
  static const glas = Size(25, 11.5);

  Offset get lupenplatz => hoch ? Offset(g.width - 15, bild.bottom - 6) : Offset(bild.right - 14, bild.bottom - 13);
  Offset get glasplatz => hoch ? Offset(15.5, bild.bottom - 6.5) : Offset(bild.left + 23, bild.bottom - 7);

  /// Ein Punkt der Büste von Person [i] auf der Fläche.
  Offset punkt(int i, Offset p) => ort[i].$1 + (p - const Offset(50, 78)) * ort[i].$2;

  /// Wohin die Lupe geht, um zu sehen, was [i] trägt: am liebsten nach [b], aber dorthin, wo niemand davorsteht.
  Offset frei(int i, Offset b) {
    var bester = b, meist = -1;
    for (final q in [b, Offset(100 - b.dx, b.dy), Offset(b.dx, b.dy - 7), Offset(100 - b.dx, b.dy - 7), Offset(50, b.dy - 4), Offset(50, b.dy + 6)]) {
      var n = 0;
      for (final d in const [Offset.zero, Offset(9, 0), Offset(-9, 0), Offset(0, 9), Offset(0, -9), Offset(7, 7), Offset(-7, 7)]) {
        if (bei(punkt(i, q + d)) == i) n++;
      }
      if (n > meist) (bester, meist) = (q, n);
    }
    return punkt(i, bester);
  }

  Rect umriss(int i) => Rect.fromPoints(punkt(i, const Offset(18, 6)), punkt(i, const Offset(82, 112)));

  /// Wer an der Stelle [p] zu sehen ist. Wer weiter vorn steht, verdeckt die anderen.
  int? bei(Offset p) {
    if (!innen.inflate(1).contains(p)) return null;
    for (var i = ort.length - 1; i >= 0; i--) {
      final d = (p - ort[i].$1) / ort[i].$2;
      if ((d.dx.abs() < 18 && d.dy > -76 && d.dy < 0) || (d.dx.abs() < 42 && d.dy >= -1 + d.dx.abs() * 0.08)) return i;
    }
    return null;
  }

  /// Was unter dem Punkt [p] im Glas der Lupe liegt.
  static Offset durch(Offset p, Offset lupe) => lupe + (p - lupe) / zoom;

  /// So viel der Breite bekommen im Querformat die Meldungen.
  static const teil = 0.31;
}

/// Zeichnet Bild, Proben, Lupe, blaues Glas und den Fettstift.
class Fotomaler {
  Fotomaler(this.p, this.s, List<Fotoperson> leute, this.stoffe, {required String zettel, required double dichte}) {
    final r = ui.PictureRecorder();
    _foto(Canvas(r), leute, zettel);
    foto = r.endRecording();
    final q = ui.PictureRecorder();
    _tisch(Canvas(q));
    tisch = q.endRecording();
    // Für das ganze Bild genügt ein gemaltes, nur unter der Lupe wird neu gezeichnet.
    this.dichte = math.min(dichte, 3200 / math.max(p.bild.width, p.bild.height));
    ui.Image male(bool gelb) => rastere(p.bild.size * this.dichte, (c) {
      c
        ..scale(this.dichte)
        ..translate(-p.bild.left, -p.bild.top);
      if (gelb) c.saveLayer(p.bild.inflate(1), Paint()..colorFilter = vergilbt);
      c.drawPicture(foto);
      if (gelb) c.restore();
    });
    tischbild = rastere(p.g * math.min(dichte, 2600 / p.g.longestSide), (c) {
      c.scale(math.min(dichte, 2600 / p.g.longestSide));
      c.drawPicture(tisch);
    });
    warm = male(true);
    wahr = male(false);
  }

  final Fotoplan p;
  final StofflupeSpiel s;
  final Stoffe stoffe;
  late final ui.Picture foto, tisch;
  late final ui.Image warm, wahr, tischbild;
  late final double dichte;

  void dispose() {
    foto.dispose();
    tisch.dispose();
    warm.dispose();
    wahr.dispose();
    tischbild.dispose();
  }

  /// Kerzenlicht und altes Papier: alles wird golden, und Grün, Braun und Grau sehen gleich aus.
  static const vergilbt = ColorFilter.matrix([
    0.42, 0.60, 0.16, 0, 14, //
    0.30, 0.50, 0.12, 0, 4,
    0.17, 0.27, 0.13, 0, -6,
    0, 0, 0, 1, 0,
  ]);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  void _foto(Canvas c, List<Fotoperson> leute, String zettel) {
    final st = Stift(c, 5), i = p.innen, m = p.mass;
    st.papier(eckPfad(p.bild.center, p.bild.width, p.bild.height, 0.5), const Color(0xFFF6F0E2), h: 0.5, fasern: 30);
    c
      ..save()
      ..clipRect(i);
    _gewoelbe(c, i, m);
    for (final (k, l) in leute.indexed) {
      final (o, g) = p.ort[k];
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(g)
        ..translate(-50, -78);
      l.male(c);
      c.restore();
    }
    // Der Blitz reicht nicht bis in die Ecken.
    c
      ..drawRect(i, Paint()..shader = ui.Gradient.radial(i.center, i.longestSide * 0.62, const [Color(0x00000000), Color(0x00000000), Color(0x59000000)], const [0, 0.62, 1]))
      ..restore()
      ..drawRect(i, _z(const Color(0x40000000), 0.12));
    if (zettel.isNotEmpty) maleText(c, zettel, Offset(p.bild.center.dx, p.bild.bottom - 2.1), 2.1, const Color(0xFF39415A), schrift: MSchriftFamilie.papierHand, breite: p.bild.width - 3, zeilen: 1);
  }

  /// Steine, ein Bogen und eine Girlande.
  void _gewoelbe(Canvas c, Rect r, double m) {
    final z = math.Random(9);
    c.drawRect(r, Paint()..color = const Color(0xFF5A5248));
    final h = 17 * m, b = 34 * m;
    for (var y = r.top, k = 0; y < r.bottom; y += h, k++) {
      for (var x = r.left - (k.isEven ? 0 : b / 2); x < r.right; x += b) {
        final f = 0.06 * z.nextDouble() - 0.02;
        c
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.5 * m, y + 0.5 * m, b - m, h - m), Radius.circular(2.6 * m)), Paint()..color = ton(const Color(0xFF857A6A), f * 3))
          ..drawLine(Offset(x + 3 * m, y + 1.6 * m), Offset(x + b - 5 * m, y + 1.6 * m), _z(const Color(0x26FFFFFF), 0.8 * m));
      }
    }
    final o = Offset(r.center.dx, r.top + r.height * 0.5), w = r.width * 0.36, bogen = Path()
      ..moveTo(o.dx - w, r.bottom)
      ..lineTo(o.dx - w, o.dy)
      ..arcToPoint(Offset(o.dx + w, o.dy), radius: Radius.elliptical(w, r.height * 0.47))
      ..lineTo(o.dx + w, r.bottom);
    c
      ..drawPath(bogen, Paint()..color = const Color(0xFF2E2822))
      ..drawPath(bogen, _z(const Color(0xFF9C9080), 7 * m))
      ..drawPath(bogen, _z(const Color(0xFF5E564A), 0.8 * m));
    // Wimpel in allen Farben, damit das Fest auch auf dem Bild eines ist.
    const farben = [Color(0xFFD9A23C), Color(0xFF3F7FB5), Color(0xFFB4532E), Color(0xFFEDE4CF), Color(0xFF7C5A98)];
    Offset schnur(double t) => Offset(ui.lerpDouble(r.left - 2 * m, r.right + 2 * m, t)!, r.top + (3 + 9 * math.sin(t * math.pi * 3).abs()) * m);
    final zahl = (r.width / (15 * m)).round(), linie = Path()..moveTo(schnur(0).dx, schnur(0).dy);
    for (var t = 0.01; t <= 1; t += 0.01) {
      linie.lineTo(schnur(t).dx, schnur(t).dy);
    }
    for (var i = 0; i < zahl; i++) {
      final a = schnur((i + 0.15) / zahl), e = schnur((i + 0.85) / zahl), n = Offset((a.dx + e.dx) / 2, (a.dy + e.dy) / 2 + 13 * m);
      c
        ..drawPath(vieleck([a, e, n]), Paint()..color = farben[i % 5])
        ..drawPath(vieleck([e, n, Offset.lerp(a, e, 0.6)!]), Paint()..color = const Color(0x26000000));
    }
    c.drawPath(linie, _z(const Color(0xFFEDE4CF), 0.9 * m));
  }

  /// Der Tisch und die Karte mit den Stoffproben.
  void _tisch(Canvas c) {
    final g = p.g, st = Stift(c, 11);
    maleHolz(st, Path()..addRect((Offset.zero & g).inflate(3)), const Color(0xFF4B3524), h: 0);
    c.drawRect((Offset.zero & g).inflate(3), Paint()..shader = ui.Gradient.radial(p.bild.center, g.longestSide * 0.7, const [Color(0x26FFD9A0), Color(0x00000000), Color(0x8C0A0503)], const [0, 0.42, 1]));
    if (s.proben.isEmpty) return;
    final k = p.karte;
    st.papier(eckPfad(k.center, k.width, k.height, 0.7), const Color(0xFFE9DDC2), h: 0.6);
    final zeilen = (s.proben.length / p.spalten).ceil(), b = (k.width - 1.6) / p.spalten, h = (k.height - 1) / zeilen;
    for (final (i, q) in s.proben.indexed) {
      final z = Rect.fromLTWH(k.left + 0.8 + (i % p.spalten) * b, k.top + 0.5 + (i ~/ p.spalten) * h, b, h), sb = math.min(b - 1.2, 9.0), sh = h - 4.6;
      final o = Offset(z.center.dx, z.top + 0.7 + sh / 2);
      // Mit der Zackenschere geschnitten.
      final zacken = <Offset>[];
      final nx = (sb / 0.8).round(), ny = (sh / 0.8).round();
      for (var j = 0; j < nx; j++) {
        zacken.add(Offset(-sb / 2 + j * sb / nx, -sh / 2 + (j.isEven ? 0 : 0.4)));
      }
      for (var j = 0; j < ny; j++) {
        zacken.add(Offset(sb / 2 - (j.isEven ? 0 : 0.4), -sh / 2 + j * sh / ny));
      }
      for (var j = 0; j < nx; j++) {
        zacken.add(Offset(sb / 2 - j * sb / nx, sh / 2 - (j.isEven ? 0 : 0.4)));
      }
      for (var j = 0; j < ny; j++) {
        zacken.add(Offset(-sb / 2 + (j.isEven ? 0 : 0.4), sh / 2 - j * sh / ny));
      }
      final f = Color(q.farbe), v = math.max(p.mass, 0.12) * 1.25, form = vieleck([for (final a in zacken) a / v]);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(((i * 5) % 7 - 3) * 0.012)
        ..scale(v)
        ..drawPath(form.shift(const Offset(0.8, 1.6)), Paint()..color = const Color(0x59000000))
        ..drawPath(form, stoffe.pinsel(q.stoff, f, um: Offset(-sb / 2 / v, -sh / 2 / v)))
        ..drawPath(form, _z(ton(f, -0.5), 0.6))
        ..restore();
      st.metall(kreisPfad(o + Offset(0, -sh / 2 + 0.7), 0.42), const Color(0xFFC79A3F), h: 0.2);
      maleText(c, q.name, Offset(z.center.dx, z.bottom - 1.9), p.hoch ? 1.62 : 1.75, const Color(0xFF3A2C1C), breite: b - 0.2, schrift: MSchriftFamilie.papierLesen, zeile: 1.02, zeilen: 2);
    }
  }

  // Alles, was sich bewegt.

  /// Das vergilbte Bild; [klar] lässt die echten Farben von [von] her aufgehen.
  void bild(Canvas c, {double klar = 0, Offset von = Offset.zero}) {
    final fein = Paint()..filterQuality = FilterQuality.medium, q = Rect.fromLTWH(0, 0, warm.width.toDouble(), warm.height.toDouble());
    if (klar < 1) c.drawImageRect(warm, q, p.bild, fein);
    if (klar <= 0) return;
    c
      ..save()
      ..clipPath(kreisPfad(von, 2 + klar * p.bild.longestSide * 1.3))
      ..drawImageRect(wahr, q, p.bild, fein)
      ..restore();
  }

  Rect glasfeld(Offset o) => Rect.fromCenter(center: o, width: Fotoplan.glas.width, height: Fotoplan.glas.height);

  /// Das blaue Glas in seinem Messingrahmen. Was darunter liegt, bekommt seine Farben zurück.
  void glas(Canvas c, Offset o, {bool nah = false}) {
    final r = glasfeld(o), form = RRect.fromRectAndRadius(r, const Radius.circular(1.2));
    if (!nah) {
      c.drawRRect(
        form.shift(const Offset(0.6, 1)).inflate(0.6),
        Paint()
          ..color = const Color(0x73000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8),
      );
    }
    c
      ..save()
      ..clipRRect(form);
    if (nah) {
      c
        ..drawPicture(tisch)
        ..drawPicture(foto);
    } else {
      final sicht = r.intersect(p.bild);
      c.drawPicture(tisch);
      if (!sicht.isEmpty) {
        Rect aus(Rect r) => Rect.fromLTWH((r.left - p.bild.left) * dichte, (r.top - p.bild.top) * dichte, r.width * dichte, r.height * dichte);
        c.drawImageRect(wahr, aus(sicht), sicht, Paint()..filterQuality = FilterQuality.medium);
      }
    }
    c
      ..drawRect(r, Paint()..color = const Color(0x0C4C8CFF))
      ..drawPath(vieleck([r.topLeft + const Offset(2, 0), r.topLeft + const Offset(5.4, 0), r.bottomLeft + const Offset(1.4, 0), r.bottomLeft + const Offset(-2, 0)]), Paint()..color = const Color(0x1FFFFFFF))
      ..restore()
      ..drawRRect(form, _z(const Color(0xFF3A2A10), 1.1))
      ..drawRRect(form, _z(messing, 0.8))
      ..drawRRect(form.inflate(0.18), _z(const Color(0x99FFF0C0), 0.14));
    for (final e in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
      c
        ..drawCircle(e, 0.95, Paint()..color = const Color(0xFF3A2A10))
        ..drawCircle(e, 0.75, Paint()..color = messing)
        ..drawCircle(e - const Offset(0.2, 0.25), 0.22, Paint()..color = const Color(0xCCFFF6D8));
    }
  }

  /// Die Lupe bei [o]. Darunter liegen Tisch, Bild und blaues Glas noch einmal, nur größer.
  void lupe(Canvas c, Offset o, Offset glasOrt, {double klar = 0, void Function(Canvas c)? dazu}) {
    final r = p.r, st = Stift(c, 2), kreis = kreisPfad(o, r);
    // Der Griff zeigt nach rechts unten.
    const w = 0.78;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    final griff = Path()
      ..moveTo(r + 1.8, -1.1)
      ..cubicTo(r + 5, -1.9, r + 11, -1.7, r + 13, -1.2)
      ..arcToPoint(Offset(r + 13, 1.2), radius: const Radius.circular(1.3))
      ..cubicTo(r + 11, 1.7, r + 5, 1.9, r + 1.8, 1.1)
      ..close();
    st
      ..schatten(griff.shift(const Offset(0.9, 0.2)), h: 1.2)
      ..koerper(griff, const Color(0xFF6B3E22), h: 0.6, glanz: 0.3)
      ..metall(eckPfad(Offset(r + 1.4, 0), 2.4, 2.8, 0.4), messing);
    c.restore();
    st.schatten(kreisPfad(o + const Offset(0.4, 0.6), r + 0.6), h: 1.4);
    c
      ..save()
      ..clipPath(kreis)
      ..translate(o.dx, o.dy)
      ..scale(Fotoplan.zoom)
      ..translate(-o.dx, -o.dy);
    final sicht = Rect.fromCircle(center: o, radius: r / Fotoplan.zoom + 0.2);
    c.drawPicture(tisch);
    if (sicht.overlaps(p.bild)) {
      if (klar < 1) {
        c
          ..saveLayer(sicht, Paint()..colorFilter = vergilbt)
          ..drawPicture(foto)
          ..restore();
      } else {
        c.drawPicture(foto);
      }
    }
    if (sicht.overlaps(glasfeld(glasOrt).inflate(1)) && klar < 1) glas(c, glasOrt, nah: true);
    dazu?.call(c);
    c
      ..restore()
      ..drawPath(kreis, Paint()..shader = ui.Gradient.radial(o, r, const [Color(0x00000000), Color(0x00000000), Color(0x59000000)], const [0, 0.78, 1]))
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.84), 3.5, 0.9, false, _z(const Color(0x59FFFFFF), 0.9))
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.84), 4.55, 0.16, false, _z(const Color(0x59FFFFFF), 0.9))
      ..drawPath(kreis, _z(const Color(0xFF3A2A10), 1.7))
      ..drawPath(kreis, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..shader = ui.Gradient.linear(o - Offset(r, r), o + Offset(r, r), const [Color(0xFFFFE9B0), messing, Color(0xFF7A5A20), Color(0xFFE6C06A)], const [0, 0.4, 0.75, 1]))
      ..drawPath(kreisPfad(o, r - 0.65), _z(const Color(0x8C2A1C08), 0.16));
  }

  /// Ein Kringel mit dem weißen Fettstift um Person [i], zu [t] fertig.
  void kringel(Canvas c, int i, double t, {double blass = 1}) {
    if (t <= 0 || blass <= 0) return;
    final u = p.umriss(i), o = u.center, a = u.width * 0.56, b = u.height * 0.54, weg = Path();
    for (var k = 0.0; k <= 1.0001; k += 1 / 60) {
      final w = -2 + k * 6.9, v = 1 + 0.05 * math.sin(w * 1.7 + i) + 0.05 * k, q = o + Offset(math.cos(w) * a * v, math.sin(w) * b * v);
      k == 0 ? weg.moveTo(q.dx, q.dy) : weg.lineTo(q.dx, q.dy);
    }
    final m = weg.computeMetrics().first, stueck = m.extractPath(0, m.length * t.clamp(0, 1));
    c
      ..drawPath(stueck.shift(const Offset(0.1, 0.16)), _z(Color.fromRGBO(20, 10, 4, 0.45 * blass), 0.8))
      ..drawPath(stueck, _z(Color.fromRGBO(250, 246, 234, 0.95 * blass), 0.62));
    if (t >= 1) return;
    final spitze = m.getTangentForOffset(m.length * t.clamp(0, 1))!.position;
    c
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..rotate(0.62);
    final st = Stift(c, 3);
    st
      ..schatten(eckPfad(const Offset(0, -9), 2, 14, 0.6).shift(const Offset(1, 0.6)), h: 1)
      ..koerper(eckPfad(const Offset(0, -9.6), 2, 13, 0.5), const Color(0xFF2F5F86), h: 0.4)
      ..koerper(vieleck(const [Offset(-1, -3.2), Offset(1, -3.2), Offset(0.3, 0), Offset(-0.3, 0)]), const Color(0xFFF6F1E4), h: 0.2);
    c.restore();
  }

  /// Ein Schildchen mit dem Namen, an der Lupe befestigt.
  void schild(Canvas c, Offset o, String name) {
    if (name.isEmpty) return;
    final b = math.max(8.0, name.length * 1.25 + 3), m = o + Offset(-p.r * 0.1, -p.r - 1.4);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(-0.03);
    Stift(c, 8).papier(eckPfad(Offset.zero, b, 3.5, 0.4), const Color(0xFFF7EFDC), h: 0.5, fasern: 6);
    maleText(c, name, Offset.zero, 2.3, const Color(0xFF2E3850), schrift: MSchriftFamilie.papierHand);
    c.restore();
  }
}
