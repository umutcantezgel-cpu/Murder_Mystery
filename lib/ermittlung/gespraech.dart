import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'beweiskarte.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'taten.dart';
import 'wohin.dart';

/// Gespräch mit einer Person: Sie steht groß vor einem, die Fragen liegen einem auf der Zunge. Eine
/// Frage fliegt zu ihr hinüber, die Beweise stecken griffbereit in der Tasche.
class GespraechsFenster extends StatefulWidget {
  const GespraechsFenster({super.key, required this.stand, required this.person, required this.sprecher, required this.onThema, required this.onZeigen, required this.onVerhoer, required this.onZu, this.onFrueher, this.ich});
  final ErmittlungsStand stand;
  final String person;
  final Sprecher sprecher;
  final void Function(Thema t) onThema;
  final VoidCallback onZeigen;
  final void Function(Verhoer v) onVerhoer;
  final VoidCallback onZu;

  /// Was die Person in früheren Kapiteln gesagt hat; `null` beim ersten Treffen.
  final VoidCallback? onFrueher;

  /// Das eigene Gesicht. Es steht neben der Antwort und wird hier schon einmal vorgemalt.
  final LookDef? ich;

  @override
  State<GespraechsFenster> createState() => _GespraechsFensterState();
}

class _GespraechsFensterState extends State<GespraechsFenster> with TickerProviderStateMixin {
  late final _auftritt = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _flug = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  final _blick = ValueNotifier<Offset?>(null);

  /// Die Frage, die gerade gestellt wird.
  Thema? _gestellt;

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
    _flug.dispose();
    _blick.dispose();
    super.dispose();
  }

  void _frage(Thema t) {
    if (_gestellt != null) return;
    Klang.instanz.spiele('karte', laut: 0.6);
    Haptics.light();
    if (MBewegung.ruhig(context)) return widget.onThema(t);
    setState(() => _gestellt = t);
    _blick.value = null;
    _flug.forward().whenComplete(() {
      if (mounted) widget.onThema(t);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final stand = widget.stand, wer = widget.sprecher;
    final farbe = sprecherFarbe(wer.look);
    final verhoer = stand.verhoerMit(widget.person);
    final schlaeft = schlaeftFest(stand, widget.person);
    final themen = stand.themen(widget.person);
    // Neues zuerst; was man schon gefragt hat, lässt sich noch einmal hören.
    final fragen = [...themen.where((t) => !stand.gefragt(t)), ...themen.where(stand.gefragt)];
    return MFokusFang(
      onZurueck: widget.onZu,
      child: LayoutBuilder(
        builder: (context, box) {
          final h = box.maxHeight, w = box.maxWidth;
          final mitFigur = h >= 520 && MediaQuery.textScalerOf(context).scale(10) <= 15;
          // Auf niedrigen Bildschirmen (Laptop, Browser mit Leisten) rückt alles etwas zusammen.
          final flach = breit && h < 820;
          final seite = breit ? 56.0 : MMass.s20;
          final figur = breit ? math.min(h * 0.94, w * 0.54) : math.min(w * 1.24, h * 0.6);
          // Mit wenigen Fragen rückt die Person auf dem Handy tiefer, damit unter ihr kein Loch bleibt.
          final tief = breit ? 0.0 : math.max(0, 4 - fragen.length) * 0.032 * h;
          final platz = breit ? Rect.fromLTWH(w * 0.72 - figur / 2, h - figur, figur, figur) : Rect.fromLTWH((w - figur) / 2, rand.top + h * 0.1 + tief, figur, figur);
          // Dort steht sie gleich, wenn sie antwortet; mit der Frage tritt sie schon dahin.
          final danach = breit ? math.min(h * 0.73, 660.0) : math.min(h * 0.5, (w - 40) * 0.92);
          final antwort = Rect.fromLTWH(breit ? w - danach - w * 0.063 : w - danach * 0.93, h * (breit ? 0.835 : 0.73) - danach, danach, danach);
          final kopf = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MSignalstrich(farbe: farbe),
              const SizedBox(height: 10),
              Semantics(header: true, child: MGanzeWorte(wer.name, minimum: 24, stil: s.titel.copyWith(fontSize: flach ? 56 : (breit ? 72 : 42), height: 1, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)]))),
              if (wer.rolle.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(wer.rolle, style: s.leise.copyWith(fontSize: breit ? 20 : 16, color: f.papier, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 10)]))),
            ],
          );
          final liste = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: RollFlaeche(
                  padding: EdgeInsets.fromLTRB(breit ? 56 : MMass.s16, MMass.s16, breit ? 24 : MMass.s16, breit ? MMass.s24 : MMass.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [for (final (i, t) in fragen.indexed) _streifen(i, t, fragen.length, breit)],
                  ),
                ),
              ),
              Padding(padding: EdgeInsets.fromLTRB(seite, 0, seite, rand.bottom + (breit ? 44 : MMass.s20)), child: _griffe(l, verhoer, breit, fertig: themen.every(stand.gefragt))),
            ],
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              if (widget.ich case final ich?) Positioned(left: 0, top: 0, child: PortraitVorrat([(ich, sprecherFarbe(ich))], size: danach)),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(breit ? 0.44 : 0, -0.2),
                      radius: breit ? 0.95 : 1.05,
                      colors: [Color.lerp(f.grund, farbe, 0.42)!.withValues(alpha: 0.5), f.grund.withValues(alpha: 0.93)],
                    ),
                  ),
                ),
              ),
              if (mitFigur)
                Positioned.fromRect(
                  rect: platz,
                  child: ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: _flug,
                      builder: (context, kind) {
                        final v = Curves.easeInOutCubic.transform(_flug.value);
                        final d = Rect.lerp(platz, antwort, v)!;
                        return Transform.translate(offset: d.topLeft - platz.topLeft, child: Transform.scale(scale: d.width / platz.width, alignment: Alignment.topLeft, child: kind));
                      },
                      child: Transform.flip(
                        flipX: true,
                        child: LebendesPortrait(look: wer.look, size: figur, stimmung: schlaeft ? PortraitStimmung.schlafend : (verhoer == null ? PortraitStimmung.freundlich : PortraitStimmung.misstrauisch), schaut: _blick, kante: farbe, accent: farbe),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: h * (breit ? 0.3 : 0.6) - tief,
                child: IgnorePointer(
                  child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment(0, breit ? 1 : 0), colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.94)]))),
                ),
              ),
              if (!breit) Positioned(left: seite, top: rand.top + MMass.s16, width: w - seite - 72, child: kopf),
              if (breit)
                // Die Fragen beginnen unter dem Namen, wie viele Zeilen er auch braucht.
                Positioned(
                  left: 0,
                  right: w * 0.42,
                  top: rand.top + MMass.s32,
                  bottom: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(padding: EdgeInsets.only(left: seite, right: w * 0.18 - seite), child: kopf),
                      Expanded(child: liste),
                    ],
                  ),
                )
              else
                Positioned(left: 0, right: 0, top: mitFigur ? h * 0.44 : rand.top + 140, bottom: 0, child: liste),
              Positioned(
                top: rand.top + (breit ? MMass.s20 : MMass.s8),
                right: breit ? MMass.s20 : MMass.s8,
                child: ZuKnopf(onZu: widget.onZu),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Beweise in der Tasche und, wenn man genug weiß, der Schritt zum Verhör. Ist alles gefragt ([fertig]), geht es
  /// mit derselben Taste hinaus, sonst stellte sie die letzte Frage immer wieder.
  Widget _griffe(L l, Verhoer? verhoer, bool breit, {required bool fertig}) {
    final buch = widget.stand.notizbuch;
    // Das Ziel sagt, dass man etwas zeigen soll, und diese Person hat es noch nicht gesehen: Dann ist das der nächste Schritt.
    final zeigen = fertig && verhoer == null && sollSehen(widget.stand, widget.person) != null;
    return Wrap(
      spacing: MMass.s12,
      runSpacing: MMass.s12,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        if (widget.stand.gespraechMit(widget.person) != null)
          _Tasche(
            karten: [
              for (final x in buch.length > 3 ? buch.sublist(buch.length - 3) : buch)
                Beweispapier(art: x.art, hell: false, child: Beweiskarte(x, nummer: buch.indexOf(x) + 1)),
            ],
            text: l.ermittlung_zeigen,
            gross: breit,
            dran: zeigen,
            onZeigen: widget.onZeigen,
          ),
        if (verhoer != null) MKnopf(text: l.ermittlung_verhoer, art: MKnopfArt.gefahr, icon: Icons.gavel_rounded, onPressed: () => widget.onVerhoer(verhoer)),
        if (widget.onFrueher case final f?) MKnopf(text: l.kartei_frueher, art: MKnopfArt.leise, icon: Icons.history_rounded, onPressed: f),
        if (fertig) MKnopf(key: const ValueKey('weitergehen'), text: l.ermittlung_weitergehen, art: verhoer == null && !zeigen ? MKnopfArt.haupt : MKnopfArt.zweit, taste: verhoer == null && !zeigen ? 'E' : null, icon: Icons.directions_walk_rounded, onPressed: widget.onZu),
      ],
    );
  }

  /// Von links schieben sie sich herein; die gestellte fliegt hinüber, die anderen treten zurück.
  Widget _streifen(int i, Thema t, int n, bool breit) => AnimatedBuilder(
        animation: Listenable.merge([_auftritt, _flug]),
        builder: (context, kind) {
          final an = Curves.easeOutCubic.transform((_auftritt.value * (1 + 0.12 * math.min(n - 1, 5)) - 0.12 * math.min(i, 5)).clamp(0.0, 1.0));
          final ich = _gestellt == t;
          final v = ich ? Curves.easeInCubic.transform(_flug.value) : Curves.easeOut.transform((_flug.value * 1.8).clamp(0.0, 1.0));
          return Opacity(
            opacity: (an * (1 - (ich ? v * v : v))).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset((1 - an) * -70 + (ich ? (breit ? 260 * v : 60 * v) : -26 * v), ich && !breit ? -150 * v : 0),
              child: Transform.scale(scale: ich ? 1 - 0.3 * v : 1, child: kind),
            ),
          );
        },
        child: Padding(
          // Die Streifen stehen versetzt, ihre schrägen Kanten laufen in einer Linie.
          padding: EdgeInsets.only(bottom: breit ? 12 : 8, right: breit ? i * 16 : 0),
          child: Fragestreifen(
            key: ValueKey('frage-${t.id}'),
            text: t.frage,
            gefragt: widget.stand.gefragt(t),
            breit: breit,
            onSchau: (an) => _blick.value = an ? Offset(breit ? 0.9 : 0, breit ? 0.55 - math.min(n - 1 - i, 4) * 0.2 : 0.9) : null,
            onTap: () => _frage(t),
          ),
        ),
      );
}

/// Was man sagen könnte, auf einem schrägen Streifen Papier.
class Fragestreifen extends StatefulWidget {
  const Fragestreifen({super.key, required this.text, required this.gefragt, required this.breit, required this.onSchau, required this.onTap});
  final String text;
  final bool gefragt, breit;
  final ValueChanged<bool> onSchau;
  final VoidCallback onTap;

  @override
  State<Fragestreifen> createState() => _FragestreifenState();
}

class _FragestreifenState extends State<Fragestreifen> {
  bool _an = false;

  void _setze(bool an) {
    if (an == _an) return;
    setState(() => _an = an);
    widget.onSchau(an);
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final alt = widget.gefragt && !_an;
    final schrift = _an ? f.signalAuf : (alt ? f.papierLeise : const Color(0xFF211B17));
    final gross = widget.breit ? 24.0 : 18.5;
    return Semantics(
      button: true,
      checked: widget.gefragt ? true : null,
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        transform: Matrix4.translationValues(_an && widget.breit ? 12 : 0, 0, 0),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color: _an ? f.signal : (alt ? f.flaecheHoch.withValues(alpha: 0.86) : kartenPapier),
          shape: MSchraege(schraege: widget.breit ? 18 : 13, side: alt ? BorderSide(color: Colors.white.withValues(alpha: 0.18)) : BorderSide.none),
          shadows: [BoxShadow(color: Colors.black.withValues(alpha: _an ? 0.6 : 0.42), blurRadius: _an ? 20 : 9, offset: const Offset(0, 6))],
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
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border(left: BorderSide(color: alt || _an ? Colors.transparent : f.signal, width: 6))),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: widget.breit ? 68 : 54),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 10, 12, 11),
                        child: Text(widget.text, style: MSchrift.von(context).erzaehler.copyWith(fontSize: gross, height: 1.2, color: schrift)),
                      ),
                    ),
                    if (widget.gefragt) Padding(padding: const EdgeInsets.only(right: 30), child: Icon(Icons.check_rounded, size: 20, color: schrift)) else const SizedBox(width: 22),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Tasche mit den Beweisen: Die letzten drei Karten schauen heraus, hochziehen oder antippen holt sie hervor.
class _Tasche extends StatefulWidget {
  const _Tasche({required this.karten, required this.text, required this.gross, required this.dran, required this.onZeigen});
  final List<Widget> karten;
  final String text;
  final bool gross;

  /// Etwas zu zeigen ist hier der nächste Schritt.
  final bool dran;
  final VoidCallback onZeigen;

  @override
  State<_Tasche> createState() => _TascheState();
}

class _TascheState extends State<_Tasche> {
  double _zug = 0;
  bool _an = false, _los = false;

  void _zeige() {
    if (_los) return;
    _los = true;
    widget.onZeigen();
  }

  @override
  Widget build(BuildContext context) {
    final mass = widget.gross ? 0.62 : 0.5;
    final b = Beweiskarte.breite * mass, schaut = widget.gross ? 84.0 : 58.0;
    final n = widget.karten.length;
    final hoch = math.min(46.0, _zug) + (_an ? 14 : 0);
    return MouseRegion(
      onEnter: (_) => setState(() => _an = true),
      onExit: (_) => setState(() => _an = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _zeige,
        onVerticalDragUpdate: (d) {
          setState(() => _zug = math.max(0, _zug - d.delta.dy));
          if (_zug > 46) _zeige();
        },
        onVerticalDragEnd: (_) => setState(() => _zug = 0),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomLeft,
          children: [
            if (n > 0)
              Positioned(
                left: 4,
                bottom: MMass.tippflaeche - 1,
                height: schaut + 38,
                width: b + (n - 1) * b * 0.52 + 30,
                child: ClipRect(
                  clipper: const _NurOben(),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final (i, k) in widget.karten.indexed)
                        AnimatedPositioned(
                          duration: _zug > 0 ? Duration.zero : MBewegung.schnell(context),
                          left: 10 + i * b * 0.52,
                          top: 60 - hoch + (i - (n - 1) / 2).abs() * 7,
                          child: Transform.rotate(
                            angle: (i - (n - 1) / 2) * 0.1,
                            child: SizedBox(width: b, child: FittedBox(alignment: Alignment.topCenter, child: SizedBox(width: Beweiskarte.breite, height: 230, child: ExcludeSemantics(child: MediaQuery.withNoTextScaling(child: k))))),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(top: n > 0 ? schaut : 0),
              // Undurchsichtig, damit die Karten wirklich dahinter stecken.
              child: DecoratedBox(
                decoration: ShapeDecoration(color: MFarben.von(context).grund, shape: const MSchraege(schraege: 14)),
                child: MKnopf(text: widget.text, art: widget.dran ? MKnopfArt.haupt : MKnopfArt.zweit, taste: widget.dran ? 'E' : null, icon: Icons.back_hand_outlined, onPressed: _zeige),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nach oben dürfen die Karten herausschauen, unten verschwinden sie in der Tasche.
class _NurOben extends CustomClipper<Rect> {
  const _NurOben();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(-60, -200, size.width + 60, size.height);

  @override
  bool shouldReclip(_NurOben alt) => false;
}
