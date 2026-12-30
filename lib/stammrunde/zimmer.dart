import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'pokal.dart';
import 'stand.dart';
import 'zimmermaler.dart';

/// Willibald Zwirn, der Schriftführer.
const zwirnLook = LookDef(coat: '#5a4632', skin: '#ecc9a6', hair: '#b9b4aa', hat: 'none', build: 'slim', outfit: 'suit', gender: 'm', clothing: 'graubraune Weste, Fliege, Ärmelschoner', feature: 'runde Brille, schmaler Schnurrbart, Stift hinter dem Ohr');

/// Das Hinterzimmer mit allen, die da sind. Der Pokal steht vor der Person, die ihn hat.
class Hinterzimmer extends StatelessWidget {
  const Hinterzimmer({super.key, required this.da, required this.leute, required this.dinge, required this.hoehe, this.halter, this.name = '', this.pokal = true});
  final Set<Vorhaben> da;
  final List<Mitglied> leute;

  /// Kennung der Person mit dem Pokal.
  final String? halter;
  final int dinge;
  final String name;
  final double hoehe;

  /// Aus, solange der Pokal gerade unterwegs ist.
  final bool pokal;

  /// So viele passen an den Tisch.
  static const plaetze = 12;

  static const _reihe = 7;

  /// Mitte, Unterkante und Größe der Köpfe, die hintere Reihe zuerst: so werden sie auch gemalt.
  static List<({double x, double y, double g, int wer})> sitze(int n) {
    ({double x, double y, double g, int wer}) sitz(int i, int zahl, double weite, double y, double g, int wer, [double schub = 0]) => (x: 800 + (i - (zahl - 1) / 2) * weite + schub, y: y, g: g, wer: wer);
    if (n <= _reihe) {
      final weite = n < 2 ? 0.0 : math.min(200.0, 860 / (n - 1)), g = n <= 5 ? 280.0 : 254.0;
      return [for (var i = 0; i < n; i++) sitz(i, n, weite, 662, g, i)];
    }
    // Die hintere Reihe schaut durch die Lücken der vorderen.
    final vorn = (n + 1) ~/ 2, hinten = n - vorn, gleich = vorn == hinten, weite = 860 / (vorn - (gleich ? 0.5 : 1)), schub = gleich ? weite / 4 : 0.0;
    return [
      for (var i = 0; i < hinten; i++) sitz(i, hinten, weite, 560, 224, vorn + i, -schub),
      for (var i = 0; i < vorn; i++) sitz(i, vorn, weite, 666, 236, i, schub),
    ];
  }

  /// Wo der Pokal neben Platz [i] steht, in Zimmermaßen: Mitte und Unterkante.
  static Offset vorPlatz(int n, int i) {
    final s = sitze(n).where((s) => s.wer == i).firstOrNull;
    return s == null ? const Offset(800, 700) : Offset(s.x + (n <= _reihe ? 74 : 62), 700);
  }

  static const pokalBreite = 106.0;

  @override
  Widget build(BuildContext context) {
    final m = hoehe / Zimmermaler.hoehe, amTisch = da.contains(Vorhaben.stuhl), leute = this.leute.take(plaetze - (amTisch ? 1 : 0)).toList();
    final n = leute.length + (amTisch && leute.isNotEmpty ? 1 : 0), orte = sitze(n), h = leute.indexWhere((p) => p.id == halter);
    Widget kopf(LookDef look, double x, double unten, double g, PortraitStimmung stimmung) => Positioned(
      left: (x - g / 2) * m,
      top: (unten - g) * m,
      child: Portrait(look: look, size: g * m, background: false, stimmung: stimmung),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: Zimmermaler.breite * m,
        height: hoehe,
        child: AlsBild(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(child: CustomPaint(painter: Zimmermaler(da, name: name))),
              if (!amTisch || leute.isEmpty) kopf(zwirnLook, 1366, 556, 214, PortraitStimmung.freundlich),
              for (final (i, s) in orte.indexed) ...[
                if (n > _reihe && i == n ~/ 2) const Positioned.fill(child: CustomPaint(painter: Bankmaler())),
                s.wer < leute.length ? kopf(leute[s.wer].look, s.x, s.y, s.g, s.wer == h ? PortraitStimmung.freundlich : PortraitStimmung.ruhig) : kopf(zwirnLook, s.x, s.y, s.g, PortraitStimmung.freundlich),
              ],
              Positioned.fill(child: CustomPaint(painter: Tischmaler(da))),
              if (pokal)
                if (vorPlatz(n, h) case final p)
                  Positioned(
                    left: (p.dx - pokalBreite / 2) * m,
                    top: (p.dy - pokalBreite * Pokalbild.form) * m,
                    child: CustomPaint(size: Size(pokalBreite, pokalBreite * Pokalbild.form) * m, painter: Pokalmaler(dinge, h < 0 ? '' : leute[h].name)),
                  ),
              if (m > 0.5)
                for (final s in orte)
                  Positioned(
                    left: (s.x - 76) * m,
                    top: (s.y > 600 ? 728 : 696) * m,
                    width: 152 * m,
                    height: 36 * m,
                    child: _Tischkarte(s.wer < leute.length ? leute[s.wer].name : 'Zwirn'),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tischkarte extends StatelessWidget {
  const _Tischkarte(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => Center(
    child: DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xFFFBF3DF), borderRadius: BorderRadius.circular(2), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 1.5))]),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(name, maxLines: 1, style: MPapierSchrift.hand.copyWith(fontSize: 20, height: 1.1, color: MDruck.tinte))),
      ),
    ),
  );
}

/// Das Zimmer auf einer Seite: Wo Platz ist, ganz zu sehen; auf dem Handy so hoch, dass man die Gesichter erkennt, und zum
/// Schieben. [vorher] und [flug] lassen den Pokal von einer Person zur nächsten wandern.
class Zimmerblick extends StatefulWidget {
  const Zimmerblick({super.key, required this.da, required this.leute, required this.dinge, this.halter, this.name = '', this.vorher, this.flug});
  final Set<Vorhaben> da;
  final List<Mitglied> leute;
  final String? halter, vorher;
  final int dinge;
  final String name;
  final Animation<double>? flug;

  @override
  State<Zimmerblick> createState() => _ZimmerblickState();
}

class _ZimmerblickState extends State<Zimmerblick> {
  ScrollController? _rolle;

  @override
  void dispose() {
    _rolle?.dispose();
    super.dispose();
  }

  int get _anzahl => math.min(Hinterzimmer.plaetze, widget.leute.length + (widget.da.contains(Vorhaben.stuhl) && widget.leute.isNotEmpty ? 1 : 0));
  Offset _platz(String? wer) => Hinterzimmer.vorPlatz(_anzahl, widget.leute.indexWhere((p) => p.id == wer));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final b = box.maxWidth, schirm = MediaQuery.sizeOf(context).height, ganz = b >= 560;
      final h = ganz ? math.min(b * 9 / 16, schirm * 0.7) : (schirm * 0.36).clamp(230.0, 330.0), m = h / Zimmermaler.hoehe, flug = widget.flug;
      Widget zimmer = Hinterzimmer(da: widget.da, leute: widget.leute, halter: widget.halter, dinge: widget.dinge, name: widget.name, hoehe: h, pokal: flug == null);
      if (flug != null) {
        final von = widget.vorher == null ? null : _platz(widget.vorher), nach = _platz(widget.halter), gross = Hinterzimmer.pokalBreite * m;
        final wer = widget.leute.where((p) => p.id == widget.halter).firstOrNull;
        zimmer = Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            zimmer,
            AnimatedBuilder(
              animation: flug,
              builder: (context, kind) {
                final t = Curves.easeInOut.transform(flug.value), start = von ?? nach.translate(0, -760);
                // Beim ersten Mal kommt er von oben, sonst im Bogen über den Tisch. In der Mitte ist er am größten.
                final p = Offset.lerp(start, nach, t)!.translate(0, von == null ? 0 : -math.sin(t * math.pi) * 250), k = 1 + math.sin(t * math.pi) * 0.9;
                return Positioned(
                  left: p.dx * m - gross / 2,
                  top: p.dy * m - gross * Pokalbild.form,
                  child: Transform.scale(scale: k, alignment: Alignment.bottomCenter, child: kind),
                );
              },
              child: Pokalbild(dinge: widget.dinge, name: wer?.name ?? '', breite: gross),
            ),
          ],
        );
      }
      if (!ganz) {
        final x = widget.halter == null || widget.leute.every((p) => p.id != widget.halter) ? 800.0 : _platz(widget.halter).dx, weit = Zimmermaler.breite * m - b;
        _rolle ??= ScrollController(initialScrollOffset: (x * m - b / 2).clamp(0.0, math.max(0, weit)));
        zimmer = SingleChildScrollView(controller: _rolle, scrollDirection: Axis.horizontal, physics: const ClampingScrollPhysics(), child: zimmer);
      }
      return Center(child: ClipRRect(borderRadius: BorderRadius.circular(MMass.r6), child: zimmer));
    },
  );
}
