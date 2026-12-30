import 'dart:math' as math;
import 'dart:ui';

import '../../handgriffe/bild/fundstuecke.dart';
import '../iso_math.dart';
import '../szenen_erweiterung.dart';
import 'palette.dart';

/// Tiere und kleine Dinge auf der Straße ([Kleines]). Alles ist in Pixeln um
/// die Füße gezeichnet; eine erwachsene Figur ist etwa 58 hoch.
abstract final class Kleintiere {
  static const arten = {
    'katze', 'dackel', 'gans', 'taube', 'moewe', 'reiher', 'eichhorn', 'igel', 'ente', 'entenfamilie', 'spatz', //
    'dohle', 'rotkehlchen', 'hase', 'maus', 'springmaus', 'eidechse', 'frosch', //
    'hut', 'ball', 'ballon', 'papierboot', 'schneemann', 'drachen', 'laterne', 'blumentisch', 'buehne', 'lichterbaum', 'lichterkette', //
    'badeente', 'rosenblaetter', 'treibgut', //
    'kaktus', 'tomatentopf', 'tomatentopf_schlaff', 'tasse', 'topf', 'kerze', 'angelwinde', 'schrottreiher', 'kugelkiste',
  };

  /// Was gemalt wird, passt hier hinein.
  static Rect feld(Offset o, Kleines k) {
    final (b, h) = switch (k.art) { 'reiher' => (22.0, 44.0), 'schneemann' => (24.0, 54.0), 'ballon' || 'drachen' => (26.0, 60.0), 'entenfamilie' => (46.0, 26.0), 'blumentisch' => (36.0, 44.0), 'buehne' => (44.0, 104.0), 'lichterbaum' => (48.0, 132.0), 'angelwinde' => (34.0, 34.0), 'schrottreiher' => (44.0, 116.0), _ => (22.0, 34.0) };
    final fuss = o.translate(0, -k.z * Iso.unitZ);
    // Was so groß ist wie ein Mensch (der Besen im Umhang), würde sonst oben abgeschnitten.
    if (k.gross case final g? when g > 30) return Rect.fromLTRB(o.dx - g * 0.7, fuss.dy - g - 4, o.dx + g * 0.7, o.dy + 10);
    if (k.bis case (final x, final y, final z)) return Rect.fromPoints(fuss, Iso.toScreen(x, y, z)).inflate(_durchhang + 8);
    return Rect.fromLTRB(o.dx - b, fuss.dy - h, o.dx + b, o.dy + 10);
  }

  static void male(Canvas c, Offset o, Kleines k, double zeit) {
    final r = Iso.facingToScreen(k.blick).dx >= 0 ? 1.0 : -1.0;
    final t = zeit + k.id.hashCode % 17;
    if (k.bis != null) return _lichterkette(c, o.translate(0, -k.z * Iso.unitZ), k, t);
    if (k.gross != null) return _aufgestellt(c, o.translate(0, -k.z * Iso.unitZ), k, t);
    // Wer auf einem Möbel sitzt, wirft den Schatten dort.
    final boden = k.stuetze == null ? o : o.translate(0, -k.z * Iso.unitZ);
    if (!const {'papierboot', 'ente', 'entenfamilie', 'badeente', 'rosenblaetter', 'treibgut'}.contains(k.art)) _schatten(c, boden, switch (k.art) { 'dackel' || 'gans' => 13, 'schneemann' => 15, 'laterne' => 6, 'blumentisch' => 26, 'buehne' => 32, 'lichterbaum' => 22, 'angelwinde' => 8, 'kugelkiste' => 16, 'schrottreiher' => k.schritt < 1 ? 0 : 11, 'taube' || 'spatz' || 'dohle' || 'rotkehlchen' || 'frosch' || 'maus' || 'springmaus' => 5, 'eidechse' => 7, _ => 9 }, k.stuetze == null ? k.z : 0);
    c.save();
    c.translate(o.dx, o.dy - k.z * Iso.unitZ);
    if (k.art.startsWith('ding:')) {
      _ding(c, k);
      return c.restore();
    }
    // Alle schauen gezeichnet nach rechts.
    c.scale(r, 1);
    switch (k.art) {
      case 'katze':
        _katze(c, k, t);
      case 'dackel':
        _dackel(c, k, t);
      case 'gans':
        _gans(c, k, t);
      case 'taube':
        _vogel(c, k, t, const Color(0xFF8C93A0), const Color(0xFF5E7E78), 1);
      case 'spatz':
        _vogel(c, k, t, const Color(0xFF9A7350), const Color(0xFF6B4A30), 0.72);
      case 'dohle':
        _vogel(c, k, t, const Color(0xFF2B2E3A), const Color(0xFF7D8494), 1.08, fluegel: const Color(0xFF1C2030), schnabel: const Color(0xFF14161C));
      case 'rotkehlchen':
        _vogel(c, k, t, const Color(0xFF8A7660), const Color(0xFFD9692E), 0.7, fluegel: const Color(0xFF6E5A46));
      case 'hase':
        _hase(c, k, t);
      case 'maus':
        _maus(c, k, t, const Color(0xFF7C7068), lang: false);
      case 'springmaus':
        _maus(c, k, t, const Color(0xFFD2A56A), lang: true);
      case 'eidechse':
        _eidechse(c, k, t);
      case 'frosch':
        _frosch(c, k, t);
      case 'moewe':
        _vogel(c, k, t, const Color(0xFFF1F1EC), const Color(0xFFF1F1EC), 1.35, fluegel: const Color(0xFFA9B3BC), schnabel: const Color(0xFFE0A030));
      case 'reiher':
        _reiher(c, t);
      case 'eichhorn':
        _eichhorn(c, k, t);
      case 'igel':
        _igel(c, k, t);
      case 'ente':
        _ente(c, t, 1, const Color(0xFF2F6B4C));
      case 'badeente':
        _badeente(c, t);
      case 'rosenblaetter':
        _treibgut(c, t, mais: false);
      case 'treibgut':
        _treibgut(c, t, mais: true);
      case 'entenfamilie':
        for (var i = 3; i >= 1; i--) {
          c.save();
          c.translate(-13.0 - i * 9, i.isEven ? 1.5 : -0.5);
          _ente(c, t + i * 0.7, 0.5, const Color(0xFFE6C65A), koerper: const Color(0xFFEBCF6C));
          c.restore();
        }
        _ente(c, t, 1, const Color(0xFF8A6A48));
      case 'hut':
        c.rotate(k.schritt * math.pi * 2 * 0.08 + math.sin(t * 5) * 0.12 * k.grad);
        _hut(c, k.farbe ?? const Color(0xFF6B5240));
      case 'ball':
        _ball(c, k);
      case 'ballon':
        _ballon(c, k, t);
      case 'drachen':
        _drachen(c, k, t);
      case 'papierboot':
        c.rotate(math.sin(t * 1.3) * 0.07);
        _boot(c);
      case 'schneemann':
        _schneemann(c);
      case 'laterne':
        _laterne(c, k, t);
      case 'blumentisch':
        _blumentisch(c);
      case 'buehne':
        _buehne(c, t);
      case 'lichterbaum':
        _lichterbaum(c, t);
      case 'angelwinde':
        _angelwinde(c, t);
      case 'kugelkiste':
        _kugelkiste(c);
      case 'schrottreiher':
        _schrottreiher(c, k, t);
    }
    c.restore();
  }

  static Paint _f(Color c) => Paint()..color = c;
  static Paint _s(Color c, double b) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b;

  static void _schatten(Canvas c, Offset o, double b, double hoch) =>
      c.drawOval(Rect.fromCenter(center: o.translate(0, 0.5), width: b * 2 * (1 - hoch * 0.1).clamp(0.4, 1), height: b * 0.8), _f(Color.fromRGBO(8, 10, 16, (0.34 - hoch * 0.08).clamp(0.08, 0.34))));

  /// Beinpaar: [x] vorn oder hinten, Phase [p].
  static void _bein(Canvas c, double x, double oben, double p, double weit, Paint s) => c.drawLine(Offset(x, oben), Offset(x + math.sin(p) * weit, math.min(0, -math.max(0, math.cos(p)) * weit * 0.45)), s);

  static void _katze(Canvas c, Kleines k, double t) {
    final fell = k.farbe ?? const Color(0xFFC98A4A), dunkel = shade(fell, -0.3), hell = shade(fell, 0.28);
    if (k.tut == 'schlaeft') {
      final atem = math.sin(t * 1.4) * 0.5;
      c
        ..drawOval(Rect.fromLTRB(-10, -10 - atem, 10, 1), _f(fell))
        ..drawPath(Path()..moveTo(-9, -3)..quadraticBezierTo(-2, 3.5, 8, -0.5), _s(dunkel, 3.4))
        ..drawCircle(const Offset(6.5, -5.5), 4.6, _f(fell))
        ..drawPath(Path()..moveTo(3.4, -8.4)..lineTo(4.4, -12)..lineTo(6.6, -9.6)..close(), _f(dunkel))
        ..drawPath(Path()..moveTo(7.4, -9.6)..lineTo(9.8, -11.6)..lineTo(10, -8)..close(), _f(dunkel))
        ..drawLine(const Offset(6.6, -5.2), const Offset(8.6, -5), _s(const Color(0xFF2A211B), 0.9));
      return;
    }
    if (k.tut == 'laeuft') {
      final p = k.schritt * math.pi * 2, bein = _s(dunkel, 2.6);
      _bein(c, -6, -7, p, 4.4, bein);
      _bein(c, 6, -7, p + math.pi, 4.4, bein);
      c
        ..drawPath(Path()..moveTo(-8, -10)..quadraticBezierTo(-15, -12, -14, -19 + math.sin(t * 3) * 1.6), _s(fell, 2.8))
        ..drawRRect(RRect.fromLTRBR(-9.5, -13, 8.5, -5, const Radius.circular(4.4)), _f(fell));
      _bein(c, -7, -7, p + math.pi, 4.4, _s(fell, 2.6));
      _bein(c, 5, -7, p, 4.4, _s(fell, 2.6));
      _katzenkopf(c, const Offset(10, -14), fell, dunkel, hell);
      return;
    }
    // Sie sitzt; der Schwanz zuckt.
    c
      ..drawPath(Path()..moveTo(-5, -1)..quadraticBezierTo(-13, 0, -12 + math.sin(t * 2.1) * 1.6, -6 + math.sin(t * 2.1) * 1.4), _s(fell, 2.9))
      ..drawPath(
        Path()
          ..moveTo(-6.6, 0)
          ..quadraticBezierTo(-7.6, -9, -1, -13)
          ..lineTo(4.4, -12)
          ..quadraticBezierTo(5.6, -5, 5.4, 0)
          ..close(),
        _f(fell),
      )
      ..drawPath(Path()..moveTo(1.4, -11)..quadraticBezierTo(4, -6, 3.4, -0.6), _s(hell, 2.2))
      ..drawLine(const Offset(3.8, -7), const Offset(4.2, -0.4), _s(dunkel, 1));
    _katzenkopf(c, const Offset(2.4, -16.4), fell, dunkel, hell);
  }

  static void _katzenkopf(Canvas c, Offset o, Color fell, Color dunkel, Color hell) {
    c
      ..drawPath(Path()..moveTo(o.dx - 4.4, o.dy - 1.6)..lineTo(o.dx - 3.8, o.dy - 7.2)..lineTo(o.dx - 0.4, o.dy - 4)..close(), _f(dunkel))
      ..drawPath(Path()..moveTo(o.dx + 0.9, o.dy - 4)..lineTo(o.dx + 3.9, o.dy - 7)..lineTo(o.dx + 4.6, o.dy - 1.6)..close(), _f(dunkel))
      ..drawOval(Rect.fromCenter(center: o, width: 10, height: 8.6), _f(fell))
      ..drawOval(Rect.fromCenter(center: o.translate(1.8, 1.8), width: 5, height: 3.4), _f(hell))
      ..drawCircle(o.translate(-0.4, -0.5), 0.95, _f(const Color(0xFF1E2A1C)))
      ..drawCircle(o.translate(3.4, -0.5), 0.95, _f(const Color(0xFF1E2A1C)))
      ..drawCircle(o.translate(2.2, 0.9), 0.7, _f(const Color(0xFFC46A62)));
  }

  static void _dackel(Canvas c, Kleines k, double t) {
    final fell = k.farbe ?? const Color(0xFF7A4526), dunkel = shade(fell, -0.32), brust = shade(fell, 0.3);
    final p = k.schritt * math.pi * 2, geht = k.tut == 'laeuft', w = geht ? 3.2 : 0.0;
    final wedel = math.sin(t * (geht ? 9 : 6)) * 3;
    _bein(c, -9.5, -5, p, w, _s(dunkel, 3));
    _bein(c, 7.5, -5, p + math.pi, w, _s(dunkel, 3));
    c
      ..drawPath(Path()..moveTo(-12, -9)..quadraticBezierTo(-17, -11, -18 + wedel * 0.5, -16 + wedel.abs() * 0.3), _s(fell, 2.4))
      ..drawRRect(RRect.fromLTRBR(-13.5, -12, 11, -3.6, const Radius.circular(4.4)), _f(fell))
      ..drawOval(const Rect.fromLTRB(5, -9.6, 12, -3), _f(brust));
    _bein(c, -11, -5, p + math.pi, w, _s(fell, 3));
    _bein(c, 6, -5, p, w, _s(fell, 3));
    // Rotes Halsband.
    c
      ..drawPath(Path()..moveTo(9, -12)..lineTo(12.6, -16.6), _s(fell, 6))
      ..drawLine(const Offset(8.4, -14.6), const Offset(13.2, -12.6), _s(const Color(0xFFB9402F), 1.8))
      ..drawOval(const Rect.fromLTRB(9, -21.4, 17.4, -14.2), _f(fell))
      ..drawPath(Path()..moveTo(15, -19.4)..quadraticBezierTo(22, -18.4, 21.8, -16.4)..quadraticBezierTo(18, -14.6, 14, -14.8)..close(), _f(fell))
      ..drawCircle(const Offset(21.6, -17.2), 1.2, _f(const Color(0xFF17110D)))
      ..drawCircle(const Offset(15.8, -18.6), 0.9, _f(const Color(0xFF17110D)))
      ..drawPath(Path()..moveTo(11.4, -20.6)..quadraticBezierTo(7.4, -18, 9, -12.2)..quadraticBezierTo(12.6, -12.4, 13, -18)..close(), _f(dunkel));
  }

  static void _gans(Canvas c, Kleines k, double t) {
    const weiss = Color(0xFFF3F0E6), grau = Color(0xFFC9C5B6), orange = Color(0xFFE08A2C);
    final p = k.schritt * math.pi * 2, geht = k.tut == 'laeuft';
    final wackel = geht ? math.sin(p) * 0.07 : 0.0;
    for (final (x, ph) in [(-1.5, 0.0), (3.0, math.pi)]) {
      _bein(c, x, -7, p + ph, geht ? 3.4 : 0, _s(orange, 1.8));
    }
    c.save();
    c.rotate(wackel);
    final hals = k.tut == 'frisst' ? 1.0 : 0.0, nick = math.sin(t * 2.4) * (geht ? 1.2 : 0.5);
    c.drawPath(
      Path()
        ..moveTo(-13, -13)
        ..quadraticBezierTo(-9, -4.6, 1, -5)
        ..quadraticBezierTo(9.4, -5.6, 9, -12)
        ..quadraticBezierTo(5, -17.6, -3, -16.4)
        ..quadraticBezierTo(-8, -15.6, -13, -13)
        ..close(),
      _f(weiss),
    );
    c.drawPath(Path()..moveTo(-10, -12.6)..quadraticBezierTo(-3, -7.4, 4, -11)..quadraticBezierTo(-1, -15.4, -10, -12.6)..close(), _f(grau));
    final kopf = Offset.lerp(Offset(11.4 + nick, -29), Offset(16 + nick, -5), hals)!;
    c
      ..drawPath(Path()..moveTo(6.6, -12.4)..quadraticBezierTo(11.6, hals > 0 ? -16 : -18, kopf.dx, kopf.dy), _s(weiss, 4.6))
      ..drawOval(Rect.fromCenter(center: kopf, width: 7.4, height: 6), _f(weiss))
      ..drawPath(Path()..moveTo(kopf.dx + 3, kopf.dy - 1.6)..lineTo(kopf.dx + 8.4, kopf.dy + 0.6 + hals * 2)..lineTo(kopf.dx + 3, kopf.dy + 1.9)..close(), _f(orange))
      ..drawCircle(kopf.translate(1.4, -0.9), 0.8, _f(const Color(0xFF1B1B22)));
    c.restore();
  }

  static void _vogel(Canvas c, Kleines k, double t, Color leib, Color hals, double g, {Color? fluegel, Color schnabel = const Color(0xFF5A4A40)}) {
    c.save();
    c.scale(g);
    final dunkel = fluegel ?? shade(leib, -0.28);
    if (k.tut == 'fliegt') {
      // Der hintere Flügel, der Leib mit Schwanz und Schnabel, davor der andere Flügel.
      final schlag = math.sin(t * 17), spitze = -4.6 - schlag * 9.5;
      c
        ..drawPath(Path()..moveTo(3, -5)..quadraticBezierTo(4.4, spitze * 0.7 - 3, 0.4, spitze - 2.4)..quadraticBezierTo(-1.6, spitze * 0.5 - 3, -1.6, -4.4)..close(), _f(shade(dunkel, -0.18)))
        ..drawPath(Path()..moveTo(-4, -5)..lineTo(-10.4, -5.6)..lineTo(-9.4, -2.8)..close(), _f(dunkel))
        ..drawPath(Path()..moveTo(-6, -4.4)..quadraticBezierTo(-1, -8, 5, -6.6)..quadraticBezierTo(4, -1.6, -1, -1.8)..quadraticBezierTo(-4, -2, -6, -4.4)..close(), _f(leib))
        ..drawCircle(const Offset(5.6, -6), 2.1, _f(hals))
        ..drawLine(const Offset(7.4, -5.8), const Offset(9.4, -5.3), _s(schnabel, 1.1))
        ..drawCircle(const Offset(6.3, -6.5), 0.55, _f(const Color(0xFF1B1B22)))
        ..drawPath(Path()..moveTo(2.8, -4.6)..quadraticBezierTo(0.6, spitze * 0.6 - 2, -6.4, spitze)..quadraticBezierTo(-5.4, spitze * 0.45 - 1.6, -3.2, -3.6)..close(), _f(shade(dunkel, 0.1)));
      return c.restore();
    }
    final pickt = k.tut != 'laeuft' && math.sin(t * 0.9) > 0.35 && math.sin(t * 5.2) > -0.2;
    final kopf = pickt ? const Offset(6.6, -2) : Offset(4.6 + (k.tut == 'laeuft' ? math.sin(k.schritt * math.pi * 4) * 0.9 : 0), -8.4);
    c
      ..drawLine(const Offset(-0.6, -2.4), const Offset(-0.6, 0), _s(const Color(0xFFC46A52), 0.9))
      ..drawLine(const Offset(1.4, -2.4), const Offset(1.4, 0), _s(const Color(0xFFC46A52), 0.9))
      ..drawPath(Path()..moveTo(-9, -3.4)..quadraticBezierTo(-3, -8.6, 3.6, -7)..quadraticBezierTo(5.4, -2, 0, -1.6)..quadraticBezierTo(-4, -1.6, -9, -3.4)..close(), _f(leib))
      ..drawPath(Path()..moveTo(-8.4, -3.6)..quadraticBezierTo(-3, -7, 1, -5.6)..quadraticBezierTo(-1, -2.4, -8.4, -3.6)..close(), _f(dunkel))
      ..drawLine(const Offset(3, -5), kopf, _s(hals, 3))
      ..drawCircle(kopf, 2.1, _f(hals))
      ..drawLine(kopf.translate(1.8, 0.2), kopf.translate(3.8, pickt ? 1.4 : 0.7), _s(schnabel, 1.1))
      ..drawCircle(kopf.translate(0.7, -0.5), 0.55, _f(const Color(0xFF1B1B22)));
    c.restore();
  }

  static void _reiher(Canvas c, double t) {
    const grau = Color(0xFF97A5B0), hell = Color(0xFFE9ECEA), dunkel = Color(0xFF3B4652);
    final n = math.sin(t * 0.5) * 1.2;
    c
      ..drawLine(const Offset(0, -15), const Offset(0.6, 0), _s(const Color(0xFFB79A54), 1.4))
      ..drawPath(Path()..moveTo(-1, -15)..lineTo(-4.6, -9)..lineTo(-0.4, -7.4), _s(const Color(0xFFB79A54), 1.2))
      ..drawPath(Path()..moveTo(-12, -14)..quadraticBezierTo(-6, -24, 4.4, -21.4)..quadraticBezierTo(6, -14.6, -2, -13.6)..close(), _f(grau))
      ..drawPath(Path()..moveTo(-12.6, -13.4)..quadraticBezierTo(-6, -18, 0, -16), _s(dunkel, 1.8))
      ..drawPath(Path()..moveTo(3.4, -20)..cubicTo(9, -24, 1 + n, -29, 5.4 + n, -35.4), _s(hell, 2.8))
      ..drawCircle(Offset(6.4 + n, -36), 2.4, _f(hell))
      ..drawPath(Path()..moveTo(8.2 + n, -36.8)..lineTo(16.4 + n, -34.6)..lineTo(8 + n, -34.8)..close(), _f(const Color(0xFFD9A23A)))
      ..drawLine(Offset(5.6 + n, -37.8), Offset(-0.6 + n, -36.4), _s(dunkel, 1.4))
      ..drawCircle(Offset(7.2 + n, -36.4), 0.7, _f(const Color(0xFF14181C)));
  }

  static void _eichhorn(Canvas c, Kleines k, double t) {
    final fell = k.farbe ?? const Color(0xFFA8522A), hell = shade(fell, 0.4);
    final huepf = k.tut == 'laeuft' ? -math.sin(k.schritt * math.pi * 4).abs() * 4 : 0.0;
    c.save();
    c.translate(0, huepf);
    c
      ..drawPath(Path()..moveTo(-3, -1.6)..cubicTo(-13, -1, -13, -15, -7.6, -16.6 + math.sin(t * 2.6))..cubicTo(-3.4, -16, -8, -8, -2.4, -5)..close(), _f(shade(fell, 0.1)))
      ..drawOval(const Rect.fromLTRB(-4.6, -9.4, 4, 0), _f(fell))
      ..drawOval(const Rect.fromLTRB(-0.6, -7.6, 4, -1), _f(hell))
      ..drawPath(Path()..moveTo(1.6, -13.8)..lineTo(2.2, -17.6)..lineTo(4.4, -14)..close(), _f(fell))
      ..drawCircle(const Offset(3.6, -11.6), 3.3, _f(fell))
      ..drawCircle(const Offset(4.8, -12), 0.8, _f(const Color(0xFF17110D)))
      ..drawCircle(const Offset(6.6, -10.8), 0.6, _f(const Color(0xFF17110D)));
    if (k.tut != 'laeuft') {
      c
        ..drawCircle(const Offset(6, -6.8), 1.7, _f(const Color(0xFF7A5630)))
        ..drawLine(const Offset(2.6, -7), const Offset(5.2, -6.6), _s(shade(fell, -0.2), 1.4));
    }
    c.restore();
  }

  /// Sitzt mit wachen Ohren; auf der Flucht streckt er sich.
  static void _hase(Canvas c, Kleines k, double t) {
    final fell = k.farbe ?? const Color(0xFFB49A7C), dunkel = shade(fell, -0.25), hell = shade(fell, 0.45);
    final laeuft = k.tut == 'laeuft', p = laeuft ? math.sin(k.schritt * math.pi * 1.6) : 0.0;
    c.save();
    c.translate(0, -p.abs() * 5);
    if (laeuft) c.rotate(-p * 0.12);
    final ohr = laeuft ? -7.0 : math.sin(t * 0.7) > 0.8 ? -1.6 : 0.0;
    c
      ..drawCircle(const Offset(-8.6, -5), 2.4, _f(hell))
      ..drawOval(laeuft ? const Rect.fromLTRB(-9.4, -9.6, 6, -1.6) : const Rect.fromLTRB(-8.6, -11, 3.6, 0), _f(fell))
      ..drawOval(const Rect.fromLTRB(-7.6, -6.6, -0.6, 0), _f(shade(fell, -0.08)))
      ..drawLine(Offset(4, laeuft ? -3.4 : -6), Offset(laeuft ? 8 + p * 3 : 4.6, -0.6), _s(dunkel, 2))
      ..drawLine(Offset(-4, -1.4), Offset(laeuft ? -9 - p * 3 : 0.4, -0.6), _s(dunkel, 2.4))
      ..drawPath(Path()..moveTo(4.4, -14)..quadraticBezierTo(2.4 + ohr, -20, 3.6 + ohr, -24)..quadraticBezierTo(6.6 + ohr * 0.7, -20, 6.4, -14)..close(), _f(dunkel))
      ..drawPath(Path()..moveTo(5.6, -14)..quadraticBezierTo(5 + ohr, -20, 7 + ohr, -23.6)..quadraticBezierTo(9 + ohr * 0.7, -19, 7.8, -13.6)..close(), _f(fell))
      ..drawOval(const Rect.fromLTRB(2, -15, 10.4, -8.4), _f(fell))
      ..drawOval(const Rect.fromLTRB(6.4, -11.4, 10.6, -8.6), _f(hell))
      ..drawCircle(const Offset(7.2, -12.6), 0.9, _f(const Color(0xFF17110D)))
      ..drawCircle(const Offset(10.4, -11), 0.6, _f(const Color(0xFF5A3A34)));
    c.restore();
  }

  /// [lang]: die Springmaus mit langen Hinterbeinen und einer Quaste am Schwanz.
  static void _maus(Canvas c, Kleines k, double t, Color fell, {required bool lang}) {
    final laeuft = k.tut == 'laeuft', p = laeuft ? math.sin(k.schritt * math.pi * (lang ? 2 : 6)) : 0.0;
    c.save();
    c.translate(0, lang ? -p.abs() * 8 : p * 0.5);
    final schwanz = math.sin(t * 2.2) * 1.4;
    c.drawPath(Path()..moveTo(-3.6, -2)..cubicTo(-8, -0.6, -10, -4 + schwanz, lang ? -15 : -12, lang ? -8 + schwanz : -1.6 + schwanz), _s(shade(fell, -0.3), 0.9));
    if (lang) {
      c
        ..drawCircle(Offset(-15, -8 + schwanz), 1.5, _f(const Color(0xFFF1E8DA)))
        ..drawPath(Path()..moveTo(-2, -3)..lineTo(-4 - p * 2, -0.8)..lineTo(1.6 - p * 3, 0), _s(shade(fell, -0.2), 1.3));
    }
    final h = lang ? 2.6 : 0.0;
    c
      ..drawOval(Rect.fromLTRB(-5, -6.4 - h, 4.4, -h * 0.3), _f(fell))
      ..drawPath(Path()..moveTo(1.6, -6 - h)..quadraticBezierTo(6, -6.4 - h, 8, -2.6 - h)..quadraticBezierTo(5, -1 - h, 1.4, -1.4 - h)..close(), _f(fell))
      ..drawCircle(Offset(2.2, -6.4 - h), lang ? 2.3 : 1.9, _f(shade(fell, -0.18)))
      ..drawCircle(Offset(2.4, -6.3 - h), 1.1, _f(const Color(0xFFD9A79A)))
      ..drawCircle(Offset(5, -4.2 - h), 0.75, _f(const Color(0xFF17110D)))
      ..drawCircle(Offset(8, -2.8 - h), 0.6, _f(const Color(0xFF6A3E3A)));
    c.restore();
  }

  static void _eidechse(Canvas c, Kleines k, double t) {
    const leib = Color(0xFF8E9A4C), dunkel = Color(0xFF5E6A34);
    final laeuft = k.tut == 'laeuft', w = laeuft ? math.sin(k.schritt * math.pi * 7) * 1.5 : 0.0;
    // Im Sitzen hebt sie abwechselnd die Zehen: Der Boden ist heiß.
    final zeh = laeuft ? 0.0 : math.max(0, math.sin(t * 1.7)) * 1.5;
    c
      ..drawPath(Path()..moveTo(-3, -2.4)..cubicTo(-7, -2.2 + w, -10, -0.6 - w, -15, -1.4 + w), _s(leib, 1.8))
      ..drawLine(const Offset(-2.6, -2), Offset(-4.4 + w, -zeh * 0.4), _s(dunkel, 1.1))
      ..drawLine(const Offset(3.4, -2), Offset(5 - w, -zeh), _s(dunkel, 1.1))
      ..drawLine(const Offset(2.6, -2.4), Offset(1.4 + w, 0.8), _s(dunkel, 1.1))
      ..drawPath(Path()..moveTo(-4.4, -2)..quadraticBezierTo(0, -5, 5, -3.8)..quadraticBezierTo(8.6, -5.8, 10.6, -3.6)..quadraticBezierTo(8, -2, 5, -1.8)..quadraticBezierTo(0, -0.4, -4.4, -2)..close(), _f(leib))
      ..drawLine(const Offset(-3, -3), const Offset(4, -3.8), _s(dunkel, 0.7))
      ..drawCircle(const Offset(8.2, -4.2), 0.6, _f(const Color(0xFF17110D)));
  }

  static void _frosch(Canvas c, Kleines k, double t) {
    const leib = Color(0xFF6E9A4A), hell = Color(0xFFC7D08A), dunkel = Color(0xFF496B33);
    final laeuft = k.tut == 'laeuft', p = laeuft ? math.sin(k.schritt * math.pi * 1.3).abs() : 0.0;
    // Die Kehle geht auf und ab.
    final kehle = 1 + math.max(0, math.sin(t * 3.1)) * 0.5;
    c.save();
    c.translate(0, -p * 9);
    c
      ..drawPath(Path()..moveTo(-3, -2)..lineTo(-6 - p * 5, -1 + p * 2)..lineTo(-2 - p * 7, 0.2 + p * 3), _s(dunkel, 1.9))
      ..drawOval(const Rect.fromLTRB(-6, -5.6, 5, 0), _f(leib))
      ..drawOval(Rect.fromCenter(center: const Offset(3.4, -1.8), width: 4.4 * kehle, height: 3 * kehle), _f(hell))
      ..drawOval(const Rect.fromLTRB(-0.4, -7.4, 6.8, -2.4), _f(leib))
      ..drawCircle(const Offset(3.6, -7.4), 1.6, _f(leib))
      ..drawCircle(const Offset(4, -7.7), 0.8, _f(const Color(0xFF17110D)))
      ..drawLine(const Offset(3, -1.4), Offset(4.6 + p * 2, 0.2), _s(dunkel, 1.3))
      ..drawLine(const Offset(3.6, -3.8), const Offset(6.6, -4), _s(dunkel, 0.6));
    c.restore();
  }

  /// Eingerollt ist er nur noch eine Kugel aus Stacheln.
  static void _igelkugel(Canvas c, double t) {
    c.drawCircle(const Offset(0, -5.4), 6.4, _f(const Color(0xFF6A5340)));
    final stachel = _s(const Color(0xFFB79C78), 0.9);
    final zittert = math.sin(t * 9) * 0.25;
    for (var i = 0; i < 22; i++) {
      final a = i * math.pi * 2 / 22 + 0.1, r = i.isEven ? 4.6 : 2.6;
      c.drawLine(Offset(math.cos(a) * r, -5.4 + math.sin(a) * r), Offset(math.cos(a) * (r + 3.4 + zittert), -5.4 + math.sin(a) * (r + 3.2 + zittert)), stachel);
    }
  }

  static void _igel(Canvas c, Kleines k, double t) {
    if (k.tut == 'kugel') return _igelkugel(c, t);
    final w = k.tut == 'laeuft' ? math.sin(k.schritt * math.pi * 6) * 0.6 : 0.0;
    c.save();
    c.translate(0, w);
    c
      ..drawOval(const Rect.fromLTRB(2, -5.4, 10.4, 0), _f(const Color(0xFFC9A37A)))
      ..drawPath(Path()..moveTo(-8.6, -0.4)..cubicTo(-10, -10.4, 5.4, -11.4, 6, -0.8)..close(), _f(const Color(0xFF6A5340)))
      ..drawCircle(const Offset(10.4, -2.8), 1, _f(const Color(0xFF17110D)))
      ..drawCircle(const Offset(7.6, -3.8), 0.65, _f(const Color(0xFF17110D)));
    final stachel = _s(const Color(0xFFB79C78), 0.8);
    for (var i = 0; i < 13; i++) {
      final a = math.pi * (1.02 + i * 0.075), r = 5.4 + (i.isEven ? 0 : 1.8);
      c.drawLine(Offset(-1.6 + math.cos(a) * r, -1 + math.sin(a) * r * 1.05), Offset(-2.4 + math.cos(a) * (r + 2.8), -1.2 + math.sin(a) * (r + 2.8)), stachel);
    }
    c.restore();
  }

  static void _ente(Canvas c, double t, double g, Color kopf, {Color koerper = const Color(0xFFB9AC98)}) {
    c.save();
    c.scale(g);
    c.translate(0, math.sin(t * 1.6) * 0.5);
    c
      ..drawOval(Rect.fromCenter(center: const Offset(0, 1.4), width: 23 + math.sin(t * 1.6) * 2, height: 6.6), _f(const Color(0x40E6F3F4)))
      ..drawPath(Path()..moveTo(-8.5, -4.4)..quadraticBezierTo(-5, 2.4, 1, 1.8)..quadraticBezierTo(7, 1.6, 6.4, -3)..quadraticBezierTo(1, -5.6, -8.5, -4.4)..close(), _f(koerper))
      ..drawPath(Path()..moveTo(-6.4, -3.8)..quadraticBezierTo(-1, 0.4, 3.4, -2.4)..quadraticBezierTo(0, -4.8, -6.4, -3.8)..close(), _f(shade(koerper, -0.22)))
      ..drawLine(const Offset(5, -3), const Offset(6.2, -7.4), _s(kopf, 3))
      ..drawCircle(const Offset(6.6, -8.2), 2.8, _f(kopf))
      ..drawLine(const Offset(9, -7.8), const Offset(11.4, -7.2), _s(const Color(0xFFE0A030), 1.7))
      ..drawCircle(const Offset(7.4, -8.8), 0.6, _f(const Color(0xFF14181C)));
    c.restore();
  }

  /// Gelb, aus Gummi, und sie sieht sehr zufrieden aus. Sie treibt langsam hin und her.
  static void _badeente(Canvas c, double t) {
    const gelb = Color(0xFFFFCF3A);
    c.save();
    c.translate(math.sin(t * 0.23) * 7, math.cos(t * 0.31) * 2.6 + math.sin(t * 1.7) * 0.5);
    c.rotate(math.sin(t * 1.1) * 0.05);
    for (var i = 0; i < 2; i++) {
      final k = (t * 0.35 + i * 0.5) % 1.0;
      c.drawOval(Rect.fromCenter(center: const Offset(0, 0.8), width: 15 + k * 12, height: 5 + k * 5), _s(withAlpha(const Color(0xFFF2FCFF), 0.6 * (1 - k)), 1));
    }
    c
      ..drawPath(Path()..moveTo(-8, -4.4)..quadraticBezierTo(-7.6, 1.6, -1, 1.6)..quadraticBezierTo(6.4, 1.6, 6.6, -3.4)..quadraticBezierTo(3, -6, -1, -5)..quadraticBezierTo(-5, -4, -8, -6.6)..close(), _f(gelb))
      ..drawPath(Path()..moveTo(-7.6, -2)..quadraticBezierTo(-6, 1.6, -1, 1.6)..quadraticBezierTo(5.4, 1.6, 6.4, -2)..quadraticBezierTo(0, 0.4, -7.6, -2)..close(), _f(shade(gelb, -0.2)))
      ..drawPath(Path()..moveTo(-4.4, -3.6)..quadraticBezierTo(-1, 0, 2.4, -3)..quadraticBezierTo(-1, -4.6, -4.4, -3.6)..close(), _f(shade(gelb, -0.12)))
      ..drawCircle(const Offset(4, -7.6), 3.9, _f(gelb))
      ..drawCircle(const Offset(3, -8.8), 1.3, _f(const Color(0x66FFFFFF)))
      ..drawPath(Path()..moveTo(7.2, -7.8)..quadraticBezierTo(10.6, -7.4, 10.4, -6.4)..quadraticBezierTo(8.6, -5.4, 7, -6.2)..close(), _f(const Color(0xFFE8702A)))
      ..drawCircle(const Offset(5.4, -8.4), 0.85, _f(const Color(0xFF1C1A18)));
    c.restore();
  }

  /// Drei Rosenblätter, nach dem Sturm auch ein abgenagter Maiskolben.
  static void _treibgut(Canvas c, double t, {required bool mais}) {
    for (final (i, (x, y, f)) in const [(-13.0, -3.0, Color(0xFFD8405A)), (3.0, 3.5, Color(0xFFE8738A)), (14.0, -5.0, Color(0xFFC9304C))].indexed) {
      c.save();
      c.translate(x + math.sin(t * 0.27 + i * 2) * 4, y + math.cos(t * 0.21 + i) * 1.8);
      c.rotate(math.sin(t * 0.3 + i) * 0.5);
      c
        ..drawPath(Path()..moveTo(-3.4, 0)..quadraticBezierTo(-1.4, -2.6, 2, -1.9)..quadraticBezierTo(4.2, -0.2, 2, 1.4)..quadraticBezierTo(-1.2, 2.2, -3.4, 0)..close(), _f(f))
        ..drawLine(const Offset(-2.4, 0), const Offset(1.8, -0.4), _s(const Color(0x55FFFFFF), 0.7));
      c.restore();
    }
    if (!mais) return;
    c.save();
    c.translate(-3 + math.sin(t * 0.19) * 5, -8 + math.cos(t * 0.24) * 1.6);
    c.rotate(0.3 + math.sin(t * 0.2) * 0.2);
    c
      ..drawOval(Rect.fromCenter(center: const Offset(0, 1), width: 19, height: 5), _s(const Color(0x59F2FCFF), 1))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-7, -1.9, 6, 1.9), const Radius.circular(1.9)), _f(const Color(0xFFD9C08A)));
    for (var x = -5.6; x < 5; x += 2.1) {
      c.drawCircle(Offset(x, -0.6), 0.55, _f(const Color(0xFFA98B52)));
      c.drawCircle(Offset(x + 1, 0.8), 0.55, _f(const Color(0xFFA98B52)));
    }
    c
      ..drawCircle(const Offset(4.6, -0.8), 1.1, _f(const Color(0xFFF2C234)))
      ..drawCircle(const Offset(5.2, 0.7), 1, _f(const Color(0xFFF2C234)));
    c.restore();
  }

  static void _hut(Canvas c, Color f) {
    c
      ..drawOval(const Rect.fromLTRB(-11, -4.4, 11, 1.4), _f(shade(f, -0.18)))
      ..drawPath(Path()..moveTo(-6.6, -2)..quadraticBezierTo(-7, -11.6, -2.4, -11)..quadraticBezierTo(0, -9.4, 2.6, -11)..quadraticBezierTo(7, -11.4, 6.6, -2)..quadraticBezierTo(0, 0.6, -6.6, -2)..close(), _f(f))
      ..drawPath(Path()..moveTo(-6.6, -3.2)..quadraticBezierTo(0, -0.6, 6.6, -3.2), _s(shade(f, -0.5), 2.2));
  }

  static void _ball(Canvas c, Kleines k) {
    final f = k.farbe ?? const Color(0xFFC8452F), huepf = -(math.sin(k.schritt * math.pi * 2)).abs() * 7 * k.grad;
    c.save();
    c.translate(0, -5.6 + huepf);
    c.rotate(k.schritt * math.pi * 2);
    c
      ..drawCircle(Offset.zero, 5.6, _f(f))
      ..drawArc(const Rect.fromLTRB(-5.6, -5.6, 5.6, 5.6), 0.4, 1.2, true, _f(const Color(0xFFF3EBDD)))
      ..drawArc(const Rect.fromLTRB(-5.6, -5.6, 5.6, 5.6), 3.5, 1.2, true, _f(const Color(0xFFF3EBDD)))
      ..drawCircle(const Offset(-1.8, -2), 1.3, _f(const Color(0x66FFFFFF)));
    c.restore();
  }

  static void _ballon(Canvas c, Kleines k, double t) {
    final f = k.farbe ?? const Color(0xFFD8432F), w = math.sin(t * 0.9) * 3;
    c
      ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(4 - w, -12, w, -26), _s(const Color(0xCCEDE6DA), 0.9))
      ..drawOval(Rect.fromCenter(center: Offset(w, -38), width: 20, height: 24), _f(f))
      ..drawPath(Path()..moveTo(w - 2.4, -24.6)..lineTo(w + 2.4, -24.6)..lineTo(w, -27.4)..close(), _f(shade(f, -0.2)))
      ..drawOval(Rect.fromCenter(center: Offset(w - 4, -43), width: 5, height: 8), _f(const Color(0x66FFFFFF)));
  }

  static void _drachen(Canvas c, Kleines k, double t) {
    final f = k.farbe ?? const Color(0xFFE0A030), w = math.sin(t * 1.4) * 0.16;
    c.save();
    c.translate(0, -34);
    c.rotate(0.35 + w);
    c
      ..drawPath(Path()..moveTo(0, -15)..lineTo(10, -2)..lineTo(0, 16)..lineTo(-10, -2)..close(), _f(f))
      ..drawPath(Path()..moveTo(0, -15)..lineTo(10, -2)..lineTo(0, -2)..close(), _f(const Color(0xFFB9402F)))
      ..drawPath(Path()..moveTo(0, 16)..lineTo(-10, -2)..lineTo(0, -2)..close(), _f(const Color(0xFF34708A)))
      ..drawPath(Path()..moveTo(0, 16)..cubicTo(6, 22, -6, 26, 2 + w * 14, 34), _s(const Color(0xFFEDE6DA), 1.2));
    c.restore();
  }

  static void _boot(Canvas c) {
    c
      ..drawOval(const Rect.fromLTRB(-11, -2, 11, 3), _f(const Color(0x40E6F3F4)))
      ..drawPath(Path()..moveTo(-10, -5)..lineTo(10, -5)..lineTo(6, 1)..lineTo(-6, 1)..close(), _f(const Color(0xFFF1ECDF)))
      ..drawPath(Path()..moveTo(0, -5)..lineTo(6, 1)..lineTo(-6, 1)..close(), _f(const Color(0xFFD9D2C0)))
      ..drawPath(Path()..moveTo(0, -14)..lineTo(5, -5)..lineTo(-5, -5)..close(), _f(const Color(0xFFFAF7EE)))
      ..drawPath(Path()..moveTo(0, -14)..lineTo(5, -5)..lineTo(0, -5)..close(), _f(const Color(0xFFDDD6C6)));
  }

  static void _schneemann(Canvas c) {
    const weiss = Color(0xFFF4F7FA), schatten = Color(0xFFC3CFDC);
    for (final (y, r) in const [(-11.0, 12.0), (-27.0, 9.0), (-39.0, 6.6)]) {
      c
        ..drawCircle(Offset(0, y), r, _f(weiss))
        ..drawArc(Rect.fromCircle(center: Offset(0, y), radius: r), 0.3, 2.2, false, _s(schatten, 2.4));
    }
    c
      ..drawPath(Path()..moveTo(2, -39)..lineTo(12, -37.4)..lineTo(2, -36.6)..close(), _f(const Color(0xFFE07A2C)))
      ..drawCircle(const Offset(-0.6, -41.4), 0.95, _f(const Color(0xFF20242A)))
      ..drawCircle(const Offset(3.6, -41.4), 0.95, _f(const Color(0xFF20242A)))
      ..drawCircle(const Offset(1.4, -29), 1, _f(const Color(0xFF20242A)))
      ..drawCircle(const Offset(1.6, -24.6), 1, _f(const Color(0xFF20242A)))
      ..drawPath(Path()..moveTo(-6, -33.6)..quadraticBezierTo(0, -30.8, 6, -33.6), _s(const Color(0xFFB9402F), 3))
      ..drawLine(const Offset(-5, -33), const Offset(-6.6, -25), _s(const Color(0xFFB9402F), 3))
      ..drawLine(const Offset(-8, -29), const Offset(-16, -36), _s(const Color(0xFF5A4230), 1.4))
      ..drawLine(const Offset(8, -29), const Offset(15, -33), _s(const Color(0xFF5A4230), 1.4));
    c.save();
    c.translate(0, -43.6);
    _hut(c, const Color(0xFF2E3238));
    c.restore();
  }

  /// Eine kleine Handlaterne mit Kerze, wie sie am Brunnen stehen.
  static void _laterne(Canvas c, Kleines k, double t) {
    const blech = Color(0xFF3A332C), kante = Color(0xFF6A5C4A);
    final glut = 0.86 + math.sin(t * 7.3) * 0.08 + math.sin(t * 11.9) * 0.06, licht = k.farbe ?? const Color(0xFFFFC066);
    c
      ..drawCircle(const Offset(0, -9), 17, Paint()..shader = Gradient.radial(const Offset(0, -9), 17, [licht.withValues(alpha: 0.42 * glut), licht.withValues(alpha: 0)]))
      ..drawRect(const Rect.fromLTRB(-5, -15, 5, -2), _f(Color.lerp(licht, const Color(0xFFFFF4D6), 0.35)!.withValues(alpha: 0.92)))
      ..drawOval(Rect.fromCenter(center: Offset(math.sin(t * 5) * 0.4, -8), width: 2.6, height: 6.4 * glut), _f(const Color(0xFFFFFDF2)))
      ..drawRect(const Rect.fromLTRB(-1.4, -5.4, 1.4, -2), _f(const Color(0xFFF2E7CF)));
    for (final x in const [-5.0, 0.0, 5.0]) {
      c.drawLine(Offset(x, -15), Offset(x, -2), _s(blech, x == 0 ? 0.8 : 1.5));
    }
    c
      ..drawRect(const Rect.fromLTRB(-6.4, -2.4, 6.4, 0), _f(blech))
      ..drawPath(Path()..moveTo(-6.6, -14.6)..lineTo(0, -20)..lineTo(6.6, -14.6)..close(), _f(blech))
      ..drawLine(const Offset(-6, -14.8), const Offset(0, -19.6), _s(kante, 0.9))
      ..drawArc(const Rect.fromLTRB(-3.4, -25, 3.4, -18), math.pi, math.pi, false, _s(kante, 1.1));
  }

  /// Eine Winde am Geländer mit Leine ins Wasser, daneben ein Eimer für den Fang.
  static void _angelwinde(Canvas c, double t) {
    const holz = Color(0xFF6E4B2E), eisen = Color(0xFF3A4046), leine = Color(0xFFE6DDC4);
    c
      ..drawPath(Path()..moveTo(3, -21)..quadraticBezierTo(17, -21, 27 + math.sin(t * 1.3) * 0.8, 8), _s(leine, 1))
      ..drawLine(const Offset(0, 0), const Offset(0, -23), _s(holz, 3.6))
      ..drawLine(const Offset(-0.8, -1), const Offset(-0.8, -22), _s(shade(holz, 0.25), 1))
      ..drawCircle(const Offset(1, -20), 5, _f(eisen))
      ..drawCircle(const Offset(1, -20), 3.6, _f(shade(leine, -0.12)))
      ..drawCircle(const Offset(1, -20), 1.3, _f(eisen))
      ..drawLine(const Offset(1, -20), const Offset(-5, -24), _s(eisen, 1.5))
      ..drawCircle(const Offset(-5.4, -24.4), 1.5, _f(const Color(0xFFB4442F)))
      ..drawPath(Path()..moveTo(-15, -9)..lineTo(-13.4, 0.6)..lineTo(-6.6, 0.6)..lineTo(-5, -9)..close(), _f(const Color(0xFF7F8A90)))
      ..drawOval(const Rect.fromLTRB(-15, -10.6, -5, -7.4), _f(const Color(0xFF333A3E)))
      ..drawArc(const Rect.fromLTRB(-14.6, -16, -5.4, -4), math.pi, math.pi, false, _s(const Color(0xFF59636A), 0.9));
  }

  /// Die Holzkiste mit den Boulekugeln, offen, der Deckel lehnt dahinter.
  static void _kugelkiste(Canvas c) {
    const holz = Color(0xFF9A6B3E);
    c
      ..drawPath(Path()..moveTo(-14, -11)..lineTo(-11, -25)..lineTo(13, -25)..lineTo(14, -11)..close(), _f(shade(holz, -0.28)))
      ..drawPath(Path()..moveTo(-11.6, -12)..lineTo(-9.4, -23)..lineTo(11.4, -23)..lineTo(12, -12)..close(), _f(shade(holz, -0.12)))
      ..drawRect(const Rect.fromLTRB(-14, -11, 14, -7), _f(const Color(0xFF2A1C10)));
    for (final (x, y, gold) in const [(-9.0, -11.0, true), (-3.0, -12.0, false), (3.0, -11.4, true), (9.0, -11.0, false)]) {
      final f = gold ? const Color(0xFFD9A441) : const Color(0xFF6D8296);
      c
        ..drawCircle(Offset(x, y), 3.8, _f(shade(f, -0.3)))
        ..drawCircle(Offset(x - 0.4, y - 0.5), 3.2, _f(f))
        ..drawCircle(Offset(x - 1.2, y - 1.4), 1, _f(const Color(0xCCFFFFFF)));
    }
    c
      ..drawRect(const Rect.fromLTRB(-14.5, -9.4, 14.5, 1), _f(holz))
      ..drawLine(const Offset(-14.5, -4.2), const Offset(14.5, -4.2), _s(shade(holz, -0.3), 1))
      ..drawLine(const Offset(-14.5, -9.2), const Offset(14.5, -9.2), _s(shade(holz, 0.25), 1.2))
      ..drawRect(const Rect.fromLTRB(-4, -7.4, 4, -5.4), _f(const Color(0xFF3A2614)));
  }

  /// Wandas dreiundzwanzigste Laterne: ein Reiher aus Schrott, der mit jeder Stufe ([Kleines.schritt], 0 bis 4) wächst.
  static void _schrottreiher(Canvas c, Kleines k, double t) {
    const rost = Color(0xFF8A5234), stahl = Color(0xFF7D868E), dunkel = Color(0xFF3E4348), messing = Color(0xFFC79A3F);
    final stufe = k.schritt.round();
    if (stufe < 4) {
      // Der Kreidekreis, und solange gebaut wird, Werkzeug daneben.
      c.drawOval(Rect.fromCenter(center: const Offset(0, 0), width: 40, height: 18), _s(const Color(0xCCF2EFE6), 1.5));
      if (stufe == 0) {
        c
          ..drawLine(const Offset(-5, -2.4), const Offset(5, 2.4), _s(const Color(0xCCF2EFE6), 1.4))
          ..drawLine(const Offset(5, -2.4), const Offset(-5, 2.4), _s(const Color(0xCCF2EFE6), 1.4));
        return;
      }
      c
        ..drawRect(const Rect.fromLTRB(17, -6, 29, 0), _f(const Color(0xFFA3382C)))
        ..drawLine(const Offset(19, -6.6), const Offset(27, -6.6), _s(dunkel, 1.4));
    }
    // Beine aus Rohr, mit Muffen an den Knien.
    c
      ..drawLine(const Offset(-3, 0), const Offset(-2, -40), _s(stahl, 2.6))
      ..drawPath(Path()..moveTo(3, -40)..lineTo(9, -24)..lineTo(4, -15), _s(stahl, 2.6))
      ..drawLine(const Offset(-9, 1), const Offset(4, 0.4), _s(dunkel, 2.4))
      ..drawCircle(const Offset(-2.5, -20), 2.6, _f(rost))
      ..drawCircle(const Offset(9, -24), 2.6, _f(rost));
    if (stufe == 4) {
      c
        ..drawRect(const Rect.fromLTRB(-7, -9, 2, -4), _f(messing))
        ..drawRect(const Rect.fromLTRB(-5.6, -7.6, 0.6, -5.4), _f(shade(messing, -0.35)));
    }
    if (stufe < 2) return;
    // Bauch aus zwei Eimern, eine Tülle als Schwanz.
    c
      ..drawPath(Path()..moveTo(-16, -48)..lineTo(-27, -42)..lineTo(-25, -38)..lineTo(-14, -42)..close(), _f(shade(stahl, -0.2)))
      ..drawOval(const Rect.fromLTRB(-18, -57, 12, -37), _f(stahl))
      ..drawPath(Path()..moveTo(-6, -57)..quadraticBezierTo(-3, -47, -6, -37.4), _s(dunkel, 1.2))
      ..drawPath(Path()..moveTo(-14, -52)..quadraticBezierTo(-4, -57, 6, -53), _s(shade(stahl, 0.4), 1.6));
    for (final o in const [Offset(-3, -53), Offset(-1.8, -47), Offset(-3, -41)]) {
      c.drawCircle(o, 0.9, _f(dunkel));
    }
    if (stufe < 3) return;
    // Flügel aus Deckeln und Blechen, sie klappern im Wind.
    final w = math.sin(t * 2.3) * 0.05;
    for (final (i, (o, r, f)) in const [(Offset(-15, -46), 7.0, rost), (Offset(-7, -48), 8.0, messing), (Offset(1, -50), 7.0, Color(0xFF5F7F86))].indexed) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w * (i + 1))
        ..drawCircle(Offset.zero, r, _f(shade(f, -0.25)))
        ..drawCircle(const Offset(-0.6, -0.8), r - 1.5, _f(f))
        ..drawCircle(const Offset(-0.6, -0.8), r * 0.34, _s(shade(f, -0.3), 1))
        ..restore();
    }
    if (stufe < 4) return;
    // Hals aus Kette, Kopf aus einer Kanne, im Schnabel die Laterne.
    final n = math.sin(t * 0.7) * 0.8, hals = Path()..moveTo(9, -52)..cubicTo(20, -60, 2 + n, -72, 9 + n, -87);
    for (final m in hals.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 4) {
        final p = m.getTangentForOffset(d)!.position;
        c
          ..drawCircle(p, 2.7, _f(dunkel))
          ..drawCircle(p, 1.7, _f(stahl));
      }
    }
    final kopf = Offset(11 + n, -90), an = k.tut == 'an', licht = Offset(kopf.dx + 21, kopf.dy + 15 + math.sin(t * 1.6) * 0.6);
    c
      ..drawPath(Path()..moveTo(kopf.dx - 3, kopf.dy - 4)..lineTo(kopf.dx - 14, kopf.dy - 1)..lineTo(kopf.dx - 3, kopf.dy)..close(), _f(rost))
      ..drawOval(Rect.fromCenter(center: kopf, width: 13, height: 10.6), _f(stahl))
      ..drawPath(Path()..moveTo(kopf.dx + 5, kopf.dy - 2.6)..lineTo(kopf.dx + 24, kopf.dy + 1)..lineTo(kopf.dx + 5, kopf.dy + 2.4)..close(), _f(messing))
      ..drawCircle(kopf.translate(1.8, -1.2), 1.9, _f(const Color(0xFFF4EBD0)))
      ..drawCircle(kopf.translate(2.2, -1.2), 0.9, _f(const Color(0xFF14181C)))
      ..drawLine(Offset(licht.dx, kopf.dy + 1), licht.translate(0, -6), _s(dunkel, 1.1));
    if (an) c.drawCircle(licht, 30, Paint()..shader = Gradient.radial(licht, 30, const [Color(0x80FFC469), Color(0x00FFC469)]));
    c
      ..drawRect(Rect.fromCenter(center: licht.translate(0, 1), width: 9, height: 10), _f(an ? const Color(0xFFFFE9B0) : const Color(0xFFAFC0C0)))
      ..drawRect(Rect.fromCenter(center: licht.translate(0, 1), width: 9, height: 10), _s(dunkel, 1.4))
      ..drawPath(Path()..moveTo(licht.dx - 6.4, licht.dy - 4)..lineTo(licht.dx, licht.dy - 9)..lineTo(licht.dx + 6.4, licht.dy - 4)..close(), _f(dunkel));
  }

  /// Klapptisch mit Blumeneimern.
  static void _blumentisch(Canvas c) {
    const holz = Color(0xFF8A6440), dunkel = Color(0xFF5C4129);
    for (final x in const [-22.0, 22.0]) {
      c
        ..drawLine(Offset(x - 4, 0), Offset(x + 3, -16), _s(dunkel, 2))
        ..drawLine(Offset(x + 4, 0), Offset(x - 3, -16), _s(dunkel, 2));
    }
    c
      ..drawRect(const Rect.fromLTRB(-29, -19, 29, -15.4), _f(holz))
      ..drawRect(const Rect.fromLTRB(-29, -16.4, 29, -14.6), _f(dunkel));
    const eimer = [(-20.0, Color(0xFFC8473A), 0.0), (-7.0, Color(0xFFE8B53C), 0.1), (7.0, Color(0xFFB77BC0), -0.14), (20.0, Color(0xFFF0E9DA), 0.0)];
    for (final (i, (x, farbe, schief)) in eimer.indexed) {
      c.save();
      c.translate(x, -19);
      c.rotate(schief);
      for (var j = 0; j < 9; j++) {
        final w = (j - 4) * 0.23, h = 9.5 + (j * 5 + i * 3) % 4 * 1.7, o = Offset(math.sin(w) * h, -8 - math.cos(w) * h * 0.75);
        c.drawLine(Offset(math.sin(w) * 2.4, -7), o, _s(const Color(0xFF4F7A43), 1));
        c
          ..drawCircle(o, 2.5, _f(shade(farbe, j.isEven ? 0 : -0.14)))
          ..drawCircle(o.translate(-0.4, -0.5), 0.9, _f(j % 3 == 0 ? const Color(0xFFF3D26A) : shade(farbe, 0.3)));
      }
      c
        ..drawPath(Path()..moveTo(-5, -8.4)..lineTo(5, -8.4)..lineTo(3.8, 0)..lineTo(-3.8, 0)..close(), _f(const Color(0xFF8E9AA2)))
        ..drawLine(const Offset(-5, -8.4), const Offset(5, -8.4), _s(const Color(0xFFC3CDD2), 1.3));
      c.restore();
    }
  }

  /// Viktors Kasperbühne: rot-weiß gestreift, oben schaut jemand heraus.
  static void _buehne(Canvas c, double t) {
    const rot = Color(0xFFB53A34), creme = Color(0xFFEFE3C8), gold = Color(0xFFD9A93C);
    const b = 27.0;
    c.drawRect(const Rect.fromLTRB(-b, -84, b, 0), _f(shade(rot, -0.2)));
    for (var i = 0; i < 6; i++) {
      final x = -b + i * 9;
      c.drawRect(Rect.fromLTWH(x, -38, 9, 38), _f(i.isEven ? rot : creme));
      c.drawRect(Rect.fromLTWH(x + 6.6, -38, 2.4, 38), _f(const Color(0x1A000000)));
    }
    // Der Guckkasten.
    c
      ..drawRect(const Rect.fromLTRB(-21, -76, 21, -40), _f(const Color(0xFF26384A)))
      ..drawCircle(const Offset(11, -66), 4, _f(const Color(0xFFF1DC97)))
      ..drawPath(Path()..moveTo(-21, -46)..quadraticBezierTo(-6, -56, 6, -47)..quadraticBezierTo(14, -51, 21, -47)..lineTo(21, -40)..lineTo(-21, -40)..close(), _f(const Color(0xFF3E6046)));
    final hebt = math.sin(t * 3.1).abs() * 3, neigt = math.sin(t * 2.3) * 0.16;
    c.save();
    c.translate(-4, -40 - hebt * 0.6);
    c.rotate(neigt);
    c
      ..drawPath(Path()..moveTo(-6, 2)..lineTo(-4, -9)..lineTo(4, -9)..lineTo(6, 2)..close(), _f(gold))
      ..drawCircle(const Offset(0, -13), 5, _f(const Color(0xFFEBC3A0)))
      ..drawPath(Path()..moveTo(-5, -15)..quadraticBezierTo(0, -20, 5, -15)..lineTo(10, -23)..quadraticBezierTo(0, -25, -5, -15)..close(), _f(rot))
      ..drawCircle(const Offset(10, -23), 1.6, _f(gold))
      ..drawCircle(const Offset(5, -12.6), 1.7, _f(const Color(0xFFD8584A)))
      ..drawCircle(const Offset(1.6, -14), 0.8, _f(const Color(0xFF22180F)));
    c.restore();
    c.save();
    c.translate(12, -40);
    c.rotate(math.sin(t * 1.9) * 0.12);
    c
      ..drawPath(Path()..moveTo(6, 2)..lineTo(5, -8)..lineTo(-9, -7 - hebt * 0.5)..lineTo(-9, -4)..lineTo(-1, -2)..lineTo(0, 2)..close(), _f(const Color(0xFF6FA25A)))
      ..drawCircle(const Offset(1.4, -8), 1.6, _f(const Color(0xFFF7F2E2)))
      ..drawCircle(const Offset(1, -8), 0.7, _f(const Color(0xFF1C2417)));
    c.restore();
    // Vorhang, Leiste, Giebel.
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(Path()..moveTo(21 * s, -76)..lineTo(9 * s, -76)..quadraticBezierTo(18 * s, -60, 15.5 * s, -40)..lineTo(21 * s, -40)..close(), _f(rot));
      c.drawLine(Offset(16 * s, -75), Offset(18.6 * s, -42), _s(shade(rot, -0.25), 1.2));
    }
    c
      ..drawRect(const Rect.fromLTRB(-b - 1.5, -41, b + 1.5, -36.4), _f(gold))
      ..drawPath(Path()..moveTo(-b - 2, -76)..lineTo(-b - 2, -82)..quadraticBezierTo(0, -104, b + 2, -82)..lineTo(b + 2, -76)..close(), _f(creme))
      ..drawPath(Path()..moveTo(-b - 2, -82)..quadraticBezierTo(0, -104, b + 2, -82), _s(gold, 1.8))
      ..drawCircle(const Offset(0, -86), 4.2, _f(rot))
      ..drawLine(const Offset(-b, -84), const Offset(-b, 0), _s(gold, 1.6))
      ..drawLine(const Offset(b, -84), const Offset(b, 0), _s(gold, 1.6));
  }

  /// Der Baum vom Lichterfest: Tanne im Kübel, an jedem Zweig ein Licht.
  static void _lichterbaum(Canvas c, double t) {
    c
      ..drawCircle(const Offset(0, -62), 66, Paint()..shader = Gradient.radial(const Offset(0, -62), 66, const [Color(0x3DFFC468), Color(0x00FFC468)]))
      ..drawRect(const Rect.fromLTRB(-2.6, -20, 2.6, -8), _f(const Color(0xFF4A3323)))
      ..drawPath(Path()..moveTo(-12, -13)..lineTo(12, -13)..lineTo(9, 0)..lineTo(-9, 0)..close(), _f(const Color(0xFF7A3F33)))
      ..drawLine(const Offset(-12, -13), const Offset(12, -13), _s(const Color(0xFFA0594A), 2));
    const stufen = [(-16.0, 36.0, 34.0), (-38.0, 30.0, 32.0), (-59.0, 23.0, 29.0), (-79.0, 15.0, 26.0)];
    for (final (i, (y, b, h)) in stufen.indexed) {
      final p = Path()..moveTo(0, y - h);
      p.quadraticBezierTo(b * 0.4, y - h * 0.4, b, y);
      for (var j = 5; j >= -5; j--) {
        p.lineTo(b * j / 6, y + (j.isEven ? 3.4 : -1.6));
      }
      p
        ..lineTo(-b, y)
        ..quadraticBezierTo(-b * 0.4, y - h * 0.4, 0, y - h)
        ..close();
      c
        ..drawPath(p, _f(Color.lerp(const Color(0xFF1F4636), const Color(0xFF356B4C), i / 3)!))
        ..drawPath(Path()..moveTo(-b * 0.84, y - 3)..quadraticBezierTo(0, y + 5, b * 0.84, y - 3), _s(const Color(0x66E8C98A), 0.9));
    }
    const farben = [Color(0xFFFFD98A), Color(0xFFFFB45A), Color(0xFFFFE9BE), Color(0xFFF59B62)];
    for (var i = 0; i < 26; i++) {
      final y = -14.0 - i * 3.35, b = 33 * (1 - i / 29), x = math.sin(i * 2.4) * b, an = 0.72 + math.sin(t * 2.2 + i * 1.7) * 0.28, f = farben[i % 4];
      c
        ..drawCircle(Offset(x, y), 4.6, _f(f.withValues(alpha: 0.2 * an)))
        ..drawCircle(Offset(x, y), 1.7, _f(f.withValues(alpha: 0.6 + 0.4 * an)));
    }
    final stern = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 8.0 : 3.4, w = -math.pi / 2 + i * math.pi / 5, o = Offset(math.cos(w) * r, -108 + math.sin(w) * r);
      i == 0 ? stern.moveTo(o.dx, o.dy) : stern.lineTo(o.dx, o.dy);
    }
    c.drawPath(stern..close(), _f(const Color(0xFFFFE6A8)));
  }

  static const _durchhang = 24.0;

  /// Eine Kette aus kleinen Lampen, von Haken zu Haken. Ohne Strom (`aus`) sind
  /// es graue Glasperlen am Draht.
  static void _lichterkette(Canvas c, Offset a, Kleines k, double t) {
    final (x, y, z) = k.bis!;
    final b = Iso.toScreen(x, y, z), an = k.tut != 'aus';
    final tief = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + _durchhang * 2);
    Offset p(double s) => a * ((1 - s) * (1 - s)) + tief * (2 * s * (1 - s)) + b * (s * s);
    c.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(tief.dx, tief.dy, b.dx, b.dy),
      _s(const Color(0xFF17191C), 1),
    );
    const farben = [Color(0xFFFFD98A), Color(0xFFFFB45A), Color(0xFFFFE9BE), Color(0xFFF59B62)];
    final zahl = math.max(4, (b - a).distance ~/ 15);
    for (var i = 1; i < zahl; i++) {
      final o = p(i / zahl).translate(0, 3.2);
      c.drawLine(o.translate(0, -3.4), o.translate(0, -1.4), _s(const Color(0xFF17191C), 1.4));
      if (!an) {
        c.drawCircle(o, 2, _f(const Color(0xFF8E9498)));
        continue;
      }
      final f = farben[(i + k.id.length) % 4], hell = 0.8 + math.sin(t * 1.9 + i * 2.1) * 0.2;
      c
        ..drawCircle(o, 11, Paint()..shader = Gradient.radial(o, 11, [f.withValues(alpha: 0.42 * hell), f.withValues(alpha: 0)]))
        ..drawCircle(o, 2.5, _f(f))
        ..drawCircle(o.translate(-0.5, -0.6), 1.2, _f(const Color(0xFFFFFBEF)));
    }
  }

  /// Ein Fundstück, das auf dem Pflaster liegt.
  /// Ein Ding in seiner wahren Größe, wie jemand es hingestellt oder hingelegt hat.
  static void _aufgestellt(Canvas c, Offset o, Kleines k, double t) {
    if (!k.art.startsWith('ding:')) {
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(k.gross! / 10);
      switch (k.art) {
        case 'kaktus':
          _kaktus(c);
        case 'tomatentopf':
          _tomatentopf(c, t, steht: true);
        case 'tomatentopf_schlaff':
          _tomatentopf(c, t, steht: false);
        case 'tasse':
          _tasse(c, k.farbe ?? const [Color(0xFFF2EEE4), Color(0xFFD9E4EA), Color(0xFFF1DDB8)][k.id.hashCode % 3], t);
        case 'topf':
          _topf(c);
        case 'kerze':
          c.rotate(k.blick);
          _kerze(c, k.farbe ?? const Color(0xFFB03A36));
      }
      return c.restore();
    }
    final was = k.art.substring(5), d = fundstuecke[was];
    if (d == null) return;
    final g = k.gross! / math.max(d.breite, d.hoehe), liegt = k.tut == 'liegt';
    c.save();
    c.translate(o.dx, o.dy);
    if (liegt) {
      c
        ..scale(1, 0.56)
        ..rotate(math.pi / 4 + k.blick);
    } else {
      c.drawOval(Rect.fromCenter(center: const Offset(1, 0), width: d.breite * g * 1.15, height: d.breite * g * 0.42), Paint()..color = const Color(0x4D000000));
      c
        ..translate(0, -d.hoehe * g / 2)
        ..rotate(k.blick);
    }
    c.scale(g);
    maleFundstueck(c, was, k.id.length * 7, farbe: k.farbe);
    c.restore();
  }

  // Was auf Möbeln steht, ist zehn Einheiten hoch gezeichnet, die Standfläche um den Nullpunkt.

  static void _schattenklecks(Canvas c, double breit) => c.drawOval(Rect.fromCenter(center: const Offset(0.8, 0.1), width: breit, height: breit * 0.42), Paint()..color = const Color(0x4D000000));

  /// Eine junge Tomate im Tontopf mit ihrem Schild. Gegossen steht sie, sonst hängt alles.
  static void _tomatentopf(Canvas c, double t, {required bool steht}) {
    _schattenklecks(c, 8.4);
    const ton = Color(0xFFB4623C);
    final topf = Path()
      ..moveTo(-3.3, -4)
      ..lineTo(-2.4, 0)
      ..quadraticBezierTo(0, 1, 2.4, 0)
      ..lineTo(3.3, -4)
      ..close();
    c
      ..drawPath(topf, Paint()..shader = Gradient.linear(const Offset(-3, 0), const Offset(3, 0), [mix(ton, const Color(0xFFFFFFFF), 0.18), shade(ton, -0.35)]))
      ..drawOval(const Rect.fromLTRB(-3.8, -5.3, 3.8, -3), Paint()..color = mix(ton, const Color(0xFFFFFFFF), 0.12))
      ..drawOval(const Rect.fromLTRB(-3, -4.9, 3, -3.4), Paint()..color = steht ? const Color(0xFF33231A) : const Color(0xFF9A8061));
    final gruen = steht ? const Color(0xFF5B9A41) : const Color(0xFF7F8B48), wind = math.sin(t * 0.9) * 0.12;
    final stiel = Paint()
      ..color = shade(gruen, -0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..strokeCap = StrokeCap.round;
    final spitze = steht ? Offset(0.4 + wind * 2, -12.4) : Offset(2.6 + wind, -9.6);
    c.drawPath(
      Path()
        ..moveTo(0.2, -4.2)
        ..quadraticBezierTo(steht ? 0.6 : -0.6, -9, spitze.dx, spitze.dy),
      stiel,
    );
    void blatt(Offset o, double w, double l) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(w);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(l * 0.4, -l * 0.36, l, 0)
        ..quadraticBezierTo(l * 0.4, l * 0.36, 0, 0)
        ..close();
      c
        ..drawPath(p, Paint()..shader = Gradient.linear(Offset(0, -l * 0.3), Offset(0, l * 0.3), [mix(gruen, const Color(0xFFFFFFFF), 0.24), shade(gruen, -0.28)]))
        ..drawLine(Offset.zero, Offset(l * 0.9, 0), Paint()..color = const Color(0x66E2F2B0)..strokeWidth = 0.16);
      c.restore();
    }

    for (final (i, s) in const [0.35, 0.5, 0.65, 0.8, 0.95].indexed) {
      final o = Offset.lerp(const Offset(0.2, -4.2), spitze, s)!, rechts = i.isOdd;
      // Steht sie, zeigen die Blätter schräg nach oben, sonst geradewegs hinunter.
      final w = steht ? (rechts ? -0.45 : math.pi + 0.45) + wind : (rechts ? 1.15 : math.pi - 1.15) + wind * 0.4;
      blatt(o, w, 4.4 - i * 0.3);
      blatt(o + Offset(math.cos(w), math.sin(w)) * 1.3, w + (rechts ? 0.7 : -0.7), 2.4);
    }
    if (steht) c.drawCircle(spitze + const Offset(-0.7, 0.3), 0.7, Paint()..color = const Color(0xFFF4D03C));
    // Das Schild, erst nach dem Gießen wieder gerade.
    c
      ..save()
      ..translate(-1.7, -3.7)
      ..rotate(steht ? 0.03 : -0.4)
      ..drawRect(const Rect.fromLTRB(-0.22, -2.4, 0.22, 0.2), Paint()..color = const Color(0xFFB98A54))
      ..drawRRect(RRect.fromLTRBR(-1.2, -4.4, 1.2, -2, const Radius.circular(0.3)), Paint()..color = const Color(0xFFF0E9D6))
      ..drawCircle(const Offset(0, -3.4), 0.5, Paint()..color = const Color(0xFFD2402E))
      ..restore();
  }

  /// Kleiner Kugelkaktus im Tontopf, mit einer Blüte obenauf.
  static void _kaktus(Canvas c) {
    _schattenklecks(c, 7.4);
    const ton = Color(0xFFB4623C);
    final topf = Path()
      ..moveTo(-2.9, -3.6)
      ..lineTo(-2.1, 0)
      ..quadraticBezierTo(0, 0.9, 2.1, 0)
      ..lineTo(2.9, -3.6)
      ..close();
    c.drawPath(topf, Paint()..shader = Gradient.linear(const Offset(-3, 0), const Offset(3, 0), [mix(ton, const Color(0xFFFFFFFF), 0.18), shade(ton, -0.35)]));
    c.drawOval(const Rect.fromLTRB(-3.3, -4.7, 3.3, -2.7), Paint()..color = mix(ton, const Color(0xFFFFFFFF), 0.12));
    c.drawOval(const Rect.fromLTRB(-2.6, -4.4, 2.6, -3.0), Paint()..color = const Color(0xFF3B2A1E));
    const gruen = Color(0xFF4F8A4B);
    const leib = Rect.fromLTRB(-2.5, -9.4, 2.5, -3.3);
    c.drawOval(leib, Paint()..shader = Gradient.radial(const Offset(-0.9, -7.4), 4.4, [mix(gruen, const Color(0xFFFFFFFF), 0.25), shade(gruen, -0.3)]));
    final rippe = Paint()
      ..color = shade(gruen, -0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.32;
    for (final b in const [0.9, 3.1]) {
      c.drawArc(Rect.fromCenter(center: leib.center, width: b, height: 6.0), 0, math.pi * 2, false, rippe);
    }
    final stachel = Paint()
      ..color = const Color(0xFFF1EBCF)
      ..strokeWidth = 0.28;
    for (final (x, y) in const [(-1.9, -6.0), (-0.9, -7.7), (0.4, -5.2), (1.4, -7.2), (2.0, -5.4), (-1.2, -4.6)]) {
      c.drawLine(Offset(x, y), Offset(x * 1.45, y - 0.7), stachel);
    }
    for (var i = 0; i < 5; i++) {
      final w = i / 5 * math.pi * 2;
      c.drawCircle(Offset(math.cos(w) * 0.85, -9.4 + math.sin(w) * 0.5), 0.62, Paint()..color = const Color(0xFFE77FA0));
    }
    c.drawCircle(const Offset(0, -9.4), 0.45, Paint()..color = const Color(0xFFF6D568));
  }

  /// Kaffeetasse auf der Untertasse; es dampft.
  static void _tasse(Canvas c, Color f, double t) {
    _schattenklecks(c, 13);
    c.drawOval(const Rect.fromLTRB(-5.8, -2.4, 5.8, 2.0), Paint()..color = shade(f, -0.16));
    c.drawOval(const Rect.fromLTRB(-5.4, -2.4, 5.4, 1.5), Paint()..color = f);
    c.drawArc(const Rect.fromLTRB(2.2, -6.4, 6.0, -2.2), -1.5, 3.4, false, Paint()..color = shade(f, -0.12)..style = PaintingStyle.stroke..strokeWidth = 1);
    final wand = Path()
      ..moveTo(-3.8, -7)
      ..quadraticBezierTo(-3.6, -0.8, 0, -0.6)
      ..quadraticBezierTo(3.6, -0.8, 3.8, -7)
      ..close();
    c.drawPath(wand, Paint()..shader = Gradient.linear(const Offset(-4, 0), const Offset(4, 0), [mix(f, const Color(0xFFFFFFFF), 0.4), shade(f, -0.28)]));
    c.drawOval(const Rect.fromLTRB(-3.8, -8.5, 3.8, -5.5), Paint()..color = f);
    c.drawOval(const Rect.fromLTRB(-3.1, -8.0, 3.1, -5.8), Paint()..color = const Color(0xFF4A2C1A));
    for (var i = 0; i < 2; i++) {
      final k = (t * 0.35 + i * 0.5) % 1.0, x = (i - 0.5) * 2 + math.sin(t * 1.6 + i * 2 + k * 4) * 0.9;
      c.drawCircle(Offset(x, -8.5 - k * 9), 0.8 + k * 1.3, Paint()..color = withAlpha(const Color(0xFFFFFFFF), 0.2 * math.sin(k * math.pi)));
    }
  }

  /// Ein Kochtopf, kopfüber hingestellt.
  static void _topf(Canvas c) {
    _schattenklecks(c, 15);
    const f = Color(0xFF7E8794);
    final wand = Path()
      ..moveTo(-5.4, -7)
      ..lineTo(-6, 0)
      ..quadraticBezierTo(0, 3.4, 6, 0)
      ..lineTo(5.4, -7)
      ..close();
    c.drawPath(wand, Paint()..shader = Gradient.linear(const Offset(-6, 0), const Offset(6, 0), [mix(f, const Color(0xFFFFFFFF), 0.35), shade(f, -0.4)]));
    c.drawOval(const Rect.fromLTRB(-5.4, -9, 5.4, -5), Paint()..color = mix(f, const Color(0xFFFFFFFF), 0.2));
    c.drawOval(const Rect.fromLTRB(-3.9, -8.4, 3.9, -5.6), Paint()..color = shade(f, -0.08)..style = PaintingStyle.stroke..strokeWidth = 0.4);
    for (final s in const [-1.0, 1.0]) {
      c.drawArc(Rect.fromCenter(center: Offset(5.9 * s, -1.6), width: 2.6, height: 2.4), s > 0 ? -1.5 : 1.6, 3.1, false, Paint()..color = shade(f, -0.3)..style = PaintingStyle.stroke..strokeWidth = 0.8);
    }
  }

  /// Eine Kerze ohne Flamme.
  static void _kerze(Canvas c, Color f) {
    _schattenklecks(c, 5);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.5, -9, 1.5, 0.5), const Radius.circular(0.7)), Paint()..shader = Gradient.linear(const Offset(-1.5, 0), const Offset(1.5, 0), [mix(f, const Color(0xFFFFFFFF), 0.3), shade(f, -0.3)]));
    c.drawOval(const Rect.fromLTRB(-1.5, -9.6, 1.5, -8.5), Paint()..color = mix(f, const Color(0xFFFFFFFF), 0.25));
    c.drawLine(const Offset(0, -9), const Offset(0.4, -10.4), Paint()..color = const Color(0xFF2A211A)..strokeWidth = 0.45..strokeCap = StrokeCap.round);
  }

  static void _ding(Canvas c, Kleines k) {
    final was = k.art.substring(5), d = fundstuecke[was];
    if (d == null) return;
    final g = 18 / math.max(d.breite, d.hoehe);
    c
      ..translate(0, -d.hoehe * g * 0.32)
      ..scale(g, g * 0.8)
      ..rotate((k.id.hashCode % 7 - 3) * 0.12);
    maleFundstueck(c, was, k.id.length * 7, farbe: k.farbe);
  }
}
