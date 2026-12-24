import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../kabinett/verschicken.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'krimi.dart';
import 'papier.dart';
import 'stand.dart';

const _rotstift = Color(0xFFB3261E);

/// Der Wochenkrimi zum Lesen und Mitraten: links die Teile, die schon erschienen sind, rechts die fünf Verdächtigen mit
/// Zeitungsfoto. Durchstreichen, tippen und am Sonntag nachsehen.
///
/// Ein Fall aus dem Sammelband (`krimi.nummer`) wartet auf niemanden: Dort blättert man selbst zum nächsten Tag.
class KrimiSpiel extends StatefulWidget {
  const KrimiSpiel({super.key, required this.krimi, required this.stand, required this.heute, required this.onZu, required this.onSammelband, this.onNaechster});
  final Wochenkrimi krimi;
  final Zeitungsstand stand;
  final DateTime heute;
  final VoidCallback onZu, onSammelband;

  /// Der nächste offene Fall im Sammelband.
  final VoidCallback? onNaechster;

  @override
  State<KrimiSpiel> createState() => _KrimiSpielState();
}

class _KrimiSpielState extends State<KrimiSpiel> {
  final _neuester = GlobalKey();

  Wochenkrimi get _k => widget.krimi;
  bool get _band => _k.nummer != null;
  String get _kennung => widget.stand.krimiKennung(fall: _k.kennung, woche: _k.woche);
  int get _da => !_band ? _k.erschienen(widget.heute) : (widget.stand.krimi(_kennung).gelesen ? Wochenkrimi.sonntag : math.max(1, widget.stand.aufgeschlagen(_kennung)));

  @override
  void initState() {
    super.initState();
    // Wer schon miträt, kennt den Anfang: gleich zum neuesten Teil.
    final s = widget.stand.krimi(_kennung);
    if (_da > 1 && !s.gelesen && (_band || s.tipp >= 0 || s.gestrichen.isNotEmpty)) _zumNeuesten(Duration.zero);
  }

  void _zumNeuesten(Duration dauer) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_neuester.currentContext case final c?) unawaited(Scrollable.ensureVisible(c, duration: dauer, curve: Curves.easeInOut));
  });

  void _blaettere() {
    Klang.instanz.spiele('blatt', laut: 0.8);
    widget.stand.schlageAuf(_kennung, _da + 1);
    _zumNeuesten(MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 380));
  }

  String _tag(int nr) => DateFormat.EEEE(sprache.value).format(DateTime(_k.montag.year, _k.montag.month, _k.montag.day + nr - 1));

  void _loese() {
    final richtig = widget.stand.krimi(_kennung).tipp == _k.wars;
    Klang.instanz.spiele(richtig ? 'stempel' : 'blatt', laut: 0.9);
    widget.stand.loeseKrimi(_kennung, richtig: richtig);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), s = widget.stand.krimi(_kennung);
    final lesen = MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 18, height: 1.45);
    final leise = MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 15.5, height: 1.3, color: MDruck.tinteLeiseKlar);

    Widget teil(int nr, String text) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(nr == Wochenkrimi.sonntag ? l.zeitung_krimi_so_war_es : _tag(nr), key: nr == _da ? _neuester : null, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 24 : 21, height: 1.15)),
        ),
        const Druckstrich(luft: 6),
        const SizedBox(height: 2),
        Text(text, style: lesen),
        const SizedBox(height: 22),
      ],
    );

    final geschichte = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.zeitung_krimi_reihe, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, fontStyle: FontStyle.italic, height: 1.25)),
        const SizedBox(height: 4),
        Semantics(header: true, child: Text(_k.titel, style: MDruckSchrift.text.copyWith(fontSize: breit ? 44 : 32, height: 1.12, fontWeight: FontWeight.w700, letterSpacing: -0.2))),
        const SizedBox(height: 16),
        for (var i = 1; i <= math.min(_da, 6); i++) teil(i, _k.teile[i - 1].text),
        if (s.gelesen) ...[
          teil(7, _k.teile[6].text),
          Center(child: MStempel(text: s.richtig ? l.zeitung_krimi_richtig : l.zeitung_krimi_falsch, farbe: s.richtig ? const Color(0xFF2F6B3C) : _rotstift, groesse: breit ? 32 : 26, aufschlagen: true)),
          const SizedBox(height: 14),
          if (s.richtig) Text(l.zeitung_krimi_lohn(Zeitungsstand.krimisterne(s.tag), _tag(s.tag)), textAlign: TextAlign.center, style: lesen),
          if (!_band) Text(l.zeitung_krimi_neu, textAlign: TextAlign.center, style: leise),
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                if (widget.onNaechster case final weiter?) _Papierknopf(key: const ValueKey('krimi-naechster'), text: l.zeitung_sammel_naechster, icon: Icons.arrow_forward_rounded, gewaehlt: true, onTap: weiter),
                _Papierknopf(key: const ValueKey('krimi-sammelband'), text: l.zeitung_sammel, icon: Icons.auto_stories_rounded, onTap: widget.onSammelband),
                if (s.richtig)
                  Builder(
                    builder: (knopf) => _Papierknopf(
                      key: const ValueKey('krimi-teilen'),
                      text: l.kab_tag_teilen,
                      icon: Icons.ios_share_rounded,
                      onTap: () => unawaited(
                        gibWeiter(knopf, '${(_band ? l.zeitung_sammel_teilen : l.zeitung_krimi_teilen)(_k.titel, _tag(s.tag))}\n${spielAdresse('/zeitung?raetsel=${_band ? 'sammelband' : 'krimi'}')}'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ] else if (_da == Wochenkrimi.sonntag || (_band && _da == Wochenkrimi.sonntag - 1)) ...[
          DecoratedBox(
            decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 1.6)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(_band ? l.zeitung_sammel_ende : l.zeitung_krimi_ende_heute, textAlign: TextAlign.center, style: lesen),
                  const SizedBox(height: 10),
                  _Papierknopf(key: const ValueKey('krimi-aufloesen'), text: l.zeitung_krimi_aufloesen, icon: Icons.auto_stories_rounded, onTap: s.tipp < 0 ? null : _loese),
                  if (s.tipp < 0) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.zeitung_krimi_erst, textAlign: TextAlign.center, style: leise)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ] else if (_band)
          Center(child: _Papierknopf(key: const ValueKey('krimi-blaettern'), text: l.zeitung_sammel_weiter(_tag(_da + 1)), icon: Icons.arrow_forward_rounded, onTap: _blaettere))
        else
          Text(l.zeitung_krimi_weiter(_tag(_da + 1)), textAlign: TextAlign.center, style: lesen.copyWith(fontStyle: FontStyle.italic)),
      ],
    );

    final leute = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(_k.frage, style: MDruckSchrift.text.copyWith(fontSize: breit ? 27 : 23, height: 1.15, fontWeight: FontWeight.w700))),
        const SizedBox(height: 5),
        if (!s.gelesen) Text(s.tipp < 0 ? l.zeitung_krimi_hilfe : l.zeitung_krimi_getippt(_tag(s.tag)), style: leise),
        const SizedBox(height: 14),
        for (final (i, v) in _k.verdaechtige.indexed)
          _Karte(
            verdacht: v,
            nr: i,
            gestrichen: s.gestrichen.contains(i),
            tipp: s.tipp == i,
            ergebnis: s.gelesen ? (i == _k.wars ? l.zeitung_krimi_wars : l.zeitung_krimi_entlastet(_tag(_k.entlastetAm(i)!))) : null,
            wars: s.gelesen && i == _k.wars,
            breit: breit,
            onStrich: () {
              Klang.instanz.spiele('tippen');
              widget.stand.streicheVerdacht(_kennung, i);
            },
            onTipp: () {
              Klang.instanz.spiele('tippen');
              widget.stand.tippe(_kennung, i, _da);
            },
          ),
      ],
    );

    return Zeitungsrahmen(
      titel: _band ? l.zeitung_sammel : l.zeitung_krimi,
      unter: _band ? '${l.zeitung_krimi_teil(_da)}  ·  ${_k.titel}' : l.zeitung_krimi_teil(_da),
      onZu: widget.onZu,
      knoepfe: [if (!_band) (Icons.auto_stories_rounded, l.zeitung_sammel, widget.onSammelband, 'krimi-zum-sammelband')],
      child: breit
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 11, child: RollFlaeche(padding: const EdgeInsets.fromLTRB(4, 8, 22, 30), child: geschichte)),
                const SizedBox(width: 26),
                Expanded(flex: 10, child: RollFlaeche(padding: const EdgeInsets.fromLTRB(4, 8, 18, 20), child: leute)),
              ],
            )
          : RollFlaeche(
              padding: const EdgeInsets.fromLTRB(6, 12, 6, 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [geschichte, const SizedBox(height: 22), const Druckstrich(doppelt: true), const SizedBox(height: 14), leute]),
                ),
              ),
            ),
    );
  }
}

/// Ein Knopf, wie er auf Zeitungspapier passt.
class _Papierknopf extends StatelessWidget {
  const _Papierknopf({super.key, required this.text, required this.icon, required this.onTap, this.gewaehlt = false});
  final String text;
  final IconData icon;
  final VoidCallback? onTap;
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 21),
    label: Text(text),
    style: OutlinedButton.styleFrom(
      foregroundColor: gewaehlt ? const Color(0xFFFDF8EE) : MDruck.tinte,
      disabledForegroundColor: MDruck.tinteLeiseKlar,
      backgroundColor: gewaehlt ? _rotstift : null,
      side: BorderSide(color: gewaehlt ? _rotstift : MDruck.tinte, width: 1.4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
      textStyle: MDruckSchrift.leise.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      minimumSize: const Size(48, 48),
    ),
  );
}

/// Eine verdächtige Person: Foto, Satz, Rotstift.
class _Karte extends StatelessWidget {
  const _Karte({required this.verdacht, required this.nr, required this.gestrichen, required this.tipp, required this.ergebnis, required this.wars, required this.breit, required this.onStrich, required this.onTipp});
  final Verdacht verdacht;
  final int nr;
  final bool gestrichen, tipp, wars, breit;
  final String? ergebnis;
  final VoidCallback onStrich, onTipp;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), blass = gestrichen && ergebnis == null;
    final tinte = blass ? MDruck.tinteLeiseKlar : MDruck.tinte;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
      decoration: BoxDecoration(color: wars ? textmarker : const Color(0x55FFFFFF), border: Border.all(color: MDruck.tinte, width: tipp || wars ? 2.2 : 1)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkiertesFoto(look: verdacht.look, breite: breit ? 96 : 84, gestrichen: gestrichen, tipp: tipp),
          SizedBox(width: breit ? 18 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: [verdacht.name, if (gestrichen) l.zeitung_krimi_stand_gestrichen, if (tipp) l.zeitung_krimi_stand_tipp].join(', '),
                  excludeSemantics: true,
                  child: Text(
                    verdacht.name,
                    style: MDruckSchrift.text.copyWith(fontSize: breit ? 21 : 19, height: 1.15, fontWeight: FontWeight.w700, color: tinte, decoration: gestrichen ? TextDecoration.lineThrough : null, decorationColor: _rotstift, decorationThickness: 2),
                  ),
                ),
                const SizedBox(height: 3),
                Text(verdacht.satz, style: MDruckSchrift.text.copyWith(fontSize: breit ? 17.5 : 16.5, height: 1.32, color: tinte)),
                const SizedBox(height: 8),
                if (ergebnis != null)
                  Text(ergebnis!, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 16, fontWeight: FontWeight.w700, color: wars ? _rotstift : MDruck.tinteLeiseKlar))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Papierknopf(key: ValueKey('krimi-tipp-$nr'), text: l.zeitung_krimi_tipp, icon: tipp ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, gewaehlt: tipp, onTap: onTipp),
                      IconButton(
                        key: ValueKey('krimi-strich-$nr'),
                        onPressed: onStrich,
                        tooltip: gestrichen ? l.zeitung_krimi_zurueck : l.zeitung_krimi_streichen,
                        icon: Icon(gestrichen ? Icons.undo_rounded : Icons.close_rounded, size: 25),
                        style: IconButton.styleFrom(
                          foregroundColor: MDruck.tinte,
                          minimumSize: const Size.square(48),
                          shape: const RoundedRectangleBorder(side: BorderSide(color: MDruck.tinte, width: 1.4), borderRadius: BorderRadius.all(Radius.circular(4))),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Das Zeitungsfoto einer Person mit dem, was der Rotstift dazu sagt: ein Kreuz, ein Kringel oder nichts.
class MarkiertesFoto extends StatelessWidget {
  const MarkiertesFoto({super.key, required this.look, required this.breite, required this.gestrichen, required this.tipp, this.alsBild = true});
  final LookDef look;
  final double breite;
  final bool gestrichen, tipp;

  /// Aus, wenn das Ganze ohnehin schon in einem `AlsBild` steckt.
  final bool alsBild;

  @override
  Widget build(BuildContext context) {
    final foto = CustomPaint(painter: Personenfoto(look));
    final dauer = MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 320);
    Widget strich(bool da, CustomPainter Function(double) maler) => Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: da ? 1 : 0),
        duration: da ? dauer : Duration.zero,
        curve: Curves.easeInOut,
        builder: (context, t, _) => t == 0 ? const SizedBox.shrink() : CustomPaint(painter: maler(t)),
      ),
    );
    return SizedBox(
      width: breite,
      height: breite * Personenfoto.hoehe,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          alsBild ? AlsBild(child: foto) : foto,
          if (gestrichen) const ColoredBox(color: Color(0x73EDE6D6)),
          strich(gestrichen, _Kreuz.new),
          strich(tipp, _Kringel.new),
        ],
      ),
    );
  }
}

/// Ein Gesicht im Zeitungsdruck: grau, gerastert, mit schmalem Rand.
class Personenfoto extends CustomPainter {
  const Personenfoto(this.look);
  final LookDef look;

  /// Höhe im Verhältnis zur Breite.
  static const hoehe = 1.12;

  static const _grau = ColorFilter.matrix([
    0.38, 0.56, 0.16, 0, 16, //
    0.36, 0.54, 0.16, 0, 12,
    0.33, 0.5, 0.15, 0, 4,
    0, 0, 0, 1, 0,
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(r)
      ..drawRect(r, Paint()..color = const Color(0xFFB8B1A3))
      ..saveLayer(r, Paint()..colorFilter = _grau)
      ..drawRect(r, Paint()..color = const Color(0xFFC9C3B8));
    PortraitPainter(look: look, background: false, fein: false).paint(canvas, size);
    canvas.restore();
    maleRaster(canvas, r, farbe: const Color(0x2E1A1208), dicke: 1.4);
    canvas
      ..restore()
      ..drawRect(r.deflate(0.7), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = MDruck.tinte);
  }

  @override
  bool shouldRepaint(Personenfoto alt) => alt.look != look;
}

abstract class _Rotstift extends CustomPainter {
  const _Rotstift(this.t);
  final double t;

  Paint stift(Size s) => Paint()..color = _rotstift..style = PaintingStyle.stroke..strokeWidth = math.max(2, s.width * 0.045)..strokeCap = StrokeCap.round;

  @override
  bool shouldRepaint(_Rotstift alt) => alt.t != t;
}

class _Kreuz extends _Rotstift {
  const _Kreuz(super.t);

  @override
  void paint(Canvas canvas, Size s) {
    void zug(Offset a, Offset mitte, Offset b, double t) {
      if (t <= 0) return;
      final p = Path()..moveTo(a.dx * s.width, a.dy * s.height)..quadraticBezierTo(mitte.dx * s.width, mitte.dy * s.height, b.dx * s.width, b.dy * s.height);
      final m = p.computeMetrics().first;
      canvas.drawPath(m.extractPath(0, m.length * math.min(t, 1)), stift(s));
    }

    zug(const Offset(0.1, 0.12), const Offset(0.46, 0.58), const Offset(0.93, 0.9), t * 2);
    zug(const Offset(0.9, 0.08), const Offset(0.56, 0.46), const Offset(0.07, 0.93), t * 2 - 1);
  }
}

class _Kringel extends _Rotstift {
  const _Kringel(super.t);

  @override
  void paint(Canvas canvas, Size s) {
    // Einmal herum und ein Stück darüber hinaus, wie von Hand.
    final p = Path();
    const schritte = 48;
    for (var i = 0; i <= schritte * t; i++) {
      final w = -2.2 + i / schritte * math.pi * 2.18, r = 1 + i / schritte * 0.07;
      final o = Offset(s.width * (0.5 + 0.55 * r * math.cos(w)), s.height * (0.5 + 0.54 * r * math.sin(w)));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(p, stift(s)..strokeJoin = StrokeJoin.round);
  }
}
