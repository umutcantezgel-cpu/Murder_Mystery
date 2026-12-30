import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../../klang/klang.dart';

/// Der Brief, mit dem alles anfing: Das Siegel bricht, der Bogen kommt heraus, und die himmelblaue Schrift schreibt sich
/// noch einmal. Tippen macht sie gleich fertig.
class AuftaktBrief extends StatefulWidget {
  const AuftaktBrief({super.key, required this.text, required this.schreibzeit, required this.onSchreibt, required this.onFertig, required this.siegel});

  /// Der ganze Satz mit Anführungszeichen und Unterschrift.
  final String text;

  /// So lange braucht die Stimme dafür.
  final Duration schreibzeit;
  final VoidCallback onSchreibt, onFertig;
  final Color siegel;

  /// Satz und Unterschrift, ohne Anführungszeichen.
  static (String, String) teile(String text) {
    final roh = text.replaceAll(RegExp('^[„“"»]+|[”“"«]+\$'), '').trim(), schnitt = roh.indexOf('. ');
    return schnitt < 0 ? (roh, '') : (roh.substring(0, schnitt + 1), roh.substring(schnitt + 2).replaceFirst(RegExp(r'\.$'), ''));
  }

  @override
  State<AuftaktBrief> createState() => AuftaktBriefState();
}

class AuftaktBriefState extends State<AuftaktBrief> with TickerProviderStateMixin {
  late final AnimationController _auf = AnimationController(vsync: this, duration: const Duration(milliseconds: 2300))..addStatusListener(_offen);
  late final AnimationController _schreibt = AnimationController(vsync: this, duration: widget.schreibzeit)
    ..addListener(_kratzt)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onFertig();
    });
  int _strich = -1;

  @override
  void initState() {
    super.initState();
    Klang.instanz.einmal('szene_briefauf', laut: 0.8);
    _auf.forward();
  }

  void _offen(AnimationStatus s) {
    if (s != AnimationStatus.completed) return;
    widget.onSchreibt();
    _schreibt.forward();
  }

  void _kratzt() {
    final n = (_schreibt.value * widget.schreibzeit.inMilliseconds / 420).floor();
    if (n == _strich || _schreibt.value >= 1) return;
    _strich = n;
    Klang.instanz.spiele('feder', varianten: 3, laut: 0.4, spuerbar: false);
  }

  /// Wer nicht warten mag.
  void sofort() {
    if (_auf.isAnimating) {
      _auf.value = 1;
    } else if (_schreibt.isAnimating) {
      _schreibt.value = 1;
    }
  }

  @override
  void dispose() {
    _auf.dispose();
    _schreibt.dispose();
    super.dispose();
  }

  static double _teil(double t, double von, double bis, [Curve k = Curves.easeInOutCubic]) => k.transform(((t - von) / (bis - von)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final (satz, name) = AuftaktBrief.teile(widget.text);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: sofort,
      child: LayoutBuilder(
        builder: (context, box) {
          final breit = box.maxWidth > box.maxHeight, b = breit ? math.min(box.maxWidth * 0.46, box.maxHeight * 0.92) : box.maxWidth * 0.86, h = b * (breit ? 0.58 : 0.78);
          final mitte = Offset(box.maxWidth / 2, box.maxHeight * (breit ? 0.36 : 0.32));
          return AnimatedBuilder(
            animation: _auf,
            builder: (context, _) {
              final t = _auf.value, da = _teil(t, 0, 0.16, Curves.easeOutBack), bricht = _teil(t, 0.18, 0.3, Curves.easeOut), klappe = _teil(t, 0.28, 0.46), zieht = _teil(t, 0.44, 0.74), weg = _teil(t, 0.62, 1);
              final ub = b * 0.78, uh = ub * 0.6;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: ColoredBox(color: Colors.black.withValues(alpha: 0.62 * _teil(t, 0, 0.2)))),
                  // Der Umschlag, hinter dem Bogen offen.
                  if (weg < 1) Positioned(
                    left: mitte.dx - ub / 2,
                    top: mitte.dy - uh / 2 + weg * box.maxHeight * 1.2,
                    width: ub,
                    height: uh,
                    child: Transform.scale(
                      scale: 0.7 + 0.3 * da,
                      child: Opacity(
                        opacity: _teil(t, 0, 0.08, Curves.linear),
                        child: CustomPaint(painter: _Umschlag(klappe: klappe, bricht: bricht, siegel: widget.siegel, hinten: true)),
                      ),
                    ),
                  ),
                  if (zieht > 0)
                    Positioned(
                      left: mitte.dx - b / 2,
                      top: mitte.dy - h / 2,
                      width: b,
                      height: h,
                      child: Transform.translate(
                        offset: Offset(0, -math.sin(zieht * math.pi) * h * 0.42 + (1 - zieht) * h * 0.06),
                        child: Transform.scale(scale: 0.72 + 0.28 * weg, child: Transform.rotate(angle: -0.012 * weg, child: _bogen(satz, name, h))),
                      ),
                    ),
                  // Die vordere Tasche liegt über dem Bogen, bis er heraus ist.
                  if (weg < 1)
                    Positioned(
                      left: mitte.dx - ub / 2,
                      top: mitte.dy - uh / 2 + weg * box.maxHeight * 1.2,
                      width: ub,
                      height: uh,
                      child: Transform.scale(
                        scale: 0.7 + 0.3 * da,
                        child: Opacity(
                          opacity: _teil(t, 0, 0.08, Curves.linear),
                          child: CustomPaint(painter: _Umschlag(klappe: klappe, bricht: bricht, siegel: widget.siegel, hinten: false)),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _bogen(String satz, String name, double h) {
    const tinte = Color(0xFF1C6FB4);
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFF8F1E1), boxShadow: [BoxShadow(color: Color(0x80000000), blurRadius: 18, offset: Offset(0, 8))]),
      child: Padding(
        padding: EdgeInsets.fromLTRB(h * 0.13, h * 0.1, h * 0.13, h * 0.08),
        child: AnimatedBuilder(
          animation: _schreibt,
          builder: (context, _) {
            final n = satz.length + name.length, bis = (_schreibt.value * n).round(), a = bis.clamp(0, satz.length), b = (bis - satz.length).clamp(0, name.length);
            TextSpan zeile(String s, int bis, TextStyle stil) => TextSpan(style: stil, children: [TextSpan(text: s.substring(0, bis)), TextSpan(text: s.substring(bis), style: const TextStyle(color: Colors.transparent))]);
            final hand = MDruckSchrift.hand.copyWith(fontSize: h * 0.125, height: 1.16, color: tinte);
            return FittedBox(
              child: SizedBox(
                width: h * 1.32,
                child: MediaQuery.withNoTextScaling(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text.rich(zeile(satz, a, hand)),
                      SizedBox(height: h * 0.05),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Transform.rotate(angle: -0.05, child: Text.rich(zeile(name, b, hand.copyWith(fontSize: h * 0.165, height: 1.1)))),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Umschlag extends CustomPainter {
  const _Umschlag({required this.klappe, required this.bricht, required this.siegel, required this.hinten});

  /// 0 zu, 1 ganz nach oben aufgeklappt.
  final double klappe, bricht;
  final Color siegel;

  /// Rückwand und offene Klappe, sonst die Tasche davor mit Klappe und Siegel.
  final bool hinten;

  static const _blau = Color(0xFFBFE0F4), _innen = Color(0xFF8FBBD8);

  Path _dreieck(Size s, double auf) => Path()
    ..moveTo(0, 0)
    ..lineTo(s.width / 2, s.height * 0.62 * auf)
    ..lineTo(s.width, 0)
    ..close();

  @override
  void paint(Canvas c, Size s) {
    // Von zu nach auf: Die Klappe wird erst schmal, dann steht sie nach oben.
    final auf = 1 - 2 * klappe;
    if (hinten) {
      c
        ..drawRect((Offset.zero & s).shift(const Offset(0, 6)), Paint()..color = const Color(0x66000000))
        ..drawRect(Offset.zero & s, Paint()..color = _innen);
      if (auf < 0) c.drawPath(_dreieck(s, auf), Paint()..color = _innen);
      return;
    }
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(s.width / 2, s.height * 0.58)
        ..lineTo(s.width, 0)
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close(),
      Paint()..color = _blau,
    );
    final falz = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.005
      ..color = const Color(0xFF7FB2D2);
    c
      ..drawLine(Offset(0, s.height), Offset(s.width * 0.42, s.height * 0.5), falz)
      ..drawLine(Offset(s.width, s.height), Offset(s.width * 0.58, s.height * 0.5), falz);
    if (auf > 0) {
      c
        ..drawPath(_dreieck(s, auf).shift(Offset(0, s.height * 0.015)), Paint()..color = const Color(0x40000000))
        ..drawPath(_dreieck(s, auf), Paint()..color = const Color(0xFFCDE8F8))
        ..drawPath(_dreieck(s, auf), falz);
    }
    if (bricht >= 1 && auf < 0) return;
    // Das Siegel bricht in zwei Hälften.
    final m = Offset(s.width / 2, s.height * 0.6 * math.max(auf, 0)), r = s.width * 0.07;
    for (final seite in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(m.dx + seite * bricht * r * 0.7, m.dy + bricht * bricht * r * 0.5)
        ..rotate(seite * bricht * 0.3)
        ..clipRect(Rect.fromLTRB(seite < 0 ? -r * 1.3 : 0, -r * 1.3, seite < 0 ? 0 : r * 1.3, r * 1.3));
      final p = Path();
      for (var i = 0; i <= 28; i++) {
        final w = i / 28 * 2 * math.pi, q = r * (1 + 0.07 * math.sin(w * 5 + 1) + 0.04 * math.sin(w * 9));
        i == 0 ? p.moveTo(math.cos(w) * q, math.sin(w) * q) : p.lineTo(math.cos(w) * q, math.sin(w) * q);
      }
      final dunkel = Color.lerp(siegel, Colors.black, 0.28)!;
      c
        ..drawPath(p, Paint()..color = siegel.withValues(alpha: 1 - 0.7 * klappe))
        ..drawCircle(
          Offset.zero,
          r * 0.68,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.09
            ..color = dunkel.withValues(alpha: 1 - 0.7 * klappe),
        )
        ..drawPath(
          Path()
            ..moveTo(-r * 0.34, r * 0.26)
            ..lineTo(-r * 0.34, -r * 0.3)
            ..lineTo(0, 0)
            ..lineTo(r * 0.34, -r * 0.3)
            ..lineTo(r * 0.34, r * 0.26),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.12
            ..strokeJoin = StrokeJoin.round
            ..color = dunkel.withValues(alpha: 1 - 0.7 * klappe),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Umschlag alt) => alt.klappe != klappe || alt.bricht != bricht || alt.siegel != siegel;
}
