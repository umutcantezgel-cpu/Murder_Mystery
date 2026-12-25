import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../buehne.dart' show maleSamt;
import 'orte_bild.dart';
import 'staffel.dart';

/// Das Theater Nadelöhr im Schnitt, zehn Räume rund um die Bühne. Wo noch Licht brennt, kann man sich umsehen.
class Theaterhaus extends StatelessWidget {
  const Theaterhaus({super.key, required this.offen, required this.gesehen, this.onOrt});

  /// Wo es heute noch etwas zu finden gibt, und wo schon jemand war.
  final Set<Theaterort> offen, gesehen;
  final ValueChanged<Theaterort>? onOrt;

  static const _breite = 100.0, _hoehe = 112.0;
  static const _raeume = {
    Theaterort.schnuerboden: Rect.fromLTRB(29, 13, 71, 34),
    Theaterort.licht: Rect.fromLTRB(5, 27, 28, 48),
    Theaterort.loge: Rect.fromLTRB(72, 27, 95, 48),
    Theaterort.garderobe: Rect.fromLTRB(5, 49, 28, 70),
    Theaterort.maske: Rect.fromLTRB(72, 49, 95, 70),
    Theaterort.kasse: Rect.fromLTRB(5, 71, 28, 92),
    Theaterort.requisite: Rect.fromLTRB(72, 71, 95, 92),
    Theaterort.souffleur: Rect.fromLTRB(29, 67, 49.5, 86),
    Theaterort.graben: Rect.fromLTRB(50.5, 67, 71, 86),
    Theaterort.unterbuehne: Rect.fromLTRB(29, 87, 71, 106),
  };
  static const _buehne = Rect.fromLTRB(29, 35, 71, 66);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        // Am Bildschirm soll das ganze Haus auf einmal zu sehen sein.
        final hoechstens = MRahmen.doppelseite(context) ? math.max(420.0, MediaQuery.sizeOf(context).height - 150) : 900.0;
        final b = math.min(math.min(box.maxWidth, 760.0), hoechstens * _breite / _hoehe), m = b / _breite;
        final schild = MRohSchrift.titel.copyWith(fontSize: (b * 0.0365).clamp(12.5, 24), height: 1.05, color: const Color(0xFFFFF1D2));
        return Center(
          child: SizedBox(
            width: b,
            height: _hoehe * m,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AlsBild(child: CustomPaint(painter: _Hausmaler({for (final o in Theaterort.values) o: offen.contains(o) || gesehen.contains(o)}))),
                ),
                for (final MapEntry(key: o, value: r) in _raeume.entries)
                  Positioned.fromRect(
                    rect: Rect.fromLTRB(r.left * m, r.top * m, r.right * m, r.bottom * m),
                    child: _Raumtuer(key: ValueKey('ort-${o.name}'), titel: o.titel(l), schrift: schild, zustand: gesehen.contains(o) ? 2 : (offen.contains(o) ? 1 : 0), onTap: offen.contains(o) && onOrt != null ? () => onOrt!(o) : null),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Raumtuer extends StatelessWidget {
  const _Raumtuer({super.key, required this.titel, required this.schrift, required this.zustand, required this.onTap});
  final String titel;
  final TextStyle schrift;

  /// 0 bleibt heute dunkel, 1 wartet, 2 war schon jemand.
  final int zustand;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: titel,
    checked: zustand == 2 ? true : null,
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap,
      child: Container(
        alignment: Alignment.bottomCenter,
        decoration: BoxDecoration(border: onTap == null ? null : Border.all(color: const Color(0xFFFFD98A), width: 2)),
        child: zustand == 0
            ? null
            : Container(
                width: double.infinity,
                color: const Color(0xC71A0D08),
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (zustand == 2) ...[Icon(Icons.check_rounded, size: schrift.fontSize! * 1.1, color: const Color(0xFF9BE0A0)), const SizedBox(width: 3)],
                      Text(titel, maxLines: 1, style: schrift),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}

class _Hausmaler extends CustomPainter {
  const _Hausmaler(this.licht);
  final Map<Theaterort, bool> licht;

  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / Theaterhaus._breite);
    const mauer = Color(0xFF6E3F2C), dach = Color(0xFF3B2A33);
    // Nachthimmel und Erde, damit das Haus irgendwo steht.
    c
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0, 0, 100, 112), const Radius.circular(2)), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 95), const [Color(0xFF18203C), Color(0xFF4A3560)]))
      ..drawRect(const Rect.fromLTRB(0, 93, 100, 112), Paint()..shader = ui.Gradient.linear(const Offset(0, 93), const Offset(0, 112), const [Color(0xFF4A3524), Color(0xFF20130C)]));
    final w = math.Random(12);
    for (var i = 0; i < 46; i++) {
      c.drawCircle(Offset(w.nextDouble() * 100, w.nextDouble() * 34), 0.14 + w.nextDouble() * 0.2, Paint()..color = const Color(0xBFFFF3D0));
    }
    // Mauerwerk und Dach.
    final haus = Path()
      ..moveTo(3.5, 94)
      ..lineTo(3.5, 25.5)
      ..lineTo(27.5, 25.5)
      ..lineTo(27.5, 11.5)
      ..lineTo(72.5, 11.5)
      ..lineTo(72.5, 25.5)
      ..lineTo(96.5, 25.5)
      ..lineTo(96.5, 94)
      ..lineTo(72.5, 94)
      ..lineTo(72.5, 107.5)
      ..lineTo(27.5, 107.5)
      ..lineTo(27.5, 94)
      ..close();
    c
      ..drawPath(haus, Paint()..shader = ui.Gradient.linear(const Offset(3, 10), const Offset(97, 107), [Color.lerp(mauer, Colors.white, 0.18)!, mauer, Color.lerp(mauer, Colors.black, 0.45)!], const [0, 0.4, 1]))
      ..save()
      ..clipPath(haus);
    final fuge = Paint()
      ..color = const Color(0x331A0D08)
      ..strokeWidth = 0.22;
    for (var y = 12.0; y < 108; y += 1.5) {
      c.drawLine(Offset(0, y), Offset(100, y), fuge);
    }
    c.restore();
    void giebel(double l, double r, double y, double h) {
      final p = Path()
        ..moveTo(l - 1.6, y)
        ..lineTo((l + r) / 2, y - h)
        ..lineTo(r + 1.6, y)
        ..close();
      c
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(l, y - h), Offset(r, y), [Color.lerp(dach, Colors.white, 0.22)!, dach]))
        ..drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5
            ..color = const Color(0xFFE3B346),
        );
    }

    giebel(27.5, 72.5, 11.6, 9.6);
    for (final (l, r) in const [(3.5, 27.5), (72.5, 96.5)]) {
      c.drawRect(Rect.fromLTRB(l - 1.2, 24.2, r + 1.2, 25.9), Paint()..color = dach);
      c.drawRect(Rect.fromLTRB(l - 1.2, 25.5, r + 1.2, 25.9), Paint()..color = const Color(0xFFE3B346));
    }
    // Das Nadelöhr im Giebel.
    c
      ..save()
      ..translate(50, 7.6)
      ..rotate(0.5);
    final nadel = Paint()
      ..color = const Color(0xFFDDE6EC)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.55;
    c
      ..drawOval(const Rect.fromLTRB(-0.75, -4, 0.75, -0.9), nadel)
      ..drawLine(const Offset(0, -0.9), const Offset(0, 4), nadel)
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(51.3, 5.4)
          ..cubicTo(56, 3.4, 55, 9.8, 60, 8.6),
        Paint()
          ..color = const Color(0xFFE2465A)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.4,
      );
    for (final MapEntry(key: o, value: r) in Theaterhaus._raeume.entries) {
      maleOrt(c, r, o, licht: licht[o]!);
      c.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6
          ..color = const Color(0xFF2A170F),
      );
    }
    _maleBuehne(c);
  }

  void _maleBuehne(Canvas c) {
    const r = Theaterhaus._buehne;
    c
      ..save()
      ..clipRect(r);
    maleSamt(c, r, falte: 5.4, saum: false);
    const mitte = Offset(50, 54);
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(mitte, 22, const [Color(0x00000000), Color(0x99090206)]))
      ..drawCircle(mitte, 9.4, Paint()..shader = ui.Gradient.radial(mitte, 9.4, const [Color(0xB3FFE9B8), Color(0x66FFDD9A), Color(0x33FFD27F)], const [0, 0.8, 1]))
      ..drawRect(const Rect.fromLTRB(29, 62.4, 71, 66), Paint()..shader = ui.Gradient.linear(const Offset(0, 62.4), const Offset(0, 66), const [Color(0xFFB07A45), Color(0xFF5A3518)]));
    // Philomena, klein, im Frack.
    final frack = Paint()..color = const Color(0xFF2F6F73), dunkel = Paint()..color = const Color(0xFF221A20);
    c
      ..drawPath(
        Path()
          ..moveTo(48.2, 63.4)
          ..lineTo(47.3, 54.6)
          ..quadraticBezierTo(50, 52.4, 52.7, 54.6)
          ..lineTo(51.8, 63.4)
          ..close(),
        frack,
      )
      ..drawPath(Path()..addPolygon(const [Offset(49.3, 53.8), Offset(50.7, 53.8), Offset(50, 57.6)], true), Paint()..color = const Color(0xFFF3EBDD))
      ..drawCircle(const Offset(50, 51.6), 1.75, Paint()..color = const Color(0xFFF0C9A4))
      ..drawArc(Rect.fromCircle(center: const Offset(50, 51.4), radius: 1.9), math.pi * 0.95, math.pi * 1.1, false, Paint()..color = const Color(0xFFA4472E)..style = PaintingStyle.stroke..strokeWidth = 0.9)
      ..drawOval(const Rect.fromLTRB(47.5, 49.6, 52.5, 50.6), dunkel)
      ..drawRect(const Rect.fromLTRB(48.5, 46.6, 51.5, 50.1), dunkel)
      ..drawRect(const Rect.fromLTRB(48.5, 49, 51.5, 49.7), Paint()..color = const Color(0xFF6CB3D9))
      ..drawLine(const Offset(52.4, 55.4), const Offset(55.2, 52.6), Paint()..color = const Color(0xFF2F6F73)..strokeWidth = 1.1..strokeCap = StrokeCap.round);
    for (var x = 31.0; x < 71; x += 3.8) {
      c
        ..drawCircle(Offset(x, 63.6), 1.1, Paint()..color = const Color(0x55FFE9B0))
        ..drawCircle(Offset(x, 63.6), 0.55, Paint()..color = const Color(0xFFFFF6D0));
    }
    c
      ..restore()
      ..drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFE3B346),
      );
  }

  @override
  bool shouldRepaint(_Hausmaler alt) => Theaterort.values.any((o) => alt.licht[o] != licht[o]);
}
