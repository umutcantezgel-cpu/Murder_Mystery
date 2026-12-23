import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'party_stil.dart';

/// Eine Person als Standbild: die Büste groß im Licht ihrer Farbe, darunter Name und Rolle.
/// Antippbar, wenn [onTap] gesetzt ist.
class PersonenKachel extends StatefulWidget {
  const PersonenKachel({
    super.key,
    required this.look,
    required this.name,
    this.dazu,
    this.farbe,
    required this.breite,
    this.marke,
    this.gewaehlt = false,
    this.gedimmt = false,
    this.erledigt = false,
    this.erledigtText,
    this.onTap,
    this.verhaeltnis = 1.24,
  });

  final LookDef look;
  final String name;
  final String? dazu;
  final Color? farbe;
  final double breite;

  /// Kleines schräges Feld oben links („Pflicht“, „Nr. 02“).
  final String? marke;
  final bool gewaehlt;

  /// Zurückgenommen, solange eine andere Person gewählt ist.
  final bool gedimmt;
  final bool erledigt;

  /// Was der Haken für den Bildschirmleser heißt.
  final String? erledigtText;
  final VoidCallback? onTap;

  /// Höhe zu Breite bei normaler Schrift.
  final double verhaeltnis;

  @override
  State<PersonenKachel> createState() => _PersonenKachelState();
}

class _PersonenKachelState extends State<PersonenKachel> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final f = context.farben;
    final farbe = w.farbe ?? f.akzent;
    final skala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
    final hoehe = w.breite * w.verhaeltnis + 70 * (skala - 1);
    final gross = w.breite > 210;
    final kachel = AnimatedContainer(
      duration: MBewegung.schnell(context),
      width: w.breite,
      height: hoehe,
      clipBehavior: Clip.hardEdge,
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: w.gewaehlt ? f.signal : (_nah && w.onTap != null ? f.papier : Colors.white.withValues(alpha: 0.14)),
          width: w.gewaehlt ? 4 : (_nah && w.onTap != null ? 2 : 1),
        ),
      ),
      decoration: BoxDecoration(
        gradient: RadialGradient(center: const Alignment(0, -0.25), radius: 0.95, colors: [Color.lerp(f.flaecheHoch, farbe, 0.62)!, Color.lerp(f.flaeche, farbe, 0.16)!, f.grund]),
        boxShadow: [
          if (w.gewaehlt) BoxShadow(color: f.signal.withValues(alpha: 0.5), blurRadius: 34) else const BoxShadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: OverflowBox(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: w.breite * 0.05),
                child: AnimatedScale(
                  scale: _nah && w.onTap != null ? 1.05 : 1,
                  duration: MBewegung.schnell(context),
                  child: Portrait(look: w.look, size: math.max(w.breite * 1.06, w.breite * w.verhaeltnis * 0.84), background: false, accent: farbe),
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.1), f.grund.withValues(alpha: 0.94)],
                stops: const [0, 0.5, 0.82],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: EdgeInsets.fromLTRB(gross ? 16 : 11, 8, gross ? 14 : 9, gross ? 14 : 10),
              child: SingleChildScrollView(
                reverse: true,
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(w.name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: gross ? 27 : 21, height: 1.05)),
                    if (w.dazu case final d? when d.isNotEmpty) MGanzeWorte(d, stil: MPapierSchrift.leise.copyWith(fontSize: gross ? 16 : 14, height: 1.25)),
                  ],
                ),
              ),
            ),
          ),
          // Zurückgenommen heißt dunkler, nicht durchsichtig: Dahinter steht oft ein Bild.
          IgnorePointer(
            child: AnimatedOpacity(
              duration: MBewegung.schnell(context),
              opacity: w.gedimmt ? 0.62 : 0,
              child: ColoredBox(color: f.grund),
            ),
          ),
          if (w.marke case final m?)
            Align(
              alignment: Alignment.topLeft,
              child: DecoratedBox(
                decoration: ShapeDecoration(color: w.gewaehlt ? f.signal : f.grund.withValues(alpha: 0.82), shape: const MSchraege(schraege: 8)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(9, 3, 16, 4),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.4,
                    child: Text(m, style: MRohSchrift.knopf.copyWith(fontSize: 14, color: w.gewaehlt ? f.signalAuf : f.akzent)),
                  ),
                ),
              ),
            ),
          if (w.erledigt)
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.check_circle, size: 28, color: f.akzent, semanticLabel: w.erledigtText),
              ),
            ),
        ],
      ),
    );
    // Name und Rolle liegen in einer Rollfläche und kämen sonst nicht mit in den Namen des Knopfes.
    return Semantics(
      container: true,
      button: w.onTap != null,
      selected: w.gewaehlt ? true : null,
      label: [w.name, ?w.dazu, ?w.marke, if (w.erledigt) ?w.erledigtText].where((t) => t.isNotEmpty).join(', ').replaceAll('\n', ', '),
      onTap: w.onTap,
      excludeSemantics: true,
      child: w.onTap == null
          ? kachel
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: w.onTap,
                onHover: (an) => setState(() => _nah = an),
                onFocusChange: (an) => setState(() => _nah = an),
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                child: kachel,
              ),
            ),
    );
  }
}

/// Kacheln nebeneinander, so viele, wie bequem passen. [bauen] bekommt die Breite einer Kachel.
class PersonenGitter extends StatelessWidget {
  const PersonenGitter({super.key, required this.anzahl, required this.bauen, this.wunsch, this.hoechstens = 6, this.abstand = MMass.s12, this.mittig = false});

  final int anzahl;
  final Widget Function(BuildContext context, int nr, double breite) bauen;

  /// Gewünschte Breite einer Kachel; ohne Angabe 156 (Handy) oder 196 (PC).
  final double? wunsch;
  final int hoechstens;
  final double abstand;
  final bool mittig;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final skala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
      final ziel = (wunsch ?? (box.maxWidth > 700 ? 196 : 156)) * (1 + (skala - 1) * 0.7);
      var spalten = ((box.maxWidth + abstand) / (ziel + abstand)).round().clamp(1, hoechstens);
      // Lieber eine volle Reihe etwas kleinerer Kacheln als eine einzelne in der zweiten.
      if (anzahl > spalten && anzahl <= hoechstens && (box.maxWidth + abstand) / anzahl - abstand >= ziel * 0.7) spalten = anzahl;
      final breite = ((box.maxWidth - abstand * (spalten - 1)) / spalten).floorToDouble().clamp(0.0, ziel * 1.45);
      return Wrap(
        alignment: mittig ? WrapAlignment.center : WrapAlignment.start,
        spacing: abstand,
        runSpacing: abstand,
        children: [for (var i = 0; i < anzahl; i++) bauen(context, i, breite)],
      );
    },
  );
}

/// Eine Person mit dem, was gerade zu ihr gehört: links groß die Büste im Licht ihrer Farbe,
/// rechts Name, Zusatz und [child]. Schmal steht ein kleines Bild neben dem Namen.
class Personentafel extends StatelessWidget {
  const Personentafel({
    super.key,
    required this.look,
    required this.name,
    this.farbe,
    this.dazu,
    this.marke,
    this.erledigt = false,
    this.erledigtText,
    this.nebenAb = 330,
    required this.child,
  });

  final LookDef look;
  final String name;
  final Color? farbe;
  final String? dazu;

  /// Kleine Zeile über dem Namen („Pflicht“).
  final String? marke;
  final bool erledigt;

  /// Was der Haken heißt; steht neben dem Namen.
  final String? erledigtText;

  /// Schmaler als das (bei normaler Schrift) steht [child] unter der Person über die ganze Breite.
  final double nebenAb;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    final licht = farbe ?? f.akzent;
    return LayoutBuilder(
      builder: (context, box) {
        final skala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
        final eng = box.maxWidth < nebenAb * skala;
        final bild = (box.maxWidth * 0.34).clamp(112.0, 190.0);
        final kopf = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (marke case final m?) Text(m, style: context.schrift.marke),
            MGanzeWorte(name, stil: context.schrift.ueberschrift.copyWith(fontSize: 25, height: 1.08)),
            if (dazu case final d? when d.isNotEmpty) MGanzeWorte(d, stil: context.schrift.leise),
            if (erledigt)
              Padding(
                padding: const EdgeInsets.only(top: MMass.s4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 19, color: f.akzent),
                    if (erledigtText case final e?) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(e, style: context.schrift.maschine.copyWith(fontSize: 15, color: f.akzent)),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
        final inhalt = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            eng
                ? Row(
                    children: [
                      MPortrait(look: look, groesse: box.maxWidth < 300 ? 58 : 84, akzent: licht),
                      const SizedBox(width: MMass.s12),
                      Expanded(child: kopf),
                    ],
                  )
                : kopf,
            const SizedBox(height: MMass.s12),
            child,
          ],
        );
        return ClipRect(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: f.flaeche.withValues(alpha: 0.88),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Stack(
              children: [
                if (!eng)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: bild * 1.12,
                    child: ExcludeSemantics(
                      child: LayoutBuilder(
                        // Bei langem Inhalt steht die Person oben neben ihrem Namen statt unten aus dem Bild.
                        builder: (context, platz) {
                          final lang = platz.maxHeight > bild * 2;
                          final bueste = Portrait(look: look, size: bild * 1.16, background: false, accent: licht);
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: lang ? Alignment(-0.1, bild * 1.2 / platz.maxHeight - 1) : const Alignment(-0.1, 0.35),
                                radius: 0.95,
                                colors: [Color.lerp(f.flaecheHoch, licht, 0.8)!, Color.lerp(f.flaeche, licht, 0.22)!, f.flaeche.withValues(alpha: 0)],
                              ),
                            ),
                            child: OverflowBox(
                              minWidth: 0,
                              minHeight: 0,
                              maxWidth: bild * 1.3,
                              maxHeight: bild * 1.3,
                              alignment: lang ? Alignment.topCenter : Alignment.bottomCenter,
                              child: lang
                                  ? ShaderMask(
                                      blendMode: BlendMode.dstIn,
                                      shaderCallback: (r) => const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        stops: [0.72, 1],
                                        colors: [Colors.white, Color(0x00FFFFFF)],
                                      ).createShader(r),
                                      child: bueste,
                                    )
                                  : bueste,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: eng ? 0 : bild * 1.08, minWidth: double.infinity),
                  child: Padding(padding: EdgeInsets.fromLTRB(eng ? MMass.s16 : bild + MMass.s16, MMass.s16, MMass.s16, MMass.s12), child: inhalt),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Etwas ohne Gesicht als Kachel, so groß wie die Person daneben: sein Zeichen groß im Licht der
/// Akte (Orte im Streifzug, Züge in „Dein Moment“). Ohne [onTap] liegt sie im Dunkel; [gesperrt]
/// nennt dann den Grund.
class ZeichenKachel extends StatefulWidget {
  const ZeichenKachel({
    super.key,
    required this.name,
    this.unter,
    required this.icon,
    required this.breite,
    this.verhaeltnis = 1.36,
    this.gewaehlt = false,
    this.gesperrt,
    this.liegend = false,
    this.onTap,
  });

  final String name;
  final String? unter;
  final IconData icon;
  final double breite;

  /// Höhe zu Breite bei normaler Schrift.
  final double verhaeltnis;
  final bool gewaehlt;
  final String? gesperrt;

  /// Zeichen und Name nebeneinander, für eine Kachel je Zeile.
  final bool liegend;
  final VoidCallback? onTap;

  @override
  State<ZeichenKachel> createState() => _ZeichenKachelState();
}

class _ZeichenKachelState extends State<ZeichenKachel> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final f = context.farben;
    final frei = w.onTap != null;
    final hell = w.gewaehlt || (_nah && frei);
    final skala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
    final symbol = Icon(
      w.icon,
      size: 52,
      color: w.gewaehlt ? f.papier : f.akzentHell,
      shadows: [Shadow(color: (w.gewaehlt ? f.signal : f.akzent).withValues(alpha: 0.8), blurRadius: 24)],
    );
    final worte = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzeWorte(w.name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 18, height: 1.05)),
        if (w.gesperrt ?? w.unter case final u? when u.isNotEmpty)
          Text(u, maxLines: w.liegend ? null : 2, overflow: w.liegend ? null : TextOverflow.ellipsis, style: MPapierSchrift.leise.copyWith(fontSize: 14, height: 1.2)),
      ],
    );
    return Semantics(
      button: true,
      selected: w.gewaehlt ? true : null,
      enabled: frei,
      child: AnimatedOpacity(
        duration: MBewegung.schnell(context),
        opacity: frei ? 1 : 0.5,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: w.onTap,
            onHover: (an) => setState(() => _nah = an),
            onFocusChange: (an) => setState(() => _nah = an),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: AnimatedContainer(
              duration: MBewegung.schnell(context),
              width: w.breite,
              height: w.liegend ? null : w.breite * w.verhaeltnis + 70 * (skala - 1),
              constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
              padding: EdgeInsets.fromLTRB(11, w.liegend ? 10 : 12, 9, 10),
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: w.gewaehlt ? f.signal : (hell ? f.papier : Colors.white.withValues(alpha: 0.14)), width: w.gewaehlt ? 4 : (hell ? 2 : 1)),
              ),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(w.liegend ? -0.8 : 0, w.liegend ? 0 : -0.45),
                  radius: w.liegend ? 1.6 : 0.95,
                  colors: [Color.lerp(f.flaecheHoch, w.gewaehlt ? f.signal : f.akzent, w.gewaehlt ? 0.72 : 0.34)!, f.flaeche, f.grund],
                ),
                boxShadow: [if (w.gewaehlt) BoxShadow(color: f.signal.withValues(alpha: 0.45), blurRadius: 26)],
              ),
              child: w.liegend
                  ? Row(
                      children: [
                        SizedBox(width: 46, height: 46, child: FittedBox(child: symbol)),
                        const SizedBox(width: MMass.s12),
                        Expanded(child: worte),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: FittedBox(fit: BoxFit.scaleDown, child: symbol),
                        ),
                        const SizedBox(height: MMass.s8),
                        worte,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
