import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../alibi/teile.dart' show Tischseite;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../stil/stil.dart';
import 'beute.dart';
import 'halle.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Der letzte Handgriff der Geschichte: Um zwölf Uhr zwei kommt ein Zug, der noch nie gehalten hat. Diesmal gibt es
/// einen Hebel.
class ErsterHalt extends StatefulWidget {
  const ErsterHalt({super.key, required this.vorrat, required this.onFertig, required this.onZu});
  final Elsternvorrat vorrat;
  final VoidCallback onFertig, onZu;

  @override
  State<ErsterHalt> createState() => _ErsterHaltState();
}

enum _Lage { wartet, kommt, vorbei, bremst, steht }

class _ErsterHaltState extends State<ErsterHalt> with TickerProviderStateMixin {
  late final _zug = AnimationController(vsync: this, duration: const Duration(milliseconds: 9000));
  late final _bremse = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  double _hebel = 0;
  var _lage = _Lage.wartet;

  /// Wo der Zug war, als der Hebel fiel.
  double _von = 0;

  @override
  void initState() {
    super.initState();
    _zug.addStatusListener((s) {
      if (s != AnimationStatus.completed || _lage != _Lage.kommt) return;
      Klang.instanz.spiele('els_faehrt_weg', varianten: 2);
      setState(() => _lage = _Lage.vorbei);
    });
    _bremse.addStatusListener((s) {
      if (s != AnimationStatus.completed) return;
      Klang.instanz
        ..spiele('tisch_glocke', varianten: 2)
        ..spiele('bunt_applaus', varianten: 3, laut: 0.8, nach: const Duration(milliseconds: 700));
      setState(() => _lage = _Lage.steht);
    });
  }

  @override
  void dispose() {
    _zug.dispose();
    _bremse.dispose();
    super.dispose();
  }

  void _los() {
    Klang.instanz.spiele('els_pfiff', varianten: 2);
    setState(() {
      _lage = _Lage.kommt;
      _hebel = 0;
    });
    unawaited(_zug.forward(from: 0).orCancel.catchError((_) {}));
  }

  void _zieh(double wert) {
    if (_lage != _Lage.kommt) return;
    setState(() => _hebel = wert.clamp(0.0, 1.0));
    if (_hebel < 0.98) return;
    _von = _ort;
    _zug.stop();
    Klang.instanz
      ..spiele('tuer_eisen', varianten: 2)
      ..spiele('els_bremst', varianten: 2, nach: const Duration(milliseconds: 220));
    setState(() => _lage = _Lage.bremst);
    unawaited(_bremse.forward(from: 0).orCancel.catchError((_) {}));
  }

  /// Von null (ganz links hinter dem Hügel) über eins (am Bahnsteig) bis zwei (wieder weg).
  double get _ort => switch (_lage) {
    _Lage.wartet => 0,
    _Lage.kommt => _zug.value * 2,
    _Lage.vorbei => 2,
    // Er hält immer genau am Bahnsteig, auch wenn er dafür ein Stück zurücksetzen muss.
    _Lage.bremst => _von + (1 - _von) * Curves.easeOutCubic.transform(_bremse.value),
    _Lage.steht => 1,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), s = papierschrift(context);
    final (String zeile, bool chef) = switch (_lage) {
      _Lage.wartet => (l.els_halt_wartet, true),
      _Lage.kommt => (l.els_halt_kommt, true),
      _Lage.vorbei => (l.els_halt_vorbei, false),
      _Lage.bremst => (l.els_halt_bremst, true),
      _Lage.steht => (l.els_halt_steht, false),
    };
    return Tischseite(
      key: const ValueKey('els-halt'),
      titel: l.els_halt,
      onZu: widget.onZu,
      knoepfe: [
        if (_lage == _Lage.wartet || _lage == _Lage.vorbei) MKnopf(key: const ValueKey('els-halt-los'), text: _lage == _Lage.wartet ? l.els_halt_bereit : l.els_halt_morgen, gross: true, icon: Icons.schedule_rounded, onPressed: _los),
        // Für alle, die nicht ziehen können oder mögen.
        if (_lage == _Lage.kommt) MKnopf(key: const ValueKey('els-halt-hebel'), text: l.els_halt_hebel, gross: true, icon: Icons.south_rounded, onPressed: () => _zieh(1)),
        if (_lage == _Lage.steht) MKnopf(key: const ValueKey('els-halt-weiter'), text: l.els_halt_tuer, gross: true, icon: Icons.sensor_door_rounded, onPressed: widget.onFertig),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final h = breit ? math.min(460.0, box.maxWidth * 0.62) : 300.0, unten = h * 0.17;
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: h,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_zug, _bremse]),
                          builder: (context, _) => CustomPaint(painter: _Nirgend(ort: _ort, halt: _hebel, steht: _lage == _Lage.steht, minute: _lage == _Lage.wartet ? 0 : math.min(2, _ort * 2))),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: unten * 0.3,
                        child: Semantics(
                          slider: true,
                          label: l.els_halt_hebel,
                          value: '${(_hebel * 100).round()} %',
                          child: MTipp(
                            key: const ValueKey('els-hebel'),
                            onTap: _lage == _Lage.kommt ? () => _zieh(1) : null,
                            child: GestureDetector(
                              onVerticalDragUpdate: (d) => _zieh(_hebel + d.delta.dy / 110),
                              onVerticalDragEnd: (_) => _lage == _Lage.kommt ? setState(() => _hebel = 0) : null,
                              child: CustomPaint(size: Size(breit ? 104 : 84, breit ? 190 : 150), painter: _Hebel(_hebel)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Durchsage(
            zeilen: [(chef ? 'weichsel' : null, zeile)],
            nach: Duration(milliseconds: _lage == _Lage.steht ? 900 : 200),
            child: chef ? Weichselwort(zeile, stumm: true) : Blatt(child: Text(zeile, style: s)),
          ),
          if (_lage == _Lage.wartet) ...[
            const SizedBox(height: 14),
            // Alles, was die Städte dagelassen haben.
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [for (final x in widget.vorrat.staedte.values) Tooltip(message: '${x.beute.name} (${x.name})', child: Container(width: 48, height: 48, decoration: BoxDecoration(color: Bahn.blau, borderRadius: BorderRadius.circular(5)), child: Beutebild(x.beute.was, groesse: 48)))]),
          ],
        ],
      ),
    );
  }
}

class _Hebel extends CustomPainter {
  const _Hebel(this.weg);
  final double weg;

  @override
  void paint(Canvas c, Size s) {
    final m = s.width / 100, w = -0.75 + weg * 1.7;
    c
      ..save()
      ..scale(m)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(18, 118, 64, 60), const Radius.circular(8)), Paint()..color = const Color(0xFF2A3350))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 126, 52, 6), const Radius.circular(3)), Paint()..color = Bahn.gold)
      ..translate(50, 130)
      ..rotate(w)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -112, 12, 116), const Radius.circular(5)), Paint()..color = const Color(0xFF9AA0B4))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-9, -124, 18, 38), const Radius.circular(8)), Paint()..color = Bahn.rot)
      ..drawCircle(Offset.zero, 11, Paint()..color = Bahn.gold)
      ..restore();
  }

  @override
  bool shouldRepaint(_Hebel alt) => alt.weg != weg;
}

/// Obernirgend: ein Bahnhof aus lauter Einzelteilen, und alle stehen am Gleis.
class _Nirgend extends CustomPainter {
  const _Nirgend({required this.ort, required this.halt, required this.steht, required this.minute});
  final double ort, halt, minute;
  final bool steht;

  @override
  void paint(Canvas c, Size s) {
    final m = math.max(s.width / 1000, s.height / 560);
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate((s.width - 1000 * m) / 2, s.height - 560 * m)
      ..scale(m)
      ..drawRect(const Rect.fromLTWH(0, 0, 1000, 560), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 380), const [Color(0xFF7DB4D2), Color(0xFFF6EBCB)]));
    void f(Path p, Color farbe) => c.drawPath(p, Paint()..color = farbe);
    void k(double x, double y, double b, double h, Color farbe) => c.drawRect(Rect.fromLTWH(x, y, b, h), Paint()..color = farbe);
    c.drawCircle(const Offset(770, 90), 34, Paint()..color = const Color(0xFFFFE9A8));
    f(Path()..moveTo(0, 340)..quadraticBezierTo(160, 230, 340, 320)..quadraticBezierTo(560, 220, 760, 310)..quadraticBezierTo(900, 250, 1000, 300)..lineTo(1000, 420)..lineTo(0, 420)..close(), const Color(0xFF9DBB84));
    f(Path()..moveTo(0, 380)..quadraticBezierTo(300, 320, 560, 372)..quadraticBezierTo(800, 330, 1000, 366)..lineTo(1000, 460)..lineTo(0, 460)..close(), const Color(0xFF7FA362));
    // Ein paar Häuser und die Schule
    for (final (x, y, g) in const [(70.0, 330.0, 1.0), (150.0, 322.0, 0.8), (850.0, 318.0, 0.9)]) {
      k(x, y - 30 * g, 46 * g, 40 * g, const Color(0xFFF3EDDD));
      f(Path()..moveTo(x - 5, y - 30 * g)..lineTo(x + 23 * g, y - 56 * g)..lineTo(x + 46 * g + 5, y - 30 * g)..close(), const Color(0xFF9A4A34));
      k(x + 10 * g, y - 20 * g, 9 * g, 12 * g, const Color(0xFF6A7F8C));
      k(x + 27 * g, y - 20 * g, 9 * g, 12 * g, const Color(0xFF6A7F8C));
    }
    // Das Bahnhofshaus mit blauen Kacheln, Uhr und Glocke
    k(330, 214, 300, 176, const Color(0xFFF2D9A4));
    f(Path()..moveTo(312, 216)..lineTo(372, 158)..lineTo(588, 158)..lineTo(648, 216)..close(), const Color(0xFF9A4A34));
    for (var i = 0; i < 15; i++) {
      k(330 + i * 20.0, 356, 19, 34, i.isEven ? const Color(0xFF2F5FA8) : const Color(0xFFF5F2EA));
    }
    for (final x in const [352.0, 556.0]) {
      k(x, 262, 50, 70, const Color(0xFF7A4528));
      k(x + 5, 267, 40, 60, const Color(0xFFFFE9AE));
    }
    k(452, 268, 56, 122, const Color(0xFF7A4528));
    k(459, 276, 42, 114, const Color(0xFF9C5A2E));
    c
      ..save()
      ..translate(440, 166)
      ..scale(0.8);
    // Zwölf Uhr und ein bisschen
    c
      ..drawCircle(const Offset(50, 20), 38, Paint()..color = const Color(0xFF1A1D2B))
      ..drawCircle(const Offset(50, 20), 33, Paint()..color = const Color(0xFFFCFAF3))
      ..drawLine(const Offset(50, 20), const Offset(50, 1), Paint()..strokeWidth = 5..color = const Color(0xFF171924))
      ..drawLine(const Offset(50, 20), const Offset(50, 20) + Offset(math.sin(minute * math.pi / 30), -math.cos(minute * math.pi / 30)) * 28, Paint()..strokeWidth = 3.4..color = Bahn.rot)
      ..restore();
    k(640, 236, 26, 5, const Color(0xFF3B4250));
    f(Path()..moveTo(654, 241)..quadraticBezierTo(640, 262, 636, 268)..lineTo(674, 268)..quadraticBezierTo(668, 262, 656, 241)..close(), Bahn.gold);
    // Die Kastanie mit dem Schatten, der nicht von hier ist
    c.drawOval(const Rect.fromLTWH(690, 380, 190, 26), Paint()..color = const Color(0x55203A20));
    k(772, 280, 22, 112, const Color(0xFF5A3A24));
    for (final (x, y, r) in const [(740.0, 250.0, 52.0), (800.0, 226.0, 62.0), (840.0, 268.0, 46.0), (776.0, 278.0, 50.0)]) {
      c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xFF4E7D42));
    }
    // Der Bahnsteig
    k(0, 388, 1000, 30, const Color(0xFFCDBFA0));
    k(0, 388, 1000, 5, const Color(0xFFF5F2EA));
    // Das Signal: waagerecht heißt anhalten.
    k(934, 180, 8, 214, const Color(0xFF3B4250));
    c
      ..save()
      ..translate(938, 192)
      ..rotate(-0.8 * (1 - halt));
    k(-74, -8, 78, 16, Bahn.rot);
    k(-64, -8, 9, 16, Bahn.papier);
    c.restore();
    // Alle vierundzwanzig
    const jacken = [Color(0xFF3F5E8C), Color(0xFF6B3B4E), Color(0xFF3E6B55), Color(0xFF8A5A2E), Color(0xFF6B3B78), Color(0xFF2F5560)];
    for (var i = 0; i < 23; i++) {
      final x = 60 + i * 36.0 + (i % 3) * 5, h = 58.0 + (i * 7 % 5) * 5, hoch = steht ? 14.0 : 0.0;
      if (x > 690 && x < 720) continue;
      f(Path()..moveTo(x - 13, 394)..lineTo(x - 9, 394 - h * 0.62)..quadraticBezierTo(x, 394 - h * 0.76, x + 9, 394 - h * 0.62)..lineTo(x + 13, 394)..close(), jacken[i % 6]);
      c.drawCircle(Offset(x, 394 - h * 0.86), 8.6, Paint()..color = const [Color(0xFFF0CDB4), Color(0xFFD8A882), Color(0xFF8E5E40)][i % 3]);
      final y = 394 - h * 0.86 - 7 - hoch;
      if (i % 4 != 1) {
        k(x - 11, y, 22, 3, const Color(0xFF26242E));
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 7, y - 9, 14, 10), const Radius.circular(4)), Paint()..color = const Color(0xFF26242E));
      }
      if (steht && i % 4 != 1) c.drawLine(Offset(x + 9, 394 - h * 0.55), Offset(x + 12, y + 2), Paint()..strokeWidth = 5..strokeCap = StrokeCap.round..color = jacken[i % 6]);
    }
    // Sie steht vorn, sehr alt und sehr gerade.
    c
      ..save()
      ..translate(690, 418);
    f(Path()..moveTo(-22, 0)..lineTo(-14, -62)..quadraticBezierTo(0, -78, 14, -62)..lineTo(22, 0)..close(), const Color(0xFF1C2748));
    c.drawCircle(const Offset(0, -84), 13, Paint()..color = const Color(0xFFF0CDB4));
    f(Path()..moveTo(-14, -84)..quadraticBezierTo(-18, -70, -10, -74)..lineTo(-10, -90)..close(), const Color(0xFFECE8E0));
    f(Path()..moveTo(-15, -90)..quadraticBezierTo(-14, -108, 2, -107)..quadraticBezierTo(17, -106, 15, -90)..close(), Bahn.rot);
    f(Path()..moveTo(2, -91)..quadraticBezierTo(18, -92, 24, -86)..quadraticBezierTo(14, -87, 2, -88)..close(), const Color(0xFF14172A));
    c
      ..drawLine(const Offset(15, -56), const Offset(42, -84), Paint()..strokeWidth = 7..strokeCap = StrokeCap.round..color = const Color(0xFF1C2748))
      ..drawLine(const Offset(42, -84), const Offset(46, -108), Paint()..strokeWidth = 4..color = const Color(0xFF7A4528))
      ..drawCircle(const Offset(47, -118), 13, Paint()..color = halt > 0.9 ? Bahn.rot : Bahn.gruen)
      ..drawCircle(const Offset(47, -118), 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Bahn.papier)
      ..restore();
    // Eine echte Elster schaut zu.
    c
      ..save()
      ..translate(420, 158)
      ..scale(0.46);
    maleElster(c);
    c.restore();
    // Gleise, und darauf der Zug
    k(0, 418, 1000, 142, const Color(0xFF8A7B62));
    for (var x = 4.0; x < 1000; x += 34) {
      k(x, 486, 18, 26, const Color(0xFF5A4632));
    }
    k(0, 486, 1000, 5, const Color(0xFFB9BDC8));
    k(0, 506, 1000, 5, const Color(0xFFB9BDC8));
    c
      ..save()
      ..translate(-1150 + ort * 1150, 0);
    const eisen = Color(0xFF12162A);
    for (var i = 0; i < 3; i++) {
      final x = -330.0 + i * 330;
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 396, 318, 98), const Radius.circular(9)), Paint()..color = const Color(0xFF28508F))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 6, 386, 306, 20), const Radius.circular(9)), Paint()..color = eisen);
      k(x + 6, 470, 306, 4, Bahn.gold);
      for (var n = 0; n < 5; n++) {
        k(x + 20 + n * 59, 416, 42, 40, const Color(0xFFFFE9AE));
      }
      for (final r in const [36.0, 74.0, 244.0, 282.0]) {
        c.drawCircle(Offset(x + r, 496), 13, Paint()..color = eisen);
      }
    }
    if (steht) {
      // Die Tür geht auf, und darin steht ein Kind mit einem Koffer.
      k(334, 408, 46, 84, const Color(0xFFFFE9AE));
      c.drawCircle(const Offset(356, 440), 9, Paint()..color = const Color(0xFFD8A882));
      f(Path()..moveTo(344, 488)..lineTo(348, 454)..quadraticBezierTo(356, 446, 364, 454)..lineTo(368, 488)..close(), Bahn.gruen);
      k(366, 470, 17, 14, const Color(0xFF9C5A2E));
    }
    k(664, 392, 80, 98, eisen);
    k(654, 382, 100, 12, eisen);
    k(682, 408, 34, 32, const Color(0xFFFFE9AE));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(738, 418, 196, 60), const Radius.circular(24)), Paint()..color = eisen);
    f(Path()..moveTo(880, 420)..lineTo(872, 366)..lineTo(914, 366)..lineTo(906, 420)..close(), eisen);
    for (final x in const [770.0, 822.0, 874.0]) {
      c
        ..drawCircle(Offset(x, 488), 22, Paint()..color = eisen)
        ..drawCircle(Offset(x, 488), 16, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = Bahn.rot);
    }
    for (var i = 0; i < 6; i++) {
      c.drawCircle(Offset(882 - i * (steht ? 9.0 : 46.0), 340 - i * (steht ? 34.0 : 12.0)), 20.0 + i * 7, Paint()..color = const Color(0xCCFFFFFF).withValues(alpha: 0.75 - i * 0.11));
    }
    c
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(_Nirgend alt) => alt.ort != ort || alt.halt != halt || alt.steht != steht || alt.minute != minute;
}
