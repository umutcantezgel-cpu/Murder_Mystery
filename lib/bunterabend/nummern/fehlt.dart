import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../../handgriffe/bild/fundstuecke.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../buehne.dart' show maleSamt;
import '../zwischen.dart';

enum _Akt { vor, schau, zu, wahl, da, wechsel }

/// Der Requisitentisch: merken, Vorhang, und danach fehlt etwas. Dreimal, mit immer mehr Sachen.
class Requisitenspiel extends StatefulWidget {
  const Requisitenspiel({super.key, required this.tisch, required this.onAntwort, required this.fertig});
  final Requisitentisch tisch;

  /// Alle Zeiten zusammen, samt Strafen, in Millisekunden.
  final ValueChanged<int> onAntwort;
  final bool fertig;

  @override
  State<Requisitenspiel> createState() => RequisitenspielState();
}

class RequisitenspielState extends State<Requisitenspiel> with SingleTickerProviderStateMixin {
  late final Ticker _uhr = createTicker(_weiter);
  final _vorhang = ValueNotifier<double>(1), _rest = ValueNotifier<double>(1);
  Duration _jetzt = Duration.zero, _seit = Duration.zero;
  _Akt _akt = _Akt.vor;
  int runde = 0, _summe = 0;
  final Set<int> _falsch = {};

  /// Höchstens so lange wird gesucht, dann zeigt Philomena es her.
  static const _geduld = 30000;

  ({List<int> da, List<int> vorher, List<int> nachher, List<int> wahl}) get _a => widget.tisch.auftritte[runde];

  /// Was gerade fehlt, sobald jemand wählen darf.
  int? get fehlt => _akt == _Akt.wahl ? _a.da.first : null;

  @override
  void dispose() {
    _uhr.dispose();
    _vorhang.dispose();
    _rest.dispose();
    super.dispose();
  }

  void _los() {
    unawaited(_uhr.start());
    _geh(_Akt.schau);
  }

  void _geh(_Akt akt) {
    if (akt == _Akt.schau || akt == _Akt.wahl) Klang.instanz.spiele('bunt_vorhang_auf');
    if (akt == _Akt.zu || akt == _Akt.wechsel) Klang.instanz.spiele('bunt_vorhang_zu');
    setState(() {
      _akt = akt;
      _seit = _jetzt;
      if (akt == _Akt.schau) _falsch.clear();
    });
  }

  static double _weich(int ms, int dauer) => Curves.easeInOutCubic.transform((ms / dauer).clamp(0, 1));

  void _weiter(Duration jetzt) {
    _jetzt = jetzt;
    final ms = (jetzt - _seit).inMilliseconds, schau = Requisitentisch.schau(_a.da.length);
    switch (_akt) {
      case _Akt.vor:
        break;
      case _Akt.schau:
        _vorhang.value = 1 - _weich(ms, 450);
        _rest.value = 1 - ((ms - 450) / schau).clamp(0, 1);
        if (ms >= schau + 450) _geh(_Akt.zu);
      case _Akt.zu:
        _vorhang.value = _weich(ms, 500);
        if (ms >= 850) _geh(_Akt.wahl);
      case _Akt.wahl:
        _vorhang.value = 1 - _weich(ms, 360);
        if (ms >= _geduld) _gefunden(ms);
      case _Akt.da:
        _vorhang.value = 0;
        if (ms >= 1300) runde + 1 < widget.tisch.auftritte.length ? _geh(_Akt.wechsel) : _schluss();
      case _Akt.wechsel:
        _vorhang.value = _weich(ms, 500);
        if (ms >= 700) {
          runde++;
          _geh(_Akt.schau);
        }
    }
  }

  void _gefunden(int ms) {
    _summe += ms;
    Klang.instanz.spiele('erfolg', laut: 0.7);
    Haptics.medium();
    _geh(_Akt.da);
  }

  void _schluss() {
    _uhr.stop();
    widget.onAntwort(math.min(_summe, Requisitentisch.hoechstens));
  }

  void tippe(int sache) {
    if (_akt != _Akt.wahl || _falsch.contains(sache)) return;
    if (sache == _a.da.first) return _gefunden((_jetzt - _seit).inMilliseconds);
    _summe += Requisitentisch.strafe;
    Klang.instanz.spiele('tisch_hupe', laut: 0.6);
    setState(() => _falsch.add(sache));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), a = _a;
    final offen = _akt == _Akt.wahl || _akt == _Akt.da, felder = offen ? a.nachher : a.vorher;
    return LayoutBuilder(
      builder: (context, box) {
        final unten = breit ? 132.0 : 108.0;
        final w = math.min(box.maxWidth, 640.0), h = math.max(150.0, math.min(box.maxHeight - unten - 10, w * 1.05)), spalten = w > h * 1.05 ? 4 : 3, zeilen = Requisitentisch.felder ~/ spalten;
        final zelle = Size((w - 20) / spalten, (h - 20) / zeilen), g = math.min(zelle.width, zelle.height) * 0.92;
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: w,
                height: h,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(MMass.r6),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const AlsBild(child: CustomPaint(painter: _Tischtuch())),
                      if (_akt != _Akt.vor)
                        for (final (i, sache) in a.da.indexed)
                          if (i > 0 || !offen || _akt == _Akt.da)
                            Positioned(
                              key: ValueKey('fehlt-$runde-$offen-$i'),
                              left: 10 + (felder[i] % spalten + 0.5) * zelle.width - g / 2,
                              top: 10 + (felder[i] ~/ spalten + 0.5) * zelle.height - g / 2,
                              width: g,
                              height: g,
                              child: _Sache(sache, dreh: ((sache * 7 + felder[i] * 5) % 11 - 5) * 0.035, neu: i == 0 && _akt == _Akt.da),
                            ),
                      IgnorePointer(child: _Tuch(_vorhang)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: w,
                height: unten,
                child: switch (_akt) {
                  _ when widget.fertig => null,
                  _Akt.vor => Center(child: MHaupttaste(child: MKnopf(key: const ValueKey('fehlt-los'), text: l.bunt_fehlt_los, gross: true, icon: Icons.theaters_rounded, onPressed: _los))),
                  _Akt.schau => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l.bunt_fehlt_merk, style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 25, height: 1, color: f.akzentHell)),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: math.min(w, 360),
                        height: 10,
                        child: ValueListenableBuilder(
                          valueListenable: _rest,
                          builder: (context, rest, _) => Stack(
                            fit: StackFit.expand,
                            children: [
                              DecoratedBox(decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: BorderRadius.circular(5))),
                              FractionallySizedBox(widthFactor: rest, alignment: Alignment.centerLeft, child: DecoratedBox(decoration: BoxDecoration(color: f.akzent, borderRadius: BorderRadius.circular(5)))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  _Akt.wahl || _Akt.da => Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (n, x) in a.wahl.indexed)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: n == 0 ? 0 : 6),
                            child: _Wahlkarte(key: ValueKey('fehlt-wahl-$x'), sache: x, falsch: _falsch.contains(x), richtig: _akt == _Akt.da && x == a.da.first, onTap: _akt == _Akt.wahl && !_falsch.contains(x) ? () => tippe(x) : null),
                          ),
                        ),
                    ],
                  ),
                  _ => null,
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

String sachenname(L l, int sache) => l.bunt_sache(Requisitentisch.sachen[sache]);

/// Ein Fundstück als Requisite. [neu] springt mit einem Leuchten auf den Tisch zurück.
class _Sache extends StatelessWidget {
  const _Sache(this.sache, {this.dreh = 0, this.neu = false});
  final int sache;
  final double dreh;
  final bool neu;

  @override
  Widget build(BuildContext context) {
    final bild = AlsBild(child: CustomPaint(size: Size.infinite, painter: _Sachenmaler(Requisitentisch.sachen[sache], dreh)));
    if (!neu) return bild;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, t, kind) => Transform.scale(scale: 0.4 + 0.75 * t, child: kind),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xE6FFE7A0), Color(0x80FFC94A), Color(0x00FFC94A)], stops: [0, 0.6, 1]))),
          bild,
        ],
      ),
    );
  }
}

class _Wahlkarte extends StatelessWidget {
  const _Wahlkarte({super.key, required this.sache, required this.falsch, required this.richtig, required this.onTap});
  final int sache;
  final bool falsch, richtig;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), name = sachenname(l, sache);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: Opacity(
          opacity: falsch ? 0.35 : 1,
          child: Container(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
            decoration: BoxDecoration(color: richtig ? const Color(0xFFBFE6B0) : MDruck.karteikarte, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: richtig ? const Color(0xFF3E8A45) : const Color(0xFFB99A62), width: richtig ? 3 : 1.4)),
            child: Column(
              children: [
                Expanded(child: LayoutBuilder(builder: (context, b) => SizedBox.square(dimension: math.min(b.maxHeight, b.maxWidth), child: _Sache(sache)))),
                const SizedBox(height: 4),
                SizedBox(
                  height: breit ? 24 : 20,
                  child: FittedBox(
                    child: Text(name, style: MDruckSchrift.text.copyWith(fontSize: breit ? 18 : 15, height: 1.1, fontWeight: FontWeight.w700, decoration: falsch ? TextDecoration.lineThrough : null)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Die beiden Hälften des kleinen Vorhangs: Eins ist zu, null ist offen.
class _Tuch extends StatelessWidget {
  const _Tuch(this.zu);
  final ValueNotifier<double> zu;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final b = box.maxWidth / 2 + 1, h = box.maxHeight;
      const haelfte = AlsBild(child: CustomPaint(size: Size.infinite, painter: _Samt()));
      return ValueListenableBuilder(
        valueListenable: zu,
        builder: (context, z, _) => z <= 0
            ? const SizedBox.shrink()
            : Stack(
                children: [
                  Positioned(left: -b * (1 - z), top: 0, width: b, height: h, child: haelfte),
                  Positioned(right: -b * (1 - z), top: 0, width: b, height: h, child: haelfte),
                ],
              ),
      );
    },
  );
}

class _Samt extends CustomPainter {
  const _Samt();

  @override
  void paint(Canvas c, Size s) {
    maleSamt(c, Offset.zero & s, falte: math.max(26, s.width * 0.16));
    c.drawRect(Rect.fromLTWH(0, s.height - 9, s.width, 5), Paint()..color = const Color(0xFFD9A441));
  }

  @override
  bool shouldRepaint(_Samt alt) => false;
}

/// Ein Tisch von oben mit einem Tuch darauf, wie ihn die Zauberer haben.
class _Tischtuch extends CustomPainter {
  const _Tischtuch();

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF2F6B5E), Color(0xFF24544B), Color(0xFF1A3F39)], const [0, 0.55, 1]))
      ..drawRect(r.deflate(7), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFD9A441))
      ..drawRect(r.deflate(11), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..color = const Color(0x99D9A441));
    // Ein leises Rautenmuster, damit der Stoff nicht wie Farbe aussieht.
    final faden = Paint()..color = const Color(0x12FFFFFF)..strokeWidth = 1;
    c
      ..save()
      ..clipRect(r.deflate(12));
    for (var x = -s.height; x < s.width; x += 22) {
      c
        ..drawLine(Offset(x, 0), Offset(x + s.height, s.height), faden)
        ..drawLine(Offset(x + s.height, 0), Offset(x, s.height), faden);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Tischtuch alt) => false;
}

class _Sachenmaler extends CustomPainter {
  const _Sachenmaler(this.was, this.dreh);
  final String was;
  final double dreh;

  @override
  void paint(Canvas c, Size s) {
    final f = fundstuecke[was]!;
    c
      ..save()
      ..translate(s.width / 2, s.height / 2)
      ..rotate(dreh)
      ..scale(s.shortestSide / (math.max(f.breite, f.hoehe) * 1.22));
    maleFundstueck(c, was, Rng.hashString(was));
    c.restore();
  }

  @override
  bool shouldRepaint(_Sachenmaler alt) => alt.was != was || alt.dreh != dreh;
}

/// Was dreimal gefehlt hat, für die Auflösung. Ohne [tisch] steht nur der Vorhang da: An einem Gerät hatte jede Person ihren
/// eigenen Tisch.
class Fehltbild extends StatelessWidget {
  const Fehltbild({super.key, required this.tisch, required this.breite});
  final Requisitentisch? tisch;
  final double breite;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: breite,
    height: breite * 0.42,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(MMass.r6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AlsBild(child: CustomPaint(painter: _Tischtuch())),
          if (tisch case final t?)
            Padding(
              padding: EdgeInsets.all(breite * 0.05),
              child: Row(
                children: [
                  for (final a in t.auftritte)
                    Expanded(
                      child: Semantics(label: sachenname(L.of(context), a.da.first), child: _Sache(a.da.first)),
                    ),
                ],
              ),
            )
          else
            const Row(children: [Expanded(child: AlsBild(child: CustomPaint(size: Size.infinite, painter: _Samt()))), Expanded(child: AlsBild(child: CustomPaint(size: Size.infinite, painter: _Samt())))]),
        ],
      ),
    ),
  );
}
