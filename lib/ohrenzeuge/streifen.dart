import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/huellen.dart';
import '../stil/stil.dart';
import 'band.dart' show Schallart, Tonband;
import 'geraet.dart';

/// Das Band als Streifen: Wellen, wo etwas klingt, darunter, von wo bis wo jede Spur geht.
/// Mit dem Finger zieht man es unter dem Tonkopf hin und her.
class Bandstreifen extends StatefulWidget {
  const Bandstreifen({super.key, required this.geraet, this.marke, this.farben = const {}});
  final Bandgeraet geraet;

  /// Eine Stelle, die der Spieler gesetzt hat, in Millisekunden.
  final int? marke;

  /// Farbe der Spuren, denen schon Schuhe gehören.
  final Map<int, Color> farben;

  @override
  State<Bandstreifen> createState() => _BandstreifenState();
}

class _BandstreifenState extends State<Bandstreifen> with SingleTickerProviderStateMixin {
  late final AnimationController _bild = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  late List<double> _wellen;
  Tonband? _ton;
  bool _lief = false;

  @override
  void initState() {
    super.initState();
    _wellen = _messen();
    widget.geraet.addListener(_folge);
    _folge();
  }

  @override
  void didUpdateWidget(Bandstreifen alt) {
    super.didUpdateWidget(alt);
    if (alt.geraet == widget.geraet) return;
    alt.geraet.removeListener(_folge);
    widget.geraet.addListener(_folge);
    _wellen = _messen();
    _folge();
  }

  @override
  void dispose() {
    widget.geraet.removeListener(_folge);
    _bild.dispose();
    super.dispose();
  }

  void _folge() => widget.geraet.laeuft ? (_bild.isAnimating ? null : _bild.repeat()) : _bild.stop();

  /// Wie laut es an jeder Stelle ist, aus den Umrissen der einzelnen Klänge.
  List<double> _messen() {
    const n = 180;
    final ton = _ton = widget.geraet.ton, aus = List.filled(n, 0.06);
    for (final s in ton.schall) {
      final umriss = huellen[s.datei]?.$2 ?? huellen[s.datei.replaceFirst(RegExp(r'\d+$'), '')]?.$2;
      if (umriss == null || s.art == Schallart.echo || s.datei.contains('ding_pendel') || s.datei.contains('strab_stoss')) continue;
      final laut = s.laut * (s.art.name == 'schritt' ? 0.6 : 0.95) / (1 + 0.6 * s.y);
      final von = (s.ms / ton.dauer * n).floor(), bis = ((s.ms + s.dauer) / ton.dauer * n).ceil();
      for (var i = von; i < math.min(bis, n); i++) {
        final u = ((i + 0.5) / n * ton.dauer - s.ms) / s.dauer;
        final h = int.parse(umriss[(u.clamp(0.0, 0.999) * umriss.length).floor()]) / 9;
        aus[i] = math.max(aus[i], h * laut);
      }
    }
    return aus;
  }

  void _zieh(double dx, double breite) => widget.geraet.springe(dx / breite * widget.geraet.ton.dauer);

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    // Nach dem Umwickeln liegt ein anderes Band auf.
    if (!identical(_ton, widget.geraet.ton)) _wellen = _messen();
    return LayoutBuilder(
      builder: (context, box) => MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _zieh(d.localPosition.dx, box.maxWidth),
          onHorizontalDragStart: (_) {
            _lief = widget.geraet.laeuft;
            widget.geraet.halt();
          },
          onHorizontalDragUpdate: (d) => _zieh(d.localPosition.dx, box.maxWidth),
          onHorizontalDragEnd: (_) => _lief ? widget.geraet.los() : null,
          child: SizedBox(
            height: 74,
            width: box.maxWidth,
            child: CustomPaint(painter: _StreifenMaler(widget.geraet, _wellen, widget.marke, widget.farben, f, s.marke.copyWith(fontSize: 13, color: Colors.white), _bild)),
          ),
        ),
      ),
    );
  }
}

class _StreifenMaler extends CustomPainter {
  _StreifenMaler(this.geraet, this.wellen, this.marke, this.farben, this.f, this.schrift, Listenable bild) : super(repaint: Listenable.merge([bild, geraet]));
  final Bandgeraet geraet;
  final List<double> wellen;
  final int? marke;
  final Map<int, Color> farben;
  final MFarben f;
  final TextStyle schrift;

  @override
  void paint(Canvas canvas, Size g) {
    const oben = 48.0;
    final d = geraet.ton.dauer, x0 = geraet.stelle / d * g.width;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0, 0, g.width, oben), const Radius.circular(3)), Paint()..color = const Color(0xFF2A1812));
    final b = g.width / wellen.length;
    final gespielt = Paint()
      ..color = f.akzentHell
      ..strokeWidth = math.max(1, b * 0.62), kommt = Paint()
      ..color = f.papierLeise.withValues(alpha: 0.6)
      ..strokeWidth = math.max(1, b * 0.62);
    for (final (i, h) in wellen.indexed) {
      final x = (i + 0.5) * b, y = math.max(1.2, h * oben * 0.44);
      canvas.drawLine(Offset(x, oben / 2 - y), Offset(x, oben / 2 + y), x <= x0 ? gespielt : kommt);
    }
    // Unter dem Band die Spuren mit ihrer Nummer; überschneiden sie sich, rutscht eine tiefer.
    for (final (i, s) in geraet.ton.spuren.indexed) {
      final farbe = farben[i] ?? f.signal, y = oben + 8 + (i.isOdd ? 11.0 : 0.0), a = s.von / d * g.width, e = s.bis / d * g.width;
      canvas.drawLine(Offset(a, y), Offset(e, y), Paint()
        ..color = farbe.withValues(alpha: 0.75)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round);
      final t = TextPainter(text: TextSpan(text: '${i + 1}', style: schrift), textDirection: TextDirection.ltr)..layout();
      canvas.drawCircle(Offset(a, y), 8, Paint()..color = Color.lerp(farbe, Colors.black, 0.2)!);
      t
        ..paint(canvas, Offset(a - t.width / 2, y - t.height / 2))
        ..dispose();
    }
    if (marke case final m?) {
      final x = m / d * g.width;
      canvas
        ..drawLine(Offset(x, 0), Offset(x, oben), Paint()
          ..color = f.signal
          ..strokeWidth = 2.4)
        ..drawPath(Path()..addPolygon([Offset(x - 7, 0), Offset(x + 7, 0), Offset(x, 10)], true), Paint()..color = f.signal);
    }
    canvas.drawLine(Offset(x0, -3), Offset(x0, oben + 3), Paint()
      ..color = Colors.white
      ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_StreifenMaler alt) => alt.geraet != geraet || alt.marke != marke || alt.farben != farben || alt.wellen != wellen || alt.f != f;
}
