import 'package:flutter/material.dart';

import '../kino.dart';
import '../tokens.dart';
import 'm_ganze_worte.dart';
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
    this.onTippen,
    this.textBreite = 860,
    this.figurenTippbar = false,
    this.durchsichtig = false,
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
  final VoidCallback? onTippen;

  /// Breiter wird der Text am PC nicht.
  final double textBreite;

  /// Zwischen Kopf und Text gibt es etwas anzutippen; sonst gehen Tipps durch die [figuren] auf das Bild.
  final bool figurenTippbar;

  /// Die Szene liegt über etwas, das schon ein Bild ist (die Karte), und malt keinen eigenen Hintergrund.
  final bool durchsichtig;

  /// So weit reichen die [figuren] hinter den Text.
  static const ueberlappung = 96.0;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final f = MFarben.von(context);
    final kopf = _kopf(context, breit);
    final flaeche = Stack(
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
                    constraints: BoxConstraints(maxHeight: box.maxHeight * (breit ? 0.62 : 0.64)),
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

  Widget? _kopf(BuildContext context, bool breit) {
    final s = MSchrift.von(context);
    final zeilen = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (breit) ...[const MSignalstrich(), const SizedBox(height: 10)],
        if (marke case final m?) ...[Text(m, style: s.marke), if (titel != null) const SizedBox(height: MMass.s8)],
        if (titel case final t?) MGanzeWorte(t, stil: s.titel.copyWith(fontSize: breit ? 52 : 34, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)]), minimum: 22),
      ],
    );
    if (marke == null && titel == null) return oben == null ? null : Align(alignment: Alignment.centerRight, child: oben);
    if (oben == null) return zeilen;
    return breit
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: zeilen), const SizedBox(width: MMass.s32), oben!])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [oben!, const SizedBox(height: MMass.s12), zeilen]);
  }

  /// PC: links der Text, rechts unten die Knöpfe, die Hauptaktion zuoberst.
  Widget _neben(double rand) {
    bool haupt(Widget a) => a is RahmenKnopf && (a as RahmenKnopf).hauptaktion;
    final saetze = [for (final a in aktionen) if (a.key != null && a.key == MRahmen.hinweisSchluessel) a];
    final uebrige = [for (final a in aktionen) if (!saetze.contains(a)) a];
    final knoepfe = [...uebrige.where(haupt), ...uebrige.where((a) => !haupt(a))];
    return Row(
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
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(MMass.s24, 0, rand, MMass.s32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...saetze,
                  for (final (i, k) in knoepfe.indexed) ...[if (i > 0) const SizedBox(height: MMass.s12), k],
                ],
              ),
            ),
          ),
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
