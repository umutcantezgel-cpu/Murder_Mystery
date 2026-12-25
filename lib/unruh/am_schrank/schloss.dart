import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../bild/holz.dart';
import '../bild/kleinteile.dart';
import '../werk.dart';
import '../werke/hebel.dart';
import '../werke/rohrpost.dart';
import 'teile.dart';

/// Ein Schlüsselloch, und daneben das Rohr, aus dem der Schlüssel kommt.
class Schlossbild extends Werkbild<Rohrpostfach> {
  const Schlossbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Schlossbild> createState() => _SchlossbildState();
}

class _SchlossbildState extends State<Schlossbild> {
  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), da = f.fertig ? f.schloss : null, stil = MSchrift.von(context).text;
    return LayoutBuilder(
      builder: (context, box) {
        final h = math.min(box.maxHeight - 34, 400.0), b = math.min(box.maxWidth, h * 1.05);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: b,
                height: h,
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Semantics(
                        label: l.unruh_schloss(widget.vorrat.wort('griff', f.schloss.griff), '${f.schloss.bart[0]}', '${f.schloss.bart[1]}', '${f.schloss.bart[2]}'),
                        child: SizedBox.expand(child: AlsBild(rand: 3, child: CustomPaint(painter: _Schloss(f.schloss)))),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey((f.klemmt, f.fertig, widget.letzte?.nr)),
                        tween: Tween(begin: widget.letzte == null || MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
                        duration: const Duration(milliseconds: 520),
                        curve: Curves.bounceOut,
                        builder: (context, t, _) => CustomPaint(size: Size.infinite, painter: _Rohr(da, t)),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 34, child: Center(child: Text(f.fertig ? '' : (f.klemmt == null ? l.unruh_rohr_leer : l.unruh_rohr_falsch), style: stil.copyWith(fontSize: 17, height: 1.2)))),
            ],
          ),
        );
      },
    );
  }
}

class _Schloss extends CustomPainter {
  const _Schloss(this.s);
  final Schluessel s;

  @override
  void paint(Canvas c, Size g) {
    final r = Offset.zero & g;
    maleMessingschild(c, r, radius: 18, schrauben: false);
    for (final e in [r.topLeft + const Offset(16, 16), r.topRight + const Offset(-16, 16), r.bottomLeft + const Offset(16, -16), r.bottomRight + const Offset(-16, -16)]) {
      maleSchraube(c, e, 5.5);
    }
    final zeichen = math.min(g.width * 0.42, g.height * 0.27), o = Offset(g.width * 0.5, g.height * 0.1 + zeichen / 2 + 6);
    final loch = Paint()..color = const Color(0xFF150C06), rand = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF5E4210);
    final bart = Rect.fromLTRB(g.width * 0.3, g.height * 0.46, g.width * 0.76, g.height * 0.92);
    for (final p in [grifform(s.griff, o, zeichen), bartform(s.bart, bart)]) {
      c
        ..drawPath(p.shift(const Offset(1.5, 2)), Paint()..color = const Color(0x66FFF0C0))
        ..drawPath(p, loch)
        ..drawPath(p, rand);
    }
  }

  @override
  bool shouldRepaint(_Schloss alt) => alt.s != s;
}

class _Rohr extends CustomPainter {
  const _Rohr(this.schluessel, this.t);
  final Schluessel? schluessel;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromCenter(center: Offset(s.width / 2, s.height * 0.46), width: math.min(s.width, 84), height: s.height * 0.9);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(20)), Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, const [Color(0x88DDF2FF), Color(0x22DDF2FF), Color(0x55DDF2FF)], const [0, 0.35, 1]));
    if (schluessel case final k?) {
      final h = r.height * 0.52;
      c
        ..save()
        ..clipRect(r);
      maleSchluessel(c, Rect.fromLTWH(r.left + 8, r.top - h + (r.height - h * 0.08) * t, r.width - 16, h), k);
      c.restore();
    }
    for (final y in [r.top, r.bottom - 16]) {
      maleMessingschild(c, Rect.fromLTWH(r.left - 5, y, r.width + 10, 16), radius: 5);
    }
    c.drawLine(Offset(r.left + 13, r.top + 26), Offset(r.left + 13, r.bottom - 26), Paint()..color = const Color(0x77FFFFFF)..strokeWidth = 4..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_Rohr alt) => alt.t != t || alt.schluessel != schluessel;
}

/// Drei Lampen, darunter drei Hebel. Einer davon ist richtig, und nur zugleich mit dem drüben.
class Hebelbild extends Werkbild<Hebelfach> {
  const Hebelbild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Hebelbild> createState() => _HebelbildState();
}

class _HebelbildState extends State<Hebelbild> {
  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), stil = MSchrift.von(context).text, gezogen = f.gezogen(Seite.schrank) || f.fertig;
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(box.maxWidth, 440.0), h = math.min(box.maxHeight - 52, 380.0);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: b,
                height: h,
                child: Row(
                  children: [
                    for (var i = 0; i < Hebelbuch.hebel; i++)
                      Expanded(
                        child: Column(
                          children: [
                            Semantics(
                              label: f.leuchtet(i) ? l.unruh_lampe_an(i + 1) : l.unruh_lampe_aus(i + 1),
                              child: SizedBox(height: h * 0.24, width: double.infinity, child: AlsBild(rand: 20, child: CustomPaint(painter: Kleinbild((c, s) => maleLampe(c, s.center(Offset.zero), math.min(17, s.height * 0.26), const Color(0xFFFFC64A), an: f.leuchtet(i)), f.leuchtet(i))))),
                            ),
                            Expanded(
                              child: Hebelgriff(
                                key: ValueKey('hebel-$i'),
                                name: l.unruh_hebel(i + 1),
                                unten: gezogen && i == f.richtiger,
                                onTap: gezogen ? null : () => widget.onTu([i, 0]),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 52, child: Center(child: Text(hebeltext(l, f, Seite.schrank), textAlign: TextAlign.center, style: stil.copyWith(fontSize: 17, height: 1.2)))),
            ],
          ),
        );
      },
    );
  }
}

/// Wie es mit den beiden Hebeln steht, von dieser Seite aus.
String hebeltext(L l, Hebelfach f, Seite ich) {
  final andere = ich == Seite.schrank ? Seite.buch : Seite.schrank;
  if (f.fertig) return l.unruh_hebel_zugleich;
  if (f.gezogen(ich)) return l.unruh_hebel_wartet;
  if (f.gezogen(andere)) return l.unruh_hebel_drueben;
  if (f.daneben case final ms?) return l.unruh_hebel_daneben((ms / 1000).toStringAsFixed(1).replaceAll('.', l.localeName.startsWith('de') ? ',' : '.'));
  return '';
}

/// Ein Hebel mit rotem Knauf in seinem Schlitz. Er geht mit einem Tipp oder mit einem Zug nach unten.
class Hebelgriff extends StatefulWidget {
  const Hebelgriff({super.key, required this.name, required this.unten, required this.onTap});
  final String name;
  final bool unten;
  final VoidCallback? onTap;

  @override
  State<Hebelgriff> createState() => _HebelgriffState();
}

class _HebelgriffState extends State<Hebelgriff> {
  static const _genug = 60.0;
  double _weg = 0;

  void _zieh(double dy) {
    if (widget.onTap == null || widget.unten) return;
    final vorher = _weg;
    setState(() => _weg = (_weg + dy).clamp(0, _genug));
    if (vorher < _genug && _weg >= _genug) widget.onTap!();
  }

  void _los() {
    if (mounted) setState(() => _weg = 0);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.name,
    excludeSemantics: true,
    onTap: widget.onTap,
    child: GestureDetector(
      onVerticalDragUpdate: (d) => _zieh(d.delta.dy),
      onVerticalDragEnd: (_) => _los(),
      onVerticalDragCancel: _los,
      child: MTipp(
        onTap: widget.onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: widget.unten ? 1 : _weg / _genug),
          duration: Duration(milliseconds: _weg > 0 || MediaQuery.disableAnimationsOf(context) ? 0 : 160),
          curve: Curves.easeIn,
          builder: (context, t, _) => CustomPaint(size: Size.infinite, painter: _Griff(t)),
        ),
      ),
    ),
  );
}

class _Griff extends CustomPainter {
  const _Griff(this.t);
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), h = math.min(s.height * 0.94, 300.0), b = math.min(s.width * 0.6, 86.0), platte = Rect.fromCenter(center: o, width: b, height: h);
    maleMessingschild(c, platte, radius: 12, schrauben: false);
    for (final y in [platte.top + 12, platte.bottom - 12]) {
      maleSchraube(c, Offset(o.dx, y), 4.5);
    }
    final schlitz = Rect.fromCenter(center: o, width: b * 0.2, height: h * 0.74);
    c.drawRRect(RRect.fromRectAndRadius(schlitz, Radius.circular(b * 0.1)), Paint()..color = const Color(0xFF170D06));
    final y = ui.lerpDouble(schlitz.top + b * 0.1, schlitz.bottom - b * 0.1, t)!, k = Offset(o.dx, y), r = b * 0.34;
    c
      ..drawLine(o, k, Paint()..color = const Color(0xFF9C9A94)..strokeWidth = b * 0.16..strokeCap = StrokeCap.round)
      ..drawLine(o - Offset(b * 0.03, 0), k - Offset(b * 0.03, 0), Paint()..color = const Color(0xFFE8E5DC)..strokeWidth = b * 0.04..strokeCap = StrokeCap.round)
      ..drawCircle(k + Offset(b * 0.05, b * 0.08), r, Paint()..color = const Color(0x77000000))
      ..drawCircle(k, r, Paint()..shader = ui.Gradient.radial(k - Offset(r * 0.35, r * 0.4), r * 1.4, const [Color(0xFFFF9C86), Color(0xFFC8382E), Color(0xFF5E110D)], const [0, 0.45, 1]));
  }

  @override
  bool shouldRepaint(_Griff alt) => alt.t != t;
}
