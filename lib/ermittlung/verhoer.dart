import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/geschichte.dart' show Kapitelton;
import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../party/gespraechsbuehne.dart' show Bauchbinde, Gespraechsbuehne;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'fenster.dart';
import 'kapitel.dart';
import 'stand.dart';

/// Eine Runde des Verhörs. Wer einen Satz antippt, hört ihn noch einmal und sieht der Person dabei
/// ins Gesicht: Beim Satz, der nicht stimmt, weicht der Blick kurz aus. Belegen muss man es trotzdem.
class VerhoerFenster extends StatefulWidget {
  const VerhoerFenster({super.key, required this.stand, required this.verhoer, required this.sprecher, this.stimme, required this.onNachhaken, required this.onWidersprechen, required this.onZu});
  final ErmittlungsStand stand;
  final Verhoer verhoer;
  final Sprecher sprecher;
  final Kapitelstimme? stimme;
  final void Function(int satz) onNachhaken, onWidersprechen;
  final VoidCallback onZu;

  @override
  State<VerhoerFenster> createState() => _VerhoerFensterState();
}

/// Je weiter das Verhör und je dünner die Geduld, desto deutlicher steht es im Gesicht.
PortraitStimmung verhoerStimmung(ErmittlungsStand stand, Verhoer v) {
  final st = stand.verhoerStand(v);
  if (st.geduld * 3 <= v.geduld) return PortraitStimmung.aergerlich;
  if (st.runde > 0 && st.runde == v.runden.length - 1) return PortraitStimmung.erschrocken;
  return PortraitStimmung.misstrauisch;
}

class _VerhoerFensterState extends State<VerhoerFenster> {
  int? _satz, _klingt;
  int _zucken = 0;
  final _bemerkt = <int>{};
  Timer? _regung, _schluss;

  /// Die Person sagt den Satz; nach gut der Hälfte verrät sie sich, wenn er nicht stimmt.
  void _hoere(int i, Behauptung b) {
    final wer = widget.verhoer.person, dauer = widget.stimme?.dauer(wer, b.text) ?? Kapitelstimme.lesezeit(b.text);
    _regung?.cancel();
    _schluss?.cancel();
    unawaited(widget.stimme?.sprich(wer, b.text));
    setState(() => _satz = _klingt = i);
    if (b.bricht.isNotEmpty) {
      _regung = Timer(dauer * 0.55, () {
        Haptics.light();
        Kapitelton.regung(wer);
        setState(() {
          _zucken++;
          _bemerkt.add(i);
        });
      });
    }
    _schluss = Timer(dauer, () => setState(() => _klingt = null));
  }

  void _dann(void Function(int satz) was, int satz) {
    _regung?.cancel();
    _schluss?.cancel();
    widget.stimme?.stopp();
    _klingt = null;
    was(satz);
  }

  @override
  void dispose() {
    _regung?.cancel();
    _schluss?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final v = widget.verhoer;
    final st = widget.stand.verhoerStand(v);
    final r = v.runden[st.runde];
    final hilfeId = 'verhoer:${v.id}.${st.runde}';
    final satz = _satz != null && _satz! < r.behauptungen.length ? _satz : null;
    // Wer das Gesicht nicht sieht oder Bewegung abgeschaltet hat, bekommt es gesagt.
    final sagen = MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context);
    return ErmittlungsFenster(
      titel: v.titel,
      look: widget.sprecher.look,
      stimmung: verhoerStimmung(widget.stand, v),
      spricht: _klingt != null,
      zucken: _zucken,
      onZu: widget.onZu,
      oben: Padding(
        padding: const EdgeInsets.only(top: MMass.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: MMass.s16,
              runSpacing: MMass.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.ermittlung_runde(st.runde + 1, v.runden.length), style: s.marke),
                Restleiste(rest: st.geduld, gesamt: v.geduld, semantik: l.ermittlung_geduld(st.geduld, v.geduld)),
              ],
            ),
            const SizedBox(height: MMass.s4),
            Text(l.ermittlung_verhoer_anleitung, style: s.leise.copyWith(fontSize: 16)),
          ],
        ),
      ),
      kinder: [
        for (final (i, b) in r.behauptungen.indexed)
          WahlZeile(
            l.tagesfall_zitat(b.text),
            icon: _klingt == i ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
            gewaehlt: satz == i,
            stil: s.erzaehler,
            unter: [
              if (sagen && _bemerkt.contains(i)) l.ermittlung_blick,
              if (st.gehoert.contains(i)) ...b.mehr.map((z) => z.text),
            ].join(' ').nichtLeer,
            onTap: () => _hoere(i, b),
          ),
        if (widget.stand.hilfenGelesen(hilfeId) > 0) HilfeSatz(r.hilfe),
      ],
      knoepfe: [
        if (widget.stand.hilfenGelesen(hilfeId) == 0) MKnopf(text: l.ermittlung_hilfe, art: MKnopfArt.leise, onPressed: () => widget.stand.hilfGelesen(hilfeId)),
        MKnopf(text: l.ermittlung_nachhaken, art: MKnopfArt.zweit, onPressed: satz == null || r.behauptungen[satz].mehr.isEmpty ? null : () => _dann(widget.onNachhaken, satz)),
        MKnopf(text: l.ermittlung_widersprechen, icon: Icons.gavel_rounded, onPressed: satz == null ? null : () => _dann(widget.onWidersprechen, satz)),
      ],
    );
  }
}

extension on String {
  String? get nichtLeer => isEmpty ? null : this;
}

/// Der Augenblick, in dem ein Satz platzt: Er steht groß da, wird durchgestrichen, der Beleg
/// schlägt darunter auf und die Person erschrickt.
class WiderlegtMoment extends StatefulWidget {
  const WiderlegtMoment({super.key, required this.satz, required this.beleg, required this.sprecher, required this.onFertig});
  final String satz;
  final Fakt beleg;
  final Sprecher sprecher;
  final VoidCallback onFertig;

  @override
  State<WiderlegtMoment> createState() => _WiderlegtMomentState();
}

class _WiderlegtMomentState extends State<WiderlegtMoment> with SingleTickerProviderStateMixin {
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..addListener(_schlag);
  bool _geschlagen = false;

  void _schlag() {
    if (_geschlagen || _lauf.value < 0.62) return;
    _geschlagen = true;
    Haptics.heavy();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lauf.isAnimating || _lauf.isCompleted) return;
    MediaQuery.disableAnimationsOf(context) ? _lauf.value = 1 : _lauf.forward();
  }

  @override
  void dispose() {
    _lauf.dispose();
    super.dispose();
  }

  void _weiter() => _lauf.value < 0.9 ? _lauf.value = 1 : widget.onFertig();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    return AnimatedBuilder(
      animation: _lauf,
      builder: (context, _) {
        double zwischen(double a, double b, [Curve c = Curves.easeOutCubic]) => c.transform(((_lauf.value - a) / (b - a)).clamp(0.0, 1.0));
        final strich = zwischen(0.18, 0.46, Curves.easeInOutCubic), beleg = zwischen(0.44, 0.64, Curves.easeOutBack), wort = zwischen(0.56, 0.7, Curves.easeInCubic);
        // Beim Aufschlag wackelt das Bild kurz nach.
        final nach = _lauf.value > 0.7 && _lauf.value < 1 ? math.sin((_lauf.value - 0.7) * 95) * (1 - _lauf.value) * 16 : 0.0;
        final texte = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bauchbinde(name: widget.sprecher.name, farbe: sprecherFarbe(widget.sprecher.look)),
            const SizedBox(height: MMass.s12),
            Builder(
              builder: (context) {
                final stil = s.erzaehler.copyWith(fontSize: breit ? 32 : 23, height: 1.35);
                final satz = TextSpan(text: l.tagesfall_zitat(widget.satz), style: DefaultTextStyle.of(context).style.merge(stil).copyWith(color: Color.lerp(f.papier, f.papierLeise, strich)));
                return CustomPaint(foregroundPainter: _Streicher(strich, f.signal, satz, MediaQuery.textScalerOf(context)), child: Text.rich(satz));
              },
            ),
            const SizedBox(height: MMass.s20),
            Opacity(
              opacity: beleg.clamp(0, 1),
              child: Transform.translate(
                offset: Offset((1 - beleg) * 90, 0),
                child: Transform.rotate(
                  angle: -0.018,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: MBlatt(
                      echt: true,
                      child: Row(
                        children: [
                          Icon(faktZeichen(widget.beleg.art), color: MDruck.tinte, size: 24),
                          const SizedBox(width: MMass.s12),
                          Expanded(child: Text(widget.beleg.titel, style: MDruckSchrift.maschine.copyWith(fontSize: 18))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: MMass.s16),
            Opacity(
              opacity: wort.clamp(0, 1),
              child: Transform.scale(
                scale: 1 + (1 - wort) * 1.1,
                alignment: Alignment.centerLeft,
                child: Transform.rotate(
                  angle: -0.05,
                  alignment: Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 18)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 34, 6),
                      child: Semantics(liveRegion: true, child: Text(l.ermittlung_widerlegt.toUpperCase(), style: s.titel.copyWith(fontSize: breit ? 64 : 42, height: 1.1, color: f.signalAuf))),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
        return MFokusFang(
          onZurueck: _weiter,
          child: Transform.translate(
            offset: Offset(nach, nach * 0.4),
            child: MFilmszene(
              onTippen: _weiter,
              figuren: Gespraechsbuehne(sprecher: widget.sprecher.look, farbe: f.signal, stimmung: strich > 0.4 ? PortraitStimmung.erschrocken : PortraitStimmung.misstrauisch),
              text: texte,
              aktionen: [MKnopf(text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: _weiter)],
            ),
          ),
        );
      },
    );
  }
}

/// Ein roter Strich, der sich Zeile für Zeile durch den Satz zieht.
class _Streicher extends CustomPainter {
  const _Streicher(this.weit, this.farbe, this.satz, this.schrift);
  final double weit;
  final Color farbe;
  final TextSpan satz;
  final TextScaler schrift;

  @override
  void paint(Canvas canvas, Size size) {
    if (weit <= 0) return;
    final text = TextPainter(text: satz, textDirection: TextDirection.ltr, textScaler: schrift)..layout(maxWidth: size.width);
    final zeilen = text.computeLineMetrics();
    var rest = weit * zeilen.fold(0.0, (summe, z) => summe + z.width);
    final stift = Paint()
      ..color = farbe
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    for (final (i, z) in zeilen.indexed) {
      if (rest <= 0) break;
      final bis = math.min(rest, z.width), mitte = z.baseline - z.ascent * 0.3, schwung = i.isEven ? 1 : -1;
      canvas.drawPath(
        Path()
          ..moveTo(z.left - 7, mitte + 4 * schwung)
          ..quadraticBezierTo(z.left + bis * 0.5, mitte - 5 * schwung, z.left + bis + 6, mitte - 2 * schwung),
        stift,
      );
      rest -= z.width;
    }
    text.dispose();
  }

  @override
  bool shouldRepaint(_Streicher alt) => alt.weit != weit || alt.farbe != farbe || alt.satz != satz || alt.schrift != schrift;
}
