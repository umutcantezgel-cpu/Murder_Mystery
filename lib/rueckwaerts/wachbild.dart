import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/zitat.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'buehne.dart' show Rufknopf;
import 'farben.dart';
import 'leute.dart';
import 'vorrat.dart' show Weckruf;
import 'wiege.dart' show nachtmuetzchen;

/// Oma mit Kopfhörer und Umhängetuch. [m] ist die Mitte des Gesichts.
void maleOma(Canvas c, Offset m, double gross, {Miene miene = Miene.froh, double blick = 0, double nick = 0, double takt = 0, bool hoerer = true, double koerper = 160}) {
  gast(c, oma, m, gross: gross, miene: miene, blick: blick, nick: nick, takt: takt, koerper: koerper);
  c.um(m, nick * 0.1, gross: gross, () {
    // Ein Tuch um die Schultern.
    c.form(
      Path()
        ..moveTo(-84, 104)
        ..quadraticBezierTo(-40, 66, -16, 62)
        ..lineTo(0, 92)
        ..lineTo(16, 62)
        ..quadraticBezierTo(40, 66, 84, 104)
        ..lineTo(0, 190)
        ..close(),
      const Color(0xFFB9C4EA),
      schatten: const Color(0xFF8C9AD0),
    );
    c.kreis(const Offset(0, 96), 8, Nacht.lampe);
    if (!hoerer) return;
    c.drawArc(const Rect.fromLTRB(-62, -74, 62, 58), math.pi * 1.08, math.pi * 0.84, false, stift(const Color(0xFF2C3566), 9));
    for (final x in const [-57.0, 57.0]) {
      c.block(Rect.fromCenter(center: Offset(x, 4), width: 22, height: 38), const Color(0xFF3F4C8E), rund: 10, licht: const Offset(-3, -3));
    }
    c.zug(
      Path()
        ..moveTo(-56, 20)
        ..quadraticBezierTo(-52, 46, -24, 44),
      5,
      const Color(0xFF2C3566),
    );
    c.kreis(const Offset(-20, 44), 7, const Color(0xFF2C3566));
  });
}

/// Jemand sitzt aufrecht im Bett. Fragt etwas, bekommt eine von drei Antworten und legt sich wieder hin.
class Wachbild extends StatefulWidget {
  const Wachbild({super.key, required this.wirt, required this.ruf, required this.antwort, required this.onAntwort, required this.ruhe});
  final Gast wirt;
  final Weckruf ruf;

  /// Was schon geantwortet wurde. Dann ist nur noch zu lesen, was darauf kommt.
  final int? antwort;
  final ValueChanged<int> onAntwort;

  /// Steht am Ende unter dem Bild.
  final String ruhe;

  @override
  State<Wachbild> createState() => _WachbildState();
}

class _WachbildState extends State<Wachbild> with SingleTickerProviderStateMixin {
  late final _auf = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void initState() {
    super.initState();
    _auf.forward();
  }

  @override
  void dispose() {
    _auf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), a = widget.antwort, breit = MRahmen.doppelseite(context), satz = a == null ? widget.ruf.frage : widget.ruf.antworten[a].dann;
    return MFokusFang(
      child: Material(
        color: const Color(0xF20B1026),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(a == null ? l.ein_wach : widget.ruhe, textAlign: TextAlign.center, style: MSchrift.von(context).titel.copyWith(fontSize: breit ? 38 : 30, height: 1.1, color: Nacht.papier)),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: AspectRatio(
                        aspectRatio: 1.6,
                        child: RepaintBoundary(
                          child: AnimatedBuilder(animation: _auf, builder: (context, _) => CustomPaint(painter: _Bett(widget.wirt, Curves.easeOutBack.transform(_auf.value), a != null))),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      liveRegion: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Nacht.papier, borderRadius: BorderRadius.circular(14)),
                        child: Padding(padding: const EdgeInsets.fromLTRB(18, 13, 18, 14), child: Text(zitat(l, satz), textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: breit ? 24 : 20, height: 1.25, fontWeight: FontWeight.w700))),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (a == null)
                      for (final (i, w) in widget.ruf.antworten.indexed)
                        Padding(padding: const EdgeInsets.only(bottom: 8), child: Rufknopf(key: ValueKey('nacht-sag-$i'), text: zitat(l, w.text), antwort: true, onTap: () => widget.onAntwort(i)))
                    else
                      const SizedBox(height: 3 * 58),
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

class _Bett extends CustomPainter {
  const _Bett(this.wirt, this.auf, this.froh);
  final Gast wirt;
  final double auf;
  final bool froh;

  @override
  void paint(Canvas c, Size g) {
    c.scale(g.width / 480);
    const ganz = Rect.fromLTRB(0, 0, 480, 300);
    c.save();
    c.translate(40, -30);
    zimmer(c, const Rect.fromLTRB(-40, 30, 440, 330), 262, wand: const Color(0xFF2A2660));
    nachtfenster(c, const Rect.fromLTRB(-6, 64, 74, 168));
    c.restore();
    // Nachttisch mit Kerze.
    c.schein(const Offset(410, 128), 190, const Color(0x99FFC860));
    c.kasten(const Rect.fromLTRB(372, 196, 452, 300), Nacht.moebelHell, 5);
    c.kasten(const Rect.fromLTRB(366, 188, 458, 200), Nacht.kante, 4);
    c.kasten(const Rect.fromLTRB(402, 148, 418, 188), const Color(0xFFFFF3D2), 3);
    c.flaeche(
      Path()
        ..moveTo(410, 112)
        ..quadraticBezierTo(424, 136, 410, 146)
        ..quadraticBezierTo(396, 136, 410, 112),
      Nacht.lampe,
    );
    // Kopfteil, Mensch, Decke.
    c.block(const Rect.fromLTRB(96, 96, 336, 300), const Color(0xFF6A4A3A), rund: 22, schatten: const Color(0xFF4C3329));
    c.block(const Rect.fromLTRB(120, 130, 312, 240), const Color(0xFFF3EDF9), rund: 30, schatten: const Color(0xFFD5CBE4));
    final y = 262 - 118 * auf;
    gast(c, wirt, Offset(216, y), gross: 0.92, miene: froh ? Miene.schlaf : Miene.schreck, hut: false, koerper: 200);
    nachtmuetzchen(c, Offset(216, y - 46), 0.92, schwung: (1 - auf) * 30);
    c.block(const Rect.fromLTRB(74, 226, 358, 330), const Color(0xFF5B70BA), rund: 26, schatten: const Color(0xFF43569C));
    for (var i = 0; i < 5; i++) {
      c.kasten(Rect.fromLTRB(96 + i * 52, 248, 122 + i * 52, 274), const Color(0xFF8C9CDC), 5);
    }
    for (final x in const [150.0, 282.0]) {
      c.ball(Offset(x, 228), 15, wirt.haut);
    }
    c.drawRect(ganz, fuell(const Color(0x00000000)));
  }

  @override
  bool shouldRepaint(_Bett old) => old.auf != auf || old.froh != froh || old.wirt != wirt;
}
