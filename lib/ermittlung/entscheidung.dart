import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geschichte/schattenriss.dart' show EulenZeichen;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'kapitel.dart';

/// Eine Entscheidung. Schließen gibt es nicht: Die Geschichte wartet, und wer auf die Antwort
/// wartet, sieht einen an. Die Antworten stehen gegeneinander, am PC nebeneinander.
class WahlFenster extends StatefulWidget {
  const WahlFenster({super.key, required this.wahl, required this.onWahl, this.marke, this.look, this.nurStimme = false, this.gewaehlt, this.hinten, this.unten = const [], this.aktionen = const []});
  final Wahl wahl;

  /// Kleine Zeile über der Frage; ohne Angabe „Deine Entscheidung“.
  final String? marke;

  /// Wer auf die Antwort wartet.
  final LookDef? look;

  /// Das Nachtradio kennt man nur vom Hören: Es zeigt sein Zeichen.
  final bool nurStimme;
  final void Function(WahlOption o) onWahl;

  /// Wofür man selbst gestimmt hat, wenn eine Runde entscheidet, und wer noch dafür ist.
  final String? gewaehlt;
  final Widget? Function(WahlOption o)? hinten;
  final List<Widget> unten;
  final List<Widget> aktionen;

  @override
  State<WahlFenster> createState() => _WahlFensterState();
}

class _WahlFensterState extends State<WahlFenster> with TickerProviderStateMixin {
  late final _auftritt = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late final _fall = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  final _blick = ValueNotifier<Offset?>(null);

  /// Worauf man sich allein festgelegt hat. Von hier an gibt es kein Zurück.
  WahlOption? _fest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MBewegung.ruhig(context)) {
      _auftritt.value = 1;
    } else if (_auftritt.value == 0) {
      _auftritt.forward();
    }
  }

  @override
  void dispose() {
    _auftritt.dispose();
    _fall.dispose();
    _blick.dispose();
    super.dispose();
  }

  void _waehle(WahlOption o) {
    // In der Runde ist ein Tipp nur eine Stimme.
    if (widget.hinten != null) return widget.onWahl(o);
    if (_fest != null) return;
    Klang.instanz.spiele('stempel', laut: 0.7);
    if (MBewegung.ruhig(context)) return widget.onWahl(o);
    setState(() => _fest = o);
    _fall.forward().whenComplete(() {
      if (mounted) widget.onWahl(o);
    });
  }

  void _schau(int i, bool an, bool breit) {
    final n = widget.wahl.optionen.length;
    _blick.value = !an ? null : (breit ? Offset(n == 1 ? 0 : (i / (n - 1) * 2 - 1) * 0.9, 0.7) : const Offset(0, 0.9));
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final look = widget.look;
    final farbe = look == null ? f.akzent : sprecherFarbe(look);
    final optionen = widget.wahl.optionen;
    final karten = [for (final (i, o) in optionen.indexed) _karte(i, o, breit)];
    return MFokusFang(
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight, w = box.maxWidth;
          final mitFigur = look != null && h >= 520 && MediaQuery.textScalerOf(context).scale(10) <= 15;
          final seite = breit ? 56.0 : MMass.s20;
          final figur = breit ? math.min(h * 0.86, w * 0.6) : math.min(w * 1.2, h * 0.6);
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(center: const Alignment(0, -0.25), radius: 1.05, colors: [Color.lerp(f.grund, farbe, 0.4)!.withValues(alpha: 0.72), f.grund.withValues(alpha: 0.95)]),
                  ),
                ),
              ),
              if (mitFigur)
                Positioned(
                  left: (w - figur) / 2,
                  top: breit ? h * 0.06 : rand.top + h * 0.11,
                  child: ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: _fall,
                      builder: (context, kind) => Transform.scale(scale: 1 + 0.06 * Curves.easeOut.transform(_fall.value), child: kind),
                      child: widget.nurStimme
                          ? Padding(padding: EdgeInsets.all(figur * 0.2), child: EulenZeichen(groesse: figur * 0.6))
                          : LebendesPortrait(look: look, size: figur, stimmung: PortraitStimmung.misstrauisch, schaut: _blick, kante: farbe, accent: farbe),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: h * (breit ? 0.52 : 0.62),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment(0, breit ? 0.1 : -0.1), colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.94)])),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(seite, rand.top + (breit ? MMass.s32 : MMass.s16), seite, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: breit ? math.max(420, w * 0.34) : w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const MSignalstrich(),
                            const SizedBox(height: 10),
                            Text(widget.marke ?? L.of(context).ermittlung_entscheidung, style: s.marke),
                            const SizedBox(height: MMass.s4),
                            Semantics(
                              header: true,
                              child: MGanzeWorte(widget.wahl.frage, minimum: 20, stil: s.titel.copyWith(fontSize: _frageGroesse(breit), height: 1.02, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)])),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SingleChildScrollView(
                        clipBehavior: Clip.none,
                        padding: EdgeInsets.fromLTRB(seite, MMass.s16, seite, rand.bottom + (breit ? 44 : MMass.s20)),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1360),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (breit)
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [for (final (i, k) in karten.indexed) ...[if (i > 0) const SizedBox(width: 6), Expanded(child: k)]],
                                  ),
                                )
                              else
                                for (final (i, k) in karten.indexed) ...[if (i > 0) const SizedBox(height: MMass.s12), k],
                              ...widget.unten,
                              if (widget.aktionen.isNotEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Wrap(spacing: MMass.s12, runSpacing: MMass.s8, children: widget.aktionen)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  double _frageGroesse(bool breit) => switch (widget.wahl.frage.length) {
        > 44 => breit ? 38 : 27,
        _ => breit ? 60 : 38,
      };

  /// Von links und rechts kommen sie herein; fällt die Wahl, rutscht die andere aus dem Bild.
  Widget _karte(int i, WahlOption o, bool breit) {
    final n = widget.wahl.optionen.length;
    final seite = i * 2 < n - 1 ? -1.0 : (i * 2 > n - 1 ? 1.0 : 0.0);
    return AnimatedBuilder(
      animation: Listenable.merge([_auftritt, _fall]),
      builder: (context, kind) {
        final an = Curves.easeOutCubic.transform(((_auftritt.value - 0.16 * i) / (1 - 0.16 * (n - 1))).clamp(0.0, 1.0));
        final ab = Curves.easeInCubic.transform((_fall.value * 1.6).clamp(0.0, 1.0));
        final ich = _fest == o, fort = _fest != null && !ich;
        return Opacity(
          opacity: (an * (fort ? 1 - ab : 1)).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(seite * (1 - an) * 90, (seite == 0 ? 40 : 0) * (1 - an) + (fort ? 130 * ab : 0)),
            child: Transform.rotate(angle: fort ? seite * 0.06 * ab : 0, child: Transform.scale(scale: ich ? 1 + 0.035 * Curves.easeOutBack.transform(_fall.value.clamp(0.0, 1.0)) : 1, child: kind)),
          ),
        );
      },
      child: _Wahlkarte(
        key: ValueKey('entscheidung-${o.id}'),
        text: o.text,
        // Alle Antworten in derselben Größe: Keine soll wichtiger aussehen.
        lang: widget.wahl.optionen.any((o) => o.text.length > (breit && n > 2 ? 48 : 60)),
        breit: breit,
        // Die Schnittkanten zweier Karten laufen nebeneinanderher.
        links: i > 0,
        rechts: !breit || i < n - 1,
        fest: _fest == o || widget.gewaehlt == o.id,
        hinten: widget.hinten?.call(o),
        onSchau: (an) => _schau(i, an, breit),
        onTap: () => _waehle(o),
      ),
    );
  }
}

class _Wahlkarte extends StatefulWidget {
  const _Wahlkarte({super.key, required this.text, required this.lang, required this.breit, required this.links, required this.rechts, required this.fest, required this.hinten, required this.onSchau, required this.onTap});
  final String text;
  final bool lang, breit, links, rechts, fest;
  final Widget? hinten;
  final ValueChanged<bool> onSchau;
  final VoidCallback onTap;

  @override
  State<_Wahlkarte> createState() => _WahlkarteState();
}

class _WahlkarteState extends State<_Wahlkarte> {
  bool _an = false;

  void _setze(bool an) {
    if (an == _an) return;
    setState(() => _an = an);
    widget.onSchau(an);
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final hell = _an || widget.fest;
    final gross = widget.lang ? (widget.breit ? 23.0 : 18.5) : (widget.breit ? 28.0 : 21.0);
    return Semantics(
      button: true,
      selected: widget.fest,
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        constraints: BoxConstraints(minHeight: widget.breit ? 148 : 92),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: hell ? f.signal : f.flaecheHoch.withValues(alpha: 0.97),
          shape: _Schnitt(schraege: widget.breit ? 34 : 18, links: widget.links && widget.breit, rechts: widget.rechts, side: BorderSide(color: hell ? f.signal : Colors.white.withValues(alpha: 0.26), width: 1.4)),
          shadows: [BoxShadow(color: Colors.black.withValues(alpha: hell ? 0.6 : 0.4), blurRadius: hell ? 26 : 12, offset: const Offset(0, 8))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: _setze,
            onFocusChange: _setze,
            onHighlightChanged: _setze,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.fromLTRB(widget.links && widget.breit ? 58 : (widget.breit ? 34 : 20), widget.breit ? 26 : 16, widget.breit ? 58 : 36, widget.breit ? 28 : 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.text, style: MSchrift.von(context).erzaehler.copyWith(fontSize: gross, height: 1.25, color: hell ? f.signalAuf : f.papier)),
                  if (widget.hinten case final w?) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: w),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wie [MSchraege], nur dass sich jede Seite einzeln schneiden lässt.
class _Schnitt extends OutlinedBorder {
  const _Schnitt({super.side, required this.schraege, required this.links, required this.rechts});
  final double schraege;
  final bool links, rechts;

  @override
  Path getOuterPath(Rect r, {TextDirection? textDirection}) => Path()
    ..moveTo(r.left + (links ? schraege : 0), r.top)
    ..lineTo(r.right, r.top)
    ..lineTo(r.right - (rechts ? schraege : 0), r.bottom)
    ..lineTo(r.left, r.bottom)
    ..close();

  @override
  Path getInnerPath(Rect r, {TextDirection? textDirection}) => getOuterPath(r.deflate(side.strokeInset));

  @override
  void paint(Canvas canvas, Rect r, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.solid) canvas.drawPath(getOuterPath(r.deflate(side.width / 2)), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => _Schnitt(side: side.scale(t), schraege: schraege * t, links: links, rechts: rechts);

  @override
  OutlinedBorder copyWith({BorderSide? side}) => _Schnitt(side: side ?? this.side, schraege: schraege, links: links, rechts: rechts);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _Schnitt ? _Schnitt(side: BorderSide.lerp(a.side, side, t), schraege: a.schraege + (schraege - a.schraege) * t, links: links, rechts: rechts) : super.lerpFrom(a, t);

  @override
  bool operator ==(Object other) => other is _Schnitt && other.side == side && other.schraege == schraege && other.links == links && other.rechts == rechts;

  @override
  int get hashCode => Object.hash(side, schraege, links, rechts);
}
