import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../handgriffe/bild/fundstuecke.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'haeuser.dart';
import 'haus_bild.dart';
import 'nacht.dart';

/// Die Farbe des Sockels einer Puppe: ihre Kleidung, nur kräftig genug für Schrift.
Color puppenfarbe(LookDef look) {
  final c = Color(int.parse(look.coat.substring(1), radix: 16) | 0xFF000000);
  final h = HSLColor.fromColor(c);
  return h.withLightness(h.lightness.clamp(0.22, 0.38)).toColor();
}

/// Eine Spielpuppe: Büste auf einem gedrechselten Sockel mit ihrem Namen.
class PuppenFigur extends StatelessWidget {
  const PuppenFigur(this.puppe, {super.key, required this.groesse, this.gewaehlt = false, this.blass = false});
  final Puppe puppe;

  /// Breite; mit dem Sockel ist sie [hoehe] hoch.
  final double groesse;
  final bool gewaehlt, blass;

  static double hoehe(double groesse) => groesse * 1.25;

  @override
  Widget build(BuildContext context) {
    final farbe = puppenfarbe(puppe.look);
    return AnimatedScale(
      duration: MBewegung.schnell(context),
      scale: gewaehlt ? 1.16 : 1,
      alignment: Alignment.bottomCenter,
      child: Opacity(
        opacity: blass ? 0.45 : 1,
        child: SizedBox(
          width: groesse,
          height: hoehe(groesse),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (gewaehlt)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [MFarben.von(context).akzentHell.withValues(alpha: 0.75), MFarben.von(context).akzentHell.withValues(alpha: 0)])),
                  ),
                ),
              Positioned(left: 0, right: 0, bottom: groesse * 0.22, height: groesse, child: Portrait(look: puppe.look, size: groesse, background: false)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: groesse * 0.31,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: farbe,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(groesse * 0.05), bottom: Radius.circular(groesse * 0.11)),
                    border: Border.all(color: gewaehlt ? MFarben.von(context).akzentHell : const Color(0xFFE8C48A), width: math.max(1, groesse * 0.028)),
                    boxShadow: const [BoxShadow(color: Color(0x80000000), blurRadius: 3, offset: Offset(0, 1.5))],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: groesse * 0.05),
                    child: FittedBox(
                      child: Text(puppe.name, textScaler: TextScaler.noScaling, style: MRohSchrift.knopf.copyWith(fontSize: 15, height: 1.15, color: const Color(0xFFFFF4DC), letterSpacing: 0.3)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Das Haus mit den Puppen darin und davor dem Brett für alle, die noch nirgends stehen. Puppen lassen sich
/// ziehen; wer lieber tippt, wählt erst die Puppe und dann das Zimmer.
class PuppenBuehne extends StatefulWidget {
  const PuppenBuehne({super.key, required this.welt, required this.haus, required this.wege, required this.zeit, this.klemmt, this.ding, this.ort, this.wann = const [], this.gewaehlt, this.erreichbar, this.entlastet = const {}, this.falsch = const {}, this.beute, this.offeneZimmer, this.brett = true, this.schilder = true, this.onWaehle, this.onStelle, this.onZimmer});

  final Puppenwelt welt;
  final Puppenhaus haus;
  final List<List<int?>> wege;
  final int zeit;
  final int? klemmt;

  /// Was verschwindet, aus welchem Zimmer und um welche Zeit.
  final int? ding, ort;
  final List<int> wann;
  final int? gewaehlt;

  /// Wohin eine Puppe jetzt kann, als Bitmuster.
  final int Function(int puppe)? erreichbar;
  final Set<int> entlastet;

  /// Puppen, die gerade an einer unmöglichen Stelle stehen.
  final Set<int> falsch;

  /// Wer das Ding schon hat (bei der Auflösung).
  final int? beute;

  /// Nur diese Zimmer lassen sich antippen (beim Planen).
  final int? offeneZimmer;
  final bool brett;

  /// Namen an den Zimmern; auf dem Plakat fehlen sie, damit es in jeder Sprache passt.
  final bool schilder;
  final ValueChanged<int>? onWaehle;
  final void Function(int puppe, int? zimmer)? onStelle;
  final ValueChanged<int>? onZimmer;

  /// So hoch wird die Bühne bei dieser Breite.
  static double hoehe(double breite, {bool brett = true}) => breite * Hausmass.hoehe / Hausmass.breite + (brett ? _brett(breite) : 0);
  static double breiteFuer(double hoehe, {bool brett = true}) => hoehe / (Hausmass.hoehe / Hausmass.breite + (brett ? _puppe * 1.25 / Hausmass.breite + 0.03 : 0));

  /// Breite einer Puppe im Blatt des Hauses.
  static const _puppe = 47.0;
  static double _brett(double breite) => breite * (_puppe * 1.25 / Hausmass.breite + 0.03);

  @override
  State<PuppenBuehne> createState() => _PuppenBuehneState();
}

class _PuppenBuehneState extends State<PuppenBuehne> {
  /// Die gezogene Puppe und wo sie gerade schwebt.
  int? _zug;
  Offset _ort = Offset.zero;
  int? _ueber;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final k = box.maxWidth / Hausmass.breite, g = PuppenBuehne._puppe * k, h = PuppenFigur.hoehe(g);
          final haushoehe = Hausmass.hoehe * k, brett = widget.brett ? PuppenBuehne._brett(box.maxWidth) : 0.0;
          final plaetze = _plaetze(k, g, h, haushoehe, brett);
          final aktiv = _zug ?? widget.gewaehlt;
          final kann = widget.offeneZimmer ?? (aktiv == null ? null : widget.erreichbar?.call(aktiv));
          // Wer gezogen wird oder gewählt ist, steht vorn; sonst die untere Reihe vor der oberen.
          final reihenfolge = [for (var p = 0; p < widget.wege.length; p++) p]..sort((a, b) => a == aktiv ? 1 : (b == aktiv ? -1 : plaetze[a].dy.compareTo(plaetze[b].dy)));
          return SizedBox(
            height: haushoehe + brett,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (widget.brett) Positioned(left: 0, right: 0, bottom: 0, height: brett * 0.34, child: const CustomPaint(painter: _Brett())),
                Positioned(left: 0, right: 0, top: 0, height: haushoehe, child: HausBild(id: widget.haus.id, arten: widget.haus.arten, tueren: widget.haus.tueren, klemmt: widget.klemmt)),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: haushoehe,
                  child: IgnorePointer(child: ExcludeSemantics(child: CustomPaint(painter: _Zeichen(kann: kann, ueber: _ueber, tatort: widget.ort, tatzeit: widget.wann.contains(widget.zeit), farbe: MFarben.von(context).akzentHell, signal: MFarben.von(context).signal)))),
                ),
                for (var r = 0; r < Haus.zimmer; r++) _zimmer(context, r, k, kann),
                if (widget.ding case final d?)
                  if (widget.ort case final ort?) _ding(context, d, ort, k, plaetze, g),
                for (final p in reihenfolge) _puppe(context, p, plaetze[p], g, h, k, haushoehe),
              ],
            ),
          );
        },
      );

  /// Die linke obere Ecke jeder Puppe. Mehr als drei in einem Zimmer stehen in zwei Reihen.
  List<Offset> _plaetze(double k, double g, double h, double haushoehe, double brett) {
    final aus = List.filled(widget.wege.length, Offset.zero);
    for (var r = 0; r < Haus.zimmer; r++) {
      final da = [for (var p = 0; p < widget.wege.length; p++) if (widget.wege[p][widget.zeit] == r) p];
      final platz = Hausmass.platz(r), boden = (platz.bottom - 3) * k;
      final hinten = da.length > 3 ? da.sublist(0, da.length ~/ 2) : const <int>[], vorn = da.sublist(hinten.length);
      void reihe(List<int> leute, double unten, double versatz) {
        final weite = platz.width * k - g, schritt = leute.length < 2 ? 0.0 : math.min(g * 0.98, weite / (leute.length - 1));
        final links = platz.left * k + (weite - schritt * (leute.length - 1)) / 2 + versatz;
        for (final (i, p) in leute.indexed) {
          aus[p] = Offset(links + i * schritt, unten - h);
        }
      }

      reihe(hinten, boden - h * 0.52, 0);
      reihe(vorn, boden, 0);
    }
    final warten = [for (var p = 0; p < widget.wege.length; p++) if (widget.wege[p][widget.zeit] == null) p];
    // Auf dem Brett behält jede Puppe ihren Platz, damit man sie wiederfindet.
    final weite = Hausmass.breite * k - 16 * k, feld = weite / widget.wege.length;
    for (final p in warten) {
      aus[p] = Offset(8 * k + feld * (p + 0.5) - g / 2, haushoehe + brett - h - 2 * k);
    }
    return aus;
  }

  Widget _zimmer(BuildContext context, int r, double k, int? kann) {
    final z = Hausmass.zimmer(r), name = widget.haus.zimmer[r].name;
    final tippbar = widget.onZimmer != null && (widget.offeneZimmer == null || widget.offeneZimmer! >> r & 1 == 1) && (widget.offeneZimmer != null || widget.gewaehlt != null);
    final platz = Hausmass.platz(r);
    return Positioned(
      left: z.left * k,
      top: z.top * k,
      width: z.width * k,
      height: z.height * k,
      child: Semantics(
        button: tippbar,
        label: name,
        excludeSemantics: true,
        onTap: tippbar ? () => widget.onZimmer!(r) : null,
        child: MTipp(
          key: ValueKey('zimmer-$r'),
          onTap: tippbar ? () => widget.onZimmer!(r) : null,
          child: Stack(
            children: [
              if (widget.schilder) Positioned(
                left: (platz.left - z.left) * k + 1,
                top: 3 * k,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xB3120C10), borderRadius: BorderRadius.circular(3)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(5, 1, 5, 1.5),
                    child: Text(name, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2), style: MRohSchrift.knopf.copyWith(fontSize: (11.5 * k).clamp(11.5, 19), height: 1.2, color: const Color(0xFFF6E7C6), letterSpacing: 0.2)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Das Fundstück auf seinem Bord; nach der Tat bleibt nur ein leerer Fleck, oder jemand trägt es.
  Widget _ding(BuildContext context, int d, int ort, double k, List<Offset> plaetze, double g) {
    final platz = Hausmass.platz(ort), groesse = 30.0 * k;
    final heim = Offset((platz.right - 32) * k, (platz.top + 20) * k);
    final traeger = widget.beute;
    final weg = traeger == null && widget.wann.isNotEmpty && widget.zeit > widget.wann.last;
    final o = traeger == null ? heim : plaetze[traeger] + Offset(g * 0.62, g * 0.62);
    return AnimatedPositioned(
      duration: MBewegung.langsam(context),
      curve: Curves.easeInOutCubic,
      left: o.dx,
      top: o.dy,
      width: groesse,
      height: groesse,
      child: IgnorePointer(child: ExcludeSemantics(child: CustomPaint(painter: DingMaler(widget.haus.dinge[d].was, leer: weg)))),
    );
  }

  Widget _puppe(BuildContext context, int p, Offset ort, double g, double h, double k, double haushoehe) {
    final l = L.of(context);
    final puppe = widget.welt.puppen[p], r = widget.wege[p][widget.zeit];
    final gezogen = _zug == p, beweglich = widget.onStelle != null, dran = widget.gewaehlt;
    // Wer eine Puppe in der Hand hat und auf eine andere tippt, meint deren Zimmer.
    final hin = r != null && dran != null && (widget.onWaehle == null || (dran != p && widget.wege[dran][widget.zeit] != r)) && widget.onZimmer != null && (widget.offeneZimmer == null || widget.offeneZimmer! >> r & 1 == 1);
    final onTap = hin ? () => widget.onZimmer!(r) : (widget.onWaehle == null ? null : () => widget.onWaehle!(p));
    final figur = PuppenFigur(puppe, groesse: g, gewaehlt: gezogen || widget.gewaehlt == p, blass: widget.entlastet.contains(p));
    final o = gezogen ? _ort : ort;
    return AnimatedPositioned(
      key: ValueKey('puppe-$p'),
      duration: gezogen ? Duration.zero : MBewegung.normal(context),
      curve: Curves.easeInOutCubic,
      left: o.dx,
      top: o.dy,
      child: Semantics(
        button: onTap != null,
        selected: widget.gewaehlt == p,
        label: '${puppe.name}, ${r == null ? l.phaus_kiste : widget.haus.zimmer[r].name}',
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          onPanStart: !beweglich
              ? null
              : (d) {
                  Haptics.selection();
                  setState(() {
                    _zug = p;
                    _ort = ort;
                  });
                },
          onPanUpdate: !beweglich
              ? null
              : (d) => setState(() {
                    _ort += d.delta;
                    _ueber = Hausmass.bei((_ort + Offset(g / 2, h * 0.7)) / k);
                  }),
          onPanEnd: !beweglich ? null : (_) => _lass(p),
          onPanCancel: !beweglich
              ? null
              : () => setState(() {
                    _zug = null;
                    _ueber = null;
                  }),
          child: MTipp(
            onTap: onTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                figur,
                if (widget.falsch.contains(p) && !gezogen)
                  Positioned(right: -3, top: -2, child: _Marke(Icons.priority_high_rounded, MFarben.von(context).signal, g * 0.36))
                else if (widget.entlastet.contains(p) && !gezogen)
                  Positioned(right: -3, top: -2, child: _Marke(Icons.check_rounded, const Color(0xFF3F7A4B), g * 0.36)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _lass(int p) {
    final ziel = _ueber;
    setState(() {
      _zug = null;
      _ueber = null;
    });
    Klang.instanz.spiele('figur', laut: 0.6);
    Haptics.light();
    widget.onStelle!(p, ziel);
  }
}

class _Marke extends StatelessWidget {
  const _Marke(this.zeichen, this.farbe, this.groesse);
  final IconData zeichen;
  final Color farbe;
  final double groesse;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: farbe, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFFF4DC), width: 1.4)),
        child: SizedBox.square(dimension: groesse, child: Icon(zeichen, size: groesse * 0.74, color: const Color(0xFFFFF4DC))),
      );
}

/// Ein Fundstück auf einem kleinen Bord; [leer] heißt, da steht nichts mehr.
class DingMaler extends CustomPainter {
  const DingMaler(this.was, {this.leer = false});
  final String was;
  final bool leer;

  @override
  void paint(Canvas c, Size size) {
    final m = size.center(Offset.zero), g = size.shortestSide / 2;
    if (leer) {
      final strich = Paint()..color = const Color(0xCCFFE3B0)..style = PaintingStyle.stroke..strokeWidth = g * 0.12..strokeCap = StrokeCap.round;
      for (var i = 0; i < 8; i++) {
        c.drawArc(Rect.fromCircle(center: m, radius: g * 0.82), i * math.pi / 4, math.pi / 7, false, strich);
      }
      return;
    }
    c.drawCircle(m, g, Paint()..color = const Color(0xE6FFF1CF));
    c.drawCircle(m, g, Paint()..color = const Color(0xFFD5A544)..style = PaintingStyle.stroke..strokeWidth = g * 0.12);
    final f = fundstuecke[was];
    if (f == null) return;
    c.save();
    c.translate(m.dx, m.dy);
    c.scale(g * 1.5 / math.sqrt(f.breite * f.breite + f.hoehe * f.hoehe));
    maleFundstueck(c, was, 5);
    c.restore();
  }

  @override
  bool shouldRepaint(DingMaler alt) => alt.was != was || alt.leer != leer;
}

/// Was sich über den Zimmern ändert: wohin eine Puppe kann und wo die Tat geschah.
class _Zeichen extends CustomPainter {
  const _Zeichen({required this.kann, required this.ueber, required this.tatort, required this.tatzeit, required this.farbe, required this.signal});
  final int? kann, ueber, tatort;
  final bool tatzeit;
  final Color farbe, signal;

  @override
  void paint(Canvas c, Size size) {
    final k = size.width / Hausmass.breite;
    Rect rect(int r) => Rect.fromLTRB(Hausmass.zimmer(r).left * k, Hausmass.zimmer(r).top * k, Hausmass.zimmer(r).right * k, Hausmass.zimmer(r).bottom * k);
    if (kann case final kann?) {
      for (var r = 0; r < Haus.zimmer; r++) {
        if (kann >> r & 1 == 0) {
          c.drawRect(rect(r), Paint()..color = const Color(0xA6080509));
        } else {
          c.drawRect(rect(r).deflate(1.5), Paint()..color = farbe.withValues(alpha: 0.8)..style = PaintingStyle.stroke..strokeWidth = 2);
        }
      }
    }
    if (tatort case final r? when tatzeit) {
      final z = rect(r).deflate(2.5);
      final weg = Path()..addRect(z);
      for (final m in weg.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 14) {
          c.drawPath(m.extractPath(d, d + 8), Paint()..color = signal..style = PaintingStyle.stroke..strokeWidth = 3);
        }
      }
    }
    if (ueber case final r?) c.drawRect(rect(r), Paint()..color = farbe.withValues(alpha: 0.24));
  }

  @override
  bool shouldRepaint(_Zeichen alt) => alt.kann != kann || alt.ueber != ueber || alt.tatort != tatort || alt.tatzeit != tatzeit || alt.farbe != farbe || alt.signal != signal;
}

/// Das Brett vor dem Haus.
class _Brett extends CustomPainter {
  const _Brett();

  @override
  void paint(Canvas c, Size size) {
    final r = Offset.zero & size;
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, const [Color(0xFF8A5C36), Color(0xFF5A3820)]));
    c.drawRect(Rect.fromLTWH(3, 1, size.width - 6, 1.6), Paint()..color = const Color(0x66FFE3B0));
  }

  @override
  bool shouldRepaint(_Brett alt) => false;
}

/// Eine der vier Uhren, mit denen man durch den Abend springt.
class Uhrknopf extends StatelessWidget {
  const Uhrknopf({super.key, required this.stunde, required this.text, required this.an, required this.tatzeit, required this.onTap, this.groesse = 34});

  /// Null ist acht Uhr.
  final int stunde;
  final String text;
  final bool an, tatzeit;
  final VoidCallback? onTap;
  final double groesse;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return Semantics(
      button: true,
      selected: an,
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MBewegung.schnell(context),
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: an ? f.akzent.withValues(alpha: 0.28) : Colors.transparent, border: Border(bottom: BorderSide(color: an ? f.akzentHell : f.linieStark, width: 3))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox.square(dimension: groesse, child: CustomPaint(painter: _Zifferblatt(stunde + 8, an: an, tatzeit: tatzeit, signal: f.signal))),
              const SizedBox(width: 6),
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, style: s.ueberschrift.copyWith(fontSize: 19, height: 1.1, color: an ? f.akzentHell : f.papier)))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Zifferblatt extends CustomPainter {
  const _Zifferblatt(this.stunde, {required this.an, required this.tatzeit, required this.signal});
  final int stunde;
  final bool an, tatzeit;
  final Color signal;

  @override
  void paint(Canvas c, Size size) {
    final m = size.center(Offset.zero), g = size.shortestSide / 2;
    c.drawCircle(m, g, Paint()..color = tatzeit ? signal : const Color(0xFFD5A544));
    c.drawCircle(m, g * 0.82, Paint()..color = an ? const Color(0xFFFFF4DC) : const Color(0xFFD9CDB4));
    final tinte = Paint()..color = const Color(0xFF2B2622)..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawCircle(m + Offset(math.sin(a), -math.cos(a)) * g * 0.68, i % 3 == 0 ? g * 0.06 : g * 0.035, tinte);
    }
    c.drawLine(m, m + Offset(0, -g * 0.62), tinte..strokeWidth = g * 0.09);
    final a = stunde * math.pi / 6;
    c.drawLine(m, m + Offset(math.sin(a), -math.cos(a)) * g * 0.42, tinte..strokeWidth = g * 0.13);
  }

  @override
  bool shouldRepaint(_Zifferblatt alt) => alt.stunde != stunde || alt.an != an || alt.tatzeit != tatzeit || alt.signal != signal;
}
