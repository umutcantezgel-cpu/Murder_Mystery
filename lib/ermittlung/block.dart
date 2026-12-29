import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bausteine.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'weiter.dart';

/// Was man an Zielen schon gesehen hat: Der Strich durch ein erledigtes Ziel wird nur einmal gezogen.
class ZielMerk {
  /// Das Ziel, das zuletzt oben auf dem Zettel stand.
  Ziel? zettel;

  /// Ziele, die im Block schon durchgestrichen sind.
  final Set<String> gestrichen = {};
}

const _papier = MDruck.karteikarte;

/// Der Zettel mit dem nächsten Ziel über der Karte. Ist eines geschafft, streicht der Stift es
/// durch, der Zettel reißt ab, und der nächste liegt darunter. Danach kommt [sonst], wenn keines mehr offen ist.
class ZielZettel extends StatefulWidget {
  const ZielZettel({super.key, required this.ziel, required this.stand, required this.merk, required this.onTap, this.hilfe = false, this.sonst});
  final Ziel? ziel;
  final ErmittlungsStand stand;
  final ZielMerk merk;
  final VoidCallback? onTap;

  /// Kommt man lange nicht voran, schaut unten ein Umschlag mit Hilfe hervor.
  final bool hilfe;
  final Widget? sonst;

  @override
  State<ZielZettel> createState() => _ZielZettelState();
}

class _ZielZettelState extends State<ZielZettel> with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(() => _alt = null);
    });
  Ziel? _alt;
  Timer? _riss;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pruefe();
  }

  @override
  void didUpdateWidget(ZielZettel alt) {
    super.didUpdateWidget(alt);
    _pruefe();
  }

  final _neu = GlobalKey();

  void _pruefe() {
    final merk = widget.merk;
    final vorher = merk.zettel;
    merk.zettel = widget.ziel;
    if (vorher == null || vorher.id == widget.ziel?.id || !widget.stand.erreicht(vorher) || MBewegung.ruhig(context)) return;
    _alt = vorher;
    _lauf.forward(from: 0);
    Klang.instanz.spiele('stift', laut: 0.7, nach: const Duration(milliseconds: 350));
    _riss?.cancel();
    _riss = Timer(const Duration(milliseconds: 1150), () => Klang.instanz.spiele('zettel', laut: 0.6));
  }

  @override
  void dispose() {
    _riss?.cancel();
    _lauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Liegt darüber das alte Blatt, steht dieses eine Ebene tiefer; der Schlüssel behält ihm die Wahl am Controller.
    final neu = KeyedSubtree(key: _neu, child: widget.ziel == null ? (widget.sonst ?? const SizedBox.shrink()) : _Zettel(text: widget.ziel!.text, onTap: widget.onTap));
    final alt = _alt;
    if (alt == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          neu,
          if (widget.hilfe && widget.ziel != null) _Lasche(onTap: widget.onTap),
        ],
      );
    }
    return AnimatedBuilder(
      animation: _lauf,
      builder: (context, _) {
        final t = _lauf.value;
        double teil(double von, double bis) => ((t - von) / (bis - von)).clamp(0.0, 1.0);
        final weg = Curves.easeInCubic.transform(teil(0.6, 1));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Opacity(opacity: teil(0.52, 0.7), child: neu),
            IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: 1 - teil(0.86, 1),
                  child: Transform.translate(
                    offset: Offset(weg * 26, weg * 260),
                    child: Transform.rotate(alignment: Alignment.topLeft, angle: weg * 0.62, child: _Zettel(text: alt.text, strich: Curves.easeInOut.transform(teil(0.18, 0.5)), onTap: null)),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Ein Umschlag, der unter dem Zettel hervorrutscht.
class _Lasche extends StatelessWidget {
  const _Lasche({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, v, kind) => ClipRect(child: Align(alignment: Alignment.bottomLeft, heightFactor: v.clamp(0.0, 1.0), child: kind)),
      child: Padding(
        padding: const EdgeInsets.only(left: 18, bottom: 6, right: 4),
        child: Semantics(
          button: true,
          liveRegion: true,
          child: Material(
            color: _kraft,
            elevation: 3,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mail_rounded, size: 20, color: f.signal),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Text(L.of(context).ermittlung_stockt, style: TextStyle(fontFamily: MSchriftFamilie.maschine, fontSize: breit ? 17 : 16, height: 1.15, fontWeight: FontWeight.w700, color: MDruck.tinte)),
                      ),
                      if (breit && Eingabe.tastatur) const Padding(padding: EdgeInsets.only(left: 12), child: MTaste('Z', pad: 'X', farbe: MDruck.tinte)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _kraft = Color(0xFFDCC394);

/// Ein Blatt vom Block, mit Klebestreifen über der Karte befestigt.
class _Zettel extends StatelessWidget {
  const _Zettel({required this.text, required this.onTap, this.strich = 0});
  final String text;
  final VoidCallback? onTap;
  final double strich;

  /// Neben den drei Knöpfen bleibt am kleinen Handy wenig Platz: Lange Sätze schreibt die Hand enger.
  (double, int) _enger(BuildContext context) {
    final rand = MediaQuery.paddingOf(context).horizontal + 5 * MMass.s8 + 3 * 52 + 6 + 26;
    return _passt(text, math.max(60, math.min(MediaQuery.sizeOf(context).width - rand, 528)), MediaQuery.textScalerOf(context));
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context);
    final (groesse, zeilen) = breit ? (25.0, 3) : _enger(context);
    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: _papier, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 10, offset: const Offset(1, 5))]),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(color: f.signal, child: const SizedBox(width: 6)),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(12, 5, breit ? 20 : 14, 7),
                        child: Center(widthFactor: 1, child: Tintenzeile(text, stil: MDruckSchrift.hand.copyWith(fontSize: _hand(groesse), height: 1.02), strich: strich, zeilen: zeilen)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Schriftgröße und Zeilen, bei denen [text] am Handy ganz auf den Zettel passt.
(double, int) _passt(String text, double platz, TextScaler skala) {
  const stufen = [(20.0, 3), (17.0, 5), (15.5, 7)];
  for (final (groesse, zeilen) in stufen) {
    final satz = TextPainter(text: TextSpan(text: text, style: MDruckSchrift.hand.copyWith(fontSize: _hand(groesse), height: 1.02)), textDirection: TextDirection.ltr, textScaler: skala, maxLines: zeilen)..layout(maxWidth: platz);
    final passt = !satz.didExceedMaxLines;
    satz.dispose();
    if (passt) return (groesse, zeilen);
  }
  return stufen.last;
}

/// „Klare Schrift“ läuft breiter als die Handschrift.
double _hand(double groesse) => MKlareSchrift.an ? groesse * 0.72 : groesse;

/// Handgeschriebenes, das man durchstreichen kann: [strich] zieht den Stift Zeile für Zeile.
class Tintenzeile extends StatelessWidget {
  const Tintenzeile(this.text, {super.key, required this.stil, this.strich = 0, this.zeilen, this.farbe});
  final String text;
  final TextStyle stil;
  final double strich;
  final int? zeilen;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final satz = Text(text, style: stil, maxLines: zeilen, overflow: zeilen == null ? null : TextOverflow.ellipsis);
    if (strich <= 0) return satz;
    return CustomPaint(
      foregroundPainter: _Strich(text, DefaultTextStyle.of(context).style.merge(stil), MediaQuery.textScalerOf(context), strich, zeilen, farbe ?? stil.color ?? MDruck.tinteBlau),
      child: satz,
    );
  }
}

class _Strich extends CustomPainter {
  const _Strich(this.text, this.stil, this.skala, this.v, this.zeilen, this.farbe);
  final String text;
  final TextStyle stil;
  final TextScaler skala;
  final double v;
  final int? zeilen;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final satz = TextPainter(text: TextSpan(text: text, style: stil), textDirection: TextDirection.ltr, textScaler: skala, maxLines: zeilen, ellipsis: zeilen == null ? null : '…')..layout(maxWidth: size.width + 0.5);
    final linien = satz.computeLineMetrics();
    var rest = linien.fold(0.0, (a, m) => a + m.width) * v;
    final stift = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final (i, m) in linien.indexed) {
      if (rest <= 0) break;
      final w = math.min(rest, m.width);
      rest -= m.width;
      final y = m.baseline - m.ascent * 0.3;
      final p = Path()..moveTo(m.left - 4, y + (i.isEven ? 2 : -1));
      for (var x = 0.0; x < w; x += 14) {
        final z = math.min(x + 14, w + 4);
        p.lineTo(m.left + z, y + math.sin(z * 0.045 + i * 2) * 1.6 - z / math.max(1, m.width) * 2);
      }
      canvas.drawPath(p, stift);
    }
    satz.dispose();
  }

  @override
  bool shouldRepaint(_Strich alt) => alt.v != v || alt.text != text || alt.stil != stil;
}

/// Alle Ziele auf dem Notizblock: Erledigtes ist durchgestrichen, Hilfen stecken in Umschlägen,
/// die man selbst aufreißt.
class ZieleFenster extends StatefulWidget {
  const ZieleFenster({super.key, required this.stand, required this.onZu, this.name, this.merk, this.onRueckblick, this.onNotizbuch});
  final ErmittlungsStand stand;
  final VoidCallback onZu;

  /// Wie jemand heißt, für den nächsten Schritt.
  final String Function(String id)? name;
  final ZielMerk? merk;

  /// „Was bisher geschah“ noch einmal ansehen.
  final VoidCallback? onRueckblick;

  /// Zur Fallwand, wenn dort noch Fäden fehlen.
  final VoidCallback? onNotizbuch;

  @override
  State<ZieleFenster> createState() => _ZieleFensterState();
}

class _ZieleFensterState extends State<ZieleFenster> with TickerProviderStateMixin {
  late final _auf = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final _stift = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final ZielMerk _merk = widget.merk ?? ZielMerk();

  /// Was seit dem letzten Mal erledigt wurde.
  late final Set<String> _frisch = {
    for (final z in widget.stand.ziele)
      if (widget.stand.erreicht(z) && !_merk.gestrichen.contains(z.id)) z.id,
  };
  bool _an = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_an) return;
    _an = true;
    if (MBewegung.ruhig(context)) {
      _auf.value = _stift.value = 1;
    } else {
      Klang.instanz.spiele('blatt', varianten: 4, laut: 0.5);
      _auf.forward().whenComplete(() {
        if (!mounted) return;
        if (_frisch.isNotEmpty) Klang.instanz.spiele('stift', laut: 0.6);
        _stift.forward();
      });
    }
    _merk.gestrichen.addAll(_frisch);
  }

  @override
  void dispose() {
    _auf.dispose();
    _stift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    return MFokusFang(
      onZurueck: widget.onZu,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final blockB = breit ? math.min(720.0, w * 0.62) : w - MMass.s20;
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: 1.1, colors: [f.grund.withValues(alpha: 0.62), f.grund.withValues(alpha: 0.94)])))),
              Padding(
                padding: EdgeInsets.fromLTRB(0, rand.top + (breit ? 44 : 60), 0, rand.bottom + (breit ? 28 : 14)),
                child: Column(
                  children: [
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _auf,
                        builder: (context, kind) {
                          final v = Curves.easeOutBack.transform(_auf.value);
                          return Opacity(
                            opacity: (_auf.value * 2).clamp(0.0, 1.0),
                            child: Transform.translate(offset: Offset(0, (1 - v) * h * 0.24), child: Transform.rotate(angle: (1 - v) * 0.09 + (breit ? -0.012 : 0), child: kind)),
                          );
                        },
                        child: Align(
                          alignment: breit ? Alignment.center : Alignment.topCenter,
                          child: SizedBox(width: blockB, child: ListenableBuilder(listenable: widget.stand, builder: (context, _) => _block(context, breit, h))),
                        ),
                      ),
                    ),
                    if (widget.onRueckblick case final r?)
                      Padding(
                        padding: const EdgeInsets.only(top: MMass.s16),
                        child: MKnopf(text: l.ermittlung_rueck, art: MKnopfArt.zweit, icon: Icons.movie_outlined, onPressed: r),
                      ),
                  ],
                ),
              ),
              Positioned(top: rand.top + (breit ? MMass.s20 : MMass.s8), right: breit ? MMass.s20 : MMass.s8, child: ZuKnopf(onZu: widget.onZu)),
            ],
          );
        },
      ),
    );
  }

  Widget _block(BuildContext context, bool breit, double h) {
    final l = L.of(context);
    final stand = widget.stand;
    final (da, alle) = stand.amRand;
    final offen = [for (final z in stand.ziele) if (!stand.erreicht(z)) z], fertig = [for (final z in stand.ziele.reversed) if (stand.erreicht(z)) z];
    const bindung = 34.0;
    return CustomPaint(
      painter: const _Block(bindung),
      child: Padding(
        padding: const EdgeInsets.only(top: bindung, bottom: 14),
        child: ClipRect(
          child: RollFlaeche(
            child: CustomPaint(
              painter: const _Karo(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: math.min(h * 0.5, 460)),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(breit ? 44 : 20, 14, breit ? 44 : 18, MMass.s32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(stand.kapitel.titel, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 18 : 16, fontWeight: FontWeight.w700)),
                      Semantics(header: true, child: MGanzeWorte(l.ermittlung_ziele, minimum: 20, stil: MDruckSchrift.titel.copyWith(fontSize: breit ? 42 : 30, height: 1.08))),
                      for (final z in offen) _offen(context, z, breit),
                      if (offen.isEmpty && !stand.berichtOffen && !stand.zuEnde)
                        if (schrittZiel(l, stand, widget.name ?? (_) => '') case final z?) _offen(context, z, breit, schritt: true),
                      if (stand.offeneSchluesse > 0) _faden(context, l.ermittlung_offene_schluesse(stand.offeneSchluesse), breit),
                      if (fertig.isNotEmpty) const SizedBox(height: MMass.s20),
                      for (final (i, z) in fertig.indexed) _fertig(context, z, breit, i, fertig.length),
                      if (alle > 0) _amRand(context, da, alle, breit),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _offen(BuildContext context, Ziel z, bool breit, {bool schritt = false}) {
    final l = L.of(context), stand = widget.stand;
    final hilfen = stand.hilfen(z);
    return Padding(
      padding: EdgeInsets.only(top: breit ? MMass.s24 : MMass.s20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.only(top: breit ? 5 : 3), child: CustomPaint(size: Size.square(breit ? 26 : 22), painter: const _Kaestchen(0))),
          SizedBox(width: breit ? MMass.s16 : MMass.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(z.text, style: MDruckSchrift.hand.copyWith(fontSize: _hand(breit ? 32 : 26), height: 1.08)),
                for (final (i, h) in hilfen.indexed) _Streifen(key: ValueKey('hilfe-${z.id}-$i'), text: h, nr: i, breit: breit),
                if (stand.mehrHilfe(z))
                  Padding(
                    padding: const EdgeInsets.only(top: MMass.s12),
                    child: Umschlag(key: ValueKey('umschlag-${z.id}-${hilfen.length}'), text: stand.siegelHeil ? l.siegel_hilfe : (hilfen.isEmpty ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe), onAuf: () => stand.hilf(z)),
                  )
                else if (stand.gefuehrt(z)) ...[
                  if (weiter(stand) case final w?) _Streifen(key: ValueKey('schritt-${w.id}'), text: schrittSatz(l, w, widget.name ?? (_) => ''), nr: hilfen.length, breit: breit),
                ] else if (!schritt && weiter(stand) != null)
                  Padding(
                    padding: const EdgeInsets.only(top: MMass.s12),
                    child: Umschlag(key: ValueKey('schritt-${z.id}'), text: stand.siegelHeil ? l.siegel_hilfe : l.ermittlung_schritt, onAuf: () => stand.fuehre(z)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fertig(BuildContext context, Ziel z, bool breit, int i, int zahl) {
    final stil = MDruckSchrift.hand.copyWith(fontSize: _hand(breit ? 24 : 21), height: 1.08, color: MDruck.tinteBlau.withValues(alpha: 0.62));
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: AnimatedBuilder(
        animation: _stift,
        builder: (context, _) {
          final v = _frisch.contains(z.id) ? _stift.value : 1.0;
          return Semantics(
            checked: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: EdgeInsets.only(top: breit ? 3 : 2, left: 3), child: CustomPaint(size: Size.square(breit ? 20 : 18), painter: _Kaestchen(((v - 0.6) / 0.4).clamp(0.0, 1.0)))),
                SizedBox(width: breit ? 19 : 13),
                Expanded(child: Align(alignment: Alignment.centerLeft, child: Tintenzeile(z.text, stil: stil, strich: (v / 0.6).clamp(0.0, 1.0)))),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Zwei Dinge gehören zusammen: ein roter Faden quer über das Blatt, der zur Fallwand führt.
  Widget _faden(BuildContext context, String text, bool breit) => Padding(
        padding: const EdgeInsets.only(top: MMass.s24),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const ValueKey('block-faden'),
            onTap: widget.onNotizbuch,
            child: CustomPaint(
              painter: const _Faden(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 26, 4, 10),
                child: Row(
                  children: [
                    Expanded(child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 18 : 16, height: 1.3))),
                    if (widget.onNotizbuch != null) const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.chevron_right_rounded, color: MDruck.rot, size: 30)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  /// Für jede Kleinigkeit abseits des Falls ein Kreis; gefundene sind ausgemalt.
  Widget _amRand(BuildContext context, int da, int alle, bool breit) => Padding(
        padding: const EdgeInsets.only(top: MMass.s24),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 7,
          runSpacing: 6,
          children: [
            Padding(padding: const EdgeInsets.only(right: 6), child: Text(L.of(context).ermittlung_am_rand(da, alle), style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 15.5))),
            for (var i = 0; i < alle; i++) CustomPaint(size: const Size.square(17), painter: _Kreis(i < da, i)),
          ],
        ),
      );
}

/// Ein verschlossener Umschlag mit Siegel. Antippen bricht es, dann kommt der Zettel heraus.
class Umschlag extends StatefulWidget {
  const Umschlag({super.key, required this.text, required this.onAuf});
  final String text;
  final VoidCallback onAuf;

  @override
  State<Umschlag> createState() => _UmschlagState();
}

class _UmschlagState extends State<Umschlag> with SingleTickerProviderStateMixin {
  late final _v = AnimationController(vsync: this, duration: const Duration(milliseconds: 460))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onAuf();
    });
  bool _nah = false;

  void _auf() {
    if (_v.isAnimating || _v.isCompleted) return;
    Haptics.light();
    Klang.instanz.spiele('siegel', laut: 0.45, tonhoehe: 1.25);
    if (MBewegung.ruhig(context)) return widget.onAuf();
    _v.forward();
  }

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      child: AnimatedScale(
        scale: _nah ? 1.04 : 1,
        duration: MBewegung.schnell(context),
        child: AnimatedBuilder(
          animation: _v,
          builder: (context, kind) => CustomPaint(painter: _UmschlagBild(Curves.easeInOut.transform(_v.value), f.signal, _nah), child: kind),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: _auf,
              onHover: (an) => setState(() => _nah = an),
              onFocusChange: (an) => setState(() => _nah = an),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 172, minHeight: 74),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 46, 20, 9),
                  child: Text(widget.text, textAlign: TextAlign.center, style: TextStyle(fontFamily: MSchriftFamilie.maschine, fontSize: 18, height: 1.1, fontWeight: FontWeight.w700, color: MDruck.tinte)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UmschlagBild extends CustomPainter {
  const _UmschlagBild(this.v, this.siegel, this.nah);
  final double v;
  final Color siegel;
  final bool nah;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final koerper = Rect.fromLTWH(0, 0, w, h);
    const kraft = _kraft, kraftDunkel = Color(0xFFBE9F68);
    canvas
      ..drawRect(koerper.shift(const Offset(1, 3)), Paint()..color = Colors.black.withValues(alpha: nah ? 0.42 : 0.3)..maskFilter = MaskFilter.blur(BlurStyle.normal, nah ? 6 : 3))
      ..drawRect(koerper, Paint()..color = kraft);
    // Seitliche Falze.
    final falz = Paint()..color = kraftDunkel.withValues(alpha: 0.7)..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas
      ..drawLine(Offset(0, h), Offset(w * 0.4, h * 0.46), falz)
      ..drawLine(Offset(w, h), Offset(w * 0.6, h * 0.46), falz);
    // Offen sieht man innen das Papier.
    final spitze = h * 0.54 * math.cos(v * math.pi);
    if (v > 0.5) {
      canvas
        ..drawRect(Rect.fromLTWH(4, -20 * (v - 0.5), w - 8, h * 0.3), Paint()..color = _papier)
        ..drawRect(Rect.fromLTWH(0, 0, w, 3), Paint()..color = kraftDunkel);
    }
    final klappe = Path()
      ..moveTo(0, 0)
      ..lineTo(w / 2 - 8, spitze - spitze.sign * 3)
      ..quadraticBezierTo(w / 2, spitze + spitze.sign * 2, w / 2 + 8, spitze - spitze.sign * 3)
      ..lineTo(w, 0)
      ..close();
    if (v <= 0.5) {
      canvas
        ..drawPath(klappe.shift(const Offset(0, 2)), Paint()..color = Colors.black.withValues(alpha: 0.24)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
        ..drawPath(klappe, Paint()..color = Color.lerp(const Color(0xFFE7D2A8), kraftDunkel, v)!)
        ..drawPath(klappe, falz);
    }
    // Das Siegel bricht in zwei Hälften.
    final bruch = (v * 3).clamp(0.0, 1.0);
    if (bruch < 1) {
      for (final seite in [-1.0, 1.0]) {
        canvas
          ..save()
          ..translate(w / 2 + seite * bruch * 16, h * 0.44 + bruch * 14)
          ..rotate(seite * bruch * 0.7)
          ..clipRect(seite < 0 ? const Rect.fromLTRB(-16, -16, 0, 16) : const Rect.fromLTRB(0, -16, 16, 16));
        final farbe = siegel.withValues(alpha: 1 - bruch);
        canvas
          ..drawCircle(Offset.zero, 11, Paint()..color = farbe)
          ..drawCircle(Offset.zero, 7, Paint()..color = Colors.black.withValues(alpha: 0.22 * (1 - bruch))..style = PaintingStyle.stroke..strokeWidth = 1.6)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_UmschlagBild alt) => alt.v != v || alt.siegel != siegel || alt.nah != nah;
}

/// Eine Hilfe, frisch aus dem Umschlag gezogen.
class _Streifen extends StatelessWidget {
  const _Streifen({super.key, required this.text, required this.nr, required this.breit});
  final String text;
  final int nr;
  final bool breit;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (context, v, kind) => ClipRect(
          clipper: _Unten(v),
          child: Align(alignment: Alignment.bottomLeft, heightFactor: v, child: Transform.rotate(angle: (nr.isEven ? -0.007 : 0.008) * v, child: kind)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, MMass.s12, 4, 3),
          child: Semantics(
            liveRegion: true,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 5, offset: const Offset(1, 3))]),
              child: Padding(padding: const EdgeInsets.fromLTRB(14, 9, 14, 11), child: Text(text, style: MDruckSchrift.maschine.copyWith(fontSize: breit ? 17 : 15, height: 1.35))),
            ),
          ),
        ),
      );
}

/// Seitlich und unten darf der Schatten überstehen, oben kommt der Streifen aus dem Schlitz.
class _Unten extends CustomClipper<Rect> {
  const _Unten(this.v);
  final double v;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-20, 0, size.width + 20, size.height + 12);

  @override
  bool shouldReclip(_Unten alt) => alt.v != v;
}

/// Der Block: Pappe, ein paar Blätter und oben die Drahtbindung.
class _Block extends CustomPainter {
  const _Block(this.bindung);
  final double bindung;

  @override
  void paint(Canvas canvas, Size size) {
    final ganz = Rect.fromLTRB(0, 8, size.width, size.height);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(ganz.shift(const Offset(3, 9)), const Radius.circular(6)), Paint()..color = Colors.black.withValues(alpha: 0.6)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14))
      ..drawRRect(RRect.fromRectAndRadius(ganz.shift(const Offset(2, 5)), const Radius.circular(6)), Paint()..color = const Color(0xFF6E4B2C));
    for (final (i, ton) in const [Color(0xFFCFC4AD), Color(0xFFDDD4C0), Color(0xFFEAE2D1)].indexed) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(1.0 * i, 8, size.width - 1.0 * i, size.height - 3.0 * i), const Radius.circular(4)), Paint()..color = ton);
    }
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(3, 8, size.width - 3, size.height - 10), const Radius.circular(3)), Paint()..color = _papier);
    // Gelocht und mit Draht gebunden.
    final zahl = ((size.width - 40) / 27).floor();
    final schritt = (size.width - 40) / zahl;
    final draht = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round;
    for (var i = 0; i <= zahl; i++) {
      final x = 20 + i * schritt;
      canvas.drawCircle(Offset(x, 21), 4.6, Paint()..color = const Color(0xFF1A1310));
      for (final (dx, farbe) in const [(-2.2, Color(0xFF6E6A66)), (2.2, Color(0xFFC9C4BC))]) {
        canvas.drawPath(
          Path()
            ..moveTo(x + dx, 21)
            ..cubicTo(x + dx - 5, 12, x + dx - 4, 0, x + dx, 0)
            ..cubicTo(x + dx + 3, 0, x + dx + 3, 6, x + dx + 2, 9),
          draht..color = farbe,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Block alt) => false;
}

/// Kariertes Papier.
class _Karo extends CustomPainter {
  const _Karo();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = MDruck.linieBlau.withValues(alpha: 0.16)..strokeWidth = 1;
    for (var y = 11.5; y < size.height; y += 23) {
      canvas.drawLine(Offset(3, y), Offset(size.width - 3, y), p);
    }
    for (var x = 23.5; x < size.width - 3; x += 23) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_Karo alt) => false;
}

/// Ein von Hand gezogenes Kästchen; [haken] zieht den Haken.
class _Kaestchen extends CustomPainter {
  const _Kaestchen(this.haken);
  final double haken;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stift = Paint()..color = haken > 0 ? MDruck.tinteBlau.withValues(alpha: 0.55) : MDruck.tinteBlau..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.02, s * 0.08)
        ..lineTo(s * 0.98, s * 0.02)
        ..lineTo(s * 0.93, s * 0.97)
        ..lineTo(s * 0.06, s * 0.93)
        ..lineTo(s * 0.04, 0),
      stift,
    );
    if (haken <= 0) return;
    final weg = Path()
      ..moveTo(s * 0.14, s * 0.46)
      ..lineTo(s * 0.42, s * 0.8)
      ..lineTo(s * 1.2, -s * 0.22);
    final mass = weg.computeMetrics().first;
    canvas.drawPath(mass.extractPath(0, mass.length * haken), stift..color = MDruck.rot..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_Kaestchen alt) => alt.haken != haken;
}

class _Kreis extends CustomPainter {
  const _Kreis(this.voll, this.nr);
  final bool voll;
  final int nr;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.width / 2 - 1.5;
    final stift = Paint()..color = MDruck.tinteBlau..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCenter(center: m, width: r * 2, height: r * 1.86), nr * 1.3, 6.5, false, stift);
    if (!voll) return;
    canvas
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: m, radius: r)));
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(m + Offset(i * 3.4 - 6, 8), m + Offset(i * 3.4 + 6, -8), stift);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Kreis alt) => alt.voll != voll;
}

/// Roter Faden, zwischen zwei Nadeln gespannt.
class _Faden extends CustomPainter {
  const _Faden();

  @override
  void paint(Canvas canvas, Size size) {
    const y = 11.0;
    final a = const Offset(10, y), b = Offset(size.width - 12, y + 2), m = Offset(size.width * 0.5, y + 15);
    final faden = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
    canvas
      ..drawPath(faden.shift(const Offset(1, 3)), Paint()..color = Colors.black.withValues(alpha: 0.22)..style = PaintingStyle.stroke..strokeWidth = 2.4)
      ..drawPath(faden, Paint()..color = MDruck.rot..style = PaintingStyle.stroke..strokeWidth = 2.4);
    for (final p in [a, b]) {
      canvas
        ..drawCircle(p + const Offset(1.5, 3), 6, Paint()..color = Colors.black.withValues(alpha: 0.25))
        ..drawCircle(p, 6, Paint()..color = const Color(0xFF2F2A26))
        ..drawCircle(p - const Offset(2, 2), 1.8, Paint()..color = Colors.white.withValues(alpha: 0.6));
    }
  }

  @override
  bool shouldRepaint(_Faden alt) => false;
}
