import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../handgriffe/bild/fundstuecke.dart';
import '../handgriffe/bild/stift.dart' show MaterialZufall;
import '../handgriffe/bild/untergrund.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'faelschung.dart';
import 'papier.dart';

/// „Original und Fälschung“ zum Spielen: Man tippt an, was auf den beiden Bildern nicht gleich ist. Am Handy
/// liegen sie untereinander, sonst nebeneinander.
class FaelschungSpiel extends StatefulWidget {
  const FaelschungSpiel({super.key, required this.bild, required this.titel, required this.text, required this.onFertig, required this.onZu});
  final Faelschung bild;
  final String titel;

  /// Die Zeile unter den Bildern.
  final String text;

  /// Mit der Zahl der Fehlgriffe und der Hilfen.
  final void Function(int daneben, int hilfen) onFertig;
  final VoidCallback onZu;

  @override
  State<FaelschungSpiel> createState() => FaelschungSpielState();
}

class FaelschungSpielState extends State<FaelschungSpiel> with TickerProviderStateMixin {
  final _gefunden = <int>[];
  final _daneben = <Offset>[];
  int _hilfen = 0;
  int? _hinweis;
  late final _strich = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);
  late final _puls = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  /// Mit Tasten und Controller wandert eine Lupe über das Bild.
  Offset? _zeiger;
  final _fokus = FocusNode(debugLabel: 'faelschung');

  bool get _fertig => _gefunden.length == widget.bild.unterschiede.length;

  @override
  void dispose() {
    _strich.dispose();
    _puls.dispose();
    _fokus.dispose();
    super.dispose();
  }

  /// Tippt in Einheiten der Zeichnung auf das Bild.
  void tippe(Offset ort) {
    if (_fertig) return;
    final u = widget.bild.treffer(ort, _gefunden.toSet());
    if (u == null) {
      // Ein zweiter Tipp auf einen gefundenen Unterschied ist kein Fehlgriff.
      if (widget.bild.treffer(ort, const {}) != null) return;
      Klang.instanz.spiele('pech', laut: 0.45);
      setState(() => _daneben.add(ort));
      return;
    }
    Klang.instanz.spiele('stift', laut: 0.8);
    HapticFeedback.lightImpact();
    setState(() {
      _gefunden.add(u);
      if (_hinweis == u) _hinweis = null;
    });
    _strich.forward(from: MediaQuery.disableAnimationsOf(context) ? 1 : 0);
    if (!_fertig) return;
    Klang.instanz.spiele('erfolg', laut: 0.8);
    Future<void>.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) widget.onFertig(_daneben.length, _hilfen);
    });
  }

  void _hilf() {
    final offen = [for (var i = 0; i < widget.bild.unterschiede.length; i++) if (!_gefunden.contains(i)) i];
    if (offen.isEmpty) return;
    Klang.instanz.spiele('zettel', laut: 0.6);
    setState(() {
      if (_hinweis == null) _hilfen++;
      _hinweis ??= offen.first;
    });
    _puls.forward(from: 0);
  }

  KeyEventResult _taste(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    const f = Faelschung.flaeche, schritt = 3.5;
    final (dx, dy) = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowLeft => (-schritt, 0.0),
      LogicalKeyboardKey.arrowRight => (schritt, 0.0),
      LogicalKeyboardKey.arrowUp => (0.0, -schritt),
      LogicalKeyboardKey.arrowDown => (0.0, schritt),
      _ => (0.0, 0.0),
    };
    if (dx != 0 || dy != 0) {
      final z = _zeiger ?? f.center(Offset.zero);
      setState(() => _zeiger = Offset((z.dx + dx).clamp(0, f.width), (z.dy + dy).clamp(0, f.height)));
      return KeyEventResult.handled;
    }
    switch (e.logicalKey) {
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.space || LogicalKeyboardKey.gameButtonA when _zeiger != null:
        if (e is KeyDownEvent) tippe(_zeiger!);
      case LogicalKeyboardKey.keyH:
        _hilf();
      case LogicalKeyboardKey.escape:
        widget.onZu();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), b = widget.bild, breit = MRahmen.doppelseite(context), n = b.unterschiede.length;
    return Focus(
      focusNode: _fokus,
      autofocus: true,
      onKeyEvent: _taste,
      child: Zeitungsrahmen(
        titel: widget.titel,
        unter: l.zeitung_bild_stand(_gefunden.length, n),
        onZu: widget.onZu,
        knoepfe: [(Icons.lightbulb_outline_rounded, l.zeitung_bild_hilfe, _hilf, 'bild-hilfe')],
        child: LayoutBuilder(
          builder: (context, box) {
            const f = Faelschung.flaeche;
            final luft = breit ? 24.0 : 12.0, schrift = MDruckSchrift.text.copyWith(fontSize: breit ? 18 : 15, height: 1.25, fontStyle: FontStyle.italic);
            // Neben- oder untereinander, je nachdem, was die Bilder größer macht. Unter jedem steht eine Zeile.
            const zeile = 30.0;
            final unten = breit ? 74.0 : 56.0;
            final neben = math.min((box.maxWidth - luft) / 2 / f.width, (box.maxHeight - zeile - unten) / f.height);
            final unter = math.min(box.maxWidth / f.width, ((box.maxHeight - unten - luft) / 2 - zeile) / f.height);
            final k = math.max(neben, unter);
            Widget seite(bool echt) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: '${echt ? l.zeitung_bild_original : l.zeitung_bild_faelschung}. ${l.zeitung_bild_stand(_gefunden.length, n)}',
                  child: MouseRegion(
                    cursor: SystemMouseCursors.precise,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) {
                        _zeiger = null;
                        _fokus.requestFocus();
                        tippe(d.localPosition / k);
                      },
                      child: SizedBox(
                        width: f.width * k,
                        height: f.height * k,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            RepaintBoundary(child: AlsBild(child: CustomPaint(painter: BildMaler(b, echt: echt)))),
                            IgnorePointer(
                              child: AnimatedBuilder(
                                animation: Listenable.merge([_strich, _puls]),
                                builder: (context, _) => CustomPaint(
                                  painter: _Kreise(b, List.of(_gefunden), List.of(_daneben), _strich.value, _hinweis, _puls.value, _zeiger),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: zeile, child: Center(child: Text(echt ? l.zeitung_bild_original : l.zeitung_bild_faelschung, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 22 : 18, height: 1)))),
              ],
            );
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (neben >= unter) Row(mainAxisAlignment: MainAxisAlignment.center, children: [seite(true), SizedBox(width: luft), seite(false)]) else ...[seite(true), SizedBox(height: luft), seite(false)],
                SizedBox(
                  height: unten,
                  child: Center(child: Text(widget.text, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: schrift)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Eins der beiden Bilder. Es ist gedruckt: ein feines Raster und ein weißer Rand.
class BildMaler extends CustomPainter {
  const BildMaler(this.bild, {required this.echt});
  final Faelschung bild;
  final bool echt;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / Faelschung.flaeche.width;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(k);
    Untergrund(canvas, Faelschung.flaeche, bild.samen, farbe: bild.grundfarbe).male(bild.grund);
    for (final d in echt ? bild.original : bild.faelschung) {
      canvas
        ..save()
        ..translate(d.mitte.dx, d.mitte.dy)
        ..rotate(d.winkel)
        ..scale(d.gespiegelt ? -d.mass : d.mass, d.mass);
      maleFundstueck(canvas, d.was, d.samen, farbe: d.farbe);
      canvas.restore();
    }
    canvas.restore();
    // Druckpunkte, so fein, dass man sie erst aus der Nähe sieht.
    final punkte = <Offset>[for (var y = 1.5; y < size.height; y += 3) for (var x = (y ~/ 3).isEven ? 1.5 : 3.0; x < size.width; x += 3) Offset(x, y)];
    canvas
      ..drawPoints(ui.PointMode.points, punkte, Paint()..color = const Color(0x12201408)..strokeWidth = 1.3..strokeCap = StrokeCap.round)
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0x14F0E2B8))
      ..drawRect((Offset.zero & size).deflate(2.5), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xFFFBF6EA))
      ..drawRect((Offset.zero & size).deflate(0.6), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = MDruck.tinte);
  }

  @override
  bool shouldRepaint(BildMaler alt) => alt.bild != bild || alt.echt != echt;
}

/// Rote Kringel um alles Gefundene, kleine Kreuze für Fehlgriffe, ein pulsierender Ring als Hilfe.
class _Kreise extends CustomPainter {
  const _Kreise(this.bild, this.gefunden, this.daneben, this.strich, this.hinweis, this.puls, this.zeiger);
  final Faelschung bild;
  final List<int> gefunden;
  final List<Offset> daneben;
  final double strich, puls;
  final int? hinweis;
  final Offset? zeiger;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / Faelschung.flaeche.width;
    canvas
      ..clipRect(Offset.zero & size)
      ..scale(k);
    final rot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xF0D0202E);
    final hell = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xB0FFFFFF);
    for (final (i, g) in gefunden.indexed) {
      final u = bild.unterschiede[g], r = math.max(u.radius * 1.12, 6.5), z = MaterialZufall(g * 31 + 7), weit = i == gefunden.length - 1 ? strich : 1.0;
      // Von Hand gezogen: Der Kreis trifft sich nicht ganz und wird zum Ende hin weiter.
      final p = Path(), start = z.zwischen(-2.6, -1.6), ex = z.zwischen(0.92, 1.08);
      for (var j = 0; j <= (46 * weit).round(); j++) {
        final w = start + j / 46 * 6.75, q = r * (1 + 0.07 * j / 46), o = u.mitte + Offset(math.cos(w) * q * ex, math.sin(w) * q / ex);
        j == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      canvas
        ..drawPath(p, hell)
        ..drawPath(p, rot);
    }
    final kreuz = Paint()
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xCC2A211B);
    for (final d in daneben) {
      canvas
        ..drawLine(d + const Offset(-1.6, -1.6), d + const Offset(1.6, 1.6), kreuz)
        ..drawLine(d + const Offset(1.6, -1.6), d + const Offset(-1.6, 1.6), kreuz);
    }
    if (hinweis case final h? when puls > 0) {
      // Der Ring liegt nur ungefähr richtig, suchen muss man noch selbst.
      final u = bild.unterschiede[h], z = MaterialZufall(h * 13 + 3), m = u.mitte + Offset(z.zwischen(-6, 6), z.zwischen(-6, 6)), welle = math.sin(puls * math.pi * 3).abs();
      final ring = Paint()..style = PaintingStyle.stroke;
      canvas
        ..drawCircle(m, 17 + welle * 2, ring..strokeWidth = 2.4..color = const Color(0x90FFFFFF))
        ..drawCircle(m, 17 + welle * 2, ring..strokeWidth = 1.2..color = const Color(0xFFE0A020));
    }
    if (zeiger case final z?) {
      final ring = Paint()..style = PaintingStyle.stroke;
      canvas
        ..drawCircle(z, 6, ring..strokeWidth = 1.6..color = const Color(0xFFFFFFFF))
        ..drawCircle(z, 6, ring..strokeWidth = 0.7..color = MDruck.tinte)
        ..drawCircle(z, 0.8, Paint()..color = MDruck.tinte);
    }
  }

  @override
  bool shouldRepaint(_Kreise alt) => alt.gefunden.length != gefunden.length || alt.daneben.length != daneben.length || alt.strich != strich || alt.puls != puls || alt.hinweis != hinweis || alt.zeiger != zeiger;
}
