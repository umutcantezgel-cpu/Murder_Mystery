import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'auftrag.dart';

/// Ein Gespräch, Zeile für Zeile: Wer spricht, füllt das Bild, darunter steht,
/// was gesagt wird. Was schon gesagt ist, bleibt klein darüber stehen.
class Szenengespraech extends StatefulWidget {
  const Szenengespraech({super.key, required this.zeilen, required this.leute, required this.onFertig, this.stimmen, this.marke, this.letzterKnopf, this.onZurueck});

  final List<Zeile> zeilen;
  final Map<String, ({String name, LookDef look})> leute;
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
    final breit = MRahmen.doppelseite(context), z = _zeile, wer = _imBild, person = widget.leute[wer];
    final spricht = z.wer == wer;
    final name = z.wer == 'ich' ? l.beschattung_du : widget.leute[z.wer]?.name;
    return MFokusFang(
      onZurueck: widget.onZurueck,
      child: MFilmszene(
        marke: widget.marke,
        onTippen: _weiter,
        textBreite: 940,
        figuren: person == null
            ? null
            : ExcludeSemantics(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final gross = math.max(80.0, math.min(box.maxHeight * 0.96, breit ? 620.0 : box.maxWidth));
                    return Align(
                      alignment: breit ? const Alignment(-0.7, 1) : Alignment.bottomCenter,
                      child: AnimatedSwitcher(
                        duration: MBewegung.normal(context),
                        layoutBuilder: mBlendstapel,
                        // Wer zuhört, steht im Halbdunkel. Durchsichtig wäre falsch: Die Straße dahinter schiene durchs Gesicht.
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(wer),
                          tween: Tween(end: spricht ? 1 : 0),
                          duration: MBewegung.normal(context),
                          builder: (context, k, kind) => ColorFiltered(
                            colorFilter: ColorFilter.mode(Color.lerp(Color.lerp(f.grund, Colors.white, 0.5), Colors.white, k)!, BlendMode.modulate),
                            child: kind,
                          ),
                          child: ListenableBuilder(
                            listenable: Listenable.merge([widget.stimmen]),
                            builder: (_, _) => LebendesPortrait(look: person.look, size: gross, spricht: spricht && (widget.stimmen?.redet(z.wer, z.text) ?? true), kante: f.akzent, accent: f.akzent),
                          ),
                        ),
                      ),
                    );
                  },
                ),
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
          MKnopf(key: const ValueKey('gespraech-weiter'), text: _letzte ? widget.letzterKnopf ?? l.beschattung_weiter : l.beschattung_weiter, icon: Icons.chevron_right_rounded, ganzeWorte: true, onPressed: _weiter),
        ],
      ),
    );
  }
}
