import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../handgriffe/bild/fundstuecke.dart';
import '../handgriffe/bild/geraet.dart';
import '../handgriffe/bild/stift.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/nachgereicht.dart';
import 'werkstatt.dart';

/// Eine herausgezogene Schublade von schräg oben: hinten das Fach mit dem, was obenauf liegt, vorn die
/// Blende mit Schild und Knauf.
class Lade extends StatelessWidget {
  const Lade({super.key, required this.name, required this.stand, required this.dinge, required this.rang, required this.breite, this.hoehe, this.samen = 1, this.schrift = 1, this.nach = 0});

  final String name, stand;

  /// Fundstücke im Fach mit ihrer Wunschfarbe.
  final List<(String was, Color? farbe)> dinge;

  /// 0 bis 3: Holz, Kupfer, Silber, Gold.
  final int rang;
  final double breite;

  /// Sonst so hoch wie eine einzelne Schublade.
  final double? hoehe;
  final int samen;
  final double schrift;

  /// So viele Bilder später im Browser, siehe [Nachgereicht].
  final int nach;

  static double hoeheFuer(double breite) => breite * 1.18;

  @override
  Widget build(BuildContext context) {
    final h = hoehe ?? hoeheFuer(breite);
    // Alle Maße gelten für eine Schublade von hundert Einheiten Breite.
    final e = h / 118;
    return SizedBox(
      width: breite,
      height: h,
      child: Nachgereicht(
        nach: nach,
        child: AlsBild(
          rand: 4,
          child: CustomPaint(
            painter: _LadenMaler(dinge, rang, samen, e, MediaQuery.devicePixelRatioOf(context)),
            child: Padding(
              padding: EdgeInsets.only(top: 65 * e, bottom: 21 * e, left: 9 * e, right: 9 * e),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name, maxLines: 1, style: MDruckSchrift.hand.copyWith(fontSize: 14.5 * e * schrift, height: 1.05, color: MDruck.tinte)),
                      if (stand.isNotEmpty) Text(stand, maxLines: 1, style: MDruckSchrift.leise.copyWith(fontSize: 9 * e * schrift, height: 1.15)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _nussbaum = Color(0xFF6B4128);

/// Knauf nach Rang.
const knaufFarben = [Color(0xFF5B4636), Color(0xFFC07843), Color(0xFFC3C9CF), Color(0xFFE3B346)];

class _LadenMaler extends CustomPainter {
  _LadenMaler(this.dinge, this.rang, this.samen, this.e, this.dichte);
  final List<(String, Color?)> dinge;
  final int rang, samen;
  final double e, dichte;

  /// Vier Bretter reichen für den ganzen Schrank. Jede Maserung hat Hunderte Striche, darum liegt sie als Bild bereit.
  static const _bretter = 4;
  static final _blenden = <(int, double, double), ui.Image>{};

  /// So weit reicht das Bild über die Blende hinaus, damit ihr Schatten Platz hat.
  static const _luft = 4.0;

  ui.Image _blende(double b) {
    final brett = samen % _bretter, fein = e * dichte;
    if (_blenden.length > 24) _blenden.clear();
    return _blenden.putIfAbsent((brett, b, fein), () {
      final rekorder = ui.PictureRecorder();
      _maleBlende(
        Canvas(rekorder)
          ..scale(fein)
          ..translate(_luft, _luft - 60),
        b,
        brett,
      );
      final bild = rekorder.endRecording();
      final fertig = bild.toImageSync(((b + 2 * _luft) * fein).ceil(), ((52 + 2 * _luft) * fein).ceil());
      bild.dispose();
      return fertig;
    });
  }

  /// Die Blende ragt ein Stück über das Fach hinaus. Das Schild steckt in einem Messingrahmen.
  static void _maleBlende(Canvas canvas, double b, int samen) {
    final blende = Rect.fromLTWH(0, 60, b, 52), stift = Stift(canvas, samen);
    maleHolz(stift, Path()..addRRect(RRect.fromRectAndRadius(blende, const Radius.circular(1.8))), _nussbaum, h: 1.6);
    canvas
      ..drawRect(Rect.fromLTWH(1, 60, b - 2, 1.3), Paint()..color = const Color(0x66FFD9A0))
      ..drawRRect(RRect.fromRectAndRadius(blende.deflate(2.6), const Radius.circular(1)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0x77000000))
      ..drawRRect(RRect.fromRectAndRadius(blende.deflate(3.3), const Radius.circular(1)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = const Color(0x44FFD9A0));
    final schild = Rect.fromLTWH(6, 64.5, b - 12, 33);
    maleBlech(stift, Path()..addRRect(RRect.fromRectAndRadius(schild, const Radius.circular(2.2))), const Color(0xFFB98C3E), h: 0.5);
    final papier = schild.deflate(2.2);
    canvas
      ..drawRect(papier, Paint()..shader = ui.Gradient.linear(papier.topLeft, papier.bottomRight, const [Color(0xFFF7EFDC), Color(0xFFE6D8B8)]))
      ..drawRect(Rect.fromLTWH(papier.left, papier.top, papier.width, 1.4), Paint()..color = const Color(0x33000000));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(e);
    final b = size.width / e;
    // Das Fach: vier Wände, unten Filz.
    final fach = Rect.fromLTWH(3, 0, b - 6, 62);
    canvas
      ..drawRect(fach, Paint()..color = const Color(0xFF24140B))
      ..drawRect(fach.deflate(2.5), Paint()..shader = ui.Gradient.linear(fach.topCenter, fach.bottomCenter, const [Color(0xFF1D3A30), Color(0xFF37614F)]))
      ..drawRect(Rect.fromLTWH(5.5, 2.5, b - 11, 9), Paint()..shader = ui.Gradient.linear(const Offset(0, 2.5), const Offset(0, 11.5), const [Color(0xAA000000), Color(0x00000000)]))
      ..drawRect(Rect.fromLTWH(5.5, 2.5, 5, 57), Paint()..shader = ui.Gradient.linear(const Offset(5.5, 0), const Offset(10.5, 0), const [Color(0x88000000), Color(0x00000000)]))
      ..save()
      ..clipRect(fach.deflate(2.5))
      ..drawCircle(Offset(b * 0.42, 24), 34, Paint()..shader = ui.Gradient.radial(Offset(b * 0.42, 24), 34, const [Color(0x3CFFE6B0), Color(0x00FFE6B0)]))
      ..restore();
    final je = (b - 14) / dinge.length;
    for (final (i, (was, farbe)) in dinge.indexed) {
      final s = fundstuecke[was] ?? fundstuecke['knopf']!;
      final k = math.min(math.min(je, 84) * 0.86 / s.breite, 45 / s.hoehe);
      canvas
        ..save()
        ..translate(7 + je * (i + 0.5), 32.5)
        ..rotate(i.isEven ? -0.09 : 0.12)
        ..scale(k);
      maleFundstueck(canvas, was, samen + i, farbe: farbe);
      canvas.restore();
    }
    final brett = _blende(b), fein = e * dichte;
    canvas.drawImageRect(
      brett,
      Offset.zero & Size(brett.width.toDouble(), brett.height.toDouble()),
      Offset(-_luft, 60 - _luft) & Size(brett.width / fein, brett.height / fein),
      Paint()..filterQuality = FilterQuality.low,
    );
    // Der Knauf.
    final m = Offset(b / 2, 105.5), f = knaufFarben[rang];
    canvas
      ..drawCircle(m.translate(1, 2), 7, Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6))
      ..drawCircle(m, 6.8, Paint()..shader = ui.Gradient.radial(m.translate(-2.2, -2.6), 9.5, [Color.lerp(f, Colors.white, 0.72)!, f, Color.lerp(f, Colors.black, 0.6)!], const [0, 0.42, 1]))
      ..drawCircle(m, 6.8, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..color = const Color(0x88000000));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LadenMaler alt) => alt.rang != rang || alt.samen != samen || alt.e != e || alt.dichte != dichte || alt.dinge.length != dinge.length || alt.dinge.first != dinge.first;
}

Color? hexFarbe(String? hex) => hex == null ? null : Color(0xFF000000 | int.parse(hex, radix: 16));

/// Was auf einem Schild steht: Fach und Zahl der Stempel.
typedef Ladenstand = ({Fach fach, int gestempelt, int gesamt, int rang});

/// Der ganze Schrank. Der Platz, der in der letzten Reihe bleibt, wird eine breite Schublade für Neugierige.
class Schrank extends StatelessWidget {
  const Schrank({super.key, required this.laden, this.name = _name, required this.schild, required this.semantik, required this.ueberraschung, required this.ueberraschungText, required this.onLade, required this.onUeberraschung});

  final List<Ladenstand> laden;
  final String Function(Ladenstand) name, schild, semantik;
  final String ueberraschung, ueberraschungText;
  final ValueChanged<Fach> onLade;
  final VoidCallback onUeberraschung;

  static String _name(Ladenstand l) => l.fach.name;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final eng = box.maxWidth < 700, wange = eng ? 9.0 : 26.0, luft = eng ? 6.0 : 14.0, sims = eng ? 20.0 : 40.0;
      final gross = MediaQuery.textScalerOf(context).scale(10) > 13;
      final spalten = box.maxWidth >= 1240 ? 7 : (box.maxWidth >= 1000 ? 6 : (box.maxWidth >= 760 ? 5 : (box.maxWidth >= 520 ? 4 : (gross ? 2 : 3))));
      final b = ((box.maxWidth - 2 * wange - (spalten - 1) * luft) / spalten).floorToDouble();
      // Was man zuerst sieht, kommt zuerst: zwei Reihen neben dem breiten Kopf, am Handy die ersten drei.
      final sofort = spalten * (eng ? 3 : 2);
      final rest = switch (laden.length % spalten) { 0 => spalten, final n => spalten - n };
      return Stack(
        children: [
          Positioned.fill(child: Nachgereicht(nach: 2, child: AlsBild(rand: 12, child: CustomPaint(size: Size.infinite, painter: _Korpus(sims: sims, eng: eng, dichte: MediaQuery.devicePixelRatioOf(context)))))),
          Padding(
            padding: EdgeInsets.fromLTRB(wange, sims + luft, wange - 1, sims * 0.7 + luft),
            child: Wrap(
              spacing: luft,
              runSpacing: luft + 2,
              children: [
                for (final (i, l) in laden.indexed)
                  Semantics(
                    key: ValueKey('lade-${l.fach.art}'),
                    button: true,
                    label: semantik(l),
                    excludeSemantics: true,
                    onTap: () => onLade(l.fach),
                    child: MTipp(
                      onTap: () => onLade(l.fach),
                      child: Lade(name: name(l), stand: schild(l), dinge: [(l.fach.was, hexFarbe(l.fach.farbe))], rang: l.rang, breite: b, samen: i + 3, nach: i < sofort ? 3 + i ~/ 4 : 40 + i ~/ 2),
                    ),
                  ),
                Semantics(
                  key: const ValueKey('lade-ueberraschung'),
                  button: true,
                  label: '$ueberraschung. $ueberraschungText',
                  excludeSemantics: true,
                  onTap: onUeberraschung,
                  child: MTipp(
                    onTap: onUeberraschung,
                    child: Lade(
                      name: ueberraschung,
                      stand: ueberraschungText,
                      dinge: [for (final w in const ['armbanduhr', 'muschel', 'herzbube', 'schluessel', 'schachfigur', 'ring', 'feder', 'filmdose'].take(rest + 1)) (w, null)],
                      rang: 3,
                      breite: b * rest + luft * (rest - 1),
                      hoehe: Lade.hoeheFuer(b),
                      samen: 77,
                      nach: 41 + laden.length ~/ 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _Korpus extends CustomPainter {
  _Korpus({required this.sims, required this.eng, required this.dichte});
  final double sims, dichte;
  final bool eng;

  static const _brettHoehe = 62.0;
  static (double, double, ui.Image)? _brett;

  /// Ein Brett der Rückwand. Es wird einmal gezeichnet und dann den ganzen Schrank hinunter wiederholt.
  static ui.Image _rueckwand(double breite, double fein) {
    if (_brett case (final b, final f, final bild) when b == breite && f == fein) return bild;
    final rekorder = ui.PictureRecorder(), feld = Rect.fromLTWH(0, 0, breite, _brettHoehe);
    final c = Canvas(rekorder)..scale(fein);
    maleHolz(Stift(c, 12), Path()..addRect(feld), const Color(0xFF3B2114), h: 0);
    c.drawRect(feld.deflate(0.2), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0x55000000));
    final bild = rekorder.endRecording(), fertig = bild.toImageSync((breite * fein).ceil(), (_brettHoehe * fein).ceil());
    bild.dispose();
    _brett = (breite, fein, fertig);
    return fertig;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Vier Bildpunkte je Einheit, damit die Maserung zum Möbel passt.
    final e = eng ? 2.2 : 3.6, b = size.width / e, h = size.height / e, s = sims / e;
    canvas
      ..save()
      ..scale(e);
    final stift = Stift(canvas, 12);
    final wand = Rect.fromLTRB(1.5, s * 0.5, b - 1.5, h - s * 0.3), brett = _rueckwand(wand.width, e * dichte);
    stift.schatten(Path()..addRect(wand), h: 2, staerke: 0.7);
    final reihen = math.max(1, (wand.height / _brettHoehe).round()), je = wand.height / reihen;
    for (var i = 0; i < reihen; i++) {
      canvas.drawImageRect(brett, Offset.zero & Size(brett.width.toDouble(), brett.height.toDouble()), Rect.fromLTWH(wand.left, wand.top + je * i, wand.width, je), Paint()..filterQuality = FilterQuality.low);
    }
    canvas.drawRect(wand, Paint()..shader = ui.Gradient.linear(wand.topLeft, wand.bottomRight, const [Color(0x10FFD9A0), Color(0x00000000), Color(0x44000000)], const [0, 0.4, 1]));
    canvas.drawRect(Rect.fromLTRB(1.5 + s * 0.35, s, b - 1.5 - s * 0.35, h - s * 0.6), Paint()..color = const Color(0x66000000));
    maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(0, h - s * 0.62, b, h, const Radius.circular(1))), const Color(0xFF4A2B1A), h: 1.4);
    maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(0, s * 0.42, b, s * 0.98, const Radius.circular(1))), const Color(0xFF4A2B1A), h: 1.6);
    maleHolz(stift, Path()..addRRect(RRect.fromLTRBR(-0.8, 0, b + 0.8, s * 0.55, const Radius.circular(1.4))), const Color(0xFF5B3722), h: 1.6);
    canvas
      ..drawRect(Rect.fromLTWH(-0.8, 0.2, b + 1.6, 0.5), Paint()..color = const Color(0x77FFD9A0))
      ..restore();
  }

  @override
  bool shouldRepaint(_Korpus alt) => alt.sims != sims || alt.eng != eng || alt.dichte != dichte;
}

/// Das Messingtablett mit den fünf Dingen der Tagesrunde.
class Tablett extends StatelessWidget {
  const Tablett({super.key, required this.dinge, required this.stempel, required this.breite});
  final List<Fach> dinge;
  final List<int> stempel;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), h = breite * 0.3;
    return SizedBox(
      width: breite,
      height: h,
      child: AlsBild(
        rand: 14,
        child: CustomPaint(
          painter: _TablettMaler(dinge, stempel),
          child: Stack(
            children: [
              for (final (i, g) in stempel.indexed)
                if (g > 0)
                  Positioned(
                    left: breite * (0.075 + 0.17 * (i + 0.5)) + breite * 0.028,
                    top: h * 0.6,
                    child: Container(
                      width: breite * 0.055,
                      height: breite * 0.055,
                      decoration: BoxDecoration(color: stempelTon(g), shape: BoxShape.circle, border: Border.all(color: f.grund, width: 1.5)),
                      child: FittedBox(child: Icon(g == 3 ? Icons.star_rounded : Icons.check_rounded, color: const Color(0xFF1B120A))),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gold ohne Hilfe, Grün gelöst, Blaugrau mit Hilfe.
Color stempelTon(int guete) => switch (guete) { 3 => const Color(0xFFE9B948), 2 => const Color(0xFF86B77A), _ => const Color(0xFFA9B4BE) };

class _TablettMaler extends CustomPainter {
  _TablettMaler(this.dinge, this.stempel);
  final List<Fach> dinge;
  final List<int> stempel;

  @override
  void paint(Canvas canvas, Size size) {
    final e = size.width / 200, h = size.height / e;
    canvas
      ..save()
      ..scale(e);
    final stift = Stift(canvas, 5);
    for (final x in const [3.0, 197.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x + (x < 100 ? 4 : -4), h / 2), width: 14, height: 26), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF9A7230));
    }
    final aussen = RRect.fromLTRBR(7, 1, 193, h - 1, Radius.circular(h * 0.32)), innen = aussen.deflate(4);
    maleBlech(stift, Path()..addRRect(aussen), const Color(0xFFC49645), h: 1.8);
    canvas
      ..drawRRect(innen, Paint()..shader = ui.Gradient.linear(innen.outerRect.topLeft, innen.outerRect.bottomRight, const [Color(0xFF8E6528), Color(0xFFD9B062), Color(0xFFA67A35)], const [0, 0.55, 1]))
      ..drawRRect(innen, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0x77000000));
    for (final (i, d) in dinge.indexed) {
      final s = fundstuecke[d.was] ?? fundstuecke['knopf']!, m = Offset(15 + 34 * (i + 0.5), h * 0.47);
      canvas
        ..drawCircle(m, 15.5, Paint()..color = stempel[i] > 0 ? const Color(0x55203A2C) : const Color(0x33000000))
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(i.isEven ? -0.1 : 0.08)
        ..scale(math.min(27 / s.breite, 29 / s.hoehe));
      maleFundstueck(canvas, d.was, i + 21, farbe: hexFarbe(d.farbe));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TablettMaler alt) => !identical(alt.dinge, dinge) || alt.stempel.join() != stempel.join();
}
