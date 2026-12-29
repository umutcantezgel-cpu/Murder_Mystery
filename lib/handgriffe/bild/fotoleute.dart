import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../ui/widgets/portrait.dart';
import '../stofflupe_spiel.dart';
import 'mime.dart' show Hand, Mime;
import 'stift.dart';
import 'stoffe.dart';

/// Eine Person auf dem Gruppenbild, in Hundertsteln der Büste: Kopfmitte bei (50, 41), Schultern bei 78. Der Kopf ist ein fertiges Bild, die Kleider sind
/// Flächen aus [Stoffe], damit man sie beliebig nah ansehen kann.
class Fotoperson {
  Fotoperson(this.wer, LookDef look, this._stoffe) {
    const px = 430.0;
    // Mützen und Hüte, auf die es ankommt, kommen später aus Stoff dazu.
    final l = LookDef(
      coat: '#${(wer.farbe & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
      skin: look.skin,
      hair: look.hair,
      hat: wer.kopf.isEmpty ? look.hat : 'none',
      build: look.build,
      outfit: look.outfit,
      headColor: look.headColor,
      gender: look.gender,
      clothing: 'Pullover',
      feature: look.feature,
    );
    final miene = switch (wer.tut) {
      'ruft' => const Miene(hoch: 1.5, weite: 1.15, winkel: 0.8, breite: 0.95, offen: 0.95, roete: 0.7),
      'schreibt' => const Miene(hoch: 0.4, weite: 0.8, winkel: 1, breite: 1, roete: 0.5, blick: Offset(0, 1.4)),
      'schlaeft' => const Miene(hoch: 0.6, winkel: 1.1, breite: 1.1, offen: 0.25, roete: 0.5),
      'grummelt' => const Miene(innen: 1.2, aussen: -0.4, hoch: -0.3, weite: 0.84, winkel: -0.5, schmal: 0.3),
      _ => Miene(hoch: 0.6, aussen: 0.3, weite: 0.9, unterlid: 0.6, winkel: 1.3, breite: 1.16, offen: wer.name.length.isEven ? 0.35 : 0.12, roete: 0.5),
    };
    final maler = PortraitPainter(look: l, background: false, fein: true, miene: miene, lid: wer.tut == 'schlaeft' ? 1 : 0), m = maler.masse(px);
    _schulter = math.min(m.schulter, 40);
    haut = l.skin.length == 7 ? Color(0xFF000000 | (int.tryParse(l.skin.substring(1), radix: 16) ?? 0xE0B89A)) : const Color(0xFFE0B89A);
    _haar = l.hair.length == 7 ? Color(0xFF000000 | (int.tryParse(l.hair.substring(1), radix: 16) ?? 0x3B2A20)) : const Color(0xFF3B2A20);
    ui.Image teil(Rect r, double k, {required bool kopf}) {
      final g = px * k, e = m.mass * g / 100;
      return rastere(r.size * e, (c) {
        c.translate(-g / 2 - (r.left - 50) * e, -m.hoch * g / 100 - (r.top - 50) * e);
        maler.maleTeil(c, Size.square(g), kopf: kopf);
      });
    }

    _kopf = teil(_kopfrand, 1, kopf: true);
    _hinten = teil(_hintenrand, 0.5, kopf: false);
    _hals = m.kopf * 0.52;
  }

  static const _kopfrand = Rect.fromLTRB(20, -2, 80, 92), _hintenrand = Rect.fromLTRB(4, 8, 96, 112);

  final Fotomensch wer;
  final Stoffe _stoffe;
  late final double _schulter, _hals;
  late final Color haut, _haar;
  late final ui.Image _kopf, _hinten;

  void dispose() {
    _kopf.dispose();
    _hinten.dispose();
  }

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  Color get _farbe => Color(wer.farbe);
  Color get _unter => Color(wer.unter);
  Paint _tuch(String stoff, Color f, {double dreh = 0}) => _stoffe.pinsel(stoff, f, dreh: dreh, um: const Offset(50, 78));

  /// Schultern und Leib, mit den Armen links und rechts.
  Path _leib({double weit = 0}) {
    final s = _schulter + weit, h = _hals + math.min(weit, 1.5);
    return Path()
      ..moveTo(50 - s - 7, 176)
      ..cubicTo(50 - s - 6.4, 120, 50 - s - 4, 88, 50 - s + 4.5, 81.8)
      ..cubicTo(50 - s * 0.62, 77.4, 50 - h - 5.5, 75.6, 50 - h - 0.4, 69.5)
      ..lineTo(50 + h + 0.4, 69.5)
      ..cubicTo(50 + h + 5.5, 75.6, 50 + s * 0.62, 77.4, 50 + s - 4.5, 81.8)
      ..cubicTo(50 + s + 4, 88, 50 + s + 6.4, 120, 50 + s + 7, 176)
      ..close();
  }

  /// Eine Weste: der Leib ohne die Ärmel, vorn spitz ausgeschnitten.
  Path _weste(double bis) {
    final s = _schulter, h = (_hals + 3.4) * 1.35;
    return Path()
      ..moveTo(50 - s + 7, 176)
      ..cubicTo(50 - s + 9, 130, 50 - s + 8, 104, 50 - s + 4.4, 81.8)
      ..quadraticBezierTo(50 - s * 0.62, 78, 50 - h, 74)
      ..quadraticBezierTo(50 - h * 0.6, 71 + (bis - 71) * 0.5, 50, bis)
      ..quadraticBezierTo(50 + h * 0.6, 71 + (bis - 71) * 0.5, 50 + h, 74)
      ..quadraticBezierTo(50 + s * 0.62, 78, 50 + s - 4.4, 81.8)
      ..cubicTo(50 + s - 8, 104, 50 + s - 9, 130, 50 + s - 7, 176)
      ..close();
  }

  /// Licht von links oben, Schatten nach rechts und unter dem Kinn, dazu die Falten an den Ärmeln.
  void _form(Canvas c, Path p, {bool aermel = true}) {
    c
      ..save()
      ..clipPath(p)
      ..drawRect(
        const Rect.fromLTRB(0, 60, 100, 180),
        Paint()..shader = ui.Gradient.linear(const Offset(6, 74), const Offset(98, 104), const [Color(0x2EFFF4E0), Color(0x0AFFF4E0), Color(0x14000000), Color(0x66000000)], const [0, 0.35, 0.62, 1]),
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(51, 72), width: 34, height: 20),
        Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
      );
    if (aermel) {
      for (final v in const [-1.0, 1.0]) {
        final x = 50 + v * (_schulter - 7.5);
        final naht = Path()
          ..moveTo(x + v * 2.6, 94)
          ..cubicTo(x + v * 0.4, 108, x - v * 0.6, 130, x + v * 0.6, 176);
        c
          ..drawPath(naht, _z(const Color(0x4D000000), 3.4)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2))
          ..drawPath(naht, _z(const Color(0x8C000000), 0.8));
      }
    }
    c.restore();
  }

  void _flaeche(Canvas c, Path p, Paint tuch, Color f, {bool form = true, bool aermel = true, double rand = 1.1}) {
    c.drawPath(p, tuch);
    if (form) _form(c, p, aermel: aermel);
    c.drawPath(p, _z(ton(f, -0.66), rand));
  }

  /// Ein Bündchen am Hals: gerippt, rund oder spitz.
  void _buendchen(Canvas c, Color f, {double tief = 9, double dick = 3.6, bool spitz = false}) {
    final h = _hals + 3.2;
    final p = Path()..moveTo(50 - h, 70.5);
    spitz ? (p..lineTo(50, 70.5 + tief * 1.5)..lineTo(50 + h, 70.5)) : p.cubicTo(50 - h + 1, 70.5 + tief * 1.2, 50 + h - 1, 70.5 + tief * 1.2, 50 + h, 70.5);
    c
      ..drawPath(p, _z(ton(f, -0.64), dick + 1.3)..strokeCap = StrokeCap.butt)
      ..drawPath(p, _z(ton(f, -0.1), dick)..strokeCap = StrokeCap.butt);
    for (final m in p.computeMetrics()) {
      for (var d = 0.6; d < m.length; d += 1.35) {
        final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx) * dick * 0.44;
        c.drawLine(t.position - n, t.position + n, _z(ton(f, d < m.length / 2 ? 0.2 : 0.06), 0.5));
      }
    }
  }

  /// Der Ausschnitt mit Hals.
  void _halsschatten(Canvas c, {double tief = 9, bool spitz = false}) {
    final h = _hals + 3.2, o = _hals * 0.9, p = Path()..moveTo(50 - o, 54);
    p.cubicTo(50 - o, 65, 50 - _hals, 68.4, 50 - h, 70.5);
    spitz ? (p..lineTo(50, 70.5 + tief * 1.5)..lineTo(50 + h, 70.5)) : p.cubicTo(50 - h + 1, 70.5 + tief * 1.2, 50 + h - 1, 70.5 + tief * 1.2, 50 + h, 70.5);
    p
      ..cubicTo(50 + _hals, 68.4, 50 + o, 65, 50 + o, 54)
      ..close();
    c
      ..drawPath(p, Paint()..color = ton(haut, -0.1))
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(50, 62), const Offset(50, 80), const [Color(0x8C3A1A10), Color(0x1A3A1A10)]));
  }

  /// Keil im offenen Kleidungsstück, in dem man sieht, was darunter ist.
  Path _keil(double bis, {double breit = 1}) {
    final h = (_hals + 3.4) * breit;
    return Path()
      ..moveTo(50 - h, 69)
      ..lineTo(50 - h, 71)
      ..quadraticBezierTo(50 - h * 0.55, 71 + (bis - 71) * 0.5, 50 - 0.6, bis)
      ..lineTo(50 + 0.6, bis)
      ..quadraticBezierTo(50 + h * 0.55, 71 + (bis - 71) * 0.5, 50 + h, 71)
      ..lineTo(50 + h, 69)
      ..close();
  }

  void _kragen(Canvas c, Color f, {double lang = 11}) {
    for (final v in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(50 + v * (_hals + 2), 66.5)
        ..lineTo(50 + v * (_hals + 5.4), 72)
        ..lineTo(50 + v * 7.4, 71 + lang)
        ..lineTo(50 + v * 0.8, 74.5)
        ..close();
      c
        ..drawPath(p.shift(const Offset(0.5, 1)), Paint()..color = const Color(0x4D000000))
        ..drawPath(p, _tuch(wer.unterstoff, f))
        ..drawPath(p, Paint()..color = v < 0 ? const Color(0x14FFFFFF) : const Color(0x1F000000))
        ..drawPath(p, _z(ton(f, -0.55), 0.8));
    }
  }

  void _knopf(Canvas c, Offset o, Color f, [double r = 1.5]) {
    c
      ..drawCircle(o + const Offset(0.35, 0.5), r, Paint()..color = const Color(0x73000000))
      ..drawCircle(o, r, Paint()..color = f)
      ..drawCircle(o, r, _z(ton(f, -0.45), 0.3))
      ..drawCircle(o - Offset(r * 0.3, r * 0.35), r * 0.26, Paint()..color = const Color(0x99FFFFFF));
    for (final v in const [-0.42, 0.42]) {
      c.drawCircle(o + Offset(v, 0.1), 0.24, Paint()..color = ton(f, -0.62));
    }
  }

  void male(Canvas c) {
    final fein = Paint()..filterQuality = FilterQuality.medium, f = _farbe, u = _unter;
    void bild(ui.Image i, Rect r) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, fein);
    c.drawPath(
      _leib(weit: 2).shift(const Offset(1.6, 2.4)),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    bild(_hinten, _hintenrand);
    final leib = _leib(weit: wer.stoff == 'daune' ? 2.4 : wer.stoff == 'zopf' ? 1.4 : 0);
    switch (wer.stueck) {
      case 'strickjacke' || 'blazer' || 'jacke':
        final bis = switch (wer.stueck) { 'strickjacke' => 116.0, 'blazer' => 112.0, _ => 88.0 };
        _halsschatten(c, tief: 7);
        _flaeche(c, leib, _tuch(wer.stoff, f), f);
        final keil = _keil(bis);
        c
          ..save()
          ..clipPath(keil);
        c.drawPath(_leib(weit: 3), _tuch(wer.unterstoff, u));
        _form(c, _leib(weit: 3), aermel: false);
        _halsschatten(c, tief: 7);
        if (wer.stueck != 'jacke') {
          c.drawLine(const Offset(50.4, 80), Offset(50.4, bis), _z(const Color(0x40000000), 0.5));
          for (var y = 84.0; y < bis - 6; y += 8) {
            _knopf(c, Offset(50, y), ton(u, 0.3), 0.9);
          }
        }
        c.restore();
        if (wer.stueck != 'jacke') _kragen(c, u, lang: 9);
        _vorn(c, bis);
      case 'weste':
        // Hemd mit Ärmeln, darüber die Weste.
        _halsschatten(c, tief: 7);
        _flaeche(c, _leib(), _tuch(wer.unterstoff, u), u);
        _flaeche(c, _weste(108), _tuch(wer.stoff, f), f, aermel: false);
        _kragen(c, u, lang: 9);
        c.drawLine(const Offset(50, 108), const Offset(50, 176), _z(const Color(0x8C000000), 0.7));
        for (final y in const [112.0, 122.0, 132.0]) {
          _knopf(c, Offset(48.2, y), const Color(0xFF5A4632));
        }
      case 'latzhose' || 'schuerze':
        _halsschatten(c);
        _flaeche(c, _leib(), _tuch(wer.unterstoff, u), u);
        _buendchen(c, u, dick: 2.6);
        _latz(c, f);
      case 'hemd':
        _halsschatten(c, tief: 7);
        _flaeche(c, leib, _tuch(wer.stoff, f), f);
        _halsschatten(c, tief: 7);
        _kragen(c, f);
        c
          ..drawLine(const Offset(48, 80), const Offset(48, 176), _z(const Color(0x4D000000), 0.5))
          ..drawLine(const Offset(52, 80), const Offset(52, 176), _z(const Color(0x66000000), 0.6));
        for (var y = 86.0; y < 140; y += 10) {
          _knopf(c, Offset(50, y), const Color(0xFFEFE8DA), 1.1);
        }
      case 'kleid':
        _halsschatten(c);
        _flaeche(c, leib, _tuch(wer.stoff, f), f);
        _halsschatten(c, tief: 7);
        _kragen(c, ton(f, 0.2), lang: 8);
        for (var y = 86.0; y < 108; y += 8) {
          _knopf(c, Offset(50, y), const Color(0xFFEFE8DA), 1);
        }
        c.drawLine(Offset(50 - _schulter + 8, 116), Offset(50 + _schulter - 8, 116), _z(ton(f, -0.5), 4));
      case 'kapuze':
        final k = Path()
          ..moveTo(50 - _hals - 15, 84)
          ..cubicTo(50 - _hals - 18, 66, 50 - _hals - 6, 60, 50, 60)
          ..cubicTo(50 + _hals + 6, 60, 50 + _hals + 18, 66, 50 + _hals + 15, 84)
          ..close();
        _flaeche(c, k, _tuch(wer.stoff, ton(f, -0.2)), f);
        _flaeche(c, leib, _tuch(wer.stoff, f), f);
        _halsschatten(c, tief: 11);
        _buendchen(c, f, tief: 11, dick: 4.6);
        for (final v in const [-1.0, 1.0]) {
          c
            ..drawLine(Offset(50 + v * 4, 82), Offset(50 + v * 4.8, 102), _z(ton(f, -0.6), 1.7))
            ..drawLine(Offset(50 + v * 4, 82), Offset(50 + v * 4.8, 102), _z(const Color(0xFFE4DDCC), 1));
        }
      default:
        _flaeche(c, leib, _tuch(wer.stoff, f), f);
        _halsschatten(c);
        if (wer.beiwerk.contains('kragen')) _kragen(c, u, lang: 8);
        _buendchen(c, f, dick: wer.stoff == 'baumwolle' ? 2.6 : 4.2);
    }
    if (wer.tuch case final t?) _halstuch(c, Color(t));
    _zier(c);
    bild(_kopf, _kopfrand);
    switch (wer.kopf) {
      case 'muetze':
        _muetze(c);
      case 'hut':
        _hut(c);
      case 'detektiv':
        _detektivhut(c);
    }
    if (wer.beiwerk.contains('kopflampe')) _amHals(c, lampe: true);
    if (wer.beiwerk.contains('kopfhoerer')) _amHals(c, lampe: false);
    if (wer.tut == 'schreibt') _heft(c);
    if (wer.tut == 'ruft') _trichter(c);
  }

  /// Knopfleiste, Revers oder Reißverschluss.
  void _vorn(Canvas c, double bis) {
    final f = _farbe, h = _hals + 3.4;
    if (wer.stueck == 'jacke') {
      for (final v in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(50 + v * (h - 1), 66)
          ..lineTo(50 + v * (h + 4.4), 72.5)
          ..lineTo(50 + v * 5.6, 90)
          ..lineTo(50 + v * 0.6, 86)
          ..close();
        c
          ..drawPath(p.shift(const Offset(0.4, 1)), Paint()..color = const Color(0x59000000))
          ..drawPath(p, _tuch(wer.stoff == 'daune' ? 'glatt' : wer.stoff, ton(f, 0.05)))
          ..drawPath(p, _z(ton(f, -0.6), 0.9));
      }
      c
        ..drawLine(const Offset(50, 88), const Offset(50, 176), _z(const Color(0xFF1C1A1E), 1.5))
        ..drawLine(const Offset(50, 88), const Offset(50, 176), _z(const Color(0xFFB9B4A6), 0.5))
        ..drawRRect(RRect.fromLTRBR(49, 89, 51, 94, const Radius.circular(0.8)), Paint()..color = const Color(0xFFD5CFBF));
      return;
    }
    if (wer.stueck == 'blazer') {
      for (final v in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(50 + v * (h - 1.4), 67.5)
          ..lineTo(50 + v * (h + 5.6), 73.5)
          ..lineTo(50 + v * (h + 7.4), 85)
          ..lineTo(50 + v * (h + 3.6), 87)
          ..lineTo(50 + v * (h + 6.2), 90)
          ..lineTo(50 + v * 0.4, bis)
          ..quadraticBezierTo(50 + v * h * 0.5, 71 + (bis - 71) * 0.48, 50 + v * (h - 1.4), 71)
          ..close();
        c
          ..drawPath(p.shift(const Offset(0.6, 1)), Paint()..color = const Color(0x4D000000))
          ..drawPath(p, _tuch(wer.stoff, ton(f, 0.06), dreh: v * 0.5))
          ..drawPath(p, Paint()..color = v < 0 ? const Color(0x0FFFFFFF) : const Color(0x24000000))
          ..drawPath(p, _z(ton(f, -0.62), 0.9));
      }
      c.drawLine(Offset(50, bis), const Offset(49, 176), _z(const Color(0x99000000), 0.8));
      _knopf(c, Offset(48, bis + 5), ton(f, -0.4), 1.7);
      return;
    }
    // Strickjacke: eine gerippte Blende rundherum und Holzknöpfe.
    final p = Path()
      ..moveTo(50 - h, 70)
      ..quadraticBezierTo(50 - h * 0.6, 71 + (bis - 71) * 0.5, 50, bis)
      ..lineTo(50, 176)
      ..moveTo(50, bis)
      ..quadraticBezierTo(50 + h * 0.6, 71 + (bis - 71) * 0.5, 50 + h, 70);
    c
      ..drawPath(p, _z(ton(f, -0.64), 5.6))
      ..drawPath(p, _z(ton(f, -0.06), 4.4));
    for (final m in p.computeMetrics()) {
      for (var d = 0.5; d < m.length; d += 1.3) {
        final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx) * 1.9;
        c.drawLine(t.position - n, t.position + n, _z(ton(f, 0.16), 0.45));
      }
    }
    for (var y = bis + 3; y < 150; y += 11) {
      _knopf(c, Offset(50, y), const Color(0xFF9A6B3C), 1.9);
    }
  }

  void _latz(Canvas c, Color f) {
    final hose = wer.stueck == 'latzhose', b = hose ? 15.5 : 17.0, oben = hose ? 92.0 : 88.0, s = _schulter;
    for (final v in const [-1.0, 1.0]) {
      final t = Path()
        ..moveTo(50 + v * (hose ? b - 3 : b - 2), oben + 2)
        ..quadraticBezierTo(50 + v * (hose ? b + 1 : 13), 84, 50 + v * (hose ? b + 2.6 : _hals + 3), hose ? 76.8 : 71);
      c
        ..drawPath(t, _z(ton(f, -0.6), hose ? 6.2 : 3.6)..strokeCap = StrokeCap.butt)
        ..drawPath(t, _z(ton(f, 0.02), hose ? 5 : 2.5)..strokeCap = StrokeCap.butt);
    }
    final p = Path()
      ..moveTo(50 - b, oben)
      ..lineTo(50 + b, oben)
      ..cubicTo(50 + b + 1, 104, 50 + s - 16, 112, 50 + s - 7, 122)
      ..lineTo(50 + s - 6, 176)
      ..lineTo(50 - s + 6, 176)
      ..lineTo(50 - s + 7, 122)
      ..cubicTo(50 - s + 16, 112, 50 - b - 1, 104, 50 - b, oben)
      ..close();
    c.drawPath(p.shift(const Offset(0.6, 1.2)), Paint()..color = const Color(0x4D000000));
    _flaeche(c, p, _tuch(wer.stoff, f), f, aermel: false);
    final naht = _z(ton(f, 0.5).withValues(alpha: 0.7), 0.4);
    c.drawLine(Offset(50 - b + 1.4, oben + 1.8), Offset(50 + b - 1.4, oben + 1.8), naht);
    if (!hose) return;
    final tasche = eckPfad(const Offset(50, 106), 17, 12, 1.4);
    c
      ..drawPath(tasche, _z(ton(f, -0.5), 0.8))
      ..drawPath(eckPfad(const Offset(50, 106), 15.4, 10.4, 1), naht)
      ..drawLine(const Offset(46, 100), const Offset(46, 112), naht);
    for (final v in const [-1.0, 1.0]) {
      _knopf(c, Offset(50 + v * (b - 3), oben + 4), const Color(0xFFC79A3F), 2);
    }
  }

  void _halstuch(Canvas c, Color f) {
    final h = _hals + 4;
    final p = Path()
      ..moveTo(50 - h - 1, 68)
      ..cubicTo(50 - h - 5, 74, 50 - h - 1, 80, 50 - 5, 84)
      ..lineTo(50 - 9, 104)
      ..quadraticBezierTo(50 - 2, 108, 50 + 4, 103)
      ..lineTo(50 + 3, 85)
      ..cubicTo(50 + h, 81, 50 + h + 5, 74, 50 + h + 1, 68)
      ..cubicTo(50 + h * 0.5, 76, 50 - h * 0.5, 76, 50 - h - 1, 68)
      ..close();
    c
      ..drawPath(p.shift(const Offset(0.8, 1.6)), Paint()..color = const Color(0x66000000))
      ..drawPath(p, _tuch('baumwolle', f))
      ..save()
      ..clipPath(p);
    if (wer.muster == 'fuchs') {
      for (final (i, o) in const [Offset(37, 74), Offset(46, 79), Offset(57, 77), Offset(64, 72), Offset(46, 90), Offset(50, 98)].indexed) {
        _fuchs(c, o, i.isEven ? 1 : -1);
      }
    } else {
      for (var i = 0; i < 40; i++) {
        c.drawCircle(Offset(32 + (i * 7.3) % 38, 68 + (i * 5.1) % 38), 0.7, Paint()..color = ton(f, 0.55));
      }
    }
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(34, 70), const Offset(68, 92), const [Color(0x24FFFFFF), Color(0x00000000), Color(0x66000000)], const [0, 0.5, 1]))
      ..drawPath(
        Path()
          ..moveTo(50 - 5, 84)
          ..quadraticBezierTo(50 - 1, 81, 50 + 3, 85)
          ..moveTo(50 - 3, 86)
          ..lineTo(50 - 5, 100)
          ..moveTo(50 - h + 2, 75)
          ..quadraticBezierTo(50 - 6, 80, 50 + 2, 81),
        _z(const Color(0x73000000), 0.7),
      )
      ..restore()
      ..drawPath(p, _z(ton(f, -0.6), 1));
  }

  static void _fuchs(Canvas c, Offset o, double v) {
    final hell = Paint()..color = const Color(0xFFFFF1DA);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(v * 0.72, 0.72)
      ..drawPath(
        Path()
          ..moveTo(-3.6, 1.6)
          ..quadraticBezierTo(-3.4, -0.6, -1, -0.6)
          ..lineTo(1.6, -0.8)
          ..lineTo(2, -2.4)
          ..lineTo(2.8, -1.4)
          ..lineTo(3.6, -2.2)
          ..lineTo(3.8, -0.8)
          ..lineTo(5, 0.2)
          ..lineTo(3.4, 0.6)
          ..lineTo(2.6, 2.6)
          ..lineTo(1.9, 2.6)
          ..lineTo(1.9, 1)
          ..lineTo(-1.4, 1)
          ..lineTo(-1.8, 2.6)
          ..lineTo(-2.5, 2.6)
          ..lineTo(-2.6, 1.2)
          ..quadraticBezierTo(-3.8, 3.6, -5.8, 2.4)
          ..quadraticBezierTo(-4.4, 2.4, -3.6, 1.6)
          ..close(),
        hell,
      )
      ..restore();
  }

  void _zier(Canvas c) {
    final b = wer.beiwerk;
    void nadel(Offset o, double r, Color f, [void Function(Offset o)? bild]) {
      c
        ..drawCircle(o + const Offset(0.4, 0.7), r, Paint()..color = const Color(0x73000000))
        ..drawCircle(o, r, Paint()..color = f)
        ..drawCircle(o, r, _z(ton(f, -0.4), 0.4));
      bild?.call(o);
      c.drawArc(Rect.fromCircle(center: o, radius: r * 0.7), 3.6, 1, false, _z(const Color(0x99FFFFFF), 0.4));
    }

    if (b.contains('anstecker')) {
      for (final (o, r, f) in const [(Offset(26, 92), 2.6, Color(0xFFE2B23C)), (Offset(32, 99), 2.2, Color(0xFF5E9BB0)), (Offset(25, 102), 2.4, Color(0xFFE9E2D0)), (Offset(70, 95), 2.5, Color(0xFF8A5AA0)), (Offset(75, 103), 2.2, Color(0xFFD97B3A))]) {
        nadel(o, r, f, (o) => c.drawPath(vieleck([for (var i = 0; i < 10; i++) o + Offset(math.sin(i * math.pi / 5), -math.cos(i * math.pi / 5)) * r * (i.isEven ? 0.7 : 0.3)]), Paint()..color = ton(f, -0.45)));
      }
    }
    if (b.contains('brosche')) nadel(const Offset(68, 90), 2.6, const Color(0xFFB4453A), (o) => c.drawPath(vieleck([o + const Offset(-1, -2.4), o + const Offset(0, -3.8), o + const Offset(1, -2.4)]), Paint()..color = const Color(0xFFD9A23C)));
    if (b.contains('einspruch')) {
      nadel(const Offset(66, 88), 3.2, const Color(0xFFF2EBDA), (o) {
        c
          ..drawLine(o + const Offset(0, -1.8), o + const Offset(0, 0.6), _z(const Color(0xFF274B78), 0.9))
          ..drawCircle(o + const Offset(0, 1.9), 0.5, Paint()..color = const Color(0xFF274B78));
      });
    }
    if (b.contains('einstecktuch')) {
      c
        ..drawPath(vieleck(const [Offset(65, 96), Offset(67, 90), Offset(69.4, 94.4), Offset(72, 90.6), Offset(74, 96)]), Paint()..color = const Color(0xFFF2EBDA))
        ..drawLine(const Offset(64, 96.4), const Offset(75, 96.4), _z(const Color(0x99000000), 0.9));
    }
    if (b.contains('stift')) {
      c
        ..drawLine(const Offset(33.6, 86), const Offset(35.4, 97), _z(const Color(0xFF16181C), 1.9))
        ..drawLine(const Offset(33.6, 86), const Offset(35.4, 97), _z(const Color(0xFFC8CDD4), 1.2));
    }
    if (b.contains('saturn')) {
      const o = Offset(70, 97);
      c
        ..drawCircle(o, 3, Paint()..color = const Color(0xFFE8C36A))
        ..drawCircle(o, 3, _z(const Color(0xFF7A5C22), 0.4))
        ..drawPath(gedreht(ovalPfad(Offset.zero, 11, 3), -0.36, o), _z(const Color(0xFFF4E6C0), 0.9));
    }
    if (b.contains('taschen')) {
      for (final (x, y) in const [(33.0, 100.0), (67.0, 100.0), (33.0, 114.0), (67.0, 114.0)]) {
        c
          ..drawPath(eckPfad(Offset(x, y), 11, 9, 1), Paint()..color = const Color(0x1F000000))
          ..drawPath(eckPfad(Offset(x, y), 11, 9, 1), _z(ton(_farbe, -0.6), 0.7));
        _knopf(c, Offset(x, y - 2), const Color(0xFF4A3A2A), 0.9);
      }
    }
  }

  void _amHals(Canvas c, {required bool lampe}) {
    final h = _hals + 5, p = Path()
      ..moveTo(50 - h, 71)
      ..cubicTo(50 - h + 1, 84, 50 + h - 1, 84, 50 + h, 71);
    if (lampe) {
      c
        ..drawPath(p, _z(const Color(0xFF17191E), 3.4))
        ..drawPath(p, _z(const Color(0xFF6B4A8C), 2.4))
        ..drawPath(eckPfad(const Offset(50, 81), 8, 6, 1.6), Paint()..color = const Color(0xFF24262C))
        ..drawCircle(const Offset(50, 81), 2.2, Paint()..color = const Color(0xFFE0694A))
        ..drawCircle(const Offset(49.4, 80.4), 0.7, Paint()..color = const Color(0xCCFFFFFF));
      return;
    }
    c.drawPath(p, _z(const Color(0xFF1B1D22), 2.6));
    for (final v in const [-1.0, 1.0]) {
      final o = Offset(50 + v * (h - 1), 76);
      c
        ..drawPath(gedreht(ovalPfad(Offset.zero, 6.4, 9.6), v * 0.3, o), Paint()..color = const Color(0xFF2A2D34))
        ..drawPath(gedreht(ovalPfad(Offset.zero, 6.4, 9.6), v * 0.3, o), _z(const Color(0xFF0D0E11), 0.6))
        ..drawPath(gedreht(ovalPfad(Offset.zero, 3.4, 5.6), v * 0.3, o), Paint()..color = const Color(0xFF8D939E));
    }
  }

  void _muetze(Canvas c) {
    final f = Color(wer.kopffarbe);
    final p = Path()
      ..moveTo(33.5, 30)
      ..cubicTo(31, 8, 42, 3, 50, 3)
      ..cubicTo(58, 3, 69, 8, 66.5, 30)
      ..quadraticBezierTo(50, 24, 33.5, 30)
      ..close();
    c
      ..drawPath(p, _stoffe.pinsel(wer.kopfstoff, f, um: const Offset(50, 3)))
      ..drawPath(p, Paint()..shader = ui.Gradient.radial(const Offset(43, 11), 28, const [Color(0x2EFFFFFF), Color(0x00000000), Color(0x73000000)], const [0, 0.45, 1]))
      ..drawPath(p, _z(ton(f, -0.66), 1));
    final rand = Path()
      ..moveTo(33.4, 29)
      ..quadraticBezierTo(50, 22.6, 66.6, 29);
    c
      ..drawPath(rand, _z(ton(f, -0.66), 7.4)..strokeCap = StrokeCap.butt)
      ..drawPath(rand, _z(ton(f, -0.08), 6.2)..strokeCap = StrokeCap.butt);
    for (final m in rand.computeMetrics()) {
      for (var d = 0.7; d < m.length; d += 1.6) {
        final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx) * 2.7;
        c.drawLine(t.position - n, t.position + n, _z(ton(f, d < m.length * 0.6 ? 0.24 : 0.08), 0.62));
      }
    }
  }

  void _hut(Canvas c) {
    final f = Color(wer.kopffarbe);
    final krone = Path()
      ..moveTo(35.5, 24)
      ..cubicTo(35, 10, 38, 2, 44, 2.6)
      ..quadraticBezierTo(50, 5.6, 56, 2.6)
      ..cubicTo(62, 2, 65, 10, 64.5, 24)
      ..close();
    final krempe = Path()
      ..moveTo(22, 23)
      ..cubicTo(32, 18, 68, 18, 78, 23)
      ..cubicTo(74, 30, 62, 31, 50, 31)
      ..cubicTo(38, 31, 26, 30, 22, 23)
      ..close();
    final stoff = _stoffe.pinsel(wer.kopfstoff, f, um: const Offset(50, 3));
    c
      ..drawPath(krone, stoff)
      ..drawPath(krone, Paint()..shader = ui.Gradient.linear(const Offset(36, 6), const Offset(66, 20), const [Color(0x2EFFFFFF), Color(0x00000000), Color(0x73000000)], const [0, 0.45, 1]))
      ..drawPath(krone, _z(ton(f, -0.66), 1))
      ..drawPath(vieleck(const [Offset(35.4, 17), Offset(64.6, 17), Offset(64.6, 22.4), Offset(35.4, 22.4)]), Paint()..color = ton(f, -0.55))
      ..drawPath(krempe.shift(const Offset(0, 1.6)), Paint()..color = const Color(0x59000000))
      ..drawPath(krempe, stoff)
      ..drawPath(krempe, Paint()..shader = ui.Gradient.linear(const Offset(24, 18), const Offset(74, 31), const [Color(0x33FFFFFF), Color(0x00000000), Color(0x66000000)], const [0, 0.4, 1]))
      ..drawPath(krempe, _z(ton(f, -0.66), 1));
    // Die Feder eines Eichelhähers.
    final feder = Path()
      ..moveTo(60, 21)
      ..quadraticBezierTo(63, 6, 73, -1)
      ..quadraticBezierTo(74, 10, 63, 21)
      ..close();
    c
      ..drawPath(feder, Paint()..color = const Color(0xFF3F7FB5))
      ..save()
      ..clipPath(feder);
    for (var y = -2.0; y < 22; y += 2.4) {
      c.drawLine(Offset(58, y + 3), Offset(76, y - 2), _z(const Color(0xFF16202C), 0.8));
    }
    c
      ..restore()
      ..drawPath(feder, _z(const Color(0xFF16202C), 0.6))
      ..drawLine(const Offset(61, 21), const Offset(72, 1), _z(const Color(0xFFEDE6D4), 0.5));
  }

  void _detektivhut(Canvas c) {
    final f = Color(wer.kopffarbe), stoff = _stoffe.pinsel(wer.kopfstoff, f, um: const Offset(50, 3));
    void stueck(Path p, double w) => c
      ..drawPath(p, stoff)
      ..drawPath(p, Paint()..shader = ui.Gradient.radial(const Offset(43, 9), 30, const [Color(0x24FFFFFF), Color(0x00000000), Color(0x73000000)], const [0, 0.45, 1]))
      ..drawPath(p, _z(ton(f, -0.66), w));
    stueck(
      Path()
        ..moveTo(34, 27)
        ..cubicTo(32, 9, 42, 3, 50, 3)
        ..cubicTo(58, 3, 68, 9, 66, 27)
        ..close(),
      1,
    );
    // Die Klappen sind oben zusammengebunden.
    for (final v in const [-1.0, 1.0]) {
      stueck(
        Path()
          ..moveTo(50 + v * 15.6, 25)
          ..cubicTo(50 + v * 16, 14, 50 + v * 8, 5, 50 + v * 1, 4)
          ..cubicTo(50 + v * 2, 12, 50 + v * 7, 21, 50 + v * 10, 25)
          ..close(),
        0.8,
      );
      c.drawPath(ovalPfad(Offset(50 + v * 3, 2.6), 5, 3), Paint()..color = ton(f, -0.4));
    }
    stueck(
      Path()
        ..moveTo(30, 26)
        ..cubicTo(36, 21, 64, 21, 70, 26)
        ..cubicTo(66, 33.5, 57, 31.4, 50, 31.4)
        ..cubicTo(43, 31.4, 34, 33.5, 30, 26)
        ..close(),
      1,
    );
  }

  /// Ein aufgeschlagenes Heft, in das jemand gerade etwas zeichnet.
  void _heft(Canvas c) {
    c
      ..save()
      ..translate(50, 122)
      ..rotate(-0.06);
    final s = Stift(c, 3);
    for (final v in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(0, -11)
        ..quadraticBezierTo(v * 9, -14, v * 21, -11)
        ..lineTo(v * 21, 13)
        ..quadraticBezierTo(v * 9, 10, 0, 13)
        ..close();
      s.koerper(p, const Color(0xFFF4ECD8), h: 0.6);
    }
    final t = _z(const Color(0xFF43506A), 0.7);
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset(-18, -7 + i * 3.0), Offset(-4 - (i * 37 % 5).toDouble(), -7.6 + i * 3.0), t);
    }
    // Eine Treppe, Stufe für Stufe.
    final treppe = Path()..moveTo(4, 8);
    for (var i = 0; i < 5; i++) {
      treppe
        ..relativeLineTo(0, -3)
        ..relativeLineTo(2.6, 0);
    }
    c
      ..drawPath(treppe, t)
      ..restore();
    Mime.hand(c, const Offset(66, 116), const Hand(w: -0.7, f: [0.9, 0.7, 0.1, 0.05, 0], spreiz: 0.1, kneif: 1), haut: haut);
    c
      ..drawLine(const Offset(60, 117), const Offset(71, 100), _z(const Color(0xFF3A2A10), 2.2))
      ..drawLine(const Offset(60.6, 116), const Offset(71, 100), _z(const Color(0xFFE2B23C), 1.5));
  }

  /// Eine Hand am Mund, damit es alle hören.
  void _trichter(Canvas c) {
    final f = _farbe;
    final arm = Path()
      ..moveTo(50 + _schulter - 1, 104)
      ..quadraticBezierTo(50 + _schulter + 4, 86, 70, 70);
    c
      ..drawPath(arm, _z(ton(f, -0.66), 15))
      ..drawPath(arm, Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 13
        ..shader = _stoffe.pinsel(wer.stoff, f, dreh: 0.4).shader);
    Mime.hand(c, const Offset(65.5, 59), const Hand(w: -0.32, f: [0.4, 1, 1, 1, 1], spreiz: 0, d: -1), haut: haut);
  }

  /// Wo man durch die Lupe hinsieht.
  Offset get blick => switch (wer.blick) { 'kopf' => const Offset(50, 14), 'tuch' => const Offset(48, 84), _ => Offset(wer.stueck == 'latzhose' || wer.stueck == 'schuerze' ? 50 : 38, 96) };

  Color get haarfarbe => _haar;
}
