import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'tagesfall.dart';

/// Was eine Person in der [Gegenueberstellung] gerade ist.
enum Stand { offen, gewaehlt, spricht, ehrlich, ueberfuehrt, frei }

/// Die drei Befragten nebeneinander vor der Messwand. Auf wen der Verdacht fällt oder wer gerade
/// spricht, der steht im Licht und tritt einen Schritt vor; die anderen treten zurück.
class Gegenueberstellung extends StatelessWidget {
  const Gegenueberstellung({super.key, required this.personen, required this.stand, this.onWahl, this.stempel, this.hoehe = 210, this.namen = true});

  final List<Kurzzeuge> personen;
  final Stand Function(int) stand;

  /// Ein Tipp auf die Figur; der Weg für den Bildschirmleser ist die Aussage darunter.
  final ValueChanged<int>? onWahl;

  /// Wort quer über der Figur („Ehrlich“, „Überführt“).
  final String? Function(int)? stempel;
  final double hoehe;
  final bool namen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _Messwand(f.papier.withValues(alpha: 0.1), namen ? 34 : 0),
        child: Row(
          children: [
            for (final (i, p) in personen.indexed)
              Expanded(
                child: _Figur(
                  key: ValueKey('figur-$i'),
                  person: p,
                  stand: stand(i),
                  jemand: [for (var j = 0; j < personen.length; j++) stand(j)].any((s) => s == Stand.gewaehlt || s == Stand.spricht || s == Stand.ueberfuehrt),
                  hoehe: hoehe,
                  name: namen,
                  stempel: stempel?.call(i),
                  onTap: onWahl == null || stand(i) == Stand.ehrlich ? null : () => onWahl!(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Figur extends StatelessWidget {
  const _Figur({super.key, required this.person, required this.stand, required this.jemand, required this.hoehe, required this.name, required this.stempel, required this.onTap});

  final Kurzzeuge person;
  final Stand stand;

  /// Steht gerade jemand im Licht?
  final bool jemand;
  final double hoehe;
  final bool name;
  final String? stempel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final imLicht = stand == Stand.gewaehlt || stand == Stand.spricht || stand == Stand.ueberfuehrt;
    final licht = stand == Stand.gewaehlt || stand == Stand.ueberfuehrt ? f.signal : f.akzent;
    final dunkel = imLicht ? 0.0 : (stand == Stand.ehrlich ? 0.72 : (jemand ? 0.5 : 0.0));
    final dauer = MBewegung.normal(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: hoehe,
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  // Der Scheinwerfer hinter der Figur.
                  Positioned(
                    left: -36,
                    right: -36,
                    top: -20,
                    bottom: 0,
                    child: AnimatedOpacity(
                      duration: dauer,
                      opacity: imLicht ? 1 : 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(center: const Alignment(0, 0.05), radius: 0.5, colors: [licht.withValues(alpha: 0.72), licht.withValues(alpha: 0)]),
                        ),
                      ),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, box) {
                      final g = math.min(box.maxHeight, box.maxWidth * 1.3);
                      return OverflowBox(
                        maxWidth: double.infinity,
                        maxHeight: double.infinity,
                        alignment: Alignment.bottomCenter,
                        child: AnimatedScale(
                          duration: dauer,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.bottomCenter,
                          scale: imLicht ? 1.1 : (jemand || stand == Stand.ehrlich ? 0.92 : 1),
                          child: TweenAnimationBuilder<double>(
                            duration: dauer,
                            tween: Tween(end: dunkel),
                            builder: (context, d, bild) => d == 0
                                ? bild!
                                : ColorFiltered(colorFilter: ColorFilter.mode(f.grund.withValues(alpha: d), BlendMode.srcATop), child: bild),
                            child: Portrait(look: person.look, size: g, background: false, accent: f.akzent),
                          ),
                        ),
                      );
                    },
                  ),
                  if (stempel case final s?)
                    Align(
                      alignment: const Alignment(0, 0.72),
                      child: TweenAnimationBuilder<double>(
                        duration: MBewegung.langsam(context),
                        curve: Curves.easeOutCubic,
                        tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
                        builder: (context, a, wort) => Opacity(opacity: a, child: Transform.rotate(angle: -0.09, child: Transform.scale(scale: 1.7 - 0.7 * a, child: wort))),
                        child: _Wort(s, voll: stand == Stand.ueberfuehrt),
                      ),
                    ),
                ],
              ),
            ),
            if (name)
              AnimatedContainer(
                duration: MBewegung.schnell(context),
                width: double.infinity,
                height: 34 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: imLicht ? licht : f.linieStark, width: 3))),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(person.name, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 20, color: dunkel > 0 ? f.papierLeise : f.papier)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Wort extends StatelessWidget {
  const _Wort(this.text, {required this.voll});

  final String text;
  final bool voll;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: voll ? f.signal : f.grund.withValues(alpha: 0.86),
            shape: MSchraege(schraege: 10, links: true, side: BorderSide(color: voll ? f.signal : f.akzent, width: 2)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 5),
            child: Text(text.toUpperCase(), style: MRohSchrift.knopf.copyWith(fontSize: voll ? 24 : 19, color: voll ? f.signalAuf : f.akzentHell)),
          ),
        ),
      ),
    );
  }
}

/// Die Striche an der Wand, vor denen man bei der Gegenüberstellung steht.
class _Messwand extends CustomPainter {
  _Messwand(this.farbe, this.fuss);

  final Color farbe;

  /// So viel bleibt unten für die Namen frei.
  final double fuss;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height - fuss;
    final strich = Paint()..color = farbe;
    for (var i = 0; i < 6; i++) {
      final y = h * (0.08 + i * 0.17);
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, i.isEven ? 1.6 : 0.8), strich);
    }
  }

  @override
  bool shouldRepaint(_Messwand alt) => alt.farbe != farbe || alt.fuss != fuss;
}
