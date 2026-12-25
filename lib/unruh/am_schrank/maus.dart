import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../ui/als_bild.dart';
import '../bild/holz.dart';
import '../werk.dart';
import '../werke/maus.dart';
import 'teile.dart';

/// Das Feld mit der Maus. Wände sieht man hier keine.
class Mausebild extends Werkbild<Mausefach> {
  const Mausebild({super.key, required super.fach, required super.vorrat, required super.papagei, required super.rest, required super.letzte, required super.onTu});
  @override
  State<Mausebild> createState() => _MausebildState();
}

class _MausebildState extends State<Mausebild> {
  /// Schritte, die noch unterwegs sind: Die Maus läuft hier schon weiter, bevor die Runde antwortet.
  final List<int> _voraus = [];
  int? _gesehen;
  int _blick = 1;

  /// Geht ein Schritt unterwegs verloren, steht die Maus wieder, wo sie wirklich ist.
  Timer? _frist;

  @override
  void initState() {
    super.initState();
    _gesehen = widget.letzte?.nr;
  }

  @override
  void dispose() {
    _frist?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(Mausebild alt) {
    super.didUpdateWidget(alt);
    if (alt.fach != widget.fach) _voraus.clear();
    if (widget.letzte case final t? when t.nr != _gesehen) {
      _voraus.removeRange(0, math.min(_voraus.length, t.nr - (_gesehen ?? t.nr - 1)));
      _gesehen = t.nr;
      // Nach einer Wand stimmt nichts mehr, was danach noch geplant war.
      if (t.antwort == Antwort.falsch) _voraus.clear();
    }
  }

  /// Wo sie nach allen Schritten steht, und ob einer davon gegen eine Wand ging.
  ({int feld, bool wand}) get _ziel {
    var feld = widget.fach.maus;
    for (final w in _voraus) {
      if (!widget.fach.gang.frei(feld, w)) return (feld: feld, wand: true);
      feld = Labyrinth.nachbar(feld, w)!;
    }
    return (feld: feld, wand: false);
  }

  int get _wo => _ziel.feld;

  void _lauf(int w) {
    final f = widget.fach, wo = _wo;
    if (f.fertig || wo == f.kaese || Labyrinth.nachbar(wo, w) == null) return;
    // Nach einem Stoß gegen die Wand geht es erst weiter, wenn er angekommen ist.
    if (_ziel.wand) return;
    Klang.instanz.spiele('gang_pfote', laut: 0.6);
    setState(() {
      _voraus.add(w);
      if (w.isOdd) _blick = w;
    });
    _frist?.cancel();
    _frist = Timer(const Duration(seconds: 4), () => setState(_voraus.clear));
    widget.onTu([w]);
  }

  /// Auf das Feld daneben getippt, oder ein Stück gewischt.
  void _tipp(Offset p, double feld) {
    final x = (p.dx / feld).floor(), y = (p.dy / feld).floor(), wo = _wo, dx = x - wo % Labyrinth.groesse, dy = y - wo ~/ Labyrinth.groesse;
    if (dx == 0 && dy == 0) return;
    _lauf(dx.abs() > dy.abs() ? (dx > 0 ? 1 : 3) : (dy > 0 ? 2 : 0));
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fach, l = L.of(context), wo = _wo, woher = [l.unruh_hoch, l.unruh_rechts, l.unruh_runter, l.unruh_links];
    return LayoutBuilder(
      builder: (context, box) {
        const pfeil = 54.0;
        // Hochkant liegen die Pfeile unter dem Feld, dann ist es so breit wie möglich.
        final hoch = box.maxHeight > box.maxWidth + pfeil;
        final b = math.min(hoch ? math.min(box.maxWidth, 420.0) : math.min(box.maxWidth - 2 * pfeil, 420.0), box.maxHeight - (hoch ? 1.3 : 2) * pfeil), feld = b / Labyrinth.groesse;
        Widget knopf(int w, IconData bild) => SizedBox(
          width: hoch ? b / 4 : (w.isOdd ? pfeil : 110),
          height: hoch ? pfeil : (w.isOdd ? 110 : pfeil),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: CustomPaint(
              painter: Knopfgrund(unten: f.fertig),
              child: IconButton(key: ValueKey('maus-$w'), tooltip: woher[w], padding: EdgeInsets.zero, onPressed: f.fertig ? null : () => _lauf(w), icon: Icon(bild, size: 36, color: Holz.dunkel)),
            ),
          ),
        );
        final brett = Semantics(
                    label: l.unruh_maus_feld(_ort(l, f.gang.naegel[0]), _ort(l, f.gang.naegel[1]), _ort(l, wo), _ort(l, f.kaese)),
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: const ValueKey('maus-feld'),
                      onTapUp: (d) => _tipp(d.localPosition, feld),
                      onPanEnd: (d) {
                        final v = d.velocity.pixelsPerSecond;
                        if (v.distance > 80) _lauf(v.dx.abs() > v.dy.abs() ? (v.dx > 0 ? 1 : 3) : (v.dy > 0 ? 2 : 0));
                      },
                      child: SizedBox.square(
                        dimension: b,
                        child: Stack(
                          children: [
                            Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Feld(f.gang.naegel, f.kaese, f.fertig)))),
                            AnimatedPositioned(
                              duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 130),
                              left: wo % Labyrinth.groesse * feld,
                              top: wo ~/ Labyrinth.groesse * feld,
                              width: feld,
                              height: feld,
                              child: CustomPaint(painter: Kleinbild((c, s) => maleMaus(c, Offset.zero & s, links: _blick == 3), _blick)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
        const zeichen = [Icons.keyboard_arrow_up_rounded, Icons.keyboard_arrow_right_rounded, Icons.keyboard_arrow_down_rounded, Icons.keyboard_arrow_left_rounded];
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: hoch
                ? [
                    brett,
                    const SizedBox(height: pfeil * 0.2),
                    Row(mainAxisSize: MainAxisSize.min, children: [for (final w in const [3, 0, 2, 1]) knopf(w, zeichen[w])]),
                  ]
                : [
                    knopf(0, zeichen[0]),
                    Row(mainAxisSize: MainAxisSize.min, children: [knopf(3, zeichen[3]), brett, knopf(1, zeichen[1])]),
                    knopf(2, zeichen[2]),
                  ],
          ),
        );
      },
    );
  }

  String _ort(L l, int feld) => l.unruh_feld(feld ~/ Labyrinth.groesse + 1, feld % Labyrinth.groesse + 1);
}

void maleMaus(Canvas c, Rect r, {bool links = false}) {
  final s = r.width;
  c
    ..save()
    ..translate(r.center.dx, r.center.dy);
  if (links) c.scale(-1, 1);
  c.translate(-s / 2, -s / 2);
  final grau = Paint()..color = const Color(0xFFD8D2CC), dunkel = Paint()..color = const Color(0xFF3A2E2A), rosa = Paint()..color = const Color(0xFFE79C9C);
  c
    ..drawPath(
      Path()
        ..moveTo(s * 0.2, s * 0.66)
        ..quadraticBezierTo(s * 0.0, s * 0.62, s * 0.06, s * 0.36),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.05
        ..strokeCap = StrokeCap.round
        ..color = rosa.color,
    )
    ..drawOval(Rect.fromLTWH(s * 0.14, s * 0.36, s * 0.52, s * 0.42), grau)
    ..drawOval(Rect.fromLTWH(s * 0.5, s * 0.42, s * 0.4, s * 0.28), grau)
    ..drawCircle(Offset(s * 0.56, s * 0.36), s * 0.12, grau)
    ..drawCircle(Offset(s * 0.56, s * 0.36), s * 0.07, rosa)
    ..drawCircle(Offset(s * 0.7, s * 0.52), s * 0.035, dunkel)
    ..drawCircle(Offset(s * 0.9, s * 0.57), s * 0.035, rosa)
    ..restore();
}

void maleKaese(Canvas c, Rect r) {
  final s = r.width, p = Path()
    ..moveTo(r.left + s * 0.1, r.top + s * 0.62)
    ..lineTo(r.left + s * 0.72, r.top + s * 0.22)
    ..quadraticBezierTo(r.left + s * 0.94, r.top + s * 0.4, r.left + s * 0.9, r.top + s * 0.62)
    ..close();
  c
    ..drawPath(p, Paint()..color = const Color(0xFFF6CF5B))
    ..drawRect(Rect.fromLTRB(r.left + s * 0.1, r.top + s * 0.62, r.left + s * 0.9, r.top + s * 0.82), Paint()..color = const Color(0xFFE0A52E));
  for (final (x, y, g) in const [(0.32, 0.72, 0.055), (0.6, 0.7, 0.07), (0.66, 0.44, 0.06), (0.8, 0.74, 0.04)]) {
    c.drawCircle(r.topLeft + Offset(x * s, y * s), g * s, Paint()..color = const Color(0xFFB57C17));
  }
}

/// Ein Reißnagel, rot mit Glanz.
void maleNagel(Canvas c, Offset o, double r) => c
  ..drawCircle(o + Offset(r * 0.2, r * 0.35), r, Paint()..color = const Color(0x55000000))
  ..drawCircle(o, r, Paint()..color = const Color(0xFFC8382E))
  ..drawCircle(o - Offset(r * 0.3, r * 0.35), r * 0.3, Paint()..color = const Color(0xCCFFFFFF));

class _Feld extends CustomPainter {
  const _Feld(this.naegel, this.kaese, this.fertig);
  final List<int> naegel;
  final int kaese;
  final bool fertig;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, f = s.width / Labyrinth.groesse;
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), Paint()..color = const Color(0xFF22483F));
    Offset mitte(int feld) => Offset((feld % Labyrinth.groesse + 0.5) * f, (feld ~/ Labyrinth.groesse + 0.5) * f);
    for (var i = 0; i < Labyrinth.groesse * Labyrinth.groesse; i++) {
      c.drawCircle(mitte(i), f * 0.07, Paint()..color = const Color(0x99E7DCC2));
    }
    for (final n in naegel) {
      maleNagel(c, mitte(n) + Offset(f * 0.27, -f * 0.27), f * 0.15);
    }
    if (!fertig) maleKaese(c, Rect.fromCenter(center: mitte(kaese), width: f * 0.72, height: f * 0.72));
    maleKante(c, r, radius: 8, breite: 3, versenkt: true);
  }

  @override
  bool shouldRepaint(_Feld alt) => alt.kaese != kaese || alt.fertig != fertig;
}
