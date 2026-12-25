import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'kritzelei.dart';
import 'vorrat.dart';

/// Ein Zettel mit einem getippten Satz. Mit [gegen] ist zu sehen, welche Teile heil geblieben und welche dazugedichtet sind.
class Satzzettel extends StatelessWidget {
  const Satzzettel(this.satz, this.vorrat, {super.key, this.gross = false, this.gegen, this.dreh = -0.008});
  final Satz satz;
  final Geruechtvorrat vorrat;
  final bool gross;
  final Satz? gegen;
  final double dreh;

  static const _heil = Color(0xFF2F7A4A), _dazu = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    final stil = MDruckSchrift.maschine.copyWith(fontSize: gross ? 27 : 18, height: 1.35), stuecke = vorrat.stuecke(satz), gleich = gegen == null ? null : satz.gleich(gegen!);
    return Transform.rotate(
      angle: dreh,
      child: Container(
        padding: EdgeInsets.fromLTRB(gross ? 26 : 16, gross ? 22 : 12, gross ? 26 : 16, gross ? 24 : 13),
        decoration: const BoxDecoration(
          color: Color(0xFFFBF7EC),
          borderRadius: BorderRadius.all(Radius.circular(2)),
          boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 9, offset: Offset(0, 4))],
        ),
        child: Text.rich(
          TextSpan(
            children: [
              for (final (i, (text, walze)) in stuecke.indexed) ...[
                if (i > 0) const TextSpan(text: ' '),
                TextSpan(
                  text: text,
                  style: gleich == null
                      ? null
                      : TextStyle(
                          color: gleich[walze] ? _heil : _dazu,
                          fontWeight: FontWeight.w700,
                          decoration: gleich[walze] ? null : TextDecoration.underline,
                          decorationColor: _dazu,
                          decorationStyle: TextDecorationStyle.wavy,
                        ),
                ),
              ],
              const TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
          style: stil,
        ),
      ),
    );
  }
}

/// Stifte, Kreide und die beiden Knöpfe, die etwas wegnehmen.
class Stiftbecher extends StatelessWidget {
  const Stiftbecher({super.key, required this.farbe, required this.dick, required this.leer, required this.onFarbe, required this.onDick, required this.onZurueck, required this.onNeu, this.uhr});
  final int farbe, dick;
  final bool leer;
  final ValueChanged<int> onFarbe, onDick;
  final VoidCallback onZurueck, onNeu;
  final Widget? uhr;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), farben = l.geruecht_farben.split('|'), dicken = l.geruecht_dicken.split('|');
    Widget topf({required Key key, required bool an, required String wort, required VoidCallback onTap, required Widget child}) => Semantics(
      button: true,
      selected: an,
      label: wort,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: wort,
        excludeFromSemantics: true,
        child: MTipp(
          key: key,
          onTap: () {
            Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
            onTap();
          },
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: an ? f.papier : const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: an ? f.akzent : Colors.transparent, width: 3)),
            child: child,
          ),
        ),
      ),
    );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, c) in kritzelfarben.indexed)
          topf(
            key: ValueKey('stift-$i'),
            an: i == farbe,
            wort: farben[i],
            onTap: () => onFarbe(i),
            child: Container(width: 26, height: 26, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: const Color(0x88FFFFFF), width: 1.5))),
          ),
        for (var i = 0; i < kritzeldicken.length; i++)
          topf(
            key: ValueKey('dick-$i'),
            an: i == dick,
            wort: dicken[i],
            onTap: () => onDick(i),
            child: CustomPaint(size: const Size(28, 28), painter: _Strichprobe(kritzelfarben[farbe], i, hell: i != dick)),
          ),
        IconButton(key: const ValueKey('strich-zurueck'), tooltip: l.geruecht_zurueck, onPressed: leer ? null : onZurueck, icon: const Icon(Icons.undo_rounded, size: 26), color: f.papier, disabledColor: f.papier.withValues(alpha: 0.35), constraints: const BoxConstraints.tightFor(width: 44, height: 44)),
        IconButton(key: const ValueKey('blatt-neu'), tooltip: l.geruecht_neu, onPressed: leer ? null : onNeu, icon: const Icon(Icons.delete_outline_rounded, size: 26), color: f.papier, disabledColor: f.papier.withValues(alpha: 0.35), constraints: const BoxConstraints.tightFor(width: 44, height: 44)),
        ?uhr,
      ],
    );
  }
}

class _Strichprobe extends CustomPainter {
  const _Strichprobe(this.farbe, this.dick, {required this.hell});
  final Color farbe;
  final int dick;
  final bool hell;

  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..moveTo(s.width * 0.1, s.height * 0.7)
      ..cubicTo(s.width * 0.35, s.height * 0.1, s.width * 0.6, s.height * 0.95, s.width * 0.9, s.height * 0.3);
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = const [2.0, 4.5, 11.0][dick]
        ..color = hell ? const Color(0xFFF3ECDC) : farbe,
    );
  }

  @override
  bool shouldRepaint(_Strichprobe alt) => alt.farbe != farbe || alt.hell != hell;
}

/// Die drei Walzen: oben steht, was schon eingestellt ist, darunter acht Dinge für die Walze, die gerade offen ist.
class Walzen extends StatelessWidget {
  const Walzen({super.key, required this.vorrat, required this.auswahl, required this.wahl, required this.walze, required this.onWalze, required this.onTeil});
  final Geruechtvorrat vorrat;
  final List<List<int>> auswahl;
  final List<int?> wahl;
  final int walze;
  final ValueChanged<int> onWalze;
  final void Function(int walze, int teil) onTeil;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text;
    final namen = [l.geruecht_wer, l.geruecht_tut, l.geruecht_wo];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                    child: Semantics(
                      button: true,
                      selected: i == walze,
                      label: '${namen[i]} ${wahl[i] == null ? '' : vorrat.teil(i, wahl[i]!)}',
                      excludeSemantics: true,
                      onTap: () => onWalze(i),
                      child: MTipp(
                        key: ValueKey('walze-$i'),
                        onTap: () => onWalze(i),
                        child: Container(
                          constraints: BoxConstraints(minHeight: breit ? 74 : 58),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                          decoration: BoxDecoration(
                            color: wahl[i] == null ? const Color(0x2BFFFFFF) : const Color(0xFFFBF7EC),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: i == walze ? f.akzent : Colors.transparent, width: 3),
                          ),
                          child: wahl[i] == null
                              ? Text(namen[i], textAlign: TextAlign.center, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 22 : 18, height: 1.05))
                              : Text(vorrat.teil(i, wahl[i]!), textAlign: TextAlign.center, style: MDruckSchrift.maschine.copyWith(fontSize: breit ? 18 : 14.5, height: 1.15)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) {
            // Auf kurzen Handys zu dritt nebeneinander, damit für die Zeichnung etwas übrig bleibt.
            final spalten = !breit && MediaQuery.sizeOf(context).height < 740 ? 3 : 2, b = (box.maxWidth - 8 * (spalten - 1)) / spalten;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (k, teil) in auswahl[walze].indexed)
                  SizedBox(
                    width: b,
                    child: Semantics(
                      button: true,
                      selected: wahl[walze] == teil,
                      label: vorrat.teil(walze, teil),
                      excludeSemantics: true,
                      onTap: () => onTeil(walze, teil),
                      child: MTipp(
                        key: ValueKey('teil-$walze-$k'),
                        onTap: () => onTeil(walze, teil),
                        child: Container(
                          height: breit ? 58 : 46,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: wahl[walze] == teil ? f.akzent : f.flaeche,
                            borderRadius: BorderRadius.circular(MMass.r6),
                            border: Border.all(color: wahl[walze] == teil ? f.akzentHell : f.linieStark, width: 1.5),
                          ),
                          child: Text(
                            vorrat.teil(walze, teil),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: text.copyWith(fontSize: breit ? 19 : (spalten == 3 ? 14.5 : 15.5), height: 1.1, fontWeight: FontWeight.w600, color: wahl[walze] == teil ? MDruck.tinte : null),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Köpfe, die einander etwas zuflüstern: Über jedem steht, was dort angekommen ist, und es wird immer seltsamer.
class Geruechtekueche extends StatelessWidget {
  const Geruechtekueche({super.key, required this.koepfe, required this.breite});
  final List<Widget> koepfe;
  final double breite;

  /// Aus der Gräfin in der Badewanne wird Station für Station etwas anderes.
  static List<Kritzelei> weg(int n) => n > 3 ? [wanne, boot, uboot, mond] : [wanne, boot, mond];

  /// Noch mehr davon, für Bilder und Tests.
  static final List<Kritzelei> bilder = [dackel, wurst, uboot, kuchen, wanne, boot, mond];

  /// Die Gräfin in der Badewanne.
  static final Kritzelei wanne = _bild([
    (2, 1, [(.12, .56), (.16, .74), (.26, .82), (.74, .82), (.84, .74), (.88, .56)]),
    (2, 1, [(.08, .56), (.92, .56)]),
    (0, 1, [(.28, .82), (.24, .9)]),
    (0, 1, [(.72, .82), (.76, .9)]),
    (5, 1, _bogen((.42, .4), .1, .12)),
    (4, 1, [(.32, .3), (.3, .17), (.37, .24), (.42, .14), (.47, .24), (.54, .17), (.52, .3)]),
    (0, 1, [(.39, .38), (.392, .382)]),
    (0, 1, [(.46, .38), (.462, .382)]),
    (1, 0, _bogen((.425, .43), .04, .03, .2, 1.8)),
    (5, 1, [(.52, .5), (.62, .42), (.66, .32)]),
    (2, 0, _bogen((.7, .5), .035, .035)),
    (2, 0, _bogen((.78, .44), .025, .025)),
    (2, 0, _bogen((.24, .49), .04, .04)),
    (2, 0, _zickzack(.24, .64, .5, .08, 9)),
  ]);

  /// Daraus wird ein Huhn im Ruderboot.
  static final Kritzelei boot = _bild([
    (5, 1, [(.1, .54), (.2, .74), (.78, .74), (.92, .54), (.1, .54)]),
    (4, 1, [(.34, .54), (.3, .4), (.38, .32), (.5, .36), (.62, .3), (.66, .42), (.6, .54)]),
    (4, 1, _bogen((.36, .25), .075, .085)),
    (1, 1, [(.3, .17), (.31, .09), (.35, .14), (.38, .07), (.41, .14), (.44, .1), (.42, .18)]),
    (4, 1, [(.285, .25), (.22, .28), (.29, .3)]),
    (0, 1, [(.34, .23), (.342, .232)]),
    (0, 1, [(.56, .46), (.84, .88)]),
    (2, 1, [(.02, .8), (.12, .76), (.22, .81), (.32, .76), (.42, .81), (.52, .76), (.62, .81), (.72, .76), (.84, .81), (.97, .76)]),
    (2, 0, [(.1, .9), (.2, .87), (.3, .91), (.4, .87)]),
  ]);

  /// Und am Ende ein Pinguin auf dem Mond.
  static final Kritzelei mond = _bild([
    (4, 1, _bogen((.5, 1.02), .52, .4, 2, 4)),
    (4, 0, _bogen((.26, .84), .06, .03)),
    (4, 0, _bogen((.74, .8), .05, .025)),
    (4, 0, _bogen((.5, .92), .07, .03)),
    (0, 1, _bogen((.5, .42), .15, .21)),
    (0, 1, _bogen((.5, .2), .09, .09)),
    (0, 0, _bogen((.5, .46), .085, .14)),
    (0, 1, [(.36, .34), (.26, .5), (.35, .46)]),
    (0, 1, [(.64, .34), (.76, .24), (.66, .44)]),
    (4, 1, [(.46, .21), (.5, .26), (.54, .21), (.46, .21)]),
    (0, 1, [(.465, .17), (.467, .172)]),
    (0, 1, [(.535, .17), (.537, .172)]),
    (1, 1, [(.42, .63), (.36, .66), (.46, .66)]),
    (1, 1, [(.58, .63), (.64, .66), (.54, .66)]),
    for (final (x, y) in const [(.14, .16), (.84, .12), (.16, .46), (.86, .52)]) ...[(2, 0, [(x - .03, y), (x + .03, y)]), (2, 0, [(x, y - .03), (x, y + .03)])],
  ]);

  /// Ein Dackel an der Leine.
  static final Kritzelei dackel = _bild([
    (5, 1, [(.2, .52), (.24, .42), (.7, .42), (.76, .5), (.74, .6), (.24, .6), (.2, .52)]),
    (5, 1, [(.72, .46), (.78, .3), (.88, .32), (.94, .4), (.84, .44), (.76, .5)]),
    (5, 1, [(.79, .31), (.74, .42), (.8, .4)]),
    (5, 1, [(.3, .6), (.3, .72)]),
    (5, 1, [(.38, .6), (.38, .72)]),
    (5, 1, [(.62, .6), (.62, .72)]),
    (5, 1, [(.7, .6), (.7, .72)]),
    (5, 1, [(.21, .5), (.12, .36)]),
    (0, 1, [(.87, .36), (.872, .362)]),
    (1, 0, [(.76, .47), (.6, .16), (.4, .1)]),
  ]);

  /// Eine Wurst mit Beinen.
  static final Kritzelei wurst = _bild([
    (1, 1, [(.14, .5), (.2, .4), (.8, .38), (.88, .48), (.82, .58), (.2, .6), (.14, .5)]),
    (1, 0, [(.3, .44), (.34, .54)]),
    (1, 0, [(.48, .43), (.52, .53)]),
    (1, 0, [(.66, .42), (.7, .52)]),
    (0, 1, [(.28, .6), (.24, .76), (.18, .76)]),
    (0, 1, [(.7, .58), (.74, .76), (.82, .76)]),
    (0, 1, [(.78, .45), (.782, .452)]),
    (0, 0, [(.8, .52), (.85, .5)]),
  ]);

  /// Ein Unterseeboot.
  static final Kritzelei uboot = _bild([
    (2, 1, [(.1, .56), (.2, .42), (.8, .42), (.92, .56), (.8, .7), (.2, .7), (.1, .56)]),
    (2, 1, [(.42, .42), (.44, .28), (.6, .28), (.62, .42)]),
    (0, 1, [(.54, .28), (.54, .14), (.64, .14)]),
    (2, 1, [(.3, .56), (.34, .52), (.38, .56), (.34, .6), (.3, .56)]),
    (2, 1, [(.48, .56), (.52, .52), (.56, .56), (.52, .6), (.48, .56)]),
    (2, 1, [(.66, .56), (.7, .52), (.74, .56), (.7, .6), (.66, .56)]),
    (2, 0, [(.04, .84), (.2, .8), (.36, .85), (.52, .8), (.68, .85), (.84, .8), (.96, .84)]),
  ]);

  /// Ein Kuchen auf Rädern.
  static final Kritzelei kuchen = _bild([
    (4, 1, [(.16, .4), (.84, .4), (.82, .66), (.18, .66), (.16, .4)]),
    (1, 1, [(.16, .42), (.26, .5), (.36, .42), (.46, .5), (.56, .42), (.66, .5), (.76, .42), (.84, .48)]),
    (3, 1, [(.34, .4), (.34, .24)]),
    (3, 1, [(.5, .4), (.5, .22)]),
    (3, 1, [(.66, .4), (.66, .24)]),
    (4, 1, [(.34, .2), (.342, .16)]),
    (4, 1, [(.5, .18), (.502, .14)]),
    (4, 1, [(.66, .2), (.662, .16)]),
    (0, 1, [(.24, .76), (.3, .68), (.38, .76), (.3, .84), (.24, .76)]),
    (0, 1, [(.62, .76), (.7, .68), (.76, .76), (.7, .84), (.62, .76)]),
  ]);

  /// Ein Bogen um [m], von [von] bis [bis] in Vierteldrehungen.
  static List<(double, double)> _bogen((double, double) m, double rx, double ry, [double von = 0, double bis = 4]) => [for (var i = 0; i <= 16; i++) (m.$1 + rx * math.cos((von + (bis - von) * i / 16) * math.pi / 2), m.$2 + ry * math.sin((von + (bis - von) * i / 16) * math.pi / 2))];

  /// Schraffur, wie man sie schnell hinwirft.
  static List<(double, double)> _zickzack(double x, double y, double b, double h, int n) => [for (var i = 0; i <= n; i++) (x + b * i / n, i.isEven ? y : y + h)];

  static Kritzelei _bild(List<(int, int, List<(double, double)>)> striche) => Kritzelei([
    for (final (f, d, p) in striche) (farbe: f, dick: d, punkte: [for (final (x, y) in p) Offset(x, y)]),
  ]);

  @override
  Widget build(BuildContext context) {
    final n = koepfe.length, bilder = weg(n), b = breite / n, blatt = math.min(b * 0.92, 190.0);
    return SizedBox(
      width: breite,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < n; i++)
            SizedBox(
              width: b,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(angle: const [-0.05, 0.04, -0.03, 0.06][i % 4], child: CustomPaint(size: Size.square(blatt), painter: Blockmaler(bilder[i]))),
                  CustomPaint(size: Size(18, blatt * 0.1), painter: const _Zipfel()),
                  koepfe[i],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Der Zipfel, der von einem Blatt zu dem Kopf darunter zeigt.
class _Zipfel extends CustomPainter {
  const _Zipfel();
  @override
  void paint(Canvas c, Size s) => c.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width * 0.4, s.height)
      ..close(),
    Paint()..color = const Color(0xFFFBF7EC),
  );
  @override
  bool shouldRepaint(_Zipfel alt) => false;
}
