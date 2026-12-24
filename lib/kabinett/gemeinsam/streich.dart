import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../game/scene/kleintiere.dart';
import '../../game/szenen_erweiterung.dart' show Kleines;
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';

/// Was man den anderen schicken kann, sobald man selbst fertig ist. Es stört nur beim Hinsehen: Tippen geht weiter durch.
enum Streich {
  tier(Icons.pets_rounded, 5200),
  licht(Icons.flashlight_on_rounded, 5600),
  fleck(Icons.coffee_rounded, 6500),
  flieger(Icons.send_rounded, 3600);

  const Streich(this.zeichen, this.dauer);
  final IconData zeichen;

  /// In Tausendstelsekunden.
  final int dauer;

  static Streich? von(Object? name) => values.where((s) => s.name == name).firstOrNull;

  String wort(L l) => switch (this) { tier => l.wette_streich_tier, licht => l.wette_streich_licht, fleck => l.wette_streich_fleck, flieger => l.wette_streich_flieger };

  /// „Mira macht das Licht aus.“
  String satz(L l, String wer) => switch (this) { tier => l.wette_streich_tier_satz(wer), licht => l.wette_streich_licht_satz(wer), fleck => l.wette_streich_fleck_satz(wer), flieger => l.wette_streich_flieger_satz(wer) };
}

/// Ein Streich, wie er über das Bild geht. Danach meldet er sich ab.
class Streichbild extends StatefulWidget {
  const Streichbild(this.streich, {super.key, required this.saat, required this.onVorbei});
  final Streich streich;
  final int saat;
  final VoidCallback onVorbei;

  @override
  State<Streichbild> createState() => _StreichbildState();
}

class _StreichbildState extends State<Streichbild> with SingleTickerProviderStateMixin {
  late final _uhr = AnimationController(vsync: this, duration: Duration(milliseconds: widget.streich.dauer))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onVorbei();
    });
  late final Tierart _tier = Tierart.values[widget.saat % Tierart.values.length];

  @override
  void initState() {
    super.initState();
    final k = Klang.instanz;
    switch (widget.streich) {
      case Streich.tier:
        _tier == Tierart.gans ? k.spiele('regung_gans', laut: 0.9) : k.spiele('gang_pfote', laut: 0.7);
      case Streich.licht:
        k.spiele('schalter', laut: 0.9);
      case Streich.fleck:
        k.spiele('ding_tasse', laut: 0.9);
      case Streich.flieger:
        k.spiele('zettel', laut: 0.8);
    }
    _uhr.forward();
  }

  @override
  void dispose() {
    _uhr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          // Wer Bewegung abgestellt hat, bekommt denselben Streich als stehendes Bild.
          painter: _Streichmaler(widget.streich, _tier, widget.saat, _uhr, steht: MediaQuery.disableAnimationsOf(context)),
        ),
      ),
    ),
  );
}

enum Tierart { katze, gans, dackel }

class _Streichmaler extends CustomPainter {
  _Streichmaler(this.streich, this.tier, this.saat, this.uhr, {required this.steht}) : super(repaint: steht ? null : uhr);
  final Streich streich;
  final Tierart tier;
  final int saat;
  final Animation<double> uhr;
  final bool steht;

  @override
  void paint(Canvas canvas, Size size) {
    final t = steht ? 0.5 : uhr.value, w = math.Random(saat);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    switch (streich) {
      case Streich.tier:
        _tier(canvas, size, t, w);
      case Streich.licht:
        _licht(canvas, size, t, w);
      case Streich.fleck:
        _fleck(canvas, size, t, w);
      case Streich.flieger:
        _flieger(canvas, size, t, w);
    }
    canvas.restore();
  }

  /// Läuft quer durchs Bild, bleibt in der Mitte sitzen, sieht sich um und geht weiter.
  void _tier(Canvas canvas, Size size, double t, math.Random w) {
    final e = (size.shortestSide / 62).clamp(4.5, 9.0), y = size.height * (0.62 + w.nextDouble() * 0.28), nachLinks = w.nextBool(), rand = 26 * e;
    final halt = size.width * (0.35 + w.nextDouble() * 0.3), sitzt = t > 0.4 && t < 0.66;
    final x = switch (t) { < 0.4 => -rand + (halt + rand) * t / 0.4, < 0.66 => halt, _ => halt + (size.width + rand - halt) * (t - 0.66) / 0.34 };
    canvas
      ..save()
      ..translate(nachLinks ? size.width - x : x, y)
      ..scale(nachLinks ? -e : e, e);
    Kleintiere.male(canvas, Offset.zero, Kleines(tier.name, tier.name, 0, 0, tut: sitzt || steht ? 'sitzt' : 'laeuft', schritt: x / (e * 11), farbe: tier == Tierart.katze ? const Color(0xFF3A3440) : null), t * streich.dauer / 1000);
    canvas.restore();
  }

  /// Es wird dunkel, und eine Taschenlampe sucht das Bild ab.
  void _licht(Canvas canvas, Size size, double t, math.Random w) {
    final dunkel = (t < 0.08 ? t / 0.08 : t > 0.88 ? (1 - t) / 0.12 : 1.0).clamp(0.0, 1.0), p = w.nextDouble() * 6;
    final mitte = Offset(size.width * (0.5 + 0.34 * math.sin(p + t * 9)), size.height * (0.55 + 0.3 * math.sin(p * 2 + t * 6.3))), r = size.shortestSide * 0.42;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(colors: [const Color(0x00000000), const Color(0x22000000), Color.fromRGBO(3, 4, 9, 0.95 * dunkel)], stops: const [0, 0.62, 1], center: Alignment(mitte.dx / size.width * 2 - 1, mitte.dy / size.height * 2 - 1), radius: r / size.shortestSide).createShader(Offset.zero & size),
    );
  }

  /// Ein Kaffeefleck mit Spritzern, der nach und nach trocknet.
  void _fleck(Canvas canvas, Size size, double t, math.Random w) {
    final da = (t / 0.06).clamp(0.0, 1.0), weg = ((1 - t) / 0.35).clamp(0.0, 1.0), e = size.shortestSide;
    final mitte = Offset(size.width * (0.35 + w.nextDouble() * 0.3), size.height * (0.42 + w.nextDouble() * 0.25));
    void klecks(Offset o, double r, int ecken, double deckung) {
      final weit = [for (var i = 0; i < ecken; i++) r * (0.8 + w.nextDouble() * 0.36)], pfad = Path();
      Offset ecke(int i) => o + Offset.fromDirection(i * 2 * math.pi / ecken, weit[i % ecken] * (0.35 + 0.65 * da));
      pfad.moveTo(((ecke(0) + ecke(ecken - 1)) / 2).dx, ((ecke(0) + ecke(ecken - 1)) / 2).dy);
      for (var i = 0; i < ecken; i++) {
        final n = (ecke(i) + ecke(i + 1)) / 2;
        pfad.quadraticBezierTo(ecke(i).dx, ecke(i).dy, n.dx, n.dy);
      }
      canvas
        ..drawPath(pfad, Paint()..color = Color.fromRGBO(74, 42, 24, deckung * weg))
        ..drawPath(pfad, Paint()..style = PaintingStyle.stroke..strokeWidth = math.max(1.5, r * 0.05)..color = Color.fromRGBO(43, 22, 11, deckung * weg));
    }

    klecks(mitte, e * 0.27, 11, 0.93);
    for (var i = 0; i < 9; i++) {
      klecks(mitte + Offset.fromDirection(w.nextDouble() * 6.3, e * (0.32 + w.nextDouble() * 0.2) * da), e * (0.012 + w.nextDouble() * 0.03), 7, 0.9);
    }
    // Der Rand der Tasse.
    final ring = mitte + Offset(e * 0.2, e * 0.22);
    canvas.drawCircle(ring, e * 0.16, Paint()..style = PaintingStyle.stroke..strokeWidth = e * 0.014..color = Color.fromRGBO(92, 54, 30, 0.75 * weg));
    canvas.drawOval(Rect.fromCenter(center: mitte.translate(-e * 0.08, -e * 0.1), width: e * 0.12, height: e * 0.05), Paint()..color = Color.fromRGBO(255, 240, 220, 0.16 * weg));
  }

  /// Fünf Papierflieger, einer nach dem anderen.
  void _flieger(Canvas canvas, Size size, double t, math.Random w) {
    for (var i = 0; i < 5; i++) {
      final los = i * 0.12, d = ((t - los) / 0.5).clamp(0.0, 1.0), rechts = w.nextBool(), y = size.height * (0.2 + w.nextDouble() * 0.6), g = size.shortestSide * (0.24 + w.nextDouble() * 0.1), schwung = size.height * 0.09, p = w.nextDouble() * 6;
      if (d <= 0 || d >= 1) continue;
      final x = -g + (size.width + 2 * g) * d;
      canvas
        ..save()
        ..translate(rechts ? x : size.width - x, y + math.sin(p + d * 7) * schwung - d * schwung)
        ..scale(rechts ? g : -g, g)
        ..rotate(math.cos(p + d * 7) * 0.22);
      Path eck(List<Offset> o) => Path()..addPolygon(o, true);
      final linie = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.012..strokeJoin = StrokeJoin.round..color = const Color(0xFF9A8F78);
      for (final (form, farbe) in [
        (eck(const [Offset(0.5, 0), Offset(-0.5, -0.24), Offset(-0.26, 0.02)]), const Color(0xFFFFFBF0)),
        (eck(const [Offset(0.5, 0), Offset(-0.26, 0.02), Offset(-0.3, 0.2)]), const Color(0xFFC9BEA6)),
        (eck(const [Offset(0.5, 0), Offset(-0.3, 0.2), Offset(-0.42, 0.06), Offset(-0.26, 0.02)]), const Color(0xFFE8DEC8)),
      ]) {
        canvas
          ..drawPath(form, Paint()..color = farbe)
          ..drawPath(form, linie);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Streichmaler alt) => alt.streich != streich || alt.saat != saat || alt.steht != steht;
}
