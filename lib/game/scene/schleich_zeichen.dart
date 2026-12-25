import 'dart:math' as math;
import 'dart:ui';

import '../iso_math.dart';
import '../schleichen.dart';
import 'markers.dart' show TextCache;
import 'palette.dart';

/// Was man beim Lauschen und Folgen sehen muss: die Blickfelder am Boden, wie
/// weit die Stimmen tragen, die Spur der verfolgten Person und über den Köpfen,
/// wer sich gleich umdreht und wer Verdacht schöpft.
abstract final class SchleichZeichen {
  static const _ruhig = Color(0xFFF2C25B);
  static const _alarm = Color(0xFFFF5A48);
  static const _stimme = Color(0xFF9FD4F2);
  static const _tinte = Color(0xFF17121C);
  static const _hell = Color(0xFFFFF3D6);

  static const _strahlen = 26;

  /// Am Boden, über der Dunkelheit. [sicht] sagt, wie frei eine Stelle zu
  /// sehen ist (Nebel des Krieges).
  static void boden(Canvas c, Schleichen s, double t, {required double Function(double x, double y) sicht, bool ruhig = false}) {
    if (s.ende != null) return;
    c.save();
    Iso.applyGround(c);
    switch (s) {
      case Belauschen():
        _stimmen(c, s, t, ruhig: ruhig);
      case Verfolgen():
        _spur(c, s);
      case Nachtwache():
        _wellen(c, s, sicht);
      case Beschattung():
        _strasse(c, s, t, ruhig: ruhig);
    }
    for (final f in s.figuren) {
      if (f is Waechter && !f.wach) continue;
      final k = sicht(f.x, f.y) * (s is Beschattung ? s.sicht * 0.75 : 1);
      if (k < 0.05) continue;
      if (f.unruhe > 0) _blickfeld(c, s, f, f.gleich, k * 0.55 * f.unruhe, _ruhig, nurRand: true);
      _blickfeld(c, s, f, f.blick, k, Color.lerp(_ruhig, _alarm, f is Waechter && f.tun == WachTun.jagt ? 1 : (f.sieht > 0 ? 0.5 + 0.5 * s.argwohn : 0))!);
    }
    c.restore();
    if (s is Nachtwache) _muenzen(c, s);
  }

  static void _blickfeld(Canvas c, Schleichen s, SchleichFigur f, double blick, double deckung, Color farbe, {bool nurRand = false}) {
    final p = Path()..moveTo(f.x, f.y);
    var weit = 0.5;
    for (var i = 0; i <= _strahlen; i++) {
      final w = blick + s.oeffnung * (i / _strahlen - 0.5), d = s.blickweite(f, w);
      weit = math.max(weit, d);
      p.lineTo(f.x + math.cos(w) * d, f.y + math.sin(w) * d);
    }
    p.close();
    if (!nurRand) {
      // Wer vom Betrachter wegsieht, steht im Bild mitten in seinem eigenen Blickfeld: Dort bleibt
      // es dunkler, sonst brennen Mantel und Haare aus.
      final weg = math.max(0.0, -(math.cos(blick) + math.sin(blick)) / math.sqrt2);
      double hell(double k) => k < 0.55 ? 0.36 - 0.16 * k / 0.55 : 0.2 - 0.15 * (k - 0.55) / 0.45;
      // Bis zum Scheitel sind es im Bild drei Kacheln.
      final scheitel = math.min(0.5, 3 / weit), frei = math.min(0.8, 4.2 / weit);
      double nah(double k) => hell(k) + (0.06 - hell(k)) * weg;
      c.drawPath(
        p,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.radial(
            Offset(f.x, f.y),
            weit,
            [for (final k in [nah(0), nah(scheitel), hell(frei), hell(1)]) withAlpha(farbe, k * deckung)],
            [0, scheitel, frei, 1],
          ),
      );
    }
    c.drawPath(
      p,
      Paint()
        ..color = withAlpha(farbe, (nurRand ? 0.7 : 0.4) * deckung)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.035
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Schallringe um die sprechende Person und eine Punktlinie, ab der man
  /// etwas versteht.
  static void _stimmen(Canvas c, Belauschen s, double t, {required bool ruhig}) {
    final feld = s.hoerfeld;
    final da = s.nahGenug;
    final form = Path()..addPolygon([for (final (x, y) in feld) Offset(x, y)], true);
    if (da) c.drawPath(form, Paint()..blendMode = BlendMode.plus..color = withAlpha(_stimme, 0.05));
    c.drawPoints(PointMode.points, [for (final (x, y) in feld) Offset(x, y)], Paint()
      ..color = withAlpha(_stimme, da ? 0.85 : 0.5)
      ..strokeWidth = 0.075
      ..strokeCap = StrokeCap.round);
    if (s.saetze.isEmpty) return;
    final spricht = s.figuren.where((f) => f.id == s.saetze[s.satz].person).firstOrNull;
    final m = spricht == null ? Offset(s.mitte.$1, s.mitte.$2) : Offset(spricht.x, spricht.y);
    c.save();
    c.clipPath(form);
    for (var i = 0; i < 3; i++) {
      final k = ruhig ? (i + 1) / 3.5 : (t * 0.45 + i / 3) % 1;
      c.drawCircle(m, 0.3 + k * s.hoerweite, Paint()
        ..color = withAlpha(_stimme, (da ? 0.5 : 0.26) * (1 - k))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05);
    }
    c.restore();
  }

  /// Schuhabdrücke der verfolgten Person, die neuesten am hellsten.
  static void _spur(Canvas c, Verfolgen s) => _abdruecke(c, s.spuren, Color.lerp(_stimme, _alarm, s.kalt * 0.6)!);

  /// Am Tag bleiben auf dem Pflaster keine Spuren. Nur wer nachfragt, bekommt
  /// gezeigt, wo sie entlangging; sonst bleibt die Stelle, an der man sie
  /// zuletzt gesehen hat.
  static void _strasse(Canvas c, Beschattung s, double t, {required bool ruhig}) {
    if (s.spurZeit > 0) _abdruecke(c, s.spuren, withAlpha(_stimme, (s.spurZeit / 2).clamp(0.0, 1.0)));
    if (s.zuletzt case (final x, final y) when !s.imBlick) {
      final k = ((s.kalt - 0.04) * 8).clamp(0.0, 1.0), farbe = Color.lerp(_ruhig, _alarm, s.kalt)!;
      final puls = ruhig ? 0.0 : math.sin(t * 4) * 0.05;
      final p = Paint()
        ..color = withAlpha(farbe, 0.85 * k)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.07
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 8; i++) {
        c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: 0.62 + puls), i * math.pi / 4 + t * (ruhig ? 0 : 0.4), 0.42, false, p);
      }
      c.drawCircle(Offset(x, y), 0.09, Paint()..color = withAlpha(farbe, 0.85 * k));
    }
  }

  static void _abdruecke(Canvas c, List<(double, double)> a, Color farbe) {
    for (var i = 1; i < a.length; i++) {
      final (x, y) = a[i];
      final (vx, vy) = a[i - 1];
      final k = 1 - (a.length - i) / 41;
      final w = math.atan2(y - vy, x - vx), seite = i.isEven ? 0.09 : -0.09;
      c.save();
      c.translate(x, y);
      c.rotate(w);
      final p = Paint()..color = withAlpha(farbe, (0.15 + 0.6 * math.max(0, k) * k) * farbe.a);
      c.drawOval(Rect.fromCenter(center: Offset(0.05, seite), width: 0.2, height: 0.095), p);
      c.drawOval(Rect.fromCenter(center: Offset(-0.1, seite), width: 0.09, height: 0.075), p);
      c.restore();
    }
  }

  /// Schritte und andere Geräusche laufen als Ringe über den Boden. Die eigenen
  /// sind blau, damit man sieht, wie laut man ist.
  static void _wellen(Canvas c, Nachtwache s, double Function(double x, double y) sicht) {
    for (final w in s.wellen) {
      final k = w.alter / Schallwelle.dauer, frei = w.eigen || w.fern ? 1.0 : math.max(0.35, sicht(w.x, w.y));
      final farbe = w.eigen ? _stimme : _hell;
      for (var i = 0; i < 2; i++) {
        final r = w.weite * (1 - math.pow(1 - math.max(0, k - i * 0.16), 2.4)).toDouble();
        if (r <= 0.05) continue;
        c.drawCircle(
          Offset(w.x, w.y),
          r,
          Paint()
            ..color = withAlpha(farbe, (w.eigen ? 0.42 : w.fern ? 0.5 : 0.6) * frei * (1 - k) * (i == 0 ? 1 : 0.5))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.07,
        );
      }
    }
  }

  /// Die Münze in der Luft, im Bogen.
  static void _muenzen(Canvas c, Nachtwache s) {
    for (final w in s.wuerfe) {
      final k = (w.alter / w.dauer).clamp(0.0, 1.0);
      final o = Iso.toScreen(w.vonX + (w.x - w.vonX) * k, w.vonY + (w.y - w.vonY) * k).translate(0, -34 * (1 - k) - math.sin(k * math.pi) * 46);
      c.drawCircle(o, 7, Paint()..color = withAlpha(_ruhig, 0.22));
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(1, 0.35 + 0.65 * math.cos(k * 19).abs());
      c.drawCircle(Offset.zero, 3.6, Paint()..color = _ruhig);
      c.drawCircle(Offset.zero, 3.6, Paint()..color = _hell..style = PaintingStyle.stroke..strokeWidth = 1);
      c.restore();
    }
  }

  // --- über den Köpfen -----------------------------------------------------------

  /// Zeichen über [f]; [o] liegt knapp über dem Kopf.
  static void kopf(Canvas c, Offset o, Schleichen s, SchleichFigur f, double t, {double massstab = 1, bool ruhig = false}) {
    if (f is Waechter) return _wachkopf(c, o, f, t, massstab, ruhig, gefasst: s.ende == SchleichEnde.entdeckt && identical(f, s.misstrauisch));
    final entdeckt = s.ende == SchleichEnde.entdeckt && identical(f, s.misstrauisch);
    final auge = s.ende == null && identical(f, s.misstrauisch) && s.argwohn > 0.01;
    if (!entdeckt && !auge && f.unruhe <= 0) return;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(massstab);
    if (entdeckt) {
      final huepf = ruhig ? 0.0 : math.sin(t * 9).abs() * 3;
      _scheibe(c, Offset(0, -12 - huepf), 11, _alarm);
      _ausruf(c, Offset(0, -12 - huepf), _hell);
    } else if (auge) {
      const m = Offset(0, -12);
      _scheibe(c, m, 11, withAlpha(_hell, 0.35));
      c.drawArc(Rect.fromCircle(center: m, radius: 11), -math.pi / 2, math.pi * 2 * s.argwohn, false, Paint()
        ..color = Color.lerp(_ruhig, _alarm, s.argwohn)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round);
      _auge(c, m, f.sieht > 0 ? 1 : 0.35, f.sieht > 0 ? _alarm : _hell);
    } else {
      final auf = math.min(1.0, f.unruhe * 5);
      c.scale(auf);
      final wackel = ruhig ? 0.0 : math.sin(t * 16) * 0.09;
      c.translate(0, -12);
      c.rotate(wackel);
      _scheibe(c, Offset.zero, 10, _ruhig);
      _frage(c, Offset.zero, _hell);
    }
    c.restore();
  }

  /// Was jemand sagt, auf einem Zettel über dem Zeichen am Kopf ([o]).
  /// [gehoert]: Man sieht ihn nicht, man hört ihn nur durch die Wand. Der
  /// Zettel bleibt in [platz], auch wenn der Kopf am Bildrand ist.
  static void satz(Canvas c, Offset o, String satz, TextCache text, {double massstab = 1, bool gehoert = false, Rect? platz}) {
    final zeilen = [''];
    for (final wort in satz.split(' ')) {
      if (zeilen.last.isNotEmpty && zeilen.last.length + wort.length > 27) zeilen.add('');
      zeilen.last += zeilen.last.isEmpty ? wort : ' $wort';
    }
    final teile = [for (final z in zeilen) text.get(z, 12, gehoert ? _hell : _tinte, weight: FontWeight.w600)];
    final breite = teile.fold(0.0, (b, p) => math.max(b, p.width)) + 18, hoehe = teile.fold(0.0, (h, p) => h + p.height) + 12;
    var wo = Rect.fromLTWH(-breite / 2, -32 - hoehe, breite, hoehe);
    final unverrueckt = wo;
    if (platz != null) {
      final p = Rect.fromLTRB((platz.left - o.dx) / massstab, (platz.top - o.dy) / massstab, (platz.right - o.dx) / massstab, (platz.bottom - o.dy) / massstab);
      // Nur an den Rand schieben, wer noch im Bild steht.
      if (!p.inflate(40).contains(Offset.zero)) return;
      wo = wo.translate(math.max(0, p.left - wo.left) + math.min(0, p.right - wo.right), math.max(0, p.top - wo.top));
    }
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(massstab);
    final r = RRect.fromRectAndRadius(wo, const Radius.circular(3));
    if (gehoert) {
      c.drawRRect(r, Paint()..color = withAlpha(_tinte, 0.72));
      c.drawRRect(r, Paint()
        ..color = withAlpha(_stimme, 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2);
    } else {
      final papier = Paint()..color = _hell;
      c.drawRRect(r.shift(const Offset(0, 2)), Paint()..color = withAlpha(_tinte, 0.45));
      c.drawRRect(r, papier);
      if (wo.top == unverrueckt.top) {
        final x = 0.0.clamp(r.left + 9, r.right - 9);
        c.drawPath(
          Path()
            ..moveTo(x - 6, r.bottom - 0.5)
            ..lineTo(x + 6, r.bottom - 0.5)
            ..lineTo(x, r.bottom + 7)
            ..close(),
          papier,
        );
      }
    }
    var y = r.top + 6;
    for (final p in teile) {
      p.paint(c, Offset(wo.center.dx - p.width / 2, y));
      y += p.height;
    }
    c.restore();
  }

  /// Schläft, wundert sich, sucht oder rennt: ein Zeichen für jedes.
  static void _wachkopf(Canvas c, Offset o, Waechter w, double t, double massstab, bool ruhig, {required bool gefasst}) {
    final jagt = gefasst || w.tun == WachTun.jagt;
    if (w.tun == WachTun.runde && w.argwohn < 0.02) return;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(massstab);
    if (w.tun == WachTun.schlaeft) {
      _traum(c, t, ruhig);
    } else if (jagt) {
      final huepf = ruhig ? 0.0 : math.sin(t * 9).abs() * 3;
      _scheibe(c, Offset(0, -12 - huepf), 11, _alarm);
      _ausruf(c, Offset(0, -12 - huepf), _hell);
    } else {
      const m = Offset(0, -12);
      final farbe = Color.lerp(_ruhig, _alarm, w.argwohn)!;
      _scheibe(c, m, 11, withAlpha(_hell, 0.35));
      if (w.argwohn > 0.01) {
        c.drawArc(
          Rect.fromCircle(center: m, radius: 11),
          -math.pi / 2,
          math.pi * 2 * w.argwohn,
          false,
          Paint()
            ..color = farbe
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
      if (w.sieht > 0) {
        _auge(c, m, 1, _alarm);
      } else {
        c.translate(0, -12);
        c.rotate(ruhig ? 0 : math.sin(t * (w.tun == WachTun.horcht ? 16 : 5)) * 0.09);
        _frage(c, Offset.zero, w.tun == WachTun.runde ? withAlpha(_hell, 0.6) : _hell);
      }
    }
    c.restore();
  }

  /// Drei Z, die über dem Kopf eines Schlafenden aufsteigen.
  static void _traum(Canvas c, double t, bool ruhig) {
    for (var i = 0; i < 3; i++) {
      final k = ruhig ? (i + 0.5) / 3 : (t * 0.32 + i / 3) % 1;
      _schlaf(c, Offset(4 + k * 13 + math.sin(k * 6) * 2, 4 - k * 27), 2.6 + k * 3, withAlpha(_hell, math.sin(k * math.pi) * 0.95));
    }
  }

  /// Wer außerhalb der Nachteinsätze schläft; [o] ist die Stelle über dem Kopf.
  static void schlaeft(Canvas c, Offset o, double t, double massstab, bool ruhig) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(massstab);
    _traum(c, t, ruhig);
    c.restore();
  }

  static void _schlaf(Canvas c, Offset m, double g, Color farbe) => c.drawPath(
    Path()
      ..moveTo(m.dx - g / 2, m.dy - g / 2)
      ..lineTo(m.dx + g / 2, m.dy - g / 2)
      ..lineTo(m.dx - g / 2, m.dy + g / 2)
      ..lineTo(m.dx + g / 2, m.dy + g / 2),
    Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  /// Zeichen über dem Detektiv: Ohr oder Fußspuren, und wie weit er ist.
  static void ich(Canvas c, Offset o, Schleichen s, double t, {double massstab = 1, bool ruhig = false}) {
    if (s.ende != null || s.naehe <= 0) return;
    final da = s.nahGenug;
    final farbe = da ? _stimme : const Color(0xFF8A8794);
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(massstab);
    const m = Offset(0, -12);
    _scheibe(c, m, 11, withAlpha(_hell, 0.3));
    if (s.fortschritt > 0) {
      c.drawArc(Rect.fromCircle(center: m, radius: 11), -math.pi / 2, math.pi * 2 * s.fortschritt, false, Paint()
        ..color = farbe
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round);
    }
    switch (s) {
      case Belauschen():
        _ohr(c, m, farbe);
        if (da) {
          for (var i = 0; i < 2; i++) {
            final k = ruhig ? 0.6 : (t * 1.3 + i * 0.5) % 1;
            c.drawArc(Rect.fromCircle(center: m.translate(-14, 0), radius: 2 + (1 - k) * 7), -0.7, 1.4, false, Paint()
              ..color = withAlpha(_stimme, k * 0.9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..strokeCap = StrokeCap.round);
          }
        }
      case Verfolgen() || Beschattung():
        final p = Paint()..color = farbe;
        for (final (x, y) in const [(-3.0, 2.4), (3.0, -2.4)]) {
          c.drawOval(Rect.fromCenter(center: m.translate(x, y - 1.5), width: 4, height: 6), p);
          c.drawOval(Rect.fromCenter(center: m.translate(x, y + 3.2), width: 3, height: 2.6), p);
        }
      case Nachtwache():
        break;
    }
    c.restore();
  }

  static void _scheibe(Canvas c, Offset m, double r, Color rand) {
    c.drawCircle(m.translate(0, 1.2), r + 1, Paint()..color = const Color(0x66000000));
    c.drawCircle(m, r, Paint()..color = withAlpha(_tinte, 0.92));
    c.drawCircle(m, r, Paint()..color = rand..style = PaintingStyle.stroke..strokeWidth = 1.6);
  }

  static void _auge(Canvas c, Offset m, double auf, Color farbe) {
    final h = 1.2 + 3.6 * auf;
    final form = Path()
      ..moveTo(m.dx - 7, m.dy)
      ..quadraticBezierTo(m.dx, m.dy - h * 2, m.dx + 7, m.dy)
      ..quadraticBezierTo(m.dx, m.dy + h * 2, m.dx - 7, m.dy)
      ..close();
    c.drawPath(form, Paint()..color = _hell);
    c.save();
    c.clipPath(form);
    c.drawCircle(m, 2.9, Paint()..color = farbe);
    c.drawCircle(m, 1.4, Paint()..color = _tinte);
    c.restore();
  }

  static void _ohr(Canvas c, Offset m, Color farbe) {
    final p = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    c.drawPath(
      Path()
        ..moveTo(m.dx - 3.8, m.dy - 1)
        ..cubicTo(m.dx - 4.4, m.dy - 7.6, m.dx + 4.8, m.dy - 7.8, m.dx + 4.4, m.dy - 1.4)
        ..cubicTo(m.dx + 4.2, m.dy + 1.8, m.dx + 1.2, m.dy + 2.4, m.dx + 1, m.dy + 4.6)
        ..cubicTo(m.dx + 0.8, m.dy + 7, m.dx - 2.8, m.dy + 7, m.dx - 3, m.dy + 4.2),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(m.dx - 1.2, m.dy - 1.4)
        ..cubicTo(m.dx - 1.2, m.dy - 4.6, m.dx + 2, m.dy - 4.4, m.dx + 1.6, m.dy - 1.6)
        ..quadraticBezierTo(m.dx + 1.2, m.dy, m.dx - 0.2, m.dy + 1.2),
      p..strokeWidth = 1.3,
    );
  }

  static void _ausruf(Canvas c, Offset m, Color farbe) {
    final p = Paint()..color = farbe;
    c.drawPath(
      Path()
        ..moveTo(m.dx - 2.1, m.dy - 6.4)
        ..lineTo(m.dx + 2.1, m.dy - 6.4)
        ..lineTo(m.dx + 1.1, m.dy + 1.8)
        ..lineTo(m.dx - 1.1, m.dy + 1.8)
        ..close(),
      p,
    );
    c.drawCircle(m.translate(0, 5), 1.7, p);
  }

  static void _frage(Canvas c, Offset m, Color farbe) {
    c.drawPath(
      Path()
        ..moveTo(m.dx - 2.9, m.dy - 3)
        ..cubicTo(m.dx - 2.9, m.dy - 7, m.dx + 3.4, m.dy - 6.8, m.dx + 3, m.dy - 2.8)
        ..cubicTo(m.dx + 2.8, m.dy - 0.8, m.dx, m.dy - 0.8, m.dx, m.dy + 1.6),
      Paint()
        ..color = farbe
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    c.drawCircle(m.translate(0, 5), 1.4, Paint()..color = farbe);
  }
}
