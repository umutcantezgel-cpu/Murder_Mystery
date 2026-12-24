import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/widgets/portrait.dart' show PortraitPainter;

/// Seltenheit einer Spielkarte: Zinn, Messing oder Blutgold.
enum KartenSeltenheit { zinn, messing, blutgold }

/// Spielkarte im Format 63 : 88 mit Vorder- und Rückseite.
///
/// Vorderseite: ein kleines Filmplakat. Die Büste aus [look] (oder ein eigenes [bild]) steht groß im
/// Licht von [farbe], darunter im Dunkel der Name in Plakatschrift und die Wirkung. Der Strich über dem
/// Namen und die Kante zeigen die Seltenheit. Rückseite: die Lupe der Mordakte.
///
/// Ein Tipp dreht die Karte in 450 ms um die senkrechte Achse (mit Perspektive);
/// bei „Bewegung reduzieren“ blendet sie stattdessen über. Die Karte zeigt
/// nur, was ihr der Aufrufer übergibt, und kennt keine Spieldaten.
class SpielKarte extends StatefulWidget {
  const SpielKarte({
    super.key,
    required this.name,
    required this.farbe,
    this.look,
    this.bild,
    this.wirkung = '',
    this.seltenheit = KartenSeltenheit.zinn,
    this.seltenheitText,
    this.akte = '',
    this.aufgedeckt = true,
    this.umdrehbar = true,
    this.onUmgedreht,
    this.rueckseitenText = 'Mordakte',
    this.rueckseitenSemantik,
    this.breite,
  });

  /// Name der Karte in Plakatschrift.
  final String name;

  /// Farbe des Lichts hinter der Figur.
  final Color farbe;

  /// Figur für die Büste; ohne [look] und [bild] bleibt das Bildfeld leer.
  final LookDef? look;

  /// Eigenes Bild statt der Büste.
  final Widget? bild;

  /// Wirkungstext.
  final String wirkung;
  final KartenSeltenheit seltenheit;

  /// Name der Seltenheit für den Bildschirmleser, bereits übersetzt.
  final String? seltenheitText;

  /// Kürzel der Akte, unten auf der Karte (z. B. `SK`).
  final String akte;

  /// Vorderseite oben (`true`) oder Rückseite oben (`false`).
  final bool aufgedeckt;

  /// Tipp dreht die Karte um.
  final bool umdrehbar;

  /// Meldet die neue Seite nach dem Umdrehen (`true` = Vorderseite).
  final ValueChanged<bool>? onUmgedreht;

  /// Schriftzug unter dem Siegel der Rückseite.
  final String rueckseitenText;

  /// Beschriftung der Rückseite für den Bildschirmleser (sonst [rueckseitenText]).
  final String? rueckseitenSemantik;

  /// Feste Breite; ohne Angabe füllt die Karte die verfügbare Breite.
  final double? breite;

  @override
  State<SpielKarte> createState() => _SpielKarteState();
}

class _SpielKarteState extends State<SpielKarte> with SingleTickerProviderStateMixin {
  /// 0 = Vorderseite oben, 1 = Rückseite oben.
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450), value: widget.aufgedeckt ? 0 : 1);

  /// Zielseite der Umdrehung (unabhängig vom Animationsstand).
  late bool _ziel = widget.aufgedeckt;

  @override
  void didUpdateWidget(SpielKarte alt) {
    super.didUpdateWidget(alt);
    if (alt.aufgedeckt != widget.aufgedeckt && widget.aufgedeckt != _ziel) _setze(widget.aufgedeckt, melden: false);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _setze(bool vorn, {bool melden = true}) {
    // Neu bauen, damit die Beschriftung für Bildschirmleser die sichtbare Seite nennt.
    setState(() => _ziel = vorn);
    final ruhig = MBewegung.ruhig(context);
    // Bei reduzierter Bewegung nur überblenden: kurz, ohne Drehung.
    _c.duration = ruhig ? MBewegung.von(context).dauerSchnell : MBewegung.von(context).dauerLangsam;
    if (vorn) {
      _c.reverse();
    } else {
      _c.forward();
    }
    if (melden) widget.onUmgedreht?.call(vorn);
  }

  void _umdrehen() {
    if (!widget.umdrehbar) return;
    HapticFeedback.selectionClick();
    _setze(!_ziel);
  }

  String get _beschriftung {
    if (!_ziel) return widget.rueckseitenSemantik ?? widget.rueckseitenText;
    final teile = [widget.name, widget.seltenheitText ?? widget.seltenheit.name, widget.wirkung].where((t) => t.trim().isNotEmpty);
    return teile.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final ruhig = MBewegung.ruhig(context);
    return LayoutBuilder(
      builder: (context, box) {
        final breite = widget.breite ?? (box.maxWidth.isFinite ? box.maxWidth : 220.0);
        final hoehe = breite / MMass.kartenSeiten;
        final vorne = _Vorderseite(
          breite: breite,
          name: widget.name,
          farbe: widget.farbe,
          look: widget.look,
          bild: widget.bild,
          wirkung: widget.wirkung,
          seltenheit: widget.seltenheit,
          metall: f.seltenheit(widget.seltenheit.index),
          akte: widget.akte,
          papier: f.papier,
          akzent: f.akzentHell,
        );
        final hinten = _Rueckseite(breite: breite, text: widget.rueckseitenText, signal: f.signal);
        final karte = AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final v = _c.value;
            if (ruhig) {
              // Überblenden statt Drehen.
              return Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: 1 - v,
                    child: IgnorePointer(ignoring: v > 0.5, child: vorne),
                  ),
                  Opacity(
                    opacity: v,
                    child: IgnorePointer(ignoring: v <= 0.5, child: hinten),
                  ),
                ],
              );
            }
            final winkel = v * math.pi;
            final zeigtRueck = winkel > math.pi / 2;
            // Leicht anheben, solange die Karte kippt.
            final hub = 1 + 0.05 * math.sin(v * math.pi);
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..scaleByDouble(hub, hub, 1, 1)
                ..rotateY(winkel),
              child: zeigtRueck ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: hinten) : vorne,
            );
          },
        );
        return SizedBox(
          width: breite,
          height: hoehe,
          child: Semantics(
            container: true,
            button: widget.umdrehbar,
            label: _beschriftung,
            onTap: widget.umdrehbar ? _umdrehen : null,
            excludeSemantics: true,
            child: MouseRegion(
              cursor: widget.umdrehbar ? SystemMouseCursors.click : MouseCursor.defer,
              child: MTipp(onTap: widget.umdrehbar ? _umdrehen : null, child: karte),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Vorderseite

class _Vorderseite extends StatelessWidget {
  const _Vorderseite({
    required this.breite,
    required this.name,
    required this.farbe,
    required this.look,
    required this.bild,
    required this.wirkung,
    required this.seltenheit,
    required this.metall,
    required this.akte,
    required this.papier,
    required this.akzent,
  });

  final double breite;
  final String name;
  final Color farbe;
  final LookDef? look;
  final Widget? bild;
  final String wirkung;
  final KartenSeltenheit seltenheit;
  final Color metall;
  final String akte;
  final Color papier;
  final Color akzent;

  @override
  Widget build(BuildContext context) {
    final w = breite;
    final h = w / MMass.kartenSeiten;
    // Klein in der Auslage wäre die Wirkung nicht zu lesen: Dann gehört ihr Platz dem Namen.
    final klein = w < 150;
    // Das längste Wort bestimmt die Schrift, damit keines mitten im Wort bricht.
    final laengstes = name.split(RegExp(r'[\s-]')).fold(1, (n, wort) => math.max(n, wort.length));
    final motiv =
        bild ??
        (look == null
            ? const SizedBox.square(dimension: 100)
            : SizedBox.square(
                dimension: 100,
                child: CustomPaint(
                  painter: PortraitPainter(look: look!, background: false, accent: akzent),
                ),
              ));
    return KartenGrund(
      breite: w,
      farbe: farbe,
      motiv: motiv,
      kante: seltenheit == KartenSeltenheit.zinn ? null : metall,
      glanz: seltenheit == KartenSeltenheit.blutgold ? metall : null,
      children: [
        // Siegel der Akte.
        if (akte.isNotEmpty)
          Positioned(
            right: w * 0.07,
            top: w * 0.045,
            child: Text(akte, maxLines: 1, textScaler: TextScaler.noScaling, style: _plakat(w * 0.085, papier.withValues(alpha: 0.7))),
          ),
        Positioned(
          left: w * 0.075,
          top: h * (klein ? 0.655 : 0.565),
          width: w * 0.2,
          height: math.max(2, h * 0.016),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: metall,
              shape: MSchraege(schraege: w * 0.02),
            ),
          ),
        ),
        Positioned(
          left: w * 0.075,
          right: w * 0.06,
          top: h * (klein ? 0.69 : 0.59),
          height: h * (klein ? 0.27 : 0.15),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: klein ? Alignment.topLeft : Alignment.centerLeft,
            // Lange Namen brechen einmal um, erst danach wird die Schrift kleiner.
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: w * 0.865),
              child: Text(
                name,
                maxLines: klein ? 3 : 2,
                textScaler: TextScaler.noScaling,
                style: _plakat(math.min(w * (klein || name.length <= 14 ? 0.15 : 0.112), w * 1.62 / laengstes), papier),
              ),
            ),
          ),
        ),
        if (!klein)
          Positioned(
            left: w * 0.075,
            right: w * 0.075,
            top: h * 0.755,
            bottom: h * 0.035,
            child: Text(
              wirkung,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textScaler: TextScaler.noScaling,
              style: TextStyle(fontFamily: MRohSchrift.text, fontSize: w * 0.064, height: 1.22, color: papier.withValues(alpha: 0.86)),
            ),
          ),
      ],
    );
  }
}

TextStyle _plakat(double groesse, Color farbe) =>
    TextStyle(fontFamily: MRohSchrift.anzeige, fontSize: groesse, height: 0.98, fontWeight: FontWeight.w800, letterSpacing: groesse * 0.012, color: farbe);

/// Der gemeinsame Aufbau jeder Karte: dunkler Raum, farbiges Licht, oben quadratisch das [motiv], das nach unten
/// im Dunkel verschwindet, darüber [children].
class KartenGrund extends StatelessWidget {
  const KartenGrund({super.key, required this.breite, required this.farbe, required this.motiv, this.kante, this.glanz, this.children = const []});

  final double breite;
  final Color farbe;

  /// Quadratisches Bild, 100 Einheiten breit.
  final Widget motiv;

  /// Farbe der Kante ringsum, `null` für keine.
  final Color? kante;

  /// Farbe eines schrägen Lichtstreifens über der Karte (die seltensten).
  final Color? glanz;
  final List<Widget> children;

  static const dunkel = Color(0xFF120B0A);

  @override
  Widget build(BuildContext context) {
    final w = breite;
    return AlsBild(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(w * 0.025),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(w * 0.025),
            border: Border.all(color: kante ?? const Color(0x33FFFFFF), width: kante == null ? 1 : math.max(1.4, w * 0.012)),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _LichtPainter(farbe)),
              Positioned(
                left: 0,
                right: 0,
                top: w * 0.02,
                height: w,
                child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: motiv),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00120B0A), Color(0xD9120B0A), Color(0xFF120B0A)],
                    stops: [0.38, 0.6, 0.74],
                  ),
                ),
              ),
              if (glanz case final g?) CustomPaint(painter: _GlanzPainter(g)),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Der dunkle Raum mit einem farbigen Scheinwerfer hinter der Figur und einem schrägen Strahl von oben.
class _LichtPainter extends CustomPainter {
  const _LichtPainter(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(farbe, KartenGrund.dunkel, 0.62)!, Color.lerp(farbe, KartenGrund.dunkel, 0.8)!, KartenGrund.dunkel],
            stops: const [0, 0.5, 1],
          ).createShader(rect),
      )
      ..drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(colors: [Color.lerp(farbe, Colors.white, 0.18)!.withValues(alpha: 0.95), farbe.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: Offset(w * 0.52, w * 0.44), radius: w * 0.62)),
      );
    final strahl = Path()
      ..moveTo(w * 0.62, 0)
      ..lineTo(w * 0.92, 0)
      ..lineTo(w * 0.5, size.height * 0.7)
      ..lineTo(w * 0.02, size.height * 0.7)
      ..close();
    canvas.drawPath(
      strahl,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, 0, w, size.height * 0.7)),
    );
  }

  @override
  bool shouldRepaint(_LichtPainter alt) => alt.farbe != farbe;
}

/// Zwei schmale Lichtstreifen quer über die seltensten Karten.
class _GlanzPainter extends CustomPainter {
  const _GlanzPainter(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    for (final (x, breit, kraft) in [(0.18, 0.09, 0.3), (0.32, 0.03, 0.42)]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * (x + 0.42), 0)
          ..lineTo(w * (x + 0.42 + breit), 0)
          ..lineTo(w * (x - 0.42 + breit), h)
          ..lineTo(w * (x - 0.42), h)
          ..close(),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              farbe.withValues(alpha: kraft),
              farbe.withValues(alpha: 0),
            ],
            stops: const [0, 0.75],
          ).createShader(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(_GlanzPainter alt) => alt.farbe != farbe;
}

// ---------------------------------------------------------------------------
// Rückseite

class _Rueckseite extends StatelessWidget {
  const _Rueckseite({required this.breite, required this.text, required this.signal});

  final double breite;
  final String text;
  final Color signal;

  @override
  Widget build(BuildContext context) {
    final w = breite;
    return KartenGrund(
      breite: w,
      farbe: signal,
      motiv: const SizedBox.square(dimension: 100, child: CustomPaint(painter: _LupenPainter())),
      children: [
        Positioned(
          left: w * 0.075,
          bottom: w * 0.27,
          width: w * 0.2,
          height: math.max(2, w * 0.022),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: signal,
              shape: MSchraege(schraege: w * 0.02),
            ),
          ),
        ),
        Positioned(
          left: w * 0.075,
          right: w * 0.075,
          bottom: w * 0.07,
          // Gedruckter Schriftzug der Karte: wächst nicht mit der Systemschrift.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(text.toUpperCase(), maxLines: 1, textScaler: TextScaler.noScaling, style: _plakat(w * 0.17, const Color(0xFFF7F2E8))),
          ),
        ),
      ],
    );
  }
}

/// Eine große Lupe, angeschnitten wie auf einem Plakat.
class _LupenPainter extends CustomPainter {
  const _LupenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100;
    final glas = Offset(46 * u, 44 * u);
    final griff = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 11 * u
      ..color = KartenGrund.dunkel;
    canvas
      ..drawLine(glas.translate(21 * u, 21 * u), glas.translate(50 * u, 50 * u), griff)
      ..drawCircle(glas, 29 * u, Paint()..color = const Color(0x2EFFFFFF))
      ..drawCircle(
        glas,
        29 * u,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * u
          ..color = KartenGrund.dunkel,
      )
      ..drawArc(
        Rect.fromCircle(center: glas, radius: 20 * u),
        math.pi * 1.08,
        math.pi * 0.42,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3 * u
          ..color = const Color(0xB3FFFFFF),
      );
  }

  @override
  bool shouldRepaint(_LupenPainter alt) => false;
}
