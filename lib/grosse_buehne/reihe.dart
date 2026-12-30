import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../stil/stil.dart';
import '../ui/als_bild.dart';

/// Jemand in der ersten Reihe.
typedef Sitzplatz = ({Platz platz, Color farbe, bool da, bool dran, bool fertig, String? dazu, String? ruf});

/// Alle, die mitspielen, unten auf der Leinwand: wer dran ist, rückt vor, wer so weit ist, bekommt einen Haken, und wer
/// etwas ruft, hat eine Sprechblase über dem Kopf.
class ErsteReihe extends StatelessWidget {
  const ErsteReihe(this.leute, {super.key});
  final List<Sitzplatz> leute;

  static const hoehe = 158.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: hoehe,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(top: 46, child: AlsBild(child: CustomPaint(painter: _Bruestung(MFarben.von(context).grund)))),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) {
              final je = math.min(190.0, (box.maxWidth - 150) / math.max(1, leute.length)), g = math.min(96.0, je * 0.72);
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [for (final p in leute) SizedBox(width: je, child: _Platz(p, g, key: ValueKey('reihe-${p.platz.name}')))],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _Platz extends StatelessWidget {
  const _Platz(this.p, this.g, {super.key});
  final Sitzplatz p;
  final double g;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context), ruhig = MediaQuery.disableAnimationsOf(context), dauer = ruhig ? Duration.zero : const Duration(milliseconds: 380);
    return Semantics(
      label: [p.platz.name, ?p.ruf].join(': '),
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSlide(
                duration: dauer,
                curve: Curves.easeOutBack,
                offset: Offset(0, p.dran ? -0.14 : 0),
                child: AnimatedScale(
                  duration: dauer,
                  curve: Curves.easeOutBack,
                  alignment: Alignment.bottomCenter,
                  scale: p.dran ? 1.16 : 1,
                  child: Opacity(
                    opacity: p.da ? 1 : 0.4,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Kopf(p.platz, p.farbe, groesse: g, name: false),
                        if (p.fertig) Positioned(right: -8, top: -6, child: _Haken(g * 0.42)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: 32,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(p.dazu == null ? p.platz.name : '${p.platz.name}  ${p.dazu}', maxLines: 1, style: s.text.copyWith(fontSize: 25, height: 1.2, fontWeight: FontWeight.w700, color: p.dran ? f.akzent : null)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
          if (p.ruf case final ruf?) Positioned(bottom: g + 56, child: _Blase(ruf, key: ValueKey(ruf))),
        ],
      ),
    );
  }
}

class _Haken extends StatelessWidget {
  const _Haken(this.g);
  final double g;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutBack,
    builder: (_, t, kind) => Transform.scale(scale: t, child: kind),
    child: Container(
      width: g,
      height: g,
      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF2F8F5B), border: Border.all(color: const Color(0xFFFFF6E0), width: 2.5)),
      child: Icon(Icons.check_rounded, size: g * 0.66, color: const Color(0xFFFFF6E0)),
    ),
  );
}

/// Ein Zuruf über dem Kopf, vom Sofa aus zu lesen.
class _Blase extends StatelessWidget {
  const _Blase(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutBack,
    builder: (_, t, kind) => Transform.scale(scale: t, alignment: Alignment.bottomCenter, child: kind),
    child: CustomPaint(
      painter: const _Blasenmaler(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Text(text, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: 30, height: 1.15, fontWeight: FontWeight.w700)),
      ),
    ),
  );
}

class _Blasenmaler extends CustomPainter {
  const _Blasenmaler();

  @override
  void paint(Canvas c, Size s) {
    final m = s.width / 2, u = s.height - 14, form = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0, 0, s.width, u), const Radius.circular(20)))
      ..addPolygon([Offset(m - 13, u - 1), Offset(m + 13, u - 1), Offset(m - 2, s.height)], true);
    c
      ..drawPath(form.shift(const Offset(0, 4)), Paint()..color = const Color(0x66000000))
      ..drawPath(form, Paint()..color = MDruck.karteikarte);
  }

  @override
  bool shouldRepaint(_Blasenmaler alt) => false;
}

/// Die Brüstung vor der ersten Reihe: dunkles Holz mit einer Messingleiste.
class _Bruestung extends CustomPainter {
  const _Bruestung(this.grund);
  final Color grund;

  @override
  void paint(Canvas c, Size s) {
    c
      ..drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, s.height), [grund.withValues(alpha: 0), grund.withValues(alpha: 0.92)], const [0, 0.55]))
      ..drawRect(Rect.fromLTWH(0, s.height - 9, s.width, 9), Paint()..shader = ui.Gradient.linear(Offset(0, s.height - 9), Offset(0, s.height), const [Color(0xFFF1CB74), Color(0xFF8A5A22)]));
  }

  @override
  bool shouldRepaint(_Bruestung alt) => alt.grund != grund;
}
