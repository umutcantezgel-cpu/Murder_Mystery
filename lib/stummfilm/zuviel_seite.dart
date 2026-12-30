import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'kulissen.dart' show buehne;
import 'leuchttisch_seite.dart';
import 'orte.dart';
import 'vogel.dart';

/// Ein Bild zu viel: Auf einem der frisch entwickelten Bilder sitzt ein Vogel, den niemand gedreht hat.
class ZuvielSeite extends StatefulWidget {
  const ZuvielSeite({super.key, required this.abend, required this.onFertig, required this.onZu});
  final Abend abend;
  final VoidCallback onFertig, onZu;

  @override
  State<ZuvielSeite> createState() => ZuvielSeiteState();
}

class ZuvielSeiteState extends State<ZuvielSeite> {
  late final _z = widget.abend.zuviel!;
  late final Filmstreifen _film;
  int zeigt = 0, fehler = 0;
  bool gefunden = false;
  String? _sagt;
  Timer? _lauf;

  /// Welches Bild das falsche ist.
  int get richtig => _z.nr;

  @override
  void initState() {
    super.initState();
    _film = Filmstreifen([for (final (i, s) in widget.abend.film.indexed) s.gedreht(i == _z.streifen.szene ? _z.blatt : s.klappen.first.blatt)], schaerfe: 1.1);
  }

  @override
  void dispose() {
    _lauf?.cancel();
    _film.dispose();
    super.dispose();
  }

  CustomPainter? _drauf(int i) => i == _z.nr ? Vogelbild(widget.abend.nr, Offset(_z.x, _z.y), _z.g, ring: gefunden) : null;

  void waehle(int i) => setState(() => zeigt = i);

  /// „Auf diesem Bild“.
  void pruefe() {
    final l = L.of(context);
    if (gefunden) return widget.onFertig();
    if (zeigt == _z.nr) {
      HapticFeedback.mediumImpact();
      Klang.instanz.spiele('kino_staunt', laut: 0.7);
      setState(() {
        gefunden = true;
        _sagt = null;
      });
    } else {
      fehler++;
      Klang.instanz.spiele('blatt');
      setState(() => _sagt = l.kino_zuviel_nein);
    }
  }

  void _laufen() {
    _lauf?.cancel();
    setState(() => zeigt = 0);
    Klang.instanz.dauertoene(const {'quelle_projektor': (laut: 0.16, tonhoehe: 0.8)});
    _lauf = Timer.periodic(const Duration(milliseconds: 260), (t) {
      if (zeigt + 1 < _z.streifen.zahl) return setState(() => zeigt++);
      t.cancel();
      _lauf = null;
      Klang.instanz.dauertoene(const {});
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), rand = MediaQuery.paddingOf(context);
    final gross = Center(
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFFFF6DC), borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Color(0x66FFE9B8), blurRadius: 26)]),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: ClipRRect(borderRadius: BorderRadius.circular(4), child: CustomPaint(foregroundPainter: _drauf(zeigt), child: RawImage(image: _film.bild(_z.streifen.szene, Leuchttisch.schlag(_z.streifen, zeigt)), fit: BoxFit.cover))),
          ),
        ),
      ),
    );
    Widget frage(bool weit) => Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(gefunden ? l.kino_zuviel_ja : l.kino_zuviel, style: s.titel.copyWith(fontSize: weit ? 38 : 26, height: 1.05, color: const Color(0xFFFFF3D6))),
              const SizedBox(height: 3),
              Text(gefunden ? l.kino_zuviel_ja_text(widget.abend.nr) : _sagt ?? l.kino_zuviel_text, style: s.text.copyWith(fontSize: weit ? 20 : 16.5, height: 1.25, color: const Color(0xFFF0DFC0))),
            ],
          ),
        );
    final knoepfe = Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        if (!gefunden) MKnopf(key: const ValueKey('zuviel-laufen'), text: l.kino_tisch_los, art: MKnopfArt.zweit, icon: Icons.play_arrow_rounded, onPressed: _lauf == null ? _laufen : null),
        MKnopf(key: const ValueKey('zuviel-hier'), text: gefunden ? l.kino_naechster : l.kino_zuviel_hier, icon: gefunden ? Icons.chevron_right_rounded : Icons.search_rounded, onPressed: _lauf == null ? pruefe : null),
      ],
    );
    final streifen = LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth > 760 ? 4 : box.maxWidth > 420 ? 3 : 2;
        return SingleChildScrollView(
          child: Wrap(
            spacing: 3,
            runSpacing: 6,
            children: [
              for (var i = 0; i < _z.streifen.zahl; i++)
                SizedBox(
                  width: (box.maxWidth - 3 * (spalten - 1)) / spalten - 0.01,
                  height: (box.maxWidth - 3 * (spalten - 1)) / spalten * 0.75 + 20,
                  child: Einzelbild(key: ValueKey('zuviel-$i'), bild: _film.bild(_z.streifen.szene, Leuchttisch.schlag(_z.streifen, i)), nr: i + 1, gewaehlt: i == zeigt, drauf: _drauf(i), onTap: () => waehle(i)),
                ),
            ],
          ),
        );
      },
    );
    return Scaffold(
      backgroundColor: const Color(0xFF241A1C),
      body: Stack(
        children: [
          const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: Ortsbild(Ort.leuchttisch)))),
          const Positioned.fill(child: ColoredBox(color: Color(0x99160E0E))),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(rand.left + 14, rand.top + 12, rand.right + 14, rand.bottom + 12),
              child: LayoutBuilder(
                builder: (context, box) => box.maxWidth > box.maxHeight * 1.1
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 50, child: Column(children: [Expanded(child: gross), const SizedBox(height: 10), knoepfe])),
                          const SizedBox(width: 18),
                          Expanded(flex: 50, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(right: 60), child: frage(box.maxHeight > 560)), const SizedBox(height: 10), Expanded(child: streifen)])),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(padding: const EdgeInsets.only(right: 56), child: frage(false)),
                          const SizedBox(height: 8),
                          SizedBox(height: math.min(box.maxWidth * 0.7, box.maxHeight * 0.36), child: gross),
                          const SizedBox(height: 8),
                          knoepfe,
                          const SizedBox(height: 8),
                          Expanded(child: streifen),
                        ],
                      ),
              ),
            ),
          ),
          Positioned(top: rand.top + 6, right: rand.right + 6, child: ZuKnopf(onZu: widget.onZu)),
        ],
      ),
    );
  }
}

/// Der Vogel auf einem Filmbild. [platz] in Anteilen des Bilds, [groesse] 1 ist so groß wie eine Figur.
class Vogelbild extends CustomPainter {
  const Vogelbild(this.stufe, this.platz, this.groesse, {this.ring = false});
  final int stufe;
  final Offset platz;
  final double groesse;
  final bool ring;

  @override
  void paint(Canvas c, Size g) {
    final m = g.width / buehne.width;
    c.save();
    c.translate(platz.dx * g.width, platz.dy * g.height);
    c.scale(m * groesse);
    maleUebungsvogel(c, stufe);
    c.restore();
    if (ring) {
      c.drawCircle(
          Offset(platz.dx * g.width, platz.dy * g.height),
          78 * m * groesse,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(2.5, 4 * m)
            ..color = const Color(0xFFE4702C));
    }
  }

  @override
  bool shouldRepaint(Vogelbild alt) => alt.ring != ring || alt.stufe != stufe;
}
