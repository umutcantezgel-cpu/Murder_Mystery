import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../geraet/tiefe.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';

/// Seite, auf der jemand groß im Raum steht: am Handy und Tablet oben, davor Marke und Titel,
/// darunter der Inhalt; am PC rechts neben Titelspalte und Inhalt.
///
/// Ohne [figur] ist es ein gewöhnlicher [MRahmen].
class NachtSeite extends StatelessWidget {
  const NachtSeite({
    super.key,
    required this.child,
    this.figur,
    this.marke,
    this.titel,
    this.schriftzug,
    this.untertitel,
    this.kopf,
    this.linkeSpalte,
    this.aktionen = const [],
    this.hoehe = 0.4,
    this.figurAmPc = true,
  });

  final Widget child;

  /// Wer im Raum steht ([Buesten], `Plakatfiguren`): füllt den Platz, unten bündig.
  final Widget? figur;
  final String? marke;
  final String? titel;

  /// Statt [titel] der Schriftzug einer Akte.
  final Widget? schriftzug;
  final String? untertitel;
  final Widget? kopf;
  final Widget? linkeSpalte;
  final List<Widget> aktionen;

  /// Anteil der Bildhöhe, den die Figur hochkant bekommt.
  final double hoehe;

  /// Bleibt am PC Platz für die Figur? Aus, wenn der Inhalt die ganze Breite braucht.
  final bool figurAmPc;

  @override
  Widget build(BuildContext context) => MRahmen.doppelseite(context) ? _breit(context) : _hochkant(context);

  Widget _breit(BuildContext context) {
    final f = figur;
    final s = MSchrift.von(context);
    final zug = schriftzug;
    final spalte = zug == null
        ? linkeSpalte
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
              const SizedBox(height: 12),
              if (marke != null) Text(marke!, style: s.marke),
              const SizedBox(height: MMass.s8),
              zug,
              if (untertitel != null) ...[const SizedBox(height: MMass.s12), Text(untertitel!, style: s.leise.copyWith(fontSize: 18))],
              if (linkeSpalte != null) ...[const SizedBox(height: MMass.s24), linkeSpalte!],
            ],
          );
    final mitFigur = f != null && figurAmPc;
    return MRahmen(
      marke: zug == null ? marke : null,
      titel: zug == null ? titel : null,
      untertitel: zug == null ? untertitel : null,
      linkeSpalte: spalte,
      aktionen: aktionen,
      kopf: mitFigur ? null : kopf,
      buehne: mitFigur,
      scroll: !mitFigur,
      child: !mitFigur
          ? child
          : LayoutBuilder(
              builder: (context, box) {
                final figurBreite = (box.maxWidth * 0.6).clamp(300.0, 720.0).clamp(0.0, box.maxHeight * 0.92);
                // Der Inhalt liest sich über der Schulter der Figur, nicht über ihrem Gesicht.
                final inhalt = (box.maxWidth - figurBreite * 0.78).clamp(420.0, 640.0);
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      right: -figurBreite * 0.06,
                      bottom: 0,
                      width: figurBreite,
                      height: figurBreite,
                      child: BuestenAuslauf(child: f),
                    ),
                    Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: inhalt,
                        child: RollFlaeche(
                          padding: const EdgeInsets.fromLTRB(MMass.s8, MMass.s32, MMass.s24, MMass.s32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (kopf != null) ...[kopf!, const SizedBox(height: MMass.s16)],
                              child,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _hochkant(BuildContext context) {
    final f = figur;
    if (f == null && schriftzug == null) {
      return MRahmen(marke: marke, titel: titel, untertitel: untertitel, kopf: kopf, linkeSpalte: linkeSpalte, aktionen: aktionen, child: child);
    }
    final s = MSchrift.von(context);
    final bild = MediaQuery.sizeOf(context);
    final hoch = f == null ? 0.0 : (bild.height * hoehe).clamp(170.0, 470.0).roundToDouble();
    // Titel und Marke stehen auf dem dunklen Auslauf über den Schultern der Figur.
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
        const SizedBox(height: 10),
        if (marke != null) Text(marke!, style: s.marke.copyWith(shadows: _schatten)),
        const SizedBox(height: 2),
        schriftzug ??
            MGanzeWorte(
              titel ?? '',
              stil: s.titel.copyWith(fontSize: bild.width > 600 || (titel ?? '').length < 10 ? 64 : 46, shadows: _schatten),
              minimum: 24,
            ),
        if (untertitel != null) ...[const SizedBox(height: MMass.s8), Text(untertitel!, style: s.leise)],
      ],
    );
    return MRahmen(
      aktionen: aktionen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              if (f != null)
                Positioned(
                  left: -MMass.s20,
                  right: -MMass.s20,
                  top: -MMass.s12,
                  height: hoch + MMass.s12,
                  child: BuestenAuslauf(child: f),
                ),
              Padding(
                padding: EdgeInsets.only(top: f == null ? 0 : hoch * 0.74),
                child: text,
              ),
            ],
          ),
          const SizedBox(height: MMass.s20),
          if (kopf != null) ...[kopf!, const SizedBox(height: MMass.s16)],
          if (linkeSpalte != null) ...[linkeSpalte!, const SizedBox(height: MMass.s24)],
          child,
        ],
      ),
    );
  }

  static final _schatten = [Shadow(color: Colors.black.withValues(alpha: 0.7), blurRadius: 14)];
}

/// Lässt eine Figur nach unten im Dunkel des Raums verschwinden. Wechselt sie, tritt die neue auf.
class BuestenAuslauf extends StatelessWidget {
  const BuestenAuslauf({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      // Der letzte Streifen fällt weg, sonst bliebe die Kante der Maske als Linie stehen.
      child: ClipRect(
        clipper: const _OhneKante(),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Color(0x00FFFFFF)],
            stops: [0, 0.58, 0.98],
          ).createShader(r),
          child: AnimatedSwitcher(
            duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 520),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (kind, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.14, 0), end: Offset.zero).animate(a),
                child: kind,
              ),
            ),
            layoutBuilder: (jetzt, frueher) => Stack(fit: StackFit.expand, children: [...mVorher(jetzt, frueher), ?jetzt]),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _OhneKante extends CustomClipper<Rect> {
  const _OhneKante();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height - 3);

  @override
  bool shouldReclip(_OhneKante alt) => false;
}

/// Eine bis drei Personen als große Büsten: die erste vorn in der Mitte, die übrigen halb dahinter
/// im Dunkel. Füllt den Platz und steht unten auf.
class Buesten extends StatelessWidget {
  const Buesten(this.looks, {super.key, this.tiefe = false, this.verdeckt = const {}});

  final List<LookDef> looks;

  /// Von diesen ist nur der Schattenriss zu sehen (in der Sammlung, bis die erste Karte da ist).
  final Set<LookDef> verdeckt;

  static const schatten = ColorFilter.mode(Color(0xFF0C0706), BlendMode.srcIn);

  /// Verschiebt die Ebenen beim Kippen des Geräts. Nur für Seiten, die nicht den ganzen Abend offen sind.
  final bool tiefe;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final (w, h) = (box.maxWidth, box.maxHeight);
      final hinten = looks.skip(1).take(2).toList();
      final gross = h.clamp(0.0, w * (hinten.isEmpty ? 1.0 : 0.66));
      final klein = gross * 0.72;
      Widget bueste(LookDef look, double g, double mitte) {
        final person = Portrait(look: look, size: g, background: false);
        return Positioned(
          left: mitte - g / 2,
          bottom: 0,
          child: verdeckt.contains(look) ? ColorFiltered(colorFilter: schatten, child: person) : person,
        );
      }

      // Allein steht die Figur am Handy rechts von der Mitte: Links beginnt der Titel.
      final vorn = Stack(clipBehavior: Clip.none, children: [bueste(looks.first, gross, hinten.isEmpty ? w * 0.56 : w * 0.5)]);
      final dahinter = hinten.isEmpty
          ? null
          : ColorFiltered(
              colorFilter: ColorFilter.mode(MFarben.von(context).grund.withValues(alpha: 0.5), BlendMode.srcATop),
              child: Stack(clipBehavior: Clip.none, children: [bueste(hinten.first, klein, w * 0.17), if (hinten.length > 1) bueste(hinten[1], klein, w * 0.83)]),
            );
      if (!tiefe) return Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [?dahinter, vorn]);
      return TiefenBuehne(
        ebenen: [
          if (dahinter != null) TiefenEbene(weite: 7, child: dahinter),
          TiefenEbene(weite: -12, child: vorn),
        ],
      );
    },
  );
}
