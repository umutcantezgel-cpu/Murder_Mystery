import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Eine Zustellung auf dem Tisch: worum es geht, wo das Blatt lag und ob seine andere Hälfte schon dran ist.
typedef Postblatt = ({Key schluessel, String titel, String fundort, bool zugestellt, VoidCallback onTap});

/// Die halben Blätter aus dem Archiv. Unter jedem fehlt ein Stück; was Walter hingebracht hat, ist wieder ganz.
class Postwand extends StatelessWidget {
  const Postwand(this.blaetter, {super.key});

  final List<Postblatt> blaetter;

  static const _winkel = [0.016, -0.022, 0.01, -0.012, 0.026, -0.016];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, luecke = w < 480 ? 14.0 : 20.0;
          final spalten = (w / 168).floor().clamp(2, 4);
          final breite = (w - (spalten - 1) * luecke) / spalten;
          return Wrap(
            spacing: luecke - 0.01,
            runSpacing: luecke + 4,
            children: [
              for (final (i, b) in blaetter.indexed) SizedBox(width: breite, height: _Blatt.hoehe(context), child: _Blatt(b, key: b.schluessel, winkel: _winkel[i % _winkel.length], samen: b.titel.length * 31 + i)),
            ],
          );
        },
      );
}

class _Blatt extends StatefulWidget {
  const _Blatt(this.blatt, {super.key, required this.winkel, required this.samen});

  final Postblatt blatt;
  final double winkel;
  final int samen;

  static double _oben(BuildContext context) => MediaQuery.textScalerOf(context).scale(19) * 1.08 * 3 + 26;
  static double hoehe(BuildContext context) => _oben(context) + 44;

  @override
  State<_Blatt> createState() => _BlattState();
}

class _BlattState extends State<_Blatt> {
  bool _an = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final b = widget.blatt;
    return Semantics(
      button: true,
      label: '${b.titel}. ${b.zugestellt ? l.geschichte_zugestellt : b.fundort}',
      excludeSemantics: true,
      onTap: b.onTap,
      child: AnimatedRotation(
        turns: (_an ? 0 : widget.winkel) / (2 * math.pi),
        duration: MBewegung.schnell(context),
        curve: Curves.easeOutBack,
        child: AnimatedScale(
          scale: _an ? 1.04 : 1,
          duration: MBewegung.schnell(context),
          child: CustomPaint(
            painter: _Papier(riss: _Blatt._oben(context), ganz: b.zugestellt, samen: widget.samen, rand: _an ? f.signal : null),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: b.onTap,
                onHover: (x) => setState(() => _an = x),
                onFocusChange: (x) => setState(() => _an = x),
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: _Blatt._oben(context),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 10, 14),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(b.titel, maxLines: 3, overflow: TextOverflow.ellipsis, style: MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? 15 : 19, height: 1.08)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: b.zugestellt
                            ? MStempel(text: l.geschichte_zugestellt, farbe: const Color(0xFFB3202F), groesse: 15, winkel: -0.07)
                            : Icon(Icons.content_cut_rounded, size: 19, color: f.papierLeise),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Oben das Papier mit seinem Riss, darunter gestrichelt, was fehlt, oder die wiedergefundene Hälfte.
class _Papier extends CustomPainter {
  const _Papier({required this.riss, required this.ganz, required this.samen, required this.rand});

  final double riss;
  final bool ganz;
  final int samen;
  final Color? rand;

  @override
  void paint(Canvas canvas, Size size) {
    final zufall = math.Random(samen);
    final kante = [for (var x = 0.0; x < size.width; x += 7 + zufall.nextDouble() * 9) Offset(x, riss - 5 + zufall.nextDouble() * 9), Offset(size.width, riss - 3 + zufall.nextDouble() * 6)];
    final oben = Path()..addPolygon([Offset.zero, Offset(size.width, 0), ...kante.reversed], true);
    final unten = Path()..addPolygon([...kante, size.bottomRight(Offset.zero), size.bottomLeft(Offset.zero)], true);
    final papier = Paint()..color = const Color(0xFFF1E9D6);
    if (rand case final farbe?) canvas.drawPath(ganz ? (Path()..addRect(Offset.zero & size)) : oben, Paint()..color = farbe..style = PaintingStyle.stroke..strokeWidth = 7);
    canvas.drawShadow(ganz ? (Path()..addRect(Offset.zero & size)) : oben, Colors.black, 6, false);
    if (ganz) {
      canvas
        ..drawPath(unten, Paint()..color = const Color(0xFFE6DBC2))
        ..drawPath(oben, papier)
        // Die Klebestelle.
        ..drawPath(Path()..addPolygon(kante, false), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0x66705A3A));
    } else {
      canvas.drawPath(oben, papier);
      final strich = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x80F1E9D6);
      for (final m in (Path()..moveTo(1, riss + 6)..lineTo(1, size.height - 1)..lineTo(size.width - 1, size.height - 1)..lineTo(size.width - 1, riss + 6)).computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 11) {
          canvas.drawPath(m.extractPath(d, d + 6), strich);
        }
      }
    }
    // Zeilen, damit es wie ein Briefbogen aussieht.
    final linie = Paint()..color = const Color(0x1F3A5A8C)..strokeWidth = 1;
    for (var y = 24.0; y < riss - 10; y += 20) {
      canvas.drawLine(Offset(6, y), Offset(size.width - 6, y), linie);
    }
  }

  @override
  bool shouldRepaint(_Papier alt) => alt.ganz != ganz || alt.rand != rand || alt.riss != riss || alt.samen != samen;
}
