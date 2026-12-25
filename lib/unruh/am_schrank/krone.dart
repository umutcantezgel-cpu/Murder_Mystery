import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../uhr.dart';
import '../vorrat.dart';
import '../werk.dart';

/// Der Aufsatz des Schranks: das geschnitzte Tier, vier Kerzen, die Nummer, die Uhr und je Fehler eine rote Lampe.
class Schrankkrone extends StatelessWidget {
  const Schrankkrone({super.key, required this.aussen, required this.vorrat, required this.rest, required this.fehler, required this.hoechstens, this.kuckuck = false});
  final Aussen aussen;
  final Unruhvorrat vorrat;
  final ValueNotifier<int> rest;
  final int fehler, hoechstens;

  /// Gerade schaut er heraus.
  final bool kuckuck;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight, uhr = Rect.fromCenter(center: Offset(box.maxWidth / 2, h * 0.655), width: math.min(box.maxWidth * 0.36, h * 1.05), height: h * 0.4);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Semantics(
                label: l.unruh_krone(vorrat.wort('wappen', aussen.wappen.index), aussen.kerzen, aussen.schild),
                child: AlsBild(rand: 8, child: CustomPaint(painter: _Aufsatz(aussen, uhr))),
              ),
            ),
            Positioned.fromRect(
              rect: uhr,
              child: ValueListenableBuilder(
                valueListenable: rest,
                builder: (context, s, _) => Semantics(
                  label: l.unruh_uhr(Schrankuhr.zeige(s)),
                  excludeSemantics: true,
                  child: AlsBild(child: Uhrziffern(s)),
                ),
              ),
            ),
            Positioned(
              left: uhr.left,
              width: uhr.width,
              top: uhr.bottom + h * 0.032,
              height: h * 0.08,
              child: Semantics(
                label: l.unruh_fehler(fehler, hoechstens),
                child: CustomPaint(
                  painter: Kleinbild((c, s) {
                    for (var i = 0; i < hoechstens; i++) {
                      maleLampe(c, Offset(s.width / 2 + (i - (hoechstens - 1) / 2) * s.height * 1.9, s.height / 2), s.height * 0.4, Holz.lampeRot, an: i < fehler);
                    }
                  }, (fehler, hoechstens)),
                ),
              ),
            ),
            Positioned(
              left: uhr.right - h * 0.05,
              top: uhr.top - h * 0.12,
              width: h * 0.62,
              height: h * 0.5,
              child: IgnorePointer(
                child: AnimatedSlide(
                  offset: Offset(kuckuck ? 0 : -0.5, 0),
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutBack,
                  child: Visibility(visible: kuckuck, child: const CustomPaint(painter: _Kuckuck())),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Minuten und Sekunden auf Klappkarten, unter einer halben Minute rot.
class Uhrziffern extends StatelessWidget {
  const Uhrziffern(this.sekunden, {super.key});
  final int sekunden;

  @override
  Widget build(BuildContext context) {
    final text = Schrankuhr.zeige(sekunden), eng = sekunden < 30;
    return FittedBox(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final z in text.split(''))
            z == ':'
                ? SizedBox(width: 22, child: Center(child: Text(':', style: MRohSchrift.titel.copyWith(fontSize: 56, height: 1, color: eng ? const Color(0xFFFF8A6B) : Holz.bein))))
                : Container(
                    width: 50,
                    height: 70,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2C2420), Color(0xFF1A1411), Color(0xFF2A221E)], stops: [0, 0.499, 0.5]),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(z, style: MRohSchrift.titel.copyWith(fontSize: 60, height: 1, color: eng ? const Color(0xFFFF8A6B) : Holz.bein)),
                  ),
        ],
      ),
    );
  }
}

class _Aufsatz extends CustomPainter {
  const _Aufsatz(this.aussen, this.uhr);
  final Aussen aussen;
  final Rect uhr;

  @override
  void paint(Canvas c, Size s) {
    final h = s.height, b = s.width, m = b / 2;
    // Ein geschweifter Giebel über einem Gesims.
    final halb = math.min(b * 0.47, h * 1.75), giebel = Path()
      ..moveTo(m - halb, h * 0.93)
      ..lineTo(m - halb, h * 0.62)
      ..cubicTo(m - halb * 0.72, h * 0.6, m - halb * 0.66, h * 0.36, m - halb * 0.3, h * 0.35)
      ..lineTo(m + halb * 0.3, h * 0.35)
      ..cubicTo(m + halb * 0.66, h * 0.36, m + halb * 0.72, h * 0.6, m + halb, h * 0.62)
      ..lineTo(m + halb, h * 0.93)
      ..close();
    c
      ..drawPath(giebel.shift(const Offset(0, 4)), Paint()..color = const Color(0x77000000))
      ..save()
      ..clipPath(giebel);
    maleHolz(c, giebel.getBounds(), saat: 3, quer: true, von: Holz.hell, bis: Holz.mitte);
    c
      ..restore()
      ..drawPath(giebel, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF2A170B))
      ..drawPath(giebel.shift(const Offset(0, 3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x55FFE2B0));
    final gesims = Rect.fromLTRB(m - halb - 8, h * 0.92, m + halb + 8, h);
    maleHolz(c, gesims, radius: 3, saat: 9, quer: true, von: Holz.glanz, bis: Holz.mitte);
    maleKante(c, gesims, radius: 3);
    // Das Tier auf seinem Sockel.
    final tier = h * 0.35, sockel = Rect.fromCenter(center: Offset(m, h * 0.36), width: tier * 1.4, height: h * 0.05);
    c.drawCircle(Offset(m, h * 0.18), h * 0.3, Paint()..shader = ui.Gradient.radial(Offset(m, h * 0.18), h * 0.3, const [Color(0x99140B05), Color(0x00140B05)]));
    maleWappentier(c, Rect.fromLTWH(m - tier / 2, h * 0.35 - tier, tier, tier), aussen.wappen, tinte: const Color(0xFFE8B66E));
    maleHolz(c, sockel, radius: 3, saat: 2, quer: true, von: Holz.glanz, bis: Holz.hell);
    // Der Rahmen der Uhr.
    final rahmen = uhr.inflate(h * 0.035);
    c
      ..drawRRect(RRect.fromRectAndRadius(rahmen, const Radius.circular(9)), messing(rahmen))
      ..drawRRect(RRect.fromRectAndRadius(uhr.inflate(h * 0.012), const Radius.circular(6)), Paint()..color = const Color(0xFF0F0A07));
    // Zwei Kerzen links, zwei rechts, von innen nach außen angezündet.
    final platz = rahmen.left - (m - halb), k = math.min(h * 0.3, platz * 0.62);
    for (var i = 0; i < 4; i++) {
      final innen = i < 2, x = (innen ? 0.24 : 0.68) * platz;
      maleKerze(c, Offset(i.isEven ? rahmen.left - x : rahmen.right + x, h * (innen ? 0.66 : 0.72)), k, an: i < aussen.kerzen);
    }
    // Das Nummernschild sitzt links unter den Kerzen.
    final schild = Rect.fromCenter(center: Offset(m - halb + platz * 0.5, h * 0.82), width: math.min(platz * 0.86, h * 0.5), height: h * 0.18);
    maleMessingschild(c, schild, schrauben: schild.width > 46);
    final wort = TextPainter(text: TextSpan(text: '${aussen.schild}', style: MDruckSchrift.titel.copyWith(fontSize: schild.height * 0.86, height: 1, color: const Color(0xFF2E1D08))), textDirection: TextDirection.ltr)..layout();
    wort.paint(c, schild.center - Offset(wort.width / 2, wort.height / 2));
    wort.dispose();
    // Rechts das Schlüsselloch des ganzen Schranks.
    final o = Offset(m + halb - platz * 0.5, h * 0.82);
    c
      ..drawOval(Rect.fromCenter(center: o, width: h * 0.13, height: h * 0.18), messing(Rect.fromCircle(center: o, radius: h * 0.09)))
      ..drawCircle(o - Offset(0, h * 0.02), h * 0.025, Paint()..color = const Color(0xFF1A0F07))
      ..drawRect(Rect.fromCenter(center: o + Offset(0, h * 0.02), width: h * 0.022, height: h * 0.06), Paint()..color = const Color(0xFF1A0F07));
  }

  @override
  bool shouldRepaint(_Aufsatz alt) => alt.aussen != aussen || alt.uhr != uhr;
}

/// Ein kleiner Holzvogel an einer Schere.
class _Kuckuck extends CustomPainter {
  const _Kuckuck();
  @override
  void paint(Canvas c, Size s) {
    final h = s.height, stab = Paint()..color = Holz.messing..strokeWidth = h * 0.05..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = i * h * 0.16;
      c
        ..drawLine(Offset(x, h * 0.42), Offset(x + h * 0.16, h * 0.66), stab)
        ..drawLine(Offset(x, h * 0.66), Offset(x + h * 0.16, h * 0.42), stab);
    }
    final leib = Rect.fromCenter(center: Offset(h * 0.72, h * 0.55), width: h * 0.56, height: h * 0.38), kopf = Offset(h * 0.96, h * 0.34);
    final holz = Paint()..shader = ui.Gradient.linear(leib.topLeft, leib.bottomRight, const [Color(0xFF7FA7C9), Color(0xFF3B607F)]);
    c
      ..drawOval(leib, holz)
      ..drawCircle(kopf, h * 0.17, holz)
      ..drawPath(Path()..addPolygon([kopf + Offset(h * 0.12, -h * 0.09), kopf + Offset(h * 0.36, -h * 0.05), kopf + Offset(h * 0.13, 0)], true), Paint()..color = const Color(0xFFE9B93B))
      ..drawPath(Path()..addPolygon([kopf + Offset(h * 0.13, h * 0.02), kopf + Offset(h * 0.32, h * 0.1), kopf + Offset(h * 0.1, h * 0.1)], true), Paint()..color = const Color(0xFFD08E22))
      ..drawCircle(kopf + Offset(h * 0.03, -h * 0.03), h * 0.045, Paint()..color = Colors.white)
      ..drawCircle(kopf + Offset(h * 0.04, -h * 0.03), h * 0.022, Paint()..color = const Color(0xFF1A0F07))
      ..drawArc(Rect.fromCenter(center: leib.center + Offset(-h * 0.03, 0), width: h * 0.32, height: h * 0.24), 0.2, 2.4, false, Paint()..style = PaintingStyle.stroke..strokeWidth = h * 0.03..color = const Color(0xFF23415A));
  }

  @override
  bool shouldRepaint(_Kuckuck alt) => false;
}
