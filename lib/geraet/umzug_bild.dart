import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../detektei/dienstausweis.dart' show ausruestungAussehen;
import '../meta/meta_store.dart' show Loadout;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';

/// Zwei Geräte nebeneinander: links das alte mit dem eigenen Detektiv auf dem Schirm, rechts das
/// neue. Dazwischen laufen schräge Striche; mit [anteil] baut sich der Detektiv drüben auf.
class UmzugBild extends StatefulWidget {
  const UmzugBild({super.key, required this.alt, required this.neu, this.anteil = 0, this.unterwegs = false});

  /// Wer auf den Schirmen zu sehen ist; ohne Person nur ein Schattenriss.
  final LookDef? alt;
  final LookDef? neu;

  /// 0: drüben ist noch nichts, 1: alles ist angekommen.
  final double anteil;

  /// Die Geräte suchen einander oder übertragen: Die Striche laufen.
  final bool unterwegs;

  @override
  State<UmzugBild> createState() => _UmzugBildState();
}

class _UmzugBildState extends State<UmzugBild> with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stelle();
  }

  @override
  void didUpdateWidget(UmzugBild alt) {
    super.didUpdateWidget(alt);
    _stelle();
  }

  void _stelle() {
    final laeuft = widget.unterwegs && !MBewegung.ruhig(context);
    if (laeuft && !_lauf.isAnimating) _lauf.repeat();
    if (!laeuft && _lauf.isAnimating) _lauf.stop();
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final hoch = (h * 0.8).clamp(0.0, w * 0.62);
          final breit = hoch * 0.54;
          final mitte = w / 2;
          final abstand = (w * 0.5 - breit * 0.62).clamp(breit * 0.62, breit * 1.05);
          Widget geraet(LookDef? look, double anteil, double links, double oben, double winkel) => Positioned(
                left: links,
                top: oben,
                width: breit,
                height: hoch,
                child: Transform.rotate(angle: winkel, child: _Geraet(look: look, anteil: anteil)),
              );
          return ExcludeSemantics(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                geraet(widget.alt, 1, mitte - abstand - breit / 2, h * 0.08, -0.1),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: widget.anteil),
                  duration: MBewegung.langsam(context),
                  builder: (context, anteil, _) => Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      geraet(widget.neu, anteil, mitte + abstand - breit / 2, h * 0.14, 0.1),
                      AnimatedBuilder(
                        animation: _lauf,
                        builder: (context, _) => CustomPaint(
                          painter: _Bruecke(MFarben.von(context), Rect.fromCenter(center: Offset(mitte, h * 0.44), width: (abstand * 2 - breit * 0.86).clamp(40.0, w), height: hoch * 0.16), anteil, widget.unterwegs ? _lauf.value : null),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// Der Schattenriss, solange nicht zu sehen ist, wer auf dem anderen Gerät spielt.
final _fremd = ausruestungAussehen(const Loadout());

/// Ein Handy mit dunklem Rahmen; auf dem Schirm steht die Person vor dem Licht der Akte.
class _Geraet extends StatelessWidget {
  const _Geraet({required this.look, required this.anteil});

  final LookDef? look;
  final double anteil;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth, h = box.maxHeight;
        final rund = Radius.circular(w * 0.13);
        final bild = w * 1.5;
        Widget person(Widget kind) => Positioned(left: (w - bild) / 2 - w * 0.04, bottom: 0, width: bild, height: bild, child: kind);
        final figur = Portrait(look: look ?? _fremd, size: bild, background: false);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(rund),
            color: const Color(0xFF17110F),
            border: Border.all(color: const Color(0xFF4B403B), width: 1.6),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: w * 0.2, offset: Offset(0, w * 0.1)),
              if (anteil > 0) BoxShadow(color: f.akzent.withValues(alpha: 0.3 * anteil), blurRadius: w * 0.4),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(w * 0.045),
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(w * 0.09)),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(child: ColoredBox(color: Color.lerp(f.grund, f.akzent, 0.1)!)),
                  person(ColorFiltered(colorFilter: ColorFilter.mode(f.akzent.withValues(alpha: 0.16), BlendMode.srcIn), child: figur)),
                  // Von unten nach oben erscheint, was schon da ist.
                  if (anteil > 0)
                    Positioned.fill(
                      child: ClipRect(
                        clipper: _VonUnten(anteil),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.akzent, Color.lerp(f.akzent, f.grund, 0.6)!]),
                                ),
                              ),
                            ),
                            if (look == null)
                              person(ColorFiltered(colorFilter: ColorFilter.mode(f.grund.withValues(alpha: 0.85), BlendMode.srcIn), child: figur))
                            else
                              person(figur),
                          ],
                        ),
                      ),
                    ),
                  if (anteil > 0 && anteil < 1) Positioned(left: 0, right: 0, bottom: anteil * h * 0.96, height: 3, child: ColoredBox(color: f.papier)),
                  Align(
                    alignment: const Alignment(0, -0.965),
                    child: Container(
                      width: w * 0.26,
                      height: w * 0.055,
                      decoration: BoxDecoration(color: const Color(0xFF17110F), borderRadius: BorderRadius.circular(w * 0.04)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VonUnten extends CustomClipper<Rect> {
  const _VonUnten(this.anteil);

  final double anteil;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, size.height * (1 - anteil), size.width, size.height);

  @override
  bool shouldReclip(_VonUnten alt) => alt.anteil != anteil;
}

/// Schräge Striche von einem Gerät zum anderen.
class _Bruecke extends CustomPainter {
  const _Bruecke(this.f, this.feld, this.anteil, this.lauf);

  final MFarben f;
  final Rect feld;
  final double anteil;

  /// Lage der Welle, 0 bis 1; ohne Welle steht nur der Fortschritt da.
  final double? lauf;

  @override
  void paint(Canvas canvas, Size size) {
    const anzahl = 9;
    final schritt = feld.width / anzahl;
    for (var i = 0; i < anzahl; i++) {
      final x = feld.left + i * schritt;
      final t = i / (anzahl - 1);
      var hell = t <= anteil && anteil > 0 ? 1.0 : 0.16;
      if (lauf case final l?) {
        final ab = (l * 1.4 - 0.2 - t).abs();
        hell = hell > 0.5 ? hell : (0.16 + 0.84 * (1 - ab / 0.3).clamp(0.0, 1.0));
      }
      final s = feld.height * 0.4;
      canvas.drawPath(
        Path()
          ..moveTo(x + s, feld.top)
          ..lineTo(x + s + schritt * 0.5, feld.top)
          ..lineTo(x + schritt * 0.5, feld.bottom)
          ..lineTo(x, feld.bottom)
          ..close(),
        Paint()..color = Color.lerp(f.papier, f.akzent, hell)!.withValues(alpha: hell),
      );
    }
  }

  @override
  bool shouldRepaint(_Bruecke alt) => alt.anteil != anteil || alt.lauf != lauf || alt.feld != feld || alt.f != f;
}
