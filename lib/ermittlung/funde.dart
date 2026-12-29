import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../geschichte/schattenriss.dart' show rissZu;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'beweiskarte.dart';
import 'kapitel.dart';

/// Von wem ein Fund kommt und wo er lag.
typedef FundQuelle = ({Sprecher? wer, String? wo});

/// Was neu ins Notizbuch kommt, liegt einzeln und groß auf dem Tisch: Ein Foto entwickelt sich,
/// ein Brief faltet sich auf, eine Aussage hält die Person selbst hin, ein Gedanke schlägt ein.
/// Antippen oder Wegwischen schickt es ins Notizbuch.
class FundeTisch extends StatefulWidget {
  const FundeTisch({super.key, required this.neu, required this.quelle, required this.onFertig});
  final List<Fakt> neu;
  final FundQuelle Function(Fakt f) quelle;
  final VoidCallback onFertig;

  /// Ohne Bewegung, mit Bildschirmleser, sehr großer Schrift oder wenig Höhe steht alles als Liste da.
  static bool passt(BuildContext context) =>
      !MBewegung.ruhig(context) && !MediaQuery.accessibleNavigationOf(context) && MediaQuery.textScalerOf(context).scale(10) <= 15 && MediaQuery.sizeOf(context).height >= 520;

  @override
  State<FundeTisch> createState() => _FundeTischState();
}

class _FundeTischState extends State<FundeTisch> with SingleTickerProviderStateMixin {
  final _buch = GlobalKey();
  late final _stups = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  int _nr = 0, _drin = 0;
  Timer? _schluss;

  void _weiter() {
    if (_nr >= widget.neu.length) {
      // Wer es eilig hat, wartet nicht auf den Flug.
      _schluss?.cancel();
      return widget.onFertig();
    }
    Haptics.light();
    Klang.instanz.spiele('karte', laut: 0.6);
    setState(() => _nr++);
    if (_nr == widget.neu.length) _schluss = Timer(const Duration(milliseconds: 470), widget.onFertig);
  }

  void _angekommen() {
    if (!mounted) return;
    setState(() => _drin++);
    _stups.forward(from: 0);
  }

  @override
  void dispose() {
    _schluss?.cancel();
    _stups.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final zahl = widget.neu.length;
    final jetzt = _nr < zahl ? widget.neu[_nr] : null;
    return GestureDetector(
      key: const ValueKey('szene-tippen'),
      behavior: HitTestBehavior.opaque,
      onTap: _weiter,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Das Licht der Lampe auf dem Tisch.
          TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: (jetzt?.art == FaktArt.gedanke ? f.signal : f.akzent).withValues(alpha: 0.34)),
            duration: const Duration(milliseconds: 300),
            builder: (context, farbe, _) => IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -0.24), radius: breit ? 0.95 : 0.8, colors: [Color.alphaBlend(farbe!, f.grund.withValues(alpha: 0.72)), f.grund.withValues(alpha: 0.9), f.grund.withValues(alpha: 0.96)], stops: const [0, 0.62, 1])),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(MMass.s20, rand.top + 72, MMass.s20, rand.bottom + (breit ? 116 : 92)),
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  // Was wegfliegt, zieht über das Nächste hinweg.
                  for (var i = math.min(zahl - 1, _nr); i >= math.max(_drin, _nr - 1); i--)
                    _Fund(key: ValueKey(i), widget.neu[i], quelle: widget.quelle(widget.neu[i]), weg: i < _nr, buch: _buch, breit: breit, onWeiter: _weiter, onDrin: _angekommen),
                ],
              ),
            ),
          ),
          Positioned(
            left: breit ? 56 : MMass.s20,
            top: rand.top + (breit ? 30 : 22),
            child: Row(
              children: [
                Text(l.ermittlung_neu_notiert, style: s.marke.copyWith(fontSize: breit ? 20 : 17)),
                if (zahl > 1)
                  for (var i = 0; i < zahl; i++)
                    Padding(
                      padding: EdgeInsets.only(left: i == 0 ? MMass.s12 : 5),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _nr ? 20 : 9,
                        height: 9,
                        decoration: ShapeDecoration(color: i <= _nr ? f.akzent : f.papier.withValues(alpha: 0.3), shape: const MSchraege(schraege: 3)),
                      ),
                    ),
              ],
            ),
          ),
          Positioned(
            right: breit ? 196 : 68,
            top: rand.top + (breit ? MMass.s20 : MMass.s8),
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _stups,
                builder: (context, kind) => Transform.scale(scale: 1 + 0.26 * math.sin(_stups.value * math.pi), child: kind),
                child: Badge(
                  isLabelVisible: _drin > 0,
                  label: Text('$_drin'),
                  backgroundColor: f.akzent,
                  textColor: f.akzentAuf,
                  child: DecoratedBox(
                    key: _buch,
                    decoration: ShapeDecoration(color: f.grund.withValues(alpha: 0.78), shape: MSchraege(schraege: 10, side: BorderSide(color: Colors.white.withValues(alpha: 0.2)))),
                    child: SizedBox.square(dimension: 52, child: Icon(Icons.menu_book_rounded, color: f.papier, size: 26)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: MMass.s20,
            right: MMass.s20,
            bottom: rand.bottom + (breit ? 32 : MMass.s16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: breit ? 360 : double.infinity),
                child: MKnopf(text: l.ermittlung_weiter, taste: 'E', icon: Icons.chevron_right_rounded, breit: true, onPressed: _weiter),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ein Fund mit seinem Text darunter. Kommt je nach Art anders auf den Tisch und fliegt ins Notizbuch.
class _Fund extends StatefulWidget {
  const _Fund(this.fakt, {super.key, required this.quelle, required this.weg, required this.buch, required this.breit, required this.onWeiter, required this.onDrin});
  final Fakt fakt;
  final FundQuelle quelle;
  final bool weg, breit;
  final GlobalKey buch;
  final VoidCallback onWeiter, onDrin;

  @override
  State<_Fund> createState() => _FundState();
}

class _FundState extends State<_Fund> with TickerProviderStateMixin {
  final _ding = GlobalKey();
  late final _an = AnimationController(vsync: this, duration: const Duration(milliseconds: 1250))..forward();
  late final _flug = AnimationController(vsync: this, duration: const Duration(milliseconds: 430))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDrin();
    });
  late final AnimationController _zurueck = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))..addListener(() => setState(() => _zug = Offset.lerp(_von, Offset.zero, Curves.easeOutBack.transform(_zurueck.value))!));
  Offset _zug = Offset.zero, _von = Offset.zero, _ziel = Offset.zero;
  Timer? _schlag;

  FaktArt get _art => widget.fakt.art;

  @override
  void initState() {
    super.initState();
    switch (_art) {
      case FaktArt.ding:
        Klang.instanz.spiele('foto', laut: 0.45, nach: const Duration(milliseconds: 120));
      case FaktArt.schrift:
        Klang.instanz.spiele('blatt', varianten: 4, laut: 0.6);
      case FaktArt.aussage:
        Klang.instanz.spiele('zettel', laut: 0.5);
      case FaktArt.gedanke:
        _schlag = Timer(const Duration(milliseconds: 190), Haptics.medium);
    }
  }

  @override
  void didUpdateWidget(_Fund alt) {
    super.didUpdateWidget(alt);
    if (!widget.weg || alt.weg) return;
    final ding = _ding.currentContext?.findRenderObject(), buch = widget.buch.currentContext?.findRenderObject();
    if (ding is RenderBox && buch is RenderBox) _ziel = buch.localToGlobal(buch.size.center(Offset.zero)) - ding.localToGlobal(ding.size.center(Offset.zero));
    _flug.forward();
  }

  @override
  void dispose() {
    _schlag?.cancel();
    _an.dispose();
    _flug.dispose();
    _zurueck.dispose();
    super.dispose();
  }

  void _los(DragEndDetails d) {
    if (widget.weg) return;
    if (_zug.distance > 90 || d.velocity.pixelsPerSecond.distance > 700) return widget.onWeiter();
    _von = _zug;
    _zurueck.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = widget.breit;
    final x = widget.fakt;
    final titel = _art == FaktArt.schrift && x.zeilen.isNotEmpty;
    // Eine Aussage steht ganz auf ihrer Karte.
    final text = _art == FaktArt.aussage || (_art == FaktArt.schrift && x.zeilen.isEmpty) ? '' : x.text;
    return IgnorePointer(
      ignoring: widget.weg,
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: Listenable.merge([_an, _flug]),
          builder: (context, _) {
            final w = Curves.easeIn.transform(_flug.value);
            final worte = Curves.easeOut.transform(((_an.value - 0.3) / 0.4).clamp(0.0, 1.0)) * (1 - (_flug.value * 2.4).clamp(0.0, 1.0));
            return Column(
              children: [
                Expanded(
                  child: Center(
                    child: Transform.translate(
                      // Im Bogen hinauf zum Buch.
                      offset: _zug * (1 - w) + _ziel * w + Offset(0, -60 * math.sin(w * math.pi)),
                      child: Transform.rotate(
                        angle: _zug.dx * 0.0006 + w * 0.5,
                        child: Transform.scale(
                          scale: 1 - 0.9 * w,
                          child: GestureDetector(
                            key: _ding,
                            onPanUpdate: widget.weg ? null : (d) => setState(() => _zug += d.delta),
                            onPanEnd: _los,
                            child: FittedBox(fit: BoxFit.scaleDown, child: _auftritt(context, _an.value, box)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (titel || text.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: box.maxHeight * (breit ? 0.34 : 0.42), maxWidth: 780),
                    child: Opacity(
                      opacity: worte,
                      child: Transform.translate(
                        offset: Offset(0, 14 * (1 - worte)),
                        child: RollFlaeche(
                          padding: const EdgeInsets.only(top: MMass.s16, bottom: MMass.s8),
                          child: Column(
                            crossAxisAlignment: breit ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (titel) MGanzeWorte(x.titel, minimum: 18, textAlign: breit ? TextAlign.center : null, stil: s.ueberschrift.copyWith(fontSize: breit ? 32 : 25, height: 1.08)),
                              if (text.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.only(top: titel ? 6 : 0),
                                  child: Text(text, textAlign: breit ? TextAlign.center : null, style: s.erzaehler.copyWith(fontSize: breit ? (titel ? 21 : 25) : (titel ? 18 : 21), height: 1.32, color: titel ? f.papierLeise : f.papier)),
                                ),
                            ],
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
    );
  }

  Widget _auftritt(BuildContext context, double t, BoxConstraints box) {
    double teil(double von, double bis, [Curve k = Curves.linear]) => k.transform(((t - von) / (bis - von)).clamp(0.0, 1.0));
    final breit = widget.breit;
    final weite = breit ? 420.0 : box.maxWidth;
    switch (_art) {
      case FaktArt.ding:
        final v = teil(0, 0.3, Curves.easeOutCubic);
        return Transform.translate(
          offset: Offset(0, -140 * (1 - v)),
          child: Transform.rotate(angle: -0.03 - 0.3 * (1 - v), child: Opacity(opacity: teil(0, 0.12), child: _karte(breit ? 380 : math.min(290, weite * 0.8), entwickelt: teil(0.28, 0.95, Curves.easeInOut)))),
        );
      case FaktArt.gedanke:
        final v = teil(0, 0.17, Curves.easeInCubic);
        // Er schlägt auf und zittert kurz nach.
        final nach = teil(0.17, 0.42);
        return Transform.rotate(
          angle: -0.035 + math.sin(nach * math.pi * 5) * 0.03 * (1 - nach),
          child: Transform.scale(scale: 2.4 - 1.4 * v, child: Opacity(opacity: teil(0, 0.1), child: _karte(breit ? 420 : math.min(330, weite * 0.9)))),
        );
      case FaktArt.schrift when widget.fakt.zeilen.isNotEmpty:
        final v = teil(0.02, 0.42, Curves.easeInOutCubic);
        return Transform.rotate(
          angle: 0.012,
          child: ClipRect(
            clipper: const _MitSchatten(),
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 0.12 + 0.88 * v,
              child: Opacity(opacity: teil(0, 0.12), child: SizedBox(width: breit ? 560 : weite, child: _blatt())),
            ),
          ),
        );
      case FaktArt.aussage || FaktArt.schrift:
        final v = teil(0, 0.34, Curves.easeOutBack);
        return Transform.translate(offset: Offset(0, 180 * (1 - v)), child: Opacity(opacity: teil(0, 0.14), child: SizedBox(width: breit ? 580 : math.min(weite, 380), child: _aussage(teil(0.1, 0.5, Curves.easeOutCubic)))));
    }
  }

  /// Foto, Schattenriss oder Gedanke, wie er später an der Fallwand hängt.
  Widget _karte(double weite, {double entwickelt = 1}) {
    final x = widget.fakt;
    final wo = _art == FaktArt.ding ? widget.quelle.wo : null;
    final hoch = Beweiskarte.hoehe(x, wo, TextScaler.noScaling);
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: weite,
        height: weite / Beweiskarte.breite * hoch,
        child: FittedBox(
          child: SizedBox(
            width: Beweiskarte.breite,
            height: hoch,
            child: Beweispapier(
              art: x.art,
              hell: false,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Beweiskarte(x, unter: wo, wer: widget.quelle.wer, nummer: 1),
                  // Das Sofortbild kommt aus dem Dunkel.
                  if (entwickelt < 1 && rissZu(x.id) == null) Positioned(left: 8, right: 8, top: 8, height: 96, child: ColoredBox(color: Color.lerp(const Color(0xFF3B4238), const Color(0xFF12100E), entwickelt)!.withValues(alpha: 1 - entwickelt))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Das ganze Schriftstück, so wie es gefunden wurde.
  Widget _blatt() => MBlatt(
        echt: true,
        neigung: 0,
        samen: widget.fakt.id.length,
        padding: EdgeInsets.symmetric(horizontal: widget.breit ? 34 : 22, vertical: widget.breit ? 28 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, z) in widget.fakt.zeilen.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 8), child: Text(z, style: MDruckSchrift.maschine.copyWith(fontSize: widget.breit ? 19 : 16, height: 1.36))),
          ],
        ),
      );

  /// Wer es gesagt hat, steht hinter der Karte.
  Widget _aussage(double steht) {
    final x = widget.fakt, wer = widget.quelle.wer;
    final gross = widget.breit ? 370.0 : 270.0;
    const tinte = Color(0xFF211B17);
    final karte = Transform.rotate(
      angle: -0.014,
      child: DecoratedBox(
        decoration: BoxDecoration(color: kartenPapier, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.55), blurRadius: 18, offset: const Offset(2, 9))]),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(color: wer == null ? MDruck.rot : sprecherFarbe(wer.look), child: const SizedBox(width: 9)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(widget.breit ? 26 : 18, 16, widget.breit ? 26 : 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (wer?.name ?? widget.quelle.wo case final von?) Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(von, style: MDruckSchrift.leise.copyWith(fontSize: widget.breit ? 17 : 15, fontWeight: FontWeight.w700))),
                      Text(x.titel, style: TextStyle(fontFamily: MSchriftFamilie.maschine, fontSize: widget.breit ? 29 : 23, height: 1.14, fontWeight: FontWeight.w800, color: tinte)),
                      if (x.text.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(x.text, style: TextStyle(fontFamily: MSchriftFamilie.lesen, fontSize: widget.breit ? 21 : 17.5, height: 1.34, color: tinte))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (wer == null) return karte;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: gross * 0.76,
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: gross,
            minHeight: gross,
            child: Transform.translate(offset: Offset(0, 40 * (1 - steht)), child: ExcludeSemantics(child: LebendesPortrait(look: wer.look, size: gross, kante: sprecherFarbe(wer.look), accent: sprecherFarbe(wer.look)))),
          ),
        ),
        karte,
      ],
    );
  }
}

/// Beim Auffalten endet nur die Unterkante, der Schatten darf überstehen.
class _MitSchatten extends CustomClipper<Rect> {
  const _MitSchatten();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-30, -30, size.width + 30, size.height + 16);

  @override
  bool shouldReclip(_MitSchatten alt) => false;
}
