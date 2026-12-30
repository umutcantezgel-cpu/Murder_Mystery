import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../game/scene/figure_painter.dart';
import '../handgriffe/bild/fundstuecke.dart';
import '../stil/stil.dart';

/// Minuten und Sekunden, etwa `4:05`.
String alsZeit(int sekunden) => '${sekunden ~/ 60}:${'${sekunden % 60}'.padLeft(2, '0')}';

/// Drei Sterne, die verdienten gefüllt. [breite] ist die eines Sterns.
class Sternreihe extends StatelessWidget {
  const Sternreihe(this.da, {super.key, this.breite = 22});
  final List<bool> da;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in da)
          Padding(
            padding: EdgeInsets.only(right: breite * 0.16),
            child: Icon(s ? Icons.star_rounded : Icons.star_outline_rounded, size: breite, color: s ? f.akzentHell : f.linieStark),
          ),
      ],
    );
  }
}

/// Ein gezeichneter Gegenstand im Lichtkegel einer Taschenlampe.
class ImLicht extends StatelessWidget {
  const ImLicht(this.was, {super.key, this.farbe, this.hoehe = 120});
  final String was;
  final String? farbe;
  final double hoehe;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: hoehe,
      width: hoehe * 1.25,
      child: CustomPaint(painter: _ImLicht(was, farbe == null ? null : Color(int.parse(farbe!.replaceFirst('#', ''), radix: 16) | 0xFF000000))),
    ),
  );
}

class _ImLicht extends CustomPainter {
  _ImLicht(this.was, this.farbe);
  final String was;
  final Color? farbe;

  @override
  void paint(Canvas c, Size size) {
    final m = size.center(Offset.zero);
    final kegel = Rect.fromCenter(center: m, width: size.width, height: size.height);
    c.drawOval(
      kegel,
      Paint()
        ..shader = const RadialGradient(colors: [Color(0xFFFFE9B8), Color(0x99E2B66A), Color(0x00E2B66A)], stops: [0, 0.55, 1]).createShader(kegel),
    );
    final d = fundstuecke[was];
    if (d == null) return;
    final k = math.min(size.width * 0.62 / d.breite, size.height * 0.72 / d.hoehe);
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(-0.12)
      ..scale(k);
    maleFundstueck(c, was, was.length * 7, farbe: farbe);
    c.restore();
  }

  @override
  bool shouldRepaint(_ImLicht alt) => alt.was != was || alt.farbe != farbe;
}

/// Eine dunkle Tafel über der Szene. Ihr Hauptknopf bekommt die Tasten.
class Auflage extends StatefulWidget {
  const Auflage({super.key, required this.child, this.unten = false, this.breite = 560, this.fokus, this.darueber});
  final Widget child;

  /// Ändert sich, wenn neue Knöpfe dastehen: Dann bekommt der wichtigste wieder die Tasten.
  final Object? fokus;

  /// Was hinter der Tafel steht und mit ihr steigt und fällt. Es bekommt den Platz, den sie übrig lässt.
  final Widget? darueber;

  /// Unten im Bild statt in der Mitte: Man sieht noch, wo man steht.
  final bool unten;
  final double breite;

  @override
  State<Auflage> createState() => _AuflageState();
}

class _AuflageState extends State<Auflage> {
  final _bereich = FocusScopeNode(debugLabel: 'Auflage');

  @override
  void initState() {
    super.initState();
    _waehle();
  }

  void _waehle() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _bereich.requestFocus();
    MFokus.hauptknopf(_bereich)?.requestFocus();
  });

  @override
  void didUpdateWidget(Auflage alt) {
    super.didUpdateWidget(alt);
    if (alt.fokus != widget.fokus) _waehle();
  }

  @override
  void dispose() {
    _bereich.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    Widget tafel = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.breite),
      child: Material(
        color: Color.alphaBlend(f.flaeche.withValues(alpha: 0.96), f.grund),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MMass.r20),
          side: BorderSide(color: f.linieStark),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(padding: const EdgeInsets.all(MMass.s20), child: widget.child),
      ),
    );
    if (widget.darueber case final oben?) {
      final unten = tafel;
      tafel = LayoutBuilder(
        builder: (context, platz) => Column(
          children: [
            Expanded(child: oben),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: platz.maxHeight),
              child: AnimatedSize(duration: MBewegung.schnell(context), curve: Curves.easeOutCubic, alignment: Alignment.topCenter, child: unten),
            ),
          ],
        ),
      );
    }
    return FocusScope(
      node: _bereich,
      child: SafeArea(
        minimum: const EdgeInsets.all(MMass.s16),
        child: Align(
          alignment: widget.unten ? Alignment.bottomCenter : Alignment.center,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MBewegung.schnell(context),
            curve: Curves.easeOutCubic,
            builder: (context, k, child) => Opacity(
              opacity: k,
              child: Transform.translate(offset: Offset(0, 24 * (1 - k)), child: child),
            ),
            child: tafel,
          ),
        ),
      ),
    );
  }
}

/// Der Detektiv in der Hocke, als Zeichen für den Knopf zum Ducken.
class DuckBild extends StatelessWidget {
  const DuckBild({super.key, required this.look, this.hoehe = 46});
  final LookDef look;
  final double hoehe;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: hoehe, child: CustomPaint(painter: _DuckBild(look)));
}

class _DuckBild extends CustomPainter {
  _DuckBild(this.look);
  final LookDef look;
  static final _maler = FigurePainter();

  @override
  void paint(Canvas c, Size size) {
    c
      ..save()
      ..scale(size.height / 52);
    _maler.standing(c, Offset(size.width / size.height * 26 - 3, 48), FigureLook.fromLook(look), facing: 0, hocke: 1, shadow: false);
    c.restore();
  }

  @override
  bool shouldRepaint(_DuckBild alt) => alt.look != look;
}

/// Ein Knopf mit seiner Taste daneben (PC).
class MitTaste extends StatelessWidget {
  const MitTaste({super.key, required this.child, this.taste});
  final Widget child;
  final Widget? taste;

  @override
  Widget build(BuildContext context) => taste == null
      ? child
      : Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IgnorePointer(child: taste),
            const SizedBox(width: MMass.s8),
            child,
          ],
        );
}

/// Runder Knopf über der Szene. Er nimmt nie die Tasten an sich, die gehören dem Laufen.
class RundKnopf extends StatelessWidget {
  const RundKnopf({super.key, this.icon, this.bild, required this.text, required this.onTap, this.gross = false, this.riesig = false, this.an = false, this.zahl});
  final IconData? icon;
  final Widget? bild;
  final String text;
  final VoidCallback? onTap;
  final bool gross, riesig, an;
  final int? zahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final g = riesig ? 88.0 : gross ? 68.0 : MMass.tippflaeche;
    return ExcludeFocus(
      child: Badge(
        isLabelVisible: zahl != null,
        offset: const Offset(-6, 4),
        label: Text('${zahl ?? ''}'),
        backgroundColor: f.akzent,
        textColor: f.akzentAuf,
        child: IconButton.filled(
          onPressed: onTap,
          tooltip: text,
          isSelected: gross && zahl == null ? an : null,
          icon: bild ?? Icon(icon, size: riesig ? 44 : gross ? 34 : 24),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            backgroundColor: an ? f.akzent : f.flaeche.withValues(alpha: 0.9),
            foregroundColor: an ? f.akzentAuf : f.papier,
            disabledBackgroundColor: f.flaeche.withValues(alpha: 0.45),
            disabledForegroundColor: f.papierLeise.withValues(alpha: 0.6),
            minimumSize: Size(g, g),
            side: BorderSide(color: an ? f.akzentHell : f.linieStark),
          ),
        ),
      ),
    );
  }
}
