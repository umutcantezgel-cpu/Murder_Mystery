import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens.dart';
import 'aktenmappe.dart';
import 'zeichen.dart';

import '../widgets/m_ganze_worte.dart';

export '../widgets/m_ganze_worte.dart';

// Bausteine des Abends (Rundenuhr, aufgeschlagene Mappe, Stempelzeile,
// Umschlag). Sie zeigen keine eigenen Texte; jede Beschriftung kommt vom
// Bildschirm.

/// Ist [breite] schmal im Verhältnis zur Schriftgröße? Dann stehen Bilder über
/// statt neben dem Text, und Ränder werden enger (320 px bei 200 % Schrift).
bool schmalFuerSchrift(BuildContext context, double breite) => breite < 60 + 150 * MediaQuery.textScalerOf(context).scale(1);
/// Die Uhr einer Runde: ein Ring aus Licht, der mit der Zeit kürzer wird, in der Mitte groß [fenster].
class MTaschenuhr extends StatelessWidget {
  const MTaschenuhr({
    super.key,
    required this.anteil,
    this.sekunden = 0,
    this.groesse = 280,
    this.fenster,
    this.stempel,
  });

  /// Restzeit als Anteil der vollen Zeit (1 bis 0).
  final double anteil;

  /// Laufende Sekunden; ein kleiner Punkt wandert damit außen um den Ring.
  final int sekunden;

  final double groesse;

  /// Restzeit als Schrift.
  final Widget? fenster;

  /// Hinweis über der Zeit (z. B. „Pause“).
  final Widget? stempel;

  static const hoeheZuBreite = 1.0;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final rest = anteil.clamp(0.0, 1.0);
    return SizedBox.square(
      dimension: groesse,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: rest),
                duration: MBewegung.normal(context),
                curve: Curves.easeOutCubic,
                builder: (context, a, _) => CustomPaint(
                  painter: _RingMaler(anteil: a, sekunde: sekunden % 60, grund: f.grund, licht: rest < 0.2 ? f.signal : f.akzent, leise: f.papier),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(groesse * 0.2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (stempel != null) Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: stempel)),
                if (fenster != null) Flexible(flex: 2, child: FittedBox(fit: BoxFit.contain, child: fenster)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingMaler extends CustomPainter {
  _RingMaler({required this.anteil, required this.sekunde, required this.grund, required this.licht, required this.leise});

  final double anteil;
  final int sekunde;
  final Color grund;
  final Color licht;
  final Color leise;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(m, r * 0.98, Paint()..color = grund.withValues(alpha: 0.72));
    final strich = Paint()..strokeCap = StrokeCap.butt;
    for (var i = 0; i < 60; i++) {
      final w = i * math.pi / 30 - math.pi / 2;
      final d = Offset(math.cos(w), math.sin(w));
      final gross = i % 5 == 0;
      strich
        ..strokeWidth = gross ? 2.4 : 1
        ..color = i == sekunde ? licht : leise.withValues(alpha: gross ? 0.5 : 0.22);
      canvas.drawLine(m + d * (r * (gross || i == sekunde ? 0.88 : 0.905)), m + d * (r * 0.95), strich);
    }
    final bahn = Rect.fromCircle(center: m, radius: r * 0.78);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.085;
    canvas.drawArc(bahn, 0, 2 * math.pi, false, ring..color = leise.withValues(alpha: 0.12));
    if (anteil > 0.0005) canvas.drawArc(bahn, -math.pi / 2, 2 * math.pi * anteil, false, ring..color = licht);
  }

  @override
  bool shouldRepaint(_RingMaler alt) => alt.anteil != anteil || alt.sekunde != sekunde || alt.licht != licht || alt.grund != grund;
}
/// Tafel für die laufende Arbeit an einer Akte ([MAktenmappe] mit weniger Rand).
class MOffeneMappe extends StatelessWidget {
  const MOffeneMappe({
    super.key,
    required this.child,
    this.reiter,
    this.farbe,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 20),
  });

  final Widget child;
  final String? reiter;
  final Color? farbe;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => MAktenmappe(reiter: reiter, farbe: farbe, padding: padding, child: child);
}

/// Stempelabdruck als Zeile mit echtem Text: doppelter Rahmen, Schreibmaschine
/// in Stempelfarbe, abgenutzte Farbe. Anders als [MStempel] bleibt der Text ein
/// gewöhnlicher Text (für Bildschirmleser und Tests in Originalschreibung) und
/// darf umbrechen. Mit [aufschlagen] knallt er beim ersten Aufbau auf das Blatt,
/// außer bei „Bewegung reduzieren“.
class MStempelZeile extends StatefulWidget {
  const MStempelZeile(
    this.text, {
    super.key,
    this.farbe = MRoh.stempelRot,
    this.winkel = -0.03,
    this.groesse = 15,
    this.aufschlagen = false,
    this.grund,
  });

  final String text;
  final Color farbe;

  /// Untergrund innerhalb des Rahmens (z. B. ein Etikett auf dem Uhrglas); ohne Angabe durchsichtig.
  final Color? grund;

  /// Drehung in Bogenmaß.
  final double winkel;

  /// Schriftgröße (Skala: 13, 15, 17).
  final double groesse;
  final bool aufschlagen;

  @override
  State<MStempelZeile> createState() => _MStempelZeileState();
}

class _MStempelZeileState extends State<MStempelZeile> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.aufschlagen || MBewegung.ruhig(context)) {
      _c.value = 1;
    } else if (_c.status == AnimationStatus.dismissed) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.farbe;
    // Rahmen und Innenabstand zusammen.
    const rahmen = 29.0;
    final abdruck = LayoutBuilder(
      builder: (context, box) {
        final stil = MRohSchrift.zwischentitel.copyWith(fontSize: widget.groesse * 1.25, height: 1.15, color: f);
        // Ein langes Wort wird kleiner gestempelt statt mitten im Wort umzubrechen.
        final groesse = ganzeWorteGroesse(context, widget.text, stil, box.maxWidth - rahmen, minimum: 11);
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 5, 12, 5),
          decoration: BoxDecoration(
            color: widget.grund ?? f.withValues(alpha: 0.12),
            border: Border.all(color: f, width: 2.2),
            borderRadius: BorderRadius.circular(MMass.r6),
          ),
          child: Text(widget.text, style: stil.copyWith(fontSize: groesse)),
        );
      },
    );
    return AnimatedBuilder(
      animation: _c,
      builder: (context, kind) {
        final t = Curves.easeOutBack.transform(_c.value.clamp(0.0, 1.0));
        return Opacity(
          opacity: _c.value.clamp(0.0, 1.0),
          child: Transform.rotate(angle: widget.winkel, child: Transform.scale(scale: 2.4 - 1.4 * t, child: kind)),
        );
      },
      child: abdruck,
    );
  }
}
/// Versiegelter Umschlag oder, [offen], die Tafel, die herausgezogen wurde.
///
/// Zu: dunkle Hülle in der Farbe der Akte mit Lasche und Siegel. Offen: nur der Inhalt, unter
/// dem ein Streifen der Hülle liegt.
class MUmschlag extends StatelessWidget {
  const MUmschlag({
    super.key,
    required this.child,
    this.offen = true,
    this.siegel,
    this.siegelFarbe,
    this.rand = 14,
  });

  final Widget child;
  final bool offen;
  final String? siegel;

  /// Ohne Angabe der Signalton der Akte.
  final Color? siegelFarbe;

  /// Abstand des Inhalts zum Rand der Hülle (offen).
  final double rand;

  static const _lasche = 58.0;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final wachs = siegelFarbe ?? f.signal;
    if (offen) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          painter: _HuelleMaler(f.nachtOben, f.akzent, _lasche),
          child: Padding(padding: const EdgeInsets.fromLTRB(22, _lasche + 34, 22, 24), child: MFlaeche.dunkel(child: child)),
        ),
        if (siegel != null)
          Positioned(top: _lasche - 26, left: 0, right: 0, child: Center(child: MSiegel(kuerzel: siegel!, farbe: wachs, groesse: 54))),
      ],
    );
  }
}

class _HuelleMaler extends CustomPainter {
  _HuelleMaler(this.farbe, this.licht, this.lasche);

  final Color farbe;
  final Color licht;
  final double lasche;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final koerper = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    canvas.drawShadow(Path()..addRRect(koerper), Colors.black, 12, false);
    canvas.drawRRect(
      koerper,
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(farbe, Colors.white, 0.16)!, Color.lerp(farbe, Colors.white, 0.04)!]).createShader(rect),
    );
    final klappe = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, lasche)
      ..close();
    canvas.save();
    canvas.clipRRect(koerper);
    canvas.drawShadow(klappe, Colors.black, 5, false);
    canvas.drawPath(klappe, Paint()..color = Color.lerp(farbe, Colors.white, 0.22)!);
    canvas.drawPath(
      klappe,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = licht.withValues(alpha: 0.55),
    );
    canvas.restore();
    canvas.drawRRect(
      koerper.deflate(0.7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = licht.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(_HuelleMaler alt) => alt.farbe != farbe || alt.licht != licht || alt.lasche != lasche;
}
