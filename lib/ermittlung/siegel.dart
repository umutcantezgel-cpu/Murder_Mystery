import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../geschichte/schattenriss.dart' show EulenZeichen;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'stand.dart';

/// Das goldene Siegel des Kontors: Eule in Wachs. Jeder Riss läuft vom Rand nach innen, mit dem
/// dritten bricht es in zwei Hälften.
class Goldsiegel extends StatelessWidget {
  const Goldsiegel({super.key, this.risse = 0, this.riss = 1, this.groesse = 48, this.blass = false}) : assert(risse >= 0 && risse <= ErmittlungsStand.siegelFehler);

  final int risse;

  /// Wie weit der jüngste Riss schon gelaufen ist.
  final double riss;
  final double groesse;

  /// Noch nicht aufgedrückt: nur der Umriss.
  final bool blass;

  @override
  Widget build(BuildContext context) {
    final bruch = risse == ErmittlungsStand.siegelFehler ? Curves.easeOutCubic.transform(((riss - 0.45) / 0.55).clamp(0.0, 1.0)) : 0.0;
    final ganz = SizedBox.square(
      dimension: groesse,
      child: blass
          ? const CustomPaint(painter: _Umriss())
          : CustomPaint(
              painter: const _Wachs(),
              foregroundPainter: _Risse(risse, riss),
              child: Center(child: EulenZeichen(groesse: groesse * 0.62, farbe: const Color(0xFFFFEDB8), grund: const Color(0xFFB27A22))),
            ),
    );
    if (bruch == 0) return ExcludeSemantics(child: ganz);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: groesse,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final seite in const [-1.0, 1.0])
              Transform.translate(
                offset: Offset(seite * bruch * groesse * 0.1, bruch * groesse * (seite < 0 ? 0.02 : 0.07)),
                child: Transform.rotate(angle: seite * bruch * 0.2, child: ClipPath(clipper: _Haelfte(seite), child: ganz)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Die Bruchlinie von oben nach unten, in Teilen des Halbmessers.
const _bruchlinie = [Offset(0.3, -1.1), Offset(0.12, -0.62), Offset(0.24, -0.34), Offset(-0.04, -0.06), Offset(0.1, 0.24), Offset(-0.14, 0.52), Offset(-0.06, 0.78), Offset(-0.2, 1.1)];

/// Der erste Riss ist der Anfang der Bruchlinie, der zweite kommt von der Seite, der dritte trennt.
const _seitenriss = [Offset(-1.02, 0.3), Offset(-0.7, 0.14), Offset(-0.52, 0.28), Offset(-0.26, 0.06), Offset(-0.04, -0.06)];

class _Haelfte extends CustomClipper<Path> {
  const _Haelfte(this.seite);
  final double seite;

  @override
  Path getClip(Size size) {
    final r = size.width / 2;
    final p = Path()..moveTo(r + _bruchlinie.first.dx * r, -r * 0.4);
    for (final o in _bruchlinie) {
      p.lineTo(r + o.dx * r, r + o.dy * r);
    }
    return p
      ..lineTo(r + _bruchlinie.last.dx * r, r * 2.4)
      ..lineTo(r + seite * r * 1.6, r * 2.4)
      ..lineTo(r + seite * r * 1.6, -r * 0.4)
      ..close();
  }

  @override
  bool shouldReclip(_Haelfte alt) => alt.seite != seite;
}

/// Der Rand läuft ungleichmäßig aus, wie Wachs unter dem Stempel.
Path _rand(Offset mitte, double r) {
  final p = Path();
  for (var i = 0; i <= 72; i++) {
    final w = i / 72 * 2 * math.pi;
    final weit = r * (0.93 + 0.035 * math.sin(w * 3 + 0.8) + 0.025 * math.sin(w * 7 + 2.1) + 0.012 * math.sin(w * 13));
    final o = mitte + Offset.fromDirection(w, weit);
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

class _Wachs extends CustomPainter {
  const _Wachs();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, m = Offset(r, r);
    final rand = _rand(m, r);
    canvas
      ..drawPath(rand.shift(Offset(r * 0.04, r * 0.1)), Paint()..color = Colors.black.withValues(alpha: 0.45)..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.1))
      ..drawPath(
        rand,
        Paint()..shader = const RadialGradient(center: Alignment(-0.4, -0.5), radius: 1.15, colors: [Color(0xFFFFE9A6), Color(0xFFE2AE48), Color(0xFF9A6A1F), Color(0xFF6E4713)], stops: [0, 0.4, 0.82, 1]).createShader(Rect.fromCircle(center: m, radius: r)),
      )
      // Der Abdruck liegt tiefer als der Wulst.
      ..drawCircle(m, r * 0.72, Paint()..color = const Color(0xFFB27A22))
      ..drawArc(Rect.fromCircle(center: m, radius: r * 0.72), math.pi * 0.95, math.pi * 0.85, false, Paint()..color = const Color(0xFF6E4713).withValues(alpha: 0.85)..style = PaintingStyle.stroke..strokeWidth = r * 0.07..strokeCap = StrokeCap.round)
      ..drawArc(Rect.fromCircle(center: m, radius: r * 0.73), -math.pi * 0.05, math.pi * 0.85, false, Paint()..color = const Color(0xFFFFE9A6).withValues(alpha: 0.8)..style = PaintingStyle.stroke..strokeWidth = r * 0.05..strokeCap = StrokeCap.round)
      ..drawArc(Rect.fromCircle(center: m, radius: r * 0.85), math.pi * 1.12, math.pi * 0.42, false, Paint()..color = Colors.white.withValues(alpha: 0.6)..style = PaintingStyle.stroke..strokeWidth = r * 0.06..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Wachs alt) => false;
}

class _Umriss extends CustomPainter {
  const _Umriss();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, m = Offset(r, r);
    canvas
      ..drawPath(_rand(m, r), Paint()..color = Colors.black.withValues(alpha: 0.34))
      ..drawPath(_rand(m, r * 0.97), Paint()..color = const Color(0xFFE2AE48).withValues(alpha: 0.75)..style = PaintingStyle.stroke..strokeWidth = math.max(1.4, r * 0.05))
      ..drawCircle(m, r * 0.66, Paint()..color = const Color(0xFFE2AE48).withValues(alpha: 0.4)..style = PaintingStyle.stroke..strokeWidth = math.max(1, r * 0.03));
  }

  @override
  bool shouldRepaint(_Umriss alt) => false;
}

class _Risse extends CustomPainter {
  const _Risse(this.zahl, this.lauf);
  final int zahl;
  final double lauf;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    void riss(List<Offset> punkte, double v) {
      if (v <= 0) return;
      final weg = Path()..addPolygon([for (final o in punkte) Offset(r + o.dx * r, r + o.dy * r)], false);
      final metrik = weg.computeMetrics().first;
      final teil = metrik.extractPath(0, metrik.length * v.clamp(0.0, 1.0));
      canvas
        ..drawPath(teil.shift(Offset(r * 0.02, r * 0.025)), Paint()..color = const Color(0xFFFFE9A6).withValues(alpha: 0.75)..style = PaintingStyle.stroke..strokeWidth = r * 0.05..strokeJoin = StrokeJoin.bevel)
        ..drawPath(teil, Paint()..color = const Color(0xFF2E1B05)..style = PaintingStyle.stroke..strokeWidth = r * 0.065..strokeJoin = StrokeJoin.bevel);
    }

    canvas.clipPath(_rand(Offset(r, r), r));
    final v = Curves.easeOut.transform(math.min(1, lauf * (zahl == 3 ? 2.2 : 1)));
    if (zahl >= 1) riss(_bruchlinie.sublist(0, 4), zahl == 1 ? v : 1);
    if (zahl >= 2) riss(_seitenriss, zahl == 2 ? v : 1);
    if (zahl >= 3) riss(_bruchlinie.sublist(3), v);
  }

  @override
  bool shouldRepaint(_Risse alt) => alt.zahl != zahl || alt.lauf != lauf;
}

/// Was vom Siegel noch übrig ist, in einem Satz.
String siegelText(L l, ErmittlungsStand stand) => switch (ErmittlungsStand.siegelFehler - stand.siegelRisse) {
      0 => l.siegel_gebrochen,
      1 => l.siegel_letzter,
      final n => l.siegel_haelt(n - 1),
    };

/// Auf der Titelseite: Wer will, drückt vor dem ersten Schritt das Siegel auf die Akte.
class SiegelWahl extends StatefulWidget {
  const SiegelWahl({super.key, required this.an, required this.onWahl});
  final bool an;
  final ValueChanged<bool> onWahl;

  @override
  State<SiegelWahl> createState() => _SiegelWahlState();
}

class _SiegelWahlState extends State<SiegelWahl> with SingleTickerProviderStateMixin {
  late final _druck = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), value: 1);
  bool _nah = false;

  @override
  void dispose() {
    _druck.dispose();
    super.dispose();
  }

  void _tippe() {
    final an = !widget.an;
    Haptics.light();
    if (an) {
      Klang.instanz.spiele('siegel', laut: 0.7);
      if (!MBewegung.ruhig(context)) _druck.forward(from: 0);
    }
    widget.onWahl(an);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final gross = breit ? 78.0 : 62.0;
    return Semantics(
      toggled: widget.an,
      button: true,
      child: Material(
        color: f.grund.withValues(alpha: widget.an ? 0.86 : 0.62),
        shape: MSchraege(schraege: 12, side: BorderSide(width: _nah || widget.an ? 2 : 1, color: widget.an ? const Color(0xFFE2AE48) : Colors.white.withValues(alpha: _nah ? 0.6 : 0.24))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('siegel-wahl'),
          onTap: _tippe,
          onHover: (an) => setState(() => _nah = an),
          onFocusChange: (an) => setState(() => _nah = an),
          child: Padding(
            padding: EdgeInsets.fromLTRB(breit ? 22 : 16, 10, breit ? 30 : 20, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _druck,
                  builder: (context, _) => Transform.scale(scale: 1 + 0.9 * (1 - Curves.easeInQuad.transform(_druck.value)), child: Goldsiegel(blass: !widget.an, groesse: gross)),
                ),
                SizedBox(width: breit ? 20 : 14),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(widget.an ? l.siegel_an : l.siegel_wahl, style: s.marke.copyWith(fontSize: breit ? 21 : 17, color: widget.an ? const Color(0xFFFFE3A0) : f.papier)),
                      const SizedBox(height: 2),
                      Text(l.siegel_regel(ErmittlungsStand.siegelFehler), style: s.text.copyWith(fontSize: breit ? 17 : 15, height: 1.25, color: f.papierLeise)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Das Siegel im Kopf der Karte; antippen sagt, wie viel es noch aushält.
class SiegelMarke extends StatelessWidget {
  const SiegelMarke({super.key, required this.stand});
  final ErmittlungsStand stand;

  @override
  Widget build(BuildContext context) {
    final text = siegelText(L.of(context), stand);
    return Tooltip(
      message: text,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      child: Semantics(label: text, child: SizedBox.square(dimension: 52, child: Center(child: Goldsiegel(risse: stand.siegelRisse, groesse: 46)))),
    );
  }
}

/// Wacht über allen Fenstern: Bekommt das Siegel einen Riss, springt es groß ins Bild.
class SiegelWacht extends StatefulWidget {
  const SiegelWacht({super.key, required this.stand});
  final ErmittlungsStand stand;

  @override
  State<SiegelWacht> createState() => _SiegelWachtState();
}

class _SiegelWachtState extends State<SiegelWacht> with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));
  int _risse = 0;
  Timer? _ton;

  @override
  void initState() {
    super.initState();
    _risse = widget.stand.siegelRisse;
    widget.stand.addListener(_pruefe);
  }

  @override
  void dispose() {
    widget.stand.removeListener(_pruefe);
    _ton?.cancel();
    _lauf.dispose();
    super.dispose();
  }

  void _pruefe() {
    final n = widget.stand.siegelRisse;
    if (n <= _risse) return;
    _risse = n;
    _ton?.cancel();
    _ton = Timer(const Duration(milliseconds: 420), () {
      Klang.instanz.spiele('siegel', laut: 0.85, tonhoehe: _risse == ErmittlungsStand.siegelFehler ? 0.8 : 1.15);
      Haptics.medium();
    });
    _lauf.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final ruhig = MBewegung.ruhig(context), breit = MRahmen.doppelseite(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _lauf,
        builder: (context, _) {
          final t = _lauf.value;
          if (t == 0 || t == 1) return const SizedBox.shrink();
          double teil(double von, double bis) => ((t - von) / (bis - von)).clamp(0.0, 1.0);
          final da = Curves.easeOutBack.transform(teil(0, 0.12)), riss = teil(0.15, 0.36);
          final bebt = ruhig ? 0.0 : math.sin(t * 190) * 5 * (1 - teil(0.15, 0.32)) * (t > 0.15 ? 1 : 0);
          return Opacity(
            opacity: math.min(teil(0, 0.08), 1 - teil(0.88, 1)),
            child: Center(
              child: Transform.translate(
                offset: Offset(bebt, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(scale: ruhig ? 1 : 0.6 + 0.4 * da, child: Goldsiegel(risse: _risse, riss: ruhig ? 1 : riss, groesse: breit ? 200 : 148)),
                    const SizedBox(height: MMass.s16),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: MMass.s24),
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: DecoratedBox(
                          decoration: ShapeDecoration(color: f.grund.withValues(alpha: 0.92), shape: const MSchraege(schraege: 12, side: BorderSide(color: Color(0xFFE2AE48), width: 1.5))),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(22, 9, 28, 11),
                            child: Text(siegelText(l, widget.stand), textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3, color: f.papier)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
