import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'spielwerk.dart';
import 'vorstellung.dart';

const _hell = Color(0xFFF7E9CF), _gruen = Color(0xFF7FB07A), _rot = Color(0xFFE0533F), _messing = Color(0xFFDFAE4C), _eisen = Color(0xFF3C3A3D);

/// Die Kurbel zum Selberdrehen: Ein Finger führt den Griff im Kreis, ein Lichtpunkt läuft im richtigen Tempo voraus.
class Kurbelrad extends StatelessWidget {
  const Kurbelrad({super.key, required this.v, required this.uhr, required this.tasten});
  final Vorstellung v;

  /// Meldet jedes Bild.
  final Listenable uhr;

  /// Sagt, dass es auch mit den Pfeiltasten geht.
  final bool tasten;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), k = v.kurbel!;
    return LayoutBuilder(
      builder: (context, box) {
        int? finger;
        final r = math.min(box.maxWidth * 0.5 - 6, box.maxHeight * 0.36), mitte = Offset(box.maxWidth / 2, box.maxHeight * 0.46);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => finger ??= e.pointer,
          onPointerMove: (e) {
            if (e.pointer != finger) return;
            final jetzt = e.localPosition - mitte, vorher = jetzt - e.localDelta;
            // Mitten auf der Nabe hat ein Finger keine Richtung.
            if (jetzt.distance < r * 0.16 || vorher.distance < r * 0.16) return;
            var um = jetzt.direction - vorher.direction;
            if (um > math.pi) um -= 2 * math.pi;
            if (um < -math.pi) um += 2 * math.pi;
            v.drehe(um / (2 * math.pi));
          },
          onPointerUp: (e) => _los(k, e.pointer == finger, () => finger = null),
          onPointerCancel: (e) => _los(k, e.pointer == finger, () => finger = null),
          child: Semantics(
            label: l.kino_kurbel,
            child: Stack(
              children: [
                Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Radmaler(v, uhr, mitte, r)))),
                Positioned(
                  left: 4,
                  right: 4,
                  top: math.min(box.maxHeight - 58, mitte.dy + r + 12),
                  bottom: 2,
                  child: IgnorePointer(
                    child: ListenableBuilder(
                      listenable: uhr,
                      builder: (context, _) => _Zuruf(
                        text: switch (v.werk) {
                          null => l.kino_kurbel,
                          final w when w.klemme != null => l.kino_kurbel_klemmt,
                          final w when w.kurbel!.fahrt.abs() < 0.12 => l.kino_kurbel_los,
                          final w when w.fahrt < 0.86 => l.kino_kurbel_schneller,
                          final w when w.fahrt > 1.17 => l.kino_kurbel_ruhiger,
                          _ => l.kino_kurbel_gut,
                        },
                        unten: tasten ? l.kino_kurbel_tasten : null,
                        rot: v.werk?.klemme != null,
                        stil: s.ueberschrift,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _los(Kurbel k, bool meiner, VoidCallback weg) {
    if (!meiner) return;
    weg();
    k.lassLos();
  }
}

/// Ein Wort unter der Kurbel. Wird bei jedem Bild gefragt und nur neu gebaut, wenn es wechselt.
class _Zuruf extends StatelessWidget {
  const _Zuruf({required this.text, required this.unten, required this.rot, required this.stil});
  final String text;
  final String? unten;
  final bool rot;
  final TextStyle stil;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center, style: stil.copyWith(fontSize: 24, height: 1.1, color: rot ? _rot : _hell)),
            if (unten case final u?) Padding(padding: const EdgeInsets.only(top: 4), child: Text(u, style: MSchrift.von(context).leise.copyWith(fontSize: 15, height: 1.1, color: const Color(0xFFDCC9A6)))),
          ],
        ),
      );
}

class _Radmaler extends CustomPainter {
  _Radmaler(this.v, Listenable uhr, this.mitte, this.r) : super(repaint: uhr);
  final Vorstellung v;
  final Offset mitte;
  final double r;

  static final Paint _p = Paint()..isAntiAlias = true;
  static Paint _voll(Color c) => _p
    ..style = PaintingStyle.fill
    ..color = c;
  static Paint _strich(Color c, double w, [StrokeCap k = StrokeCap.round]) => _p
    ..style = PaintingStyle.stroke
    ..strokeCap = k
    ..strokeWidth = w
    ..color = c;

  Offset _auf(double umdrehung, double weit) {
    final a = umdrehung * 2 * math.pi - math.pi / 2;
    return mitte + Offset(math.cos(a), math.sin(a)) * weit;
  }

  @override
  void paint(Canvas c, Size g) {
    final w = v.werk, k = v.kurbel!, klemmt = w?.klemme, bahn = r * 0.78;
    final steht = k.fahrt.abs() < 0.12, f = w?.fahrt ?? 1, gut = !steht && f > 0.86 && f < 1.17;
    // Das Gehäuse des Projektors, in dem die Achse steckt.
    c.drawCircle(mitte, r, _voll(const Color(0xFF1E1012)));
    c.drawCircle(mitte, r - 1.5, _strich(const Color(0xFF6A4A2A), 3));
    // Die Bahn des Griffs.
    c.drawCircle(mitte, bahn, _strich(klemmt != null ? _rot.withValues(alpha: 0.3) : gut ? _gruen.withValues(alpha: 0.55) : _hell.withValues(alpha: 0.16), r * 0.2));
    if (klemmt != null) {
      // Zurück, gegen den Uhrzeiger: Der Bogen füllt sich, je mehr sich löst.
      final feld = Rect.fromCircle(center: mitte, radius: bahn), a = k.winkel * 2 * math.pi - math.pi / 2;
      c.drawArc(feld, a, 2 * math.pi * 0.6 * klemmt, false, _strich(_messing, r * 0.2, StrokeCap.butt));
      _pfeil(c, -1, _rot, 1);
    } else {
      if (steht) _pfeil(c, 1, _hell, 0.75);
      // So schnell soll es gehen.
      final p = _auf(k.vorbild, bahn);
      c.drawCircle(p, r * 0.13, _voll(_messing.withValues(alpha: 0.35)));
      c.drawCircle(p, r * 0.075, _voll(const Color(0xFFFFE9B0)));
    }
    // Arm, Nabe und Holzgriff.
    final wackel = klemmt != null ? math.sin(v.zeit * 38) * 0.004 : 0.0, griff = _auf(k.winkel + wackel, bahn), hinten = _auf(k.winkel + 0.5 + wackel, r * 0.24);
    c.drawLine(hinten, griff, _strich(const Color(0xFF17161A), r * 0.17));
    c.drawLine(hinten, griff, _strich(_eisen, r * 0.12));
    c.drawLine(Offset.lerp(hinten, griff, 0.1)!, Offset.lerp(hinten, griff, 0.86)!, _strich(const Color(0xFF6E6B70), r * 0.03));
    c.drawCircle(mitte, r * 0.17, _voll(const Color(0xFF17161A)));
    c.drawCircle(mitte, r * 0.13, _voll(_messing));
    c.drawCircle(mitte, r * 0.05, _voll(const Color(0xFF7A5414)));
    c.drawCircle(griff + Offset(0, r * 0.03), r * 0.165, _voll(const Color(0x66000000)));
    c.drawCircle(griff, r * 0.155, _voll(const Color(0xFF7C3B1C)));
    c.drawCircle(griff - Offset(r * 0.03, r * 0.035), r * 0.09, _voll(const Color(0xFFB8652F)));
  }

  /// Ein gebogener Pfeil in der Mitte: [wohin] 1 vorwärts, -1 zurück.
  void _pfeil(Canvas c, int wohin, Color f, double deckt) {
    final a = 0.65 + 0.35 * math.sin(v.zeit * 6), farbe = f.withValues(alpha: deckt * a), weit = r * 0.48, feld = Rect.fromCircle(center: mitte, radius: weit);
    final von = wohin > 0 ? -math.pi * 0.85 : -math.pi * 0.15, lang = wohin * math.pi * 1.25;
    c.drawArc(feld, von, lang, false, _strich(farbe, r * 0.07, StrokeCap.butt));
    final e = von + lang, m = mitte + Offset(math.cos(e), math.sin(e)) * weit, vor = Offset(-math.sin(e), math.cos(e)) * wohin.toDouble(), quer = Offset(math.cos(e), math.sin(e));
    c.drawPath(
        Path()
          ..moveTo((m + vor * r * 0.19).dx, (m + vor * r * 0.19).dy)
          ..lineTo((m + quer * r * 0.13).dx, (m + quer * r * 0.13).dy)
          ..lineTo((m - quer * r * 0.13).dx, (m - quer * r * 0.13).dy)
          ..close(),
        _voll(farbe));
  }

  @override
  bool shouldRepaint(_Radmaler alt) => alt.v != v || alt.mitte != mitte || alt.r != r;
}
