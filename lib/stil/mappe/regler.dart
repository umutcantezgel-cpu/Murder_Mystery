import 'package:flutter/material.dart';

import '../tokens.dart';

/// Die Spur eines Reglers in „Nachtkino“: eine Reihe schräger Striche, die bis zum Griff leuchten,
/// wie der Pegel an einem Mischpult. Bei Stufen steht je Stufe ein Strich.
class MPegelSpur extends SliderTrackShape with BaseSliderTrackShape {
  const MPegelSpur();

  static const _breite = 5.0;
  static const _luecke = 4.0;
  static const _schraege = 5.0;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
  }) {
    final r = getPreferredRect(parentBox: parentBox, offset: offset, sliderTheme: sliderTheme, isEnabled: isEnabled, isDiscrete: isDiscrete);
    if (r.width <= 0) return;
    final an = Paint()..color = ColorTween(begin: sliderTheme.disabledActiveTrackColor, end: sliderTheme.activeTrackColor).evaluate(enableAnimation)!;
    final aus = Paint()..color = ColorTween(begin: sliderTheme.disabledInactiveTrackColor, end: sliderTheme.inactiveTrackColor).evaluate(enableAnimation)!;
    final anzahl = (r.width / (_breite + _luecke)).floor().clamp(1, 400);
    final schritt = r.width / anzahl;
    final links = textDirection == TextDirection.ltr;
    for (var i = 0; i < anzahl; i++) {
      final x = r.left + i * schritt;
      final mitte = x + schritt / 2;
      // Die Striche wachsen nach oben: links leise, rechts laut.
      final anteil = links ? i / anzahl : 1 - i / anzahl;
      final hoehe = r.height * (0.4 + 0.6 * anteil);
      final unten = r.bottom;
      final oben = unten - hoehe;
      final leuchtet = links ? mitte <= thumbCenter.dx : mitte >= thumbCenter.dx;
      context.canvas.drawPath(
        Path()
          ..moveTo(x + _schraege * hoehe / r.height, oben)
          ..lineTo(x + _schraege * hoehe / r.height + _breite, oben)
          ..lineTo(x + _breite, unten)
          ..lineTo(x, unten)
          ..close(),
        leuchtet ? an : aus,
      );
    }
  }
}

/// Der Griff eines Reglers: ein schräger heller Schieber mit einem Strich in der Farbe der Akte.
class MSchieberGriff extends SliderComponentShape {
  const MSchieberGriff();

  static const groesse = Size(20, 34);

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => groesse;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final c = context.canvas;
    final h = groesse.height + 4 * activationAnimation.value;
    final b = groesse.width + 2 * activationAnimation.value;
    const s = 8.0;
    Path schieber(double b, double h, double s) => Path()
      ..moveTo(center.dx - b / 2 + s, center.dy - h / 2)
      ..lineTo(center.dx + b / 2, center.dy - h / 2)
      ..lineTo(center.dx + b / 2 - s, center.dy + h / 2)
      ..lineTo(center.dx - b / 2, center.dy + h / 2)
      ..close();
    final form = schieber(b, h, s);
    c.drawShadow(form, Colors.black, 4, false);
    c.drawPath(form, Paint()..color = ColorTween(begin: sliderTheme.disabledThumbColor, end: sliderTheme.thumbColor).evaluate(enableAnimation)!);
    c.drawPath(
      schieber(4, h * 0.5, 2.4),
      Paint()..color = ColorTween(begin: sliderTheme.disabledInactiveTrackColor, end: sliderTheme.activeTrackColor).evaluate(enableAnimation)!,
    );
  }
}

/// Schieberegler in den Farben der Akte.
class MPapierRegler extends StatelessWidget {
  const MPapierRegler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 18,
        trackShape: const MPegelSpur(),
        activeTrackColor: f.akzent,
        inactiveTrackColor: f.papier.withValues(alpha: 0.2),
        disabledActiveTrackColor: f.papier.withValues(alpha: 0.24),
        disabledInactiveTrackColor: f.papier.withValues(alpha: 0.1),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        thumbColor: f.papier,
        disabledThumbColor: Color.lerp(f.grund, f.papier, 0.4),
        thumbShape: const MSchieberGriff(),
        overlayColor: f.akzentSchwach,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      child: MQuerRegler(child: child),
    );
  }
}

/// Einen [Slider] stellen nur links und rechts. Sonst nimmt er am Rechner auch hoch und runter, und vom Steuerkreuz
/// aus kommt niemand mehr von ihm weg. [MPapierRegler] bringt das schon mit.
class MQuerRegler extends StatelessWidget {
  const MQuerRegler({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(data: MediaQuery.of(context).copyWith(navigationMode: NavigationMode.directional), child: child);
}

/// Eine Zeile mit Regler: Name links, der Wert groß rechts, darunter der Pegel.
class MReglerZeile extends StatelessWidget {
  const MReglerZeile({
    super.key,
    required this.text,
    required this.wert,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.stufen,
    this.anzeige,
  });

  final String text;
  final double wert;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? stufen;

  /// Der Wert als Text, sonst in Prozent.
  final String Function(double wert)? anzeige;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final an = onChanged != null;
    final sagt = anzeige ?? (double v) => '${(v * 100).round()} %';
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: Text(text, style: s.text.copyWith(color: an ? f.papier : f.papierLeise))),
                const SizedBox(width: MMass.s8),
                Text(sagt(wert), style: s.zwischentitel.copyWith(fontSize: 22, height: 1, color: an ? f.akzentHell : f.papierLeise)),
              ],
            ),
          ),
          Semantics(
            label: text,
            child: MPapierRegler(
              child: Slider(
                value: wert.clamp(min, max),
                min: min,
                max: max,
                divisions: stufen,
                onChanged: onChanged,
                onChangeEnd: onChangeEnd,
                semanticFormatterCallback: sagt,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
