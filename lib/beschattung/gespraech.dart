import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'auftrag.dart';

/// Ein Gespräch, Zeile für Zeile, wie im Film: links das Gegenüber, rechts der eigene Detektiv, darunter steht,
/// was gesagt wird. Wer redet, steht im Licht.
class Szenengespraech extends StatefulWidget {
  const Szenengespraech({super.key, required this.zeilen, required this.leute, this.ich, required this.onFertig, this.stimmen, this.marke, this.letzterKnopf, this.onZurueck});

  final List<Zeile> zeilen;
  final Map<String, ({String name, LookDef look})> leute;
  /// Der eigene Detektiv. Ohne ihn ist nur das Gegenüber zu sehen.
  final LookDef? ich;
  final VoidCallback onFertig;

  /// Liest jede Zeile vor, sobald sie dasteht.
  final Szenenstimmen? stimmen;
  final String? marke, letzterKnopf;
  final VoidCallback? onZurueck;

  @override
  State<Szenengespraech> createState() => _SzenengespraechState();
}

class _SzenengespraechState extends State<Szenengespraech> {
  int _nr = 0;

  Zeile get _zeile => widget.zeilen[_nr];
  bool get _letzte => _nr + 1 >= widget.zeilen.length;

  void _sprich() => widget.stimmen?.sprich(_zeile.wer, _zeile.text);

  @override
  void initState() {
    super.initState();
    _sprich();
  }

  @override
  void dispose() {
    widget.stimmen?.still();
    super.dispose();
  }

  void _weiter() {
    if (_letzte) return widget.onFertig();
    setState(() => _nr++);
    _sprich();
  }

  /// Wer gerade im Bild ist: Spricht der Detektiv oder das Spiel, bleibt stehen, wer zuletzt da war.
  String? get _imBild {
    for (var i = _nr; i >= 0; i--) {
      if (widget.leute.containsKey(widget.zeilen[i].wer)) return widget.zeilen[i].wer;
    }
    return widget.zeilen.map((z) => z.wer).where(widget.leute.containsKey).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context), z = _zeile, wer = _imBild, person = widget.leute[wer], ich = widget.ich;
    final name = z.wer == 'ich' ? l.beschattung_du : widget.leute[z.wer]?.name;
    return MFokusFang(
      onZurueck: widget.onZurueck,
      child: MFilmszene(
        marke: widget.marke,
        onTippen: _weiter,
        textBreite: 940,
        figuren: person == null && ich == null
            ? null
            : Filmpaar(
                gegenueber: person?.look,
                wer: wer,
                ich: ich,
                ersterHell: z.wer == wer,
                zweiterHell: z.wer == 'ich',
                stimme: widget.stimmen,
                spricht: () => widget.stimmen?.redet(z.wer, z.text) ?? true,
              ),
        text: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (name != null) Text(name, style: t.zwischentitel.copyWith(color: z.wer == 'ich' ? f.papier : f.akzentHell)),
            const SizedBox(height: MMass.s4),
            Semantics(
              liveRegion: true,
              child: Text(
                z.text,
                key: ValueKey(_nr),
                style: MRohSchrift.erzaehler.copyWith(
                  color: name == null ? f.papierLeise : f.papier,
                  fontSize: breit ? 25 : 20,
                  height: 1.38,
                  fontStyle: name == null ? MKlareSchrift.kursive : FontStyle.normal,
                  shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)],
                ),
              ),
            ),
          ],
        ),
        aktionen: [
          if (widget.onZurueck != null && _nr == 0) MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: widget.onZurueck),
          MKnopf(key: const ValueKey('gespraech-weiter'), text: _letzte ? widget.letzterKnopf ?? l.beschattung_weiter : l.beschattung_weiter, icon: Icons.chevron_right_rounded, ganzeWorte: true, taste: 'E', onPressed: _weiter),
        ],
      ),
    );
  }
}

/// Zwei Büsten unten im Bild: links das Gegenüber, rechts der eigene Detektiv. Fehlt einer, steht der andere allein da.
class Filmpaar extends StatelessWidget {
  const Filmpaar({super.key, required this.gegenueber, required this.wer, required this.ich, required this.ersterHell, required this.zweiterHell, this.stimme, this.spricht});

  final LookDef? gegenueber, ich;

  /// Kennung des Gegenübers. Ändert sie sich, blendet das Gesicht über.
  final String? wer;

  /// Wer im Licht steht. Mit [spricht] bewegt er auch die Lippen.
  final bool ersterHell, zweiterHell;
  final Listenable? stimme;
  final bool Function()? spricht;

  /// Wer zuhört, steht im Halbdunkel. Durchsichtig wäre falsch: Die Straße dahinter schiene durchs Gesicht.
  Widget _bueste(BuildContext context, LookDef look, double gross, {required bool hell, bool gespiegelt = false}) {
    final f = MFarben.von(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: hell ? 1 : 0),
      duration: MBewegung.normal(context),
      builder: (context, k, kind) => ColorFiltered(
        colorFilter: ColorFilter.mode(Color.lerp(Color.lerp(f.grund, Colors.white, 0.45), Colors.white, k)!, BlendMode.modulate),
        child: Transform.scale(scale: 0.94 + 0.06 * k, alignment: Alignment.bottomCenter, child: kind),
      ),
      child: Transform.flip(
        flipX: gespiegelt,
        child: ListenableBuilder(
          listenable: Listenable.merge([stimme]),
          builder: (_, _) => LebendesPortrait(look: look, size: gross, spricht: hell && (spricht?.call() ?? false), kante: f.akzent, accent: f.akzent),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), er = gegenueber, du = ich, paar = er != null && du != null;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final gross = math.max(80.0, math.min(box.maxHeight * 0.96, breit ? 620.0 : box.maxWidth * (paar ? 0.8 : 1)));
          Alignment seite(double x) => paar || breit ? Alignment(breit ? x : (box.maxWidth - gross < 1 ? 0 : x.sign * box.maxWidth * 0.42 / (box.maxWidth - gross)), 1) : Alignment.bottomCenter;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (du != null) Align(alignment: paar ? seite(0.72) : Alignment.bottomCenter, child: _bueste(context, du, gross * (paar ? 0.92 : 1), hell: zweiterHell, gespiegelt: true)),
              if (er != null)
                Align(
                  alignment: seite(-0.7),
                  child: AnimatedSwitcher(
                    duration: MBewegung.normal(context),
                    layoutBuilder: mBlendstapel,
                    child: KeyedSubtree(key: ValueKey(wer), child: _bueste(context, er, gross, hell: ersterHell)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
