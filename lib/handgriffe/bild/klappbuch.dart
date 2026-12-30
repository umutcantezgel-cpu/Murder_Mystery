import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/schriften.dart';
import '../../ui/widgets/portrait.dart';
import '../klappbuch_spiel.dart';
import 'geraet.dart' show maleText;
import 'klappkostueme.dart';
import 'stift.dart';

/// Das Buch mit den drei Streifen, daneben oder darunter die fertigen Figuren und die Wäscheklammer.
class Klappplan {
  Klappplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final unten = g.height * 0.795, reihe = math.min(17.0, (unten - frei.top) * 0.225);
      buch = Rect.fromLTRB(4.6, frei.top + 0.6, g.width - 1.8, unten - reihe - 1.6);
      klammer = Rect.fromLTRB(g.width - 13.2, unten - reihe, g.width - 2, unten);
      regal = Rect.fromLTRB(1.8, unten - reihe, klammer.left - 0.6, unten);
    } else {
      final oben = math.max(10.8, frei.top - 4), unten = g.height * 0.815, h = unten - oben;
      buch = Rect.fromLTRB(5, oben, 5 + math.min(h * 1.5, g.width * 0.47), unten);
      klammer = Rect.fromCenter(center: Offset(buch.right + 8, buch.center.dy), width: 11.5, height: math.min(17, h * 0.46));
      regal = Rect.fromLTRB(klammer.right + 1.6, oben, g.width - 10.8, unten);
    }
    k = buch.height / hoehe;
    mitte = buch.right - 15.8 * k;
    final n = math.max(1, s.figuren.length), sp = hoch ? n : (n <= 3 ? n : (n / 2).ceil()), re = (n / sp).ceil(), b = regal.width / sp, h = regal.height / re;
    puppe = math.min(b / 27, h / 63);
    for (var i = 0; i < n; i++) {
      final z = i ~/ sp, da = math.min(sp, n - z * sp);
      platz.add(Offset(regal.center.dx + (i % sp - (da - 1) / 2) * b, regal.top + (z + 1) * h - 1.4 * puppe));
    }
    // Zum Schluss stehen alle groß in der Mitte.
    final buehne = Rect.fromLTRB(3, buch.top + 1, g.width - 3, hoch ? regal.bottom : buch.bottom), bs = hoch ? math.min(3, n) : n, br = (n / bs).ceil(), bb = buehne.width / bs, bh = buehne.height / br;
    gross = math.min(bb / 27, bh / 66);
    for (var i = 0; i < n; i++) {
      final z = i ~/ bs, da = math.min(bs, n - z * bs);
      ende.add(Offset(buehne.center.dx + (i % bs - (da - 1) / 2) * bb, buehne.top + (z + 1) * bh - 3 * gross));
    }
  }

  static const teil = 0.64;

  /// Höhe der drei Streifen in Einheiten der Figur.
  static const hoehen = [21.0, 20.0, 19.0], hoehe = 60.0;

  final Size g;
  final KlappbuchSpiel s;
  final bool hoch;
  late final Rect buch, klammer, regal;

  /// So groß ist die Figur im Buch, als fertige Puppe und bei der Verbeugung.
  late final double k, puppe, gross;

  /// Wo im Buch die Mitte der Figur liegt.
  late final double mitte;

  /// Wo die Füße der fertigen Figuren stehen, und wo am Ende.
  final platz = <Offset>[], ende = <Offset>[];

  Rect streifen(int i) => Rect.fromLTWH(buch.left, buch.top + k * [0, hoehen[0], hoehen[0] + hoehen[1]][i], buch.width, k * hoehen[i]);
  int? streifenBei(Offset p) => [0, 1, 2].where((i) => streifen(i).contains(p)).firstOrNull;
}

class Klappmaler {
  Klappmaler(this.p, this.s, {required this.dichte, required LookDef Function(Klappfigur f) look, required List<String> spalten}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
    });
    for (final f in s.figuren) {
      _koepfe.add(_kopf(look(f)));
    }
    for (var i = 0; i < 3; i++) {
      final r = p.streifen(i);
      seiten.add([
        for (final f in s.figuren)
          rastere(r.size * dichte, (c) {
            c.scale(dichte);
            _seite(c, i, f, r.size, spalten[i]);
          }),
      ]);
    }
    final d = math.min(dichte * p.gross, 26.0);
    for (final f in s.figuren) {
      puppen.add(_puppe(f, d));
    }
    holz = rastere(p.klammer.size * dichte, (c) {
      c.scale(dichte);
      _waescheklammer(c, p.klammer.size);
    });
  }

  final Klappplan p;
  final KlappbuchSpiel s;
  final double dichte;
  late final ui.Image grund, holz;
  final seiten = <List<ui.Image>>[];
  final puppen = <ui.Image>[];
  final _koepfe = <({ui.Image bild, double q, double oben, Color haut})>[];

  static const papier = Color(0xFFF8F3E6), tinte = Color(0xFF3A4C86), rot = Color(0xFFC9553B);

  /// Eine Puppe reicht von so weit links bis so weit rechts, und so weit über den Kopf.
  static const _halb = 17.0, _luft = 2.0;

  void dispose() {
    grund.dispose();
    holz.dispose();
    for (final b in [...seiten.expand((l) => l), ...puppen, for (final k in _koepfe) k.bild]) {
      b.dispose();
    }
  }

  // ---------------------------------------------------------------- Untergrund

  void _tisch(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 91), z = s.z;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF5B2F3C), Color(0xFF452433), Color(0xFF2A1725)], const [0, 0.5, 1]));
    // Ein Teppich im Foyer, mit lauter kleinen Rauten.
    for (var y = -3.0; y < r.height + 6; y += 7) {
      for (var x = -3.0; x < r.width + 6; x += 7) {
        final o = Offset(x + ((y / 7).round().isOdd ? 3.5 : 0), y);
        s.linie(vieleck([o + const Offset(0, -2.2), o + const Offset(1.7, 0), o + const Offset(0, 2.2), o + const Offset(-1.7, 0)]), const Color(0x2EF0C98A), 0.28);
        s.kreis(o, 0.34, const Color(0x40F0C98A));
      }
    }
    // Was vom Ball schon auf dem Boden liegt.
    for (var i = 0; i < 70; i++) {
      final o = Offset(z.zwischen(0, r.width), z.zwischen(0, r.height));
      c.drawPath(gedreht(ovalPfad(Offset.zero, 0.9, 0.62), z.zwischen(0, 3), o), Paint()..color = const [Color(0xB3E8B54A), Color(0xB36FA6B8), Color(0xB3D9705A), Color(0xB3E7E0D0), Color(0xB37FA86C)][i % 5]);
    }
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.width * 0.5, r.height * 0.42), r.longestSide * 0.68, const [Color(0x00000000), Color(0x99100610)], const [0.35, 1]));
    // Der Rückendeckel aus Pappe, auf dem alles liegt.
    final d = p.buch.inflate(1.1);
    s.schatten(Path()..addRRect(RRect.fromRectAndRadius(d, const Radius.circular(0.8))), h: 2, staerke: 0.8);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(d, const Radius.circular(0.8))), const Color(0xFFB98B5A), h: 0.4);
    s.koernung(Path()..addRect(d), 220, const Color(0x40FFE9C4), const Color(0x405A3A1C));
    c.drawRect(p.buch, Paint()..color = const Color(0xFFE9E0CB));
    if (p.regal.width > 4) {
      final l = p.hoch ? [p.regal.bottom - 0.9] : {for (final o in p.platz) o.dy + 0.6};
      for (final y in l) {
        final b = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(p.regal.left, y, p.regal.right, y + 1.5), const Radius.circular(0.5)));
        s.schatten(b, h: 1, staerke: 0.7);
        s.koerper(b, const Color(0xFF9C6B42), h: 0.5);
      }
    }
  }

  // -------------------------------------------------------------------- Seiten

  ({ui.Image bild, double q, double oben, Color haut}) _kopf(LookDef look) {
    final px = math.min(560.0, 46 * p.k * dichte), m = PortraitPainter(look: look, background: false, fein: true), a = m.masse(px);
    // Was ausgeschnitten ist, hat einen weißen Rand vom Fotopapier.
    final bild = rastere(Size(px, px), (c) => m.maleTeil(c, Size(px, px), kopf: true));
    // Alle Köpfe im selben Maßstab, nur ein hoher Hut braucht Luft.
    final gross = switch (look.hat) { 'top' => 0.24, 'fedora' || 'bowler' || 'bun' || 'strohhut' => 0.3, _ => 0.33 };
    return (bild: bild, q: gross / a.mass, oben: a.hoch + (a.kinn - 50) * a.mass, haut: Color.lerp(parseHex(look.skin) ?? const Color(0xFFE0B89A), const Color(0xFF7A5648), 0.24)!);
  }

  /// Ein Teil der Figur, die Mitte bei null, oben bei null.
  void _teil(Canvas c, int i, Klappfigur f) {
    final z = Filz(c, 60 + f.nr * 3 + i);
    if (i == 1) return (klappkleider[f.kleid] ?? klappkleider['frack']!)(z);
    if (i == 2) return (klappbeine[f.beine] ?? klappbeine['gong']!)(z);
    final k = _koepfe[f.nr], b = 100 * k.q, r = Rect.fromLTWH(-b / 2, 18.7 - k.oben * k.q, b, b), q = Offset.zero & Size(k.bild.width.toDouble(), k.bild.height.toDouble());
    final rand = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.srcIn);
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(-20, -3, 20, 21));
    // Der Hals verschwindet im nächsten Streifen.
    final hals = Path()
      ..moveTo(-2.4, 13)
      ..quadraticBezierTo(-2.1, 18.6, -2.7, 22)
      ..lineTo(2.7, 22)
      ..quadraticBezierTo(2.1, 18.6, 2.4, 13)
      ..close();
    z.s.linie(hals, const Color(0xFFFFFFFF), 1);
    for (var w = 0; w < 14; w++) {
      c.drawImageRect(k.bild, q, r.shift(Offset.fromDirection(w * math.pi / 7, 0.5)), rand);
    }
    c
      ..drawPath(hals, Paint()..shader = ui.Gradient.linear(const Offset(0, 15.6), const Offset(0, 21), [ton(k.haut, -0.42), k.haut]))
      ..drawImageRect(k.bild, q, r, Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  void _seite(Canvas c, int i, Klappfigur f, Size g, String spalte) {
    final s = Stift(c, 100 + f.nr * 7 + i), r = Offset.zero & g, k = p.k;
    c.drawRect(r, Paint()..color = [papier, const Color(0xFFF5EFE0), const Color(0xFFF9F5EA)][(f.nr + i) % 3]);
    s.koernung(Path()..addRect(r), 60, const Color(0x40FFFFFF), const Color(0x1F8A7650));
    // Karopapier, wie aus dem Schulheft.
    for (var x = 2.6; x < g.width; x += 2.6) {
      s.strich(Offset(x, 0), Offset(x, g.height), const Color(0x1A5C7FB0), 0.1);
    }
    for (var y = 1.2; y < g.height; y += 2.6) {
      s.strich(Offset(0, y), Offset(g.width, y), const Color(0x1A5C7FB0), 0.1);
    }
    c
      ..save()
      ..translate(p.mitte - p.buch.left, 0)
      ..scale(k);
    _teil(c, i, f);
    c.restore();
    // Links steht, wer das ist.
    final (name, dazu) = f.texte[i];
    final b = p.mitte - p.buch.left - (i == 0 ? 9.5 : 14.6) * k - 3, klein = p.hoch ? 2.35 : 2.15, x = 3.2 + (b > 24 ? (b - 24) * 0.2 : 0), breit = math.max(12.0, math.min(b - 0.4, 26.0));
    maleText(c, spalte, Offset(x, 1.3), 1.5, rot, breite: breit, mittig: false, zeilen: 1, schrift: MSchriftFamilie.ui);
    final t = maleText(c, name, Offset(x, 3.5), i == 2 ? klein + 0.15 : (p.hoch ? 2.9 : 2.7), i == 2 ? const Color(0xFF2F2A3A) : tinte, breite: breit, mittig: false, schrift: MSchriftFamilie.papierHand, zeilen: 5, zeile: 1.02);
    if (dazu.isNotEmpty) maleText(c, dazu, Offset(x, 4 + t.height), klein, const Color(0xFF4A4458), breite: breit, mittig: false, schrift: MSchriftFamilie.papierHand, zeilen: 5, zeile: 1.02);
    // Die Löcher für die Spirale, und die Schnittkante.
    for (var y = 1.6; y < g.height - 0.6; y += 2.3) {
      c.drawOval(Rect.fromCenter(center: Offset(1.25, y), width: 0.8, height: 0.95), Paint()..color = const Color(0xFF6B5136));
    }
    s
      ..strich(Offset(0, g.height - 0.06), Offset(g.width, g.height - 0.06), const Color(0x66786644), 0.14)
      ..strich(const Offset(0, 0.06), Offset(g.width, 0.06), const Color(0x80FFFFFF), 0.14);
  }

  ui.Image _puppe(Klappfigur f, double d) {
    const w = _halb * 2, h = Klappplan.hoehe + _luft + 1.5;
    final roh = rastere(const Size(w, h) * d, (c) {
      c
        ..scale(d)
        ..translate(_halb, _luft);
      for (final (i, y) in const [(2, 41.0), (1, 21.0), (0, 0.0)]) {
        c
          ..save()
          ..translate(0, y);
        if (i > 0) c.clipRect(Rect.fromLTRB(-_halb, i == 1 ? -1.2 : 0, _halb, Klappplan.hoehen[i] + 0.2));
        _teil(c, i, f);
        c.restore();
      }
    });
    final fertig = rastere(Size(roh.width.toDouble(), roh.height.toDouble()), (c) {
      void bild(Offset o, Color f, [double blur = 0]) => c.drawImage(
        roh,
        o * d,
        Paint()
          ..filterQuality = FilterQuality.low
          ..colorFilter = ColorFilter.mode(f, BlendMode.srcIn)
          ..imageFilter = blur == 0 ? null : ui.ImageFilter.blur(sigmaX: blur * d, sigmaY: blur * d, tileMode: TileMode.decal),
      );
      for (var i = 0; i < 16; i++) {
        bild(Offset.fromDirection(i * math.pi / 8, 0.75), const Color(0xFFFFFFFF));
      }
      c.drawImage(roh, Offset.zero, Paint());
    });
    roh.dispose();
    return fertig;
  }

  /// Eine fertige Figur, die Füße bei [o], [m] ist ihre Größe. Aufrecht oder zur Verbeugung geneigt.
  void puppe(Canvas c, Klappfigur f, Offset o, double m, {double neig = 0, double beuge = 0, double deckt = 1}) {
    final b = puppen[f.nr], w = _halb * 2 * m, h = w * b.height / b.width;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(neig)
      ..scale(1, 1 - 0.16 * beuge);
    c.drawOval(Rect.fromCenter(center: Offset(0.4 * m, 0), width: 20 * m, height: 2.6 * m), Paint()..color = const Color(0x59000000));
    c
      ..drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Rect.fromLTWH(-w / 2, -h + 1.6 * m, w, h), Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, deckt))
      ..restore();
  }

  void _waescheklammer(Canvas c, Size g) {
    final s = Stift(c, 95), k = math.min(g.width / 7, g.height / 16);
    c
      ..save()
      ..translate(g.width / 2, g.height / 2)
      ..scale(k)
      ..rotate(0.12);
    for (final r in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(0.25 * r, -6.4)
        ..lineTo(1.5 * r, -6.8)
        ..quadraticBezierTo(2.1 * r, -3, 1.7 * r, -0.4)
        ..lineTo(2.7 * r, 6.8)
        ..lineTo(1.1 * r, 6.8)
        ..lineTo(0.35 * r, 0.4)
        ..quadraticBezierTo(0.9 * r, -1.4, 0.25 * r, -2.8)
        ..close();
      s.schatten(p, h: 0.8);
      s.koerper(p, const Color(0xFFE2BC82), h: 0.4);
      for (final x in const [0.9, 1.5]) {
        s.strich(Offset(x * r, -5), Offset((x + 0.4) * r, 5.8), const Color(0x4D9A6B36), 0.14);
      }
    }
    s.strang(
      Path()
        ..moveTo(-2, -0.9)
        ..quadraticBezierTo(0, -2, 2, -0.9)
        ..moveTo(-2, 0)
        ..quadraticBezierTo(0, -1, 2, 0)
        ..moveTo(-2, 0.9)
        ..quadraticBezierTo(0, 0, 2, 0.9),
      const Color(0xFFB8BEC4),
      0.42,
    );
    c.restore();
  }

  void klammer(Canvas c, Offset m, {double w = 0, double gross = 1, double hell = 0, double t = 0}) {
    final g = p.klammer.size;
    if (hell > 0) {
      c.drawCircle(m, 5.4 + 0.5 * math.sin(t * 4), Paint()..shader = ui.Gradient.radial(m, 7, [const Color(0xFFF7D58A).withValues(alpha: 0.42 * hell), const Color(0x00F7D58A)]));
    }
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w)
      ..scale(gross)
      ..drawImageRect(holz, Offset.zero & Size(holz.width.toDouble(), holz.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  // ------------------------------------------------------------------ Blättern

  void _blatt(Canvas c, int i, int f, Rect r) {
    final b = seiten[i][f];
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);
  }

  /// Ein Streifen: Was gerade umgeschlagen wird, dreht sich um die Spirale.
  void streifen(Canvas c, int i) {
    final x = s.streifen[i], r = p.streifen(i);
    if (x.blatt.isEmpty) return;
    final u = x.lage.floor(), f = x.lage - u;
    if (f < 0.002 || x.blatt.length == 1) return _blatt(c, i, x.blattBei(u), r);
    _blatt(c, i, x.blattBei(u + 1), r);
    final w = f * math.pi, tief = math.sin(w);
    // Das Blatt darüber wirft Schatten.
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [Color.fromRGBO(20, 10, 0, 0.42 * (1 - f)), Color.fromRGBO(20, 10, 0, 0.3 * tief * (1 - f)), const Color(0x00140A00)], [0, math.max(0.02, math.cos(w)).clamp(0.02, 0.98), 1]));
    final achse = r.left + 0.6, m = Matrix4.translationValues(achse, r.center.dy, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -0.0042))
      ..rotateY(-w)
      ..translateByDouble(-achse, -r.center.dy, 0, 1);
    c
      ..save()
      ..transform(m.storage);
    if (w < math.pi / 2) {
      _blatt(c, i, x.blattBei(u), r);
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [Color.fromRGBO(60, 40, 10, 0.3 * tief), Color.fromRGBO(255, 250, 235, 0.3 * tief)]));
    } else {
      c.drawRect(r, Paint()..color = const Color(0xFFEFE7D3));
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [Color.fromRGBO(60, 40, 10, 0.34 * tief), Color.fromRGBO(60, 40, 10, 0.1 * tief)]));
    }
    c.restore();
  }

  void spirale(Canvas c) {
    final r = p.buch, d = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final z = p.streifen(i);
      for (var y = 1.6; y < z.height - 0.6; y += 2.3) {
        final o = Offset(r.left - 0.3, z.top + y), q = Rect.fromCenter(center: o, width: 3.1, height: 1.5);
        c
          ..drawArc(q.shift(const Offset(0.15, 0.25)), 0.35, -math.pi - 0.7, false, d..strokeWidth = 0.55..color = const Color(0x66000000))
          ..drawArc(q, 0.35, -math.pi - 0.7, false, d..strokeWidth = 0.5..color = const Color(0xFF7D848C))
          ..drawArc(q, 0.1, -math.pi * 0.8, false, d..strokeWidth = 0.18..color = const Color(0xFFE9EEF2));
      }
    }
  }

  /// Zum Schluss: ein Vorhang aus Buntpapier und eine Bühne davor.
  void vorhang(Canvas c, double da) {
    final r = Offset.zero & p.g, boden = p.hoch ? r.height * 0.8 : r.height * 0.7;
    c
      ..saveLayer(r.inflate(2), Paint()..color = Color.fromRGBO(0, 0, 0, da))
      ..drawRect(r, Paint()..color = const Color(0xFF7E2B3A));
    final b = p.hoch ? 4.4 : 5.2;
    for (var x = 0.0; x < r.width; x += b) {
      c.drawRect(Rect.fromLTWH(x, 0, b + 0.1, boden), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + b, 0), const [Color(0xFF521826), Color(0xFFA23E4C), Color(0xFF5E1C2A)], const [0, 0.45, 1]));
    }
    for (final (i, o) in [...p.ende].indexed) {
      if (i < s.figuren.length) c.drawCircle(o - Offset(0, 28 * p.gross), 34 * p.gross, Paint()..shader = ui.Gradient.radial(o - Offset(0, 28 * p.gross), 34 * p.gross, const [Color(0x47FFE7B0), Color(0x00FFE7B0)]));
    }
    c.drawRect(Rect.fromLTRB(0, boden, r.width, r.height), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, r.height), const [Color(0xFF9A6A40), Color(0xFF4A2D1C)]));
    if (p.hoch) {
      final y = p.ende.first.dy + 0.8;
      c.drawRect(Rect.fromLTRB(2, y, r.width - 2, y + 1.6), Paint()..color = const Color(0xFF9A6A40));
    }
    c.restore();
  }

  /// Was sagt, wo man blättern kann: zwei Pfeile am Rand des Streifens.
  void pfeile(Canvas c, int i, double hell) {
    if (hell < 0.02 || s.streifen[i].blatt.length < 2) return;
    final r = p.streifen(i), d = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = rot.withValues(alpha: 0.75 * hell);
    final o = Offset(r.right - 1.6, r.center.dy);
    c.drawPath(Path()..addPolygon([o + const Offset(-0.5, -1.2), o + const Offset(0.5, 0), o + const Offset(-0.5, 1.2)], false), d);
  }
}
