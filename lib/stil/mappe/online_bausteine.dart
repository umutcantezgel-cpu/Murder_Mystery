import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tokens.dart';
import 'blatt.dart';
import 'material.dart';
import 'zeichen.dart';

/// Bausteine der Online-Bildschirme (Lobby, Beitritt, Gastansicht):
/// Fotoabzug ohne Bild, Taschenuhr fürs Warten, Platzkarte mit Abriss,
/// Protokollstreifen, Stimmkreis eines Stimmzettels, geschlossener Aktendeckel
/// und eine Bildzeile, die bei wenig Platz umbricht.
///
/// Alles ist Darstellung: Zierde bleibt für den Bildschirmleser stumm, Muster
/// kommen aus [MaterialZufall] und hängen nie vom Spielstand ab.

/// Dunkle Tinte eines grünen Stempels („Bereit“, „Gelesen“) auf Papier.
const mOnlineStempelGruen = Color(0xFF2F6B37);

// ------------------------------------------------------------ Silhouette

/// Fotoabzug ohne Bild: weißer Rand wie [MFotoabzug], darin der Schattenriss
/// einer noch unbekannten Person (Hut oder bloßer Kopf, je nach [samen]).
/// Für Plätze, deren Rolle noch niemand kennt, und für Bots.
class MOnlineSilhouette extends StatelessWidget {
  const MOnlineSilhouette({
    super.key,
    this.groesse = 52,
    this.neigung = 0,
    this.beschriftung,
    this.stempel,
    this.stempelFarbe = MRoh.stempelRot,
    this.samen = 1,
    this.semantik,
  });

  /// Kantenlänge des Bildes.
  final double groesse;
  final double neigung;

  /// Handschriftliche Zeile unter dem Bild.
  final String? beschriftung;

  /// Stempel quer über das Bild (z. B. „Bot“).
  final String? stempel;
  final Color stempelFarbe;

  /// Samen für Körnung und Kopfform.
  final int samen;

  /// Beschriftung für den Bildschirmleser; sonst Beschriftung und Stempel.
  final String? semantik;

  @override
  Widget build(BuildContext context) {
    final rand = groesse < 64 ? 5.0 : 8.0;
    Widget abzug = DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: CustomPaint(
        painter: const PapierMaler(art: PapierArt.foto, flecken: false),
        child: Padding(
          padding: EdgeInsets.fromLTRB(rand, rand, rand, beschriftung == null ? rand : 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(border: Border.all(color: Colors.black.withValues(alpha: 0.18))),
                child: SizedBox.square(dimension: groesse, child: CustomPaint(painter: _SilhouettenMaler(samen))),
              ),
              if (beschriftung != null)
                SizedBox(
                  width: groesse,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      beschriftung!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: MDruckSchrift.hand.copyWith(fontSize: (groesse * 0.2).clamp(15, 22)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (stempel != null) {
      abzug = Stack(
        clipBehavior: Clip.none,
        children: [
          abzug,
          // Über den Schultern, damit der Kopf als Umriss lesbar bleibt.
          Positioned(
            left: -8,
            right: -8,
            top: rand + groesse * 0.58,
            child: Center(child: ExcludeSemantics(child: MStempel(text: stempel!, farbe: stempelFarbe, groesse: groesse < 60 ? 12 : 14, aufschlagen: true))),
          ),
        ],
      );
    }
    final label = semantik ?? [?beschriftung, ?stempel].join(', ');
    abzug = label.isEmpty
        ? ExcludeSemantics(child: RepaintBoundary(child: abzug))
        : Semantics(image: true, label: label, excludeSemantics: true, child: RepaintBoundary(child: abzug));
    return neigung == 0 ? abzug : Transform.rotate(angle: neigung, child: abzug);
  }
}

class _SilhouettenMaler extends CustomPainter {
  const _SilhouettenMaler(this.samen);

  final int samen;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    // Atelierhintergrund: kühles Grau mit Lichtkegel hinter dem Kopf.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.5, h * 0.36),
          w * 0.8,
          const [Color(0xFFA3A9AE), Color(0xFF6E757D), Color(0xFF474D55)],
          const [0, 0.55, 1],
        ),
    );
    final dunkel = Paint()..color = const Color(0xFF262A30);
    // Schultern und Hals.
    final schultern = Path()
      ..moveTo(w * 0.06, h)
      ..cubicTo(w * 0.1, h * 0.8, w * 0.26, h * 0.71, w * 0.42, h * 0.69)
      ..lineTo(w * 0.58, h * 0.69)
      ..cubicTo(w * 0.74, h * 0.71, w * 0.9, h * 0.8, w * 0.94, h)
      ..close();
    canvas.drawPath(schultern, dunkel);
    canvas.drawRect(Rect.fromLTRB(w * 0.43, h * 0.5, w * 0.57, h * 0.72), dunkel);
    // Kopf.
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h * 0.42), width: w * 0.3, height: h * 0.36), dunkel);
    // Hut (Fedora) bei zwei von drei Samen: Krone und Krempe.
    if (samen % 3 != 0) {
      final krone = RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.35, h * 0.13, w * 0.65, h * 0.31),
        topLeft: Radius.circular(w * 0.08),
        topRight: Radius.circular(w * 0.08),
      );
      canvas.drawRRect(krone, dunkel);
      canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h * 0.3), width: w * 0.54, height: h * 0.08), dunkel);
      canvas.drawLine(
        Offset(w * 0.36, h * 0.26),
        Offset(w * 0.64, h * 0.26),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12)
          ..strokeWidth = math.max(1, h * 0.025),
      );
    }
    // Körnung des Abzugs.
    final z = MaterialZufall(samen * 131 + size.width.round());
    final korn = Paint();
    final n = (w * h / 28).clamp(30, 600).toInt();
    for (var i = 0; i < n; i++) {
      korn.color = (z.naechste() < 0.5 ? Colors.black : Colors.white).withValues(alpha: z.zwischen(0.03, 0.09));
      canvas.drawCircle(Offset(z.naechste() * w, z.naechste() * h), z.zwischen(0.3, 0.9), korn);
    }
  }

  @override
  bool shouldRepaint(covariant _SilhouettenMaler alt) => alt.samen != samen;
}

// ------------------------------------------------------------ Briefmarke

// ------------------------------------------------------------ Taschenuhr
/// Kleiner Kreis, der zeigt: Es geht weiter, sobald alle so weit sind.
class MOnlineTaschenuhr extends StatefulWidget {
  const MOnlineTaschenuhr({super.key, this.groesse = 46});

  final double groesse;

  @override
  State<MOnlineTaschenuhr> createState() => _MOnlineTaschenuhrState();
}

class _MOnlineTaschenuhrState extends State<MOnlineTaschenuhr> {
  Timer? _takt;
  int _sekunde = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Still bei „Bewegung reduzieren“ und solange die Seite verdeckt ist (TickerMode aus).
    if (MBewegung.ruhig(context) || !TickerMode.valuesOf(context).enabled) {
      _takt?.cancel();
      _takt = null;
    } else {
      _takt ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _sekunde = (_sekunde + 1) % 3600);
      });
    }
  }

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            width: widget.groesse,
            height: widget.groesse,
            child: CustomPaint(painter: _UhrMaler(_sekunde, MFarben.von(context).akzent, MFarben.von(context).papier)),
          ),
        ),
      );
}
class _UhrMaler extends CustomPainter {
  _UhrMaler(this.sekunde, this.licht, this.leise);

  final int sekunde;
  final Color licht;
  final Color leise;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final p = Paint()
      ..strokeWidth = r * 0.16
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6 - math.pi / 2;
      final d = Offset(math.cos(w), math.sin(w));
      final alter = (sekunde - i) % 12;
      p.color = alter < 5 ? licht.withValues(alpha: 1 - alter * 0.18) : leise.withValues(alpha: 0.2);
      canvas.drawLine(m + d * (r * 0.62), m + d * (r * 0.9), p);
    }
  }

  @override
  bool shouldRepaint(covariant _UhrMaler alt) => alt.sekunde != sekunde || alt.licht != licht;
}

// ------------------------------------------------------------ Platzkarte
// ------------------------------------------------------------ Protokollstreifen
/// Eintrag im Verlauf: was gerade gesagt oder gefunden wurde.
class MOnlineProtokoll extends StatelessWidget {
  const MOnlineProtokoll({super.key, required this.child, this.randFarbe});

  final Widget child;

  /// Farbe der Gruppe oder Person.
  final Color? randFarbe;

  @override
  Widget build(BuildContext context) =>
      MBlatt(art: PapierArt.notiz, randFarbe: randFarbe, padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: child);
}

// ------------------------------------------------------------ Stimmkreis

/// Kreis eines Stimmzettels; [angekreuzt] zieht ein Kreuz in Füllertinte
/// hinein, Strich für Strich (bei „Bewegung reduzieren“ sofort).
class MOnlineStimmkreis extends StatelessWidget {
  const MOnlineStimmkreis({super.key, required this.angekreuzt, this.groesse = 32});

  final bool angekreuzt;
  final double groesse;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: angekreuzt ? 1 : 0),
          duration: MBewegung.normal(context),
          curve: Curves.easeOut,
          builder: (context, t, _) => SizedBox.square(dimension: groesse, child: CustomPaint(painter: _KreuzMaler(t))),
        ),
      );
}

class _KreuzMaler extends CustomPainter {
  const _KreuzMaler(this.t);

  /// Fortschritt des Kreuzes (0 leer, 0,5 erster Strich, 1 fertig).
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 2;
    canvas.drawCircle(
      m,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = MRoh.papier.withValues(alpha: 0.75),
    );
    if (t <= 0) return;
    final stift = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = MRoh.tinteBlau;
    void strich(Offset a, Offset b, Offset beuge, double anteil) {
      if (anteil <= 0) return;
      final pfad = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(beuge.dx, beuge.dy, b.dx, b.dy);
      for (final metrik in pfad.computeMetrics()) {
        canvas.drawPath(metrik.extractPath(0, metrik.length * anteil.clamp(0, 1)), stift);
      }
    }

    final d = r * 1.05;
    strich(m + Offset(-d, -d), m + Offset(d * 0.95, d), m + Offset(-d * 0.1, d * 0.12), t * 2);
    strich(m + Offset(d, -d * 0.95), m + Offset(-d * 0.9, d * 0.95), m + Offset(d * 0.12, d * 0.05), t * 2 - 1);
  }

  @override
  bool shouldRepaint(covariant _KreuzMaler alt) => alt.t != t;
}

// ------------------------------------------------------------ Aktendeckel
// ------------------------------------------------------------ Bildzeile

/// Bild und Text nebeneinander (Fotoabzug und Name), rechts optional ein
/// Zustand (Stempel, Etikett). Wird es schmal oder die Schrift groß, rückt der
/// Zustand unter den Text; ganz schmal steht auch der Text unter dem Bild.
class MOnlineBildZeile extends StatelessWidget {
  const MOnlineBildZeile({super.key, required this.bild, required this.text, this.rechts, this.abstand = 14});

  final Widget bild;
  final Widget text;
  final Widget? rechts;
  final double abstand;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, b) {
          final skala = MediaQuery.textScalerOf(context).scale(10) / 10;
          final breite = b.maxWidth;
          // Platz für den Text neben dem Bild, gemessen in Buchstaben der Grundgröße:
          // Reicht er nicht für ein langes Wort, steht der Text unter dem Bild.
          if (breite < 210 || (breite - 80) / skala < 110) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [bild, const SizedBox(height: 10), text, if (rechts != null) ...[const SizedBox(height: 8), rechts!]],
            );
          }
          final rechtsDarunter = breite < 360 || skala > 1.3;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              bild,
              SizedBox(width: abstand),
              Expanded(
                child: rechtsDarunter && rechts != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [text, const SizedBox(height: 8), rechts!],
                      )
                    : text,
              ),
              if (!rechtsDarunter && rechts != null) ...[
                const SizedBox(width: 10),
                ConstrainedBox(constraints: BoxConstraints(maxWidth: breite * 0.42), child: rechts!),
              ],
            ],
          );
        },
      );
}
