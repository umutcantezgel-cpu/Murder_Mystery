import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

/// Wer da durch den Regen kommt: du selbst von der Seite, mit einem Karton voller Sachen vor dem Bauch.
/// Der Boden liegt bei null, die Figur ist rund 26 Einheiten hoch und schaut nach rechts.
///
/// Ohne [karton] sind die Hände frei: Sie schlenkern beim Gehen oder greifen dahin, wo man sie braucht.
class Fussgaenger {
  Fussgaenger(LookDef look, {this.karton = true, this.schal = true})
    : _mantel = _farbe(look.coat),
      _haut = _farbe(look.skin),
      _haar = _farbe(look.hair),
      _hut = look.hat,
      _tuch = look.hat == 'kopftuch' ? _farbe(look.headColor ?? look.coat) : null,
      _kleid = look.outfit == 'dress';

  final bool karton, schal;

  final Color _mantel, _haut, _haar;
  final String _hut;
  final Color? _tuch;
  final bool _kleid;

  /// Weg für einen ganzen Schritt links und rechts.
  static const schritt = 15.0;
  static const _hose = Color(0xFF23202A), _schuh = Color(0xFF0E0C10), _karton = Color(0xFFB98F5E), _schal = Color(0xFFEADFC6);

  static Color _farbe(String hex) => Color(0xFF000000 | int.parse(hex.replaceFirst('#', ''), radix: 16));
  static Color _dunkler(Color c, double um) => Color.lerp(c, const Color(0xFF0B0A12), um)!;
  static Color _heller(Color c, double um) => Color.lerp(c, const Color(0xFFFFE9B8), um)!;

  /// [weg]: wie weit man gegangen ist, [tempo] 0 bis 1, [licht] 0 bis 1 (unter einer Laterne), [zeit] in Sekunden.
  ///
  /// [hand] und [andere]: wohin vordere und hintere Hand greifen (Schulter etwa bei -0,4/-19,8). [inDerHand] malt, was sie
  /// hält, mit der Hand im Nullpunkt; [amKopf] malt etwas ins Gesicht (Mitte des Kopfs im Nullpunkt), [hutDafuer] einen
  /// anderen Hut über das Haar. [nickt] neigt den
  /// Kopf nach vorn, [beugt] den ganzen Oberkörper.
  void male(
    Canvas c, {
    required double weg,
    required double tempo,
    required double licht,
    required double zeit,
    Offset? hand,
    Offset? andere,
    double nickt = 0,
    double beugt = 0,
    bool augenZu = false,
    bool ohneHut = false,
    bool schatten = true,
    void Function(Canvas c)? inDerHand,
    void Function(Canvas c)? inDerAnderen,
    void Function(Canvas c)? amKopf,
    void Function(Canvas c)? hutDafuer,
  }) {
    final phase = (weg / schritt) % 1, weite = 4.4 * tempo;
    final wippt = -0.45 * tempo * math.sin(phase * 4 * math.pi).abs() - 0.1 * math.sin(zeit * 1.7) * (1 - tempo);
    Color ton(Color f) => _dunkler(f, 0.44 * (1 - licht));

    // Schatten auf dem Pflaster.
    if (schatten && !_nurOben) c.drawOval(Rect.fromCenter(center: const Offset(1.2, 0.5), width: 15, height: 1.6), Paint()..color = const Color(0x73000000));
    c
      ..save()
      ..translate(0, wippt);
    if (!_nurOben) {
      _bein(c, (phase + 0.5) % 1, weite, wippt, ton(_dunkler(_hose, 0.3)), ton(_schuh));
      _bein(c, phase, weite, wippt, ton(_hose), ton(_schuh));
    }

    if (beugt != 0) {
      c
        ..translate(0, -11)
        ..rotate(beugt)
        ..translate(0, 11);
    }
    final pendelt = math.sin(phase * 2 * math.pi) * 3.6 * tempo;
    if (!karton) _arm(c, andere ?? Offset(0.6 - pendelt, -10.4), _dunkler(ton(_mantel), 0.38), _dunkler(ton(_haut), 0.2), inDerAnderen);

    // Der Mantel schwingt mit den Beinen.
    final schwung = math.sin(phase * 2 * math.pi) * weite * 0.28, saum = _kleid ? -6.2 : -7.6;
    final mantel = Path()
      ..moveTo(-1.9, -21.2)
      ..cubicTo(-3.4, -18.5, -3.0, -15.5, -3.3, -13.6)
      ..cubicTo(-3.7, -11.6, -4.4, -9.6, -4.9 - schwung * 0.7, saum)
      ..quadraticBezierTo(0, saum + 0.9, 3.9 + schwung, saum + 0.1)
      ..cubicTo(3.6, -10.5, 2.9, -12, 2.7, -14)
      ..cubicTo(2.9, -17, 2.8, -19.6, 1.7, -21.2)
      ..close();
    c
      ..drawPath(mantel, Paint()..color = ton(_mantel))
      ..save()
      ..clipPath(mantel)
      // Rückenfalte, Gürtel, und eine helle Kante auf der Seite, zu der das Licht steht.
      ..drawPath(
        Path()
          ..moveTo(-1.5, -14)
          ..quadraticBezierTo(-2.6, -10, -2.4 - schwung * 0.5, saum + 1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.35
          ..color = _dunkler(ton(_mantel), 0.4),
      )
      ..drawRect(const Rect.fromLTRB(-5, -14.6, 5, -13.4), Paint()..color = _dunkler(ton(_mantel), 0.45))
      ..drawPath(
        Path()
          ..moveTo(1.7, -21.2)
          ..cubicTo(2.8, -19.6, 2.9, -17, 2.7, -14)
          ..cubicTo(2.9, -12, 3.6, -10.5, 3.9 + schwung, saum)
          ..lineTo(3 + schwung, saum)
          ..cubicTo(2.6, -11, 1.8, -13, 1.9, -15)
          ..close(),
        Paint()..color = _heller(ton(_mantel), 0.1 + 0.2 * licht),
      )
      ..restore();

    _kopf(c, ton, licht, nickt, augenZu, ohneHut || hutDafuer != null, amKopf, hutDafuer);
    if (schal) _schalMalen(c, ton, tempo, zeit);
    if (karton) {
      _kartonMalen(c, ton, licht, phase, tempo);
    } else if (!_nurOben) {
      _arm(c, hand ?? Offset(0.6 + pendelt, -10.2), _dunkler(ton(_mantel), 0.16), ton(_haut), inDerHand);
    }
    c.restore();
  }

  /// Dieselbe Figur im Sitzen: Der Boden liegt bei null, die Sitzfläche bei [sitz]. Hände wie im Stehen gemessen (Schulter
  /// bei -0,4/-19,8), auf dem Schoß liegen sie bei etwa 5/-13,4. [wippt] lässt einen Fuß wippen.
  void sitze(
    Canvas c, {
    required double licht,
    required double zeit,
    double sitz = 6.4,
    double wippt = 0,
    Offset hand = const Offset(5.2, -13.4),
    Offset andere = const Offset(4.4, -13.2),
    double nickt = 0,
    double beugt = 0,
    bool augenZu = false,
    void Function(Canvas c)? inDerHand,
    void Function(Canvas c)? inDerAnderen,
    void Function(Canvas c)? amKopf,
    void Function(Canvas c)? hutDafuer,
  }) {
    Color ton(Color f) => _dunkler(f, 0.44 * (1 - licht));
    final mantel = ton(_mantel), fuss = 0.9 * math.max(0, math.sin(zeit * 5)) * wippt;
    void unten(double dx, Color hose, double hebt) => c
      ..drawLine(
        Offset(dx + 6, -sitz + 0.2),
        Offset(dx + 6, -1.2),
        Paint()
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = hose,
      )
      ..drawPath(
        Path()
          ..moveTo(dx + 4.6, -2)
          ..lineTo(dx + 7.2, -2)
          ..quadraticBezierTo(dx + 9.4, -1.4 - hebt, dx + 9.5, 0 - hebt)
          ..lineTo(dx + 4.5, 0)
          ..close(),
        Paint()..color = ton(_schuh),
      );
    unten(-1.6, ton(_dunkler(_hose, 0.3)), 0);
    unten(0, ton(_hose), fuss);
    c
      ..save()
      ..translate(0, 10.9 - sitz)
      ..save()
      ..clipPath(Path()..addRect(const Rect.fromLTRB(-40, -70, 40, -11.2))..addRect(const Rect.fromLTRB(3.4, -11.3, 40, 4)));
    // Ohne Beine: Die stehen nicht, sondern liegen unter dem Schoß.
    _nurOben = true;
    male(c, weg: 0, tempo: 0, licht: licht, zeit: zeit, hand: hand, andere: andere, nickt: nickt, beugt: beugt, augenZu: augenZu, inDerHand: inDerHand, inDerAnderen: inDerAnderen, amKopf: amKopf, hutDafuer: hutDafuer);
    _nurOben = false;
    c
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(-3.2, -13.6)
          ..lineTo(2.6, -13.6)
          ..quadraticBezierTo(7.6, -14, 7.9, -11.6)
          ..lineTo(7.7, _kleid ? -7.6 : -9.6)
          ..lineTo(4.2, _kleid ? -7.8 : -9.8)
          ..lineTo(4, -10.9)
          ..lineTo(-3.4, -10.9)
          ..quadraticBezierTo(-4.2, -11.8, -3.2, -13.6)
          ..close(),
        Paint()..color = _dunkler(mantel, 0.1),
      )
      ..drawPath(
        Path()
          ..moveTo(2.4, -13.5)
          ..quadraticBezierTo(7.2, -13.8, 7.7, -11.6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = _heller(mantel, 0.1 + 0.2 * licht),
      );
    // Die vordere Hand liegt über dem Schoß.
    _arm(c, hand, _dunkler(mantel, 0.16), ton(_haut), inDerHand);
    c.restore();
  }

  bool _nurOben = false;

  /// Ein Arm von der Schulter bis zur Hand, der Ellbogen zeigt nach unten.
  static void _arm(Canvas c, Offset hand, Color stoff, Color haut, void Function(Canvas c)? haelt) {
    const schulter = Offset(-0.4, -19.6), knochen = 5.2;
    var d = hand - schulter;
    if (d.distance > knochen * 1.98) d = d / d.distance * knochen * 1.98;
    final raus = math.sqrt(math.max(0, knochen * knochen - d.distanceSquared / 4)), quer = Offset(-d.dy, d.dx) / math.max(0.01, d.distance);
    final elle = schulter + d * 0.5 + (quer.dy > 0 || quer.dy == 0 && quer.dx < 0 ? quer : -quer) * raus, ende = schulter + d;
    if (haelt != null) {
      c
        ..save()
        ..translate(ende.dx, ende.dy);
      haelt(c);
      c.restore();
    }
    c
      ..drawPath(
        Path()
          ..moveTo(schulter.dx, schulter.dy)
          ..lineTo(elle.dx, elle.dy)
          ..lineTo(ende.dx, ende.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = stoff,
      )
      ..drawCircle(ende + d / math.max(0.01, d.distance) * 0.8, 1, Paint()..color = haut);
  }

  static void _bein(Canvas c, double p, double weite, double wippt, Color stoff, Color schuh) {
    // Sechs Zehntel des Schritts steht der Fuß, dann schwingt er nach vorn.
    final steht = p < 0.6, t = steht ? p / 0.6 : (p - 0.6) / 0.4;
    final x = steht ? weite * (1 - 2 * t) : weite * (-1 + 2 * Curves.easeInOut.transform(t)), hoch = steht ? 0.0 : weite * 0.42 * math.sin(t * math.pi);
    const huefte = Offset(0, -11.8);
    final fuss = Offset(x, -1.0 - hoch - wippt), d = fuss - huefte, l = math.min(d.distance, 11.4);
    // Zwei gleich lange Knochen, das Knie zeigt nach vorn.
    const knochen = 5.75;
    final mitte = huefte + d * 0.5, raus = math.sqrt(math.max(0, knochen * knochen - l * l / 4)), quer = Offset(-d.dy, d.dx) / d.distance;
    final knie = mitte + quer * (quer.dx > 0 ? raus : -raus);
    c.drawPath(
      Path()
        ..moveTo(huefte.dx, huefte.dy)
        ..lineTo(knie.dx, knie.dy)
        ..lineTo(fuss.dx, fuss.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = stoff,
    );
    final kippt = steht ? (t > 0.75 ? (t - 0.75) * 1.6 : 0.0) : (1 - t) * 0.5 - t * 0.22;
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..rotate(kippt * math.min(1, weite / 3))
      ..drawPath(
        Path()
          ..moveTo(-1.5, -0.9)
          ..lineTo(1.1, -0.9)
          ..quadraticBezierTo(3.3, -0.4, 3.4, 1)
          ..lineTo(-1.6, 1)
          ..close(),
        Paint()..color = schuh,
      )
      ..restore();
  }

  void _kopf(Canvas c, Color Function(Color) ton, double licht, double nickt, bool augenZu, bool ohneHut, void Function(Canvas c)? amKopf, void Function(Canvas c)? hutDafuer) {
    final haut = ton(_haut), haar = ton(_haar), hut = ton(_dunkler(_mantel, 0.55));
    c
      ..save()
      ..translate(0.5, -21.6)
      ..rotate(nickt)
      ..translate(0, -2)
      ..drawRect(const Rect.fromLTRB(-1, 0.8, 0.9, 3), Paint()..color = _dunkler(haut, 0.25))
      // Hinterkopf, dann das Gesicht mit Nase und Kinn.
      ..drawOval(const Rect.fromLTRB(-2.7, -2.7, 1.9, 2.1), Paint()..color = haar)
      ..drawPath(
        Path()
          ..moveTo(-0.4, -2.3)
          ..quadraticBezierTo(2, -2.6, 2.1, -0.7)
          ..lineTo(3.0, 0.5)
          ..quadraticBezierTo(2.9, 0.9, 2.1, 0.8)
          ..quadraticBezierTo(2.4, 1.9, 1.5, 2.3)
          ..quadraticBezierTo(0.1, 2.6, -0.6, 1.2)
          ..close(),
        Paint()..color = _heller(haut, 0.1 * licht),
      )
      ..drawOval(const Rect.fromLTRB(-1.0, -0.6, -0.2, 0.7), Paint()..color = _dunkler(haut, 0.12));
    if (augenZu) {
      c.drawArc(const Rect.fromLTRB(1.05, -0.8, 1.95, 0), 0.2, 2.6, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.2
        ..color = const Color(0xFF17131A));
    } else {
      c.drawCircle(const Offset(1.5, -0.35), 0.27, Paint()..color = const Color(0xFF17131A));
    }
    amKopf?.call(c);
    final p = Paint()..color = hut, band = Paint()..color = _dunkler(hut, 0.5);
    switch (ohneHut ? 'none' : _hut) {
      case 'none':
        c.drawPath(Path()..addArc(const Rect.fromLTRB(-2.8, -3.2, 2.3, 1.2), math.pi * 0.95, math.pi * 1.0)..close(), Paint()..color = haar);
      case 'kopftuch':
        // Liegt um Haar und Hals, nur das Gesicht schaut heraus.
        final tuch = ton(_tuch!);
        c
          ..drawPath(
            Path()
              ..moveTo(1.7, -2.2)
              ..cubicTo(0.6, -4, -3.2, -3.8, -3.2, -0.4)
              ..cubicTo(-3.2, 1.6, -2.8, 2.8, -2.4, 3.9)
              ..quadraticBezierTo(0, 4.7, 1.9, 3.9)
              ..quadraticBezierTo(1.9, 2.8, 1.3, 2.4)
              ..quadraticBezierTo(-0.5, 2.2, -0.5, 0)
              ..quadraticBezierTo(-0.4, -1.7, 1.7, -2.2)
              ..close(),
            Paint()..color = tuch,
          )
          ..drawPath(
            Path()
              ..moveTo(-2.9, 0.8)
              ..quadraticBezierTo(-1.4, 2.6, 1.5, 3),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.3
              ..color = _dunkler(tuch, 0.25),
          );
      case 'bun':
        c
          ..drawPath(Path()..addArc(const Rect.fromLTRB(-2.8, -3.2, 2.3, 1.2), math.pi * 0.95, math.pi * 1.0)..close(), Paint()..color = haar)
          ..drawCircle(const Offset(-2.6, -2.9), 1.3, Paint()..color = haar);
      case 'cap':
        c.drawPath(
          Path()
            ..moveTo(-2.9, -1.3)
            ..cubicTo(-3.1, -3.9, 1.9, -4.6, 2.3, -1.9)
            ..lineTo(4.1, -1.3)
            ..lineTo(2, -1.1)
            ..close(),
          p,
        );
      case 'beret':
        c.drawOval(const Rect.fromLTRB(-3.6, -4, 2.4, -1.3), p);
      default:
        // Krempe und Krone. Melone rund, Zylinder hoch, sonst mit Kniff.
        final krone = Path()..moveTo(-2.3, -1.5);
        if (_hut == 'top') {
          krone
            ..lineTo(-2.5, -6.6)
            ..lineTo(2.2, -6.6)
            ..lineTo(2, -1.7);
        } else if (_hut == 'bowler' || _hut == 'cloche') {
          krone.cubicTo(-2.5, -5.6, 2.2, -5.7, 2, -1.7);
        } else {
          krone
            ..cubicTo(-2.6, -3.6, -2, -4.9, -0.9, -4.8)
            ..quadraticBezierTo(0.1, -4.2, 1.1, -4.6)
            ..cubicTo(2.1, -4.4, 2.1, -3, 2.1, -1.7);
        }
        c
          ..drawPath(krone..close(), p)
          ..save()
          ..clipPath(krone)
          ..drawRect(const Rect.fromLTRB(-4, -2.6, 4, -1.4), band)
          ..restore()
          ..drawPath(
            Path()
              ..moveTo(-4.3, -1.5)
              ..quadraticBezierTo(0, -2.5, 4.5, -1)
              ..quadraticBezierTo(0.4, -0.9, -4.3, -1.5)
              ..close(),
            p,
          );
    }
    hutDafuer?.call(c);
    c.restore();
  }

  void _schalMalen(Canvas c, Color Function(Color) ton, double tempo, double zeit) {
    final f = ton(_schal), weht = 0.35 + 0.65 * tempo;
    Offset p(double t) => Offset(-1.5 - t * (2 + 6 * weht), -20.6 + t * (5.2 - 4.4 * weht) + math.sin(zeit * 6 - t * 4.5) * 0.75 * t * weht);
    final weg = Path()..moveTo(p(0).dx, p(0).dy);
    for (var i = 1; i <= 8; i++) {
      weg.lineTo(p(i / 8).dx, p(i / 8).dy);
    }
    c
      ..drawPath(
        weg,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = _dunkler(f, 0.12),
      )
      ..drawRRect(RRect.fromLTRBR(-2.1, -22, 2.3, -20, const Radius.circular(0.9)), Paint()..color = f);
  }

  void _kartonMalen(Canvas c, Color Function(Color) ton, double licht, double phase, double tempo) {
    final k = ton(_karton);
    c
      ..save()
      ..translate(0, 0.25 * tempo * math.sin(phase * 4 * math.pi + 0.8));
    // Aus dem Karton schauen Kaktus, Notizbuch und Tasse.
    const topf = Offset(6.9, -19.6);
    final gruen = ton(const Color(0xFF4F9A5B)), stachel = Paint()
      ..strokeWidth = 0.16
      ..color = ton(const Color(0xFFDCEBC4));
    c
      ..drawRRect(RRect.fromLTRBR(topf.dx - 1.05, topf.dy - 3.9, topf.dx + 1.05, topf.dy + 1, const Radius.circular(1.05)), Paint()..color = gruen)
      ..drawPath(
        Path()
          ..moveTo(topf.dx + 0.9, topf.dy - 1.4)
          ..quadraticBezierTo(topf.dx + 2.2, topf.dy - 1.3, topf.dx + 2.1, topf.dy - 2.9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..strokeCap = StrokeCap.round
          ..color = gruen,
      )
      ..drawPoints(ui.PointMode.lines, [for (var i = 0; i < 4; i++) ...[topf + Offset(-0.5, -3.2 + i * 0.9), topf + Offset(-0.2, -3.0 + i * 0.9), topf + Offset(0.3, -2.8 + i * 0.9), topf + Offset(0.6, -2.6 + i * 0.9)]], stachel)
      ..drawCircle(topf + const Offset(0.1, -4.1), 0.62, Paint()..color = ton(const Color(0xFFE85D75)))
      ..drawRect(const Rect.fromLTRB(3.5, -21.4, 5.2, -18), Paint()..color = ton(const Color(0xFF2E4A6B)))
      ..drawRect(const Rect.fromLTRB(3.75, -21.2, 4.05, -18), Paint()..color = ton(const Color(0xFFEDE3CC)))
      ..drawRRect(RRect.fromLTRBR(8.6, -20.6, 10.2, -18, const Radius.circular(0.3)), Paint()..color = ton(const Color(0xFFF0E9DA)))
      ..drawArc(const Rect.fromLTRB(9.7, -20.3, 11, -18.9), -math.pi / 2, math.pi, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.4
        ..color = ton(const Color(0xFFF0E9DA)))
      ..drawRect(const Rect.fromLTRB(2.9, -19, 10.9, -13.3), Paint()..color = k)
      ..drawRect(const Rect.fromLTRB(2.9, -19, 10.9, -18), Paint()..color = _heller(k, 0.18 + 0.2 * licht))
      ..drawRect(const Rect.fromLTRB(6.5, -18, 7.3, -13.3), Paint()..color = _dunkler(k, 0.14))
      ..drawRRect(RRect.fromLTRBR(4, -17, 5.6, -16.2, const Radius.circular(0.4)), Paint()..color = _dunkler(k, 0.55));
    // Der Arm greift darunter.
    c
      ..drawPath(
        Path()
          ..moveTo(-0.4, -19.8)
          ..quadraticBezierTo(-0.7, -15.8, 1.6, -14.4)
          ..lineTo(5.4, -13.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = _dunkler(ton(_mantel), 0.16),
      )
      ..drawCircle(const Offset(6.3, -13.4), 0.95, Paint()..color = ton(_haut))
      ..restore();
  }
}
