import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import 'spiel.dart';
import 'stand.dart';

/// Das gemeinsame Blatt. Mit [onStrich] nimmt es genau einen Strich entgegen: Wer absetzt oder keine Tinte mehr hat, ist fertig.
class Zeichenblatt extends StatefulWidget {
  const Zeichenblatt({super.key, required this.striche, required this.farben, required this.breite, this.stift, this.onStrich, this.onZug, this.fremd, this.hervor});

  final List<Strich> striche;

  /// Je Platz am Tisch der Stift.
  final List<Color> farben;
  final double breite;

  /// Wer jetzt zeichnet. Ohne [onStrich] ist das Blatt nur zum Ansehen.
  final Color? stift;
  final ValueChanged<List<Offset>>? onStrich;

  /// Der Strich, während er entsteht.
  final ValueChanged<List<Offset>>? onZug;

  /// Der Strich, den gerade jemand an einem anderen Gerät zieht, in der Farbe von [stift].
  final ValueListenable<List<Offset>>? fremd;

  /// Nur die Striche dieser Person kräftig, alle anderen blass.
  final int? hervor;

  static double hoeheVon(double breite) => breite * Skizze.hoch;

  @override
  State<Zeichenblatt> createState() => _ZeichenblattState();
}

class _ZeichenblattState extends State<Zeichenblatt> {
  final _punkte = ValueNotifier<List<Offset>>(const []);
  int? _finger;
  double _laenge = 0;

  @override
  void didUpdateWidget(Zeichenblatt alt) {
    super.didUpdateWidget(alt);
    if (alt.striche.length != widget.striche.length) _punkte.value = const [];
  }

  @override
  void dispose() {
    _punkte.dispose();
    super.dispose();
  }

  Offset _auf(Offset p) => Offset((p.dx / widget.breite).clamp(0.0, 1.0), (p.dy / widget.breite).clamp(0.0, Skizze.hoch));

  void _setzeAn(PointerDownEvent e) {
    if (widget.onStrich == null || _finger != null) return;
    _finger = e.pointer;
    _laenge = 0;
    _punkte.value = [_auf(e.localPosition)];
    Klang.instanz.spiele('stift', laut: 0.45, varianten: 4, spuerbar: false);
  }

  void _zieh(PointerMoveEvent e) {
    if (e.pointer != _finger) return;
    final p = _auf(e.localPosition), d = (p - _punkte.value.last).distance;
    if (d < 0.004) return;
    _laenge += d;
    _punkte.value = [..._punkte.value, p];
    widget.onZug?.call(_punkte.value);
    if (_laenge >= Skizze.tinte) _setzeAb(e.pointer);
  }

  void _setzeAb(int finger) {
    if (finger != _finger) return;
    _finger = null;
    widget.onStrich?.call(glaette(_punkte.value));
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.breite, h = Zeichenblatt.hoeheVon(b), stift = widget.stift;
    return Semantics(
      image: true,
      label: L.of(context).alibi_blatt(widget.striche.length),
      child: SizedBox(
        width: b,
        height: h,
        child: MouseRegion(
          cursor: widget.onStrich == null ? MouseCursor.defer : SystemMouseCursors.precise,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _setzeAn,
            onPointerMove: _zieh,
            onPointerUp: (e) => _setzeAb(e.pointer),
            onPointerCancel: (e) => _setzeAb(e.pointer),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: CustomPaint(painter: Blattmaler(widget.striche, widget.farben, hervor: widget.hervor))),
                if (stift != null && widget.onStrich != null) RepaintBoundary(child: CustomPaint(painter: _Zugmaler(_punkte, stift))),
                if (widget.fremd case final f? when stift != null) RepaintBoundary(child: CustomPaint(painter: _Zugmaler(f, stift, tinte: false))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Malt einen Strich wie mit einem weichen Buntstift, [dick] mal so dick wie sonst. Ohne [weich] bleibt der helle Rand weg.
void maleStrich(Canvas canvas, List<Offset> punkte, Color farbe, double breite, {double deckt = 1, double dick = 1, bool weich = true}) {
  dick *= breite * 0.0125;
  if (punkte.isEmpty) return;
  if (punkte.length == 1 || (punkte.length == 2 && punkte[0] == punkte[1])) {
    canvas.drawCircle(punkte.first * breite, dick * (weich ? 0.9 : 0.5), Paint()..color = farbe.withValues(alpha: deckt));
    return;
  }
  final p = Path()..moveTo(punkte.first.dx * breite, punkte.first.dy * breite);
  for (var i = 1; i < punkte.length - 1; i++) {
    final m = (punkte[i] + punkte[i + 1]) / 2 * breite;
    p.quadraticBezierTo(punkte[i].dx * breite, punkte[i].dy * breite, m.dx, m.dy);
  }
  p.lineTo(punkte.last.dx * breite, punkte.last.dy * breite);
  final stift = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  if (weich) canvas.drawPath(p, stift..strokeWidth = dick * 1.5..color = farbe.withValues(alpha: 0.28 * deckt));
  canvas.drawPath(p, stift..strokeWidth = dick * 0.92..color = farbe.withValues(alpha: 0.94 * deckt));
}

/// Papier mit Klebestreifen und allen fertigen Strichen.
class Blattmaler extends CustomPainter {
  Blattmaler(this.striche, this.farben, {this.hervor, this.streifen = true}) : _zahl = striche.length;
  final List<Strich> striche;
  final List<Color> farben;
  final int? hervor;
  final bool streifen;

  /// Die Liste wächst, während das Spiel läuft; verglichen wird darum ihre Länge beim Malen.
  final int _zahl;

  @override
  void paint(Canvas canvas, Size size) {
    final b = size.width, blatt = Offset.zero & size;
    canvas
      ..drawRect(blatt.shift(const Offset(0, 3)), Paint()..color = const Color(0x59000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
      ..drawRect(blatt, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFBF6EA), Color(0xFFF0E7D2)]).createShader(blatt));
    final karo = Paint()..color = const Color(0x12305A78)..strokeWidth = 1;
    for (var i = 1; i < 20; i++) {
      canvas.drawLine(Offset(b * i / 20, 0), Offset(b * i / 20, size.height), karo);
    }
    for (var y = b / 20; y < size.height; y += b / 20) {
      canvas.drawLine(Offset(0, y), Offset(b, y), karo);
    }
    if (streifen) {
      final band = Paint()..color = const Color(0xB8E9D79A);
      for (final (x, w) in [(0.16, -0.12), (0.84, 0.1)]) {
        canvas
          ..save()
          ..translate(b * x, 1)
          ..rotate(w)
          ..drawRect(Rect.fromCenter(center: Offset.zero, width: b * 0.17, height: b * 0.05), band)
          ..restore();
      }
    }
    for (final s in striche) {
      maleStrich(canvas, s.punkte, farben[s.wer], b, deckt: hervor == null || hervor == s.wer ? 1 : 0.22);
    }
  }

  @override
  bool shouldRepaint(Blattmaler alt) => alt._zahl != _zahl || alt.hervor != hervor || !identical(alt.striche, striche);
}

/// Der Strich, der gerade entsteht, und, wer selbst zeichnet, am Rand die Tinte, die noch übrig ist.
class _Zugmaler extends CustomPainter {
  _Zugmaler(this.punkte, this.farbe, {this.tinte = true}) : super(repaint: punkte);
  final ValueListenable<List<Offset>> punkte;
  final Color farbe;
  final bool tinte;

  @override
  void paint(Canvas canvas, Size size) {
    final p = punkte.value, rest = (1 - Skizze.laenge(p) / Skizze.tinte).clamp(0.0, 1.0), h = size.height * 0.5;
    maleStrich(canvas, p, farbe, size.width);
    if (!tinte) return;
    final rohr = RRect.fromRectAndRadius(Rect.fromLTWH(size.width - 12, size.height - h - 10, 5, h), const Radius.circular(3));
    canvas
      ..drawRRect(rohr, Paint()..color = const Color(0x24000000))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rohr.left, rohr.bottom - h * rest, 5, h * rest), const Radius.circular(3)), Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(_Zugmaler alt) => alt.farbe != farbe || alt.punkte != punkte;
}
