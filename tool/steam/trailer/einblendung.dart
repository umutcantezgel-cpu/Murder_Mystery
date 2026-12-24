import 'package:flutter/material.dart';
import 'package:mordakte/stil/stil.dart';

/// Eine Zeile des Trailers, die über dem Spiel steht: (von, bis) in Sekunden der Szene.
/// Was hinter | steht, liegt auf dem schrägen Balken in der Farbe der Akte.
class Zeile {
  const Zeile(this.de, this.en, {this.von = 0.4, this.bis = 99, this.oben = false, this.rechts = false});

  final String de;

  /// So, wie der englische Sprecher sie sagt.
  final String en;

  final double von;
  final double bis;

  /// Oben, wenn unten etwas zu lesen ist.
  final bool oben;

  /// Rechts über der Hand mit den Karten, ohne Verlauf.
  final bool rechts;
}

/// Wohin die Kamera zur Sekunde [t] schaut: Punkt des Bildes (1920 × 1080) und Vergrößerung.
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
    final n = misch(a.nah, b.nah), mass = s.width / 1920;
    // Nie über den Rand hinaus.
    final dx = (s.width / 2 - misch(a.x, b.x) * mass * n).clamp(s.width * (1 - n), 0.0);
    final dy = (s.height / 2 - misch(a.y, b.y) * mass * n).clamp(s.height * (1 - n), 0.0);
    return Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(n, n, 1, 1);
  }
}

/// Legt die Zeilen über das Spiel. Die Zeit kommt von der Aufnahme, nicht von einer Uhr.
class Einblendung extends StatelessWidget {
  const Einblendung({super.key, required this.zeit, required this.zeilen, required this.sprache, required this.akte, this.fahrt = const [], required this.child});

  final ValueNotifier<double> zeit;
  final List<Zeile> zeilen;
  final String sprache, akte;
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
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: 1920,
                height: 1080,
                child: ValueListenableBuilder<double>(
                  valueListenable: zeit,
                  builder: (context, jetzt, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final z in zeilen)
                        if (jetzt >= z.von && jetzt < z.bis) _zeile(z, jetzt - z.von, _weich((z.bis - jetzt) / 0.25)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _zeile(Zeile z, double seit, double ab) {
    final f = AkteStil.fuer(akte);
    final [vorn, ...hinten] = (sprache == 'en' ? z.en : z.de).split('|');
    // Erst schießt das Wort herein, dann zieht sich der Balken auf.
    final auf = _weich(seit / 0.35), zug = _weich((seit - 0.14) / 0.35);
    TextStyle schrift(Color c, {bool schatten = false}) => TextStyle(
      fontFamily: 'Plakat',
      fontSize: 118,
      height: 1.02,
      fontWeight: FontWeight.w800,
      fontVariations: const [FontVariation('wght', 850)],
      color: c,
      decoration: TextDecoration.none,
      shadows: schatten ? const [Shadow(blurRadius: 26, color: Color(0xE6000000)), Shadow(blurRadius: 6, color: Color(0x99000000))] : null,
    );
    return Opacity(
      opacity: (auf * ab).clamp(0.0, 1.0),
      child: Stack(
        children: [
          if (!z.rechts)
            Align(
              alignment: z.oben ? Alignment.topCenter : Alignment.bottomCenter,
              child: Container(
                height: 460,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: z.oben ? Alignment.bottomCenter : Alignment.topCenter,
                    end: z.oben ? Alignment.topCenter : Alignment.bottomCenter,
                    colors: [f.nacht.withValues(alpha: 0), f.nacht.withValues(alpha: 0.82), f.nacht],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ),
          Positioned(
            left: z.rechts ? null : 110 - 90 * (1 - auf),
            right: z.rechts ? 90 - 90 * (1 - auf) : null,
            top: z.oben ? 78 : null,
            bottom: z.oben ? null : (z.rechts ? 262 : 84),
            // Lange Zeilen werden kleiner, statt am Rand abzureißen.
            width: 1700,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: z.rechts ? Alignment.bottomRight : Alignment.bottomLeft,
              child: Row(
                children: [
                  if (vorn.trim().isNotEmpty) Text(vorn.trim().toUpperCase(), style: schrift(const Color(0xFFF6EEDC), schatten: true)),
                  if (hinten.isNotEmpty) ...[
                    if (vorn.trim().isNotEmpty) const SizedBox(width: 30),
                    ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: zug,
                        heightFactor: 1,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(34, 10, 46, 6),
                          decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 24, links: true)),
                          child: Text(hinten.first.trim().toUpperCase(), style: schrift(f.signalAuf)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Letztes Bild: das Titelbild der Steam-Bibliothek, langsam näher, davor der Name.
class Schlussbild extends StatelessWidget {
  const Schlussbild({super.key, required this.zeit, required this.held, required this.sprache, this.unter});

  final ValueNotifier<double> zeit;
  final ImageProvider held;
  final String sprache;

  /// Was unter dem Namen steht, wenn es nicht der Satz des Trailers ist.
  final Zeile? unter;

  @override
  Widget build(BuildContext context) {
    final f = AkteStil.fuer('ravensmoor');
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: f.nacht,
        child: FittedBox(
          child: SizedBox(
            width: 1920,
            height: 1080,
            child: ValueListenableBuilder<double>(
              valueListenable: zeit,
              builder: (context, t, _) {
                final auf = Curves.easeOut.transform((t / 0.6).clamp(0.0, 1.0));
                final zug = Curves.easeOutCubic.transform(((t - 0.35) / 0.5).clamp(0.0, 1.0));
                final unter = Curves.easeOutCubic.transform(((t - 1.5) / 0.5).clamp(0.0, 1.0));
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(
                      opacity: auf,
                      child: Transform.scale(
                        scale: 1 + t * 0.01,
                        child: Image(image: held, fit: BoxFit.cover, filterQuality: FilterQuality.high),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [f.nacht.withValues(alpha: 0), f.nacht.withValues(alpha: 0.25), f.nacht.withValues(alpha: 0.96)],
                          stops: const [0, 0.45, 0.86],
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, 0.52),
                      child: Opacity(
                        opacity: zug,
                        child: Transform.scale(
                          scale: 1.14 - 0.14 * zug,
                          child: const Text(
                            'MORDAKTE',
                            style: TextStyle(
                              fontFamily: 'Plakat',
                              fontSize: 270,
                              height: 1,
                              letterSpacing: 6,
                              fontVariations: [FontVariation('wght', 850)],
                              color: Color(0xFFF6EEDC),
                              decoration: TextDecoration.none,
                              shadows: [Shadow(blurRadius: 40, color: Color(0xCC000000))],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0, 0.82),
                      child: ClipRect(
                        child: Align(
                          widthFactor: unter,
                          heightFactor: 1,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(38, 12, 46, 9),
                            decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 18, links: true)),
                            child: Text(
                              switch (this.unter) {
                                null => sprache == 'en' ? 'A MURDER MYSTERY NIGHT FOR 1 TO 20' : 'DER KRIMI-ABEND FÜR 1 BIS 20 LEUTE',
                                final u => (sprache == 'en' ? u.en : u.de).toUpperCase(),
                              },
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontFamily: 'Plakat',
                                fontSize: 60,
                                height: 1.05,
                                fontVariations: const [FontVariation('wght', 750)],
                                color: f.signalAuf,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
