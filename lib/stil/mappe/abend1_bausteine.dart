
import 'package:flutter/material.dart';

import '../tokens.dart';
import 'zeichen.dart';

import '../widgets/m_ganze_worte.dart';

export '../widgets/m_ganze_worte.dart';

// Bausteine des Abends (Rundenuhr, aufgeschlagene Mappe, Stempelzeile,
// Umschlag). Sie zeigen keine eigenen Texte; jede Beschriftung kommt vom
// Bildschirm.

/// Ist [breite] schmal im Verhältnis zur Schriftgröße? Dann stehen Bilder über
/// statt neben dem Text, und Ränder werden enger (320 px bei 200 % Schrift).
bool schmalFuerSchrift(BuildContext context, double breite) => breite < 60 + 150 * MediaQuery.textScalerOf(context).scale(1);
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
