import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../butler/pinsel.dart' hide Gast;
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../passagiere/teile.dart' show papierschrift;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'bild.dart';
import 'duell.dart';
import 'vorrat.dart';
import 'waffe.dart';

/// Malt in Bühnenmaßen: [breite] Einheiten quer, egal wie groß die Fläche ist.
class Malfeld extends StatelessWidget {
  const Malfeld({super.key, required this.masse, required this.male, this.beschreibung, this.takt});
  final Size masse;
  final void Function(Canvas c) male;
  final String? beschreibung;
  final Listenable? takt;

  @override
  Widget build(BuildContext context) => Semantics(
    image: beschreibung != null,
    label: beschreibung,
    child: AspectRatio(aspectRatio: masse.aspectRatio, child: RepaintBoundary(child: CustomPaint(painter: _Feld(masse, male, takt)))),
  );
}

class _Feld extends CustomPainter {
  _Feld(this.masse, this.male, this.takt) : super(repaint: takt);
  final Size masse;
  final void Function(Canvas) male;
  final Listenable? takt;

  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / masse.width);
    male(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_Feld alt) => true;
}

class Waffenbild extends StatelessWidget {
  const Waffenbild(this.waffe, {super.key, this.groesse = 90});
  final Waffe waffe;
  final double groesse;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: groesse,
    child: AlsBild(child: Malfeld(masse: const Size(128, 128), male: (c) => c.um(const Offset(64, 64), 0, () => maleWaffe(c, waffe)))),
  );
}

/// Was die fünf Finger zeigen.
List<Fingerfarbe> fingerVon(Duell d) => [
  for (final r in d.runden)
    if (!r.ganz)
      weisserFinger
    else
      switch (r.sieger) {
        0 => (links: fechtfarben[0], rechts: null),
        1 => (links: null, rechts: fechtfarben[1]),
        _ => (links: fechtfarben[0], rechts: fechtfarben[1]),
      },
];

/// Der Handschuh, um den es geht, mit allem, was schon entschieden ist.
class Handschuhbild extends StatelessWidget {
  const Handschuhbild(this.duell, {super.key, this.breite = 190, this.beschreibung});
  final Duell? duell;
  final double breite;
  final String? beschreibung;

  static const masse = Size(150, 190);

  @override
  Widget build(BuildContext context) {
    final d = duell;
    return SizedBox(
      width: breite,
      child: AlsBild(
        child: Malfeld(
          masse: masse,
          beschreibung: beschreibung,
          male: (c) => maleFehdehandschuh(c, const Offset(75, 113), finger: d == null ? const [] : fingerVon(d), waffen: [if (d != null) for (final r in d.runden) r.waffe], jetzt: d?.offen == null ? null : d!.runden.length - 1),
        ),
      ),
    );
  }
}

/// Ein Kopf mit Namensschild in Rot oder Blau. In der Rüstung aus der Ecke sieht man nur zwei Augen.
class Fechterkopf extends StatelessWidget {
  const Fechterkopf({super.key, required this.name, required this.look, this.farbe, this.groesse = 104, this.stimmung = PortraitStimmung.freundlich, this.ruestung = false});
  final String name;

  /// Noch hat niemand den Handschuh aufgehoben.
  final LookDef? look;
  final Color? farbe;
  final double groesse;
  final PortraitStimmung stimmung;
  final bool ruestung;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), rund = BorderRadius.circular(MMass.r6);
    return SizedBox(
      width: groesse,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ruestung)
            Container(
              width: groesse,
              height: groesse,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: rund, border: Border.all(color: f.linieStark, width: 1.5)),
              child: Malfeld(masse: const Size(100, 100), male: maleHelm),
            )
          else if (look case final x?)
            Brustbild(x, breite: groesse, hoehe: groesse, stimmung: stimmung)
          else
            Container(
              width: groesse,
              height: groesse,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: f.flaeche, borderRadius: rund, border: Border.all(color: f.linieStark, width: 1.5)),
              child: Icon(Icons.question_mark_rounded, size: groesse * 0.46, color: f.papierLeise),
            ),
          const SizedBox(height: 4),
          Container(
            constraints: BoxConstraints(minWidth: groesse),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(color: farbe ?? f.flaecheHoch, borderRadius: BorderRadius.circular(4)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(name, maxLines: 1, style: MSchrift.von(context).text.copyWith(fontSize: groesse > 110 ? 19 : 16, height: 1.15, fontWeight: FontWeight.w800, color: farbe == null ? f.papier : const Color(0xFFFFFFFF))),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zwei Klingen, die aufeinander zugehen. Wer besser war, trifft, die andere bleibt auf halbem Weg stehen.
class Klingen extends StatefulWidget {
  const Klingen({super.key, required this.duell, required this.runde, required this.namen, required this.looks, this.ruestung = false, this.onTreffer});
  final Duell duell;
  final int runde;
  final (String, String) namen;
  final (LookDef, LookDef) looks;

  /// Rechts steckt jemand in einer Rüstung.
  final bool ruestung;
  final VoidCallback? onTreffer;

  @override
  State<Klingen> createState() => _KlingenState();
}

class _KlingenState extends State<Klingen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  bool _getroffen = false;

  /// Ab hier sitzt der Stich.
  static const _treffer = 0.52;

  Duellrunde get _r => widget.duell.runden[widget.runde];

  @override
  void initState() {
    super.initState();
    _c.addListener(_hoere);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        Klang.instanz.spiele('boule_schwung', laut: 0.7);
        _c.forward();
      }
    });
  }

  void _hoere() {
    if (_getroffen || _c.value < _treffer) return;
    setState(() => _getroffen = true);
    if (_c.isAnimating) {
      Klang.instanz.spiele(_r.sieger == null ? 'butler_gong' : 'bunt_klatsch_hand', laut: 0.8);
      Haptics.medium();
    }
    widget.onTreffer?.call();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Wie weit eine Klinge am Ende reicht, eins ist mitten im Ziel.
  double _reicht(int seite) {
    final r = _r, s = r.sieger;
    if (s == null) return 0.5;
    if (s == seite) return 1;
    if (r.von(seite) == Duellrunde.weg) return 0.2;
    return (0.26 + 0.6 * r.punkte(seite) / math.max(1, r.punkte(s))).clamp(0.26, 0.84);
  }

  PortraitStimmung _miene(int seite) => !_getroffen || _r.sieger == null ? PortraitStimmung.ruhig : (_r.sieger == seite ? PortraitStimmung.freundlich : PortraitStimmung.erschrocken);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final b = math.min(box.maxWidth, 640.0), k = (b * 0.27).clamp(70.0, 140.0), h = k + 34;
      Widget kopf(int seite) {
        final treffer = _r.sieger == 1 - seite;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, kind) {
            final t = ((_c.value - _treffer) / 0.3).clamp(0.0, 1.0), stoss = treffer && _getroffen ? math.sin(t * math.pi) * 9 * (seite == 0 ? -1 : 1) : 0.0;
            return Transform.translate(offset: Offset(stoss, 0), child: Transform.rotate(angle: stoss * 0.008, child: kind));
          },
          child: Fechterkopf(name: seite == 0 ? widget.namen.$1 : widget.namen.$2, look: seite == 0 ? widget.looks.$1 : widget.looks.$2, farbe: fechtfarben[seite], groesse: k, stimmung: _miene(seite), ruestung: seite == 1 && widget.ruestung),
        );
      }

      return Center(
        child: SizedBox(
          width: b,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: 0, top: 0, child: kopf(0)),
              Positioned(right: 0, top: 0, child: kopf(1)),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _Klingenmaler(_c, kopf: k, reicht: (_reicht(0), _reicht(1)), weg: (_r.von(0) == Duellrunde.weg, _r.von(1) == Duellrunde.weg), sieger: _r.sieger, treffer: _treffer)),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Klingenmaler extends CustomPainter {
  _Klingenmaler(this.lauf, {required this.kopf, required this.reicht, required this.weg, required this.sieger, required this.treffer}) : super(repaint: lauf);
  final Animation<double> lauf;
  final double kopf, treffer;
  final (double, double) reicht;
  final (bool, bool) weg;
  final int? sieger;

  @override
  void paint(Canvas c, Size s) {
    final t = lauf.value, gross = kopf / 150, griff = kopf + 34 * gross;
    // Vom Griff bis ein Stück über den Rand des anderen Bildes.
    final ganz = (s.width - griff - kopf * 0.8) / gross;
    for (final seite in const [0, 1]) {
      final ziel = seite == 0 ? reicht.$1 : reicht.$2, schlaff = seite == 0 ? weg.$1 : weg.$2;
      final vor = Curves.easeInCubic.transform((t / treffer).clamp(0, 1)), nach = Curves.elasticOut.transform(((t - treffer) / (1 - treffer)).clamp(0, 1));
      final lang = ganz * ziel * (0.12 + 0.88 * vor), wackel = t > treffer && sieger != seite ? (1 - nach) * 0.12 : 0.0;
      final y = kopf * (seite == 0 ? 0.62 : 0.74);
      c.um(Offset(seite == 0 ? griff : s.width - griff, y), (schlaff ? 0.5 * vor : -0.05 + wackel) * (seite == 0 ? 1 : -1), gross: gross, spiegel: seite == 1, () => maleFlorett(c, lang, fechtfarben[seite]));
    }
    final k = (t - treffer) / 0.34;
    if (sieger case final sg?) {
      maleKlatsch(c, Offset(sg == 0 ? s.width - kopf * 0.8 : kopf * 0.8, kopf * (sg == 0 ? 0.6 : 0.72)), kopf * 0.42, k);
    } else {
      maleKlatsch(c, Offset(s.width / 2, kopf * 0.68), kopf * 0.3, k);
    }
  }

  @override
  bool shouldRepaint(_Klingenmaler alt) => alt.kopf != kopf || alt.sieger != sieger;
}

/// Was die beiden in einer Runde geschafft haben, in Worten: links, die Waffe, rechts.
class Rundenzeile extends StatelessWidget {
  const Rundenzeile({super.key, required this.runde, required this.vorrat, this.ich, this.offen = false});
  final Duellrunde runde;
  final Handschuhvorrat vorrat;
  final int? ich;

  /// Die Zahlen des anderen bleiben zu, bis man selbst dran war.
  final bool offen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context).text.copyWith(fontSize: breit ? 19 : 16, height: 1.15);
    Widget wert(int seite) {
      final x = runde.von(seite), verdeckt = x != null && !runde.ganz && seite != ich, sieg = runde.ganz && runde.sieger == seite;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(color: sieg ? fechtfarben[seite] : null, borderRadius: BorderRadius.circular(5)),
          child: verdeckt
              ? Align(alignment: seite == 0 ? Alignment.centerLeft : Alignment.centerRight, child: Icon(Icons.visibility_off_rounded, size: 22, color: f.papierLeise, semanticLabel: l.hand_verdeckt))
              : Text(
                  switch (x) { null => '…', Duellrunde.weg => l.hand_weg, _ => runde.waffe.wort(l, x) },
                  textAlign: seite == 0 ? TextAlign.start : TextAlign.end,
                  style: s.copyWith(fontWeight: sieg ? FontWeight.w800 : FontWeight.w500, color: sieg ? const Color(0xFFFFFFFF) : f.papier),
                ),
        ),
      );
    }

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [wert(0), const SizedBox(width: 6), Semantics(label: vorrat.waffe(runde.waffe), child: Waffenbild(runde.waffe, groesse: breit ? 46 : 38)), const SizedBox(width: 6), wert(1)]),
      ),
    );
  }
}

/// Der Koffer mit den Waffen, die noch keiner benutzt hat.
class Koffer extends StatelessWidget {
  const Koffer({super.key, required this.vorrat, required this.uebrig, required this.onWahl, this.mag});
  final Handschuhvorrat vorrat;
  final List<Waffe> uebrig;
  final ValueChanged<Waffe> onWahl;

  /// Was man über den Gegner schon weiß: trifft gut, tut sich schwer.
  final bool? Function(Waffe w)? mag;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l = L.of(context), breit = MRahmen.doppelseite(context), n = math.max(2, (box.maxWidth / (breit ? 200 : 158)).floor()), b = (box.maxWidth - (n - 1) * 10) / n;
      return Container(
        padding: const EdgeInsets.all(0),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final w in Waffe.values)
              SizedBox(
                width: b,
                child: _Fach(
                  key: ValueKey('hand-waffe-${w.name}'),
                  waffe: w,
                  name: vorrat.waffe(w),
                  hinweis: !uebrig.contains(w) ? l.hand_benutzt : switch (mag?.call(w)) { true => l.hand_kann, false => l.hand_schwach, null => null },
                  gut: mag?.call(w) == false,
                  onTap: uebrig.contains(w) ? () => onWahl(w) : null,
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Fach extends StatelessWidget {
  const _Fach({super.key, required this.waffe, required this.name, required this.hinweis, required this.gut, required this.onTap});
  final Waffe waffe;
  final String name;
  final String? hinweis;
  final bool gut;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), s = MSchrift.von(context).text;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: MTipp(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            constraints: BoxConstraints(minHeight: breit ? 186 : 150),
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
            decoration: BoxDecoration(
              // Roter Samt, wie es sich für einen Koffer gehört.
              gradient: const RadialGradient(center: Alignment(0, -0.2), radius: 0.9, colors: [Color(0xFF9A2C46), Color(0xFF5E1629)]),
              borderRadius: BorderRadius.circular(MMass.r6),
              border: Border.all(color: const Color(0xFFC79A4A), width: 1.6),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Waffenbild(waffe, groesse: breit ? 112 : 88),
                const SizedBox(height: 4),
                Text(name, textAlign: TextAlign.center, style: s.copyWith(fontSize: breit ? 19 : 16.5, height: 1.1, fontWeight: FontWeight.w800, color: const Color(0xFFFFF6E4))),
                if (hinweis case final h?) Text(h, textAlign: TextAlign.center, style: s.copyWith(fontSize: breit ? 16 : 14, height: 1.15, color: gut ? const Color(0xFFFFE08A) : const Color(0xFFF0D3D8))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Handschuh liegt bereit. Nach oben gewischt fliegt er davon; [wirf] tut dasselbe auf Knopfdruck.
class Wurfplatz extends StatefulWidget {
  const Wurfplatz({super.key, required this.duell, required this.hoehe, required this.hinweis, required this.onWeg});
  final Duell duell;
  final double hoehe;
  final String hinweis;

  /// Der Handschuh ist aus dem Bild geflogen.
  final VoidCallback onWeg;

  @override
  State<Wurfplatz> createState() => WurfplatzState();
}

class WurfplatzState extends State<Wurfplatz> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  Offset _zug = Offset.zero;
  bool _fliegt = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> wirf() async {
    if (_fliegt) return;
    setState(() => _fliegt = true);
    Klang.instanz.spiele('boule_schwung', laut: 0.9);
    Haptics.light();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else {
      await _c.forward();
    }
    if (mounted) widget.onWeg();
  }

  void _los(DragEndDetails d) {
    if (_zug.dy < -70 || d.velocity.pixelsPerSecond.dy < -500) {
      wirf();
    } else {
      setState(() => _zug = Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onVerticalDragUpdate: _fliegt ? null : (d) => setState(() => _zug += Offset(0, d.delta.dy)),
      onVerticalDragEnd: _fliegt ? null : _los,
      onVerticalDragCancel: () => setState(() => _zug = Offset.zero),
      child: SizedBox(
        height: widget.hoehe,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (!_fliegt)
              Positioned(
                top: 0,
                child: ExcludeSemantics(
                  child: Column(
                    children: [
                      Icon(Icons.keyboard_double_arrow_up_rounded, size: 34, color: f.akzent),
                      Text(widget.hinweis, style: MSchrift.von(context).text.copyWith(color: f.papierLeise, height: 1.1)),
                    ],
                  ),
                ),
              ),
            AnimatedBuilder(
              animation: _c,
              builder: (context, kind) {
                final t = Curves.easeIn.transform(_c.value);
                return Transform.translate(
                  offset: Offset(t * 60, math.min(0, _zug.dy) + 32 - t * (widget.hoehe + 420)),
                  child: Transform.rotate(angle: t * 2.2, child: Transform.scale(scale: 1 - t * 0.45, child: kind)),
                );
              },
              child: Handschuhbild(widget.duell, breite: (widget.hoehe - 72) * Handschuhbild.masse.aspectRatio),
            ),
          ],
        ),
      ),
    );
  }
}

/// Klatsch: Der Handschuh kommt angeflogen und landet mitten auf dem Tisch.
class Einschlag extends StatefulWidget {
  const Einschlag({super.key, required this.duell, required this.hoehe, required this.beschreibung});
  final Duell duell;
  final double hoehe;
  final String beschreibung;

  @override
  State<Einschlag> createState() => _EinschlagState();
}

class _EinschlagState extends State<Einschlag> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  bool _da = false;
  static const _wann = 0.42;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (_da || _c.value < _wann) return;
      _da = true;
      if (_c.isAnimating) {
        Klang.instanz.spiele('bunt_klatsch_hand');
        Haptics.heavy();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      MediaQuery.disableAnimationsOf(context) ? _c.value = 1 : _c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: widget.beschreibung,
    child: SizedBox(
      height: widget.hoehe,
      width: double.infinity,
      child: RepaintBoundary(child: CustomPaint(painter: _Einschlagmaler(_c, widget.duell, _wann))),
    ),
  );
}

class _Einschlagmaler extends CustomPainter {
  _Einschlagmaler(this.lauf, this.duell, this.wann) : super(repaint: lauf);
  final Animation<double> lauf;
  final Duell duell;
  final double wann;

  @override
  void paint(Canvas c, Size s) {
    final t = lauf.value, an = Curves.easeInCubic.transform((t / wann).clamp(0, 1)), nach = ((t - wann) / (1 - wann)).clamp(0.0, 1.0), m = Offset(s.width / 2, s.height * 0.56), g = s.height / 205;
    final ort = Offset.lerp(Offset(s.width * 0.95, -s.height * 0.7), m, an)!, federt = t < wann ? 1.0 : 1 + 0.16 * math.sin(nach * math.pi * 5) * (1 - nach) * (1 - nach);
    c.oval(Rect.fromCenter(center: m + Offset(0, 74 * g), width: 128 * g * an, height: 22 * g * an), Color.fromRGBO(0, 0, 0, 0.3 * an));
    maleFehdehandschuh(c, ort, gross: g * (1.9 - 0.9 * an) * federt, dreh: 1.5 * (1 - an) - 0.08, finger: fingerVon(duell), waffen: [for (final r in duell.runden) r.waffe], wedel: t < wann ? 1.6 : (1 - nach) * math.sin(nach * 24));
    maleKlatsch(c, m + Offset(0, -12 * g), 92 * g, nach * 1.4);
  }

  @override
  bool shouldRepaint(_Einschlagmaler alt) => alt.duell != duell;
}

/// Ein Brief, den jemand in fremdem Namen geschrieben hat. Die Zeilen lehnen sich nach hinten, die Tinte ist nach rechts verwischt.
class Schmaehbrief extends StatelessWidget {
  const Schmaehbrief({super.key, required this.text, required this.unterschrift, this.verwischt = true});
  final String text, unterschrift;
  final bool verwischt;

  static const tinte = Color(0xFF5A2A86);

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), schrift = MDruckSchrift.hand.copyWith(fontSize: breit ? 32 : 25, height: 1.3, color: tinte);
    return Transform.rotate(
      angle: -0.012,
      child: Container(
        padding: EdgeInsets.fromLTRB(breit ? 34 : 22, breit ? 30 : 22, breit ? 30 : 20, breit ? 26 : 18),
        decoration: BoxDecoration(
          color: const Color(0xFFF6EEDB),
          borderRadius: BorderRadius.circular(3),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: CustomPaint(
          painter: verwischt ? _Wischer(schrift.fontSize! * 1.3) : null,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.skewX(0.14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(text, style: schrift),
                const SizedBox(height: 10),
                Text(unterschrift, textAlign: TextAlign.end, style: schrift),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Wischer extends CustomPainter {
  const _Wischer(this.zeile);
  final double zeile;

  @override
  void paint(Canvas c, Size s) {
    final z = math.Random(9);
    for (var y = zeile * 0.62; y < s.height; y += zeile) {
      for (var i = 0; i < 5; i++) {
        final x = z.nextDouble() * s.width * 0.8, b = 34 + z.nextDouble() * 60;
        final r = Rect.fromLTWH(x, y - 4 + z.nextDouble() * 6, b, 7 + z.nextDouble() * 5);
        c.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(5)),
          Paint()..shader = LinearGradient(colors: [Schmaehbrief.tinte.withValues(alpha: 0.22), Schmaehbrief.tinte.withValues(alpha: 0)]).createShader(r),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Wischer alt) => alt.zeile != zeile;
}

/// Kopf und was die Person sagt.
class Sprechzeile extends StatelessWidget {
  const Sprechzeile({super.key, required this.look, required this.name, required this.text, this.stimmung = PortraitStimmung.freundlich, this.ruestung = false});
  final LookDef look;
  final String name, text;
  final PortraitStimmung stimmung;
  final bool ruestung;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), g = breit ? 96.0 : 70.0;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ruestung) SizedBox.square(dimension: g, child: Malfeld(masse: const Size(100, 100), male: maleHelm)) else Brustbild(look, breite: g, hoehe: g, stimmung: stimmung),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: EdgeInsets.fromLTRB(breit ? 18 : 13, breit ? 12 : 9, breit ? 18 : 13, breit ? 14 : 11),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF4E2),
                borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 5, offset: Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: papierschrift(context).copyWith(fontSize: breit ? 16 : 13.5, fontWeight: FontWeight.w800, color: const Color(0xFF8A3A1E))),
                  Text(text, style: papierschrift(context)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
