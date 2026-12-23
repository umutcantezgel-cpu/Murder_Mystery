import 'package:flutter/material.dart';
import 'package:mordakte/stil/stil.dart';

/// Sprache des Trailers, dieselbe Angabe wie im Spiel: `--dart-define=SPRACHE=en`.
const sprache = String.fromEnvironment('SPRACHE', defaultValue: 'de');

/// Eine Zeile des Trailers, die über dem Spiel steht: (von, bis) in Sekunden der Szene.
class Zeile {
  const Zeile(this.de, this.en, {this.von = 0.4, this.bis = 99, this.rechts = false});

  final String de;

  /// So, wie der englische Sprecher sie sagt.
  final String en;
  String get text => sprache == 'en' ? en : de;

  final double von;
  final double bis;

  /// Weiter rechts, wenn links unten etwas zu lesen ist.
  final bool rechts;
}

/// Wohin die Kamera zur Sekunde [t] schaut: Punkt des Bildes und Vergrößerung.
/// Das Spiel zeichnet dabei neu, darum bleibt auch nah alles scharf.
class Blick {
  const Blick(this.t, this.x, this.y, this.nah);

  final double t;
  final double x;
  final double y;
  final double nah;

  static Matrix4 bei(List<Blick> fahrt, double jetzt, Size s) {
    if (fahrt.isEmpty) return Matrix4.identity();
    var a = fahrt.first, b = fahrt.first;
    for (final f in fahrt) {
      b = f;
      if (f.t > jetzt) break;
      a = f;
    }
    final w = a == b || b.t <= jetzt ? 1.0 : Curves.easeInOutSine.transform(((jetzt - a.t) / (b.t - a.t)).clamp(0.0, 1.0));
    double misch(double u, double v) => u + (v - u) * w;
    final n = misch(a.nah, b.nah);
    // Nie über den Rand hinaus.
    final dx = (s.width / 2 - misch(a.x, b.x) * n).clamp(s.width * (1 - n), 0.0);
    final dy = (s.height / 2 - misch(a.y, b.y) * n).clamp(s.height * (1 - n), 0.0);
    return Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(n, n, 1, 1);
  }
}

/// Legt die Zeilen unten über das Spiel. Die Zeit kommt von der Aufnahme, nicht von einer Uhr.
class Einblendung extends StatelessWidget {
  const Einblendung({super.key, required this.zeit, required this.zeilen, this.fahrt = const [], required this.child});

  final ValueNotifier<double> zeit;
  final List<Zeile> zeilen;
  final List<Blick> fahrt;
  final Widget child;

  static double _weich(double x) => Curves.easeOutCubic.transform(x.clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (fahrt.isEmpty)
              child
            else
              ClipRect(
                child: LayoutBuilder(
                  builder: (context, c) => ValueListenableBuilder<double>(
                    valueListenable: zeit,
                    builder: (context, jetzt, kind) => Transform(transform: Blick.bei(fahrt, jetzt, c.biggest), child: kind),
                    child: child,
                  ),
                ),
              ),
            if (zeilen.isNotEmpty)
              IgnorePointer(
                child: ValueListenableBuilder<double>(
                  valueListenable: zeit,
                  builder: (context, jetzt, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final z in zeilen)
                        if (jetzt >= z.von && jetzt < z.bis) _zeile(z, _weich((jetzt - z.von) / 0.5), _weich((z.bis - jetzt) / 0.3)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );

  Widget _zeile(Zeile z, double auf, double ab) => Opacity(
        opacity: auf * ab,
        child: Align(
          alignment: Alignment.bottomRight,
          child: Container(
            width: z.rechts ? 1360 : double.infinity,
            height: 330,
            alignment: const Alignment(0, 0.5),
            decoration: BoxDecoration(
              gradient: z.rechts
                  ? const RadialGradient(center: Alignment(0, 0.7), radius: 2, colors: [Color(0xF20D0A10), Color(0x000D0A10)], stops: [0.1, 1], transform: _Flach())
                  : const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000D0A10), Color(0xCC0D0A10), Color(0xF20D0A10)], stops: [0, 0.5, 1]),
            ),
            child: Transform.translate(
              offset: Offset(0, 22 * (1 - auf)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    z.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Playfair', fontSize: 66, height: 1.15, fontWeight: FontWeight.w700, color: Color(0xFFF6EEDC), decoration: TextDecoration.none, shadows: [Shadow(blurRadius: 18, color: Color(0xCC000000))]),
                  ),
                  const SizedBox(height: 18),
                  Container(width: 240 * auf, height: 4, color: MRoh.akzent),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Zieht einen runden Verlauf in die Breite des Feldes.
class _Flach extends GradientTransform {
  const _Flach();

  @override
  Matrix4 transform(Rect r, {TextDirection? textDirection}) {
    final m = Offset(r.center.dx, r.top + r.height * 0.85);
    return Matrix4.identity()
      ..translateByDouble(m.dx, m.dy, 0, 1)
      ..scaleByDouble(1, 0.42, 1, 1)
      ..translateByDouble(-m.dx, -m.dy, 0, 1);
  }
}

/// Letztes Bild: das Titelbild der Steam-Bibliothek, langsam näher, darunter der Name.
class Schlussbild extends StatelessWidget {
  const Schlussbild({super.key, required this.zeit, required this.held});

  final ValueNotifier<double> zeit;
  final ImageProvider held;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: const Color(0xFF0D0A10),
          child: ValueListenableBuilder<double>(
            valueListenable: zeit,
            builder: (context, t, _) {
              final auf = Curves.easeOut.transform((t / 0.8).clamp(0.0, 1.0));
              final zug = Curves.easeOutCubic.transform(((t - 0.5) / 0.9).clamp(0.0, 1.0));
              final unter = Curves.easeOut.transform(((t - 1.5) / 0.8).clamp(0.0, 1.0));
              return Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(opacity: auf, child: Transform.scale(scale: 1 + t * 0.012, child: Image(image: held, fit: BoxFit.cover, filterQuality: FilterQuality.high))),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x330D0A10), Color(0x4D0D0A10), Color(0xF20D0A10)], stops: [0, 0.42, 0.78])),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.56),
                    child: Opacity(
                      opacity: zug,
                      child: Transform.scale(
                        scale: 1.06 - 0.06 * zug,
                        child: ShaderMask(
                          shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [MRoh.akzentHell, MRoh.akzent, Color(0xFFB87416)]).createShader(r),
                          child: const Text('MORDAKTE', style: TextStyle(fontFamily: 'Playfair', fontSize: 190, height: 1, letterSpacing: 24, fontWeight: FontWeight.w800, color: Colors.white, decoration: TextDecoration.none)),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.8),
                    child: Opacity(
                      opacity: unter,
                      child: const Text(sprache == 'en' ? 'The crime evening for 1 to 20 people' : 'Der Krimi-Abend für 1 bis 20 Leute', style: TextStyle(fontFamily: 'Playfair', fontSize: 52, fontWeight: FontWeight.w600, color: Color(0xFFF6EEDC), decoration: TextDecoration.none)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
}
