import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../handgriffe/bild/geraet.dart';
import '../handgriffe/bild/stift.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'schrank.dart' show knaufFarben;

/// Eine Person auf den Punkteschienen. [dazu] kam in der letzten Runde dazu, [zusatz] steht davor.
typedef Laeufer = ({LookDef look, String name, int punkte, int dazu, Widget? zusatz});

/// Ein Stammgast als Brustbild mit Rahmen.
class Brustbild extends StatelessWidget {
  const Brustbild(this.look, {super.key, required this.breite, required this.hoehe, this.stimmung = PortraitStimmung.freundlich});
  final LookDef look;

  /// Am Tisch wird gelächelt, wenn nichts anderes gilt.
  final PortraitStimmung stimmung;
  final double breite, hoehe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), k = math.max(breite, hoehe);
    return AlsBild(
      child: Container(
        width: breite,
        height: hoehe,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), color: f.flaeche),
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.5)),
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: k,
          maxWidth: k,
          minHeight: k,
          maxHeight: k,
          child: MPortrait(look: look, groesse: k, rahmen: false, akzent: f.akzent, stimmung: stimmung),
        ),
      ),
    );
  }
}

/// Der Punktestand: Für jeden läuft eine Figur auf einer Messingschiene.
class Punkteschienen extends StatelessWidget {
  const Punkteschienen({super.key, required this.leute, required this.hoechstens, required this.schrift});
  final List<Laeufer> leute;

  /// So weit reicht die Schiene.
  final int hoechstens;
  final TextStyle schrift;

  /// Wer führt, strahlt. Wer leer ausgegangen ist, lässt die Mundwinkel hängen.
  static PortraitStimmung _stimmung(Laeufer p, int vorn) => switch (p) {
    _ when p.punkte > 0 && p.punkte == vorn => PortraitStimmung.freundlich,
    _ when p.dazu <= 0 => PortraitStimmung.traurig,
    _ => PortraitStimmung.ruhig,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), ruhig = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = box.maxWidth, kopf = b > 600 ? 74.0 : 54.0, zeile = kopf + 44;
        double wo(int punkte) => 14 + (b - 28 - kopf) * punkte / hoechstens;
        final vorn = leute.fold(0, (m, p) => math.max(m, p.punkte));
        return Stack(
          children: [
            Positioned.fill(child: AlsBild(rand: 8, child: CustomPaint(painter: _Bahnen(leute.length, hoechstens, kopf, zeile, wo)))),
            Column(
              children: [
                for (final p in leute)
                  Semantics(
                    label: '${p.name}. ${l.kab_turnier_punkte(p.punkte)}, +${p.dazu}',
                    excludeSemantics: true,
                    child: SizedBox(
                      height: zeile,
                      width: b,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 14,
                            right: 14,
                            top: 7,
                            child: Row(
                              children: [
                                Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: schrift.copyWith(fontWeight: FontWeight.w700))),
                                if (p.zusatz case final z?) Padding(padding: const EdgeInsets.only(right: 10), child: DefaultTextStyle.merge(style: schrift, child: z)),
                                Text('+${p.dazu}', style: schrift.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700)),
                                const SizedBox(width: 12),
                                Text('${p.punkte}', style: MSchrift.von(context).ueberschrift.copyWith(fontSize: 25, height: 1)),
                              ],
                            ),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: ruhig ? wo(p.punkte) : wo(p.punkte - p.dazu), end: wo(p.punkte)),
                            duration: const Duration(milliseconds: 1100),
                            curve: Curves.easeInOutCubic,
                            builder: (context, x, bild) => Positioned(left: x, top: 34, child: bild!),
                            child: Container(
                              width: kopf,
                              height: kopf,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: f.flaeche, border: Border.all(color: const Color(0xFFE3B346), width: 2.5)),
                              clipBehavior: Clip.antiAlias,
                              child: MPortrait(look: p.look, groesse: kopf, rahmen: false, kreis: true, stimmung: _stimmung(p, vorn)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Bahnen extends CustomPainter {
  _Bahnen(this.zahl, this.hoechstens, this.kopf, this.zeile, this.wo);
  final int zahl, hoechstens;
  final double kopf, zeile;
  final double Function(int punkte) wo;

  @override
  void paint(Canvas canvas, Size size) {
    const e = 3.4;
    canvas
      ..save()
      ..scale(e);
    final b = size.width / e;
    for (var i = 0; i < zahl; i++) {
      final stift = Stift(canvas, 31 + i), oben = i * zeile / e + 0.5, y = (i * zeile + 34 + kopf / 2) / e;
      maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(0, oben, b, oben + zeile / e - 1.6, const Radius.circular(1.4))), const Color(0xFF4A2D1C), h: 1);
      maleBlech(stift, Path()..addRRect(RRect.fromLTRBR(3, y - 1.1, b - 3, y + 1.1, const Radius.circular(1.1))), const Color(0xFFB98C3E), h: 0.6);
      for (var p = 0; p <= hoechstens; p++) {
        final x = (wo(p) + kopf / 2) / e, gross = p % 5 == 0;
        canvas.drawLine(Offset(x, y + 2.2), Offset(x, y + (gross ? 6.4 : 4)), Paint()..color = Color(gross ? 0xAAE8C98A : 0x55E8C98A)..strokeWidth = gross ? 0.6 : 0.4);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Bahnen alt) => alt.zahl != zahl || alt.kopf != kopf;
}

/// Drei Stufen aus dem Holz des Schranks. Vorn in der Mitte steht, wer gewonnen hat.
class Treppchen extends StatelessWidget {
  const Treppchen({super.key, required this.rang, required this.breite});

  /// Gesicht und Name, die Besten zuerst, höchstens drei.
  final List<(LookDef, String)> rang;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final plaetze = rang.length > 2 ? const [1, 0, 2] : const [1, 0], b = math.min(breite / plaetze.length, 220.0);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final i in plaetze)
          SizedBox(
            width: b,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (i == 0) const Icon(Icons.emoji_events_rounded, size: 44, color: Color(0xFFE3B346)),
                // Der zweite Platz schielt zum ersten hinüber, der dritte freut sich, dass er dabei ist.
                Brustbild(rang[i].$1, breite: b * (i == 0 ? 0.86 : 0.7), hoehe: b * (i == 0 ? 0.86 : 0.7), stimmung: i == 1 ? PortraitStimmung.misstrauisch : PortraitStimmung.freundlich),
                AlsBild(
                  rand: 6,
                  child: CustomPaint(
                    painter: _Stufenmaler(i),
                    child: SizedBox(
                      width: b,
                      height: b * const [0.78, 0.52, 0.36][i],
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: b * 0.1),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(rang[i].$2, maxLines: 1, style: MDruckSchrift.hand.copyWith(fontSize: 24, height: 1.2, color: MDruck.tinte)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Stufenmaler extends CustomPainter {
  _Stufenmaler(this.platz);
  final int platz;

  @override
  void paint(Canvas canvas, Size size) {
    const e = 3.4;
    canvas
      ..save()
      ..scale(e);
    final b = size.width / e, h = size.height / e, stift = Stift(canvas, 51 + platz);
    maleHolz(stift, Path()..addRect(Rect.fromLTRB(1, 1.5, b - 1, h)), const Color(0xFF6B4128), h: 1);
    maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(0, 0, b, 4, const Radius.circular(1))), const Color(0xFF80523A), h: 1);
    final schild = Rect.fromCenter(center: Offset(b / 2, h / 2 + 1.5), width: b * 0.86, height: math.min(14, h * 0.62));
    maleBlech(stift, Path()..addRRect(RRect.fromRectAndRadius(schild, const Radius.circular(1.4))), knaufFarben[3 - platz], h: 0.5);
    canvas
      ..drawRect(schild.deflate(1.4), Paint()..color = const Color(0xFFF1E6CC))
      ..restore();
  }

  @override
  bool shouldRepaint(_Stufenmaler alt) => alt.platz != platz;
}
