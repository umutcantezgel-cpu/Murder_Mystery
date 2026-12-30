import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart';
import '../../game/scene/palette.dart' show parseHex;
import '../../stil/stil.dart';
import '../handyfoto_spiel.dart';
import 'geraet.dart' show maleText;
import 'mime.dart';
import 'stift.dart';

/// Wo das Handy liegt und was darauf wo ist. Hochkant füllt es den Bildschirm, quer liegt links daneben das Notizbuch.
class Handyplan {
  Handyplan(Rect frei, this.g, this.spiel) {
    hoch = g.height > g.width * 0.9;
    const rand = 1.5;
    if (hoch) {
      gehaeuse = Rect.fromLTRB(1.6, frei.top - 0.6, g.width - 1.6, g.height - 25);
      final i = gehaeuse.deflate(rand);
      leiste = Rect.fromLTRB(i.left, i.bottom - 8.6, i.right, i.bottom);
      streifen = Rect.fromLTRB(i.left + 1, leiste.top - 6.6, i.right - 1, leiste.top - 0.6);
      bild = Rect.fromLTRB(i.left, i.top, i.right, streifen.top - 1);
      for (var k = 0; k < 3; k++) {
        knoepfe.add(Rect.fromCenter(center: Offset(leiste.left + 4.4 + k * 7.6, leiste.center.dy), width: 6.6, height: 6.6));
      }
      final n = spiel.gesucht.length, a = leiste.left + 24.5, w = math.min(8.4, (leiste.right - 1 - a) / n);
      for (var k = 0; k < n; k++) {
        funde.add(Rect.fromCenter(center: Offset(leiste.right - 1 - w * (n - k - 0.5), leiste.center.dy), width: math.min(7.4, w - 0.7), height: math.min(7.4, w - 0.7)));
      }
    } else {
      final breit = math.min(g.width * 0.53, (g.height - 13) * 1.32 + 10);
      gehaeuse = Rect.fromLTRB(g.width - 9.6 - breit, 1.8, g.width - 9.6, g.height - 1.6);
      final i = gehaeuse.deflate(rand);
      leiste = Rect.fromLTRB(i.right - 8.4, i.top, i.right, i.bottom);
      streifen = Rect.fromLTRB(i.left + 0.6, i.bottom - 6, leiste.left - 0.8, i.bottom);
      bild = Rect.fromLTRB(i.left, i.top, leiste.left - 0.6, streifen.top - 0.9);
      for (var k = 0; k < 3; k++) {
        knoepfe.add(Rect.fromCenter(center: Offset(leiste.center.dx, leiste.bottom - 5 - k * 8.4), width: 7, height: 7));
      }
      heft = Rect.fromLTRB(3.5, math.max(frei.top + 0.6, 11), gehaeuse.left - 3.5, g.height - 13.5);
      // Am quer gehaltenen Handy liegt unten eine Meldung darüber, dort rücken die Kreise nach oben.
      final hoehe = (g.height < 60 ? g.height - 18.5 : heft!.bottom) - heft!.top;
      final n = spiel.gesucht.length, zeilen = n > 3 && hoehe > 30 ? 2 : 1, spalten = (n / zeilen).ceil();
      final d = math.min((heft!.width - 4) / spalten - 1.6, (hoehe - 5) / zeilen - 1.4);
      for (var k = 0; k < n; k++) {
        final z = k ~/ spalten, inZeile = z == zeilen - 1 ? n - z * spalten : spalten;
        funde.add(
          Rect.fromCenter(
            center: Offset(heft!.center.dx + (k % spalten - (inZeile - 1) / 2) * (d + 1.6), heft!.top + 3.4 + (hoehe - 4) * (z + 0.5) / zeilen),
            width: d,
            height: d,
          ),
        );
      }
    }
    m = math.min(bild.width, bild.height) / 100;
    spiel
      ..links = 50 - bild.width / m / 2
      ..rechts = 50 + bild.width / m / 2
      ..oben = 50 - bild.height / m / 2
      ..unten = 50 + bild.height / m / 2;
  }

  /// So viel der Breite darf eine Meldung unten links einnehmen, wenn das Handy quer liegt.
  static const teil = 0.36;

  final Size g;
  final HandyfotoSpiel spiel;
  late final bool hoch;
  late final Rect gehaeuse, bild, streifen, leiste;
  Rect? heft;

  /// Abspielen, weiter weg, näher heran.
  final knoepfe = <Rect>[];
  final funde = <Rect>[];

  /// Einheiten je Punkt des Bildes, solange nichts vergrößert ist.
  late final double m;

  Offset imFoto(Offset p) => (p - bild.center) / (m * spiel.nah) + spiel.mitte;
  Offset aufSchirm(Offset p) => (p - spiel.mitte) * (m * spiel.nah) + bild.center;
  double anZeit(Offset p) => ((p.dx - streifen.left - 1.4) / (streifen.width - 2.8)).clamp(0.0, 1.0);
  double beiZeit(double t) => streifen.left + 1.4 + t * (streifen.width - 2.8);
}

/// Malt das Handy, was darauf zu sehen ist, und alles, was man eingekreist hat.
class Handymaler {
  Handymaler(this.p, this.spiel, this.dichte, {LookDef? links, LookDef? rechts, LookDef? hinten, Color? mantel, this.uhrzeit = '23:51'}) {
    final schaerfe = math.min(dichte * p.m * 1.7, 1500 / (_b.width));
    _wand = rastere(_b.size * schaerfe, (c) {
      c
        ..scale(schaerfe)
        ..translate(-_b.left, -_b.top);
      _raum(c);
    });
    _theke = rastere(Size(_b.width, _b.bottom - 78) * schaerfe, (c) {
      c
        ..scale(schaerfe)
        ..translate(-_b.left, -78);
      _tresen(c);
    });
    _links = Mime(links ?? const LookDef(coat: '#2E473B', skin: '#e8c9b0', hair: '#9a9a9a', build: 'broad', gender: 'm'), _breit * p.m, dichte * 1.5, haut: _haut(links?.skin, const Color(0xFFE8C9B0)));
    _rechts = Mime(rechts ?? const LookDef(coat: '#3d5a80', skin: '#d9aa83', hair: '#1b1212', build: 'slim', gender: 'm'), _breit * p.m, dichte * 1.5, haut: _haut(rechts?.skin, const Color(0xFFD9AA83)));
    final h = hinten ?? const LookDef(coat: '#6B1D2F', skin: '#e6be9e', hair: '#2b1d14', hat: 'kopftuch', headColor: '#9A8C98', build: 'slim', outfit: 'dress', gender: 'w');
    _hinten = FigureLook.fromLook(
      mantel == null
          ? h
          : LookDef(
              coat: '#${(mantel.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
              skin: h.skin,
              hair: h.hair,
              hat: h.hat,
              build: h.build,
              outfit: h.outfit,
              headColor: h.headColor,
              gender: h.gender,
            ),
    );
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
    });
    const n = 8;
    final s = p.streifen;
    _stuecke = rastere(s.size * dichte, (c) {
      c.scale(dichte);
      final w = s.width / n, k = math.max(w / 46, s.height / 78);
      for (var i = 0; i < n; i++) {
        c
          ..save()
          ..clipRect(Rect.fromLTWH(i * w, 0, w - 0.12, s.height))
          ..translate((i + 0.5) * w, s.height / 2)
          ..scale(k)
          ..translate(-50, -52);
        szene(c, (i + 0.5) / n);
        c.restore();
      }
    });
  }

  final Handyplan p;
  final HandyfotoSpiel spiel;
  final double dichte;
  final String uhrzeit;

  static const _b = Rect.fromLTRB(-28, -22, 128, 122);
  static const _breit = 52.0, _tinte = Color(0xFF17120E), marker = Color(0xFFFFE45C);
  static const _ortL = Offset(-9, 33), _ortR = Offset(57, 35);
  static final _figuren = FigurePainter();

  late final ui.Image grund, _wand, _theke, _stuecke;
  late final Mime _links, _rechts;
  late final FigureLook _hinten;
  final _ausschnitt = <Handyding, ui.Image>{};

  static Color _haut(String? s, Color sonst) => (s == null ? null : parseHex(s)) ?? sonst;

  void dispose() {
    for (final i in [grund, _wand, _theke, _stuecke, ..._ausschnitt.values]) {
      i.dispose();
    }
    _links.dispose();
    _rechts.dispose();
  }

  Handyding? _ding(String art) => spiel.dinge.where((d) => d.art == art).firstOrNull;
  double _stark(String art, double t) => _ding(art)?.stark(t) ?? 0;

  static void _bild(Canvas c, ui.Image i, Rect r) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  // ------------------------------------------------------------- Der Augenblick

  /// Alles, was zum Zeitpunkt [t] zu sehen ist, in Punkten des Bildes.
  void szene(Canvas c, double t) {
    // Niemand hält ein Handy ganz still.
    c
      ..save()
      ..translate(0.7 * math.sin(t * 9 + 1), 0.6 * math.cos(t * 11))
      ..translate(50, 50)
      ..rotate(-0.018 + 0.006 * math.sin(t * 7))
      ..translate(-50, -50);
    _bild(c, _wand, _b);
    if (_ding('uhr') != null) _uhr(c, t);
    if (_ding('gemaelde') != null) _gemaelde(c, t);
    if (_ding('fenster') != null) _fenster(c, t);
    if (_ding('vorhang') != null) _vorhang(c, t);
    _gast(c, t);
    _leute(c, t);
    _bild(c, _theke, Rect.fromLTRB(_b.left, 78, _b.right, _b.bottom));
    if (_ding('teller') != null) _teller(c, t);
    if (_ding('daumen') != null) _daumen(c, t);
    final blitz = _blitz(t);
    if (blitz > 0) {
      c.drawRect(_b, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(const Offset(50, 60), 95, [Color.fromRGBO(255, 250, 236, 0.3 * blitz), Color.fromRGBO(255, 244, 220, 0.08 * blitz)]));
      // Was glitzert, glitzert nur jetzt.
      _glitzern(c, t);
    }
    c
      ..drawRect(_b, Paint()..shader = ui.Gradient.radial(const Offset(50, 50), 88, const [Color(0x00000000), Color(0x00000000), Color(0x66100804)], const [0, 0.55, 1]))
      ..restore();
  }

  /// Wann Joannas Handy blitzt: mitten in der Zeit, in der etwas glitzert.
  double _blitz(double t) {
    final d = _ding('glitzer');
    if (d != null && d.seltsam) return d.stark(t);
    return math.max(0, 1 - (t - 0.55).abs() / 0.05);
  }

  void _raum(Canvas c) {
    final s = Stift(c, 2351);
    c.drawRect(_b, Paint()..color = const Color(0xFF8B7860));
    var lage = 0;
    for (var y = 62.0; y > _b.top - 8; y -= 8.4, lage++) {
      for (var x = _b.left - (lage.isEven ? 0 : 7); x < _b.right;) {
        final b = s.z.zwischen(12, 19), f = misch(const Color(0xFFAA967B), const Color(0xFF7A6851), s.z.naechste());
        final r = RRect.fromRectAndRadius(Rect.fromLTRB(x + 0.15, y - 8.25, x + b - 0.15, y - 0.15), const Radius.circular(1));
        c
          ..drawRRect(r, Paint()..shader = ui.Gradient.linear(r.outerRect.topLeft, r.outerRect.bottomRight, [ton(f, 0.14), f, ton(f, -0.2)], const [0, 0.4, 1]))
          ..drawRRect(r, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.16
            ..color = const Color(0x66241A10));
        x += b;
      }
    }
    s.koernung(Path()..addRect(Rect.fromLTRB(_b.left, _b.top, _b.right, 62)), 900, const Color(0x24FFF0D8), const Color(0x2A1A0E04), r: 0.14);
    // Boden, den man vor lauter Leuten kaum sieht.
    c.drawRect(Rect.fromLTRB(_b.left, 62, _b.right, _b.bottom), Paint()..shader = ui.Gradient.linear(const Offset(0, 62), const Offset(0, 100), const [Color(0xFF5C4B39), Color(0xFF8A765D)]));
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(_b.left, 64 + i * i * 1.8), Offset(_b.right, 64 + i * i * 1.8), const Color(0x55251A10), 0.22);
    }
    // Der Durchgang: ein Bogen, dahinter geht es dunkel weiter.
    final bogen = _bogen(const Rect.fromLTRB(38.5, 13, 61.5, 66)), kranz = _bogen(const Rect.fromLTRB(34.8, 9.2, 65.2, 66));
    s.schatten(kranz, h: 1, staerke: 0.5);
    c
      ..drawPath(kranz, Paint()..color = const Color(0xFFB5A184))
      ..drawPath(bogen, Paint()..shader = ui.Gradient.linear(const Offset(50, 13), const Offset(50, 66), const [Color(0xFF1B130D), Color(0xFF2C2017), Color(0xFF46341F)], const [0, 0.55, 1]));
    for (var i = 0; i <= 9; i++) {
      final w = math.pi + i / 9 * math.pi, o = const Offset(50, 23.4);
      s.strich(o + Offset(math.cos(w) * 11.5, math.sin(w) * 10.4), o + Offset(math.cos(w) * 15.2, math.sin(w) * 14.2), const Color(0x88302214), 0.26);
    }
    for (var i = 0; i < 5; i++) {
      for (final x in const [34.8, 61.5]) {
        s.strich(Offset(x, 26.0 + i * 8.6), Offset(x + 3.7, 26.0 + i * 8.6), const Color(0x88302214), 0.26);
      }
    }
    // Ein warmes Licht von links, mehr hat so ein Keller nicht.
    c.drawRect(_b, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(const Offset(24, 34), 70, const [Color(0x40FFC272), Color(0x00FFC272)]));
    c.drawRect(Rect.fromLTRB(_b.left, _b.top, _b.right, 40), Paint()..shader = ui.Gradient.linear(Offset(0, _b.top), const Offset(0, 40), const [Color(0xAA140C06), Color(0x00140C06)]));
    // Eine Girlande, denn es ist ja ein Fest.
    final schnur = Path()
      ..moveTo(_b.left, 1)
      ..quadraticBezierTo(8, 9, 36, 3)
      ..quadraticBezierTo(62, 10, 92, 3)
      ..quadraticBezierTo(112, 7, _b.right, 0);
    s.linie(schnur, const Color(0xFF2B2119), 0.3);
    const farben = [Color(0xFFD9A441), Color(0xFF4E8C8A), Color(0xFFC9784E), Color(0xFF7C8F52), Color(0xFFE3D3AE)];
    for (final mm in schnur.computeMetrics()) {
      var i = 0;
      for (var l = 3.0; l < mm.length; l += 6.4, i++) {
        final t = mm.getTangentForOffset(l)!, o = t.position;
        s.koerper(vieleck([o + const Offset(-2.1, 0), o + const Offset(2.1, 0), o + Offset(s.z.zwischen(-0.5, 0.5), 5)]), farben[i % farben.length], h: 0.3, glanz: 0.1);
      }
    }
  }

  static Path _bogen(Rect r) => Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + r.width * 0.45)
    ..arcToPoint(Offset(r.right, r.top + r.width * 0.45), radius: Radius.elliptical(r.width / 2, r.width * 0.45))
    ..lineTo(r.right, r.bottom)
    ..close();

  void _tresen(Canvas c) {
    final s = Stift(c, 77);
    final platte = vieleck([Offset(_b.left, 80), Offset(_b.right, 80), Offset(_b.right, 91), Offset(_b.left, 91)]);
    c
      ..drawRect(Rect.fromLTRB(_b.left, 78, _b.right, 80), Paint()..shader = ui.Gradient.linear(const Offset(0, 78), const Offset(0, 80), const [Color(0x00120A04), Color(0x66120A04)]))
      ..drawPath(platte, Paint()..shader = ui.Gradient.linear(const Offset(0, 80), const Offset(0, 91), const [Color(0xFF7A5030), Color(0xFFA9754A), Color(0xFFC08C5C)], const [0, 0.6, 1]));
    for (var i = 0; i < 46; i++) {
      final y = s.z.zwischen(80.6, 90.6), x = s.z.zwischen(_b.left, _b.right), l = s.z.zwischen(8, 30);
      s.strich(Offset(x, y), Offset(x + l, y + s.z.zwischen(-0.2, 0.2)), const Color(0x40442810), 0.16);
    }
    c
      ..drawRect(Rect.fromLTRB(_b.left, 91, _b.right, 93), Paint()..shader = ui.Gradient.linear(const Offset(0, 91), const Offset(0, 93), const [Color(0xFFD9A878), Color(0xFF6A4224)]))
      ..drawRect(Rect.fromLTRB(_b.left, 93, _b.right, _b.bottom), Paint()..shader = ui.Gradient.linear(const Offset(0, 93), Offset(0, _b.bottom), const [Color(0xFF5A3820), Color(0xFF3A2313)]));
    for (var x = _b.left; x < _b.right; x += 13) {
      s.linie(Path()..addRect(Rect.fromLTRB(x + 1.4, 96, x + 11.6, _b.bottom + 3)), const Color(0x66200F04), 0.4);
    }
    // Zwei Schüsseln und ein Stapel Servietten, wie auf jeder Theke um diese Zeit.
    s
      ..koerper(ovalPfad(const Offset(10, 87.4), 17, 4.6), const Color(0xFFD8CFB8), h: 0.6)
      ..koerper(ovalPfad(const Offset(10, 86.7), 14, 3), const Color(0xFF9FB36A), h: 0)
      ..koerper(ovalPfad(const Offset(91, 88), 15, 4.2), const Color(0xFF6E98A0), h: 0.6)
      ..koerper(ovalPfad(const Offset(91, 87.3), 12.4, 2.8), const Color(0xFFE7D9A8), h: 0);
    for (var i = 0; i < 14; i++) {
      s
        ..kreis(Offset(10 + s.z.zwischen(-5.6, 5.6), 86.6 + s.z.zwischen(-0.9, 0.9)), 0.7, i.isEven ? const Color(0xFFBFD07E) : const Color(0xFFD98C52))
        ..kreis(Offset(91 + s.z.zwischen(-5, 5), 87.2 + s.z.zwischen(-0.8, 0.8)), 0.6, i.isEven ? const Color(0xFFF6ECC6) : const Color(0xFFD2BC78));
    }
  }

  void _uhr(Canvas c, double t) {
    final s = Stift(c, 5);
    final (o, r) = HandyfotoSpiel.ort('uhr', t);
    final teile = uhrzeit.split(':');
    s
      ..schatten(kreisPfad(o, r), h: 0.8, staerke: 0.5)
      ..koerper(kreisPfad(o, r), const Color(0xFF5E3B22), h: 0)
      ..kreis(o, r * 0.84, const Color(0xFFF3EAD4));
    for (var i = 0; i < 12; i++) {
      final d = Offset.fromDirection(i / 6 * math.pi, r);
      s.strich(o + d * 0.78, o + d * (i % 3 == 0 ? 0.6 : 0.69), _tinte, i % 3 == 0 ? 0.55 : 0.3);
    }
    final std = (int.tryParse(teile.first) ?? 23) % 12, min = teile.length > 1 ? (int.tryParse(teile[1]) ?? 51) : 51;
    void zeiger(double w, double l, double b, Color f) => s.strich(o - Offset(math.sin(w), -math.cos(w)) * r * 0.1, o + Offset(math.sin(w), -math.cos(w)) * r * l, f, b);
    zeiger((std + min / 60) / 6 * math.pi, 0.42, 0.9, _tinte);
    zeiger(min / 30 * math.pi, 0.66, 0.6, _tinte);
    // Der Sekundenzeiger. Vorwärts ist er langsam, rückwärts hat er es eilig.
    final d = _ding('uhr')!;
    var w = 0.9 + t * 0.21;
    if (d.seltsam) w -= ((t - d.von) / (d.bis - d.von)).clamp(0.0, 1.0) * 3.6;
    zeiger(w, 0.74, 0.3, const Color(0xFFD9742B));
    s.kreis(o, 0.7, _tinte);
    if (d.seltsam && d.stark(t) > 0) {
      for (var i = 1; i < 5; i++) {
        final v = w + i * 0.2;
        s.strich(o + Offset(math.sin(v), -math.cos(v)) * r * 0.3, o + Offset(math.sin(v), -math.cos(v)) * r * 0.74, Color.fromRGBO(217, 116, 43, 0.4 - i * 0.08), 0.5);
      }
    }
  }

  /// Ein Herr in Öl. Meistens schaut er streng geradeaus.
  void _gemaelde(Canvas c, double t) {
    final s = Stift(c, 9);
    final (o, g) = HandyfotoSpiel.ort('gemaelde', t);
    final k = g / 10, wach = _stark('gemaelde', t);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    final r = const Rect.fromLTRB(-9.6, -12, 9.6, 12);
    s
      ..schatten(Path()..addRect(r), h: 0.9, staerke: 0.6)
      ..koerper(Path()..addRect(r), const Color(0xFFB8893E), h: 0, glanz: 0.4, tief: 0.4)
      ..linie(Path()..addRect(r.deflate(1)), const Color(0xAA6B4A18), 0.3);
    final innen = r.deflate(2);
    c
      ..save()
      ..clipRect(innen)
      ..drawRect(innen, Paint()..shader = ui.Gradient.radial(const Offset(-2, -3), 13, const [Color(0xFF6F6A45), Color(0xFF2E2B1C)]));
    // Rock, Kragen, Kopf, Schnurrbart.
    s
      ..koerper(Path()
        ..moveTo(-9, 12)
        ..quadraticBezierTo(-7, 3.6, 0, 3.4)
        ..quadraticBezierTo(7, 3.6, 9, 12)
        ..close(), const Color(0xFF38455C), h: 0)
      ..koerper(vieleck(const [Offset(-2.6, 3.6), Offset(2.6, 3.6), Offset(0, 8)]), const Color(0xFFE9E0CC), h: 0)
      ..koerper(ovalPfad(const Offset(0, -1.6), 8, 10.4), const Color(0xFFDDB58E), h: 0.2)
      ..koerper(Path()
        ..moveTo(-4.2, -3)
        ..quadraticBezierTo(-4.6, -8, 0, -7.8)
        ..quadraticBezierTo(4.6, -8, 4.2, -3)
        ..quadraticBezierTo(2.4, -6, 0, -5.8)
        ..quadraticBezierTo(-2.4, -6, -4.2, -3)
        ..close(), const Color(0xFF6E6558), h: 0);
    for (final x in const [-1.8, 1.8]) {
      final zwinkert = x > 0 && wach > 0.4;
      if (zwinkert) {
        s.linie(Path()
          ..moveTo(x - 1.1, -2.2)
          ..quadraticBezierTo(x, -1.2, x + 1.1, -2.3), _tinte, 0.42);
      } else {
        s
          ..koerper(ovalPfad(Offset(x, -2.2), 2.1, 1.3), const Color(0xFFF4EEE0), h: 0)
          ..kreis(Offset(x + 0.5 * wach, -2.1), 0.5, _tinte);
      }
      s.strich(Offset(x - 1.3, -3.7 - (x > 0 ? 0.0 : 0.9 * wach)), Offset(x + 1.3, -3.9 - (x > 0 ? 0.0 : 0.5 * wach)), const Color(0xFF5C5347), 0.6);
    }
    s
      ..strich(const Offset(0, -1.4), const Offset(0.3, 0.2), const Color(0x887A5434), 0.4)
      ..linie(Path()
        ..moveTo(-3.4, 1.6 - 1.3 * wach)
        ..quadraticBezierTo(-1.6, 0.4, 0, 1)
        ..quadraticBezierTo(1.6, 0.4, 3.4, 1.6 - 1.3 * wach), const Color(0xFF6E6558), 1);
    if (wach > 0.4) {
      s.linie(Path()
        ..moveTo(-1.6, 2.1)
        ..quadraticBezierTo(0, 3.3, 1.6, 2), const Color(0xFF7A3E2A), 0.36);
    }
    c
      ..drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.bottomRight, const [Color(0x30FFFFFF), Color(0x00FFFFFF), Color(0x33000000)], const [0, 0.4, 1]))
      ..restore()
      ..restore();
  }

  /// Ein Kellerfenster, dahinter die Nacht. Manchmal ist die Nacht neugierig.
  void _fenster(Canvas c, double t) {
    final s = Stift(c, 12);
    final (o, g) = HandyfotoSpiel.ort('fenster', t);
    final da = _stark('fenster', t), r = Rect.fromCenter(center: o, width: g * 1.15, height: g * 1.75);
    s
      ..koerper(Path()..addRect(r.inflate(1)), const Color(0xFF6C5B47), h: 0.4)
      ..koerper(Path()..addRect(r), const Color(0xFF1B2A44), h: 0, glanz: 0.2);
    c
      ..save()
      ..clipRect(r);
    s.kreis(r.topRight + const Offset(-1.6, 2), 0.9, const Color(0xFFE9E6CC));
    if (da > 0) {
      final k = Offset(o.dx, r.bottom + 4 - 6.6 * da);
      s
        ..koerper(ovalPfad(k, 5, 6.2), const Color(0xFFD9B79A), h: 0.2)
        ..koerper(Path()
          ..addArc(Rect.fromCenter(center: k - const Offset(0, 0.6), width: 5.4, height: 6.4), math.pi, math.pi)
          ..close(), const Color(0xFF4B5A42), h: 0)
        ..kreis(k + const Offset(-1.1, 0.4), 0.62, const Color(0xFFFFFFFF))
        ..kreis(k + const Offset(1.1, 0.4), 0.62, const Color(0xFFFFFFFF))
        ..kreis(k + const Offset(-0.9, 0.5), 0.3, _tinte)
        ..kreis(k + const Offset(1.3, 0.5), 0.3, _tinte)
        ..koerper(ovalPfad(k + const Offset(0, 1.6), 1.7, 1.2), const Color(0xFFE8A98E), h: 0);
    }
    c.restore();
    for (final x in const [-0.18, 0.18]) {
      s.strich(Offset(o.dx + g * x * 1.15, r.top), Offset(o.dx + g * x * 1.15, r.bottom), const Color(0xFF2A2420), 0.6);
    }
    s.strich(r.centerLeft, r.centerRight, const Color(0xFF2A2420), 0.6);
  }

  /// Ein schwerer Vorhang neben dem Durchgang.
  void _vorhang(Canvas c, double t) {
    final s = Stift(c, 31), da = _stark('vorhang', t), bauch = 2.6 * da;
    if (da > 0) {
      for (final (i, x) in const [66.4, 70.2].indexed) {
        s.koerper(ovalPfad(Offset(x + (i == 0 ? -0.5 : 0.5) * da, 61.2 + 1.1 * da), 3.6, 2.6 * da + 0.1), const Color(0xFF8A5A2E), h: 0.3, glanz: 0.5);
      }
    }
    final stoff = Path()
      ..moveTo(63.4, 14)
      ..lineTo(75, 14)
      ..quadraticBezierTo(75.6 + bauch * 0.7, 44, 75.4, 61)
      ..quadraticBezierTo(69, 62.4, 62.8, 61)
      ..quadraticBezierTo(63 - bauch, 44, 63.4, 14)
      ..close();
    s.koerper(stoff, const Color(0xFF3F6156), h: 1, glanz: 0.12, tief: 0.34);
    for (var i = 1; i < 6; i++) {
      final x = 63.4 + i * 2, aus = (i - 3) * bauch * 0.24;
      s.linie(Path()
        ..moveTo(x, 14.4)
        ..quadraticBezierTo(x + aus * 2, 42, x + aus * 0.4, 60.6), i.isEven ? const Color(0x55101E1A) : const Color(0x3CB8D8CC), 0.5);
    }
    s
      ..strang(Path()
        ..moveTo(61.6, 13.6)
        ..lineTo(77, 13.6), const Color(0xFFB08A48), 1)
      ..kreis(const Offset(61.4, 13.6), 1.1, const Color(0xFFC79A3F))
      ..kreis(const Offset(77.2, 13.6), 1.1, const Color(0xFFC79A3F));
  }

  /// Wer hinten aus dem Durchgang kommt, mit Tasche.
  void _gast(Canvas c, double t) {
    final (f, m) = HandyfotoSpiel.gang(t);
    final geht = (1 - (t - 0.1) / 0.6).clamp(0.12, 1.0), schwer = _ding('tasche')?.seltsam ?? false;
    c.save();
    if (t < 0.22) c.clipPath(_bogen(const Rect.fromLTRB(38.5, 13, 61.5, 72)));
    c.drawOval(Rect.fromCenter(center: f + const Offset(0.6, 0.2), width: 17 * m, height: 4.6 * m), Paint()..color = const Color(0x66120A04));
    c
      ..translate(f.dx, f.dy)
      ..scale(m)
      ..rotate(schwer ? -0.055 - 0.02 * math.sin(t * 15) : 0);
    _figuren.standing(c, Offset.zero, _hinten, facing: math.pi / 4, walk: t * 13, moveAmt: geht, ruhe: t * 2 + 1, shadow: false, kopf: -0.5);
    if (_ding('tasche') != null) {
      if (schwer) {
        _tasche(c, t);
      } else {
        _taeschchen(c, t);
      }
    }
    c.restore();
    // Im Durchgang ist es noch dunkel.
    final dunkel = 0.78 * math.pow(1 - (t / 0.34).clamp(0.0, 1.0), 1.2);
    if (dunkel > 0.02) c.drawPath(_bogen(const Rect.fromLTRB(38.5, 13, 61.5, 66)), Paint()..color = Color.fromRGBO(22, 14, 8, dunkel.toDouble()));
  }

  /// Schwer. Der Riemen ist straff, der Boden hängt durch, und sie pendelt nicht, sie schlingert.
  void _tasche(Canvas c, double t) {
    final aus = 1.6 * math.sin(t * 15), o = Offset(13 + aus, -16 + 0.8 * math.cos(t * 30).abs());
    final riemen = Path()
      ..moveTo(5.4, -45)
      ..lineTo(o.dx - 6, o.dy - 6.4)
      ..moveTo(6.6, -45)
      ..lineTo(o.dx + 5.6, o.dy - 6.4);
    c
      ..drawPath(riemen, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = _tinte)
      ..drawPath(riemen, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF9A6B3C));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-aus * 0.05);
    final leib = Path()
      ..moveTo(-8.4, -6.8)
      ..lineTo(8.2, -6.8)
      ..quadraticBezierTo(10.6, 3, 8.8, 7.4)
      ..quadraticBezierTo(4, 11.4, 0, 11)
      ..quadraticBezierTo(-5, 11.4, -9, 7.2)
      ..quadraticBezierTo(-10.8, 2, -8.4, -6.8)
      ..close();
    c
      ..drawPath(leib, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _tinte)
      ..drawPath(leib, Paint()..shader = ui.Gradient.linear(const Offset(-9, -7), const Offset(8, 11), const [Color(0xFFC08A52), Color(0xFF93602F), Color(0xFF5E3B1A)], const [0, 0.5, 1]));
    // Etwas Langes drückt von innen gegen den Stoff.
    c
      ..drawLine(const Offset(-6.6, 6.4), const Offset(7.4, 1.8), Paint()
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x40FFE2B4))
      ..drawLine(const Offset(-6.6, 8), const Offset(7.4, 3.4), Paint()
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x77301A08))
      ..drawLine(const Offset(-8.2, -4), const Offset(8, -4), Paint()
        ..strokeWidth = 0.8
        ..color = const Color(0xFFE4C48C))
      ..drawCircle(const Offset(0, -4), 1.1, Paint()..color = const Color(0xFFF0D8A0))
      ..restore();
  }

  void _taeschchen(Canvas c, double t) {
    final o = Offset(11 + 2.6 * math.sin(t * 15), -21);
    c
      ..drawLine(const Offset(6, -44), o + const Offset(0, -3), Paint()
        ..strokeWidth = 1.1
        ..color = _tinte)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 9.4, height: 7), const Radius.circular(1.6)), Paint()..color = _tinte)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 8.2, height: 5.8), const Radius.circular(1.2)), Paint()..color = const Color(0xFF5B7C7A));
  }

  void _glitzern(Canvas c, double t) {
    final a = _stark('glitzer', t);
    if (a <= 0) return;
    final (f, m) = HandyfotoSpiel.gang(t);
    final z = Stift(c, 88).z;
    for (var i = 0; i < 13; i++) {
      final o = f + Offset(z.zwischen(-10, 3.4), z.zwischen(-40, -21)) * m, r = z.zwischen(0.7, i % 4 == 0 ? 2.6 : 1.5) * a * m * 1.5, dreh = z.naechste();
      final stern = Path();
      for (var k = 0; k < 8; k++) {
        final q = o + Offset.fromDirection(dreh + k * math.pi / 4, k.isEven ? r : r * 0.26);
        k == 0 ? stern.moveTo(q.dx, q.dy) : stern.lineTo(q.dx, q.dy);
      }
      c
        ..drawCircle(o, r * 1.1, Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.radial(o, r * 1.1, [Color.fromRGBO(255, 240, 200, 0.7 * a), const Color(0x00FFF0C8)]))
        ..drawPath(stern..close(), Paint()..color = [const Color(0xFFFFFFFF), const Color(0xFFFFE9A8), const Color(0xFFD8F2FF)][i % 3]);
    }
  }

  /// Vorn wird gestritten: links hebt jemand den Finger, rechts drückt jemand einen Umschlag an sich.
  void _leute(Canvas c, double t) {
    const b = _breit;
    Offset inBueste(Mime x, Offset p, Offset o) => ((p - o) / (b / 100) - Offset(50, x.masse.hoch)) / x.masse.mass + const Offset(50, 50);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(_b.left, _b.top, _b.right, 82));
    final (finger, _) = HandyfotoSpiel.ort('finger', t);
    final (brief, _) = HandyfotoSpiel.ort('umschlag', t);
    final l = Haltung(a: const Offset(22, 104), b: inBueste(_links, finger + const Offset(0, 1.5), _ortL))
      ..hb = Hand.zeigt.mit(w: 0.12 + 0.1 * math.sin(t * 19), d: -1)
      ..eb = const Offset(0.8, 0.6)
      ..miene = 'boese'
      ..mund = (0.5 + 0.5 * math.sin(t * 23)).clamp(0.0, 1.0)
      ..nick = 0.3 * math.sin(t * 19)
      ..kopf = 0.05;
    final um = inBueste(_rechts, brief, _ortR);
    final r = Haltung(a: um + const Offset(-10, 3), b: um + const Offset(11, 1))
      ..ha = Hand.flach.mit(w: 0.9)
      ..hb = Hand.flach.mit(w: -1.05, d: -1)
      ..miene = t > 0.62 ? 'staunt' : 'traurig'
      ..mund = t > 0.3 && t < 0.62 ? (0.4 + 0.4 * math.sin(t * 27)).clamp(0.0, 1.0) : 0.1
      ..kopf = -0.05 - 0.03 * math.sin(t * 6)
      ..kopfweg = Offset(1.2 * math.sin(t * 5), 0);
    _links.male(c, _ortL, b, l);
    _rechts.male(c, _ortR, b, r, davor: () => _umschlag(c, um));
    c.restore();
  }

  static void _umschlag(Canvas c, Offset o) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.12);
    final r = RRect.fromRectAndRadius(const Rect.fromLTRB(-16, -10.5, 16, 10.5), const Radius.circular(1.4));
    c
      ..drawRRect(r.shift(const Offset(1, 1.6)), Paint()..color = const Color(0x55000000))
      ..drawRRect(r, Paint()..shader = ui.Gradient.linear(const Offset(-16, -10), const Offset(14, 12), const [Color(0xFFD0A878), Color(0xFFB0834F), Color(0xFF8D6438)], const [0, 0.6, 1]))
      ..drawPath(
        Path()
          ..moveTo(-15.4, -10)
          ..lineTo(0, 2.4)
          ..lineTo(15.4, -10),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = const Color(0x886B441C),
      );
    // Dick ist er auch: Man sieht die Kante.
    c
      ..drawLine(const Offset(-15, 11.6), const Offset(15.4, 11.6), Paint()
        ..strokeWidth = 2.2
        ..color = const Color(0xFF7A552E))
      ..restore();
  }

  void _teller(Canvas c, double t) {
    final s = Stift(c, 41);
    final (o, _) = HandyfotoSpiel.ort('teller', t);
    final d = _ding('teller')!, da = d.stark(t);
    // Danach fehlt einer.
    final weg = d.seltsam && t > (d.von + d.bis) / 2;
    s
      ..koerper(ovalPfad(o + const Offset(0, 1.6), 15, 4.4), const Color(0xFFEFEDE4), h: 0.6)
      ..linie(ovalPfad(o + const Offset(0, 1.4), 11, 2.8), const Color(0x556A8090), 0.2);
    for (final (i, x) in const [-4.2, 0.2, 4.4].indexed) {
      if (i == 1 && weg) continue;
      s
        ..koerper(ovalPfad(o + Offset(x, i == 1 ? -0.6 : 0.5), 4.6, 2.8), const Color(0xFFD29A55), h: 0.4, glanz: 0.3)
        ..kreis(o + Offset(x - 0.8, (i == 1 ? -0.6 : 0.5) - 0.3), 0.32, const Color(0xFF5A3214))
        ..kreis(o + Offset(x + 0.7, (i == 1 ? -0.6 : 0.5) + 0.2), 0.32, const Color(0xFF5A3214));
    }
    if (da > 0) {
      // Eine Hand von unten. Wem sie gehört, sieht man nicht.
      final h = o + Offset(0.6, 9.5 - 8.4 * da);
      final arm = Path()
        ..moveTo(h.dx + 0.4, h.dy + 3)
        ..lineTo(h.dx + 7, h.dy + 60);
      s
        ..linie(arm, _tinte, 6.4)
        ..linie(arm, const Color(0xFF4C6C94), 5.4)
        ..linie(Path()
          ..moveTo(h.dx - 2.6, h.dy + 4.6)
          ..lineTo(h.dx + 3.6, h.dy + 3.6), const Color(0xFFE8E2D0), 1.8);
      if (weg) s.koerper(ovalPfad(h + const Offset(-0.4, -1.6), 4.6, 2.8), const Color(0xFFD29A55), h: 0.2);
      c
        ..save()
        ..translate(h.dx, h.dy)
        ..scale(0.42);
      Mime.hand(c, Offset.zero, Hand.spitz.mit(w: -0.05), haut: const Color(0xFFE3B892));
      c.restore();
    }
  }

  void _daumen(Canvas c, double t) {
    final (o, r) = HandyfotoSpiel.ort('daumen', t);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.7);
    final f = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-r * 0.62, -r * 1.05, r * 0.62, r * 3), Radius.circular(r * 0.62)));
    c
      ..drawPath(f, Paint()
        ..color = const Color(0xE6D8A088)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.1))
      ..drawPath(gedreht(ovalPfad(Offset.zero, r * 0.8, r), 0, Offset(0, -r * 0.4)), Paint()
        ..color = const Color(0x66FFE4D8)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.14))
      ..restore();
  }

  // ------------------------------------------------------------- Das Handy

  void _tisch(Canvas c) {
    final s = Stift(c, 1123), g = p.g;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(g.width, g.height), const [Color(0xFFE9DFC9), Color(0xFFD6C8AB), Color(0xFFB7A684)], const [0, 0.5, 1]));
    // Ein kariertes Tischtuch.
    for (var x = -2.0; x < g.width + 4; x += 7) {
      c.drawRect(Rect.fromLTWH(x, 0, 3.5, g.height), Paint()..color = const Color(0x2E4B7C78));
    }
    for (var y = -1.0; y < g.height + 4; y += 7) {
      c.drawRect(Rect.fromLTWH(0, y, g.width, 3.5), Paint()..color = const Color(0x2E4B7C78));
    }
    s.koernung(Path()..addRect(Offset.zero & g), 700, const Color(0x30FFFFFF), const Color(0x22403018), r: 0.12);
    // Krümel. Es war ein langer Abend.
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(s.z.zwischen(0, g.width), s.z.zwischen(0, g.height)), s.z.zwischen(0.12, 0.42), const Color(0xAA9A6C34));
    }
    if (p.heft case final h?) _heft(c, s, h);
    final r = RRect.fromRectAndRadius(p.gehaeuse, const Radius.circular(3.4));
    c
      ..drawRRect(r.shift(const Offset(0.7, 1.2)), Paint()
        ..color = const Color(0x88140C04)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1))
      ..drawRRect(r.inflate(0.4), Paint()..shader = ui.Gradient.linear(p.gehaeuse.topLeft, p.gehaeuse.bottomRight, const [Color(0xFF8FA6A2), Color(0xFF3B4A4A), Color(0xFF6C817E)], const [0, 0.5, 1]))
      ..drawRRect(r, Paint()..color = const Color(0xFF0E1113));
    // Ein Sprung in der Ecke. Joannas Handy hat schon anderes gesehen.
    final e = p.gehaeuse.topLeft + const Offset(1.2, 1);
    for (final (w, l) in const [(0.5, 5.2), (0.9, 7.0), (1.25, 3.8)]) {
      s.strich(e, e + Offset.fromDirection(w, l), const Color(0x44C8D8E0), 0.1);
    }
  }

  static void _heft(Canvas c, Stift s, Rect h) {
    for (final (d, f) in const [(0.9, Color(0xFF4A5B4E)), (0.0, Color(0xFFF6EFDC))]) {
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(h.inflate(d), Radius.circular(0.8 + d))), f, h: d > 0 ? 1.1 : 0.1, glanz: 0.08, tief: 0.06);
    }
    for (var y = h.top + 5; y < h.bottom - 1; y += 2.6) {
      s.strich(Offset(h.left + 1, y), Offset(h.right - 1, y), const Color(0x2C4B6C88), 0.12);
    }
    for (var x = h.left + 3; x < h.right - 2; x += 3.2) {
      s
        ..kreis(Offset(x, h.top + 1.1), 0.5, const Color(0xFF5B5648))
        ..strich(Offset(x, h.top + 1.1), Offset(x + 0.2, h.top - 1.3), const Color(0xFFB9BEC2), 0.36);
    }
  }

  /// Das Bild auf dem Schirm, die Kreise und was der Finger gerade malt.
  void schirm(Canvas c, {List<Offset> pfad = const [], double wackel = 0}) {
    final b = p.bild, n = spiel.nah;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(2)))
      ..translate(b.center.dx + wackel, b.center.dy)
      ..scale(p.m * n)
      ..translate(-spiel.mitte.dx, -spiel.mitte.dy);
    szene(c, spiel.zeit);
    for (final d in spiel.gesucht) {
      if (d.kreis == null) continue;
      final (o, _) = HandyfotoSpiel.ort(d.art, spiel.zeit);
      _kreis(c, [for (final q in d.kreis!) q + o], (0.5 / p.m) / n, auf: d.seit / 0.5, blass: d.zeigt(spiel.zeit) ? 1 : 0.4);
    }
    if (pfad.length > 1) _kreis(c, pfad, (0.5 / p.m) / n);
    c.restore();
    // In der Ecke steht, wann das war. Quer liegt oben schon die Überschrift.
    final feld = RRect.fromRectAndRadius(Rect.fromLTWH(b.left + 1.2, p.hoch ? b.top + 1.2 : b.bottom - 5, 9.6, 3.8), const Radius.circular(1.9));
    c.drawRRect(feld, Paint()..color = const Color(0x88101416));
    maleText(c, uhrzeit, feld.center, 2.5, const Color(0xFFF4F1E8), dick: FontWeight.w700);
  }

  static void _kreis(Canvas c, List<Offset> q, double b, {double auf = 1, double blass = 1}) {
    final w = Path()..moveTo(q.first.dx, q.first.dy);
    final bis = (q.length * auf.clamp(0.0, 1.0)).ceil().clamp(2, q.length);
    for (var i = 1; i < bis; i++) {
      final m = (q[i - 1] + q[i]) / 2;
      w.quadraticBezierTo(q[i - 1].dx, q[i - 1].dy, m.dx, m.dy);
    }
    for (final (k, f) in [(2.5, Color.fromRGBO(30, 20, 0, 0.35 * blass)), (1.7, marker.withValues(alpha: blass))]) {
      c.drawPath(w, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = f);
    }
  }

  /// Die zwei Sekunden als Streifen, darauf der Augenblick, den man gerade sieht.
  void zeitstreifen(Canvas c, {(double, double)? hier, double zeit = 0}) {
    final r = p.streifen, x = p.beiZeit(spiel.zeit);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.2)));
    _bild(c, _stuecke, r);
    c
      ..drawRect(Rect.fromLTRB(r.left, r.top, x, r.bottom), Paint()..color = const Color(0x22000000))
      ..drawRect(Rect.fromLTRB(x, r.top, r.right, r.bottom), Paint()..color = const Color(0x77080A0C));
    if (hier != null) {
      final k = 0.35 + 0.25 * math.sin(zeit * 5);
      c.drawRect(Rect.fromLTRB(p.beiZeit(hier.$1), r.top, p.beiZeit(hier.$2), r.bottom), Paint()..color = Color.fromRGBO(255, 214, 130, k));
    }
    c.restore();
    for (final d in spiel.gesucht) {
      if (d.kreis != null) c.drawCircle(Offset(p.beiZeit(d.um), r.bottom - 0.9), 0.7, Paint()..color = marker);
    }
    final griff = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, r.center.dy), width: 1.3, height: r.height + 1.8), const Radius.circular(0.65));
    c
      ..drawRRect(griff.inflate(0.3), Paint()..color = const Color(0xAA000000))
      ..drawRRect(griff, Paint()..color = const Color(0xFFFFFFFF));
  }

  void knoepfe(Canvas c, {int gedrueckt = -1}) {
    for (final (i, r) in p.knoepfe.indexed) {
      final an = i == 0 || (i == 1 ? spiel.nahZiel > 1.02 : spiel.nahZiel < HandyfotoSpiel.naehen.last - 0.02), f = Color.fromRGBO(244, 241, 232, an ? 1 : 0.35), o = r.center, d = r.width / 2;
      c.drawCircle(o, d * (gedrueckt == i ? 0.92 : 1), Paint()..color = i == 0 ? const Color(0xFF2F5A58) : const Color(0xFF2A3033));
      final strich = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.62
        ..strokeCap = StrokeCap.round
        ..color = f;
      if (i == 0) {
        if (spiel.spielt) {
          for (final x in const [-1.0, 1.0]) {
            c.drawLine(o + Offset(x, -1.5), o + Offset(x, 1.5), strich..strokeWidth = 0.9);
          }
        } else {
          c.drawPath(vieleck([o + const Offset(-1.2, -1.8), o + const Offset(2, 0), o + const Offset(-1.2, 1.8)]), Paint()..color = f);
        }
      } else {
        // Eine Lupe mit Minus oder Plus.
        final l = o + const Offset(-0.5, -0.5);
        c
          ..drawCircle(l, 1.75, strich)
          ..drawLine(l + const Offset(1.3, 1.3), o + const Offset(2, 2), strich..strokeWidth = 0.8)
          ..drawLine(l - const Offset(0.8, 0), l + const Offset(0.8, 0), strich..strokeWidth = 0.42);
        if (i == 2) c.drawLine(l - const Offset(0, 0.8), l + const Offset(0, 0.8), strich);
      }
    }
  }

  /// Was gefunden ist, als runder Ausschnitt. Der Rest bleibt ein Fragezeichen.
  void funde(Canvas c) {
    final da = [for (final d in spiel.gesucht) if (d.kreis != null) d];
    for (final (i, r) in p.funde.indexed) {
      final o = r.center, d = r.width / 2, x = i < da.length ? da[i] : null;
      if (x == null) {
        for (var k = 0; k < 18; k++) {
          c.drawArc(Rect.fromCircle(center: o, radius: d * 0.96), k * math.pi / 9, math.pi / 14, false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.26
            ..color = p.hoch ? const Color(0x88F4F1E8) : const Color(0x885B5648));
        }
        maleText(c, '?', o, d * 0.9, p.hoch ? const Color(0x88F4F1E8) : const Color(0x995B5648), schrift: MSchriftFamilie.papierHand);
        continue;
      }
      final bild = _ausschnitt[x] ??= rastere(Size.square(r.width * dichte), (c) {
        final (a, g) = HandyfotoSpiel.ort(x.art, x.um);
        final k = r.width * dichte / (g * 3);
        c
          ..clipPath(kreisPfad(Offset(r.width, r.width) * dichte / 2, r.width * dichte / 2 - 0.5))
          ..translate(r.width * dichte / 2, r.width * dichte / 2)
          ..scale(k)
          ..translate(-a.dx, -a.dy);
        szene(c, x.um);
      });
      final auf = Curves.easeOutBack.transform((x.seit / 0.5).clamp(0.0, 1.0));
      final z = Rect.fromCircle(center: o, radius: d * auf);
      c.drawCircle(o + const Offset(0.2, 0.4), d * auf, Paint()..color = const Color(0x55000000));
      _bild(c, bild, z);
      c.drawCircle(o, d * auf, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = p.hoch ? 0.45 : 0.7
        ..color = marker);
    }
  }
}
