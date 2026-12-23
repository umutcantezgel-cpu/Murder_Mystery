import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'kulisse_hafen.dart';
import 'palette.dart';

/// Was im Hafen (Kulisse `hafen`) steht und schwimmt: Backsteinspeicher,
/// Kräne, der Frachter, kleine Boote und Ladung auf dem Kai. Was schwimmt, hat
/// z = 0 am Wasserspiegel. Nirgends steht etwas Lesbares.
class HafenBauten {
  HafenBauten(this.pal);

  final ScenePalette pal;

  static const _weiss = Color(0xFFFFFFFF), _schwarz = Color(0xFF000000);
  static const _kupfer = Color(0xFF5B9484), _warm = Color(0xFFFFC777), _hell = Color(0xFFFFE2A8);

  Color _fern(Color f, [double t = 0.12]) => mix(f, pal.fog, t);

  // --- Speicher ----------------------------------------------------------------

  static int boeden(int samen) => 4 + (samen >> 4) % 2;
  static double traufe(int samen) => 1.0 + boeden(samen) * 0.88;

  /// Speicher aus Backstein, [breit] Kacheln an der Front: Fensterbögen,
  /// Ladeluken übereinander, darüber der Windengiebel mit Seil. [amWasser]:
  /// Der Sockel reicht bis ins Fleet hinunter.
  void speicher(IsoPen pen, Rng rng, int samen, {required int breit, required bool ecke, required bool amWasser}) {
    final c = pen.c;
    const v1 = 1.0, tief = 4.4;
    const v0 = v1 - tief;
    final u0 = pen.east ? 1.0 - breit : 0.0, u1 = u0 + breit;
    final seite = pen.sideU(u0, u1);
    final ht = traufe(samen), stock = boeden(samen);
    final wand = _fern(const [Color(0xFF8E4735), Color(0xFF7D3D31), Color(0xFF9B5540), Color(0xFF874A3A)][(samen >> 7) % 4]);
    // Die Morgensonne steht im Osten.
    final vorn = pen.east ? shade(wand, 0.05) : shade(wand, -0.14), neben = pen.east ? shade(wand, -0.2) : shade(wand, 0.02);
    final sockel = amWasser ? -Hafen.tief : 0.0;
    final m = (u0 + u1) / 2 + (breit > 5 ? ((samen >> 11) % 3 - 1) * 1.0 : 0);

    pen.onSide(seite, () => _mauer(c, v0, v1, ht, sockel, neben, rng, stock, ecke ? (tief / 1.1).floor() : 0, null));

    // Kupferdach, zur Straße flach geneigt.
    const ue = 0.22, gh = 0.95;
    final first = v1 - 1.9, fall = gh / (v1 - first);
    final dach = _fern(_kupfer);
    final aus = pen.east ? -1.0 : 1.0;
    pen.poly([pen.p(seite + aus * 0.1, v1 + ue, ht - fall * ue), pen.p(seite + aus * 0.1, first, ht + gh), pen.p(seite + aus * 0.1, v0, ht)], pen.fill(shade(neben, -0.15)));
    pen.poly([pen.p(u0 - 0.1, first, ht + gh), pen.p(u1 + 0.1, first, ht + gh), pen.p(u1 + 0.1, v1 + ue, ht - fall * ue), pen.p(u0 - 0.1, v1 + ue, ht - fall * ue)], pen.fill(shade(dach, pen.east ? 0.1 : -0.06)));
    for (var u = u0 + 0.2; u < u1; u += 0.42) {
      c.drawLine(pen.p(u, first, ht + gh), pen.p(u, v1 + ue, ht - fall * ue), pen.stroke(withAlpha(shade(dach, -0.45), 0.55), 1));
      c.drawLine(pen.p(u - 0.03, first, ht + gh), pen.p(u - 0.03, v1 + ue, ht - fall * ue), pen.stroke(withAlpha(shade(dach, 0.5), 0.3), 0.7));
    }
    c.drawLine(pen.p(u0 - 0.1, first, ht + gh), pen.p(u1 + 0.1, first, ht + gh), pen.stroke(shade(dach, 0.35), 2));

    pen.onFront(v1, () => _mauer(c, u0, u1, ht, sockel, vorn, rng, stock, breit, m));

    // Windengiebel über den Luken.
    const hb = 0.72;
    pen.box(m - hb, v1 - 1.3, m + hb, v1 + 0.06, ht - 0.12, ht + 0.72, wand, south: pen.east ? shade(wand, -0.2) : vorn, eastC: pen.east ? vorn : neben, top: shade(dach, -0.1));
    pen.onFront(v1 + 0.06, () {
      final giebel = Path()..addPolygon([Offset(m - hb - 0.08, ht + 0.7), Offset(m, ht + 1.5), Offset(m + hb + 0.08, ht + 0.7)], true);
      c
        ..drawPath(giebel, Paint()..color = shade(vorn, 0.08))
        ..drawPath(giebel, Paint()..color = shade(dach, 0.2)..style = PaintingStyle.stroke..strokeWidth = 0.09);
      final luke = Path()
        ..moveTo(m - 0.32, ht - 0.05)
        ..lineTo(m - 0.32, ht + 0.42)
        ..quadraticBezierTo(m, ht + 0.72, m + 0.32, ht + 0.42)
        ..lineTo(m + 0.32, ht - 0.05)
        ..close();
      c.drawPath(luke, Paint()..color = const Color(0xFF14191C));
    });
    final fa = pen.p(m + aus * (hb + 0.12), v1 + 0.12, ht + 0.66), fb = pen.p(m, v1 + 0.12, ht + 1.54);
    pen.poly([fb, fa, pen.p(m + aus * (hb + 0.12), v1 - 1.3, ht + 0.66), pen.p(m, v1 - 1.3, ht + 1.54)], pen.fill(shade(dach, pen.east ? -0.12 : 0.12)));
    // Ausleger mit Rolle; am Seil hängen zwei Säcke.
    final balken = pen.p(m, v1 + 0.95, ht + 0.52);
    c
      ..drawLine(pen.p(m, v1, ht + 0.52), balken, pen.stroke(const Color(0xFF20262A), 4))
      ..drawLine(pen.p(m, v1, ht + 0.55), balken.translate(0, -1), pen.stroke(const Color(0xFF66737A), 1.6))
      ..drawCircle(balken.translate(0, 3), 2.6, pen.fill(const Color(0xFF2A3136)));
    final bis = (samen >> 13) % 3 == 0 ? 1.4 : ht - 0.5 - ((samen >> 15) % 3) * 0.88;
    final haken = pen.p(m, v1 + 0.95, bis);
    c.drawLine(balken.translate(0, 4), haken, pen.stroke(const Color(0xFF3B3228), 1.1));
    if ((samen >> 13) % 3 == 0) {
      for (final (dx, dy) in const [(-3.6, 5.0), (3.4, 5.4)]) {
        final o = haken.translate(dx, dy);
        c
          ..drawOval(Rect.fromCenter(center: o, width: 8.6, height: 11), pen.fill(const Color(0xFF6E5837)))
          ..drawOval(Rect.fromCenter(center: o.translate(-0.8, -0.8), width: 6.6, height: 8.8), pen.fill(const Color(0xFFB89A66)));
      }
    } else {
      c.drawCircle(haken, 2, pen.stroke(const Color(0xFF3B3228), 1.4));
    }
    if (ecke) _tuermchen(pen, seite, v1, ht, wand, dach);
  }

  /// Wand mit Lisenen, Rundbogenfenstern und Friesen; bei [luken] sitzt um
  /// diese Stelle eine Reihe grüner Ladetore.
  void _mauer(Canvas c, double a, double b, double ht, double sockel, Color f, Rng rng, int stock, int felder, double? luken) {
    final r = Rect.fromLTRB(a, sockel, b, ht);
    c.drawRect(r, Paint()..shader = Gradient.linear(Offset(0, sockel), Offset(0, ht), [shade(f, -0.45), f, shade(f, 0.07)], const [0, 0.35, 1]));
    final fuge = Paint()
      ..color = withAlpha(shade(f, 0.5), 0.22)
      ..strokeWidth = 0.013;
    for (var z = 0.4; z < ht; z += 0.125) {
      c.drawLine(Offset(a, z), Offset(b, z), fuge);
      for (var i = 0; i < 3; i++) {
        c.drawRect(Rect.fromLTWH(a + rng.nextDouble() * (b - a - 0.3), z, 0.27, 0.125), Paint()..color = withAlpha(shade(f, rng.chance(0.5) ? 0.3 : -0.4), 0.38));
      }
    }
    // Sockel aus Granit, am Fleet mit Tang.
    c.drawRect(Rect.fromLTRB(a, sockel, b, 0.42), Paint()..color = _fern(const Color(0xFF5F5C57)));
    for (var z = sockel; z < 0.4; z += 0.2) {
      c.drawLine(Offset(a, z), Offset(b, z), Paint()..color = withAlpha(_schwarz, 0.35)..strokeWidth = 0.02);
      for (var u = a + (rng.nextDouble() * 0.5); u < b; u += 0.75) {
        c.drawLine(Offset(u, z), Offset(u, z + 0.2), Paint()..color = withAlpha(_schwarz, 0.3)..strokeWidth = 0.02);
      }
    }
    if (sockel < 0) {
      c
        ..drawRect(Rect.fromLTRB(a, sockel, b, sockel + 0.24), Paint()..color = const Color(0xC439492F))
        ..drawRect(Rect.fromLTRB(a, sockel - 1.6, b, sockel), Paint()..shader = Gradient.linear(Offset(0, sockel), Offset(0, sockel - 1.6), [withAlpha(mix(f, const Color(0xFF16262B), 0.45), 0.75), withAlpha(f, 0)]))
        ..drawLine(Offset(a, sockel), Offset(b, sockel), Paint()..color = const Color(0x70DCEBEA)..strokeWidth = 0.03);
    }
    if (felder > 0) {
      final feld = (b - a) / felder;
      for (var i = 0; i <= felder; i++) {
        final u = a + i * feld;
        if (luken != null && (u - luken).abs() < 0.45) continue;
        final s = Rect.fromLTRB(math.max(a, u - 0.09), 0.42, math.min(b, u + 0.09), ht - 0.3);
        c
          ..drawRect(s.shift(const Offset(0.04, 0)), Paint()..color = withAlpha(_schwarz, 0.25))
          ..drawRect(s, Paint()..color = shade(f, 0.1));
      }
      for (var s = 0; s < stock; s++) {
        final z = 0.72 + s * 0.88;
        for (var i = 0; i < felder; i++) {
          final u = a + feld * (i + 0.5);
          if (luken != null && (u - luken).abs() < 0.75) continue;
          _bogenfenster(c, u, z, math.min(0.56, feld * 0.58), 0.56, rng, f);
        }
      }
      if (luken != null) {
        for (var s = 0; s < stock; s++) {
          _ladetor(c, luken, 0.5 + s * 0.88, rng, f, erstes: s == 0);
        }
      }
    }
    // Glasierte Bänder und der Bogenfries unter der Traufe.
    for (final z in [1.42, ht - 0.3]) {
      c.drawRect(Rect.fromLTRB(a, z, b, z + 0.07), Paint()..color = withAlpha(const Color(0xFF3F6B5C), 0.85));
    }
    for (var u = a + 0.02; u < b - 0.1; u += 0.24) {
      c.drawArc(Rect.fromLTWH(u, ht - 0.24, 0.22, 0.26), math.pi, -math.pi, true, Paint()..color = shade(f, -0.35));
    }
    c.drawRect(Rect.fromLTRB(a, ht - 0.07, b, ht), Paint()..color = shade(f, 0.22));
  }

  static void _bogenfenster(Canvas c, double u, double z, double b, double h, Rng rng, Color wand) {
    Path form(double d) => Path()
      ..moveTo(u - b / 2 - d, z - d)
      ..lineTo(u - b / 2 - d, z + h * 0.72)
      ..quadraticBezierTo(u, z + h * 1.22 + d * 2, u + b / 2 + d, z + h * 0.72)
      ..lineTo(u + b / 2 + d, z - d)
      ..close();
    final licht = rng.chance(0.16);
    c.drawPath(form(0.05), Paint()..color = shade(wand, 0.26));
    final glas = licht ? [shade(_warm, -0.15), _hell] : const [Color(0xFF22303A), Color(0xFF6E8791)];
    c.drawPath(form(0), Paint()..shader = Gradient.linear(Offset(u, z), Offset(u, z + h), glas));
    final sprosse = Paint()
      ..color = const Color(0xFFD9D3C4)
      ..strokeWidth = 0.03;
    c
      ..drawLine(Offset(u, z), Offset(u, z + h * 0.95), sprosse)
      ..drawLine(Offset(u - b / 2, z + h * 0.34), Offset(u + b / 2, z + h * 0.34), sprosse)
      ..drawLine(Offset(u - b / 2, z + h * 0.68), Offset(u + b / 2, z + h * 0.68), sprosse)
      ..drawRect(Rect.fromLTRB(u - b / 2 - 0.08, z - 0.09, u + b / 2 + 0.08, z - 0.02), Paint()..color = const Color(0xFF9B968C));
  }

  static void _ladetor(Canvas c, double u, double z, Rng rng, Color wand, {required bool erstes}) {
    const b = 0.4, h = 0.66;
    final auf = !erstes && rng.chance(0.3);
    c.drawRect(Rect.fromLTRB(u - b - 0.07, z - 0.03, u + b + 0.07, z + h + 0.07), Paint()..color = shade(wand, 0.26));
    c.drawRect(Rect.fromLTRB(u - b, z, u + b, z + h), Paint()..color = const Color(0xFF12181A));
    if (auf) {
      // Offene Luke: Man sieht Säcke, die Torflügel stehen draußen.
      for (final (x, y) in const [(-0.2, 0.1), (0.05, 0.1), (0.24, 0.11), (-0.08, 0.27), (0.14, 0.28)]) {
        c.drawOval(Rect.fromCenter(center: Offset(u + x, z + y), width: 0.27, height: 0.19), Paint()..color = shade(const Color(0xFFA98B5A), (rng.nextDouble() - 0.6) * 0.3));
      }
    }
    for (final s in const [-1.0, 1.0]) {
      final tor = auf ? Rect.fromLTRB(u + s * (b + (s > 0 ? 0.02 : 0.24)), z, u + s * (b + (s > 0 ? 0.24 : 0.02)), z + h) : Rect.fromLTRB(s < 0 ? u - b : u + 0.012, z, s < 0 ? u - 0.012 : u + b, z + h);
      c.drawRect(tor, Paint()..color = shade(const Color(0xFF2F6152), auf ? -0.15 : 0));
      for (var x = tor.left + 0.09; x < tor.right; x += 0.09) {
        c.drawLine(Offset(x, z), Offset(x, z + h), Paint()..color = const Color(0x55000000)..strokeWidth = 0.012);
      }
      for (final y in const [0.13, 0.5]) {
        c.drawLine(Offset(tor.left, z + y), Offset(tor.right, z + y), Paint()..color = const Color(0xFF182B26)..strokeWidth = 0.035);
      }
    }
    if (!erstes) c.drawRect(Rect.fromLTRB(u - b - 0.1, z - 0.07, u + b + 0.1, z), Paint()..color = const Color(0xFF6F6A62));
  }

  /// Erker an der Ecke mit spitzem Kupferhelm.
  void _tuermchen(IsoPen pen, double u, double v, double ht, Color wand, Color dach) {
    pen.cylinder(u, v, 0.42, ht - 1.5, ht + 0.5, wand);
    pen.cylinder(u, v, 0.1, ht - 1.9, ht - 1.5, shade(wand, -0.2), rTop: 0.42);
    final c = pen.c;
    for (final s in const [-0.24, 0.0, 0.24]) {
      final o = pen.p(u, v, ht - 0.55).translate(s * 45, 9 - s.abs() * 14);
      c.drawRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: o, width: 5, height: 17), topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), pen.fill(const Color(0xFF24323B)));
    }
    final a = pen.p(u, v, ht + 0.48), spitze = pen.p(u, v, ht + 2.1);
    const b = 0.5 * IsoPen.rx, t = 0.5 * IsoPen.ry;
    c
      ..drawPath(
        Path()
          ..moveTo(a.dx - b, a.dy)
          ..quadraticBezierTo(a.dx - b * 0.4, a.dy - 12, spitze.dx, spitze.dy)
          ..quadraticBezierTo(a.dx + b * 0.4, a.dy - 12, a.dx + b, a.dy)
          ..arcToPoint(Offset(a.dx - b, a.dy), radius: const Radius.elliptical(b, t))
          ..close(),
        Paint()..shader = Gradient.linear(Offset(a.dx - b, 0), Offset(a.dx + b, 0), [shade(dach, -0.12), shade(dach, -0.02), shade(dach, 0.3), shade(dach, 0)], const [0, 0.4, 0.72, 1]),
      )
      ..drawLine(spitze, spitze.translate(0, -8), pen.stroke(const Color(0xFFD9B65C), 1.4))
      ..drawCircle(spitze.translate(0, -4), 1.8, pen.fill(const Color(0xFFE8C872)));
  }

  // --- Kran --------------------------------------------------------------------

  /// Portalkran über den Gleisen am Kai: vier Beine, das Haus mit der Kanzel
  /// und ein Ausleger aus Gitterwerk nach Osten. [last]: Ein Netz mit Kisten hängt am Haken.
  void kran(IsoPen pen, Rng rng, {required bool last}) {
    final c = pen.c;
    final stahl = _fern(last ? const Color(0xFF4C7F86) : const Color(0xFF7C8A5A), 0.1), dunkel = shade(stahl, -0.45), hell = shade(stahl, 0.3);
    const b = 3.0, l = 2.2, zp = 2.5;
    void rohr(Offset p, Offset q, double d) {
      c
        ..drawLine(p, q, pen.stroke(dunkel, d + 1.2))
        ..drawLine(p, q, pen.stroke(stahl, d))
        ..drawLine(p.translate(d * 0.22, -d * 0.12), q.translate(d * 0.22, -d * 0.12), pen.stroke(hell, d * 0.28));
    }

    weicherFleck(c, pen.p(b / 2, l / 2, 0), 96, 46, 0, _schwarz, 0.38);
    // Beine mit Fahrwerk, hinten zuerst.
    for (final (u, v) in const [(0.0, 0.0), (b, 0.0), (0.0, l), (b, l)]) {
      pen.box(u - 0.2, v - 0.34, u + 0.2, v + 0.34, 0, 0.3, const Color(0xFF3A4146));
      for (final s in const [-0.2, 0.2]) {
        c.drawCircle(pen.p(u + 0.2, v + s, 0.1), 3, pen.fill(const Color(0xFF15191B)));
      }
      rohr(pen.p(u, v, 0.3), pen.p(u + (b / 2 - u) * 0.28, v + (l / 2 - v) * 0.2, zp), 5.2);
      if (v == 0 && u == b) rohr(pen.p(0.1, 0, 1.1), pen.p(b - 0.1, 0, 1.1), 2.6);
      if (u == b && v == l) {
        rohr(pen.p(b - 0.08, 0.05, 1.1), pen.p(b - 0.08, l - 0.05, 1.1), 2.6);
        rohr(pen.p(b, 0.1, 0.4), pen.p(b - 0.3, l - 0.3, zp - 0.2), 1.6);
        rohr(pen.p(0.1, l, 1.1), pen.p(b - 0.1, l, 1.1), 2.6);
      }
    }
    pen.box(0.2, 0.05, b - 0.2, l - 0.05, zp, zp + 0.24, stahl, top: shade(stahl, 0.2));
    pen.cylinder(b / 2, l / 2, 0.62, zp + 0.24, zp + 0.5, const Color(0xFF3A4146));
    // Gegengewicht, Maschinenhaus, Kanzel.
    pen.box(0.1, 0.55, 0.75, 1.65, zp + 0.55, zp + 1.2, const Color(0xFF50565A));
    pen.box(0.6, 0.4, 2.3, 1.8, zp + 0.5, zp + 1.65, stahl, top: shade(stahl, 0.16), eastC: shade(stahl, 0.08), south: shade(stahl, -0.16));
    pen.onFront(1.8, () {
      for (var u = 0.8; u < 2.2; u += 0.16) {
        c.drawLine(Offset(u, zp + 0.55), Offset(u, zp + 1.6), Paint()..color = withAlpha(_schwarz, 0.2)..strokeWidth = 0.02);
      }
      c.drawRect(const Rect.fromLTRB(0.9, zp + 0.9, 1.4, zp + 1.3), Paint()..color = const Color(0xFF26343B));
    });
    pen.box(2.0, 1.1, 2.75, 2.0, zp + 0.7, zp + 1.5, shade(stahl, 0.35), top: shade(stahl, 0.1));
    for (final ost in const [false, true]) {
      void scheiben() => c
        ..drawRect(Rect.fromLTRB(ost ? 1.2 : 2.08, zp + 0.98, ost ? 1.9 : 2.67, zp + 1.4), Paint()..color = const Color(0xFF9DC0C8))
        ..drawRect(Rect.fromLTRB(ost ? 1.2 : 2.08, zp + 0.98, ost ? 1.5 : 2.3, zp + 1.4), Paint()..color = const Color(0xFFD6E8E8));
      ost ? pen.onSide(2.75, scheiben) : pen.onFront(2.0, scheiben);
    }
    // Ausleger: zwei Gurte je Seite, dazwischen Streben.
    final hoch = last ? 3.1 : 4.4, weit = last ? 6.4 : 4.6;
    Offset gurt(double t, double v, bool oben) => pen.p(2.2 + weit * t, 1.1 + v * (1 - t * 0.8), zp + 1.2 + hoch * t + (oben ? 0.52 * (1 - t) : 0));
    const n = 9;
    for (final v in const [-0.42, 0.42]) {
      for (var i = 0; i < n; i++) {
        final a = i / n, e = (i + 1) / n;
        c
          ..drawLine(gurt(a, v, i.isEven), gurt(e, v, i.isOdd), pen.stroke(dunkel, 1.3))
          ..drawLine(gurt(e, v, false), gurt(e, v, true), pen.stroke(dunkel, 1));
      }
      rohr(gurt(0, v, false), gurt(1, v, false), 2.4);
      rohr(gurt(0, v, true), gurt(1, v, true), 2);
    }
    final bock = pen.p(1.2, 1.1, zp + 3.0), kopf = gurt(1, 0, false);
    rohr(pen.p(0.8, 1.1, zp + 1.65), bock, 3);
    rohr(pen.p(1.9, 1.1, zp + 1.65), bock, 3);
    final seil = pen.stroke(const Color(0xFF2B3134), 1);
    c
      ..drawLine(bock, gurt(0.62, 0, true), seil)
      ..drawLine(bock, kopf, seil)
      ..drawCircle(kopf, 4, pen.fill(dunkel))
      ..drawCircle(kopf, 1.8, pen.fill(hell));
    final zug = last ? 128.0 : 84.0, haken = kopf.translate(0, zug);
    c
      ..drawLine(kopf.translate(-1.4, 3), haken.translate(-1, 0), seil)
      ..drawLine(kopf.translate(1.4, 3), haken.translate(1, 0), seil)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: haken, width: 7, height: 9), const Radius.circular(2)), pen.fill(const Color(0xFFD9A92C)));
    if (!last) {
      c.drawArc(Rect.fromCenter(center: haken.translate(0, 9), width: 7, height: 8), -1.2, 4.2, false, pen.stroke(const Color(0xFF20262A), 2));
      return;
    }
    // Netz mit Kisten.
    final o = haken.translate(0, 26);
    for (final (dx, dy, f) in const [(-8.0, 4.0, Color(0xFF8A6A42)), (7.0, 5.0, Color(0xFF9C7B4E)), (0.0, -3.0, Color(0xFFAC8A5A))]) {
      final q = Rect.fromCenter(center: o.translate(dx, dy), width: 15, height: 12);
      c
        ..drawRect(q, pen.fill(f))
        ..drawRect(q, pen.stroke(shade(f, -0.45), 1))
        ..drawLine(q.centerLeft, q.centerRight, pen.stroke(shade(f, -0.3), 0.8));
    }
    for (final dx in const [-17.0, -9.0, 0.0, 9.0, 17.0]) {
      c.drawPath(
        Path()
          ..moveTo(haken.dx, haken.dy + 5)
          ..quadraticBezierTo(o.dx + dx * 1.15, o.dy - 4, o.dx + dx * 0.35, o.dy + 14),
        pen.stroke(const Color(0xCC2E2A22), 0.9),
      );
    }
  }

  // --- Schiffe -----------------------------------------------------------------

  static const schiffLang = 17.0, schiffBreit = 4.2, _bord = 2.2;

  /// Frachter alter Bauart, der Bug zeigt nach vorn. [blende] nimmt ihm zum
  /// Heck hin die Deckkraft wie der Landschaft dahinter.
  void frachter(IsoPen pen, Rng rng) {
    final c = pen.c;
    List<Offset> umriss(double t) {
      final ein = 0.34 * (1 - t), bug = schiffLang - 1.7 * (1 - t), voll = 12.0 + 0.5 * t, b = schiffBreit / 2 - ein * 0.4;
      const m = schiffBreit / 2;
      return [
        for (var i = 0; i <= 10; i++) Offset(m - b * math.cos(i / 10 * math.pi), 1.5 + ein - 1.5 * math.sin(i / 10 * math.pi)),
        for (var i = 0; i <= 14; i++) Offset(m + b * (1 - math.pow(i / 14, 1.7)), voll + (bug - voll) * i / 14),
        for (var i = 13; i >= 0; i--) Offset(m - b * (1 - math.pow(i / 14, 1.7)), voll + (bug - voll) * i / 14),
      ];
    }

    Path weg(List<Offset> l, double z) => Path()..addPolygon([for (final o in l) pen.p(o.dx, o.dy, z)], true);
    final rumpf = _fern(const Color(0xFF263D55), 0.08), rot = _fern(const Color(0xFF8C3B2E), 0.08), weiss = _fern(const Color(0xFFEDE8DC), 0.05);
    // Spiegelbild und Schatten auf dem Wasser.
    for (var i = 16; i > 0; i--) {
      c.drawPath(weg(umriss(0), -i * 0.13), pen.fill(withAlpha(i < 5 ? const Color(0xFF3A2220) : const Color(0xFF14222E), 0.09)));
    }
    void band(double t0, double t1, Color f) => Hafen.bordwand(c, pen.p, umriss(t0), umriss(t1), _bord * t0, _bord * t1, f);
    band(0, 0.14, rot);
    for (var i = 0; i < 4; i++) {
      band(0.14 + i * 0.17, 0.14 + (i + 1) * 0.17, shade(rumpf, i * 0.05));
    }
    band(0.82, 0.87, _fern(const Color(0xFFD8A24A)));
    band(0.87, 1, weiss);
    c.drawPath(
      Path()..addPolygon([for (final o in umriss(0).sublist(9, 26)) pen.p(o.dx, o.dy, 0)], false),
      pen.stroke(const Color(0x9CDCEBEA), 1.6),
    );
    // Plattenstöße, Bullaugen und Rostfahnen auf der Ostseite.
    pen.onSide(schiffBreit - 0.02, () {
      final fuge = Paint()
        ..color = const Color(0x33000000)
        ..strokeWidth = 0.02;
      for (var v = 2.0; v < 12.4; v += 1.3) {
        c.drawLine(Offset(v, _bord * 0.15), Offset(v, _bord * 0.82), fuge);
      }
      for (final z in const [0.75, 1.3]) {
        c.drawLine(Offset(1.6, z), Offset(12.3, z), fuge);
      }
      for (var v = 2.2; v < 12; v += 0.86) {
        if ((v * 10).round() % 7 == 3) continue;
        c
          ..drawCircle(Offset(v, 1.52), 0.115, Paint()..color = const Color(0xFFB9A46E))
          ..drawCircle(Offset(v, 1.52), 0.08, Paint()..color = rng.chance(0.3) ? _hell : const Color(0xFF101A22));
      }
      for (var i = 0; i < 9; i++) {
        final v = 1.8 + rng.nextDouble() * 10.2, z = 0.9 + rng.nextDouble() * 0.8, l = 0.3 + rng.nextDouble() * 0.6;
        c.drawRect(Rect.fromLTRB(v, z - l, v + 0.05 + rng.nextDouble() * 0.06, z), Paint()..shader = Gradient.linear(Offset(v, z), Offset(v, z - l), const [Color(0x99A0583A), Color(0x00A0583A)]));
      }
    });
    // Anker an der Bugwand.
    final anker = pen.p(schiffBreit * 0.80, 14.9, 1.25);
    c
      ..drawCircle(anker.translate(0, -6), 2.4, pen.fill(const Color(0xFF10181E)))
      ..drawLine(anker.translate(0, -5), anker.translate(0, 6), pen.stroke(const Color(0xFF8B949A), 2))
      ..drawArc(Rect.fromCenter(center: anker.translate(0, 2), width: 12, height: 9), 0.2, 2.75, false, pen.stroke(const Color(0xFF8B949A), 2));

    // Deck hinter dem Schanzkleid.
    final reling = umriss(1);
    List<Offset> innen(double d) => [for (final o in reling) Offset(schiffBreit / 2 + (o.dx - schiffBreit / 2) * (1 - d / 2), 8 + (o.dy - 8) * (1 - d / 8))];
    c
      ..drawPath(weg(reling, _bord), pen.fill(shade(weiss, 0.1)))
      ..drawPath(weg(innen(0.14), _bord), pen.fill(const Color(0xFF39332F)));
    c.save();
    c.clipPath(weg(innen(0.14), _bord));
    c.drawPath(weg(innen(0.14), _bord - 0.16), pen.fill(_fern(const Color(0xFF8D5848))));
    c.restore();

    const zd = _bord - 0.12;
    _aufbau(pen, rng, zd, weiss);
    // Luken mit Planen; über der vorderen arbeitet der Kran.
    for (final (v0, v1, auf) in const [(6.9, 9.0, false), (10.4, 12.5, true)]) {
      pen.box(0.9, v0, schiffBreit - 0.9, v1, zd, zd + 0.34, _fern(const Color(0xFF6E7466)));
      if (auf) {
        pen.topRect(1.02, v0 + 0.12, schiffBreit - 1.02, v1 - 0.12, zd + 0.34, pen.fill(const Color(0xFF15191A)));
        for (var i = 0; i < 6; i++) {
          final u = 1.1 + (i % 3) * 0.66, v = v0 + 0.2 + (i ~/ 3) * 0.86;
          pen.topRect(u, v, u + 0.58, v + 0.74, zd + 0.3, pen.fill(shade(const Color(0xFF9C7B4E), (rng.nextDouble() - 0.5) * 0.3)));
        }
      } else {
        pen.topRect(0.94, v0 + 0.04, schiffBreit - 0.94, v1 - 0.04, zd + 0.34, pen.fill(_fern(const Color(0xFF8E947F))));
        for (var v = v0 + 0.4; v < v1; v += 0.42) {
          c.drawLine(pen.p(0.94, v, zd + 0.35), pen.p(schiffBreit - 0.94, v, zd + 0.35), pen.stroke(const Color(0x55000000), 1));
        }
      }
    }
    _ladebaum(pen, 9.7, zd, 4.0, const [(-1.2, -2.6), (1.3, -2.4), (-1.1, 2.5), (1.4, 2.7)]);
    _ladebaum(pen, 13.4, zd, 3.1, const [(-0.8, -2.2), (0.9, -2.3)]);
    // Ankerwinde und Bugflagge ohne Zeichen.
    pen.box(1.5, 14.1, 2.7, 14.6, zd, zd + 0.3, const Color(0xFF4B555B));
    final bugstock = pen.p(schiffBreit / 2, 16.3, _bord);
    c
      ..drawLine(bugstock, bugstock.translate(0, -30), pen.stroke(const Color(0xFFD9D4C6), 1.4))
      ..drawPath(Path()..addPolygon([bugstock.translate(0, -30), bugstock.translate(-15, -26), bugstock.translate(0, -21)], true), pen.fill(const Color(0xFFC24A3A)));
  }

  void _aufbau(IsoPen pen, Rng rng, double zd, Color weiss) {
    final c = pen.c;
    void stockwerk(double u0, double v0, double u1, double v1, double z0, double z1, {double scheibe = 0.2, double abstand = 0.42, bool band = false}) {
      pen.box(u0, v0, u1, v1, z0, z1, weiss, south: shade(weiss, -0.14), eastC: shade(weiss, -0.02), top: shade(weiss, -0.08));
      final z = z0 + (z1 - z0) * 0.42;
      final glas = Paint()..color = const Color(0xFF24353F);
      void reihe(double a, double b) {
        if (band) {
          c.drawRect(Rect.fromLTRB(a + 0.08, z, b - 0.08, z + (z1 - z0) * 0.4), glas);
          for (var x = a + 0.08 + abstand; x < b - 0.1; x += abstand) {
            c.drawLine(Offset(x, z), Offset(x, z + (z1 - z0) * 0.4), Paint()..color = weiss..strokeWidth = 0.05);
          }
          return;
        }
        for (var x = a + 0.22; x < b - 0.2; x += abstand) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, z, scheibe, (z1 - z0) * 0.32), const Radius.circular(0.05)), rng.chance(0.25) ? (Paint()..color = _hell) : glas);
        }
      }

      pen
        ..onFront(v1, () => reihe(u0, u1))
        ..onSide(u1, () => reihe(v0, v1));
    }

    stockwerk(0.35, 1.5, schiffBreit - 0.35, 5.9, zd, zd + 0.95);
    pen.box(0.15, 1.3, schiffBreit - 0.15, 6.1, zd + 0.95, zd + 1.02, shade(weiss, -0.05));
    stockwerk(0.7, 2.0, schiffBreit - 0.7, 5.5, zd + 1.02, zd + 1.85);
    pen.box(0.5, 1.8, schiffBreit - 0.5, 5.7, zd + 1.85, zd + 1.92, shade(weiss, -0.05));
    // Schornstein mit rotem Ring, davor die Brücke.
    pen.cylinder(schiffBreit / 2, 2.7, 0.55, zd + 1.92, zd + 3.55, _fern(const Color(0xFFE0B25C)), top: const Color(0xFF1B1F21));
    final ring = Path();
    final o = pen.p(schiffBreit / 2, 2.7, zd + 3.0), u = pen.p(schiffBreit / 2, 2.7, zd + 2.66);
    const bw = 0.555 * IsoPen.rx, bh = 0.555 * IsoPen.ry;
    ring
      ..moveTo(o.dx - bw, o.dy)
      ..arcToPoint(Offset(o.dx + bw, o.dy), radius: const Radius.elliptical(bw, bh), clockwise: false)
      ..lineTo(u.dx + bw, u.dy)
      ..arcToPoint(Offset(u.dx - bw, u.dy), radius: const Radius.elliptical(bw, bh))
      ..close();
    c.drawPath(ring, Paint()..shader = Gradient.linear(Offset(o.dx - bw, 0), Offset(o.dx + bw, 0), const [Color(0xFFA83C30), Color(0xFFC65244), Color(0xFF7C2A22)], const [0, 0.35, 1]));
    stockwerk(0.25, 4.0, schiffBreit - 0.25, 5.3, zd + 1.92, zd + 2.7, band: true, abstand: 0.4);
    pen.box(0.1, 3.85, schiffBreit - 0.1, 5.45, zd + 2.7, zd + 2.78, shade(weiss, 0.05));
    final mast = pen.p(schiffBreit / 2, 4.6, zd + 2.78);
    c
      ..drawLine(mast, mast.translate(0, -46), pen.stroke(const Color(0xFFD9D4C6), 2.4))
      ..drawLine(mast.translate(-13, -30), mast.translate(13, -30), pen.stroke(const Color(0xFFD9D4C6), 1.6))
      ..drawCircle(mast.translate(0, -46), 2.2, pen.fill(const Color(0xFFFFE9B8)));
    // Rettungsboot in den Davits an der Ostseite.
    final boot = pen.p(schiffBreit - 0.2, 3.2, zd + 1.3);
    c.save();
    c.translate(boot.dx, boot.dy);
    c.transform(IsoPen.ebene(Offset.zero, pen.p(0, 1, 0) - pen.p(0, 0, 0), const Offset(0, -Iso.unitZ)));
    final schale = Path()
      ..moveTo(-0.8, 0.18)
      ..quadraticBezierTo(-0.62, -0.2, -0.3, -0.22)
      ..lineTo(0.35, -0.22)
      ..quadraticBezierTo(0.7, -0.2, 0.86, 0.2)
      ..close();
    c
      ..drawPath(schale.shift(const Offset(0.06, -0.06)), Paint()..color = const Color(0x55000000))
      ..drawPath(schale, Paint()..color = const Color(0xFFE58A3C))
      ..drawRect(const Rect.fromLTRB(-0.78, 0.13, 0.84, 0.2), Paint()..color = const Color(0xFFF2EEE2));
    for (final x in const [-0.5, 0.55]) {
      c.drawPath(
        Path()
          ..moveTo(x, -0.3)
          ..lineTo(x, 0.42)
          ..quadraticBezierTo(x, 0.6, x + 0.16, 0.56),
        Paint()
          ..color = const Color(0xFFF2EEE2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.06,
      );
    }
    c.restore();
  }

  void _ladebaum(IsoPen pen, double v, double z0, double hoch, List<(double, double)> baeume) {
    final c = pen.c, gelb = _fern(const Color(0xFFD9B36A));
    final fuss = pen.p(schiffBreit / 2, v, z0), kopf = pen.p(schiffBreit / 2, v, z0 + hoch);
    pen.box(schiffBreit / 2 - 0.4, v - 0.26, schiffBreit / 2 + 0.4, v + 0.26, z0, z0 + 0.5, const Color(0xFFDAD5C8));
    void baum((double, double) b) {
      final e = pen.p(schiffBreit / 2 + b.$1, v + b.$2, z0 + hoch * 0.78), a = pen.p(schiffBreit / 2 + b.$1 * 0.2, v + b.$2 * 0.1, z0 + 0.6);
      c
        ..drawLine(a, e, pen.stroke(shade(gelb, -0.45), 3.2))
        ..drawLine(a, e, pen.stroke(gelb, 2))
        ..drawLine(e, kopf, pen.stroke(const Color(0xAA20262A), 0.9));
    }

    for (final b in baeume.where((b) => b.$2 < 0)) {
      baum(b);
    }
    c
      ..drawLine(fuss, kopf, pen.stroke(shade(gelb, -0.5), 6))
      ..drawLine(fuss, kopf, pen.stroke(gelb, 4.4))
      ..drawLine(fuss.translate(1, 0), kopf.translate(1, 0), pen.stroke(shade(gelb, 0.4), 1.2))
      ..drawLine(pen.p(schiffBreit / 2 - 0.8, v, z0 + hoch * 0.92), pen.p(schiffBreit / 2 + 0.8, v, z0 + hoch * 0.92), pen.stroke(gelb, 2.6));
    for (final b in baeume.where((b) => b.$2 >= 0)) {
      baum(b);
    }
  }

  /// Flacher Lastkahn mit Säcken und Fässern, längs zur Kaimauer.
  void schute(IsoPen pen, Rng rng) {
    final c = pen.c;
    const lang = 5.6, b = 1.7;
    List<Offset> umriss(double t) => [
          Offset(0.25 - 0.25 * t, b * 0.2),
          const Offset(0.6, 0),
          const Offset(lang - 0.7, 0),
          Offset(lang - 0.25 + 0.25 * t, b * 0.24),
          Offset(lang - 0.25 + 0.25 * t, b * 0.76),
          const Offset(lang - 0.7, b),
          const Offset(0.6, b),
          Offset(0.25 - 0.25 * t, b * 0.8),
        ];
    Path weg(double t, double z) => Path()..addPolygon([for (final o in umriss(t)) pen.p(o.dx, o.dy, z)], true);
    for (var i = 5; i > 0; i--) {
      c.drawPath(weg(0, -i * 0.1), pen.fill(const Color(0x240A1417)));
    }
    Hafen.bordwand(c, pen.p, umriss(0), umriss(0.4), 0, 0.14, const Color(0xFF6A3A2C));
    Hafen.bordwand(c, pen.p, umriss(0.4), umriss(1), 0.14, 0.38, const Color(0xFF3B4C46));
    c
      ..drawPath(weg(1, 0.38), pen.fill(const Color(0xFF6E6A5E)))
      ..drawPath(weg(1, 0.38), pen.stroke(const Color(0xFF9FA79A), 1.6));
    pen.topRect(0.8, 0.22, lang - 0.9, b - 0.2, 0.38, pen.fill(const Color(0xFF1B1D1A)));
    for (var i = 0; i < 26; i++) {
      final u = 1.0 + (i % 9) * 0.42 + rng.nextDouble() * 0.06, v = 0.42 + (i ~/ 9) * 0.42, z = 0.3 + (i % 9 > 1 && i % 9 < 7 ? 0.1 : 0);
      final o = pen.p(u, v, z);
      final f = shade(const Color(0xFFB08F5C), (rng.nextDouble() - 0.5) * 0.24);
      c
        ..drawOval(Rect.fromCenter(center: o.translate(0.6, 1), width: 21, height: 11.5), pen.fill(shade(f, -0.5)))
        ..drawOval(Rect.fromCenter(center: o, width: 20, height: 10.4), pen.fill(f))
        ..drawLine(o.translate(-5, -1.5), o.translate(4, -2.4), pen.stroke(shade(f, 0.3), 1));
    }
  }

  /// Hafenschlepper auf Fahrt nach Osten: kurzer Rumpf, hoher Bug, Heckwelle.
  void schlepper(IsoPen pen, Rng rng) {
    final c = pen.c;
    const lang = 4.4, b = 1.7;
    List<Offset> umriss(double t) => [
          Offset(0.16 * (1 - t), b * 0.22),
          Offset(0.5, 0.1 * (1 - t)),
          Offset(lang - 1.5, 0.1 * (1 - t)),
          for (var i = 1; i <= 8; i++) Offset(lang - 1.5 + (1.5 - 0.35 * (1 - t)) * i / 8, b / 2 - (b / 2 - 0.1 * (1 - t)) * (1 - math.pow(i / 8, 1.9))),
          for (var i = 7; i >= 1; i--) Offset(lang - 1.5 + (1.5 - 0.35 * (1 - t)) * i / 8, b / 2 + (b / 2 - 0.1 * (1 - t)) * (1 - math.pow(i / 8, 1.9))),
          Offset(lang - 1.5, b - 0.1 * (1 - t)),
          Offset(0.5, b - 0.1 * (1 - t)),
          Offset(0.16 * (1 - t), b * 0.78),
        ];
    Path weg(double t, double z) => Path()..addPolygon([for (final o in umriss(t)) pen.p(o.dx, o.dy, z)], true);
    for (final s in const [-1.0, 1.0]) {
      for (var i = 0; i < 7; i++) {
        final u = 0.2 - i * 0.55, v = b / 2 + s * (0.5 + i * 0.3);
        weicherFleck(c, pen.p(u, v, 0), 13 - i * 0.9, 3.6, 0.35 * -s + 0.1, const Color(0xFFE6F0EF), 0.5 - i * 0.06);
      }
    }
    for (var i = 6; i > 0; i--) {
      c.drawPath(weg(0, -i * 0.1), pen.fill(const Color(0x220A1417)));
    }
    Hafen.bordwand(c, pen.p, umriss(0), umriss(0.3), 0, 0.16, const Color(0xFF8C3B2E));
    Hafen.bordwand(c, pen.p, umriss(0.3), umriss(0.85), 0.16, 0.5, const Color(0xFF22333C));
    Hafen.bordwand(c, pen.p, umriss(0.85), umriss(1), 0.5, 0.6, const Color(0xFFEDE8DC));
    c.drawPath(weg(1, 0.6), pen.fill(const Color(0xFFEDE8DC)));
    c.save();
    c.translate(0, 2.4);
    c.drawPath(weg(0.92, 0.6), pen.fill(const Color(0xFF7F4A3A)));
    c.restore();
    pen.box(1.3, 0.35, 2.9, b - 0.35, 0.55, 0.98, const Color(0xFFEDE8DC));
    pen.cylinder(1.65, b / 2, 0.2, 0.98, 1.6, const Color(0xFFD98A34), top: const Color(0xFF1B1F21));
    pen.box(2.05, 0.42, 2.8, b - 0.42, 0.98, 1.42, const Color(0xFFF4F0E6));
    pen
      ..onFront(b - 0.42, () => c.drawRect(const Rect.fromLTRB(2.12, 1.12, 2.73, 1.34), Paint()..color = const Color(0xFF24353F)))
      ..onSide(2.8, () => c.drawRect(const Rect.fromLTRB(0.5, 1.12, b - 0.5, 1.34), Paint()..color = const Color(0xFF3E5866)));
    pen.box(1.98, 0.35, 2.87, b - 0.35, 1.42, 1.48, const Color(0xFFC24A3A));
    // Reifen am Bug.
    for (final (u, v) in const [(1.0, b), (1.9, b), (2.8, b), (3.5, b * 0.86)]) {
      final o = pen.p(u, v, 0.36);
      c
        ..drawOval(Rect.fromCenter(center: o, width: 8, height: 10), pen.fill(const Color(0xFF121517)))
        ..drawOval(Rect.fromCenter(center: o, width: 3.4, height: 4.6), pen.fill(const Color(0xFF39444A)));
    }
  }

  /// Dalben: drei Pfähle, oben mit einem Band zusammengehalten. Auf manchem sitzt eine Möwe.
  void dalben(IsoPen pen, Rng rng) {
    final c = pen.c;
    const holz = Color(0xFF4E3F33);
    for (final (i, (u, v)) in const [(0.42, 0.3), (0.28, 0.66), (0.7, 0.62)].indexed) {
      final a = pen.p(u, v, 0), b = pen.p(0.48 + (u - 0.48) * 0.5, 0.52 + (v - 0.52) * 0.5, 1.05 + i * 0.06);
      c
        ..drawLine(a.translate(0, 3), a.translate(0, 15), pen.stroke(const Color(0x380A1417), 7))
        ..drawOval(Rect.fromCenter(center: a, width: 13, height: 6), pen.stroke(const Color(0x88DCEBEA), 1))
        ..drawLine(a, b, pen.stroke(shade(holz, -0.45), 7.4))
        ..drawLine(a, b, pen.stroke(holz, 5.6))
        ..drawLine(a.translate(1.4, 0), b.translate(1.4, 0), pen.stroke(shade(holz, 0.22), 1.6))
        ..drawLine(a, Offset.lerp(a, b, 0.24)!, pen.stroke(const Color(0xCC39492F), 5.8))
        ..drawOval(Rect.fromCenter(center: b, width: 6.4, height: 3.6), pen.fill(shade(holz, 0.32)));
    }
    c.drawLine(pen.p(0.3, 0.62, 0.84), pen.p(0.68, 0.6, 0.86), pen.stroke(const Color(0xFF20262A), 3));
    if (rng.chance(0.55)) moeweSitzt(pen, 0.42, 0.55, 1.2, nachRechts: rng.chance(0.5));
  }

  /// Rote oder grüne Tonne, leicht geneigt.
  void boje(IsoPen pen, Rng rng) {
    final c = pen.c, o = pen.p(0.5, 0.5, 0);
    final f = rng.chance(0.5) ? const Color(0xFFC2402F) : const Color(0xFF2E7D55);
    c
      ..drawOval(Rect.fromCenter(center: o.translate(2, 6), width: 24, height: 9), pen.fill(const Color(0x550A1417)))
      ..drawOval(Rect.fromCenter(center: o, width: 26, height: 11), pen.stroke(const Color(0x88DCEBEA), 1.1));
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(0.12);
    c
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-9, -12, 9, 3), const Radius.circular(5)), Paint()..shader = Gradient.linear(const Offset(-9, 0), const Offset(9, 0), [shade(f, -0.1), shade(f, 0.25), shade(f, -0.4)], const [0, 0.55, 1]))
      ..drawPath(Path()..addPolygon(const [Offset(-6, -12), Offset(-2.4, -28), Offset(2.4, -28), Offset(6, -12)], true), pen.fill(shade(f, -0.12)))
      ..drawRect(const Rect.fromLTRB(-9, -7, 9, -4), pen.fill(const Color(0xDDEFEADC)))
      ..drawCircle(const Offset(0, -30.5), 3, pen.fill(const Color(0xFFFFE7B0)));
    c.restore();
  }

  void moeweSitzt(IsoPen pen, double u, double v, double z, {required bool nachRechts}) {
    final c = pen.c, o = pen.p(u, v, z), s = nachRechts ? 1.0 : -1.0;
    c
      ..drawLine(o, o.translate(0, -3), pen.stroke(const Color(0xFFE0A03C), 1))
      ..drawOval(Rect.fromCenter(center: o.translate(-1.0 * s, -5.6), width: 11, height: 6), pen.fill(const Color(0xFFF2F3F1)))
      ..drawPath(Path()..addPolygon([o.translate(2.4 * s, -7.6), o.translate(-8.6 * s, -5.2), o.translate(-3.0 * s, -3.8)], true), pen.fill(const Color(0xFFA4AEB4)))
      ..drawCircle(o.translate(4.4 * s, -9.4), 2.7, pen.fill(_weiss))
      ..drawLine(o.translate(6.8 * s, -9.2), o.translate(9.2 * s, -8.6), pen.stroke(const Color(0xFFE9B44C), 1.4))
      ..drawCircle(o.translate(5.2 * s, -9.9), 0.6, pen.fill(const Color(0xFF14181A)));
  }

  // --- Ladung auf dem Kai ---------------------------------------------------------

  void ladung(IsoPen pen, Rng rng) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.55, 0.6, 0), 34, 16, 0, _schwarz, 0.4);
    switch (rng.nextInt(4)) {
      case 0:
        // Kisten, zwei unten und eine oben.
        for (final (u, v, z, g, f) in const [(0.0, 0.1, 0.0, 0.52, Color(0xFF94744A)), (0.5, 0.36, 0.0, 0.56, Color(0xFF85683F)), (0.2, 0.2, 0.52, 0.42, Color(0xFFA38255))]) {
          pen.box(u, v, u + g, v + g, z, z + g * 0.96, f);
          pen.onFront(v + g, () {
            final p = Paint()
              ..color = shade(f, -0.4)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.035;
            c
              ..drawRect(Rect.fromLTRB(u + 0.03, z + 0.03, u + g - 0.03, z + g * 0.93), p)
              ..drawLine(Offset(u + 0.03, z + 0.03), Offset(u + g - 0.03, z + g * 0.93), p);
          });
        }
      case 1:
        for (final (u, v, z) in const [(0.28, 0.25, 0.0), (0.74, 0.32, 0.0), (0.5, 0.72, 0.0)]) {
          final f = rng.chance(0.5) ? const Color(0xFF3F6B78) : const Color(0xFF8C6A42);
          pen.cylinder(u, v, 0.23, z, z + 0.62, f);
          for (final h in const [0.14, 0.46]) {
            final o = pen.p(u, v, z + h);
            c.drawArc(Rect.fromCenter(center: o, width: 0.47 * IsoPen.rx, height: 0.47 * IsoPen.ry), 0, math.pi, false, pen.stroke(shade(f, -0.5), 1.6));
          }
        }
      case 2:
        for (var z = 0; z < 3; z++) {
          for (var i = 0; i < 6 - z * 2; i++) {
            final o = pen.p(0.18 + (i % 3) * 0.32 + z * 0.12, 0.3 + (i ~/ 3) * 0.4, 0.1 + z * 0.19);
            final f = shade(const Color(0xFFB6976A), (rng.nextDouble() - 0.5) * 0.24);
            c
              ..drawOval(Rect.fromCenter(center: o.translate(0.6, 1.2), width: 22, height: 13), pen.fill(shade(f, -0.5)))
              ..drawOval(Rect.fromCenter(center: o, width: 21, height: 11.6), pen.fill(f))
              ..drawLine(o.translate(-5, -2.4), o.translate(5, -2.8), pen.stroke(shade(f, 0.28), 1));
          }
        }
      default:
        // Kabeltrommel, auf die Seite gelegt.
        pen.cylinder(0.5, 0.5, 0.46, 0, 0.09, const Color(0xFF94744A));
        pen.cylinder(0.5, 0.5, 0.32, 0.09, 0.5, const Color(0xFF39444A));
        for (var z = 0.14; z < 0.5; z += 0.07) {
          c.drawArc(Rect.fromCenter(center: pen.p(0.5, 0.5, z), width: 0.64 * IsoPen.rx, height: 0.64 * IsoPen.ry), 0, math.pi, false, pen.stroke(const Color(0xFF66737A), 1));
        }
        pen.cylinder(0.5, 0.5, 0.46, 0.5, 0.59, const Color(0xFFA38255));
        pen.oval(0.5, 0.5, 0.6, 0.09, pen.fill(const Color(0xFF241C14)));
    }
  }

  /// Poller aus Gusseisen; ein Tau führt ein Stück über die Kante.
  void poller(IsoPen pen, Rng rng, {required bool ost}) {
    final c = pen.c;
    pen.oval(0.55, 0.58, 0, 0.26, pen.fill(const Color(0x66000000)));
    pen.cylinder(0.5, 0.5, 0.17, 0, 0.3, const Color(0xFF2B3237));
    pen.cylinder(0.5, 0.5, 0.17, 0.3, 0.38, const Color(0xFF39434A), rTop: 0.24);
    pen.oval(0.5, 0.5, 0.42, 0.22, pen.fill(const Color(0xFFC9A23C)));
    for (var i = 0; i < 3; i++) {
      c.drawArc(Rect.fromCenter(center: pen.p(0.5, 0.5, 0.1 + i * 0.07), width: 0.42 * IsoPen.rx, height: 0.42 * IsoPen.ry), -0.2, math.pi + 0.4, false, pen.stroke(i.isOdd ? const Color(0xFFD6BE8C) : const Color(0xFFB99B66), 2.4));
    }
    if (rng.chance(0.4)) moeweSitzt(pen, 0.5, 0.5, 0.44, nachRechts: !ost);
  }
}
