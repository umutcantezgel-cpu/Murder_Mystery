import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kino.dart';
import '../tokens.dart';
import 'm_ganze_worte.dart';
import 'm_haupttaste.dart';
import 'm_hintergrund.dart';
import 'm_rahmen.dart';
import 'roll_flaeche.dart';

/// Eine Seite als Filmszene: Das Bild füllt alles, der Text steht wie ein Untertitel im unteren
/// Drittel, die Knöpfe daneben (PC) oder darunter (Handy).
///
/// Hinter allem steht die Kulisse ([MKulisse]) oder ein eigenes [bild], davor die [figuren]. Sie
/// reichen ein Stück hinter den Text, der auf einem weichen Verlauf liegt. Ein Tipp auf das Bild
/// blättert weiter, wenn [onTippen] gesetzt ist; die Knöpfe bleiben der Weg für alle anderen.
class MFilmszene extends StatelessWidget {
  const MFilmszene({
    super.key,
    this.bild,
    this.figuren,
    this.marke,
    this.titel,
    this.oben,
    required this.text,
    this.aktionen = const [],
    this.ueberKnoepfen,
    this.onTippen,
    this.textBreite = 860,
    this.figurenTippbar = false,
    this.durchsichtig = false,
    this.bildDaneben = false,
  });

  /// Füllt die ganze Seite an Stelle der Kulisse.
  final Widget? bild;

  /// Zwischen Kopf und Text; unten verdeckt der Text einen Streifen von [ueberlappung].
  final Widget? figuren;

  final String? marke;
  final String? titel;

  /// Rechts oben (PC) oder ganz oben (Handy): wo der Abend steht.
  final Widget? oben;

  final Widget text;
  final List<Widget> aktionen;

  /// Am PC über den Knöpfen, wo sonst nichts steht, etwa die Karten auf der Hand. So bleibt der Text
  /// kurz genug, um ohne Rollen zu passen. Auf dem Handy gehört es in den [text].
  final Widget? ueberKnoepfen;
  final VoidCallback? onTippen;

  /// Breiter wird der Text am PC nicht.
  final double textBreite;

  /// Zwischen Kopf und Text gibt es etwas anzutippen; sonst gehen Tipps durch die [figuren] auf das Bild.
  final bool figurenTippbar;

  /// Die Szene liegt über etwas, das schon ein Bild ist (die Karte), und malt keinen eigenen Hintergrund.
  final bool durchsichtig;

  /// Am PC läuft das [bild] groß neben dem Text statt dahinter, etwa ein Film, den der Text begleitet.
  /// Die [figuren] liegen dann unten auf dem Bild. Auf dem Handy ändert sich nichts.
  final bool bildDaneben;

  /// So weit reichen die [figuren] hinter den Text.
  static const ueberlappung = 96.0;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final f = MFarben.von(context);
    final kopf = _kopf(context, breit);
    final daneben = bildDaneben && breit && bild != null;
    final flaeche = daneben ? _daneben(context, f, bild!) : Stack(
      fit: StackFit.expand,
      children: [
        if (bild case final b?)
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) {
                // Die Mitte des Bilds liegt über dem Text, nicht dahinter.
                final hoch = box.maxHeight * (breit ? 0.13 : 0.02), unten = box.maxHeight * (breit ? 0.17 : 0.34);
                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(left: 0, right: 0, top: -hoch, bottom: unten, child: b),
                    // Oben etwas Nacht für den Titel, unten geht das Bild in die Farbe der Akte über.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: unten - 1,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [f.grund.withValues(alpha: 0.82), f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0), f.grund],
                              stops: const [0, 0.32, 0.7, 1],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        if (onTippen != null)
          ExcludeSemantics(child: GestureDetector(key: const ValueKey('szene-tippen'), behavior: HitTestBehavior.opaque, onTap: onTippen)),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final rand = breit ? (box.maxWidth * 0.035).clamp(MMass.s32, 72.0) : MMass.s20;
              if (!breit && (box.maxHeight < 560 || MediaQuery.textScalerOf(context).scale(10) > 14)) return _eng(f, kopf, rand, box.maxHeight);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (kopf != null) Padding(padding: EdgeInsets.fromLTRB(rand, breit ? MMass.s32 : MMass.s16, rand, 0), child: kopf),
                  Expanded(
                    child: figuren == null
                        ? const SizedBox.expand()
                        : LayoutBuilder(
                            builder: (context, frei) => OverflowBox(
                              alignment: Alignment.topCenter,
                              minHeight: frei.maxHeight + ueberlappung,
                              maxHeight: frei.maxHeight + ueberlappung,
                              child: IgnorePointer(ignoring: !figurenTippbar, child: Padding(padding: EdgeInsets.symmetric(horizontal: rand), child: figuren)),
                            ),
                          ),
                  ),
                  ConstrainedBox(
                    // In einem niedrigen Fenster am PC passen so noch zwei Zeilen und drei Antworten ohne Rollen.
                    constraints: BoxConstraints(maxHeight: breit ? math.max(box.maxHeight * 0.66, math.min(468, box.maxHeight * 0.78)) : box.maxHeight * 0.64),
                    child: _Untertitel(child: breit ? _neben(rand) : _unter(rand)),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
    if (!durchsichtig) return MHintergrund(szene: true, child: flaeche);
    // In einer rollenden Umgebung nimmt sie die Höhe des Fensters.
    return LayoutBuilder(
      builder: (context, box) => box.hasBoundedHeight ? flaeche : SizedBox(height: MediaQuery.sizeOf(context).height, child: flaeche),
    );
  }

  /// Flache Seiten und sehr große Schrift: Kopf, Figuren und Text rollen zusammen, damit alles zu
  /// erreichen ist. Die Knöpfe bleiben unten stehen.
  Widget _eng(MFarben f, Widget? kopf, double rand, double hoehe) => ColoredBox(
        color: f.grund.withValues(alpha: 0.6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: RollFlaeche(
                padding: EdgeInsets.fromLTRB(rand, MMass.s16, rand, MMass.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ?kopf,
                    const SizedBox(height: MMass.s12),
                    if (figuren != null) SizedBox(height: (hoehe * 0.4).clamp(150.0, 260.0), child: IgnorePointer(ignoring: !figurenTippbar, child: ClipRect(child: figuren))),
                    text,
                  ],
                ),
              ),
            ),
            if (aktionen.isNotEmpty)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: hoehe * 0.45),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(rand, MMass.s4, rand, MMass.s16),
                  child: MFussleiste(children: aktionen),
                ),
              ),
          ],
        ),
      );

  /// Links Titel, Text und Knöpfe in einer Spalte, rechts über die volle Höhe das Bild.
  Widget _daneben(BuildContext context, MFarben f, Widget b) => LayoutBuilder(
        builder: (context, box) {
          final spalte = (box.maxWidth * 0.42).clamp(400.0, 760.0);
          final rand = (box.maxWidth * 0.035).clamp(MMass.s32, 72.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              // Hinter dem Text ist nichts als die Farbe der Akte: So liest er sich ruhig.
              Positioned(left: 0, width: spalte, top: 0, bottom: 0, child: ColoredBox(color: f.grund)),
              // Das Bild beginnt etwas vor der Spalte und läuft dort in die Farbe der Akte aus.
              Positioned(left: spalte - 40, right: 0, top: 0, bottom: 0, child: b),
              Positioned(
                left: spalte - 41,
                right: 0,
                top: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [f.grund, f.grund.withValues(alpha: 0)], stops: const [0, 0.14]),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [f.grund.withValues(alpha: 0.55), f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0), f.grund.withValues(alpha: figuren == null ? 0 : 0.86)],
                          stops: const [0, 0.14, 0.76, 1],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: spalte,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_titelzeilen(context, true) case final t?) Padding(padding: EdgeInsets.fromLTRB(rand, MMass.s32, MMass.s16, MMass.s16), child: t),
                          Expanded(child: RollFlaeche(padding: EdgeInsets.fromLTRB(rand, 0, MMass.s16, MMass.s8), child: text)),
                          if (aktionen.isNotEmpty)
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.4),
                              child: SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(rand, MMass.s12, MMass.s32, MMass.s32),
                                child: _knopfspalte(),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(MMass.s16, MMass.s32, rand, MMass.s20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (oben case final o?) Align(alignment: Alignment.centerRight, child: o),
                            Expanded(child: IgnorePointer(ignoring: !figurenTippbar, child: figuren ?? const SizedBox.expand())),
                          ],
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

  Widget? _titelzeilen(BuildContext context, bool breit) {
    if (marke == null && titel == null) return null;
    final s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (breit) ...[const MSignalstrich(), const SizedBox(height: 10)],
        if (marke case final m?) ...[Text(m, style: s.marke), if (titel != null) const SizedBox(height: MMass.s8)],
        if (titel case final t?) MGanzeWorte(t, stil: s.titel.copyWith(fontSize: breit ? 52 : 34, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)]), minimum: 22),
      ],
    );
  }

  Widget? _kopf(BuildContext context, bool breit) {
    final zeilen = _titelzeilen(context, breit);
    if (zeilen == null) return oben == null ? null : Align(alignment: Alignment.centerRight, child: oben);
    if (oben == null) return zeilen;
    return breit
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: zeilen), const SizedBox(width: MMass.s32), oben!])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [oben!, const SizedBox(height: MMass.s12), zeilen]);
  }

  /// PC: links der Text, rechts unten die Knöpfe, die Hauptaktion zuunterst.
  Widget _neben(double rand) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomLeft,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: textBreite + rand),
              child: RollFlaeche(padding: EdgeInsets.fromLTRB(rand, 0, MMass.s16, MMass.s32), child: text),
            ),
          ),
        ),
        if (aktionen.isNotEmpty)
          SizedBox(
            width: 330 + rand,
            child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(MMass.s24, 0, rand, MMass.s32), child: _knopfspalte()),
          ),
      ],
    );

  /// Die Knöpfe untereinander, davor der erklärende Satz. Die Hauptaktion steht zuunterst und so
  /// auf jeder Seite an derselben Stelle. Ohne sie bleibt ihr Platz frei: Wer rasch weiterklickt,
  /// trifft sonst „Überspringen“ oder „Zurück“.
  Widget _knopfspalte() {
    bool haupt(Widget a) => a is RahmenKnopf && (a as RahmenKnopf).hauptaktion;
    final saetze = [for (final a in aktionen) if (a.key != null && a.key == MRahmen.hinweisSchluessel) a];
    final uebrige = [for (final a in aktionen) if (!saetze.contains(a)) a];
    final knoepfe = [...uebrige.where((a) => !haupt(a)), ...uebrige.where(haupt)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ueberKnoepfen case final u?) ...[u, const SizedBox(height: MMass.s16)],
        ...saetze,
        for (final (i, k) in MHaupttaste.fuer(knoepfe).indexed) ...[if (i > 0) const SizedBox(height: MMass.s12), k],
        if (knoepfe.isNotEmpty && !knoepfe.any(haupt)) const SizedBox(height: MMass.s12 + MMass.tippflaeche),
      ],
    );
  }

  Widget _unter(double rand) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: RollFlaeche(padding: EdgeInsets.fromLTRB(rand, 0, rand, MMass.s16), child: text)),
          if (aktionen.isNotEmpty)
            Padding(padding: EdgeInsets.fromLTRB(rand, MMass.s4, rand, MMass.s16), child: MFussleiste(children: aktionen)),
        ],
      );
}

/// Der Text einer Szene auf einem Verlauf in die Farbe der Akte. Über dem Text läuft er weich aus.
class _Untertitel extends StatelessWidget {
  const _Untertitel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final g = MFarben.von(context).grund;
    return Stack(
      children: [
        Positioned.fill(
          // Der Verlauf reicht bis hinter die Ränder der sicheren Fläche.
          bottom: -80,
          child: IgnorePointer(
            child: Column(
              children: [
                SizedBox(
                  height: MFilmszene.ueberlappung,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [g.withValues(alpha: 0), g.withValues(alpha: 0.86)]),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                Expanded(child: ColoredBox(color: g.withValues(alpha: 0.86), child: const SizedBox.expand())),
              ],
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.only(top: MFilmszene.ueberlappung - 20), child: child),
      ],
    );
  }
}
