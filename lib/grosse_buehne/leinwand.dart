import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../bunterabend/buehne.dart' show maleSamt;
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../stil/stil.dart';
import '../ui/als_bild.dart';

/// Alles, was auf dem großen Bildschirm steht: ein Theatersaal, und darin immer dieselbe Fläche, neunhundert Einheiten
/// hoch und so breit, wie der Bildschirm es hergibt. So sitzt am Fernseher, am Rechner und am Tablet alles gleich, und
/// vom Sofa aus ist die Schrift überall gleich gut zu lesen.
class Leinwand extends StatelessWidget {
  const Leinwand({super.key, required this.onZu, this.vorhang = true, required this.child});

  static const hoehe = 900.0;

  /// Schmaler und breiter wird die Fläche nicht, dann bleibt außen Saal.
  static const _schmal = 1.3, _breit = 1.95;

  final VoidCallback onZu;

  /// Samt an den Seiten und oben. Aus, wo ein Bild die ganze Bühne braucht.
  final bool vorhang;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Scaffold(
      backgroundColor: f.grund,
      body: LayoutBuilder(
        builder: (context, box) {
          final flaeche = Size(hoehe * (box.maxWidth / math.max(1, box.maxHeight)).clamp(_schmal, _breit), hoehe);
          final mass = math.min(box.maxWidth / flaeche.width, box.maxHeight / hoehe), mq = MediaQuery.of(context);
          return Stack(
            children: [
              Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Saalmaler(f.flaecheHoch, f.grund, f.akzent, vorhang, box.maxHeight / hoehe)))),
              Positioned.fill(
                child: FittedBox(
                  child: SizedBox.fromSize(
                    size: flaeche,
                    child: MediaQuery(
                      data: mq.copyWith(size: flaeche, textScaler: TextScaler.noScaling, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero, viewInsets: EdgeInsets.zero, devicePixelRatio: mq.devicePixelRatio * math.max(1, mass)),
                      child: child,
                    ),
                  ),
                ),
              ),
              // Verschwindet auf dem Fernseher im Samt, am Rechner findet ihn die Maus.
              Positioned(top: mq.padding.top + 6, right: 8, child: Opacity(opacity: 0.6, child: ZuKnopf(onZu: onZu))),
            ],
          );
        },
      ),
    );
  }
}

/// Die Rückwand in den Farben des Spiels, davor links und rechts der Samt und oben die Bögen.
class _Saalmaler extends CustomPainter {
  const _Saalmaler(this.wand, this.dunkel, this.licht, this.vorhang, this.mass);
  final Color wand, dunkel, licht;
  final bool vorhang;
  final double mass;

  @override
  void paint(Canvas c, Size s) {
    final m = mass, mitte = Offset(s.width / 2, s.height * 0.42);
    c
      ..drawRect(Offset.zero & s, Paint()..color = dunkel)
      ..drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.radial(mitte, s.width * 0.62, [Color.lerp(wand, licht, 0.1)!, Color.lerp(wand, dunkel, 0.35)!, dunkel], const [0, 0.5, 1]));
    // Zwei Scheinwerfer von oben, kaum zu sehen.
    for (final seite in const [-1.0, 1.0]) {
      final von = Offset(s.width / 2 + seite * s.width * 0.34, -40 * m), kegel = Path()
        ..moveTo(von.dx, von.dy)
        ..lineTo(s.width / 2 - seite * s.width * 0.1 - 230 * m, s.height)
        ..lineTo(s.width / 2 - seite * s.width * 0.1 + 230 * m, s.height)
        ..close();
      c.drawPath(kegel, Paint()..shader = ui.Gradient.linear(von, Offset(s.width / 2, s.height), [licht.withValues(alpha: 0.13), licht.withValues(alpha: 0)]));
    }
    if (!vorhang) return;
    final b = 58 * m;
    for (final links in const [true, false]) {
      final r = links ? Rect.fromLTWH(0, 0, b, s.height) : Rect.fromLTWH(s.width - b, 0, b, s.height);
      c.drawRect(r.shift(Offset(links ? 9 * m : -9 * m, 0)), Paint()..color = const Color(0x59000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * m));
      maleSamt(c, r, falte: 29 * m, saum: false);
    }
    _boegen(c, s.width, 46 * m);
  }

  static void _boegen(Canvas c, double breite, double h) {
    const gold = Color(0xFFE3B346);
    final n = math.max(5, (breite / (h * 3.6)).round()), b = breite / n;
    for (var i = 0; i < n; i++) {
      final x = i * b, bogen = Path()
        ..moveTo(x, 0)
        ..lineTo(x + b, 0)
        ..lineTo(x + b, h * 0.5)
        ..quadraticBezierTo(x + b / 2, h * 1.45, x, h * 0.5)
        ..close();
      c
        ..drawPath(bogen.shift(Offset(0, h * 0.12)), Paint()..color = const Color(0x66000000))
        ..drawPath(bogen, Paint()..shader = ui.Gradient.radial(Offset(x + b / 2, 0), b * 0.6, const [Color(0xFFB9588F), Color(0xFF7A2859), Color(0xFF4A1335)], const [0, 0.55, 1]))
        ..drawPath(
          Path()
            ..moveTo(x, h * 0.5)
            ..quadraticBezierTo(x + b / 2, h * 1.45, x + b, h * 0.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = h * 0.075
            ..color = gold,
        );
      if (i > 0) c.drawOval(Rect.fromCenter(center: Offset(x, h * 0.72), width: h * 0.17, height: h * 0.34), Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(_Saalmaler alt) => alt.wand != wand || alt.dunkel != dunkel || alt.licht != licht || alt.vorhang != vorhang || alt.mass != mass;
}

/// Schriften für die Leinwand, vom Sofa aus zu lesen.
class Saalschrift {
  Saalschrift.von(BuildContext context) : _s = MSchrift.von(context), _f = MFarben.von(context);
  final MSchrift _s;
  final MFarben _f;

  TextStyle get marke => _s.marke.copyWith(fontSize: 27, height: 1.1, color: _f.akzentHell);
  TextStyle get titel => _s.titel.copyWith(fontSize: 74, height: 1);
  TextStyle get ueber => _s.ueberschrift.copyWith(fontSize: 38, height: 1.12);
  TextStyle get text => _s.text.copyWith(fontSize: 29, height: 1.32);
  TextStyle get fett => text.copyWith(fontWeight: FontWeight.w700);
}

/// Eine Seite auf der Leinwand: oben Marke und Titel, in der Mitte das Bild, unten die erste Reihe.
class Saalseite extends StatelessWidget {
  const Saalseite({super.key, this.marke, this.titel, this.text, this.ecke, this.reihe, required this.child});
  final String? marke, titel, text;

  /// Oben rechts, etwa der Code zum Dazukommen oder eine Uhr.
  final Widget? ecke;
  final Widget? reihe;
  final Widget child;

  static const rand = 96.0;

  @override
  Widget build(BuildContext context) {
    final s = Saalschrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(rand, 74, rand, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (marke case final m?) Padding(padding: const EdgeInsets.only(bottom: 9), child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.marke)),
                    if (titel case final t?) FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(t, maxLines: 1, style: s.titel)),
                    if (text case final t?) Padding(padding: const EdgeInsets.only(top: 6), child: Text(t, maxLines: 2, overflow: TextOverflow.ellipsis, style: s.text)),
                  ],
                ),
              ),
              if (ecke case final e?) Padding(padding: const EdgeInsets.only(left: 30), child: e),
            ],
          ),
        ),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(rand, 22, rand, 14), child: child)),
        reihe ?? const SizedBox(height: 40),
      ],
    );
  }
}

/// Zeigt [child] um den [faktor] größer, damit ein Zettel, der fürs Handy gemacht ist, auch vom Sofa aus zu lesen ist.
/// Ist nicht genug Höhe da, wird er wieder kleiner.
class Lupe extends StatelessWidget {
  const Lupe({super.key, this.faktor = 1.4, this.alignment = Alignment.topCenter, required this.child});
  final double faktor;
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final mq = MediaQuery.of(context);
      return SizedBox(
        width: box.maxWidth,
        child: FittedBox(
          alignment: alignment,
          child: SizedBox(width: box.maxWidth / faktor, child: MediaQuery(data: mq.copyWith(devicePixelRatio: mq.devicePixelRatio * math.max(1, faktor)), child: child)),
        ),
      );
    },
  );
}

/// Eine Seite, die für den Schreibtisch gemacht ist, für den Blick vom Sofa: Sie glaubt, der Schirm sei um [faktor] kleiner.
class Vomsofa extends StatelessWidget {
  const Vomsofa({super.key, required this.faktor, required this.child});
  final double faktor;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final g = box.biggest / faktor, mq = MediaQuery.of(context);
      return FittedBox(
        child: SizedBox.fromSize(
          size: g,
          child: MediaQuery(data: mq.copyWith(size: g, padding: mq.padding / faktor, viewInsets: mq.viewInsets / faktor, viewPadding: mq.viewPadding / faktor, devicePixelRatio: mq.devicePixelRatio * faktor), child: child),
        ),
      );
    },
  );
}

/// Wie [Lupe], nur für Texte, die mal kurz und mal lang sind: Passt der Inhalt so nicht, wird er kleiner und bleibt dabei
/// so breit wie sein Platz, statt schmal in der Mitte zu stehen.
class Passlupe extends SingleChildRenderObjectWidget {
  const Passlupe({super.key, this.faktor = 1.45, required Widget super.child});
  final double faktor;

  @override
  RenderPasslupe createRenderObject(BuildContext context) => RenderPasslupe(faktor);

  @override
  void updateRenderObject(BuildContext context, RenderPasslupe renderObject) => renderObject.faktor = faktor;
}

class RenderPasslupe extends RenderBox with RenderObjectWithChildMixin<RenderBox> {
  RenderPasslupe(this._faktor);
  double _faktor, _mass = 1;
  double get faktor => _faktor;
  set faktor(double x) {
    if (x == _faktor) return;
    _faktor = x;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final kind = child;
    if (kind == null) return;
    _mass = _faktor;
    while (_mass > 0.6 && kind.getDryLayout(BoxConstraints.tightFor(width: size.width / _mass)).height * _mass > size.height) {
      _mass -= 0.05;
    }
    kind.layout(BoxConstraints.tightFor(width: size.width / _mass));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.scaleByDouble(_mass, _mass, 1, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    final kind = child;
    if (kind == null) {
      layer = null;
      return;
    }
    layer = context.pushTransform(needsCompositing, offset, Matrix4.diagonal3Values(_mass, _mass, 1), (c, o) => c.paintChild(kind, o), oldLayer: layer as TransformLayer?);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(transform: Matrix4.diagonal3Values(_mass, _mass, 1), position: position, hitTest: (r, p) => child?.hitTest(r, position: p) ?? false);
}
