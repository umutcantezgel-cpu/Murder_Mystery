import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import '../unruh/bild/holz.dart';
import 'schluessel.dart';
import 'vorrat.dart';

/// Eine Antwort, die gerade fällt. Jede neue [zahl] lässt Herrn Leise wieder nicken oder den Kopf schütteln.
typedef Regung = ({int zahl, Antwort antwort});

/// Die Halle bei Nacht: Herr Leise hinter seinem Pult, das Schlüsselbrett, die Katze auf dem Gästebuch.
class Empfang extends StatefulWidget {
  const Empfang({super.key, this.regung, this.stimmung = PortraitStimmung.freundlich, this.spricht = false, this.wort = true, this.wach = false, this.onGlocke});
  final Regung? regung;
  final PortraitStimmung stimmung;
  final bool spricht;

  /// Die Antwort steht auch groß auf einem Schild.
  final bool wort;

  /// Die Katze hat die Glocke gehört.
  final bool wach;
  final VoidCallback? onGlocke;

  @override
  State<Empfang> createState() => _EmpfangState();
}

class _EmpfangState extends State<Empfang> with SingleTickerProviderStateMixin {
  late final _kopf = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  @override
  void didUpdateWidget(Empfang oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.regung == null || widget.regung?.zahl == oldWidget.regung?.zahl) return;
    MediaQuery.disableAnimationsOf(context) ? _kopf.value = 1 : _kopf.forward(from: 0);
  }

  @override
  void dispose() {
    _kopf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, box) {
        final (:e, :oben) = Hallenmass.von(box.biggest);
        final b = box.maxWidth / e, mitte = Hallenmass.mitte(b), g = 152.0 * e, bild = ClipRect(
          child: Stack(
            children: [
              Positioned.fill(child: AlsBild(child: CustomPaint(painter: const _Halle()))),
              Positioned(
                left: mitte * e - g / 2,
                top: oben + 9 * e,
                child: AnimatedBuilder(
                  animation: _kopf,
                  builder: (context, kind) => Transform(transform: _lage(e), alignment: Alignment.bottomCenter, child: kind),
                  child: LebendesPortrait(look: herrLeise, size: g, stimmung: widget.stimmung, spricht: widget.spricht),
                ),
              ),
              Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Pult(wach: widget.wach)))),
              if (widget.wort)
                if (widget.regung case final r?)
                  Positioned(
                    left: (mitte + 48) * e,
                    right: 6 * e,
                    top: oben + 18 * e,
                    height: 82 * e,
                    child: Antwortschild(key: ValueKey(r.zahl), antwort: r.antwort),
                  ),
            ],
          ),
        );
        final halle = Semantics(label: L.of(context).hotel_bild, image: true, excludeSemantics: true, child: bild);
        final tut = widget.onGlocke;
        if (tut == null) return halle;
        final seite = math.max(48.0, 32 * e);
        return Stack(
          children: [
            Positioned.fill(child: halle),
            Positioned(
              left: (mitte + 64) * e - seite / 2,
              top: oben + (Hallenmass.pult - 4) * e - seite / 2,
              width: seite,
              height: seite,
              child: Semantics(button: true, label: L.of(context).hotel_glocke, onTap: tut, child: MTipp(key: const ValueKey('hotel-glocke'), onTap: tut, child: const SizedBox.expand())),
            ),
          ],
        );
      },
  );

  /// Nicken geht auf und ab, Kopfschütteln hin und her, und wenn es keine Rolle spielt, zuckt er mit den Schultern.
  Matrix4 _lage(double e) {
    final t = _kopf.value, ab = 1 - t;
    if (t == 1) return Matrix4.identity();
    return switch (widget.regung?.antwort) {
      Antwort.ja => Matrix4.translationValues(0, math.sin(t * math.pi * 4).abs() * ab * 9 * e, 0),
      Antwort.nein => Matrix4.translationValues(math.sin(t * math.pi * 5) * ab * 9 * e, 0, 0)..rotateZ(math.sin(t * math.pi * 5) * ab * 0.05),
      _ => Matrix4.translationValues(0, -math.sin(t * math.pi) * 7 * e, 0)..rotateZ(math.sin(t * math.pi) * 0.06),
    };
  }
}

/// JA, NEIN oder EGAL auf einem Emailschild, das beim Erscheinen aufschlägt.
class Antwortschild extends StatelessWidget {
  const Antwortschild({super.key, required this.antwort});
  final Antwort antwort;

  static Color farbe(Antwort a) => switch (a) { Antwort.ja => const Color(0xFF1F7A5A), Antwort.nein => const Color(0xFFB2362B), Antwort.egal => const Color(0xFF4B5673) };
  static String wort(L l, Antwort a) => switch (a) { Antwort.ja => l.hotel_ja, Antwort.nein => l.hotel_nein, Antwort.egal => l.hotel_egal_kurz };

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutBack,
    builder: (context, t, kind) => Transform.rotate(angle: antwort == Antwort.nein ? 0.06 : -0.06, child: Transform.scale(scale: 1.5 - 0.5 * t, child: kind)),
    child: Center(
      child: AspectRatio(
        aspectRatio: antwort == Antwort.ja ? 1.5 : 1.75,
        child: LayoutBuilder(
          builder: (context, box) => Container(
            decoration: BoxDecoration(
              color: farbe(antwort),
              borderRadius: BorderRadius.circular(box.maxHeight * 0.2),
              border: Border.all(color: const Color(0xFFFFF6E0), width: box.maxHeight * 0.06),
              boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 10, offset: Offset(0, 4))],
            ),
            padding: EdgeInsets.symmetric(horizontal: box.maxHeight * 0.12),
            child: FittedBox(child: Text(wort(L.of(context), antwort).toUpperCase(), style: MRohSchrift.titel.copyWith(fontSize: 60, height: 1.15, color: const Color(0xFFFFF6E0)))),
          ),
        ),
      ),
    ),
  );
}

/// Wo in der Halle was steht. Gemalt wird in Einheiten von einem Zweihundertstel der Höhe, [b] ist die Breite darin.
abstract final class Hallenmass {
  static double mitte(double b) => (b * 0.41).clamp(96, b - 128);
  static const pult = 150.0;

  /// Wie groß eine Einheit ist und wie viel Wand darüber noch zu sehen ist, wenn das Bild schmal und hoch ist.
  static ({double e, double oben}) von(Size s) {
    final e = math.min(s.height / 200, s.width / 250);
    return (e: e, oben: s.height - 200 * e);
  }
}

class _Halle extends CustomPainter {
  const _Halle();

  @override
  void paint(Canvas c, Size s) {
    final (:e, :oben) = Hallenmass.von(s);
    final b = s.width / e, m = Hallenmass.mitte(b), hoch = oben / e;
    c
      ..save()
      ..translate(0, oben)
      ..scale(e);
    maleHallenwand(c, Rect.fromLTRB(0, -hoch, b, 200), tafel: 116 + hoch);
    _fenster(c, Rect.fromLTWH(math.max(8, m - 158), 14, 74, 92));
    maleSchluesselwand(c, Rect.fromLTRB(m + 46, 12, b - 6, 112));
    c
      ..drawRect(Rect.fromLTRB(0, -hoch, b, 200), Paint()..shader = ui.Gradient.radial(Offset(m - 60, 118), 220 + hoch, const [Color(0x55FFC766), Color(0x11FFB545), Color(0x77060A10)], const [0, 0.5, 1]))
      ..restore();
  }

  /// Draußen ist Nacht, und das Schild an der Fassade leuchtet herein.
  void _fenster(Canvas c, Rect r) {
    c
      ..drawRect(r.inflate(5), Paint()..color = const Color(0xFF2A170E))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF0D1B3A), Color(0xFF274B78)]))
      ..save()
      ..clipRect(r);
    final z = math.Random(4);
    for (var i = 0; i < 16; i++) {
      c.drawCircle(r.topLeft + Offset(z.nextDouble() * r.width, z.nextDouble() * r.height * 0.6), 0.5 + z.nextDouble() * 0.7, Paint()..color = const Color(0xCCFFF3D0));
    }
    c
      ..drawCircle(r.topLeft + const Offset(54, 20), 9, Paint()..color = const Color(0xFFFFE9B0))
      ..drawCircle(r.topLeft + const Offset(50, 17), 8, Paint()..color = const Color(0xFF10234A));
    for (final (x, h, w) in const [(0.0, 34.0, 20.0), (18.0, 46.0, 18.0), (36.0, 28.0, 16.0), (50.0, 40.0, 26.0)]) {
      final haus = Rect.fromLTWH(r.left + x, r.bottom - h, w, h);
      c.drawRect(haus, Paint()..color = const Color(0xFF0B1326));
      for (var y = haus.top + 5; y < r.bottom - 6; y += 9) {
        if (z.nextInt(3) > 0) c.drawRect(Rect.fromLTWH(haus.left + 4 + z.nextInt(2) * 6, y, 3.4, 4.4), Paint()..color = const Color(0xFFFFC45C));
      }
    }
    final kreuz = Paint()..color = const Color(0xFF4A2A18);
    c
      ..restore()
      ..drawRect(Rect.fromCenter(center: r.center, width: 3, height: r.height), kreuz)
      ..drawRect(Rect.fromCenter(center: r.center, width: r.width, height: 3), kreuz);
    // Vorhänge in Weinrot.
    for (final d in const [-1.0, 1.0]) {
      final aussen = d < 0 ? r.left - 9 : r.right + 9, innen = d < 0 ? r.left + 15 : r.right - 15;
      final stoff = Path()
        ..moveTo(aussen, r.top - 8)
        ..lineTo(innen + d * -4, r.top - 8)
        ..quadraticBezierTo(innen, r.center.dy, aussen - d * 8, r.bottom + 12)
        ..lineTo(aussen, r.bottom + 12)
        ..close();
      c.drawPath(stoff, Paint()..shader = ui.Gradient.linear(Offset(aussen, 0), Offset(innen, 0), const [Color(0xFF5B1522), Color(0xFF9A2C3C), Color(0xFF6E1B2A)], const [0, 0.55, 1]));
    }
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left - 14, r.top - 12, r.right + 14, r.top - 7), const Radius.circular(3)), Paint()..color = Holz.messing);
  }

  @override
  bool shouldRepaint(_Halle alt) => false;
}

/// Tapete in Flaschengrün mit Streifen, darunter Holz.
void maleHallenwand(Canvas c, Rect r, {double tafel = 116}) {
  c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF2C6B58), Color(0xFF17413A)]));
  final streif = Paint()..color = const Color(0x16FFFFFF), blume = Paint()..color = const Color(0x2EF3D88C);
  for (var x = r.left; x < r.right; x += 22) {
    c.drawRect(Rect.fromLTWH(x, r.top, 11, r.height), streif);
    for (var y = r.top + 10; y < r.bottom; y += 24) {
      for (final (dx, dy) in const [(0.0, -2.6), (2.6, 0.0), (0.0, 2.6), (-2.6, 0.0)]) {
        c.drawCircle(Offset(x + 16.5 + dx, y + dy), 1.7, blume);
      }
    }
  }
  final unten = Rect.fromLTRB(r.left, r.top + tafel, r.right, r.bottom);
  if (unten.height <= 0) return;
  maleHolz(c, unten, saat: 6, von: Holz.mitte, bis: Holz.tief);
  c
    ..drawRect(Rect.fromLTWH(r.left, unten.top - 3, r.width, 5), Paint()..color = Holz.glanz)
    ..drawRect(Rect.fromLTWH(r.left, unten.top + 2, r.width, 2), Paint()..color = const Color(0x88000000));
}

/// Vier Reihen Haken, an den meisten hängt ein Schlüssel, und einer hängt daneben.
void maleSchluesselwand(Canvas c, Rect r) {
  c.drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(1.5, 3)), const Radius.circular(5)), Paint()..color = const Color(0x88000000));
  maleHolz(c, r, radius: 5, saat: 3, quer: true, von: Holz.hell, bis: Holz.mitte);
  maleKante(c, r, radius: 5, breite: 2.4);
  final innen = r.deflate(7), n = math.max(3, (innen.width / 15).floor()), z = math.Random(9);
  for (var y = 0; y < 4; y++) {
    for (var x = 0; x < n; x++) {
      final o = Offset(innen.left + innen.width * (x + 0.5) / n, innen.top + innen.height * y / 4 + 3);
      maleSchraube(c, o, 1.5);
      if (z.nextInt(6) > 0) maleSchluessel(c, Rect.fromLTWH(o.dx - 4.4, o.dy, 8.8, innen.height / 4 - 3), z.nextInt(3) == 0 ? Schluesselart.gold : Schluesselart.eisen, fahne: z.nextInt(5));
    }
  }
}

class _Pult extends CustomPainter {
  const _Pult({required this.wach});
  final bool wach;

  @override
  void paint(Canvas c, Size s) {
    final (:e, :oben) = Hallenmass.von(s);
    final b = s.width / e, m = Hallenmass.mitte(b);
    c
      ..save()
      ..translate(0, oben)
      ..scale(e);
    malePult(c, Rect.fromLTRB(0, Hallenmass.pult, b, 200));
    maleLeuchte(c, Offset(math.max(30, m - 88), Hallenmass.pult + 5));
    maleGlocke(c, Offset(m + 64, Hallenmass.pult + 6));
    maleKatze(c, Offset(math.min(b - 38, m + 128), Hallenmass.pult + 6), wach: wach);
    c.restore();
  }

  @override
  bool shouldRepaint(_Pult alt) => alt.wach != wach;
}

void malePult(Canvas c, Rect r) {
  final platte = Rect.fromLTWH(r.left - 4, r.top, r.width + 8, 11);
  c.drawRect(Rect.fromLTWH(r.left, r.top - 5, r.width, 10), Paint()..shader = ui.Gradient.linear(Offset(0, r.top - 5), Offset(0, r.top + 5), const [Color(0x00000000), Color(0x66000000)]));
  maleHolz(c, Rect.fromLTRB(r.left, r.top + 9, r.right, r.bottom), saat: 12, von: Holz.mitte, bis: Holz.dunkel);
  maleHolz(c, platte, saat: 2, quer: true, von: Holz.glanz, bis: Holz.hell);
  c
    ..drawRect(Rect.fromLTWH(r.left, platte.top, r.width, 1.4), Paint()..color = const Color(0x88FFE9C0))
    ..drawRect(Rect.fromLTWH(r.left, platte.bottom, r.width, 3), Paint()..color = const Color(0x77000000))
    ..drawRect(Rect.fromLTWH(r.left, platte.bottom + 5, r.width, 2.2), Paint()..color = Holz.messing);
  for (var x = r.left + 12; x < r.right; x += 74) {
    maleKante(c, Rect.fromLTRB(x, platte.bottom + 12, x + 62, r.bottom + 8), radius: 3, breite: 1.8, versenkt: true);
  }
}

/// Die grüne Lampe, die immer brennt.
void maleLeuchte(Canvas c, Offset fuss) {
  final licht = fuss - const Offset(0, 33);
  c
    ..drawCircle(licht, 58, Paint()..shader = ui.Gradient.radial(licht, 58, const [Color(0x88FFD98A), Color(0x22FFC45C), Color(0x00FFC45C)], const [0, 0.55, 1]))
    ..drawOval(Rect.fromCenter(center: fuss, width: 26, height: 7), messing(Rect.fromCenter(center: fuss, width: 26, height: 7)))
    ..drawRect(Rect.fromCenter(center: fuss - const Offset(0, 17), width: 3, height: 34), messing(Rect.fromCenter(center: fuss - const Offset(0, 17), width: 3, height: 34)))
    ..drawOval(Rect.fromCenter(center: fuss - const Offset(0, 32), width: 38, height: 9), Paint()..color = const Color(0xFFFFF0BE));
  final schirm = Path()
    ..moveTo(fuss.dx - 21, fuss.dy - 32)
    ..quadraticBezierTo(fuss.dx - 17, fuss.dy - 50, fuss.dx, fuss.dy - 50)
    ..quadraticBezierTo(fuss.dx + 17, fuss.dy - 50, fuss.dx + 21, fuss.dy - 32)
    ..quadraticBezierTo(fuss.dx, fuss.dy - 27, fuss.dx - 21, fuss.dy - 32)
    ..close();
  c
    ..drawPath(schirm, Paint()..shader = ui.Gradient.linear(fuss - const Offset(16, 48), fuss + const Offset(18, -30), const [Color(0xFF6FD3A0), Color(0xFF1F8A5E), Color(0xFF0E5239)], const [0, 0.45, 1]))
    ..drawCircle(fuss - const Offset(0, 51), 2.4, Paint()..color = Holz.messingHell);
}

void maleGlocke(Canvas c, Offset fuss) {
  final r = Rect.fromCenter(center: fuss - const Offset(0, 9), width: 24, height: 18);
  c
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: fuss - const Offset(0, 1.5), width: 28, height: 4.5), const Radius.circular(2)), Paint()..color = const Color(0xFF2A170E))
    ..drawPath(Path()..addArc(Rect.fromLTRB(r.left, r.top + 2, r.right, r.bottom + 12), math.pi, math.pi)..close(), messing(r))
    ..drawRect(Rect.fromCenter(center: Offset(fuss.dx, r.top), width: 3, height: 5), Paint()..color = Holz.messingTief)
    ..drawOval(Rect.fromCenter(center: Offset(fuss.dx, r.top - 2.5), width: 9, height: 4), Paint()..color = Holz.messingHell);
}

/// Die Katze schläft auf dem Gästebuch. Läutet jemand zu oft, schaut sie auf.
void maleKatze(Canvas c, Offset fuss, {Color fell = const Color(0xFFD98A45), bool wach = false}) {
  final buch = Rect.fromCenter(center: fuss - const Offset(0, 3.5), width: 62, height: 9);
  final dunkel = Color.lerp(fell, const Color(0xFF5B2A10), 0.45)!, hell = Color.lerp(fell, Colors.white, 0.6)!;
  c
    ..drawRRect(RRect.fromRectAndRadius(buch, const Radius.circular(1.5)), Paint()..color = const Color(0xFF7A1F2C))
    ..drawRect(Rect.fromLTRB(buch.left + 2, buch.top + 2, buch.right, buch.bottom - 2), Paint()..color = const Color(0xFFF2E6CC))
    ..drawRect(Rect.fromLTRB(buch.left + 2, buch.center.dy, buch.right, buch.center.dy + 0.6), Paint()..color = const Color(0x55000000));
  final o = Offset(fuss.dx, buch.top);
  final leib = Path()
    ..moveTo(o.dx - 24, o.dy)
    ..cubicTo(o.dx - 28, o.dy - 20, o.dx + 4, o.dy - 30, o.dx + 20, o.dy - 14)
    ..cubicTo(o.dx + 27, o.dy - 6, o.dx + 24, o.dy, o.dx + 20, o.dy)
    ..close();
  c.drawPath(leib, Paint()..shader = ui.Gradient.linear(o - const Offset(0, 26), o, [Color.lerp(fell, Colors.white, 0.18)!, fell, dunkel], const [0, 0.5, 1]));
  final streif = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.9..strokeCap = StrokeCap.round..color = dunkel;
  for (final x in const [-3.0, 4.0, 11.0]) {
    c.drawPath(Path()..moveTo(o.dx + x, o.dy - 21 + x.abs() * 0.3)..quadraticBezierTo(o.dx + x + 3, o.dy - 16, o.dx + x + 2, o.dy - 11), streif);
  }
  // Schwanz vorn herum.
  c.drawPath(
    Path()
      ..moveTo(o.dx + 21, o.dy - 4)
      ..quadraticBezierTo(o.dx + 8, o.dy + 1, o.dx - 6, o.dy - 3),
    Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round..color = Color.lerp(fell, dunkel, 0.35)!,
  );
  final kopf = o + (wach ? const Offset(-18, -15) : const Offset(-17, -9));
  for (final d in const [-1.0, 1.0]) {
    c.drawPath(Path()..addPolygon([kopf + Offset(d * 8.5, -3), kopf + Offset(d * 7, -13), kopf + Offset(d * 1.5, -8)], true), Paint()..color = fell);
    c.drawPath(Path()..addPolygon([kopf + Offset(d * 7, -5), kopf + Offset(d * 6.4, -10.5), kopf + Offset(d * 3.4, -7.4)], true), Paint()..color = const Color(0xFFE8A9A0));
  }
  c
    ..drawOval(Rect.fromCenter(center: kopf, width: 21, height: 17), Paint()..color = Color.lerp(fell, Colors.white, 0.08)!)
    ..drawOval(Rect.fromCenter(center: kopf + const Offset(0, 4), width: 10, height: 6.5), Paint()..color = hell)
    ..drawPath(Path()..addPolygon([kopf + const Offset(-1.6, 1.4), kopf + const Offset(1.6, 1.4), kopf + const Offset(0, 3.2)], true), Paint()..color = const Color(0xFFB5544A));
  final auge = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..strokeCap = StrokeCap.round..color = const Color(0xFF3A1D0E);
  for (final d in const [-1.0, 1.0]) {
    final wo = kopf + Offset(d * 4.6, -1.6);
    if (!wach) {
      c.drawArc(Rect.fromCenter(center: wo, width: 4.6, height: 3.4), 0.2, math.pi - 0.4, false, auge);
      continue;
    }
    c
      ..drawOval(Rect.fromCenter(center: wo, width: 5, height: 4.6), Paint()..color = const Color(0xFFD9E86A))
      ..drawOval(Rect.fromCenter(center: wo, width: 1.5, height: 4), Paint()..color = const Color(0xFF20160C))
      ..drawLine(wo + Offset(d * -2.6, -1.9), wo + Offset(d * 2.6, -3.2), auge);
  }
}
