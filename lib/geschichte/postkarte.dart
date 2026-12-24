import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../detektei/schreibtisch.dart' show MordakteWortmarke;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'bildkarte.dart';
import 'kapitelwand.dart';
import 'kartei.dart';

/// Ein gelöstes Kapitel als Bild zum Verschicken: das Foto am roten Faden, Sterne und Siegel, sonst
/// nichts. Wer den Fall noch vor sich hat, erfährt daraus nichts.
class Kapitelkarte extends StatelessWidget {
  const Kapitelkarte({super.key, required this.id, required this.nr, required this.titel, required this.sterne, required this.siegel});

  final String id, titel;
  final int nr, sterne;
  final bool siegel;

  /// Vier zu fünf, dreifach aufgenommen ergibt 1080 mal 1350 Punkte.
  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final reihe = Kartei.reiheVon(id);
    // Immer gleich groß, egal welche Schriftgröße auf dem Gerät gilt.
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: groesse,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: f.grund),
              Kulissenbild(akte: reihe == 'geschichte' ? '' : reihe, bild: 1 + nr % 4),
              DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund.withValues(alpha: 0.82), f.grund.withValues(alpha: 0.42), f.grund.withValues(alpha: 0.95)], stops: const [0, 0.45, 0.86]))),
              CustomPaint(painter: _Schnur(f.signal, vorn: false)),
              Positioned(left: 24, right: 24, top: 74, child: Center(child: Fotoabzug(id, titel: titel, breite: 286, sterne: sterne, siegel: siegel, winkel: -0.035))),
              CustomPaint(painter: _Schnur(f.signal, vorn: true)),
              Positioned(
                left: 24,
                right: 24,
                bottom: 22,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.postkarte_geloest(nr), style: MPapierSchrift.titel.copyWith(fontSize: 27, height: 1.05, color: f.papier)),
                          if (siegel) Text(l.siegel_geschafft, style: MPapierSchrift.marke.copyWith(fontSize: 14, color: const Color(0xFFFFE3A0))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const MordakteWortmarke(groesse: 25),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der rote Faden kommt von links oben, läuft um die Nadel und verschwindet rechts.
class _Schnur extends CustomPainter {
  const _Schnur(this.farbe, {required this.vorn});
  final Color farbe;

  /// Über dem Foto nur das Stück zur Nadel und sie selbst.
  final bool vorn;

  @override
  void paint(Canvas canvas, Size size) {
    const nadel = Offset(184, 82);
    if (!vorn) {
      final faden = Paint()..color = farbe..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round;
      final weg = Path()
        ..moveTo(-6, 26)
        ..quadraticBezierTo(92, 74, nadel.dx, nadel.dy)
        ..quadraticBezierTo(284, 66, size.width + 6, 12);
      canvas
        ..drawPath(weg.shift(const Offset(1, 3)), Paint()..color = const Color(0x88000000)..style = PaintingStyle.stroke..strokeWidth = 3..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
        ..drawPath(weg, faden);
      return;
    }
    canvas
      ..drawCircle(nadel + const Offset(2, 5), 7, Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3))
      ..drawCircle(nadel, 8, Paint()..shader = ui.Gradient.radial(nadel - const Offset(3, 3), 11, [Color.lerp(farbe, Colors.white, 0.55)!, farbe, Color.lerp(farbe, Colors.black, 0.4)!], const [0, 0.5, 1]));
  }

  @override
  bool shouldRepaint(_Schnur alt) => alt.farbe != farbe || alt.vorn != vorn;
}

/// Zeigt die Karte, wie sie verschickt wird, darunter der Knopf dafür.
Future<void> zeigePostkarte(BuildContext context, {required String id, required int nr, required String titel, required int sterne, required bool siegel}) {
  final l = L.of(context);
  return zeigeBildkarte(
    context,
    karte: Kapitelkarte(id: id, nr: nr, titel: titel, sterne: sterne, siegel: siegel),
    groesse: Kapitelkarte.groesse,
    schaerfe: Kapitelkarte.schaerfe,
    beschreibung: '${l.postkarte_geloest(nr)}. $titel. ${l.ermittlung_sterne(sterne)}',
    knopf: l.postkarte_teilen,
    datei: 'mordakte-${id.replaceAll('_', '-')}.png',
  );
}
